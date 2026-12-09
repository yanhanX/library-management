-- MySQL dump 10.13  Distrib 8.0.29, for Win64 (x86_64)
--
-- Host: localhost    Database: library_db
-- ------------------------------------------------------
-- Server version	8.0.29

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `library_db`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `library_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `library_db`;

--
-- Table structure for table `t_book`
--

DROP TABLE IF EXISTS `t_book`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_book` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `book_no` varchar(32) NOT NULL COMMENT '图书编号',
  `title` varchar(100) NOT NULL COMMENT '书名',
  `author` varchar(50) NOT NULL COMMENT '作者',
  `publisher` varchar(100) DEFAULT NULL COMMENT '出版社',
  `category_id` bigint unsigned NOT NULL COMMENT '分类编号',
  `price` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT '定价',
  `total_count` int NOT NULL DEFAULT '1' COMMENT '馆藏总册数',
  `available_count` int NOT NULL DEFAULT '1' COMMENT '可借册数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：1在架 0下架',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_book_no` (`book_no`),
  KEY `idx_book_title` (`title`),
  KEY `idx_book_category` (`category_id`),
  KEY `idx_book_status` (`status`),
  CONSTRAINT `fk_book_category` FOREIGN KEY (`category_id`) REFERENCES `t_category` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=121 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='图书表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_book`
--

LOCK TABLES `t_book` WRITE;
/*!40000 ALTER TABLE `t_book` DISABLE KEYS */;
INSERT INTO `t_book` VALUES (1,'B0001','Java 编程思想','Bruce Eckel','机械工业出版社',1,108.00,3,2,1,'2026-12-07 21:18:49','2026-12-09 20:52:22'),(2,'B0002','深入理解 Java 虚拟机','周志明','机械工业出版社',1,129.00,2,2,1,'2026-12-07 21:18:49','2026-12-09 20:52:22'),(3,'B0003','Spring 实战','Craig Walls','人民邮电出版社',1,89.00,2,1,1,'2026-12-07 21:18:49','2026-12-09 20:52:22'),(4,'B0004','MySQL 必知必会','Ben Forta','人民邮电出版社',1,49.00,4,4,1,'2026-12-07 21:18:49',NULL),(5,'B0005','活着','余华','作家出版社',2,45.00,3,3,1,'2026-12-07 21:18:49','2026-12-09 20:52:22'),(6,'B0006','百年孤独','加西亚·马尔克斯','南海出版公司',2,55.00,2,2,1,'2026-12-07 21:18:49',NULL),(7,'B0007','明朝那些事儿','当年明月','浙江人民出版社',3,358.00,2,1,1,'2026-12-07 21:18:49','2026-12-09 20:52:22'),(8,'B0008','万历十五年','黄仁宇','中华书局',3,38.00,2,2,1,'2026-12-07 21:18:49',NULL),(9,'B0009','管理学原理','罗宾斯','中国人民大学出版社',4,68.00,2,2,1,'2026-12-07 21:18:49',NULL),(10,'B0010','时间简史','史蒂芬·霍金','湖南科学技术出版社',5,45.00,2,1,1,'2026-12-07 21:18:49','2026-12-09 20:52:22'),(11,'B0011','枪炮、病菌与钢铁','贾雷德·戴蒙德','中信出版社',3,69.00,1,1,1,'2026-12-07 21:18:49','2026-12-09 20:46:04'),(12,'B0012','算法导论','Thomas H. Cormen','机械工业出版社',1,128.00,1,1,1,'2026-12-07 21:18:49','2026-12-09 20:52:22'),(13,'B0013','代码大全','Steve McConnell','电子工业出版社',1,128.00,2,2,1,'2026-12-07 22:01:22','2026-12-09 20:52:22'),(14,'B0014','重构：改善既有代码的设计','Martin Fowler','人民邮电出版社',1,99.00,2,2,1,'2026-12-07 22:01:22',NULL),(15,'B0015','设计模式：可复用面向对象软件的基础','Erich Gamma','机械工业出版社',1,79.00,2,2,1,'2026-12-07 22:01:22',NULL),(16,'B0016','算法（第4版）','Robert Sedgewick','人民邮电出版社',1,99.00,2,2,1,'2026-12-07 22:01:22',NULL),(17,'B0017','计算机网络（第7版）','谢希仁','电子工业出版社',1,45.00,4,4,1,'2026-12-07 22:01:22',NULL),(18,'B0018','操作系统概念','Abraham Silberschatz','机械工业出版社',1,89.00,2,2,1,'2026-12-07 22:01:22','2026-12-09 20:52:22'),(19,'B0019','数据库系统概念','Abraham Silberschatz','机械工业出版社',1,99.00,3,3,1,'2026-12-07 22:01:22',NULL),(20,'B0020','编译原理','Alfred V. Aho','机械工业出版社',1,89.00,1,1,1,'2026-12-07 22:01:22','2026-12-09 20:46:17'),(21,'B0021','计算机组成原理','唐朔飞','高等教育出版社',1,42.00,3,3,1,'2026-12-07 22:01:22',NULL),(22,'B0022','数据结构（C语言版）','严蔚敏','清华大学出版社',1,39.00,4,4,1,'2026-12-07 22:01:22',NULL),(23,'B0023','离散数学及其应用','Kenneth Rosen','机械工业出版社',1,79.00,2,2,1,'2026-12-07 22:01:22',NULL),(24,'B0024','软件工程导论','张海藩','清华大学出版社',1,36.00,3,3,1,'2026-12-07 22:01:22',NULL),(25,'B0025','人月神话','Frederick Brooks','清华大学出版社',1,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(26,'B0026','敏捷软件开发：原则、模式与实践','Robert C. Martin','清华大学出版社',1,69.00,2,2,1,'2026-12-07 22:01:22',NULL),(27,'B0027','重构与模式','Joshua Kerievsky','人民邮电出版社',1,69.00,1,1,1,'2026-12-07 22:01:22',NULL),(28,'B0028','Effective Java','Joshua Bloch','机械工业出版社',1,79.00,2,2,1,'2026-12-07 22:01:22',NULL),(29,'B0029','Java 并发编程实战','Brian Goetz','机械工业出版社',1,79.00,2,2,1,'2026-12-07 22:01:22','2026-12-09 20:52:22'),(30,'B0030','深入理解计算机系统','Randal Bryant','机械工业出版社',1,139.00,2,2,1,'2026-12-07 22:01:22',NULL),(31,'B0031','编程珠玑','Jon Bentley','人民邮电出版社',1,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(32,'B0032','程序员修炼之道','Andrew Hunt','电子工业出版社',1,59.00,2,2,1,'2026-12-07 22:01:22',NULL),(33,'B0033','图解 HTTP','上野宣','人民邮电出版社',1,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(34,'B0034','TCP/IP 详解 卷1：协议','W. Richard Stevens','机械工业出版社',1,89.00,1,1,1,'2026-12-07 22:01:22',NULL),(35,'B0035','高性能 MySQL','Baron Schwartz','电子工业出版社',1,128.00,1,1,1,'2026-12-07 22:01:22',NULL),(36,'B0036','Redis 设计与实现','黄健宏','机械工业出版社',1,79.00,2,2,1,'2026-12-07 22:01:22',NULL),(37,'B0037','深入理解 Nginx','陶辉','机械工业出版社',1,89.00,1,1,1,'2026-12-07 22:01:22',NULL),(38,'B0038','Linux 内核设计与实现','Robert Love','机械工业出版社',1,69.00,1,1,1,'2026-12-07 22:01:22',NULL),(39,'B0039','鸟哥的 Linux 私房菜','鸟哥','人民邮电出版社',1,118.00,2,2,1,'2026-12-07 22:01:22',NULL),(40,'B0040','深入浅出设计模式','Eric Freeman','中国电力出版社',1,98.00,1,1,1,'2026-12-07 22:01:22',NULL),(41,'B0041','代码整洁之道','Robert C. Martin','人民邮电出版社',1,59.00,3,3,1,'2026-12-07 22:01:22',NULL),(42,'B0042','数学之美','吴军','人民邮电出版社',1,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(43,'B0043','平凡的世界','路遥','北京十月文艺出版社',2,108.00,3,3,1,'2026-12-07 22:01:22',NULL),(44,'B0044','白鹿原','陈忠实','人民文学出版社',2,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(45,'B0045','围城','钱钟书','人民文学出版社',2,39.00,3,3,1,'2026-12-07 22:01:22',NULL),(46,'B0046','边城','沈从文','北京联合出版公司',2,32.00,2,2,1,'2026-12-07 22:01:22',NULL),(47,'B0047','骆驼祥子','老舍','人民文学出版社',2,28.00,3,3,1,'2026-12-07 22:01:22',NULL),(48,'B0048','四世同堂','老舍','人民文学出版社',2,68.00,2,2,1,'2026-12-07 22:01:22',NULL),(49,'B0049','呐喊','鲁迅','人民文学出版社',2,25.00,3,3,1,'2026-12-07 22:01:22',NULL),(50,'B0050','朝花夕拾','鲁迅','人民文学出版社',2,22.00,3,3,1,'2026-12-07 22:01:22',NULL),(51,'B0051','家','巴金','人民文学出版社',2,35.00,2,2,1,'2026-12-07 22:01:22',NULL),(52,'B0052','雷雨','曹禺','人民文学出版社',2,26.00,2,2,1,'2026-12-07 22:01:22',NULL),(53,'B0053','红高粱家族','莫言','上海文艺出版社',2,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(54,'B0054','丰乳肥臀','莫言','浙江文艺出版社',2,58.00,1,1,1,'2026-12-07 22:01:22',NULL),(55,'B0055','许三观卖血记','余华','作家出版社',2,39.00,2,2,1,'2026-12-07 22:01:22',NULL),(56,'B0056','兄弟','余华','作家出版社',2,45.00,1,1,1,'2026-12-07 22:01:22',NULL),(57,'B0057','局外人','阿尔贝·加缪','上海译文出版社',2,32.00,2,2,1,'2026-12-07 22:01:22',NULL),(58,'B0058','鼠疫','阿尔贝·加缪','上海译文出版社',2,36.00,1,1,1,'2026-12-07 22:01:22',NULL),(59,'B0059','霍乱时期的爱情','加西亚·马尔克斯','南海出版公司',2,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(60,'B0060','追风筝的人','卡勒德·胡赛尼','上海人民出版社',2,36.00,3,3,1,'2026-12-07 22:01:22',NULL),(61,'B0061','解忧杂货店','东野圭吾','南海出版公司',2,39.00,3,3,1,'2026-12-07 22:01:22',NULL),(62,'B0062','白夜行','东野圭吾','南海出版公司',2,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(63,'B0063','挪威的森林','村上春树','上海译文出版社',2,42.00,2,2,1,'2026-12-07 22:01:22',NULL),(64,'B0064','海边的卡夫卡','村上春树','上海译文出版社',2,45.00,1,1,1,'2026-12-07 22:01:22',NULL),(65,'B0065','雪国','川端康成','南海出版公司',2,32.00,1,1,1,'2026-12-07 22:01:22',NULL),(66,'B0066','人间失格','太宰治','作家出版社',2,28.00,2,2,1,'2026-12-07 22:01:22',NULL),(67,'B0067','小王子','圣埃克苏佩里','人民文学出版社',2,25.00,4,4,1,'2026-12-07 22:01:22',NULL),(68,'B0068','老人与海','海明威','上海译文出版社',2,26.00,2,2,1,'2026-12-07 22:01:22',NULL),(69,'B0069','了不起的盖茨比','菲茨杰拉德','上海译文出版社',2,32.00,2,2,1,'2026-12-07 22:01:22',NULL),(70,'B0070','傲慢与偏见','简·奥斯汀','译林出版社',2,35.00,2,2,1,'2026-12-07 22:01:22',NULL),(71,'B0071','简·爱','夏洛蒂·勃朗特','译林出版社',2,39.00,2,2,1,'2026-12-07 22:01:22',NULL),(72,'B0072','史记','司马迁','中华书局',3,128.00,2,2,1,'2026-12-07 22:01:22',NULL),(73,'B0073','资治通鉴','司马光','中华书局',3,198.00,1,1,1,'2026-12-07 22:01:22',NULL),(74,'B0074','中国通史','吕思勉','中华书局',3,68.00,2,2,1,'2026-12-07 22:01:22',NULL),(75,'B0075','国史大纲','钱穆','商务印书馆',3,78.00,1,1,1,'2026-12-07 22:01:22',NULL),(76,'B0076','中国历代政治得失','钱穆','生活·读书·新知三联书店',3,32.00,3,3,1,'2026-12-07 22:01:22',NULL),(77,'B0077','放宽历史的视界','黄仁宇','生活·读书·新知三联书店',3,35.00,2,2,1,'2026-12-07 22:01:22',NULL),(78,'B0078','全球通史','斯塔夫里阿诺斯','北京大学出版社',3,128.00,2,2,1,'2026-12-07 22:01:22',NULL),(79,'B0079','人类简史','尤瓦尔·赫拉利','中信出版社',3,68.00,3,3,1,'2026-12-07 22:01:22',NULL),(80,'B0080','崩溃：社会如何选择成败兴亡','贾雷德·戴蒙德','上海译文出版社',3,58.00,1,1,1,'2026-12-07 22:01:22',NULL),(81,'B0081','罗马人的故事','盐野七生','中信出版社',3,45.00,1,1,1,'2026-12-07 22:01:22',NULL),(82,'B0082','地中海史诗三部曲','罗杰·克劳利','社会科学文献出版社',3,168.00,1,1,1,'2026-12-07 22:01:22',NULL),(83,'B0083','丝绸之路：一部全新的世界史','彼得·弗兰科潘','浙江大学出版社',3,68.00,2,2,1,'2026-12-07 22:01:22',NULL),(84,'B0084','大国的兴衰','保罗·肯尼迪','中信出版社',3,58.00,1,1,1,'2026-12-07 22:01:22',NULL),(85,'B0085','中国近代史','蒋廷黻','上海古籍出版社',3,36.00,2,2,1,'2026-12-07 22:01:22',NULL),(86,'B0086','抗日战争','王树增','人民文学出版社',3,108.00,1,1,1,'2026-12-07 22:01:22',NULL),(87,'B0087','长征','王树增','人民文学出版社',3,88.00,2,2,1,'2026-12-07 22:01:22',NULL),(88,'B0088','朝鲜战争','王树增','人民文学出版社',3,78.00,1,1,1,'2026-12-07 22:01:22',NULL),(89,'B0089','曾国藩','唐浩明','人民文学出版社',3,128.00,1,1,1,'2026-12-07 22:01:22',NULL),(90,'B0090','苏东坡传','林语堂','湖南文艺出版社',3,39.00,2,2,1,'2026-12-07 22:01:22',NULL),(91,'B0091','蒋介石与现代中国','陶涵','中信出版社',3,68.00,1,1,1,'2026-12-07 22:01:22',NULL),(92,'B0092','卓有成效的管理者','彼得·德鲁克','机械工业出版社',4,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(93,'B0093','管理的实践','彼得·德鲁克','机械工业出版社',4,68.00,1,1,1,'2026-12-07 22:01:22',NULL),(94,'B0094','竞争战略','迈克尔·波特','华夏出版社',4,58.00,1,1,1,'2026-12-07 22:01:22',NULL),(95,'B0095','从优秀到卓越','吉姆·柯林斯','中信出版社',4,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(96,'B0096','基业长青','吉姆·柯林斯','中信出版社',4,48.00,1,1,1,'2026-12-07 22:01:22',NULL),(97,'B0097','影响力','罗伯特·西奥迪尼','北京联合出版公司',4,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(98,'B0098','定位','杰克·特劳特','机械工业出版社',4,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(99,'B0099','营销管理','菲利普·科特勒','中国人民大学出版社',4,128.00,1,1,1,'2026-12-07 22:01:22',NULL),(100,'B0100','经济学原理','格里高利·曼昆','北京大学出版社',4,98.00,2,2,1,'2026-12-07 22:01:22',NULL),(101,'B0101','国富论','亚当·斯密','商务印书馆',4,68.00,1,1,1,'2026-12-07 22:01:22',NULL),(102,'B0102','思考，快与慢','丹尼尔·卡尼曼','中信出版社',4,69.00,2,2,1,'2026-12-07 22:01:22',NULL),(103,'B0103','穷查理宝典','查理·芒格','中信出版社',4,88.00,1,1,1,'2026-12-07 22:01:22',NULL),(104,'B0104','原则','瑞·达利欧','中信出版社',4,98.00,2,2,1,'2026-12-07 22:01:22',NULL),(105,'B0105','金字塔原理','芭芭拉·明托','南海出版公司',4,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(106,'B0106','高效能人士的七个习惯','史蒂芬·柯维','中国青年出版社',4,39.00,3,3,1,'2026-12-07 22:01:22',NULL),(107,'B0107','物种起源','查尔斯·达尔文','商务印书馆',5,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(108,'B0108','自私的基因','理查德·道金斯','中信出版社',5,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(109,'B0109','第三种黑猩猩','贾雷德·戴蒙德','上海译文出版社',5,48.00,1,1,1,'2026-12-07 22:01:22',NULL),(110,'B0110','万物简史','比尔·布莱森','接力出版社',5,58.00,2,2,1,'2026-12-07 22:01:22',NULL),(111,'B0111','寂静的春天','蕾切尔·卡逊','上海译文出版社',5,32.00,2,2,1,'2026-12-07 22:01:22',NULL),(112,'B0112','上帝掷骰子吗','曹天元','北京联合出版公司',5,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(113,'B0113','果壳中的宇宙','史蒂芬·霍金','湖南科学技术出版社',5,38.00,2,2,1,'2026-12-07 22:01:22',NULL),(114,'B0114','宇宙简史','史蒂芬·霍金','湖南科学技术出版社',5,38.00,1,1,1,'2026-12-07 22:01:22',NULL),(115,'B0115','数学：确定性的丧失','莫里斯·克莱因','湖南科学技术出版社',5,42.00,1,1,1,'2026-12-07 22:01:22',NULL),(116,'B0116','物理世界奇遇记','乔治·伽莫夫','科学出版社',5,35.00,2,2,1,'2026-12-07 22:01:22',NULL),(117,'B0117','从一到无穷大','乔治·伽莫夫','科学出版社',5,45.00,2,2,1,'2026-12-07 22:01:22',NULL),(118,'B0118','昆虫记','让-亨利·法布尔','人民文学出版社',5,49.00,2,2,1,'2026-12-07 22:01:22',NULL),(119,'B0119','血液的故事','比尔·海斯','生活·读书·新知三联书店',5,32.00,1,1,1,'2026-12-07 22:01:22',NULL),(120,'B0120','C 程序设计语言','Brian W. Kernighan','机械工业出版社',1,30.00,2,2,1,'2026-12-07 22:01:22',NULL);
/*!40000 ALTER TABLE `t_book` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_borrow`
--

DROP TABLE IF EXISTS `t_borrow`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_borrow` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `book_id` bigint unsigned NOT NULL COMMENT '图书编号',
  `reader_id` bigint unsigned NOT NULL COMMENT '读者编号',
  `borrow_time` datetime NOT NULL COMMENT '借出时间',
  `due_time` datetime NOT NULL COMMENT '应还时间',
  `return_time` datetime DEFAULT NULL COMMENT '归还时间',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '状态：0借出 1已还 2逾期',
  `fine_amount` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT '罚金',
  `operator_id` bigint unsigned DEFAULT NULL COMMENT '经办人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  KEY `idx_borrow_book` (`book_id`),
  KEY `idx_borrow_reader` (`reader_id`),
  KEY `idx_borrow_status` (`status`),
  KEY `idx_borrow_due` (`due_time`),
  KEY `fk_borrow_operator` (`operator_id`),
  CONSTRAINT `fk_borrow_book` FOREIGN KEY (`book_id`) REFERENCES `t_book` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_borrow_operator` FOREIGN KEY (`operator_id`) REFERENCES `t_user` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_borrow_reader` FOREIGN KEY (`reader_id`) REFERENCES `t_reader` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='借阅记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_borrow`
--

LOCK TABLES `t_borrow` WRITE;
/*!40000 ALTER TABLE `t_borrow` DISABLE KEYS */;
INSERT INTO `t_borrow` VALUES (1,1,1,'2026-12-06 20:52:22','2027-01-05 20:52:22',NULL,0,0.00,1,'2026-12-09 20:52:22',NULL),(2,3,2,'2026-11-29 20:52:22','2026-12-29 20:52:22',NULL,0,0.00,1,'2026-12-09 20:52:22',NULL),(3,5,3,'2026-10-30 20:52:22','2026-11-29 20:52:22','2026-11-27 20:52:22',1,0.00,1,'2026-12-09 20:52:22','2026-12-09 20:52:22'),(4,7,4,'2026-11-04 20:52:22','2026-12-04 20:52:22',NULL,2,2.50,1,'2026-12-09 20:52:22',NULL),(5,10,5,'2026-11-06 20:52:22','2026-12-06 20:52:22',NULL,2,1.50,1,'2026-12-09 20:52:22',NULL);
/*!40000 ALTER TABLE `t_borrow` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_category`
--

DROP TABLE IF EXISTS `t_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_category` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `code` varchar(20) NOT NULL COMMENT '分类编码',
  `name` varchar(50) NOT NULL COMMENT '分类名称',
  `description` varchar(200) DEFAULT NULL COMMENT '分类说明',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：1启用 0停用',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_category_code` (`code`),
  KEY `idx_category_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='图书分类表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_category`
--

LOCK TABLES `t_category` WRITE;
/*!40000 ALTER TABLE `t_category` DISABLE KEYS */;
INSERT INTO `t_category` VALUES (1,'C001','计算机','计算机与信息技术类图书',1,'2026-12-07 21:18:49',NULL),(2,'C002','文学','中外文学作品',1,'2026-12-07 21:18:49',NULL),(3,'C003','历史','历史与人物传记',1,'2026-12-07 21:18:49',NULL),(4,'C004','管理','经济与管理类图书',1,'2026-12-07 21:18:49',NULL),(5,'C005','科普','自然科学普及读物',1,'2026-12-07 21:18:49',NULL);
/*!40000 ALTER TABLE `t_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_fine`
--

DROP TABLE IF EXISTS `t_fine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_fine` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `borrow_id` bigint unsigned NOT NULL COMMENT '借阅记录编号',
  `reader_id` bigint unsigned NOT NULL COMMENT '读者编号',
  `amount` decimal(10,2) NOT NULL COMMENT '罚金金额',
  `reason` varchar(200) NOT NULL COMMENT '罚金原因',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '状态：0未缴 1已缴',
  `pay_time` datetime DEFAULT NULL COMMENT '缴纳时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  KEY `idx_fine_borrow` (`borrow_id`),
  KEY `idx_fine_reader` (`reader_id`),
  KEY `idx_fine_status` (`status`),
  CONSTRAINT `fk_fine_borrow` FOREIGN KEY (`borrow_id`) REFERENCES `t_borrow` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_fine_reader` FOREIGN KEY (`reader_id`) REFERENCES `t_reader` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='罚金表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_fine`
--

LOCK TABLES `t_fine` WRITE;
/*!40000 ALTER TABLE `t_fine` DISABLE KEYS */;
INSERT INTO `t_fine` VALUES (1,4,4,2.50,'逾期未还自动生成',0,NULL,'2026-12-09 20:52:22',NULL),(2,5,5,1.50,'逾期未还自动生成',0,NULL,'2026-12-09 20:52:22',NULL);
/*!40000 ALTER TABLE `t_fine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_reader`
--

DROP TABLE IF EXISTS `t_reader`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_reader` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `reader_no` varchar(32) NOT NULL COMMENT '读者证号',
  `name` varchar(32) NOT NULL COMMENT '姓名',
  `gender` tinyint NOT NULL DEFAULT '1' COMMENT '性别：1男 2女',
  `phone` varchar(20) NOT NULL COMMENT '手机号',
  `email` varchar(80) DEFAULT NULL COMMENT '邮箱',
  `reader_type` tinyint NOT NULL DEFAULT '1' COMMENT '类型：1学生 2教师',
  `max_borrow` int NOT NULL DEFAULT '3' COMMENT '最大可借册数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：1正常 0挂失',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_reader_no` (`reader_no`),
  KEY `idx_reader_name` (`name`),
  KEY `idx_reader_phone` (`phone`),
  KEY `idx_reader_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='读者表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_reader`
--

LOCK TABLES `t_reader` WRITE;
/*!40000 ALTER TABLE `t_reader` DISABLE KEYS */;
INSERT INTO `t_reader` VALUES (1,'R2026001','陈思远',1,'13910000001',NULL,1,3,1,'2026-12-09 15:33:38',NULL),(2,'R2026002','林晓雨',2,'13910000002',NULL,1,3,1,'2026-12-09 15:33:38',NULL),(3,'R2026003','周子墨',1,'13910000003',NULL,1,3,1,'2026-12-09 15:33:38',NULL),(4,'R2026004','高文博',1,'13910000004',NULL,2,10,1,'2026-12-09 15:33:38',NULL),(5,'R2026005','苏雅琴',2,'13910000005',NULL,2,10,1,'2026-12-09 15:33:38',NULL),(6,'R2026006','许一鸣',1,'13910000006','',1,3,0,'2026-12-09 15:33:38','2026-12-09 15:36:38'),(7,'R000019','孟小舟',1,'13911110001',NULL,1,3,1,'2026-12-09 15:35:02',NULL),(9,'R000021','严寒下',1,'17633237310',NULL,1,3,1,'2026-12-09 15:57:17',NULL);
/*!40000 ALTER TABLE `t_reader` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `t_user`
--

DROP TABLE IF EXISTS `t_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_user` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(32) NOT NULL COMMENT '登录账号',
  `password` varchar(64) NOT NULL COMMENT '密文密码',
  `salt` varchar(32) NOT NULL COMMENT '密码盐',
  `real_name` varchar(32) NOT NULL COMMENT '姓名',
  `id_card` varchar(18) DEFAULT NULL COMMENT '身份证号',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(80) DEFAULT NULL COMMENT '邮箱',
  `role` tinyint NOT NULL DEFAULT '1' COMMENT '角色：0管理员 1读者',
  `reader_id` bigint unsigned DEFAULT NULL COMMENT '绑定读者档案',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：1启用 0停用',
  `fail_count` int NOT NULL DEFAULT '0' COMMENT '连续失败次数',
  `lock_until` datetime DEFAULT NULL COMMENT '锁定截止时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_username` (`username`),
  UNIQUE KEY `uk_user_email` (`email`),
  UNIQUE KEY `uk_user_id_card` (`id_card`),
  UNIQUE KEY `uk_user_phone` (`phone`),
  UNIQUE KEY `uk_user_reader` (`reader_id`),
  KEY `idx_user_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `t_user`
--

LOCK TABLES `t_user` WRITE;
/*!40000 ALTER TABLE `t_user` DISABLE KEYS */;
INSERT INTO `t_user` VALUES (1,'admin','fa03aefffd6591a534c6af414049c6031f019710f44c200487e58dd08685bf39','f9a81477552594c7','系统管理员',NULL,NULL,NULL,0,NULL,1,0,NULL,'2026-12-07 21:18:49','2026-12-09 20:47:06'),(19,'reader001','724dd7713a699063fc1e91afa0ba56d24b7b9333ca9a997ac793db5710d6a6d9','746cec3c8d2f60ed','孟小舟','110105199508080034','13911110001',NULL,1,7,1,0,NULL,'2026-12-09 15:35:02','2026-12-09 20:45:47'),(21,'yanhanx','e85c1be5c89669890b74318630995055ff30a2b9c6a4fd07ffcd1eb12343878b','2785bfd00d41b1d6','严寒下','130182200610263939','17633237310',NULL,1,9,1,0,NULL,'2026-12-09 15:57:17','2026-12-09 20:49:37');
/*!40000 ALTER TABLE `t_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'library_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-09 20:53:41
