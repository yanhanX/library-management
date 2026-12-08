-- ============================================================
-- 升级脚本 v3：为注册功能增加身份证号字段（实名认证）
-- 适用：已执行过 v2 的库；可重复执行，存在问题自动跳过
-- 用法：mysql -uroot -p < upgrade_v3.sql
-- ============================================================

-- 切换到应用数据库
USE library_db;

-- 查询 id_card 列是否存在
SET @has_id_card = (SELECT COUNT(*) FROM information_schema.COLUMNS
                    WHERE TABLE_SCHEMA = DATABASE()
                      AND TABLE_NAME = 't_user'
                      AND COLUMN_NAME = 'id_card');

-- 不存在时增加字段
SET @sql_add_id_card = IF(@has_id_card = 0,
    'ALTER TABLE t_user ADD COLUMN id_card VARCHAR(18) NULL COMMENT ''身份证号'' AFTER real_name',
    'SELECT ''id_card 列已存在，跳过'' AS result');

-- 预处理并执行
PREPARE stmt_add_id_card FROM @sql_add_id_card;
EXECUTE stmt_add_id_card;
DEALLOCATE PREPARE stmt_add_id_card;

-- 查询身份证唯一索引是否存在
SET @has_id_card_index = (SELECT COUNT(*) FROM information_schema.STATISTICS
                          WHERE TABLE_SCHEMA = DATABASE()
                            AND TABLE_NAME = 't_user'
                            AND INDEX_NAME = 'uk_user_id_card');

-- 不存在时建立唯一索引
SET @sql_add_id_card_index = IF(@has_id_card_index = 0,
    'ALTER TABLE t_user ADD UNIQUE KEY uk_user_id_card (id_card)',
    'SELECT ''身份证唯一索引已存在，跳过'' AS result');

-- 预处理并执行
PREPARE stmt_add_id_card_index FROM @sql_add_id_card_index;
EXECUTE stmt_add_id_card_index;
DEALLOCATE PREPARE stmt_add_id_card_index;

-- 输出升级状态
SELECT '实名认证字段升级完成' AS result;
