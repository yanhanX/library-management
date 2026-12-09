-- ============================================================
-- 图书管理系统 建库建表与初始化数据脚本
-- 适用：MySQL 8.0，字符集 utf8mb4，存储引擎 InnoDB
-- 用法：mysql -uroot -p < library.sql  或登录后 source library.sql
-- 说明：脚本可重复执行，先删表再建表，仅用于实训环境
-- ============================================================

-- 如果库已存在则删除，保证从干净状态重建
DROP DATABASE IF EXISTS library_db;
-- 创建数据库并指定 utf8mb4 字符集与排序规则
CREATE DATABASE library_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
-- 切换到目标库
USE library_db;

-- ------------------------------------------------------------
-- 表 1：用户表 t_user，登录与角色来源
-- ------------------------------------------------------------
CREATE TABLE t_user (
  -- 自增整型主键
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  -- 登录账号，业务主键，唯一
  username VARCHAR(32) NOT NULL COMMENT '登录账号',
  -- SHA-256 加盐迭代后的密码密文，长度 64
  password VARCHAR(64) NOT NULL COMMENT '密文密码',
  -- 每个用户独立的随机盐
  salt VARCHAR(32) NOT NULL COMMENT '密码盐',
  -- 真实姓名，注册时要求为中文
  real_name VARCHAR(32) NOT NULL COMMENT '姓名',
  -- 身份证号，实名认证用，18 位，最后一位可为 X
  id_card VARCHAR(18) NULL COMMENT '身份证号',
  -- 手机号，自助注册必填
  phone VARCHAR(20) NULL COMMENT '手机号',
  -- 邮箱，旧版字段保留兼容，不再用于自助注册
  email VARCHAR(80) NULL COMMENT '邮箱',
  -- 角色：0 管理员，1 读者（自助注册一律为读者）
  role TINYINT NOT NULL DEFAULT 1 COMMENT '角色：0管理员 1读者',
  -- 绑定的读者档案编号，注册时自动关联，管理员为空
  reader_id BIGINT UNSIGNED NULL COMMENT '绑定读者档案',
  -- 状态：1 启用，0 停用
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
  -- 连续登录失败次数，用于锁定策略
  fail_count INT NOT NULL DEFAULT 0 COMMENT '连续失败次数',
  -- 锁定截止时间，为空表示未锁定
  lock_until DATETIME NULL COMMENT '锁定截止时间',
  -- 创建时间
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  -- 修改时间
  update_time DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  -- 主键
  PRIMARY KEY (id),
  -- 账号唯一
  UNIQUE KEY uk_user_username (username),
  -- 邮箱唯一，允许为空（多个 NULL 不冲突）
  UNIQUE KEY uk_user_email (email),
  -- 身份证号唯一，允许为空（初始化账号不强制实名）
  UNIQUE KEY uk_user_id_card (id_card),
  -- 一个读者档案只允许绑定一个账号
  UNIQUE KEY uk_user_reader (reader_id),
  -- 手机号唯一，允许为空（初始化账号不强制绑定）
  UNIQUE KEY uk_user_phone (phone),
  -- 按状态查询的索引
  KEY idx_user_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ------------------------------------------------------------
-- 表 2：图书分类表 t_category
-- ------------------------------------------------------------
CREATE TABLE t_category (
  -- 自增主键
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  -- 分类编码，唯一
  code VARCHAR(20) NOT NULL COMMENT '分类编码',
  -- 分类名称
  name VARCHAR(50) NOT NULL COMMENT '分类名称',
  -- 分类说明
  description VARCHAR(200) NULL COMMENT '分类说明',
  -- 状态：1 启用，0 停用
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
  -- 创建时间
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  -- 修改时间
  update_time DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  -- 主键
  PRIMARY KEY (id),
  -- 编码唯一
  UNIQUE KEY uk_category_code (code),
  -- 名称索引
  KEY idx_category_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书分类表';

-- ------------------------------------------------------------
-- 表 3：图书表 t_book，主数据表
-- ------------------------------------------------------------
CREATE TABLE t_book (
  -- 自增主键
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  -- 图书编号，业务主键，唯一
  book_no VARCHAR(32) NOT NULL COMMENT '图书编号',
  -- 书名
  title VARCHAR(100) NOT NULL COMMENT '书名',
  -- 作者
  author VARCHAR(50) NOT NULL COMMENT '作者',
  -- 出版社
  publisher VARCHAR(100) NULL COMMENT '出版社',
  -- 所属分类，逻辑上指向 t_category.id
  category_id BIGINT UNSIGNED NOT NULL COMMENT '分类编号',
  -- 定价
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '定价',
  -- 馆藏总册数
  total_count INT NOT NULL DEFAULT 1 COMMENT '馆藏总册数',
  -- 当前可借册数
  available_count INT NOT NULL DEFAULT 1 COMMENT '可借册数',
  -- 状态：1 在架，0 下架
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：1在架 0下架',
  -- 创建时间
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  -- 修改时间
  update_time DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  -- 主键
  PRIMARY KEY (id),
  -- 图书编号唯一
  UNIQUE KEY uk_book_no (book_no),
  -- 书名模糊查询索引
  KEY idx_book_title (title),
  -- 分类外键索引
  KEY idx_book_category (category_id),
  -- 状态索引
  KEY idx_book_status (status),
  -- 物理外键：分类必须存在
  CONSTRAINT fk_book_category FOREIGN KEY (category_id) REFERENCES t_category (id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书表';

-- ------------------------------------------------------------
-- 表 4：读者表 t_reader，主数据表
-- ------------------------------------------------------------
CREATE TABLE t_reader (
  -- 自增主键
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  -- 读者证号，业务主键，唯一
  reader_no VARCHAR(32) NOT NULL COMMENT '读者证号',
  -- 读者姓名
  name VARCHAR(32) NOT NULL COMMENT '姓名',
  -- 性别：1 男，2 女
  gender TINYINT NOT NULL DEFAULT 1 COMMENT '性别：1男 2女',
  -- 手机号
  phone VARCHAR(20) NOT NULL COMMENT '手机号',
  -- 邮箱
  email VARCHAR(80) NULL COMMENT '邮箱',
  -- 读者类型：1 学生，2 教师
  reader_type TINYINT NOT NULL DEFAULT 1 COMMENT '类型：1学生 2教师',
  -- 最大可借册数
  max_borrow INT NOT NULL DEFAULT 3 COMMENT '最大可借册数',
  -- 状态：1 正常，0 挂失
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：1正常 0挂失',
  -- 创建时间
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  -- 修改时间
  update_time DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  -- 主键
  PRIMARY KEY (id),
  -- 证号唯一
  UNIQUE KEY uk_reader_no (reader_no),
  -- 姓名索引，支持模糊检索
  KEY idx_reader_name (name),
  -- 手机号索引
  KEY idx_reader_phone (phone),
  -- 状态索引
  KEY idx_reader_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='读者表';

-- ------------------------------------------------------------
-- 表 5：借阅记录表 t_borrow，业务明细表
-- ------------------------------------------------------------
CREATE TABLE t_borrow (
  -- 自增主键
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  -- 图书编号，指向 t_book.id
  book_id BIGINT UNSIGNED NOT NULL COMMENT '图书编号',
  -- 读者编号，指向 t_reader.id
  reader_id BIGINT UNSIGNED NOT NULL COMMENT '读者编号',
  -- 借出时间
  borrow_time DATETIME NOT NULL COMMENT '借出时间',
  -- 应还时间
  due_time DATETIME NOT NULL COMMENT '应还时间',
  -- 实际归还时间
  return_time DATETIME NULL COMMENT '归还时间',
  -- 状态：0 借出中，1 已归还，2 逾期未还
  status TINYINT NOT NULL DEFAULT 0 COMMENT '状态：0借出 1已还 2逾期',
  -- 该笔借阅产生的罚金合计
  fine_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '罚金',
  -- 经办用户编号，指向 t_user.id
  operator_id BIGINT UNSIGNED NULL COMMENT '经办人',
  -- 创建时间
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  -- 修改时间
  update_time DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  -- 主键
  PRIMARY KEY (id),
  -- 图书外键索引
  KEY idx_borrow_book (book_id),
  -- 读者外键索引
  KEY idx_borrow_reader (reader_id),
  -- 状态索引
  KEY idx_borrow_status (status),
  -- 应还时间索引，用于逾期扫描
  KEY idx_borrow_due (due_time),
  -- 外键：图书必须存在
  CONSTRAINT fk_borrow_book FOREIGN KEY (book_id) REFERENCES t_book (id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  -- 外键：读者必须存在
  CONSTRAINT fk_borrow_reader FOREIGN KEY (reader_id) REFERENCES t_reader (id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  -- 外键：经办人可为空
  CONSTRAINT fk_borrow_operator FOREIGN KEY (operator_id) REFERENCES t_user (id)
    ON UPDATE RESTRICT ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='借阅记录表';

-- ------------------------------------------------------------
-- 表 6：罚金表 t_fine，业务明细表
-- ------------------------------------------------------------
CREATE TABLE t_fine (
  -- 自增主键
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  -- 对应借阅记录
  borrow_id BIGINT UNSIGNED NOT NULL COMMENT '借阅记录编号',
  -- 对应读者
  reader_id BIGINT UNSIGNED NOT NULL COMMENT '读者编号',
  -- 罚金金额
  amount DECIMAL(10,2) NOT NULL COMMENT '罚金金额',
  -- 罚金原因
  reason VARCHAR(200) NOT NULL COMMENT '罚金原因',
  -- 状态：0 未缴，1 已缴
  status TINYINT NOT NULL DEFAULT 0 COMMENT '状态：0未缴 1已缴',
  -- 缴纳时间
  pay_time DATETIME NULL COMMENT '缴纳时间',
  -- 创建时间
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  -- 修改时间
  update_time DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  -- 主键
  PRIMARY KEY (id),
  -- 借阅记录索引
  KEY idx_fine_borrow (borrow_id),
  -- 读者索引
  KEY idx_fine_reader (reader_id),
  -- 状态索引
  KEY idx_fine_status (status),
  -- 外键：借阅记录必须存在
  CONSTRAINT fk_fine_borrow FOREIGN KEY (borrow_id) REFERENCES t_borrow (id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  -- 外键：读者必须存在
  CONSTRAINT fk_fine_reader FOREIGN KEY (reader_id) REFERENCES t_reader (id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='罚金表';

-- ------------------------------------------------------------
-- 初始化数据：用户（密码均为 123456，已加盐 SHA-256 迭代 1024 次）
-- ------------------------------------------------------------
INSERT INTO t_user (username, password, salt, real_name, role, status) VALUES
-- 管理员账号，唯一保留的后台账号
('admin', 'fa03aefffd6591a534c6af414049c6031f019710f44c200487e58dd08685bf39', 'f9a81477552594c7', '系统管理员', 0, 1);

-- 初始化分类
INSERT INTO t_category (code, name, description, status) VALUES
('C001', '计算机', '计算机与信息技术类图书', 1),
('C002', '文学', '中外文学作品', 1),
('C003', '历史', '历史与人物传记', 1),
('C004', '管理', '经济与管理类图书', 1),
('C005', '科普', '自然科学普及读物', 1);

-- 初始化图书，可借册数与馆藏一致
-- 初始化图书：共 119 种，B0001 起；可借册数按已借出情况预留
INSERT INTO t_book (book_no, title, author, publisher, category_id, price, total_count, available_count, status) VALUES
-- 图书 B0001 初始化记录
('B0001', 'Java 编程思想', 'Bruce Eckel', '机械工业出版社', 1, 108.00, 3, 2, 1),
-- 图书 B0002 初始化记录
('B0002', '深入理解 Java 虚拟机', '周志明', '机械工业出版社', 1, 129.00, 2, 2, 1),
-- 图书 B0003 初始化记录
('B0003', 'Spring 实战', 'Craig Walls', '人民邮电出版社', 1, 89.00, 2, 1, 1),
-- 图书 B0004 初始化记录
('B0004', 'MySQL 必知必会', 'Ben Forta', '人民邮电出版社', 1, 49.00, 4, 4, 1),
-- 图书 B0005 初始化记录
('B0005', '活着', '余华', '作家出版社', 2, 45.00, 3, 2, 1),
-- 图书 B0006 初始化记录
('B0006', '百年孤独', '加西亚·马尔克斯', '南海出版公司', 2, 55.00, 2, 2, 1),
-- 图书 B0007 初始化记录
('B0007', '明朝那些事儿', '当年明月', '浙江人民出版社', 3, 358.00, 2, 1, 1),
-- 图书 B0008 初始化记录
('B0008', '万历十五年', '黄仁宇', '中华书局', 3, 38.00, 2, 2, 1),
-- 图书 B0009 初始化记录
('B0009', '管理学原理', '斯蒂芬·罗宾斯', '中国人民大学出版社', 4, 68.00, 2, 2, 1),
-- 图书 B0010 初始化记录
('B0010', '时间简史', '史蒂芬·霍金', '湖南科学技术出版社', 5, 45.00, 2, 1, 1),
-- 图书 B0011 初始化记录
('B0011', '枪炮、病菌与钢铁', '贾雷德·戴蒙德', '中信出版社', 3, 69.00, 1, 1, 1),
-- 图书 B0012 初始化记录
('B0012', '算法导论', 'Thomas H. Cormen', '机械工业出版社', 1, 128.00, 1, 0, 1),
-- 图书 B0013 初始化记录
('B0013', '代码大全', 'Steve McConnell', '电子工业出版社', 1, 128.00, 2, 2, 1),
-- 图书 B0014 初始化记录
('B0014', '重构：改善既有代码的设计', 'Martin Fowler', '人民邮电出版社', 1, 99.00, 2, 2, 1),
-- 图书 B0015 初始化记录
('B0015', '设计模式：可复用面向对象软件的基础', 'Erich Gamma', '机械工业出版社', 1, 79.00, 2, 2, 1),
-- 图书 B0016 初始化记录
('B0016', '算法（第4版）', 'Robert Sedgewick', '人民邮电出版社', 1, 99.00, 2, 2, 1),
-- 图书 B0017 初始化记录
('B0017', '计算机网络（第7版）', '谢希仁', '电子工业出版社', 1, 45.00, 4, 4, 1),
-- 图书 B0018 初始化记录
('B0018', '操作系统概念', 'Abraham Silberschatz', '机械工业出版社', 1, 89.00, 2, 2, 1),
-- 图书 B0019 初始化记录
('B0019', '数据库系统概念', 'Abraham Silberschatz', '机械工业出版社', 1, 99.00, 3, 3, 1),
-- 图书 B0020 初始化记录
('B0020', '编译原理', 'Alfred V. Aho', '机械工业出版社', 1, 89.00, 1, 1, 1),
-- 图书 B0021 初始化记录
('B0021', '计算机组成原理', '唐朔飞', '高等教育出版社', 1, 42.00, 3, 3, 1),
-- 图书 B0022 初始化记录
('B0022', '数据结构（C语言版）', '严蔚敏', '清华大学出版社', 1, 39.00, 4, 4, 1),
-- 图书 B0023 初始化记录
('B0023', '离散数学及其应用', 'Kenneth Rosen', '机械工业出版社', 1, 79.00, 2, 2, 1),
-- 图书 B0024 初始化记录
('B0024', '软件工程导论', '张海藩', '清华大学出版社', 1, 36.00, 3, 3, 1),
-- 图书 B0025 初始化记录
('B0025', '人月神话', 'Frederick Brooks', '清华大学出版社', 1, 45.00, 2, 2, 1),
-- 图书 B0026 初始化记录
('B0026', '敏捷软件开发：原则、模式与实践', 'Robert C. Martin', '清华大学出版社', 1, 69.00, 2, 2, 1),
-- 图书 B0027 初始化记录
('B0027', '重构与模式', 'Joshua Kerievsky', '人民邮电出版社', 1, 69.00, 1, 1, 1),
-- 图书 B0028 初始化记录
('B0028', 'Effective Java', 'Joshua Bloch', '机械工业出版社', 1, 79.00, 2, 2, 1),
-- 图书 B0029 初始化记录
('B0029', 'Java 并发编程实战', 'Brian Goetz', '机械工业出版社', 1, 79.00, 2, 2, 1),
-- 图书 B0030 初始化记录
('B0030', '深入理解计算机系统', 'Randal Bryant', '机械工业出版社', 1, 139.00, 2, 2, 1),
-- 图书 B0031 初始化记录
('B0031', '编程珠玑', 'Jon Bentley', '人民邮电出版社', 1, 49.00, 2, 2, 1),
-- 图书 B0032 初始化记录
('B0032', '程序员修炼之道', 'Andrew Hunt', '电子工业出版社', 1, 59.00, 2, 2, 1),
-- 图书 B0033 初始化记录
('B0033', '图解 HTTP', '上野宣', '人民邮电出版社', 1, 49.00, 2, 2, 1),
-- 图书 B0034 初始化记录
('B0034', 'TCP/IP 详解 卷1：协议', 'W. Richard Stevens', '机械工业出版社', 1, 89.00, 1, 1, 1),
-- 图书 B0035 初始化记录
('B0035', '高性能 MySQL', 'Baron Schwartz', '电子工业出版社', 1, 128.00, 1, 1, 1),
-- 图书 B0036 初始化记录
('B0036', 'Redis 设计与实现', '黄健宏', '机械工业出版社', 1, 79.00, 2, 2, 1),
-- 图书 B0037 初始化记录
('B0037', '深入理解 Nginx', '陶辉', '机械工业出版社', 1, 89.00, 1, 1, 1),
-- 图书 B0038 初始化记录
('B0038', 'Linux 内核设计与实现', 'Robert Love', '机械工业出版社', 1, 69.00, 1, 1, 1),
-- 图书 B0039 初始化记录
('B0039', '鸟哥的 Linux 私房菜', '鸟哥', '人民邮电出版社', 1, 118.00, 2, 2, 1),
-- 图书 B0040 初始化记录
('B0040', '深入浅出设计模式', 'Eric Freeman', '中国电力出版社', 1, 98.00, 1, 1, 1),
-- 图书 B0041 初始化记录
('B0041', '代码整洁之道', 'Robert C. Martin', '人民邮电出版社', 1, 59.00, 3, 3, 1),
-- 图书 B0042 初始化记录
('B0042', '数学之美', '吴军', '人民邮电出版社', 1, 49.00, 2, 2, 1),
-- 图书 B0043 初始化记录
('B0043', '平凡的世界', '路遥', '北京十月文艺出版社', 2, 108.00, 3, 3, 1),
-- 图书 B0044 初始化记录
('B0044', '白鹿原', '陈忠实', '人民文学出版社', 2, 45.00, 2, 2, 1),
-- 图书 B0045 初始化记录
('B0045', '围城', '钱钟书', '人民文学出版社', 2, 39.00, 3, 3, 1),
-- 图书 B0046 初始化记录
('B0046', '边城', '沈从文', '北京联合出版公司', 2, 32.00, 2, 2, 1),
-- 图书 B0047 初始化记录
('B0047', '骆驼祥子', '老舍', '人民文学出版社', 2, 28.00, 3, 3, 1),
-- 图书 B0048 初始化记录
('B0048', '四世同堂', '老舍', '人民文学出版社', 2, 68.00, 2, 2, 1),
-- 图书 B0049 初始化记录
('B0049', '呐喊', '鲁迅', '人民文学出版社', 2, 25.00, 3, 3, 1),
-- 图书 B0050 初始化记录
('B0050', '朝花夕拾', '鲁迅', '人民文学出版社', 2, 22.00, 3, 3, 1),
-- 图书 B0051 初始化记录
('B0051', '家', '巴金', '人民文学出版社', 2, 35.00, 2, 2, 1),
-- 图书 B0052 初始化记录
('B0052', '雷雨', '曹禺', '人民文学出版社', 2, 26.00, 2, 2, 1),
-- 图书 B0053 初始化记录
('B0053', '红高粱家族', '莫言', '上海文艺出版社', 2, 45.00, 2, 2, 1),
-- 图书 B0054 初始化记录
('B0054', '丰乳肥臀', '莫言', '浙江文艺出版社', 2, 58.00, 1, 1, 1),
-- 图书 B0055 初始化记录
('B0055', '许三观卖血记', '余华', '作家出版社', 2, 39.00, 2, 2, 1),
-- 图书 B0056 初始化记录
('B0056', '兄弟', '余华', '作家出版社', 2, 45.00, 1, 1, 1),
-- 图书 B0057 初始化记录
('B0057', '局外人', '阿尔贝·加缪', '上海译文出版社', 2, 32.00, 2, 2, 1),
-- 图书 B0058 初始化记录
('B0058', '鼠疫', '阿尔贝·加缪', '上海译文出版社', 2, 36.00, 1, 1, 1),
-- 图书 B0059 初始化记录
('B0059', '霍乱时期的爱情', '加西亚·马尔克斯', '南海出版公司', 2, 49.00, 2, 2, 1),
-- 图书 B0060 初始化记录
('B0060', '追风筝的人', '卡勒德·胡赛尼', '上海人民出版社', 2, 36.00, 3, 3, 1),
-- 图书 B0061 初始化记录
('B0061', '解忧杂货店', '东野圭吾', '南海出版公司', 2, 39.00, 3, 3, 1),
-- 图书 B0062 初始化记录
('B0062', '白夜行', '东野圭吾', '南海出版公司', 2, 45.00, 2, 2, 1),
-- 图书 B0063 初始化记录
('B0063', '挪威的森林', '村上春树', '上海译文出版社', 2, 42.00, 2, 2, 1),
-- 图书 B0064 初始化记录
('B0064', '海边的卡夫卡', '村上春树', '上海译文出版社', 2, 45.00, 1, 1, 1),
-- 图书 B0065 初始化记录
('B0065', '雪国', '川端康成', '南海出版公司', 2, 32.00, 1, 1, 1),
-- 图书 B0066 初始化记录
('B0066', '人间失格', '太宰治', '作家出版社', 2, 28.00, 2, 2, 1),
-- 图书 B0067 初始化记录
('B0067', '小王子', '圣埃克苏佩里', '人民文学出版社', 2, 25.00, 4, 4, 1),
-- 图书 B0068 初始化记录
('B0068', '老人与海', '海明威', '上海译文出版社', 2, 26.00, 2, 2, 1),
-- 图书 B0069 初始化记录
('B0069', '了不起的盖茨比', '菲茨杰拉德', '上海译文出版社', 2, 32.00, 2, 2, 1),
-- 图书 B0070 初始化记录
('B0070', '傲慢与偏见', '简·奥斯汀', '译林出版社', 2, 35.00, 2, 2, 1),
-- 图书 B0071 初始化记录
('B0071', '简·爱', '夏洛蒂·勃朗特', '译林出版社', 2, 39.00, 2, 2, 1),
-- 图书 B0072 初始化记录
('B0072', '史记', '司马迁', '中华书局', 3, 128.00, 2, 2, 1),
-- 图书 B0073 初始化记录
('B0073', '资治通鉴', '司马光', '中华书局', 3, 198.00, 1, 1, 1),
-- 图书 B0074 初始化记录
('B0074', '中国通史', '吕思勉', '中华书局', 3, 68.00, 2, 2, 1),
-- 图书 B0075 初始化记录
('B0075', '国史大纲', '钱穆', '商务印书馆', 3, 78.00, 1, 1, 1),
-- 图书 B0076 初始化记录
('B0076', '中国历代政治得失', '钱穆', '生活·读书·新知三联书店', 3, 32.00, 3, 3, 1),
-- 图书 B0077 初始化记录
('B0077', '放宽历史的视界', '黄仁宇', '生活·读书·新知三联书店', 3, 35.00, 2, 2, 1),
-- 图书 B0078 初始化记录
('B0078', '全球通史', '斯塔夫里阿诺斯', '北京大学出版社', 3, 128.00, 2, 2, 1),
-- 图书 B0079 初始化记录
('B0079', '人类简史', '尤瓦尔·赫拉利', '中信出版社', 3, 68.00, 3, 3, 1),
-- 图书 B0080 初始化记录
('B0080', '崩溃：社会如何选择成败兴亡', '贾雷德·戴蒙德', '上海译文出版社', 3, 58.00, 1, 1, 1),
-- 图书 B0081 初始化记录
('B0081', '罗马人的故事', '盐野七生', '中信出版社', 3, 45.00, 1, 1, 1),
-- 图书 B0082 初始化记录
('B0082', '地中海史诗三部曲', '罗杰·克劳利', '社会科学文献出版社', 3, 168.00, 1, 1, 1),
-- 图书 B0083 初始化记录
('B0083', '丝绸之路：一部全新的世界史', '彼得·弗兰科潘', '浙江大学出版社', 3, 68.00, 2, 2, 1),
-- 图书 B0084 初始化记录
('B0084', '大国的兴衰', '保罗·肯尼迪', '中信出版社', 3, 58.00, 1, 1, 1),
-- 图书 B0085 初始化记录
('B0085', '中国近代史', '蒋廷黻', '上海古籍出版社', 3, 36.00, 2, 2, 1),
-- 图书 B0086 初始化记录
('B0086', '抗日战争', '王树增', '人民文学出版社', 3, 108.00, 1, 1, 1),
-- 图书 B0087 初始化记录
('B0087', '长征', '王树增', '人民文学出版社', 3, 88.00, 2, 2, 1),
-- 图书 B0088 初始化记录
('B0088', '朝鲜战争', '王树增', '人民文学出版社', 3, 78.00, 1, 1, 1),
-- 图书 B0089 初始化记录
('B0089', '曾国藩', '唐浩明', '人民文学出版社', 3, 128.00, 1, 1, 1),
-- 图书 B0090 初始化记录
('B0090', '苏东坡传', '林语堂', '湖南文艺出版社', 3, 39.00, 2, 2, 1),
-- 图书 B0091 初始化记录
('B0091', '蒋介石与现代中国', '陶涵', '中信出版社', 3, 68.00, 1, 1, 1),
-- 图书 B0092 初始化记录
('B0092', '卓有成效的管理者', '彼得·德鲁克', '机械工业出版社', 4, 45.00, 2, 2, 1),
-- 图书 B0093 初始化记录
('B0093', '管理的实践', '彼得·德鲁克', '机械工业出版社', 4, 68.00, 1, 1, 1),
-- 图书 B0094 初始化记录
('B0094', '竞争战略', '迈克尔·波特', '华夏出版社', 4, 58.00, 1, 1, 1),
-- 图书 B0095 初始化记录
('B0095', '从优秀到卓越', '吉姆·柯林斯', '中信出版社', 4, 45.00, 2, 2, 1),
-- 图书 B0096 初始化记录
('B0096', '基业长青', '吉姆·柯林斯', '中信出版社', 4, 48.00, 1, 1, 1),
-- 图书 B0097 初始化记录
('B0097', '影响力', '罗伯特·西奥迪尼', '北京联合出版公司', 4, 45.00, 2, 2, 1),
-- 图书 B0098 初始化记录
('B0098', '定位', '杰克·特劳特', '机械工业出版社', 4, 45.00, 2, 2, 1),
-- 图书 B0099 初始化记录
('B0099', '营销管理', '菲利普·科特勒', '中国人民大学出版社', 4, 128.00, 1, 1, 1),
-- 图书 B0100 初始化记录
('B0100', '经济学原理', '格里高利·曼昆', '北京大学出版社', 4, 98.00, 2, 2, 1),
-- 图书 B0101 初始化记录
('B0101', '国富论', '亚当·斯密', '商务印书馆', 4, 68.00, 1, 1, 1),
-- 图书 B0102 初始化记录
('B0102', '思考，快与慢', '丹尼尔·卡尼曼', '中信出版社', 4, 69.00, 2, 2, 1),
-- 图书 B0103 初始化记录
('B0103', '穷查理宝典', '查理·芒格', '中信出版社', 4, 88.00, 1, 1, 1),
-- 图书 B0104 初始化记录
('B0104', '原则', '瑞·达利欧', '中信出版社', 4, 98.00, 2, 2, 1),
-- 图书 B0105 初始化记录
('B0105', '金字塔原理', '芭芭拉·明托', '南海出版公司', 4, 49.00, 2, 2, 1),
-- 图书 B0106 初始化记录
('B0106', '高效能人士的七个习惯', '史蒂芬·柯维', '中国青年出版社', 4, 39.00, 3, 3, 1),
-- 图书 B0107 初始化记录
('B0107', '物种起源', '查尔斯·达尔文', '商务印书馆', 5, 45.00, 2, 2, 1),
-- 图书 B0108 初始化记录
('B0108', '自私的基因', '理查德·道金斯', '中信出版社', 5, 49.00, 2, 2, 1),
-- 图书 B0109 初始化记录
('B0109', '第三种黑猩猩', '贾雷德·戴蒙德', '上海译文出版社', 5, 48.00, 1, 1, 1),
-- 图书 B0110 初始化记录
('B0110', '万物简史', '比尔·布莱森', '接力出版社', 5, 58.00, 2, 2, 1),
-- 图书 B0111 初始化记录
('B0111', '寂静的春天', '蕾切尔·卡逊', '上海译文出版社', 5, 32.00, 2, 2, 1),
-- 图书 B0112 初始化记录
('B0112', '上帝掷骰子吗', '曹天元', '北京联合出版公司', 5, 49.00, 2, 2, 1),
-- 图书 B0113 初始化记录
('B0113', '果壳中的宇宙', '史蒂芬·霍金', '湖南科学技术出版社', 5, 38.00, 2, 2, 1),
-- 图书 B0114 初始化记录
('B0114', '宇宙简史', '史蒂芬·霍金', '湖南科学技术出版社', 5, 38.00, 1, 1, 1),
-- 图书 B0115 初始化记录
('B0115', '数学：确定性的丧失', '莫里斯·克莱因', '湖南科学技术出版社', 5, 42.00, 1, 1, 1),
-- 图书 B0116 初始化记录
('B0116', '物理世界奇遇记', '乔治·伽莫夫', '科学出版社', 5, 35.00, 2, 2, 1),
-- 图书 B0117 初始化记录
('B0117', '从一到无穷大', '乔治·伽莫夫', '科学出版社', 5, 45.00, 2, 2, 1),
-- 图书 B0118 初始化记录
('B0118', '昆虫记', '让-亨利·法布尔', '人民文学出版社', 5, 49.00, 2, 2, 1),
-- 图书 B0119 初始化记录
('B0119', '血液的故事', '比尔·海斯', '生活·读书·新知三联书店', 5, 32.00, 1, 1, 1),
-- 图书 B0120 初始化记录
('B0120', 'C 程序设计语言', 'Brian W. Kernighan', '机械工业出版社', 1, 30.00, 2, 2, 1);

-- 初始化读者
-- 读者全部由「注册」或管理员在读者管理中建立，这里只放符合当前规则的示例档案
-- 规则：中文姓名、11 位手机号、学生可借 3 册 / 教师可借 10 册、状态启用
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

-- 初始化借阅记录：2 条正常借出
INSERT INTO t_borrow (book_id, reader_id, borrow_time, due_time, status, fine_amount, operator_id) VALUES
-- 2 条正常借出，经办人为管理员
(1, 1, NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 27 DAY, 0, 0.00, 1),
(3, 2, NOW() - INTERVAL 10 DAY, NOW() + INTERVAL 20 DAY, 0, 0.00, 1),
-- 1 条已归还
(5, 3, NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 10 DAY, 1, 0.00, 1),
-- 2 条逾期未还，罚金按每天 0.50 元预先计算
(7, 4, NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 5 DAY, 2, 2.50, 1),
(10, 5, NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 3 DAY, 2, 1.50, 1);

-- 补齐已归还记录的归还时间
UPDATE t_borrow SET return_time = NOW() - INTERVAL 12 DAY WHERE status = 1;

-- 初始化罚金记录，对应两笔逾期
INSERT INTO t_fine (borrow_id, reader_id, amount, reason, status) VALUES
(4, 4, 2.50, '逾期 5 天未归还《明朝那些事儿》', 0),
(5, 5, 1.50, '逾期 3 天未归还《时间简史》', 0);

-- 校验：输出各表行数，便于确认导入成功
SELECT 't_user' AS table_name, COUNT(*) AS rows_count FROM t_user
UNION ALL SELECT 't_category', COUNT(*) FROM t_category
UNION ALL SELECT 't_book', COUNT(*) FROM t_book
UNION ALL SELECT 't_reader', COUNT(*) FROM t_reader
UNION ALL SELECT 't_borrow', COUNT(*) FROM t_borrow
UNION ALL SELECT 't_fine', COUNT(*) FROM t_fine;
