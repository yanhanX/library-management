-- ============================================================
-- 升级脚本 v5：取消「普通馆员」角色，改为「读者自助注册 + 管理员代办借书」
-- 1) t_user 增加 reader_id，用于把登录账号绑定到读者档案
-- 2) 清理旧角色账号（原 role=1 的普通馆员），只保留管理员
-- 3) 清空旧读者与借阅、罚金数据，写入符合当前规则的示例读者
-- 适用：已执行过 v4 的库；可重复执行，存在问题自动跳过
-- 用法：mysql -uroot -p < upgrade_v5.sql
-- ============================================================

-- 切换到应用数据库
USE library_db;

-- ------------------------------------------------------------
-- 第一步：为 t_user 增加 reader_id 列
-- ------------------------------------------------------------
-- 查询 reader_id 列是否存在
SET @has_reader_id = (SELECT COUNT(*) FROM information_schema.COLUMNS
                      WHERE TABLE_SCHEMA = DATABASE()
                        AND TABLE_NAME = 't_user'
                        AND COLUMN_NAME = 'reader_id');

-- 不存在时增加字段，放在 role 之后
SET @sql_add_reader_id = IF(@has_reader_id = 0,
    'ALTER TABLE t_user ADD COLUMN reader_id BIGINT UNSIGNED NULL COMMENT ''绑定读者档案'' AFTER role',
    'SELECT ''reader_id 列已存在，跳过'' AS result');

-- 预处理并执行
PREPARE stmt_add_reader_id FROM @sql_add_reader_id;
EXECUTE stmt_add_reader_id;
DEALLOCATE PREPARE stmt_add_reader_id;

-- ------------------------------------------------------------
-- 第二步：为 reader_id 建立唯一索引，一个读者只绑定一个账号
-- ------------------------------------------------------------
-- 查询索引是否存在
SET @has_reader_idx = (SELECT COUNT(*) FROM information_schema.STATISTICS
                       WHERE TABLE_SCHEMA = DATABASE()
                         AND TABLE_NAME = 't_user'
                         AND INDEX_NAME = 'uk_user_reader');

-- 不存在时建立唯一索引
SET @sql_add_reader_idx = IF(@has_reader_idx = 0,
    'ALTER TABLE t_user ADD UNIQUE KEY uk_user_reader (reader_id)',
    'SELECT ''读者绑定唯一索引已存在，跳过'' AS result');

-- 预处理并执行
PREPARE stmt_add_reader_idx FROM @sql_add_reader_idx;
EXECUTE stmt_add_reader_idx;
DEALLOCATE PREPARE stmt_add_reader_idx;

-- ------------------------------------------------------------
-- 第三步：角色语义调整，role=1 由「普通馆员」改为「读者」
-- ------------------------------------------------------------
-- 修改列注释，保持字典含义与代码一致
ALTER TABLE t_user MODIFY COLUMN role TINYINT NOT NULL DEFAULT 1
    COMMENT '角色：0管理员 1读者';

-- 删除原普通馆员账号，只保留管理员
-- 借阅表的 operator_id 外键为 SET NULL，删除后历史记录的经办人自动置空
DELETE FROM t_user WHERE role <> 0;

-- ------------------------------------------------------------
-- 第四步：清空旧读者数据，按外键顺序先删罚金、再删借阅、最后删读者
-- ------------------------------------------------------------
DELETE FROM t_fine;
DELETE FROM t_borrow;
DELETE FROM t_reader;

-- 重置自增，保证示例读者编号从 1 开始，便于与借阅数据对应
ALTER TABLE t_reader AUTO_INCREMENT = 1;

-- ------------------------------------------------------------
-- 第五步：写入符合当前规则的示例读者
-- 规则：中文姓名、11 位手机号、学生可借 3 册 / 教师可借 10 册、状态启用
-- ------------------------------------------------------------
INSERT INTO t_reader (reader_no, name, gender, phone, email, reader_type, max_borrow, status) VALUES
-- 学生读者
('R2026001', '陈思远', 1, '13910000001', NULL, 1, 3, 1),
('R2026002', '林晓雨', 2, '13910000002', NULL, 1, 3, 1),
('R2026003', '周子墨', 1, '13910000003', NULL, 1, 3, 1),
-- 教师读者，可借册数更高
('R2026004', '高文博', 1, '13910000004', NULL, 2, 10, 1),
('R2026005', '苏雅琴', 2, '13910000005', NULL, 2, 10, 1),
-- 挂失状态示例，不参与借书
('R2026006', '许一鸣', 1, '13910000006', NULL, 1, 3, 0);

-- 确保示例中的挂失读者状态正确，便于演示「挂失不能借书」
UPDATE t_reader SET status = 0 WHERE reader_no = 'R2026006';

-- ------------------------------------------------------------
-- 第六步：写入示例借阅与罚金，经办人统一为管理员
-- ------------------------------------------------------------
INSERT INTO t_borrow (book_id, reader_id, borrow_time, due_time, status, fine_amount, operator_id) VALUES
-- 2 条正常借出
(1, 1, NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 27 DAY, 0, 0.00, 1),
(3, 2, NOW() - INTERVAL 10 DAY, NOW() + INTERVAL 20 DAY, 0, 0.00, 1),
-- 1 条已归还
(5, 3, NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 10 DAY, 1, 0.00, 1),
-- 2 条逾期未还，罚金按每天 0.50 元预先计算
(7, 4, NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 5 DAY, 2, 2.50, 1),
(10, 5, NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 3 DAY, 2, 1.50, 1);

-- 补齐已归还记录的归还时间
UPDATE t_borrow SET return_time = NOW() - INTERVAL 12 DAY WHERE status = 1;

-- 对应两笔逾期的罚金记录
INSERT INTO t_fine (borrow_id, reader_id, amount, reason, status)
SELECT b.id, b.reader_id, b.fine_amount, '逾期未还自动生成', 0
FROM t_borrow b WHERE b.status = 2 AND b.fine_amount > 0;

-- ------------------------------------------------------------
-- 第七步：同步库存，逾期图书仍在读者手上，不再参与可借
-- ------------------------------------------------------------
-- 把未归还的借阅占用的册数从可借数中扣除，避免出现负库存
UPDATE t_book bk
JOIN (SELECT book_id, COUNT(*) AS cnt FROM t_borrow WHERE status IN (0, 2) GROUP BY book_id) t
  ON bk.id = t.book_id
SET bk.available_count = GREATEST(bk.total_count - t.cnt, 0);

-- 输出升级状态
SELECT '读者自助注册升级完成' AS result,
       (SELECT COUNT(*) FROM t_user WHERE role = 0) AS admin_count,
       (SELECT COUNT(*) FROM t_reader) AS reader_count,
       (SELECT COUNT(*) FROM t_borrow) AS borrow_count;
