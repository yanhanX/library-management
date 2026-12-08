-- ============================================================
-- 升级脚本 v4：为注册账号增加必填手机号字段
-- 适用：已执行 v2/v3 的库；脚本可重复执行
-- 用法：mysql -uroot -p < upgrade_v4.sql
-- 注意：保留旧 email 列以兼容历史数据，注册改为必填手机号
-- ============================================================

-- 切换到应用数据库
USE library_db;

-- 检查 phone 列
SET @has_phone = (SELECT COUNT(*) FROM information_schema.COLUMNS
                  WHERE TABLE_SCHEMA = DATABASE()
                    AND TABLE_NAME = 't_user'
                    AND COLUMN_NAME = 'phone');

-- 不存在时添加手机号列
SET @sql_add_phone = IF(@has_phone = 0,
    'ALTER TABLE t_user ADD COLUMN phone VARCHAR(20) NULL COMMENT ''手机号'' AFTER id_card',
    'SELECT ''phone 列已存在，跳过'' AS result');

-- 执行手机号列升级
PREPARE stmt_add_phone FROM @sql_add_phone;
EXECUTE stmt_add_phone;
DEALLOCATE PREPARE stmt_add_phone;

-- 检查手机号唯一索引
SET @has_phone_index = (SELECT COUNT(*) FROM information_schema.STATISTICS
                        WHERE TABLE_SCHEMA = DATABASE()
                          AND TABLE_NAME = 't_user'
                          AND INDEX_NAME = 'uk_user_phone');

-- 不存在时添加唯一索引
SET @sql_add_phone_index = IF(@has_phone_index = 0,
    'ALTER TABLE t_user ADD UNIQUE KEY uk_user_phone (phone)',
    'SELECT ''手机号唯一索引已存在，跳过'' AS result');

-- 执行唯一索引升级
PREPARE stmt_add_phone_index FROM @sql_add_phone_index;
EXECUTE stmt_add_phone_index;
DEALLOCATE PREPARE stmt_add_phone_index;

-- 输出升级状态
SELECT '手机号字段升级完成' AS result;
