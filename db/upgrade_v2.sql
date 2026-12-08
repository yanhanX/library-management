-- ============================================================
-- 升级脚本 v2：为已存在的库补充注册功能所需的邮箱字段
-- 适用：旧版本 library_db。新库直接执行 library.sql 即可。
-- 用法：mysql -uroot -p < upgrade_v2.sql
-- 说明：脚本可重复执行，字段与索引已存在时会自动跳过。
-- ============================================================

-- 切换到应用数据库
USE library_db;

-- 查询 email 列是否已存在
SET @has_email_column = (SELECT COUNT(*) FROM information_schema.COLUMNS
                         WHERE TABLE_SCHEMA = DATABASE()
                           AND TABLE_NAME = 't_user'
                           AND COLUMN_NAME = 'email');

-- 按查询结果选择执行 ALTER 或空操作
SET @sql_add_email = IF(@has_email_column = 0,
    'ALTER TABLE t_user ADD COLUMN email VARCHAR(80) NULL COMMENT ''邮箱'' AFTER real_name',
    'SELECT ''email 列已存在，跳过'' AS result');

-- 预处理列升级语句
PREPARE stmt_add_email FROM @sql_add_email;

-- 执行列升级语句
EXECUTE stmt_add_email;

-- 释放列升级语句
DEALLOCATE PREPARE stmt_add_email;

-- 查询唯一索引是否已存在
SET @has_email_index = (SELECT COUNT(*) FROM information_schema.STATISTICS
                        WHERE TABLE_SCHEMA = DATABASE()
                          AND TABLE_NAME = 't_user'
                          AND INDEX_NAME = 'uk_user_email');

-- 按查询结果选择执行建索引或空操作
SET @sql_add_email_index = IF(@has_email_index = 0,
    'ALTER TABLE t_user ADD UNIQUE KEY uk_user_email (email)',
    'SELECT ''邮箱唯一索引已存在，跳过'' AS result');

-- 预处理索引升级语句
PREPARE stmt_add_email_index FROM @sql_add_email_index;

-- 执行索引升级语句
EXECUTE stmt_add_email_index;

-- 释放索引升级语句
DEALLOCATE PREPARE stmt_add_email_index;

-- 输出升级完成状态
SELECT '注册系统数据库升级完成' AS result;
