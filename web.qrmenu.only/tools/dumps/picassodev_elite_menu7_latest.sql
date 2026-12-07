-- Picasso PRODUCTION SEED database
-- Source: picassodev cleaned clone (picassoseed)
-- Generated: 2026-11-30 09:53:50
-- Contents: full schema + basic settings/dictionaries/users
--           ONLY menu=7 (Elite) + its goods/groups/qrmenu
--           transactional tables empty (orders, store docs, cash ops, logs)
-- Restore:
--   mysql --default-character-set=utf8mb4 -u... -p -e "CREATE DATABASE IF NOT EXISTS YOURDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
--   mysql --default-character-set=utf8mb4 -u... -p YOURDB < this_file.sql
-- Media:
--   unzip picassodev_elite_menu7_media_latest.zip into site/media/qrmenu/
/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.15-MariaDB, for Win64 (AMD64)
--
-- Host: 127.0.0.1    Database: picassoseed
-- ------------------------------------------------------
-- Server version	10.11.15-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `a_calc_price`
--

DROP TABLE IF EXISTS `a_calc_price`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_calc_price` (
  `f_id` char(36) NOT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_price2` decimal(14,2) DEFAULT NULL,
  `f_margin` decimal(14,2) DEFAULT NULL,
  `f_final_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_calc_price`
--

LOCK TABLES `a_calc_price` WRITE;
/*!40000 ALTER TABLE `a_calc_price` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_calc_price` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_comments`
--

DROP TABLE IF EXISTS `a_comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_comments` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_comments`
--

LOCK TABLES `a_comments` WRITE;
/*!40000 ALTER TABLE `a_comments` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_comments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_complectation_additions`
--

DROP TABLE IF EXISTS `a_complectation_additions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_complectation_additions` (
  `f_id` char(36) NOT NULL,
  `f_header` char(36) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_amount` float DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_complectation_additions`
--

LOCK TABLES `a_complectation_additions` WRITE;
/*!40000 ALTER TABLE `a_complectation_additions` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_complectation_additions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_header`
--

DROP TABLE IF EXISTS `a_header`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header` (
  `f_id` char(36) NOT NULL,
  `f_userId` varchar(32) DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_type` int(11) DEFAULT NULL,
  `f_operator` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_createDate` date DEFAULT NULL,
  `f_createTime` time DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_amount` decimal(14,2) DEFAULT NULL,
  `f_comment` varchar(512) DEFAULT NULL,
  `f_payment` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_paid` decimal(14,2) DEFAULT NULL,
  `f_currency` int(11) DEFAULT NULL,
  `f_body` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_body`)),
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_working_session` int(11) DEFAULT NULL,
  `f_sessionid` char(50) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_date` (`f_date`),
  KEY `fk_operator_idx` (`f_operator`),
  KEY `fk_type_idx` (`f_type`),
  KEY `id_partner` (`f_partner`),
  KEY `f_currency` (`f_currency`) USING BTREE,
  KEY `fk_aheader_state` (`f_state`),
  CONSTRAINT `fk_aheader_state` FOREIGN KEY (`f_state`) REFERENCES `a_state` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_operator` FOREIGN KEY (`f_operator`) REFERENCES `s_user` (`f_id`),
  CONSTRAINT `fk_type` FOREIGN KEY (`f_type`) REFERENCES `a_type` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header`
--

LOCK TABLES `a_header` WRITE;
/*!40000 ALTER TABLE `a_header` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER a_header_trigger_bi 
BEFORE INSERT ON a_header
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER a_header_trigger_bu 
BEFORE UPDATE ON a_header
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `a_header_cash`
--

DROP TABLE IF EXISTS `a_header_cash`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header_cash` (
  `f_id` char(36) NOT NULL,
  `f_cashin` int(11) DEFAULT NULL,
  `f_cashout` int(11) DEFAULT NULL,
  `f_related` int(11) DEFAULT NULL,
  `f_storedoc` char(36) DEFAULT NULL,
  `f_oheader` char(36) DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`),
  KEY `idx_hc_storedoc` (`f_storedoc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header_cash`
--

LOCK TABLES `a_header_cash` WRITE;
/*!40000 ALTER TABLE `a_header_cash` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header_cash` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER a_header_cash_trigger_bi 
BEFORE INSERT ON a_header_cash
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER a_store_draft_trigger_bi 
BEFORE INSERT ON a_header_cash
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER a_header_cash_trigger_bu 
BEFORE UPDATE ON a_header_cash
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `a_header_paid`
--

DROP TABLE IF EXISTS `a_header_paid`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header_paid` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header_paid`
--

LOCK TABLES `a_header_paid` WRITE;
/*!40000 ALTER TABLE `a_header_paid` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header_paid` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_header_payment`
--

DROP TABLE IF EXISTS `a_header_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header_payment` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header_payment`
--

LOCK TABLES `a_header_payment` WRITE;
/*!40000 ALTER TABLE `a_header_payment` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header_payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_header_shop2partner`
--

DROP TABLE IF EXISTS `a_header_shop2partner`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header_shop2partner` (
  `f_id` char(36) NOT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_accept` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_ahsh` (`f_accept`,`f_store`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header_shop2partner`
--

LOCK TABLES `a_header_shop2partner` WRITE;
/*!40000 ALTER TABLE `a_header_shop2partner` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header_shop2partner` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_header_shop2partneraccept`
--

DROP TABLE IF EXISTS `a_header_shop2partneraccept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header_shop2partneraccept` (
  `f_id` char(36) NOT NULL,
  `f_datetime` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header_shop2partneraccept`
--

LOCK TABLES `a_header_shop2partneraccept` WRITE;
/*!40000 ALTER TABLE `a_header_shop2partneraccept` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header_shop2partneraccept` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_header_sr`
--

DROP TABLE IF EXISTS `a_header_sr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header_sr` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_rec` char(36) DEFAULT NULL,
  `f_dish` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_dish_qty` decimal(12,3) DEFAULT NULL,
  `f_goods_qty` decimal(12,3) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header_sr`
--

LOCK TABLES `a_header_sr` WRITE;
/*!40000 ALTER TABLE `a_header_sr` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header_sr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_header_store`
--

DROP TABLE IF EXISTS `a_header_store`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_header_store` (
  `f_id` char(36) NOT NULL,
  `f_useraccept` int(11) DEFAULT NULL,
  `f_userpass` int(11) DEFAULT NULL,
  `f_invoice` tinytext DEFAULT NULL,
  `f_invoicedate` date DEFAULT NULL,
  `f_reason` int(11) DEFAULT NULL,
  `f_storein` int(11) DEFAULT NULL,
  `f_storeout` int(11) DEFAULT NULL,
  `f_baseonsale` int(11) DEFAULT NULL,
  `f_cashuuid` char(36) DEFAULT NULL,
  `f_complectation` int(11) DEFAULT NULL,
  `f_complectationqty` decimal(14,3) DEFAULT NULL,
  `f_mobilestore` int(11) DEFAULT NULL,
  `f_saleuuid` tinytext DEFAULT NULL,
  `f_body` longtext DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`),
  KEY `idx_saleuuid` (`f_saleuuid`(255)),
  KEY `f_saleuuid_storeout` (`f_saleuuid`(255),`f_storeout`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_header_store`
--

LOCK TABLES `a_header_store` WRITE;
/*!40000 ALTER TABLE `a_header_store` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_header_store` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_reason`
--

DROP TABLE IF EXISTS `a_reason`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_reason` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_reason`
--

LOCK TABLES `a_reason` WRITE;
/*!40000 ALTER TABLE `a_reason` DISABLE KEYS */;
INSERT INTO `a_reason` (`f_id`, `f_name`) VALUES (1,'Ձեռք բերում'),
(2,'Տեղաշարժ'),
(3,'Դուրս գրում'),
(4,'Վաճառք'),
(5,'Կորուստ'),
(6,'Ավելցուկ'),
(7,'Թափոն'),
(8,'Կոմպլեկտավորում'),
(9,'Հետ վերադարձ'),
(10,'Ապակոմպլեկտավորում');
/*!40000 ALTER TABLE `a_reason` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_result`
--

DROP TABLE IF EXISTS `a_result`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_result` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_timestamp` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_done` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `f_elapsed` int(11) DEFAULT NULL,
  `f_session` char(36) DEFAULT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_request` longtext DEFAULT NULL,
  `f_result` longtext DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_session` (`f_session`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_result`
--

LOCK TABLES `a_result` WRITE;
/*!40000 ALTER TABLE `a_result` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_result` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_state`
--

DROP TABLE IF EXISTS `a_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_state` (
  `f_id` int(11) NOT NULL DEFAULT 0,
  `f_name` varchar(128) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_state`
--

LOCK TABLES `a_state` WRITE;
/*!40000 ALTER TABLE `a_state` DISABLE KEYS */;
INSERT INTO `a_state` (`f_id`, `f_name`) VALUES (1,'Գրանցված'),
(2,'Սևագիր');
/*!40000 ALTER TABLE `a_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store`
--

DROP TABLE IF EXISTS `a_store`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store` (
  `f_id` char(36) NOT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_type` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float(12,4) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  `f_total` decimal(14,2) DEFAULT NULL,
  `f_base` char(36) DEFAULT NULL,
  `f_baseDoc` char(36) DEFAULT NULL,
  `f_reason` int(11) DEFAULT NULL,
  `f_draft` char(36) DEFAULT NULL,
  `f_qtyleft` decimal(14,4) DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`),
  KEY `fk_store_idx` (`f_store`),
  KEY `fk_goods_idx` (`f_goods`),
  KEY `idx_astore_base` (`f_base`),
  KEY `fk_store_document_idx` (`f_document`),
  KEY `fk_store_draft_idx` (`f_draft`),
  KEY `fk_astore_ftype` (`f_type`),
  KEY `idx_store_goodsstore` (`f_store`,`f_goods`),
  CONSTRAINT `fk_astore_ftype` FOREIGN KEY (`f_type`) REFERENCES `a_type_sign` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_goods` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`),
  CONSTRAINT `fk_store` FOREIGN KEY (`f_store`) REFERENCES `c_storages` (`f_id`),
  CONSTRAINT `fk_store_document` FOREIGN KEY (`f_document`) REFERENCES `a_header` (`f_id`),
  CONSTRAINT `fk_store_draft` FOREIGN KEY (`f_draft`) REFERENCES `a_store_draft` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store`
--

LOCK TABLES `a_store` WRITE;
/*!40000 ALTER TABLE `a_store` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER a_store_trigger_bi 
BEFORE INSERT ON a_store
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER a_store_trigger_bu 
BEFORE UPDATE ON a_store
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `a_store_current`
--

DROP TABLE IF EXISTS `a_store_current`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_current` (
  `f_id` char(36) DEFAULT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_originalqty` float DEFAULT NULL,
  `f_currentqty` float DEFAULT NULL,
  `f_price` float DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_current`
--

LOCK TABLES `a_store_current` WRITE;
/*!40000 ALTER TABLE `a_store_current` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_current` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_dish_waste`
--

DROP TABLE IF EXISTS `a_store_dish_waste`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_dish_waste` (
  `f_id` char(36) NOT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_dish` int(11) DEFAULT NULL,
  `f_qty` decimal(14,4) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  CONSTRAINT `a_store_dish_waste_chk_1` CHECK (json_valid(`f_data`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_dish_waste`
--

LOCK TABLES `a_store_dish_waste` WRITE;
/*!40000 ALTER TABLE `a_store_dish_waste` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_dish_waste` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_draft`
--

DROP TABLE IF EXISTS `a_store_draft`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_draft` (
  `f_id` char(36) NOT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_type` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float(12,4) DEFAULT NULL,
  `f_price` decimal(14,3) DEFAULT NULL,
  `f_total` decimal(14,2) DEFAULT NULL,
  `f_reason` int(11) DEFAULT NULL,
  `f_base` char(36) DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`),
  KEY `fk_store_draft_goods_idx` (`f_goods`),
  KEY `fk_store_draft_store_idx` (`f_store`),
  KEY `fk_store_draft_base_idx` (`f_base`),
  KEY `fk_store_draft_document` (`f_document`),
  CONSTRAINT `fk_store_draft_document` FOREIGN KEY (`f_document`) REFERENCES `a_header` (`f_id`),
  CONSTRAINT `fk_store_draft_goods` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_draft`
--

LOCK TABLES `a_store_draft` WRITE;
/*!40000 ALTER TABLE `a_store_draft` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_draft` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_inventory`
--

DROP TABLE IF EXISTS `a_store_inventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_inventory` (
  `f_id` char(36) NOT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` decimal(14,4) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  `f_total` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_si_store_idx` (`f_store`),
  KEY `fk_si_goosd_idx` (`f_goods`),
  CONSTRAINT `fk_si_goosd` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`),
  CONSTRAINT `fk_si_store` FOREIGN KEY (`f_store`) REFERENCES `c_storages` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_inventory`
--

LOCK TABLES `a_store_inventory` WRITE;
/*!40000 ALTER TABLE `a_store_inventory` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_inventory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_reserve`
--

DROP TABLE IF EXISTS `a_store_reserve`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_reserve` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_enddate` date DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_source` int(11) DEFAULT NULL,
  `f_completed` int(11) DEFAULT NULL,
  `f_completeddate` date DEFAULT NULL,
  `f_completedtime` time DEFAULT NULL,
  `f_canceled` int(11) DEFAULT NULL,
  `f_canceleddate` date DEFAULT NULL,
  `f_canceledtime` time DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_message` text DEFAULT NULL,
  `f_prepaid` float DEFAULT NULL,
  `f_prepaidcard` float DEFAULT NULL,
  `f_fiscal` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_reserve`
--

LOCK TABLES `a_store_reserve` WRITE;
/*!40000 ALTER TABLE `a_store_reserve` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_reserve` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_reserve_state`
--

DROP TABLE IF EXISTS `a_store_reserve_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_reserve_state` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_reserve_state`
--

LOCK TABLES `a_store_reserve_state` WRITE;
/*!40000 ALTER TABLE `a_store_reserve_state` DISABLE KEYS */;
INSERT INTO `a_store_reserve_state` (`f_id`, `f_name`) VALUES (1,'Ամրագրված'),
(2,'Ավարտված'),
(3,'Չեղարկված'),
(4,'Ժամկետնանց');
/*!40000 ALTER TABLE `a_store_reserve_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_sale`
--

DROP TABLE IF EXISTS `a_store_sale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_sale` (
  `f_store` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_qtyreserve` float DEFAULT NULL,
  `f_qtyprogram` float DEFAULT NULL,
  KEY `idx_store_goods` (`f_goods`,`f_store`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_sale`
--

LOCK TABLES `a_store_sale` WRITE;
/*!40000 ALTER TABLE `a_store_sale` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_sale` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_temp`
--

DROP TABLE IF EXISTS `a_store_temp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_temp` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_store` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_temp`
--

LOCK TABLES `a_store_temp` WRITE;
/*!40000 ALTER TABLE `a_store_temp` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_temp` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_store_valid`
--

DROP TABLE IF EXISTS `a_store_valid`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_store_valid` (
  `f_id` char(36) NOT NULL,
  `f_document` char(36) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_valid_doc` (`f_document`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_store_valid`
--

LOCK TABLES `a_store_valid` WRITE;
/*!40000 ALTER TABLE `a_store_valid` DISABLE KEYS */;
/*!40000 ALTER TABLE `a_store_valid` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_type`
--

DROP TABLE IF EXISTS `a_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_type` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(256) DEFAULT NULL,
  `f_counter` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_type`
--

LOCK TABLES `a_type` WRITE;
/*!40000 ALTER TABLE `a_type` DISABLE KEYS */;
INSERT INTO `a_type` (`f_id`, `f_name`, `f_counter`) VALUES (1,'Պահեստի մուտք',0),
(2,'Պահեստի ելք',0),
(3,'Պահեստի տեղաշարժ',0),
(4,'Պահեստի մնացորդ',NULL),
(5,'Դրամարկղ',402539),
(6,'Կոմպլեկտավորում',0),
(7,'Աշխատավարձ',1),
(8,'Ապակոմպլեկտավորում',0),
(9,'Վաճառքի մուտք',0),
(10,'Վաճառք',0);
/*!40000 ALTER TABLE `a_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `a_type_sign`
--

DROP TABLE IF EXISTS `a_type_sign`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `a_type_sign` (
  `f_id` int(11) NOT NULL,
  `f_name` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `a_type_sign`
--

LOCK TABLES `a_type_sign` WRITE;
/*!40000 ALTER TABLE `a_type_sign` DISABLE KEYS */;
INSERT INTO `a_type_sign` (`f_id`, `f_name`) VALUES (-1,'Ելք'),
(1,'Մուտք');
/*!40000 ALTER TABLE `a_type_sign` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_clients`
--

DROP TABLE IF EXISTS `ararix_clients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_clients` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_country_code` varchar(8) NOT NULL DEFAULT '+374',
  `f_phone` varchar(32) NOT NULL,
  `f_name` varchar(128) DEFAULT NULL,
  `f_email` varchar(128) DEFAULT NULL,
  `f_password_hash` varchar(255) DEFAULT NULL,
  `f_locale` varchar(8) NOT NULL DEFAULT 'en',
  `f_status` int(11) NOT NULL DEFAULT 1,
  `f_avatar_url` varchar(255) DEFAULT NULL,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  `f_updated` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_ararix_clients_phone` (`f_country_code`,`f_phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_clients`
--

LOCK TABLES `ararix_clients` WRITE;
/*!40000 ALTER TABLE `ararix_clients` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_clients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_faq`
--

DROP TABLE IF EXISTS `ararix_faq`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_faq` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_sort` int(11) NOT NULL DEFAULT 0,
  `f_active` int(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_faq`
--

LOCK TABLES `ararix_faq` WRITE;
/*!40000 ALTER TABLE `ararix_faq` DISABLE KEYS */;
INSERT INTO `ararix_faq` (`f_id`, `f_sort`, `f_active`) VALUES (1,1,1),
(2,2,1),
(3,3,1);
/*!40000 ALTER TABLE `ararix_faq` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_faq_tr`
--

DROP TABLE IF EXISTS `ararix_faq_tr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_faq_tr` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_faq_id` int(11) NOT NULL,
  `f_lang` varchar(8) NOT NULL,
  `f_question` varchar(512) NOT NULL,
  `f_answer` text NOT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_ararix_faq_tr` (`f_faq_id`,`f_lang`),
  CONSTRAINT `fk_ararix_faq_tr` FOREIGN KEY (`f_faq_id`) REFERENCES `ararix_faq` (`f_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_faq_tr`
--

LOCK TABLES `ararix_faq_tr` WRITE;
/*!40000 ALTER TABLE `ararix_faq_tr` DISABLE KEYS */;
INSERT INTO `ararix_faq_tr` (`f_id`, `f_faq_id`, `f_lang`, `f_question`, `f_answer`) VALUES (1,1,'en','Who are the couriers','Our couriers are trained partners who deliver your orders safely and on time.'),
(2,1,'ru','Кто такие курьеры','Наши курьеры — обученные партнёры, которые доставляют заказы безопасно и вовремя.'),
(3,1,'hy','Ովքե՞ր են առաքիչները','Մեր առաքիչները վերապատրաստված գործընկերներ են, ովքեր ապահով և ժամանակին առաքում են ձեր պատվերները։'),
(4,2,'en','How much does it cost','Delivery cost depends on distance and order size. The exact amount is shown before checkout.'),
(5,2,'ru','Сколько это стоит','Стоимость доставки зависит от расстояния и размера заказа. Точная сумма видна перед оплатой.'),
(6,2,'hy','Որքա՞ն է արժե','Առաքման արժեքը կախված է հեռավորությունից և պատվերի չափից։ Ճշգրիտ գումարը երևում է վճարումից առաջ։'),
(7,3,'en','How to change my phone number','Open Profile, Account, then Phone number and verify the new number with an OTP code.'),
(8,3,'ru','Как сменить номер телефона','Откройте Профиль, Аккаунт, затем Номер телефона и подтвердите новый номер кодом OTP.'),
(9,3,'hy','Ինչպե՞ս փոխել հեռախոսահամարը','Բացեք Պրոֆիլը, Հաշիվը, ապա Հեռախոսահամարը և հաստատեք նոր համարը OTP կոդով։');
/*!40000 ALTER TABLE `ararix_faq_tr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_goods_country`
--

DROP TABLE IF EXISTS `ararix_goods_country`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_goods_country` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(128) NOT NULL,
  `f_sort` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_goods_country`
--

LOCK TABLES `ararix_goods_country` WRITE;
/*!40000 ALTER TABLE `ararix_goods_country` DISABLE KEYS */;
INSERT INTO `ararix_goods_country` (`f_id`, `f_name`, `f_sort`) VALUES (1,'Asian',1),
(2,'Caucasus',2),
(3,'Europian',3),
(4,'Mexican',4),
(5,'Japan',5);
/*!40000 ALTER TABLE `ararix_goods_country` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_goods_groups`
--

DROP TABLE IF EXISTS `ararix_goods_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_goods_groups` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(128) NOT NULL,
  `f_image_url` varchar(255) DEFAULT NULL,
  `f_sort` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_goods_groups`
--

LOCK TABLES `ararix_goods_groups` WRITE;
/*!40000 ALTER TABLE `ararix_goods_groups` DISABLE KEYS */;
INSERT INTO `ararix_goods_groups` (`f_id`, `f_name`, `f_image_url`, `f_sort`) VALUES (1,'Բուրգեր',NULL,1),
(2,'Պիցցա',NULL,2),
(3,'Սուշի',NULL,3),
(4,'Սթեյք',NULL,4),
(5,'BBQ',NULL,5),
(6,'Ծովամթերք',NULL,6),
(7,'Ֆասթֆուդ',NULL,7),
(8,'Street Food',NULL,8),
(9,'Վեգան',NULL,9),
(10,'Վեգետարիանական',NULL,10),
(11,'Առողջ սնունդ',NULL,11),
(12,'Դեսերտներ / Հացաբուլկեղեն',NULL,12),
(13,'Սրճարան / Coffee & Dessert',NULL,13);
/*!40000 ALTER TABLE `ararix_goods_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_goods_groups_tr`
--

DROP TABLE IF EXISTS `ararix_goods_groups_tr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_goods_groups_tr` (
  `f_group_id` int(11) NOT NULL,
  `f_lang` varchar(8) NOT NULL,
  `f_name` varchar(255) NOT NULL,
  PRIMARY KEY (`f_group_id`,`f_lang`),
  KEY `idx_ararix_goods_groups_tr_lang` (`f_lang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_goods_groups_tr`
--

LOCK TABLES `ararix_goods_groups_tr` WRITE;
/*!40000 ALTER TABLE `ararix_goods_groups_tr` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_goods_groups_tr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_menu`
--

DROP TABLE IF EXISTS `ararix_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_menu` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_restaurant_id` int(11) NOT NULL,
  `f_group_id` int(11) NOT NULL,
  `f_name` varchar(128) NOT NULL,
  `f_description` text DEFAULT NULL,
  `f_price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `f_image_url` varchar(255) DEFAULT NULL,
  `f_state` tinyint(4) NOT NULL DEFAULT 1,
  `f_sort` int(11) NOT NULL DEFAULT 0,
  `f_source_goods_id` int(11) DEFAULT NULL,
  `f_source_db` varchar(64) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`),
  KEY `idx_ararix_menu_rest_state` (`f_restaurant_id`,`f_state`),
  KEY `idx_ararix_menu_group` (`f_group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_menu`
--

LOCK TABLES `ararix_menu` WRITE;
/*!40000 ALTER TABLE `ararix_menu` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_menu_tr`
--

DROP TABLE IF EXISTS `ararix_menu_tr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_menu_tr` (
  `f_menu_id` int(11) NOT NULL,
  `f_lang` varchar(8) NOT NULL,
  `f_name` varchar(255) NOT NULL,
  `f_description` text DEFAULT NULL,
  PRIMARY KEY (`f_menu_id`,`f_lang`),
  KEY `idx_ararix_menu_tr_lang` (`f_lang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_menu_tr`
--

LOCK TABLES `ararix_menu_tr` WRITE;
/*!40000 ALTER TABLE `ararix_menu_tr` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_menu_tr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_otp`
--

DROP TABLE IF EXISTS `ararix_otp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_otp` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_country_code` varchar(8) NOT NULL,
  `f_phone` varchar(32) NOT NULL,
  `f_code` varchar(8) NOT NULL,
  `f_channel` varchar(16) NOT NULL DEFAULT 'sms',
  `f_purpose` varchar(32) NOT NULL DEFAULT 'login',
  `f_expires_at` datetime NOT NULL,
  `f_used` int(11) NOT NULL DEFAULT 0,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`f_id`),
  KEY `idx_ararix_otp_phone` (`f_country_code`,`f_phone`,`f_used`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_otp`
--

LOCK TABLES `ararix_otp` WRITE;
/*!40000 ALTER TABLE `ararix_otp` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_otp` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_payment_cards`
--

DROP TABLE IF EXISTS `ararix_payment_cards`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_payment_cards` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_client_id` int(11) NOT NULL,
  `f_brand` varchar(32) NOT NULL DEFAULT 'card',
  `f_last4` varchar(4) NOT NULL,
  `f_holder` varchar(128) DEFAULT NULL,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`f_id`),
  KEY `idx_ararix_cards_client` (`f_client_id`),
  CONSTRAINT `fk_ararix_cards_client` FOREIGN KEY (`f_client_id`) REFERENCES `ararix_clients` (`f_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_payment_cards`
--

LOCK TABLES `ararix_payment_cards` WRITE;
/*!40000 ALTER TABLE `ararix_payment_cards` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_payment_cards` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_restaurant_groups`
--

DROP TABLE IF EXISTS `ararix_restaurant_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_restaurant_groups` (
  `f_restaurant_id` int(11) NOT NULL,
  `f_group_id` int(11) NOT NULL,
  `f_sort` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_restaurant_id`,`f_group_id`),
  KEY `idx_ararix_rg_group` (`f_group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_restaurant_groups`
--

LOCK TABLES `ararix_restaurant_groups` WRITE;
/*!40000 ALTER TABLE `ararix_restaurant_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_restaurant_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_restaurant_nationality`
--

DROP TABLE IF EXISTS `ararix_restaurant_nationality`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_restaurant_nationality` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(128) NOT NULL,
  `f_sort` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_restaurant_nationality`
--

LOCK TABLES `ararix_restaurant_nationality` WRITE;
/*!40000 ALTER TABLE `ararix_restaurant_nationality` DISABLE KEYS */;
INSERT INTO `ararix_restaurant_nationality` (`f_id`, `f_name`, `f_sort`) VALUES (1,'Չինական',1),
(2,'Ճապոնական',2),
(3,'Հնդկական',3),
(4,'Եվրոպական',4),
(5,'Իտալական',5),
(6,'Հայկական',6),
(7,'Վրացական',7),
(8,'Լիբանանյան',8),
(9,'Արաբական',9),
(10,'Թուրքական',10),
(11,'Պարսկական',11),
(12,'Միջերկրածովյան',12),
(13,'Ամերիկյան',13),
(14,'Մեքսիկական',14);
/*!40000 ALTER TABLE `ararix_restaurant_nationality` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_restaurants`
--

DROP TABLE IF EXISTS `ararix_restaurants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_restaurants` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(128) NOT NULL,
  `f_score` int(11) NOT NULL DEFAULT 0,
  `f_location` point DEFAULT NULL,
  `f_image_url` varchar(255) DEFAULT NULL,
  `f_logo_url` varchar(255) DEFAULT NULL,
  `f_category` varchar(128) DEFAULT NULL,
  `f_nationality_id` int(11) DEFAULT NULL,
  `f_eta_min` int(11) NOT NULL DEFAULT 55,
  `f_db` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_ararix_restaurants_nationality` (`f_nationality_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_restaurants`
--

LOCK TABLES `ararix_restaurants` WRITE;
/*!40000 ALTER TABLE `ararix_restaurants` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_restaurants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ararix_sessions`
--

DROP TABLE IF EXISTS `ararix_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ararix_sessions` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_client_id` int(11) NOT NULL,
  `f_token` char(36) NOT NULL,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  `f_expires_at` datetime DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_ararix_sessions_token` (`f_token`),
  KEY `idx_ararix_sessions_client` (`f_client_id`),
  CONSTRAINT `fk_ararix_sessions_client` FOREIGN KEY (`f_client_id`) REFERENCES `ararix_clients` (`f_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ararix_sessions`
--

LOCK TABLES `ararix_sessions` WRITE;
/*!40000 ALTER TABLE `ararix_sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `ararix_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `as_convert`
--

DROP TABLE IF EXISTS `as_convert`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `as_convert` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_asdbid` int(11) DEFAULT NULL,
  `f_table` varchar(32) DEFAULT NULL,
  `f_tableid` int(11) DEFAULT NULL,
  `f_ascode` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `as_convert`
--

LOCK TABLES `as_convert` WRITE;
/*!40000 ALTER TABLE `as_convert` DISABLE KEYS */;
/*!40000 ALTER TABLE `as_convert` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `as_list`
--

DROP TABLE IF EXISTS `as_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `as_list` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_connectionstring` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `as_list`
--

LOCK TABLES `as_list` WRITE;
/*!40000 ALTER TABLE `as_list` DISABLE KEYS */;
/*!40000 ALTER TABLE `as_list` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `async_job`
--

DROP TABLE IF EXISTS `async_job`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `async_job` (
  `f_id` char(36) NOT NULL,
  `f_type` varchar(32) NOT NULL,
  `f_user` int(11) NOT NULL DEFAULT 0,
  `f_status` tinyint(4) NOT NULL DEFAULT 0,
  `f_params` longtext DEFAULT NULL,
  `f_result` longtext DEFAULT NULL,
  `f_error` text DEFAULT NULL,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  `f_started` datetime DEFAULT NULL,
  `f_finished` datetime DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_async_job_user` (`f_user`,`f_created`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `async_job`
--

LOCK TABLES `async_job` WRITE;
/*!40000 ALTER TABLE `async_job` DISABLE KEYS */;
/*!40000 ALTER TABLE `async_job` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_accumulate_cards`
--

DROP TABLE IF EXISTS `b_accumulate_cards`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_accumulate_cards` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_code` varchar(64) DEFAULT NULL,
  `f_client` int(11) DEFAULT NULL,
  `f_value` float DEFAULT NULL,
  `f_datestart` date DEFAULT NULL,
  `f_dateend` date DEFAULT NULL,
  `f_number` varchar(16) DEFAULT NULL,
  `f_active` int(11) DEFAULT 1,
  PRIMARY KEY (`f_id`),
  KEY `idx_accumulate_cards_code` (`f_code`)
) ENGINE=InnoDB AUTO_INCREMENT=32 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_accumulate_cards`
--

LOCK TABLES `b_accumulate_cards` WRITE;
/*!40000 ALTER TABLE `b_accumulate_cards` DISABLE KEYS */;
INSERT INTO `b_accumulate_cards` (`f_id`, `f_code`, `f_client`, `f_value`, `f_datestart`, `f_dateend`, `f_number`, `f_active`) VALUES (30,'111100012',22,10,'2026-02-28','2036-02-26','00012',1),
(31,'11110002',217,0.2,'2026-03-07','2028-12-01',NULL,1);
/*!40000 ALTER TABLE `b_accumulate_cards` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_accumulate_ops`
--

DROP TABLE IF EXISTS `b_accumulate_ops`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_accumulate_ops` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_card_id` int(11) DEFAULT NULL,
  `f_order_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_amount` decimal(14,2) DEFAULT NULL,
  `f_op_type` varchar(16) DEFAULT NULL,
  `f_percent` float DEFAULT NULL,
  `f_date` datetime DEFAULT current_timestamp(),
  `f_comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_accumulate_ops_card` (`f_card_id`),
  KEY `idx_accumulate_ops_order` (`f_order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_accumulate_ops`
--

LOCK TABLES `b_accumulate_ops` WRITE;
/*!40000 ALTER TABLE `b_accumulate_ops` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_accumulate_ops` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_car`
--

DROP TABLE IF EXISTS `b_car`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_car` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_car` int(11) DEFAULT NULL,
  `f_costumer` int(11) DEFAULT NULL,
  `f_govnumber` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_car`
--

LOCK TABLES `b_car` WRITE;
/*!40000 ALTER TABLE `b_car` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_car` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_card_types`
--

DROP TABLE IF EXISTS `b_card_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_card_types` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(255) DEFAULT NULL,
  `f_pattern` varchar(16) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_card_types`
--

LOCK TABLES `b_card_types` WRITE;
/*!40000 ALTER TABLE `b_card_types` DISABLE KEYS */;
INSERT INTO `b_card_types` (`f_id`, `f_name`, `f_pattern`) VALUES (1,'Զեղչ տոկոսով','000001'),
(2,'Զեղչ գումար',NULL),
(3,'Հաճախորդի գնումներ',NULL),
(4,'Կուտակային',NULL),
(5,'Ավտոմատ զեղչ տոկոսով',NULL),
(6,'Զեղչ հատուկ ապրանքների վրա',NULL),
(7,'Միանվագ զեղչ',NULL),
(8,'Այցեքարտ',NULL),
(9,'Կանխիկացում',NULL),
(10,'Նվեր քարտ',NULL);
/*!40000 ALTER TABLE `b_card_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_cards_discount`
--

DROP TABLE IF EXISTS `b_cards_discount`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_cards_discount` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_number` varchar(16) DEFAULT NULL,
  `f_mode` int(11) DEFAULT NULL,
  `f_value` float DEFAULT NULL,
  `f_code` text DEFAULT NULL,
  `f_client` int(11) DEFAULT NULL,
  `f_datestart` date DEFAULT NULL,
  `f_dateend` date DEFAULT NULL,
  `f_active` int(11) DEFAULT NULL,
  `f_createdby` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_bcardsdisc_client` (`f_client`)
) ENGINE=InnoDB AUTO_INCREMENT=32 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_cards_discount`
--

LOCK TABLES `b_cards_discount` WRITE;
/*!40000 ALTER TABLE `b_cards_discount` DISABLE KEYS */;
INSERT INTO `b_cards_discount` (`f_id`, `f_number`, `f_mode`, `f_value`, `f_code`, `f_client`, `f_datestart`, `f_dateend`, `f_active`, `f_createdby`) VALUES (1,'003',8,5000,'11111',178,'2025-09-16','2035-09-14',1,NULL),
(2,'0002',8,2915,'11112',15,'2025-09-17','2035-09-15',1,NULL),
(4,NULL,1,10,'000010',35,'2025-10-19','2035-10-17',1,NULL),
(5,'02',1,5,'03001',14,'2025-10-19','2035-10-17',1,NULL),
(6,NULL,1,20,'00000120',1,'2025-11-26','2035-11-24',1,NULL),
(11,'001',8,2915,'0005017835',13,'2025-10-03','2035-10-01',1,NULL),
(12,'013',8,2915,'0004999519',14,'2025-10-17','2025-11-30',1,NULL),
(13,'014',8,2915,'0005045349',15,'2025-11-13','2025-12-27',1,NULL),
(14,'015',8,2915,'0004958977',16,'2025-12-06','2026-01-19',1,NULL),
(15,'016',8,2915,'0004995269',17,'2025-12-22','2026-02-04',1,NULL),
(16,'017',8,2915,'0005051960',18,'2025-12-12','2026-01-25',1,NULL),
(17,'018',8,2915,'0005078765',19,'2025-12-17','2026-01-30',1,NULL),
(18,'019',8,2915,'0005014934',20,'2025-11-03','2025-12-17',1,NULL),
(19,'020',8,2915,'0005016487',21,'2025-11-03','2025-12-17',1,NULL),
(20,'021',8,2915,'0005005998',22,'2025-11-03','2025-12-17',1,NULL),
(21,'022',8,2915,'0004996451',23,'2025-12-17','2026-01-30',1,NULL),
(22,'023',8,2915,'0004970304',24,'2025-11-03','2025-12-17',1,NULL),
(23,'024',8,2915,'0005032191',25,'2025-11-03','2025-12-17',1,NULL),
(24,'025',8,2915,'0004854157',26,'2025-12-15','2026-01-28',1,NULL),
(25,'026',8,2915,'0004972149',27,'2025-11-03','2025-12-17',1,NULL),
(26,'030',8,2915,'0005045128',28,'2025-11-14','2025-12-28',1,NULL),
(27,'027',8,2915,NULL,29,'2025-11-07','2026-01-08',1,NULL),
(28,'029',8,2915,'0004928295',30,'2025-12-01','2026-01-14',1,NULL),
(29,'028',8,2915,'0005050627',29,'2025-11-07','2025-12-21',1,NULL),
(30,'00012',4,10,'111100012',22,'2026-02-28','2036-02-26',1,NULL),
(31,NULL,4,0.2,'11110002',217,'2026-03-07','2028-12-01',1,NULL);
/*!40000 ALTER TABLE `b_cards_discount` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_clients_debts`
--

DROP TABLE IF EXISTS `b_clients_debts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_clients_debts` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_costumer` int(11) DEFAULT NULL,
  `f_order` char(36) DEFAULT NULL,
  `f_cash` char(36) DEFAULT NULL,
  `f_amount` float DEFAULT NULL,
  `f_credit` decimal(24,2) NOT NULL DEFAULT 0.00,
  `f_debit` decimal(24,2) NOT NULL DEFAULT 0.00,
  `f_govnumber` tinytext DEFAULT NULL,
  `f_storedoc` char(36) DEFAULT NULL,
  `f_currency` int(11) NOT NULL,
  `f_source` tinyint(4) DEFAULT NULL,
  `f_flag` int(11) DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_clients_debts_storedoc` (`f_storedoc`),
  KEY `idx_clients_debts_order` (`f_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_clients_debts`
--

LOCK TABLES `b_clients_debts` WRITE;
/*!40000 ALTER TABLE `b_clients_debts` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_clients_debts` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER prevent_multi_delete
BEFORE DELETE ON b_clients_debts
FOR EACH ROW
BEGIN
  IF @delete_count IS NULL THEN
    SET @delete_count = 1;
  ELSE
    SET @delete_count = @delete_count + 1;
  END IF;

  IF @delete_count > 1 THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Blocked: attempt to delete more than one row';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `b_discount_cards`
--

DROP TABLE IF EXISTS `b_discount_cards`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_discount_cards` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_code` varchar(64) DEFAULT NULL,
  `f_client` int(11) DEFAULT NULL,
  `f_value` float DEFAULT NULL,
  `f_mode` int(11) DEFAULT NULL,
  `f_datestart` date DEFAULT NULL,
  `f_dateend` date DEFAULT NULL,
  `f_number` varchar(16) DEFAULT NULL,
  `f_active` int(11) DEFAULT 1,
  PRIMARY KEY (`f_id`),
  KEY `idx_discount_cards_code` (`f_code`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_discount_cards`
--

LOCK TABLES `b_discount_cards` WRITE;
/*!40000 ALTER TABLE `b_discount_cards` DISABLE KEYS */;
INSERT INTO `b_discount_cards` (`f_id`, `f_code`, `f_client`, `f_value`, `f_mode`, `f_datestart`, `f_dateend`, `f_number`, `f_active`) VALUES (1,'11111',178,5000,8,'2025-09-16','2035-09-14','003',1),
(2,'11112',15,2915,8,'2025-09-17','2035-09-15','0002',1),
(4,'000010',35,10,1,'2025-10-19','2035-10-17',NULL,1),
(5,'03001',14,5,1,'2025-10-19','2035-10-17','02',1),
(6,'00000120',1,20,1,'2025-11-26','2035-11-24',NULL,1),
(11,'0005017835',13,2915,8,'2025-10-03','2035-10-01','001',1),
(12,'0004999519',14,2915,8,'2025-10-17','2025-11-30','013',1),
(13,'0005045349',15,2915,8,'2025-11-13','2025-12-27','014',1),
(14,'0004958977',16,2915,8,'2025-12-06','2026-01-19','015',1),
(15,'0004995269',17,2915,8,'2025-12-22','2026-02-04','016',1),
(16,'0005051960',18,2915,8,'2025-12-12','2026-01-25','017',1),
(17,'0005078765',19,2915,8,'2025-12-17','2026-01-30','018',1),
(18,'0005014934',20,2915,8,'2025-11-03','2025-12-17','019',1),
(19,'0005016487',21,2915,8,'2025-11-03','2025-12-17','020',1),
(20,'0005005998',22,2915,8,'2025-11-03','2025-12-17','021',1),
(21,'0004996451',23,2915,8,'2025-12-17','2026-01-30','022',1),
(22,'0004970304',24,2915,8,'2025-11-03','2025-12-17','023',1),
(23,'0005032191',25,2915,8,'2025-11-03','2025-12-17','024',1),
(24,'0004854157',26,2915,8,'2025-12-15','2026-01-28','025',1),
(25,'0004972149',27,2915,8,'2025-11-03','2025-12-17','026',1),
(26,'0005045128',28,2915,8,'2025-11-14','2025-12-28','030',1),
(27,NULL,29,2915,8,'2025-11-07','2026-01-08','027',1),
(28,'0004928295',30,2915,8,'2025-12-01','2026-01-14','029',1),
(29,'0005050627',29,2915,8,'2025-11-07','2025-12-21','028',1);
/*!40000 ALTER TABLE `b_discount_cards` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_discount_ops`
--

DROP TABLE IF EXISTS `b_discount_ops`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_discount_ops` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_order_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_card_id` int(11) DEFAULT NULL,
  `f_partner_id` int(11) DEFAULT NULL,
  `f_type` int(11) DEFAULT NULL,
  `f_factor` float DEFAULT NULL,
  `f_amount` decimal(14,2) DEFAULT NULL,
  `f_date` datetime DEFAULT current_timestamp(),
  `f_comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_discount_ops_order` (`f_order_id`),
  KEY `idx_discount_ops_card` (`f_card_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_discount_ops`
--

LOCK TABLES `b_discount_ops` WRITE;
/*!40000 ALTER TABLE `b_discount_ops` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_discount_ops` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_gift_card`
--

DROP TABLE IF EXISTS `b_gift_card`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_gift_card` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_code` varchar(36) DEFAULT NULL,
  `f_costumer` int(11) DEFAULT NULL,
  `f_dateregistered` date DEFAULT NULL,
  `f_datesaled` date DEFAULT NULL,
  `f_valid_until` date DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_gift_card`
--

LOCK TABLES `b_gift_card` WRITE;
/*!40000 ALTER TABLE `b_gift_card` DISABLE KEYS */;
INSERT INTO `b_gift_card` (`f_id`, `f_code`, `f_costumer`, `f_dateregistered`, `f_datesaled`, `f_valid_until`) VALUES (1,'121212212',178,'2025-09-16',NULL,NULL),
(2,'000010',22,'2025-10-17',NULL,NULL),
(3,'22110001',201,NULL,'2026-02-10','2026-03-02'),
(4,'22110002',203,NULL,'2026-02-10','2026-08-09'),
(5,'22110003',1,NULL,NULL,NULL),
(6,'22110004',1,NULL,NULL,NULL),
(7,'22110005',1,NULL,NULL,NULL),
(8,'111100012',22,'2026-02-28',NULL,NULL);
/*!40000 ALTER TABLE `b_gift_card` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_gift_card_history`
--

DROP TABLE IF EXISTS `b_gift_card_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_gift_card_history` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_card` int(11) DEFAULT NULL,
  `f_trsale` varchar(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_amount` float DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_type` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_bcardhistory_trsale` (`f_trsale`),
  CONSTRAINT `fk_bcardhistory_trsale` FOREIGN KEY (`f_trsale`) REFERENCES `o_header` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_gift_card_history`
--

LOCK TABLES `b_gift_card_history` WRITE;
/*!40000 ALTER TABLE `b_gift_card_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_gift_card_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_gift_card_ops`
--

DROP TABLE IF EXISTS `b_gift_card_ops`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_gift_card_ops` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_card_id` int(11) DEFAULT NULL,
  `f_order_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_amount` decimal(14,2) DEFAULT NULL,
  `f_op_type` varchar(16) DEFAULT NULL,
  `f_date` datetime DEFAULT current_timestamp(),
  `f_comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_gift_card_ops_card` (`f_card_id`),
  KEY `idx_gift_card_ops_order` (`f_order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_gift_card_ops`
--

LOCK TABLES `b_gift_card_ops` WRITE;
/*!40000 ALTER TABLE `b_gift_card_ops` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_gift_card_ops` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_gift_card_sale_options`
--

DROP TABLE IF EXISTS `b_gift_card_sale_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_gift_card_sale_options` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_value` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_gift_card_sale_options`
--

LOCK TABLES `b_gift_card_sale_options` WRITE;
/*!40000 ALTER TABLE `b_gift_card_sale_options` DISABLE KEYS */;
INSERT INTO `b_gift_card_sale_options` (`f_id`, `f_value`) VALUES (1,'10000,20000,30000'),
(2,'20000'),
(3,'30000');
/*!40000 ALTER TABLE `b_gift_card_sale_options` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_history`
--

DROP TABLE IF EXISTS `b_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_history` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_type` int(11) DEFAULT NULL,
  `f_card` int(11) DEFAULT NULL,
  `f_value` float DEFAULT NULL,
  `f_data` float DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_history`
--

LOCK TABLES `b_history` WRITE;
/*!40000 ALTER TABLE `b_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `b_marks`
--

DROP TABLE IF EXISTS `b_marks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `b_marks` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_active` smallint(6) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `b_marks`
--

LOCK TABLES `b_marks` WRITE;
/*!40000 ALTER TABLE `b_marks` DISABLE KEYS */;
/*!40000 ALTER TABLE `b_marks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods`
--

DROP TABLE IF EXISTS `c_goods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_type` int(11) DEFAULT NULL,
  `f_group` int(11) DEFAULT NULL,
  `f_supplier` int(11) DEFAULT NULL,
  `f_unit` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_saleprice` float DEFAULT NULL,
  `f_lastinputprice` float DEFAULT NULL,
  `f_lowlevel` float DEFAULT NULL,
  `f_group1` int(11) DEFAULT NULL,
  `f_group2` int(11) DEFAULT NULL,
  `f_group3` int(11) DEFAULT NULL,
  `f_group4` int(11) DEFAULT NULL,
  `f_saleprice2` float DEFAULT NULL,
  `f_enabled` int(11) DEFAULT NULL,
  `f_scancode` varchar(32) DEFAULT NULL,
  `f_service` int(11) DEFAULT NULL,
  `f_description` text DEFAULT NULL,
  `f_storeid` int(11) DEFAULT NULL,
  `f_wholenumber` int(11) DEFAULT NULL,
  `f_weight` float DEFAULT NULL,
  `f_storeinputbeforesale` int(11) DEFAULT NULL,
  `f_complectout` float DEFAULT NULL,
  `f_iscomplect` int(11) DEFAULT NULL,
  `f_acc` tinytext DEFAULT NULL,
  `f_price_margin` float DEFAULT NULL,
  `f_base_currency` int(11) DEFAULT NULL,
  `f_adg` tinytext DEFAULT NULL,
  `f_price_margin2` float DEFAULT NULL,
  `f_ascode` tinytext DEFAULT NULL,
  `f_weblink` tinytext DEFAULT NULL,
  `f_queue` int(11) DEFAULT NULL,
  `f_component_exit` int(11) DEFAULT NULL,
  `f_nospecial_price` int(11) DEFAULT NULL,
  `f_qtybox` float DEFAULT NULL,
  `f_candiscount` int(11) DEFAULT NULL,
  `f_fiscalname` tinytext DEFAULT NULL,
  `lu` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `f_production` int(11) DEFAULT 0,
  `f_autodiscount` varchar(16) DEFAULT NULL,
  `f_color` int(11) DEFAULT NULL,
  `f_emark_required` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  `f_store_doc` tinyint(4) NOT NULL DEFAULT 1,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `f_scancode_UNIQUE` (`f_scancode`),
  KEY `fk_group_idx` (`f_group`),
  KEY `fk_unit_idx` (`f_unit`),
  KEY `idx_goods_enabled` (`f_enabled`),
  KEY `idx_storeid` (`f_storeid`),
  KEY `idx_uk_production` (`f_production`),
  CONSTRAINT `fk_group` FOREIGN KEY (`f_group`) REFERENCES `c_groups` (`f_id`),
  CONSTRAINT `fk_unit` FOREIGN KEY (`f_unit`) REFERENCES `c_units` (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=900678 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods`
--

LOCK TABLES `c_goods` WRITE;
/*!40000 ALTER TABLE `c_goods` DISABLE KEYS */;
INSERT INTO `c_goods` (`f_id`, `f_type`, `f_group`, `f_supplier`, `f_unit`, `f_name`, `f_saleprice`, `f_lastinputprice`, `f_lowlevel`, `f_group1`, `f_group2`, `f_group3`, `f_group4`, `f_saleprice2`, `f_enabled`, `f_scancode`, `f_service`, `f_description`, `f_storeid`, `f_wholenumber`, `f_weight`, `f_storeinputbeforesale`, `f_complectout`, `f_iscomplect`, `f_acc`, `f_price_margin`, `f_base_currency`, `f_adg`, `f_price_margin2`, `f_ascode`, `f_weblink`, `f_queue`, `f_component_exit`, `f_nospecial_price`, `f_qtybox`, `f_candiscount`, `f_fiscalname`, `lu`, `f_production`, `f_autodiscount`, `f_color`, `f_emark_required`, `f_data`, `f_store_doc`) VALUES (900388,1,94,NULL,1,'ՄԱԿ ԿԱՊՈՒՉԻՆՈ',110,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,937,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900389,1,94,NULL,1,'ԳԼԱՍԵ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1066,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900390,1,94,NULL,5,'ՆԵՍԿՈՖՖԵ',12.31,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,'ՆԵՍԿՈՖՖԵ',3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,42,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900391,1,95,NULL,1,'ՍԵՎ ԹԵՅ',9.57,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,992,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900392,1,95,NULL,5,'ԿԱՆԱՉ ԹԵՅ',7.2,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,917,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900393,1,95,NULL,2,'ԽՈՏԱԲՈՒՅՍԵՐՈՎ ԹԵՅ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1174,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900394,1,95,NULL,5,'ԿԱՐԿԱԴԵ ԹԵՅ',1.13,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,962,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900395,1,95,NULL,1,'ԱՊԼԻՊԻԽԱՅՈՎ ԹԵՅ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1206,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900396,1,95,NULL,1,'ՄՐԳԱՅԻՆ ԹԵՅ',8,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1165,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900397,1,97,NULL,1,'ԿՈԿԱ-ԿՈԼԱ',199.17,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'54490086',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1398,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900398,1,97,NULL,1,'ՖԱՆՏԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'40822419',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1452,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900399,1,97,NULL,1,'ՍՊՐԱՅԴ',101.39,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'54490970',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,7,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900400,1,97,NULL,1,'ՋԵՐՄՈՒԿ 0,5Լ',120,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4850013000315',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1475,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900401,1,97,NULL,1,'ԲՅՈՒՐԵՂ 0,5Լ',95,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1362,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900402,1,97,NULL,6,'ԲՆԱԿԱՆ ՀՅՈՒԹ  / 1 ԲԱԺԱԿ /',0.66,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1312,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900403,1,97,NULL,1,'ՌԵԴ ԲՈՒԼ',325.87,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'90486340',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1526,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900404,1,98,NULL,1,'ԷՍԿԻՄՈ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1583,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:58:32',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900405,1,98,NULL,1,'ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ  /ALPEN GOLD/',500,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'7622202397318',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1512,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900406,1,98,NULL,1,'ՌԱՖԱԵԼՈ  /1 ՀԱՏ/',100,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1544,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900407,1,98,NULL,5,'ՇՈԿՈԼԱԴԵ ՊԱՂՊԱՂԱԿ  /200ԳՐ/',1.24,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,18,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900408,1,99,NULL,6,'ՋԵԿ ԴԵՆԻԵԼՍ  /50Գ./',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1709,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900409,1,99,NULL,6,'ԳՐԱՆԴ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1580,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900410,1,99,NULL,6,'ԱՊՍԱԼՅՈՒՏ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1653,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900411,1,99,NULL,6,'ԿՈՍԿԵՆԿՈՐՈՎԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1661,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900412,1,99,NULL,6,'ԱՐԱՐԱՏ  5*',7.88,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1704,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900413,1,99,NULL,6,'ԱԽԹԱՄԱՐ',30,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1760,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900414,1,100,NULL,1,'ՀԵՆԻԿԵՆ',595,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'3800022407484',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1776,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900415,1,100,NULL,1,'ՄԻԼԼԵՌ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4860103356604',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1794,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900416,1,98,NULL,7,'ՉԻՊՍ 0.5 ԲԱԺԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1811,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900417,1,98,NULL,5,'ՊԻՍՏԱԿ  /1ԲԱԺԻՆ/',11.78,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1939,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900418,1,100,NULL,2,'ԶԵՅԹՈՒՆ Կ.Ս  /1 ԲԱԺԻՆ/',500,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'0805',NULL,NULL,NULL,1881,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900419,1,96,NULL,1,'ԴԱՐՉԻՆ------',24280,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,509,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900420,1,96,NULL,1,'ԿԻՏՐՈՆ',250,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1002635,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900421,1,95,NULL,1,'ՄԱԿ ԹԵՅ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1002971,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900422,1,94,NULL,1,'ՆԵՍԿՈՖՖԵ ԿԱԹՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,55,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900423,1,102,NULL,7,'ԸՆԿՈՒՅԶԻ ՄՈՒՐԱԲԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003272,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900424,1,102,NULL,7,'ՀՈՆԻ ՄՈՒՐԱԲԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003420,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900425,1,102,NULL,7,'ԿԵՌԱՍԻ ՄՈՒՐԱԲԱ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003359,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900426,1,102,NULL,7,'ՄՈՐՈՒ ՄՈՒՐԱԲԱ',562.5,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003376,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900427,1,99,NULL,6,'ՋԵԿ ԴԵՆԻԵԼՍ ՀՈՆԵՅ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003522,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900428,1,103,NULL,1,'VIP ՍՐԱՀ ՄՈՒՏՔԱՎՃԱՐ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003778,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900429,1,95,NULL,1,'ԴԵՂՁԻ ԹԵՅ',70,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003900,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900430,1,94,NULL,5,'ՍԵՎ ՍՈՒՐՃ',6,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003978,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900431,1,94,NULL,1,'ԿՐԿ ԷՍՊՐԵՍՍՈ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003949,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900432,1,94,NULL,1,'ԱՄԵՐԻԿԱՆՈ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003969,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900433,1,94,NULL,1,'ԿԱՊՈՒՉԻՆՈ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004004,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900434,1,94,NULL,1,'ԼԱՏՏԵ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1003956,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900435,1,94,NULL,1,'ՏԱՔ ՇՈԿՈԼԱԴ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004053,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900436,1,95,NULL,5,'ԼԵՌՆԱՅԻՆ ՓՈՒՆՋ',9.78,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,31,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900437,1,95,NULL,1,'ՌՈՅԲՈՒՇ ՄԱՐԱԿԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004143,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900438,1,95,NULL,1,'ՊՈՒԵՌ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004151,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900439,1,95,NULL,1,'ԿՈՃԱՊՂՊԵՂՈՎ ՉԻՉԽԱՆՈՎ  ԹԵՅ',3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004161,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900440,1,99,NULL,6,'ՋԵՅՄՍՈՆ ՎԻՍԿԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004239,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900441,1,99,NULL,1,'ՆԱԻՐԻ ԿՈՆՅԱԿ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004187,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900442,1,100,NULL,1,'ԳԱՐԵՋՈՒՐ  CORONA EXTRA   0.33Լ ԱՊԱԿԵ ՏԱՐԱ',675,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'75032814',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004177,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900443,1,94,NULL,1,'ԷՍՊՐԵՍՍՈ  ՍՈՒՐՃ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004142,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900444,1,99,NULL,6,'ՋԱԳԵՐՄԵՅՍՏԵՐ ԼԻԿՅՈՐ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004236,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900445,1,99,NULL,6,'ԲԵՅԼԻԶ ԼԻԿՅՈՐ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004275,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900446,1,99,NULL,6,'ՄԱՐՏԻՆԻ ԲՅԱՆԿՈ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004242,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900447,1,95,NULL,6,'ԿԱԹ',0.79,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004313,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900448,1,98,NULL,1,'ԸՆԴԵՂԵՆԻ ՏԵՍԱԿԱՆԻ/1 ԲԱԺԻՆ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1004348,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900449,1,95,NULL,1,'ՍԵՎ ԹԵՅ ՄԵԽԱԿ ԴԱՐՉԻՆ',12.61,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004215,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900450,1,98,NULL,1,'ՋԵՐԿԻ',450,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4850001970057',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004344,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900451,1,99,NULL,1,'ԳԻՆԻ ԻՋԵՎԱՆ ՍՊԻՏԱԿ 750ՄԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004350,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900452,1,99,NULL,1,'ԳԻՆԻ ԻՋԵՎԱՆ  ԿԱՐՄԻՐ 750ՄԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004363,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900453,1,99,NULL,6,'ԲԵԼՈՒԳԱ ՕՂԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004364,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900454,1,94,NULL,5,'ՓԱՐԻԶՅԱՆ ՍՈՒՐՃ',7.8,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004340,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900455,1,104,NULL,1,'ՄԻԼՔ ՇԵՅՔ ՎԱՆԻԼԱՅԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1759,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900456,1,104,NULL,1,'ՄԻԼՔ ՇԵՅՔ ՇՈԿՈԼԱԴԵ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004547,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900457,1,104,NULL,1,'ՄԻԼՔ ՇԵՅՔ  ԲԱՆԱՆ ԵԼԱԿ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,2,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900458,1,105,NULL,1,'ԼԻՄՈՆԱԴ ՑԻՏՐՈՒՍԱՅԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004471,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900459,1,105,NULL,1,'ԼԻՄՈՆԱԴ ՀԱՏԱՊՏՂԱՅԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004476,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900460,1,105,NULL,1,'ԼԻՄՈՆԱԴ ՄԱՌԱԿՈՒՅԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004548,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900461,1,105,NULL,1,'ՄՈԽԻՏՈ ՈՉ ՈԳԵԼԻՑ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004526,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900462,1,105,NULL,1,'ՄՈԽԻՏՈ ՈԳԵԼԻՑ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004534,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900463,1,95,NULL,1,'ԱՆՉԱՆ ԹԵՅ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004602,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900464,1,95,NULL,5,'ԷՐԼ ԳՐԵՅ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004588,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900465,1,99,NULL,6,'ՇԻՎԱԶ 12 ՎԻՍԿԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004511,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900466,1,99,NULL,6,'ԱՐԱՐԱՏ ԿՈՆՅԱԿ ԾԻՐԱՆԻ ՀԱՄՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004462,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900467,1,99,NULL,6,'ԱՐԱՐԱՏ ԿՈՆՅԱԿ ՍՈՒՐՃԻ ՀԱՄՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004479,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900468,1,94,NULL,1,'ԼԱՏՏԵ ՄԱԿԻԱՏՈ ԱՐՈՄԱ ՎԱՆԻԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004420,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900469,1,94,NULL,1,'ԼԱՏՏԵ ՄԱԿԻԱՏՈ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004541,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900470,1,94,NULL,1,'ԿԱՊՈՒՉԻՆՈ ԱՐՈՄԱ ՎԱՆԻԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004446,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900471,1,105,NULL,1,'ԼԻՄՈՆԱԴ ՑԻՏՐՈՒՍ ԳՐԱՖԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004578,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900472,1,105,NULL,1,'ԼԻՄՈՆԱԴ ՀԱՏԱՊՏՂԱՅԻՆ ԳՐԱՖԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004574,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900473,1,105,NULL,1,'ԼԻՄՈՆԱԴ ՄԱՌԱԿՈՒՅԱ ԳՐԱՖԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004599,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900474,1,106,NULL,1,'ԳԱԶԱՐԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004609,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900475,1,106,NULL,1,'ԽՆՁՈՐԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004614,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900476,1,106,NULL,1,'ՆԱՐՆՋԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004626,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900477,1,106,NULL,1,'ԹՈՒՐԻՆՋ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004629,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900478,1,95,NULL,1,'ՍԱՌԸ ԹԵՅ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004637,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900479,1,95,NULL,1,'ՍԵՎ ԹԵՅ ՀԱՎԵԼՈՒՄՆԵՐՈՎ',6.62,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,3490,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900480,1,95,NULL,5,'ԿԱՆԱՉ ԹԵՅ ՀԱՎԵԼՈՒՄՆԵՐՈՎ',22,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,35,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900481,1,98,NULL,1,'ԿՐԵՊ ՆՈՒՏԵԼԱՅՈՎ ԵՎ ՄՐԳԵՐՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004733,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900482,1,98,NULL,1,'ԲԵԼԳԻԱԿԱՆ ՎԱՖԼԻ ՆՈՒՏԵԼԱՅՈՎ ԵՎ ՄՐԳԵՐՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'0902',NULL,NULL,NULL,1004731,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900483,1,98,NULL,1,'ԸՆԴԵՂԵՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'0902',NULL,NULL,NULL,1004718,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900484,1,98,NULL,1,'ՊԱՂՊԱՂԱԿ ՄՐԳԵՐՈՎ      200ԳՐ /ՓԻՆՔ ԲԵՐԻԻ/+ՄԻՐԳ 150 ԳՐԱՄ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004706,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900485,1,98,NULL,1,'ԲԵԼԳԻԱԿԱՆ ՎԱՖԼԻ ՊԱՂՊԱՂԱԿՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'0902',NULL,NULL,NULL,1004732,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900486,1,95,NULL,1,'ԹԵՅ ՑԻՏՐՈՒՍԱՅԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004751,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900487,1,95,NULL,1,'ԹԵՅ ՀԱՏԱՊՏՂԱՅԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004776,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900488,1,99,NULL,6,'ՀԵՆՆԵՍԻ ԿՈՆՅԱԿ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004710,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900489,1,108,NULL,6,'------------------TEQUILA SIERRA SILVER',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2208',NULL,NULL,NULL,1004788,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900490,1,99,NULL,1,'ՇԱՄՊԱՅՆ ՄԱՅՈՏ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004780,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900491,1,99,NULL,6,'ԲԱԼԱՆԹԱՅՆՍ ՎԻՍԿԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004795,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900492,1,101,NULL,1,'ՀՈԹ-ԴՈԳ ԱՆՁՆԱԿԱԶՄԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1004875,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900493,1,99,NULL,6,'ԲԱԿԱՐԴԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005113,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900494,1,107,NULL,1,'ՏԵՐԵԱ ՍԻԼՎԵՐ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48512954',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004918,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900495,1,107,NULL,1,'ՏԵՐԵԱ ՄԱՆՈՒՇԱԿ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48514514',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001826,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900496,1,107,NULL,1,'ՏԵՐԵԱ ԱՐԵՒ ՄԱՐԳ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48516976',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001829,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900497,1,107,NULL,1,'ՏԵՐԵԱ ՄԵՆԹՈԼ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48512985',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001833,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900498,1,107,NULL,1,'ՏԵՐԵԱ ԻԼՅՈՒՄԱ ԳՐԵՅ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001838,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900499,1,107,NULL,1,'ՏԵՐԵԱ ԻԼՅՈՒՄԱ ՅԵԼՈՈՒ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001841,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900500,1,107,NULL,1,'ՖԻԹ ՌԵԳՈՒՅԼԱՐ /ԾԽԱԽՈՏ/',618,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48512848',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001859,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900501,1,107,NULL,1,'ՖԻԹ ԿՐԻՊՍ ՄԻՆՏ /ԾԽԱԽՈՏ/',618,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48512831',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001875,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900502,1,107,NULL,1,'ՀԻԹՍ  ՍԻԼՎԵՐ ԼԵՅԲԼ /ԾԽԱԽՈՏ/',564,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511384',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001876,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900503,1,107,NULL,1,'ՀԻԹՍ  ԹՈՒՐՔՈԻԶ ԼԵՅԲԼ /ԾԽԱԽՈՏ/',564,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48510875',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001882,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900504,1,107,NULL,1,'ՀԻԹՍ  ԱՄԲԵՐ ԼԵՅԲԼ /ԾԽԱԽՈՏ/',564,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48510851',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001884,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900505,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՍԻԼՎԵՌ /ԾԽԱԽՈՏ/',1332,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515023',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001916,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900506,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ԱՔՎԱ /ԾԽԱԽՈՏ/',1238,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515177',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001920,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900507,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՆԱՅԹ /ԾԽԱԽՈՏ/',1332,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515184',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001932,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900508,1,107,NULL,1,'ՖՄ ԿՈՄՊԱԿՏ ԿՍ ԲԼԵՔ  /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515047',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001926,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900509,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ՍՍԼ ԱՔՈՒԱ /ԾԽԱԽՈՏ/',712,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515191',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001929,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900510,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ՍՍԼ ԱՐԾԱԹ /ԾԽԱԽՈՏ/',712,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515221',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001938,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900511,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ԱՔՎԱ ՍՈՀՈ ԿԱՊՈՒՅՏ /ԾԽԱԽՈՏ/',712,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515078',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001948,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900512,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ԱՐԾԱԹ /ԾԽԱԽՈՏ/',712,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515085',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001945,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900513,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՌԵԶԵՐՎ /ԾԽԱԽՈՏ/',1332,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515160',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001959,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900514,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ԿԱՌԱՏ ԲԼՅՈՒ /ԾԽԱԽՈՏ/',1332,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48514996',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002038,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900515,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ԿԱՌԱՏ 1 /ԾԽԱԽՈՏ/',1332,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515122',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001999,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900516,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ՖԱՅՆ ԹԱՉ /ԾԽԱԽՈՏ/',954,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515238',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001992,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900517,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ՍԻԼՎԵՐ ԲԼՅՈՒ /ԾԽԱԽՈՏ/',650,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517935',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001989,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900518,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ՌԵԴ /ԾԽԱԽՈՏ/',954,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48514989',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001986,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900519,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ ԿԱՊՈՒՅՏ  XSL /ԾԽԱԽՈՏ/',614,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515276',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002093,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900520,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ  ԳՈԼԴ  XSL  /ԾԽԱԽՈՏ/',660,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515283',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002112,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900521,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԳՈԼԴ /ԾԽԱԽՈՏ/',954,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515825',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002125,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900522,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ ԳՈԼԴ /ԾԽԱԽՈՏ/',661,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48514606',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002124,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900523,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ ԿԱՊՈՒՅՏ /ԾԽԱԽՈՏ/',614,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48514590',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002137,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900524,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ  ՊՐԵՄԻՈՒՄ ԲԼԱՔ /ԾԽԱԽՈՏ/',954,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515115',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002121,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900525,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԹԱՉ ՏԻՏԱՆԻՈՒՄ /ԾԽԱԽՈՏ/',954,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517553',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002134,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900526,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԹԱՉ 4 /ԾԽԱԽՈՏ/',954,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515016',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002139,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900527,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ՓՐԱՅՄ ԹԱՉ 1/ԾԽԱԽՈՏ/',954,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515214',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002140,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900528,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԹԱՉ 6 /ԾԽԱԽՈՏ/',6000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515108',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002148,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900529,1,107,NULL,1,'ՖՄ ՍՈՒՍԼԻԲԼՅՈՒ 100 /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515054',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002178,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900530,1,107,NULL,1,'ՖՄ ՍԻԼՎԵՌ 100 /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515061',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002182,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900531,1,107,NULL,1,'ՖՄ ԿՈՄՊԱԿՏ ԲԼՅՈՒ ԿՍ /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515139',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002187,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900532,1,107,NULL,1,'ԷԼ ԷՄ ԼՈՖԹ ՍԻ ԲԼՅՈՒ /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515153',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002195,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900533,1,107,NULL,1,'ԷԼ ԷՄ ԼՈՖԹ ՆԵՈՆ /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515146',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002198,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900534,1,107,NULL,1,'ԷԼ ԷՄ ԼՈՖԹ ԲԼՅՈՒ /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515092',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002204,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900535,1,107,NULL,1,'ԷԼ ԷՄ ՄՈՈՒՇՆ ԱՐԾԱԹ /ԾԽԱԽՈՏ/',567,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517300',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002233,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900536,1,107,NULL,1,'ԲԱԻՇԱ ՄՈՒՎ ՈՆ /ԾԽԱԽՈՏ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'6901028246446',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1002240,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900537,1,107,NULL,1,'ԲԱԻՇԱ ՔՐԻՄՍՈՆ ՈՆ /ԾԽԱԽՈՏ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'6901028273992',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002223,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900538,1,107,NULL,1,'ԲԱՐԻՇԱ ԲՐՈՆԶ /ԾԽԱԽՈՏ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'6901028262156',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002228,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900539,1,107,NULL,1,'ԲԱԻՇԱ ՍԿԱՐԼԵՏ ՈՆ /ԾԽԱԽՈՏ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'6901028246491',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002225,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900540,1,107,NULL,1,'ԲԱԻՇԱ ԱԶՈՒՐ /ԾԽԱԽՈՏ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'6901028262125',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1002231,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900541,1,107,NULL,1,'ԲԱԻՇԱ ՆԵՈՆ ՈՆ /ԾԽԱԽՈՏ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'6901028275026',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002230,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900542,1,107,NULL,1,'ԱՄԵՐԻԿԱՆ ԲԼԵՆԴ ՄՈՒՆ ՕՐԻԳԻՆԱԼ /ԾԽԱԽՈՏ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518307',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002220,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900543,1,107,NULL,1,'ՀԻԹՍ ՅԵԼՈՈՒ /ԾԽԱԽՈՏ/',564,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48510868',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004729,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900544,1,99,NULL,6,'ՌԵԴ ԼԵՅԲԼ ՎԻՍԿԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005190,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900545,1,99,NULL,6,'ԲԼԵՔ ԼԵՅԼԲ ՎԻՍԿԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005180,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900546,1,107,NULL,1,'ՏԵՐԵԱ ԲԵԺ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ /',1222,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517997',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004984,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900547,1,107,NULL,1,'ՏԵՐԵԱ ԿԱՆԱՉ  TOURQOUSE/ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517539',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004973,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900548,1,107,NULL,1,'ՏԵՐԵԱ ԹԻԿ /ԷԼԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517546',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004996,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900549,1,107,NULL,1,'ՏԵՐԵԱ ԱՄԲԵՐ /ՍԱԹԻ/ ԴԵՂՆԱՎՈՒՆ-ՆԱՐՆՋԱԳՈՒՅՆ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48512961',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004965,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900550,1,107,NULL,1,'ՏԵՐԵԱ ԴԵՂԻՆ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518567',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004980,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900551,1,107,NULL,1,'ՖԻԹ ԾՈՎԱՅԻՆ ԱՆԱՆՈՒԽ MARINE /ԾԽԱԽՈՏ/',618,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517348',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004926,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900552,1,107,NULL,1,'ՖԻԹ ՌԵԳՈՒԼՅԱՐ ԴԵՂԻՆ /ԾԽԱԽՈՏ/',618,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517331',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004922,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900553,1,107,NULL,1,'ՖԻԹ ՌԵԳՈՒԼՅԱՐ ՍՔԱՅ /ԾԽԱԽՈՏ/',618,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48512947',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004914,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900554,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՍՍ /ԾԽԱԽՈՏ/',1332,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515207',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005017,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900555,1,107,NULL,1,'Սիգարոն Big Boss',2320,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511339',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1001983,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900556,1,107,NULL,1,'Սիգարոն Compatto Սև',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511452',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002001,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900557,1,107,NULL,1,'Սիգարոն Compatto Սպիտակ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511445',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002005,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900558,1,107,NULL,1,'Սիգարոն Royal Slims մենթոլ',1860,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517119',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002100,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900559,1,107,NULL,1,'Սիգարոն Superslims մենթոլ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517126',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002008,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900560,1,107,NULL,1,'Սիգարոն Մագնետ',1222,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48513104',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002009,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900561,1,107,NULL,1,'Սիգարոն Ուլտրա սլիմս սև',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48507622',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002012,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900562,1,107,NULL,1,'Սիգարոն Ուլտրա սլիմս սպիտակ',850,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48507639',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002015,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900563,1,107,NULL,1,'Սիգարոն Ռոյալ սև',1860,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48508926',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002017,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900564,1,107,NULL,1,'Սիգարոն Ռոյալ սպիտակ',1860,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48508933',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002019,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900565,1,107,NULL,1,'Սիգարոն Սուպեր սլիմս սև',1860,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48504102',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002021,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900566,1,107,NULL,1,'Սիգարոն Սուպեր սլիմս սպիտակ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48504096',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002023,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900567,1,107,NULL,1,'Սիգարոն Ցենտր Compatto Կապույտ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511506',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002024,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900568,1,107,NULL,1,'Սիգարոն Ցենտր Super Slims Կապույտ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48509299',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002025,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900569,1,107,NULL,1,'Սիգարոն Ցենտր Super Slims Կարմիր',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48509305',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002026,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900570,1,107,NULL,1,'Սիգարոն Ցենտր Սուպերսլիմս Սև',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48510813',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002027,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900571,1,107,NULL,1,'Սիգարոն Ցենտր Քոմփատտո Սև',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511520',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002033,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900572,1,107,NULL,1,'Սիգարոն Քինգ սայզ սև',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48508636',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002029,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900573,1,107,NULL,1,'Սիգարոն Քինգ սայզ սպիտակ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48508643',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002030,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900574,1,107,NULL,1,'Սիգարոն Ֆանտոմ',1860,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511322',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1002031,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900575,1,107,NULL,1,'ՏԵՐԵԱ ՕԱԶԻՍ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48516983',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004986,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900576,1,107,NULL,1,'ՏԵՐԵԱ ՍԻԵՆՆԱ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48513012',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004999,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900577,1,107,NULL,1,'ՍԻԳԱՐՈՆ ԼԵԳԵՆԴ',2320,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518727',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005028,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900578,1,99,NULL,6,'ՏԵԿԻԼԼԱ ՍԻԵՐԱ ՍԻԼՎԵՐ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005230,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900579,1,99,NULL,1,'ՋԵԿ ԴԵՆԻԵԼՍ ԽՆՁՈՐ ՎԻՍԿԻ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005257,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900580,1,107,NULL,1,'ՍԻԳԱՐԵՏ ARARAT 3100 /ՍԵՌԻ ՄԵՏԱՂԱԿԱՆ/',2750,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48516778',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005329,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900581,1,107,NULL,1,'ՍԻԳԱՐԵՏ ARARAT 1600',1425,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48516013',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005340,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900582,1,107,NULL,1,'ՍԻԳԱՐԵՏ LAZUR 1300',1200,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48514248',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005377,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900583,1,107,NULL,1,'ՍԻԳԱՐԵՏ ARARAT 1200 /ԿԱՊՈՒՅՏ/',1020,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48510530',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005338,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900584,1,107,NULL,1,'ՍԻԳԱՐԵՏ AKHTAMAR 2600',2200,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48516792',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005372,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900585,1,107,NULL,1,'ՍԻԳԱՐԵՏ AKHTAMAR 800',735,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'48501132',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005369,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900586,1,107,NULL,1,'ՍԻԳԱՐԵՏ ARARAT 3100 /ՍԵՒ ՄԵՏԱՂԱԿԱՆ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48516785',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005402,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900587,1,107,NULL,1,'ՍԻԳԱՐԵՏ ARARAT 1200 /ՍՊԻՏԱԿ/',1115,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511834',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005384,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900588,1,107,NULL,1,'ՍԻԳԱՐԵՏ ARARAT 1200/ ՍԵՒ/',1115,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48511438',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005376,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900589,1,107,NULL,1,'ՍԻԳԱՐԵՏ ARARAT 1200 /ՍԵՌԻ/',889.88,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48515344',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005395,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900590,1,107,NULL,1,'ՍԻԳԱՐԵՏ AKHTAMAR 1100',1020,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'48516020',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005436,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900591,1,99,NULL,1,'ՄԵՏԱԽԱ ԿՈՆՅԱԿ  ՃԵՆԱՊԱԿԵ ՇՇՈՎ 750 ՄԼ/ՀՈՒՆԱԿԱՆ/',25000,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005325,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900592,1,99,NULL,1,'ՌՈՄ ԲԱՐՍԵԼՈ 0,7',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005406,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900593,1,100,NULL,1,'ԳԱՐԵՋՈՒՐ HEINEKEN 0.33Լ ՄԵՏԱՂԱԿԱՆ/ՏԱՐԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'3800022407712',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005284,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900594,1,100,NULL,1,'ԳԱՐԵՋՈՒՐ  CORONA EXTRA   0.33Լ ՄԵՏԱՂԱԿԱՆ/ՏԱՐԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'5410228277613',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005245,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900595,1,100,NULL,1,'ԳԱՐԵՋՈՒՐ MILLER 0.43Լ  ՄԵՏԱՂԱԿԱՆ /ՏԱՐԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4860103356635',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005251,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900596,1,100,NULL,1,'ԳԱՐԵՋՈՒՐ СТАРЫЙ МЕЛЬНИК  0.45Լ ԱՊԱԿԵ/ՏԱՐԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4605622010237',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005256,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900597,1,100,NULL,1,'ԳԱՐԵՋՈՒՐ PAULANER WEISSBIER 0.33Լ ԱՊԱԿԵ/ՏԱՐԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4066600611301',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005270,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900598,1,100,NULL,1,'ԳԱՐԵՋՈՒՐ PAULANER WEISSBIER 0.5Լ ՄԵՏԱՂՅԱ/ՏԱՐԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4066600601920',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005279,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900599,1,106,NULL,1,'ԲԱՆԱՆ ԵԼԱԿԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005357,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900600,1,107,NULL,1,'ՏԵՐԵԱ  ԱՍՏՂԱՅԻՆ ՄԱՐԳԱՐԻՏ /ԷԼ ԾԽԱԽՈՏ/ STARLING PEARL',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48517980',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1005516,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900601,1,106,NULL,1,'ՆԱՐԻՆՋ ԼԻՄՈՆԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005367,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900602,1,106,NULL,1,'ԿԻՎԻ ԵԼԱԿԻ  ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005440,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900603,1,106,NULL,1,'ԲԱՆԱՆ ՆԱՐԻՆՋԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005366,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900604,1,106,NULL,1,'ԼԻՄՈՆ ԼԱՅՄԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005442,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900605,1,106,NULL,1,'ԳԱԶԱՐ ԽՆՁՈՐԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005445,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900606,1,106,NULL,1,'ՆԱՐԻՆՋ ԹՈՒՐԻՆՋԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005461,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900607,1,106,NULL,1,'ԼԱՅՄԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005451,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900608,1,106,NULL,1,'ԿԻՎԻԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005443,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900609,1,106,NULL,1,'ԿԻՎԻ ՆԱՐԻՆՋԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005457,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900610,1,96,NULL,1,'ՄՐԳԻ ԱՓՍԵ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005510,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900611,1,101,NULL,1,'ՀՈԹ ԴՈԳ    S',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005503,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900612,1,98,NULL,1,'ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ ՊԻՍՏԱԿՈՎ MILLENIUM  /ՄԵԾ/',900,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4820240031666',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005534,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900613,1,94,NULL,1,'ՆԱՐՆՋԻ ԲԱՄԲԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005495,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900614,1,101,NULL,1,'ՄԵՔՍԻԿԱԿԱՆ ՀՈԹ ԴՈԳ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005576,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900615,1,101,NULL,1,'ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ',80,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'46256911',NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005553,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900616,1,101,NULL,7,'ՖՐԻ ԹԱՐՄ ԿԱՐՏՈՖԻԼԻՑ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005636,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900617,1,101,NULL,1,'ՔԼԱԲ ՍԵՆԴՎԻՉ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005585,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900618,1,101,NULL,1,'ԲՈՔՍ ԷԼԻՏ  /ՔԱԲ ՍԵՆԴՎԻՉ. ՖՐԻ. 2 ՍՈՈՒՍ ՀԵԻՆՑ/ ՏԱՆԵԼՈՒ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005674,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900619,1,101,NULL,1,'ԳՅՈՒՂԱԿԱՆ ԿԱՐՏՈՖԻԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005691,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900620,1,101,NULL,1,'ԲՈՔՍ ԷԼԻՏ  /ՔԱԲ ՍԵՆԴՎԻՉ. ՖՐԻ. ՄԱՅՈՆԵԶ, ԿԵՏՉՈՒՊ / ՏԵՂՈՒՄ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005710,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900621,1,101,NULL,7,'ՆԱԳԵԹՍ  / 8ՀԱՏ/',47.73,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005707,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900622,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԴԻՓ ԲԼԵՆԴ 23 /MARLBORO DEEP BLEND 23',1050,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518963',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005769,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900623,1,107,NULL,1,'ՄԱՐԼԲՈՐՈ ԴԻՓ ԲԼԵՆԴ 37/MARLBORO DEEP BLEND 37',1049,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518956',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005785,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900624,1,98,NULL,1,'ԽՄՈՐԵՂԵՆ  /ՏՈՒՓՈՎ/                 ՏԱՆԵԼՈՒ ՆՊԱՏԱԿՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005764,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900625,1,94,NULL,1,'ԳԼԱՍԵ ՆԵՍԿԱՖԵՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005696,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900626,1,107,NULL,1,'ՍԻԳԱՐՈՆ ՄԱԳՆԵՏ ԲԵԺ',1220,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518703',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005791,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900627,1,101,NULL,1,'-----------------ՀՈԹ ԴՈԳ ՊԱՆՐԱՅԻՆ ՍՈՈՒՍՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005778,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900628,1,101,NULL,1,'ՀՈԹ ԴՈԳ ՊԱՆՐԱՅԻՆ ՍՈՈՒՍՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005770,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900629,1,98,NULL,1,'ԱՊԽՏԱԾ ՊԱՆԻՐ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4850003360252',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005719,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900630,1,107,NULL,1,'ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ԱՅՎՐԻ',759,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518949',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005878,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900631,1,101,NULL,7,'ՇԱՈՒՐՄԱ ԽՈԶԻ ՄՍՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005808,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900632,1,101,NULL,7,'ՇԱՈՒՐՄԱ ՀԱՎԻ ՄՍՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005823,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900633,1,101,NULL,7,'ԲՈՒՐԳԵՐ ՏԱՎԱՐԻ ՄՍՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005810,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900634,1,101,NULL,7,'ՂԱՐՍԻ ՇԱՈՒՐՄԱ ՀԱՎՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005876,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900635,1,101,NULL,7,'ՂԱՐՍԻ ՇԱՈՒՐՄԱ ԽՈԶԻ ՄՍՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005833,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900636,1,101,NULL,1,'ԿՌՈՒԱՍԱՆ ԽՈԶԱՊՈՒԽՏ ԵՒ ՊԱՆԻՐ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005840,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900637,1,101,NULL,1,'ԿՌՈՒԱՍԱՆ ՊԻՍՏԱԿՈՎ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005843,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900638,1,101,NULL,1,'ԴՈՆԱԹ ՇՈԿՈԼԱԴԱՅԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005862,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900639,1,101,NULL,1,'ԴՈՆԱԹ ԿՐԵՄԱՅԻՆ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005842,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900640,1,94,NULL,1,'ԼԱՏՏԵ ՄԱԻԿԱՏՈ ԱՐՈՄԱ ԿԱՐԱՄԵԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005756,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900641,1,94,NULL,1,'ԲԱԼԻ ԲԱՄԲԼ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005753,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900642,1,94,NULL,1,'ԱՖՖՈԳԱՏՈ ՍՈՒՐՃ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005761,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900643,1,94,NULL,1,'ՌԱՖ ՍՈՒՐՃ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005796,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900644,1,94,NULL,1,'ՖԼԵԹ ՈՒԱՅԹ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005799,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900645,1,98,NULL,1,'ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ RAHM MANDEL',1750,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4306188023128',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005771,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900646,1,107,NULL,1,'ՍԻԳԱՐՈՆ ՄԱԳՆԵՏ ՄԵՆԹՈԼ',1222,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518710',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2402',NULL,NULL,NULL,1005897,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900647,1,106,NULL,1,'ԵԼԱԿԻ ՖՐԵՇ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005900,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900648,1,97,NULL,1,'ԿՈԿԱ-ԿՈԼԱ',199.17,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'90357985',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1398,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900649,1,97,NULL,1,'ՖԱՆՏԱ',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'54492332',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1452,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900650,1,97,NULL,1,'ԲՅՈՒՐԵՂ 0,5Լ',95,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4850013000124',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1362,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900651,1,97,NULL,1,'ՌԵԴ ԲՈՒԼ',325.87,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'90162664',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1526,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900652,1,97,NULL,1,'ՌԵԴ ԲՈՒԼ',325.87,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'90496318',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1526,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900653,1,97,NULL,1,'ՌԵԴ ԲՈՒԼ',325.87,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'90162718',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1526,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900654,1,97,NULL,1,'ՌԵԴ ԲՈՒԼ',325.87,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'90453335',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1526,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900655,1,97,NULL,1,'ՌԵԴ ԲՈՒԼ',325.87,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'90457456',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1526,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900656,1,98,NULL,1,'ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ  /ALPEN GOLD/',500,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'762220239659',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1512,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900657,1,107,NULL,1,'ՏԵՐԵԱ ՍԻԼՎԵՐ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518543',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004918,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900658,1,107,NULL,1,'ՏԵՐԵԱ ՄԱՆՈՒՇԱԿ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518598',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001826,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900659,1,107,NULL,1,'ՏԵՐԵԱ ԱՐԵՒ ՄԱՐԳ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518611',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001829,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900660,1,107,NULL,1,'ՏԵՐԵԱ ՄԵՆԹՈԼ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518574',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1001833,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900661,1,107,NULL,1,'ՏԵՐԵԱ ԿԱՆԱՉ  TOURQOUSE/ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518635',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004973,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900662,1,107,NULL,1,'ՏԵՐԵԱ ԹԻԿ /ԷԼԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518581',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004996,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900663,1,107,NULL,1,'ՏԵՐԵԱ ԱՄԲԵՐ /ՍԱԹԻ/ ԴԵՂՆԱՎՈՒՆ-ՆԱՐՆՋԱԳՈՒՅՆ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518550',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004965,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900664,1,107,NULL,1,'ՏԵՐԵԱ ՕԱԶԻՍ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518628',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004986,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900665,1,107,NULL,1,'ՏԵՐԵԱ ՍԻԵՆՆԱ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',753,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'48518604',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2404',NULL,NULL,NULL,1004999,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,1,'{\"elite_import\":1}',1),
(900666,1,98,NULL,1,'ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ ՊԻՍՏԱԿՈՎ MILLENIUM  /ՄԵԾ/',900,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'4820240031505',NULL,NULL,3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005534,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900667,1,101,NULL,1,'ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ',80,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'46256904',NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005553,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900668,1,101,NULL,1,'ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ',80,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'46256942',NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005553,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900669,1,101,NULL,1,'ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ',80,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'46256928',NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005553,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900670,1,101,NULL,1,'ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ',80,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,'46269614',NULL,NULL,25,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'56.29',NULL,NULL,NULL,1005553,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:23:33',0,NULL,NULL,0,'{\"elite_import\":1}',1),
(900671,1,98,NULL,5,'ՎԱՆԻԼԱՅԻՆ ՊԱՂՊԱՂԱԿ  /200ԳՐ/',1.24,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,NULL,'{\"elite_import\":1,\"from\":\"split_ice_cream\"}',1),
(900672,1,98,NULL,1,'ԹՌՉՆԻ ԿԱԹ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,NULL,'{\"elite_import\":1,\"from\":\"split_pastry\"}',1),
(900673,1,98,NULL,1,'ԽՐՃԻԹ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,NULL,'{\"elite_import\":1,\"from\":\"split_pastry\"}',1),
(900674,1,98,NULL,1,'ՄԵՂՐԱՅԻՆ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,NULL,'{\"elite_import\":1,\"from\":\"split_pastry\"}',1),
(900675,1,98,NULL,1,'ՄԻԿԱԴՈ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,NULL,'{\"elite_import\":1,\"from\":\"split_pastry\"}',1),
(900676,1,98,NULL,1,'ՍՆԻԿԵՐՍ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,NULL,'{\"elite_import\":1,\"from\":\"split_pastry\"}',1),
(900677,1,98,NULL,1,'ՕՐԵՈ',400,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-29 22:59:12',0,NULL,NULL,NULL,'{\"elite_import\":1,\"from\":\"split_pastry\"}',1);
/*!40000 ALTER TABLE `c_goods` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_goods_bi 
BEFORE INSERT ON c_goods
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_goods_bu 
BEFORE UPDATE ON c_goods
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `c_goods_classes`
--

DROP TABLE IF EXISTS `c_goods_classes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_classes` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_classes`
--

LOCK TABLES `c_goods_classes` WRITE;
/*!40000 ALTER TABLE `c_goods_classes` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_classes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_comment`
--

DROP TABLE IF EXISTS `c_goods_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_comment` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_comment`
--

LOCK TABLES `c_goods_comment` WRITE;
/*!40000 ALTER TABLE `c_goods_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_complectation`
--

DROP TABLE IF EXISTS `c_goods_complectation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_complectation` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_base` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_goods_complectation_1_idx` (`f_base`),
  KEY `fk_goods_complectation_2_idx` (`f_goods`),
  CONSTRAINT `fk_goods_complectation_1` FOREIGN KEY (`f_base`) REFERENCES `c_goods` (`f_id`),
  CONSTRAINT `fk_goods_complectation_2` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_complectation`
--

LOCK TABLES `c_goods_complectation` WRITE;
/*!40000 ALTER TABLE `c_goods_complectation` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_complectation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_images`
--

DROP TABLE IF EXISTS `c_goods_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_images` (
  `f_id` int(11) NOT NULL,
  `f_image` longtext DEFAULT NULL,
  `f_bigimage` longtext DEFAULT NULL,
  `f_size` int(11) DEFAULT NULL,
  `f_bigimagesize` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_images`
--

LOCK TABLES `c_goods_images` WRITE;
/*!40000 ALTER TABLE `c_goods_images` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_model`
--

DROP TABLE IF EXISTS `c_goods_model`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_model` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_model`
--

LOCK TABLES `c_goods_model` WRITE;
/*!40000 ALTER TABLE `c_goods_model` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_model` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_multiscancode`
--

DROP TABLE IF EXISTS `c_goods_multiscancode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_multiscancode` (
  `f_id` varchar(32) NOT NULL,
  `f_goods` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_multi_goods` (`f_goods`),
  CONSTRAINT `fk_multi_goods` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_multiscancode`
--

LOCK TABLES `c_goods_multiscancode` WRITE;
/*!40000 ALTER TABLE `c_goods_multiscancode` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_multiscancode` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_option`
--

DROP TABLE IF EXISTS `c_goods_option`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_option` (
  `f_id` int(11) NOT NULL,
  `f_storeinputbeforesale` tinyint(4) DEFAULT NULL,
  `f_size_standart` int(11) DEFAULT NULL,
  `f_lastvaliddate` date DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_option`
--

LOCK TABLES `c_goods_option` WRITE;
/*!40000 ALTER TABLE `c_goods_option` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_option` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_packaging`
--

DROP TABLE IF EXISTS `c_goods_packaging`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_packaging` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_goods` int(11) NOT NULL COMMENT 'карточка упаковки (приход)',
  `f_base` int(11) NOT NULL COMMENT 'базовый товар (склад/калькуляция)',
  `f_qty` decimal(14,4) NOT NULL COMMENT 'кол-во базы в 1 шт упаковки',
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uk_goods_packaging_goods` (`f_goods`),
  KEY `idx_goods_packaging_base` (`f_base`),
  CONSTRAINT `chk_goods_packaging_qty` CHECK (`f_qty` > 0),
  CONSTRAINT `chk_goods_packaging_diff` CHECK (`f_goods` <> `f_base`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_packaging`
--

LOCK TABLES `c_goods_packaging` WRITE;
/*!40000 ALTER TABLE `c_goods_packaging` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_packaging` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_partner`
--

DROP TABLE IF EXISTS `c_goods_partner`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_partner` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_partner` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `Индекс 2` (`f_partner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_partner`
--

LOCK TABLES `c_goods_partner` WRITE;
/*!40000 ALTER TABLE `c_goods_partner` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_partner` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_predefined_list`
--

DROP TABLE IF EXISTS `c_goods_predefined_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_predefined_list` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_list` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_predefined_list`
--

LOCK TABLES `c_goods_predefined_list` WRITE;
/*!40000 ALTER TABLE `c_goods_predefined_list` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_predefined_list` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_price_order`
--

DROP TABLE IF EXISTS `c_goods_price_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_price_order` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_state` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_body` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_body`)),
  `lu` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_price_order`
--

LOCK TABLES `c_goods_price_order` WRITE;
/*!40000 ALTER TABLE `c_goods_price_order` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_price_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_prices`
--

DROP TABLE IF EXISTS `c_goods_prices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_prices` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_goods` int(11) DEFAULT NULL,
  `f_currency` int(11) DEFAULT NULL,
  `f_price1` float DEFAULT NULL,
  `f_price2` float DEFAULT NULL,
  `f_price1disc` float DEFAULT NULL,
  `f_price2disc` float DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`),
  KEY `fk_goods_price_currency` (`f_currency`),
  KEY `fk_goods_id` (`f_goods`),
  CONSTRAINT `fk_goods_id` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_goods_price_currency` FOREIGN KEY (`f_currency`) REFERENCES `e_currency` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_goods_price_goods` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_prices`
--

LOCK TABLES `c_goods_prices` WRITE;
/*!40000 ALTER TABLE `c_goods_prices` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_prices` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_goods_prices_trigger_bi 
BEFORE INSERT ON c_goods_prices
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_goods_prices_trigger_bu 
BEFORE UPDATE ON c_goods_prices
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `c_goods_prop_log`
--

DROP TABLE IF EXISTS `c_goods_prop_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_prop_log` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` datetime NOT NULL DEFAULT current_timestamp(),
  `f_user` int(11) NOT NULL DEFAULT 0,
  `f_rolled` tinyint(4) NOT NULL DEFAULT 0,
  `f_rolled_date` datetime DEFAULT NULL,
  `f_rolled_user` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`),
  KEY `idx_goods_prop_log_date` (`f_date`),
  KEY `idx_goods_prop_log_rolled` (`f_rolled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_prop_log`
--

LOCK TABLES `c_goods_prop_log` WRITE;
/*!40000 ALTER TABLE `c_goods_prop_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_prop_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_scancode`
--

DROP TABLE IF EXISTS `c_goods_scancode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_scancode` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_code` varchar(32) NOT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_receipt` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_scancode`
--

LOCK TABLES `c_goods_scancode` WRITE;
/*!40000 ALTER TABLE `c_goods_scancode` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_scancode` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_scancode_counter`
--

DROP TABLE IF EXISTS `c_goods_scancode_counter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_scancode_counter` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_digitsnumber` tinyint(4) DEFAULT NULL,
  `f_counter` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_scancode_counter`
--

LOCK TABLES `c_goods_scancode_counter` WRITE;
/*!40000 ALTER TABLE `c_goods_scancode_counter` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_scancode_counter` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_size`
--

DROP TABLE IF EXISTS `c_goods_size`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_size` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_size`
--

LOCK TABLES `c_goods_size` WRITE;
/*!40000 ALTER TABLE `c_goods_size` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_size` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_sizes`
--

DROP TABLE IF EXISTS `c_goods_sizes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_sizes` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_size` int(11) DEFAULT NULL,
  `f_name` varchar(8) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_sizes`
--

LOCK TABLES `c_goods_sizes` WRITE;
/*!40000 ALTER TABLE `c_goods_sizes` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_sizes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_special_prices`
--

DROP TABLE IF EXISTS `c_goods_special_prices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_special_prices` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_partner` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_special_prices`
--

LOCK TABLES `c_goods_special_prices` WRITE;
/*!40000 ALTER TABLE `c_goods_special_prices` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_special_prices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_tr`
--

DROP TABLE IF EXISTS `c_goods_tr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_tr` (
  `f_goods_id` int(11) NOT NULL,
  `f_lang` varchar(8) NOT NULL,
  `f_name` varchar(255) NOT NULL,
  `f_description` text DEFAULT NULL,
  PRIMARY KEY (`f_goods_id`,`f_lang`),
  KEY `idx_c_goods_tr_lang` (`f_lang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_tr`
--

LOCK TABLES `c_goods_tr` WRITE;
/*!40000 ALTER TABLE `c_goods_tr` DISABLE KEYS */;
INSERT INTO `c_goods_tr` (`f_goods_id`, `f_lang`, `f_name`, `f_description`) VALUES (900388,'en','ԿԱՊՈՒՉԻՆՈ ԱՐՈՄԱ ԿԱՐԱՄԵԼ',NULL),
(900388,'ru','ՄԱԿ ԿԱՊՈՒՉԻՆՈ',NULL),
(900389,'en','ԳԼԱՍԵ ԷՍՍՊՐԵՍՈՅՈՎ','էսսպրեսո, պաղպաղակ 100գ'),
(900389,'ru','ԳԼԱՍԵ',NULL),
(900390,'en','ՆԵՍԿԱՖՖԵ',NULL),
(900390,'ru','ՆԵՍԿՈՖՖԵ',NULL),
(900391,'en','ՍԵՎ ԹԵՅ',NULL),
(900391,'ru','ՍԵՎ ԹԵՅ',NULL),
(900392,'en','ԿԱՆԱՉ ԹԵՅ',NULL),
(900392,'ru','ԿԱՆԱՉ ԹԵՅ',NULL),
(900393,'en','ԿՈՃԱՊՂՊԵՂՈՎ ԹԵՅ','ԿՈՃԱՊՂՊԵՂ 30 գր, սև թեյ 2 գր /1 թ․գ/, կիտրոն 0,5, նարինջ 1/4'),
(900393,'ru','ԽՈՏԱԲՈՒՅՍԵՐՈՎ ԹԵՅ',NULL),
(900394,'en','ԿԱՐԿԱԴԵ ԹԵՅ',NULL),
(900394,'ru','ԿԱՐԿԱԴԵ ԹԵՅ',NULL),
(900395,'en','ՉԻՉԽԱՆՈՎ  ԹԵՅ','Չիչխանի պյուրե 30մլ, կիտրոն 0,5 հատ,  նարինջ 1/4 հատ, սև թեյ 2գր /1 թգ/'),
(900395,'ru','ԱՊԼԻՊԻԽԱՅՈՎ ԹԵՅ',NULL),
(900396,'en','ՄՐԳԱՅԻՆ ԹԵՅ',NULL),
(900396,'ru','ՄՐԳԱՅԻՆ ԹԵՅ',NULL),
(900397,'en','ԿՈԿԱ-ԿՈԼԱ','0,5'),
(900397,'ru','ԿՈԿԱ-ԿՈԼԱ',NULL),
(900398,'en','ՖԱՆՏԱ','0,5'),
(900398,'ru','ՖԱՆՏԱ',NULL),
(900399,'en','ՍՓՐԱՅԹ','0,5'),
(900399,'ru','ՍՊՐԱՅԴ',NULL),
(900400,'en','ՋԵՐՄՈՒԿ 0,33ՄԼ','0,33'),
(900400,'ru','ՋԵՐՄՈՒԿ 0,5Լ',NULL),
(900401,'en','ԲՅՈՒՐԵՂ',NULL),
(900401,'ru','ԲՅՈՒՐԵՂ 0,5Լ',NULL),
(900402,'en','ԲՆԱԿԱՆ ՀՅՈՒԹ','350 մլ'),
(900402,'ru','ԲՆԱԿԱՆ ՀՅՈՒԹ  / 1 ԲԱԺԱԿ /',NULL),
(900403,'en','ՌԵԴ ԲՈՒԼ','Red Bull  էներգետիկ ըմպելիք'),
(900403,'ru','ՌԵԴ ԲՈՒԼ',NULL),
(900404,'en','ԷՍԿԻՄՈ','սպասարկման տոկոս է ավելանալու'),
(900404,'ru','ԷՍԿԻՄՈ',NULL),
(900405,'en','ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ  /ALPEN GOLD/','վաճառեք շտրիխով'),
(900405,'ru','ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ  /ALPEN GOLD/',NULL),
(900406,'en','ՌԱՖԱԵԼՈ  /1 ՀԱՏ/','1 հատիկ'),
(900406,'ru','ՌԱՖԱԵԼՈ  /1 ՀԱՏ/',NULL),
(900407,'en','ՇՈԿՈԼԱԴԵ ՊԱՂՊԱՂԱԿ  /200ԳՐ/','200գր /Փինք բերիի/'),
(900407,'ru','ՇՈԿՈԼԱԴԵ ՊԱՂՊԱՂԱԿ  /200ԳՐ/',NULL),
(900408,'en','ՋԵԿ ԴԵՆԻԵԼՍ  ՎԻՍԿԻ','50  մլ'),
(900408,'ru','ՋԵԿ ԴԵՆԻԵԼՍ  /50Գ./',NULL),
(900409,'en','ԳՐԱՆԴՍ ՎԻՍԿԻ','50մլ Grants'),
(900409,'ru','ԳՐԱՆԴ',NULL),
(900410,'en','ԱԲՍԱԼՅՈՒՏ ՕՂԻ','50 ml Absolute'),
(900410,'ru','ԱՊՍԱԼՅՈՒՏ',NULL),
(900411,'en','ԿՈՍԿԵՆԿՈՐՈՎԱ ՕՂԻ','50 մլ'),
(900411,'ru','ԿՈՍԿԵՆԿՈՐՈՎԱ',NULL),
(900412,'en','ԱՐԱՐԱՏ  5* ԿՈՆՅԱԿ','50մլ'),
(900412,'ru','ԱՐԱՐԱՏ  5*',NULL),
(900413,'en','ԱԽԹԱՄԱՐ ԿՈՆՅԱԿ','50 մլ'),
(900413,'ru','ԱԽԹԱՄԱՐ',NULL),
(900414,'en','ԳԱՐԵՋՈՒՐ HEINEKEN 0.33Լ ԱՊԱԿԵ ՏԱՐԱ',NULL),
(900414,'ru','ՀԵՆԻԿԵՆ',NULL),
(900415,'en','ԳԱՐԵՋՈՒՐ MILLER 0.33Լ  ԱՊԱԿԻ',NULL),
(900415,'ru','ՄԻԼԼԵՌ',NULL),
(900416,'en','ՉԻՊՍ','Pringles ապրանքանիշ\n\n\n\n\nPringles ապրանքանիշ\n\n\n1 տուփ Pringles 2 բաժին է'),
(900416,'ru','ՉԻՊՍ 0.5 ԲԱԺԻՆ',NULL),
(900417,'en','ՊԻՍՏԱԿ','150 գր'),
(900417,'ru','ՊԻՍՏԱԿ  /1ԲԱԺԻՆ/',NULL),
(900418,'en','ԶԵՅԹՈՒՆ Կ.Ս  /1 ԲԱԺԻՆ/',NULL),
(900418,'ru','ԶԵՅԹՈՒՆ Կ.Ս  /1 ԲԱԺԻՆ/',NULL),
(900419,'en','ԿՏՐՏԱԾ ԳԱԶԱՐ','1 ԳԱԶԱՐ ԱՓՍԵՈՎ'),
(900419,'ru','ԴԱՐՉԻՆ',NULL),
(900420,'en','ԿԻՏՐՈՆ',NULL),
(900420,'ru','ԿԻՏՐՈՆ',NULL),
(900421,'en','ՄԱԿ ԹԵՅ',NULL),
(900421,'ru','ՄԱԿ ԹԵՅ',NULL),
(900422,'en','ՆԵՍԿՈՖՖԵ ԿԱԹՈՎ',NULL),
(900422,'ru','ՆԵՍԿՈՖՖԵ ԿԱԹՈՎ',NULL),
(900423,'en','ԸՆԿՈՒՅԶԻ ՄՈՒՐԱԲԱ','1 բանկան 2 բաժին է'),
(900423,'ru','ԸՆԿՈՒՅԶԻ ՄՈՒՐԱԲԱ',NULL),
(900424,'en','ՀՈՆԻ ՄՈՒՐԱԲԱ','1 բանկան 2 բաժին է'),
(900424,'ru','ՀՈՆԻ ՄՈՒՐԱԲԱ',NULL),
(900425,'en','ԿԵՌԱՍԻ ՄՈՒՐԱԲԱ','1 բանկան 2 բաժին է'),
(900425,'ru','ԿԵՌԱՍԻ ՄՈՒՐԱԲԱ',NULL),
(900426,'en','ՄՈՐՈՒ ՄՈՒՐԱԲԱ','1 բանկան 2 բաժին է'),
(900426,'ru','ՄՈՐՈՒ ՄՈՒՐԱԲԱ',NULL),
(900427,'en','ՋԵԿ ԴԵՆԻԵԼՍ ՀՈՆԵՅ','50 մլ'),
(900427,'ru','ՋԵԿ ԴԵՆԻԵԼՍ ՀՈՆԵՅ',NULL),
(900428,'en','VIP ՍՐԱՀ ՄՈՒՏՔԱՎՃԱՐ',NULL),
(900428,'ru','VIP ՍՐԱՀ ՄՈՒՏՔԱՎՃԱՐ',NULL),
(900429,'en','ԴԵՂՁԻ ԹԵՅ',NULL),
(900430,'en','ՍԵՎ ՍՈՒՐՃ',NULL),
(900431,'en','ԿՐԿ ԷՍՊՐԵՍՍՈ',NULL),
(900432,'en','ԱՄԵՐԻԿԱՆՈ',NULL),
(900433,'en','ԿԱՊՈՒՉԻՆՈ',NULL),
(900434,'en','ԼԱՏՏԵ',NULL),
(900435,'en','ՏԱՔ ՇՈԿՈԼԱԴ',NULL),
(900436,'en','ԼԵՌՆԱՅԻՆ ՓՈՒՆՋ',NULL),
(900437,'en','ՌՈՅԲՈՒՇ ՄԱՐԱԿԵՇ',NULL),
(900438,'en','ՊՈՒԵՌ',NULL),
(900439,'en','ԿՈՃԱՊՂՊԵՂՈՎ ՉԻՉԽԱՆՈՎ  ԹԵՅ','կոճապղպեղ 30 գր, մոնին 30գր/չիչխանի պյուրե/, լիմոն, նարինջ'),
(900440,'en','ՋԵՅՄՍՈՆ ՎԻՍԿԻ','50 մլ   Վիսկի Jameson'),
(900441,'en','ՆԱԻՐԻ ԿՈՆՅԱԿ','50 մլ'),
(900442,'en','ԳԱՐԵՋՈՒՐ  CORONA EXTRA   0.33Լ ԱՊԱԿԵ ՏԱՐԱ',NULL),
(900443,'en','ԷՍՊՐԵՍՍՈ  ՍՈՒՐՃ','հատիկ սուրճ 10 գ, շաք-զ, սառույց'),
(900444,'en','ՋԱԳԵՐՄԵՅՍՏԵՐ ԼԻԿՅՈՐ','50 ml Liqueur Jagermeister'),
(900445,'en','ԲԵՅԼԻԶ ԼԻԿՅՈՐ','50 մլ Baileys Original'),
(900446,'en','ՄԱՐՏԻՆԻ ԲՅԱՆԿՈ','50 մլ Martini Bianco'),
(900447,'en','ԿԱԹ','100մլ'),
(900448,'en','ԸՆԴԵՂԵՆԻ ՏԵՍԱԿԱՆԻ/1 ԲԱԺԻՆ/',NULL),
(900449,'en','ՍԵՎ ԹԵՅ ՄԵԽԱԿ ԴԱՐՉԻՆ',NULL),
(900450,'en','ՋԵՐԿԻ',NULL),
(900451,'en','ԳԻՆԻ ԻՋԵՎԱՆ ՍՊԻՏԱԿ 750ՄԼ','վաճառվում է շշով 750մլ'),
(900452,'en','ԳԻՆԻ ԻՋԵՎԱՆ  ԿԱՐՄԻՐ 750ՄԼ','վաճառվում է շշով, 750 մլ'),
(900453,'en','ԲԵԼՈՒԳԱ ՕՂԻ','50 մլ   Beluga'),
(900454,'en','ՓԱՐԻԶՅԱՆ ՍՈՒՐՃ',NULL),
(900455,'en','ՄԻԼՔ ՇԵՅՔ ՎԱՆԻԼԱՅԻՆ','պաղպ 100գր, կաթ 120գր, մոնինի 30գր'),
(900456,'en','ՄԻԼՔ ՇԵՅՔ ՇՈԿՈԼԱԴԵ','պաղպ 100գր, կաթ 120գր, մոնինի 30գր'),
(900457,'en','ՄԻԼՔ ՇԵՅՔ  ԲԱՆԱՆ ԵԼԱԿ','1 բանան, պաղպա 100գր, ելակ 3 հատ, մոնինի 20գր, կաթ 120գր'),
(900458,'en','ԼԻՄՈՆԱԴ ՑԻՏՐՈՒՍԱՅԻՆ',NULL),
(900459,'en','ԼԻՄՈՆԱԴ ՀԱՏԱՊՏՂԱՅԻՆ',NULL),
(900460,'en','ԼԻՄՈՆԱԴ ՄԱՌԱԿՈՒՅԱ',NULL),
(900461,'en','ՄՈԽԻՏՈ ՈՉ ՈԳԵԼԻՑ',NULL),
(900462,'en','ՄՈԽԻՏՈ ՈԳԵԼԻՑ',NULL),
(900463,'en','ԱՆՉԱՆ ԹԵՅ',NULL),
(900464,'en','ԷՐԼ ԳՐԵՅ',NULL),
(900465,'en','ՇԻՎԱԶ 12 ՎԻՍԿԻ','50մլ Վիսկի Chivas Regal'),
(900466,'en','ԱՐԱՐԱՏ ԿՈՆՅԱԿ ԾԻՐԱՆԻ ՀԱՄՈՎ','50մլ'),
(900467,'en','ԱՐԱՐԱՏ ԿՈՆՅԱԿ ՍՈՒՐՃԻ ՀԱՄՈՎ','50 մլ'),
(900468,'en','ԼԱՏՏԵ ՄԱԿԻԱՏՈ ԱՐՈՄԱ ՎԱՆԻԼ',NULL),
(900469,'en','ԼԱՏՏԵ ՄԱԿԻԱՏՈ',NULL),
(900470,'en','ԿԱՊՈՒՉԻՆՈ ԱՐՈՄԱ ՎԱՆԻԼ',NULL),
(900471,'en','ԼԻՄՈՆԱԴ ՑԻՏՐՈՒՍ ԳՐԱՖԻՆ',NULL),
(900472,'en','ԼԻՄՈՆԱԴ ՀԱՏԱՊՏՂԱՅԻՆ ԳՐԱՖԻՆ',NULL),
(900473,'en','ԼԻՄՈՆԱԴ ՄԱՌԱԿՈՒՅԱ ԳՐԱՖԻՆ',NULL),
(900474,'en','ԳԱԶԱՐԻ ՖՐԵՇ','գազար 2 հատ'),
(900475,'en','ԽՆՁՈՐԻ ՖՐԵՇ','խնձոր 2 հատ'),
(900476,'en','ՆԱՐՆՋԻ ՖՐԵՇ','նարինջ 2 հատ'),
(900477,'en','ԹՈՒՐԻՆՋ ՖՐԵՇ','թուրինջ 2 հատ'),
(900478,'en','ՍԱՌԸ ԹԵՅ',NULL),
(900479,'en','ՍԵՎ ԹԵՅ ՀԱՎԵԼՈՒՄՆԵՐՈՎ',NULL),
(900480,'en','ԿԱՆԱՉ ԹԵՅ ՀԱՎԵԼՈՒՄՆԵՐՈՎ',NULL),
(900481,'en','ԿՐԵՊ ՆՈՒՏԵԼԱՅՈՎ ԵՎ ՄՐԳԵՐՈՎ',NULL),
(900482,'en','ԲԵԼԳԻԱԿԱՆ ՎԱՖԼԻ ՆՈՒՏԵԼԱՅՈՎ ԵՎ ՄՐԳԵՐՈՎ',NULL),
(900483,'en','ԸՆԴԵՂԵՆ',NULL),
(900484,'en','ՊԱՂՊԱՂԱԿ ՄՐԳԵՐՈՎ      200ԳՐ /ՓԻՆՔ ԲԵՐԻԻ/+ՄԻՐԳ 150 ԳՐԱՄ','200ԳՐ /ՓԻՆՔ ԲԵՐԻԻ/+ՄԻՐԳ 150 ԳՐԱՄ'),
(900485,'en','ԲԵԼԳԻԱԿԱՆ ՎԱՖԼԻ ՊԱՂՊԱՂԱԿՈՎ',NULL),
(900486,'en','ԹԵՅ ՑԻՏՐՈՒՍԱՅԻՆ',NULL),
(900487,'en','ԹԵՅ ՀԱՏԱՊՏՂԱՅԻՆ',NULL),
(900488,'en','ՀԵՆՆԵՍԻ ԿՈՆՅԱԿ','50 մլ'),
(900489,'en','------------------TEQUILA SIERRA SILVER',NULL),
(900490,'en','ՇԱՄՊԱՅՆ ՄԱՅՈՏ','վաճ է շշով'),
(900491,'en','ԲԱԼԱՆԹԱՅՆՍ ՎԻՍԿԻ','50մլ'),
(900492,'en','ՀՈԹ-ԴՈԳ ԱՆՁՆԱԿԱԶՄԻ',NULL),
(900493,'en','ԲԱԿԱՐԴԻ','50մլ'),
(900494,'en','ՏԵՐԵԱ ՍԻԼՎԵՐ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA PURPLEWA MNT S50 PRI 20 SLI'),
(900495,'en','ՏԵՐԵԱ ՄԱՆՈՒՇԱԿ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA PURPLEWA MNT S50 PRI 20 SLI'),
(900496,'en','ՏԵՐԵԱ ԱՐԵՒ ՄԱՐԳ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA SUN PEARL S50 PRI 20 SLI'),
(900497,'en','ՏԵՐԵԱ ՄԵՆԹՈԼ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA TURQUOISE MNT S50 PRI 20 SLI'),
(900498,'en','ՏԵՐԵԱ ԻԼՅՈՒՄԱ ԳՐԵՅ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',NULL),
(900499,'en','ՏԵՐԵԱ ԻԼՅՈՒՄԱ ՅԵԼՈՈՒ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/',NULL),
(900500,'en','ՖԻԹ ՌԵԳՈՒՅԼԱՐ /ԾԽԱԽՈՏ/',NULL),
(900501,'en','ՖԻԹ ԿՐԻՊՍ ՄԻՆՏ /ԾԽԱԽՈՏ/',NULL),
(900502,'en','ՀԻԹՍ  ՍԻԼՎԵՐ ԼԵՅԲԼ /ԾԽԱԽՈՏ/',NULL),
(900503,'en','ՀԻԹՍ  ԹՈՒՐՔՈԻԶ ԼԵՅԲԼ /ԾԽԱԽՈՏ/',NULL),
(900504,'en','ՀԻԹՍ  ԱՄԲԵՐ ԼԵՅԲԼ /ԾԽԱԽՈՏ/',NULL),
(900505,'en','ՊԱՌԼԱՄԵՆՏ ՍԻԼՎԵՌ /ԾԽԱԽՈՏ/','Parliament Silver'),
(900506,'en','ՊԱՌԼԱՄԵՆՏ ԱՔՎԱ /ԾԽԱԽՈՏ/','Parliament Aqua'),
(900507,'en','ՊԱՌԼԱՄԵՆՏ ՆԱՅԹ /ԾԽԱԽՈՏ/','Parliament Night'),
(900508,'en','ՖՄ ԿՈՄՊԱԿՏ ԿՍ ԲԼԵՔ  /ԾԽԱԽՈՏ/','PM Compact KS'),
(900509,'en','ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ՍՍԼ ԱՔՈՒԱ /ԾԽԱԽՈՏ/','Parliament Soho SSL Aqua'),
(900510,'en','ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ՍՍԼ ԱՐԾԱԹ /ԾԽԱԽՈՏ/','Parliament Soho SSL Silver'),
(900511,'en','ՊԱՌԼԱՄԵՆՏ ԱՔՎԱ ՍՈՀՈ ԿԱՊՈՒՅՏ /ԾԽԱԽՈՏ/','Parliament Soho Aqua Blue'),
(900512,'en','ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ԱՐԾԱԹ /ԾԽԱԽՈՏ/','Parliament Soho Silver'),
(900513,'en','ՊԱՌԼԱՄԵՆՏ ՌԵԶԵՐՎ /ԾԽԱԽՈՏ/','Parliament Reserve'),
(900514,'en','ՊԱՌԼԱՄԵՆՏ ԿԱՌԱՏ ԲԼՅՈՒ /ԾԽԱԽՈՏ/','Parliament Carat Blue'),
(900515,'en','ՊԱՌԼԱՄԵՆՏ ԿԱՌԱՏ 1 /ԾԽԱԽՈՏ/','Parliament Carat 1 mg'),
(900516,'en','ՄԱՐԼԲՈՐՈ ՖԱՅՆ ԹԱՉ /ԾԽԱԽՈՏ/','Marlboro Fine touch'),
(900517,'en','ՄԱՐԼԲՈՐՈ ՍԻԼՎԵՐ ԲԼՅՈՒ /ԾԽԱԽՈՏ/','Marlboro Silver Blue'),
(900518,'en','ՄԱՐԼԲՈՐՈ ՌԵԴ /ԾԽԱԽՈՏ/','Marlboro Red'),
(900519,'en','ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ ԿԱՊՈՒՅՏ  XSL /ԾԽԱԽՈՏ/','Marlboro Compact Blue XSL'),
(900520,'en','ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ  ԳՈԼԴ  XSL  /ԾԽԱԽՈՏ/','Marlboro Compact Gold XSL'),
(900521,'en','ՄԱՐԼԲՈՐՈ ԳՈԼԴ /ԾԽԱԽՈՏ/',NULL),
(900522,'en','ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ ԳՈԼԴ /ԾԽԱԽՈՏ/',NULL),
(900523,'en','ՄԱՐԼԲՈՐՈ ԿՈՄՊԱԿՏ ԿԱՊՈՒՅՏ /ԾԽԱԽՈՏ/',NULL),
(900524,'en','ՄԱՐԼԲՈՐՈ  ՊՐԵՄԻՈՒՄ ԲԼԱՔ /ԾԽԱԽՈՏ/','ՄԱրԼԲ. ՊՐԵՄԻՈՒՄ ԲԼԱՔ'),
(900525,'en','ՄԱՐԼԲՈՐՈ ԹԱՉ ՏԻՏԱՆԻՈՒՄ /ԾԽԱԽՈՏ/','Marlboro Touch Titanium'),
(900526,'en','ՄԱՐԼԲՈՐՈ ԹԱՉ 4 /ԾԽԱԽՈՏ/','Marlboro Touch 4 MG'),
(900527,'en','ՄԱՐԼԲՈՐՈ ՓՐԱՅՄ ԹԱՉ 1/ԾԽԱԽՈՏ/','Marlboro Touch 1 mg'),
(900528,'en','ՄԱՐԼԲՈՐՈ ԹԱՉ 6 /ԾԽԱԽՈՏ/','Marlboro Touch 6 MG'),
(900529,'en','ՖՄ ՍՈՒՍԼԻԲԼՅՈՒ 100 /ԾԽԱԽՈՏ/','PM Susliblu 100'),
(900530,'en','ՖՄ ՍԻԼՎԵՌ 100 /ԾԽԱԽՈՏ/','PM Spslsil 100'),
(900531,'en','ՖՄ ԿՈՄՊԱԿՏ ԲԼՅՈՒ ԿՍ /ԾԽԱԽՈՏ/','PM Compact Blue KS'),
(900532,'en','ԷԼ ԷՄ ԼՈՖԹ ՍԻ ԲԼՅՈՒ /ԾԽԱԽՈՏ/','L&M Loft Sea Blue'),
(900533,'en','ԷԼ ԷՄ ԼՈՖԹ ՆԵՈՆ /ԾԽԱԽՈՏ/','L&M Loft Neon  Blue'),
(900534,'en','ԷԼ ԷՄ ԼՈՖԹ ԲԼՅՈՒ /ԾԽԱԽՈՏ/','L&M Loft Blue'),
(900535,'en','ԷԼ ԷՄ ՄՈՈՒՇՆ ԱՐԾԱԹ /ԾԽԱԽՈՏ/','L&M Motion Silver KS SSL'),
(900536,'en','ԲԱԻՇԱ ՄՈՒՎ ՈՆ /ԾԽԱԽՈՏ/',NULL),
(900537,'en','ԲԱԻՇԱ ՔՐԻՄՍՈՆ ՈՆ /ԾԽԱԽՈՏ/','BAISHA CRIMSON ON'),
(900538,'en','ԲԱՐԻՇԱ ԲՐՈՆԶ /ԾԽԱԽՈՏ/','BAISHA BRONZE'),
(900539,'en','ԲԱԻՇԱ ՍԿԱՐԼԵՏ ՈՆ /ԾԽԱԽՈՏ/','BAISHA SCARLET ON'),
(900540,'en','ԲԱԻՇԱ ԱԶՈՒՐ /ԾԽԱԽՈՏ/',NULL),
(900541,'en','ԲԱԻՇԱ ՆԵՈՆ ՈՆ /ԾԽԱԽՈՏ/','BAISHA NEON ON'),
(900542,'en','ԱՄԵՐԻԿԱՆ ԲԼԵՆԴ ՄՈՒՆ ՕՐԻԳԻՆԱԼ /ԾԽԱԽՈՏ/','AMERICAN BLEND MOON ORIGINA'),
(900543,'en','ՀԻԹՍ ՅԵԼՈՈՒ /ԾԽԱԽՈՏ/',NULL),
(900544,'en','ՌԵԴ ԼԵՅԲԼ ՎԻՍԿԻ','50մլ  Johnnie Walker Red Label'),
(900545,'en','ԲԼԵՔ ԼԵՅԼԲ ՎԻՍԿԻ','50 մլ  Ջոննի Վոլքեր Բլեք Լեյբլ'),
(900546,'en','ՏԵՐԵԱ ԲԵԺ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ /','TEREA BEIGE S50 PRI 20 SLI / Տերեա բեժ'),
(900547,'en','ՏԵՐԵԱ ԿԱՆԱՉ  TOURQOUSE/ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA GREEN MNT S50 PRI 20 SLI/Տերեա կանաչ'),
(900548,'en','ՏԵՐԵԱ ԹԻԿ /ԷԼԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA TEAK S50 PRI 20 SLI'),
(900549,'en','ՏԵՐԵԱ ԱՄԲԵՐ /ՍԱԹԻ/ ԴԵՂՆԱՎՈՒՆ-ՆԱՐՆՋԱԳՈՒՅՆ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA AMBER S50 PRI 20 SLI/ նախկին սաթի/'),
(900550,'en','ՏԵՐԵԱ ԴԵՂԻՆ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','Տերեա դեղին/ TEREA YELLOW S50 PRI 20 SLI'),
(900551,'en','ՖԻԹ ԾՈՎԱՅԻՆ ԱՆԱՆՈՒԽ MARINE /ԾԽԱԽՈՏ/',NULL),
(900552,'en','ՖԻԹ ՌԵԳՈՒԼՅԱՐ ԴԵՂԻՆ /ԾԽԱԽՈՏ/',NULL),
(900553,'en','ՖԻԹ ՌԵԳՈՒԼՅԱՐ ՍՔԱՅ /ԾԽԱԽՈՏ/',NULL),
(900554,'en','ՊԱՌԼԱՄԵՆՏ ՍՍ /ԾԽԱԽՈՏ/','ՊԱՌԼԱՄԵՆՏ ՍՍ /ԾԽԱԽՈՏ/'),
(900555,'en','ՍԻԳԱՐՈՆ ԲԻԳ ԲՈՍՍ',NULL),
(900555,'ru','Սիգարոն Big Boss',NULL),
(900556,'en','Սիգարոն Compatto Սև',NULL),
(900556,'ru','Սիգարոն Compatto Սև',NULL),
(900557,'en','Սիգարոն Compatto Սպիտակ',NULL),
(900557,'ru','Սիգարոն Compatto Սպիտակ',NULL),
(900558,'en','ՍԻԳԱՐՈՆ ՌՈՅԱԼ ՍԼԻՄՍ  ՄԵՆԹՈԼ',NULL),
(900558,'ru','Սիգարոն Royal Slims մենթոլ',NULL),
(900559,'en','Սիգարոն Superslims մենթոլ',NULL),
(900559,'ru','Սիգարոն Superslims մենթոլ',NULL),
(900560,'en','ՍԻԳԱՐՈՆ ՄԱԳՆԵՏ ԿԱՊՈՒՅՏ',NULL),
(900560,'ru','Սիգարոն Մագնետ',NULL),
(900561,'en','Սիգարոն Ուլտրա սլիմս սև',NULL),
(900561,'ru','Սիգարոն Ուլտրա սլիմս սև',NULL),
(900562,'en','Սիգարոն Ուլտրա սլիմս սպիտակ',NULL),
(900562,'ru','Սիգարոն Ուլտրա սլիմս սպիտակ',NULL),
(900563,'en','Սիգարոն Ռոյալ սև',NULL),
(900563,'ru','Սիգարոն Ռոյալ սև',NULL),
(900564,'en','Սիգարոն Ռոյալ սպիտակ',NULL),
(900564,'ru','Սիգարոն Ռոյալ սպիտակ',NULL),
(900565,'en','Սիգարոն Սուպեր սլիմս սև',NULL),
(900565,'ru','Սիգարոն Սուպեր սլիմս սև',NULL),
(900566,'en','Սիգարոն Սուպեր սլիմս սպիտակ',NULL),
(900566,'ru','Սիգարոն Սուպեր սլիմս սպիտակ',NULL),
(900567,'en','Սիգարոն Ցենտր Compatto Կապույտ',NULL),
(900567,'ru','Սիգարոն Ցենտր Compatto Կապույտ',NULL),
(900568,'en','Սիգարոն Ցենտր Super Slims Կապույտ',NULL),
(900568,'ru','Սիգարոն Ցենտր Super Slims Կապույտ',NULL),
(900569,'en','Սիգարոն Ցենտր Super Slims Կարմիր',NULL),
(900569,'ru','Սիգարոն Ցենտր Super Slims Կարմիր',NULL),
(900570,'en','Սիգարոն Ցենտր Սուպերսլիմս Սև',NULL),
(900570,'ru','Սիգարոն Ցենտր Սուպերսլիմս Սև',NULL),
(900571,'en','Սիգարոն Ցենտր Քոմփատտո Սև',NULL),
(900571,'ru','Սիգարոն Ցենտր Քոմփատտո Սև',NULL),
(900572,'en','Սիգարոն Քինգ սայզ սև',NULL),
(900572,'ru','Սիգարոն Քինգ սայզ սև',NULL),
(900573,'en','Սիգարոն Քինգ սայզ սպիտակ',NULL),
(900573,'ru','Սիգարոն Քինգ սայզ սպիտակ',NULL),
(900574,'en','Սիգարոն Ֆանտոմ',NULL),
(900574,'ru','Սիգարոն Ֆանտոմ',NULL),
(900575,'en','ՏԵՐԵԱ ՕԱԶԻՍ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','Տերեա օազիս/ TEREA OASIS PEARL S50 PRI 20 SLI'),
(900576,'en','ՏԵՐԵԱ ՍԻԵՆՆԱ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','Տերեա սիեննա/ TEREA SIENNA S50 PRI 20 SLI'),
(900577,'en','ՍԻԳԱՐՈՆ ԼԵԳԵՆԴ','Սիգարոն Լեգենդ'),
(900578,'en','ՏԵԿԻԼԼԱ ՍԻԵՐԱ ՍԻԼՎԵՐ',NULL),
(900579,'en','ՋԵԿ ԴԵՆԻԵԼՍ ԽՆՁՈՐ ՎԻՍԿԻ','50 մլ'),
(900580,'en','ՍԻԳԱՐԵՏ ARARAT 3100 /ՍԵՌԻ ՄԵՏԱՂԱԿԱՆ/','ՍԻԳԱՐԵՏ ARARAT  GRAND COLLECTION 84/7.9'),
(900581,'en','ՍԻԳԱՐԵՏ ARARAT 1600','ՍԻԳԱՐԵՏ ARARAT EXCLUSIVE 115/7.3'),
(900582,'en','ՍԻԳԱՐԵՏ LAZUR 1300','Սիգարետ Ararat LAZUR Fresh Pack 84/5.4'),
(900583,'en','ՍԻԳԱՐԵՏ ARARAT 1200 /ԿԱՊՈՒՅՏ/','ՍԻԳԱՐԵՏ ARARAT CHARCOAL 100MM 6.2'),
(900584,'en','ՍԻԳԱՐԵՏ AKHTAMAR 2600','ՍԻԳԱՐԵՏ AKHTAMAR GRAND COLLECTION 100/6.2'),
(900585,'en','ՍԻԳԱՐԵՏ AKHTAMAR 800','ՍԻԳԱՐԵՏ AKHTAMAR ORIGINAL 100/6.2'),
(900586,'en','ՍԻԳԱՐԵՏ ARARAT 3100 /ՍԵՒ ՄԵՏԱՂԱԿԱՆ/','Սիգարետ Ararat  Grand Collection 100/6.2'),
(900587,'en','ՍԻԳԱՐԵՏ ARARAT 1200 /ՍՊԻՏԱԿ/','Սիգարետ Ararat՝. Charcoal 100/5.4  RC'),
(900588,'en','ՍԻԳԱՐԵՏ ARARAT 1200/ ՍԵՒ/','Սիգարետ Ararat Black 84/5.4'),
(900589,'en','ՍԻԳԱՐԵՏ ARARAT 1200 /ՍԵՌԻ/','Սիգարետ Ararat Exclusive 84/5.4'),
(900590,'en','ՍԻԳԱՐԵՏ AKHTAMAR 1100','Սիգարետ Akhtamar Black Flame Exclusive 115/7.3'),
(900591,'en','ՄԵՏԱԽԱ ԿՈՆՅԱԿ  ՃԵՆԱՊԱԿԵ ՇՇՈՎ 750 ՄԼ/ՀՈՒՆԱԿԱՆ/',NULL),
(900592,'en','ՌՈՄ ԲԱՐՍԵԼՈ 0,7','վաճ է շշով      RUM \"BARSELO\" 0.7L'),
(900593,'en','ԳԱՐԵՋՈՒՐ HEINEKEN 0.33Լ ՄԵՏԱՂԱԿԱՆ/ՏԱՐԱ',NULL),
(900594,'en','ԳԱՐԵՋՈՒՐ  CORONA EXTRA   0.33Լ ՄԵՏԱՂԱԿԱՆ/ՏԱՐԱ',NULL),
(900595,'en','ԳԱՐԵՋՈՒՐ MILLER 0.43Լ  ՄԵՏԱՂԱԿԱՆ /ՏԱՐԱ',NULL),
(900596,'en','ԳԱՐԵՋՈՒՐ СТАРЫЙ МЕЛЬНИК  0.45Լ ԱՊԱԿԵ/ՏԱՐԱ','Գարեջուր \"Старый Мельник из Бочонка Мягкое\"  բաց 0.45լ 4.3% ա/տ'),
(900597,'en','ԳԱՐԵՋՈՒՐ PAULANER WEISSBIER 0.33Լ ԱՊԱԿԵ/ՏԱՐԱ',NULL),
(900598,'en','ԳԱՐԵՋՈՒՐ PAULANER WEISSBIER 0.5Լ ՄԵՏԱՂՅԱ/ՏԱՐԱ',NULL),
(900599,'en','ԲԱՆԱՆ ԵԼԱԿԻ ՖՐԵՇ','2 բանան, 120գ ելակ'),
(900600,'en','ՏԵՐԵԱ  ԱՍՏՂԱՅԻՆ ՄԱՐԳԱՐԻՏ /ԷԼ ԾԽԱԽՈՏ/ STARLING PEARL','TEREA STARLING PEARL S50 PRI 20 SLI / Տերեա աստղային մարգարիտ'),
(900601,'en','ՆԱՐԻՆՋ ԼԻՄՈՆԻ ՖՐԵՇ','նարինջ 1հատ, կիտրոն 1 հատ'),
(900602,'en','ԿԻՎԻ ԵԼԱԿԻ  ՖՐԵՇ','կիվի 2 հատ,  ելակ 120 գր'),
(900603,'en','ԲԱՆԱՆ ՆԱՐԻՆՋԻ ՖՐԵՇ','բանան 1հատ, նարինջ 1 հատ'),
(900604,'en','ԼԻՄՈՆ ԼԱՅՄԻ ՖՐԵՇ','կիտրոն 1 հատ, լայմ 1 հատ'),
(900605,'en','ԳԱԶԱՐ ԽՆՁՈՐԻ ՖՐԵՇ','խնձոր 1 հատ, 2 հատ  գազար'),
(900606,'en','ՆԱՐԻՆՋ ԹՈՒՐԻՆՋԻ ՖՐԵՇ','նարինջ 1 հատ, թուրինջ 1 հատ'),
(900607,'en','ԼԱՅՄԻ ՖՐԵՇ','լայմ 3 հատ'),
(900608,'en','ԿԻՎԻԻ ՖՐԵՇ','կիվի 3 հատ'),
(900609,'en','ԿԻՎԻ ՆԱՐԻՆՋԻ ՖՐԵՇ','կիվի 2 հատ, նարինջ 1 հատ'),
(900610,'en','ՄՐԳԻ ԱՓՍԵ','նարինջ 1/2, թուրինջ 1/2,խնձոր 1/2, բանան 1հատ, կիվի 1 հատ'),
(900611,'en','ՀՈԹ ԴՈԳ    S','հաց,  նրբերշիկ, լոլիկ, թթու վարունգ, մարոլ,5 ԳՐ ՄԱՅՈՆԵԶ, 5 ԿԵՏՉՈՒՊ, 2 ԳՐ ՄԱՆԱՆԵԽ'),
(900612,'en','ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ ՊԻՍՏԱԿՈՎ MILLENIUM  /ՄԵԾ/','Millenium,'),
(900613,'en','ՆԱՐՆՋԻ ԲԱՄԲԼ','Էսպրեսո կես բաժին թունդ, 0,5 նարնջից քամած հյութ, լցնել շերտերով'),
(900614,'en','ՄԵՔՍԻԿԱԿԱՆ ՀՈԹ ԴՈԳ','մեքսիկական հաց, չիլի նրբերշիկ, թթու վարունգ'),
(900615,'en','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ, մանանեխ Հեինց'),
(900616,'en','ՖՐԻ ԹԱՐՄ ԿԱՐՏՈՖԻԼԻՑ','300 գր կարտոֆիլ, 50 գր կետչուպ'),
(900617,'en','ՔԼԱԲ ՍԵՆԴՎԻՉ',NULL),
(900618,'en','ԲՈՔՍ ԷԼԻՏ  /ՔԱԲ ՍԵՆԴՎԻՉ. ՖՐԻ. 2 ՍՈՈՒՍ ՀԵԻՆՑ/ ՏԱՆԵԼՈՒ','ՔԱԲ ՍԵՆԴՎԻՉ. ՖՐԻ. 2 ՍՈՈՒՍ ՀԵԻՆՑ   ՏԱՆԵԼՈՒ'),
(900619,'en','ԳՅՈՒՂԱԿԱՆ ԿԱՐՏՈՖԻԼ','350 կգ կարտոֆիլ, կետչուպ 50գր'),
(900620,'en','ԲՈՔՍ ԷԼԻՏ  /ՔԱԲ ՍԵՆԴՎԻՉ. ՖՐԻ. ՄԱՅՈՆԵԶ, ԿԵՏՉՈՒՊ / ՏԵՂՈՒՄ','ՔԱԲ ՍԵՆԴՎԻՉ. ՖՐԻ. 25ՄԼ ՄԱՅՈՆԵԶ, 25ՄԼ ԿԵՏՉՈՒՊ'),
(900621,'en','ՆԱԳԵԹՍ  / 8ՀԱՏ/','ՆԱԳԵԹՍ  / 5ՀԱՏ/'),
(900622,'en','ՄԱՐԼԲՈՐՈ ԴԻՓ ԲԼԵՆԴ 23 /MARLBORO DEEP BLEND 23','MARLBORO DEEP BLEND 23'),
(900623,'en','ՄԱՐԼԲՈՐՈ ԴԻՓ ԲԼԵՆԴ 37/MARLBORO DEEP BLEND 37','Marlboro Deep Blend 37'),
(900624,'en','ԽՄՈՐԵՂԵՆ  /ՏՈՒՓՈՎ/                 ՏԱՆԵԼՈՒ ՆՊԱՏԱԿՈՎ','տանելու դեպքում տոկոս չի ավելանալու'),
(900625,'en','ԳԼԱՍԵ ՆԵՍԿԱՖԵՈՎ','նեսկոֆե սուրճ, սառույց, պաղպաղակ'),
(900626,'en','ՍԻԳԱՐՈՆ ՄԱԳՆԵՏ ԲԵԺ',NULL),
(900627,'en','-----------------ՀՈԹ ԴՈԳ ՊԱՆՐԱՅԻՆ ՍՈՈՒՍՈՎ','հոթ դոգի հաց, նրբերշիկ, եգիպտացորեն, հալվող պանիր, սլիվկի'),
(900628,'en','ՀՈԹ ԴՈԳ ՊԱՆՐԱՅԻՆ ՍՈՈՒՍՈՎ','հոթ դոգի հաց, նրբերշիկ, հալած պանիր, լոլիկ, եգիպտացորեն, սերուցք'),
(900629,'en','ԱՊԽՏԱԾ ՊԱՆԻՐ',NULL),
(900630,'en','ՊԱՌԼԱՄԵՆՏ ՍՈՀՈ ԱՅՎՐԻ','Պառլամենտ սոհո այվրի/PARLIAMENT SOHO IVORYKS DSP 20 SLI'),
(900631,'en','ՇԱՈՒՐՄԱ ԽՈԶԻ ՄՍՈՎ',NULL),
(900632,'en','ՇԱՈՒՐՄԱ ՀԱՎԻ ՄՍՈՎ',NULL),
(900633,'en','ԲՈՒՐԳԵՐ ՏԱՎԱՐԻ ՄՍՈՎ',NULL),
(900634,'en','ՂԱՐՍԻ ՇԱՈՒՐՄԱ ՀԱՎՈՎ',NULL),
(900635,'en','ՂԱՐՍԻ ՇԱՈՒՐՄԱ ԽՈԶԻ ՄՍՈՎ',NULL),
(900636,'en','ԿՌՈՒԱՍԱՆ ԽՈԶԱՊՈՒԽՏ ԵՒ ՊԱՆԻՐ',NULL),
(900637,'en','ԿՌՈՒԱՍԱՆ ՊԻՍՏԱԿՈՎ',NULL),
(900638,'en','ԴՈՆԱԹ ՇՈԿՈԼԱԴԱՅԻՆ',NULL),
(900639,'en','ԴՈՆԱԹ ԿՐԵՄԱՅԻՆ',NULL),
(900640,'en','ԼԱՏՏԵ ՄԱԻԿԱՏՈ ԱՐՈՄԱ ԿԱՐԱՄԵԼ','ԼԱՏՏԵ ՄԱԻԿԱՏՈ ԱՐՈՄԱ ԿԱՐԱՄԵԼ'),
(900641,'en','ԲԱԼԻ ԲԱՄԲԼ',NULL),
(900642,'en','ԱՖՖՈԳԱՏՈ ՍՈՒՐՃ',NULL),
(900643,'en','ՌԱՖ ՍՈՒՐՃ',NULL),
(900644,'en','ՖԼԵԹ ՈՒԱՅԹ',NULL),
(900645,'en','ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ RAHM MANDEL',NULL),
(900646,'en','ՍԻԳԱՐՈՆ ՄԱԳՆԵՏ ՄԵՆԹՈԼ',NULL),
(900647,'en','ԵԼԱԿԻ ՖՐԵՇ','ելակ 200գր, սառույց'),
(900648,'en','ԿՈԿԱ-ԿՈԼԱ','0,5'),
(900648,'ru','ԿՈԿԱ-ԿՈԼԱ',NULL),
(900649,'en','ՖԱՆՏԱ','0,5'),
(900649,'ru','ՖԱՆՏԱ',NULL),
(900650,'en','ԲՅՈՒՐԵՂ',NULL),
(900650,'ru','ԲՅՈՒՐԵՂ 0,5Լ',NULL),
(900651,'en','ՌԵԴ ԲՈՒԼ','Red Bull  էներգետիկ ըմպելիք'),
(900651,'ru','ՌԵԴ ԲՈՒԼ',NULL),
(900652,'en','ՌԵԴ ԲՈՒԼ','Red Bull  էներգետիկ ըմպելիք'),
(900652,'ru','ՌԵԴ ԲՈՒԼ',NULL),
(900653,'en','ՌԵԴ ԲՈՒԼ','Red Bull  էներգետիկ ըմպելիք'),
(900653,'ru','ՌԵԴ ԲՈՒԼ',NULL),
(900654,'en','ՌԵԴ ԲՈՒԼ','Red Bull  էներգետիկ ըմպելիք'),
(900654,'ru','ՌԵԴ ԲՈՒԼ',NULL),
(900655,'en','ՌԵԴ ԲՈՒԼ','Red Bull  էներգետիկ ըմպելիք'),
(900655,'ru','ՌԵԴ ԲՈՒԼ',NULL),
(900656,'en','ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ  /ALPEN GOLD/','վաճառեք շտրիխով'),
(900656,'ru','ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ  /ALPEN GOLD/',NULL),
(900657,'en','ՏԵՐԵԱ ՍԻԼՎԵՐ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA PURPLEWA MNT S50 PRI 20 SLI'),
(900658,'en','ՏԵՐԵԱ ՄԱՆՈՒՇԱԿ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA PURPLEWA MNT S50 PRI 20 SLI'),
(900659,'en','ՏԵՐԵԱ ԱՐԵՒ ՄԱՐԳ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA SUN PEARL S50 PRI 20 SLI'),
(900660,'en','ՏԵՐԵԱ ՄԵՆԹՈԼ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA TURQUOISE MNT S50 PRI 20 SLI'),
(900661,'en','ՏԵՐԵԱ ԿԱՆԱՉ  TOURQOUSE/ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA GREEN MNT S50 PRI 20 SLI/Տերեա կանաչ'),
(900662,'en','ՏԵՐԵԱ ԹԻԿ /ԷԼԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA TEAK S50 PRI 20 SLI'),
(900663,'en','ՏԵՐԵԱ ԱՄԲԵՐ /ՍԱԹԻ/ ԴԵՂՆԱՎՈՒՆ-ՆԱՐՆՋԱԳՈՒՅՆ  /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','TEREA AMBER S50 PRI 20 SLI/ նախկին սաթի/'),
(900664,'en','ՏԵՐԵԱ ՕԱԶԻՍ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','Տերեա օազիս/ TEREA OASIS PEARL S50 PRI 20 SLI'),
(900665,'en','ՏԵՐԵԱ ՍԻԵՆՆԱ /ԷԼ ԾԽԱԽՈՏԻ ԳԼԱՆԱԿՆԵՐ/','Տերեա սիեննա/ TEREA SIENNA S50 PRI 20 SLI'),
(900666,'en','ՇՈԿՈԼԱԴԵ ՍԱԼԻԿ ՊԻՍՏԱԿՈՎ MILLENIUM  /ՄԵԾ/','Millenium,'),
(900667,'en','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ, մանանեխ Հեինց'),
(900668,'en','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ, մանանեխ Հեինց'),
(900669,'en','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ, մանանեխ Հեինց'),
(900670,'en','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ ՀԵԻՆՑ','ԿԵՏՉՈՒՊ. ՄԱՅՈՆԵԶ. ՊԱՆՐԱՅԻՆ ՍՈՈՒՍ, մանանեխ Հեինց'),
(900671,'en','ՎԱՆԻԼԱՅԻՆ ՊԱՂՊԱՂԱԿ  /200ԳՐ/',NULL),
(900671,'ru','ՎԱՆԻԼԱՅԻՆ ՊԱՂՊԱՂԱԿ  /200ԳՐ/',NULL),
(900672,'en','ԹՌՉՆԻ ԿԱԹ',NULL),
(900672,'ru','ԹՌՉՆԻ ԿԱԹ',NULL),
(900673,'en','ԽՐՃԻԹ',NULL),
(900673,'ru','ԽՐՃԻԹ',NULL),
(900674,'en','ՄԵՂՐԱՅԻՆ',NULL),
(900674,'ru','ՄԵՂՐԱՅԻՆ',NULL),
(900675,'en','ՄԻԿԱԴՈ',NULL),
(900675,'ru','ՄԻԿԱԴՈ',NULL),
(900676,'en','ՍՆԻԿԵՐՍ',NULL),
(900676,'ru','ՍՆԻԿԵՐՍ',NULL),
(900677,'en','ՕՐԵՈ',NULL),
(900677,'ru','ՕՐԵՈ',NULL);
/*!40000 ALTER TABLE `c_goods_tr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_type`
--

DROP TABLE IF EXISTS `c_goods_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_type` (
  `f_id` int(11) NOT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_type`
--

LOCK TABLES `c_goods_type` WRITE;
/*!40000 ALTER TABLE `c_goods_type` DISABLE KEYS */;
INSERT INTO `c_goods_type` (`f_id`) VALUES (1),
(2),
(3),
(4),
(5),
(6);
/*!40000 ALTER TABLE `c_goods_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_goods_waste`
--

DROP TABLE IF EXISTS `c_goods_waste`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_goods_waste` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_goods` int(11) DEFAULT NULL,
  `f_waste` decimal(9,3) DEFAULT NULL,
  `f_reason` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_goods_waste_goods_idx` (`f_goods`),
  CONSTRAINT `fk_goods_waste_goods` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_goods_waste`
--

LOCK TABLES `c_goods_waste` WRITE;
/*!40000 ALTER TABLE `c_goods_waste` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_goods_waste` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_groups`
--

DROP TABLE IF EXISTS `c_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_groups` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_parent` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_taxdept` int(11) DEFAULT NULL,
  `f_adgcode` varchar(16) DEFAULT NULL,
  `f_order` int(11) DEFAULT NULL,
  `f_chargevalue` decimal(14,3) DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_class` char(2) DEFAULT NULL,
  `f_color` int(11) DEFAULT NULL,
  `f_image` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=109 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_groups`
--

LOCK TABLES `c_groups` WRITE;
/*!40000 ALTER TABLE `c_groups` DISABLE KEYS */;
INSERT INTO `c_groups` (`f_id`, `f_parent`, `f_name`, `f_taxdept`, `f_adgcode`, `f_order`, `f_chargevalue`, `lu`, `f_class`, `f_color`, `f_image`, `f_data`) VALUES (94,NULL,'ՍՈՒՐՃ',NULL,NULL,12,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(95,NULL,'ԹԵՅ',NULL,NULL,13,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(96,NULL,'ՖՐԵՇ',NULL,NULL,14,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(97,NULL,'ԶՈՎԱՑՈՒՑԻՉ ԸՄՊԵԼԻՔՆԵՐ',NULL,NULL,16,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(98,NULL,'ԱՂԱՆԴԵՐ',NULL,NULL,17,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(99,NULL,'ՈԳԵԼԻՑ ԽՄԻՉՔ',NULL,NULL,19,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(100,NULL,'ԳԱՐԵՋՈՒՐ',NULL,NULL,21,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(101,NULL,'ԲԱՐԻ ՍՆՈՒՆԴ',NULL,NULL,51,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(102,NULL,'ՄՈՒՐԱԲԱ',NULL,NULL,73,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(103,NULL,'ՎԻՊ ՍՐԱՀ',NULL,NULL,74,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(104,NULL,'ՄԻԼՔ ՇԵՅՔ',NULL,NULL,1003,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(105,NULL,'ԼԻՄՈՆԱԴ',NULL,NULL,1004,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(106,NULL,'ԹԱՐՄ ՀՅՈՒԹԵՐ',NULL,NULL,1005,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(107,NULL,'ԾԽԱԽՈՏ',NULL,NULL,1008,NULL,'2026-11-29 22:23:33','1',-1,NULL,'{\"elite_import\":1}'),
(108,NULL,'Imported 91',NULL,NULL,NULL,NULL,'2026-11-29 22:23:33','1',NULL,NULL,'{\"elite_import\":1}');
/*!40000 ALTER TABLE `c_groups` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_groups_trigger_bi 
BEFORE INSERT ON c_groups
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_groups_trigger_bu 
BEFORE UPDATE ON c_groups
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `c_groups_tr`
--

DROP TABLE IF EXISTS `c_groups_tr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_groups_tr` (
  `f_group_id` int(11) NOT NULL,
  `f_lang` varchar(8) NOT NULL,
  `f_name` varchar(255) NOT NULL,
  PRIMARY KEY (`f_group_id`,`f_lang`),
  KEY `idx_c_groups_tr_lang` (`f_lang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_groups_tr`
--

LOCK TABLES `c_groups_tr` WRITE;
/*!40000 ALTER TABLE `c_groups_tr` DISABLE KEYS */;
INSERT INTO `c_groups_tr` (`f_group_id`, `f_lang`, `f_name`) VALUES (94,'en','ՍՈՒՐՃ'),
(94,'ru','ՍՈՒՐՃ'),
(95,'en','ԹԵՅ'),
(95,'ru','ԹԵՅ'),
(96,'en','ՖՐԵՇ'),
(96,'ru','ՖՐԵՇ'),
(97,'en','ԶՈՎԱՑՈՒՑԻՉ ԸՄՊԵԼԻՔՆԵՐ'),
(97,'ru','ԶՈՎԱՑՈՒՑԻՉ ԸՄՊԵԼԻՔՆԵՐ'),
(98,'en','ԱՂԱՆԴԵՐ'),
(98,'ru','ԱՂԱՆԴԵՐ'),
(99,'en','ՈԳԵԼԻՑ ԽՄԻՉՔ'),
(99,'ru','ՈԳԵԼԻՑ ԽՄԻՉՔ'),
(100,'en','ԳԱՐԵՋՈՒՐ'),
(100,'ru','ԳԱՐԵՋՈՒՐ'),
(101,'en','ԲԱՐԻ ՍՆՈՒՆԴ'),
(101,'ru','ԲԱՐԻ ՍՆՈՒՆԴ'),
(102,'en','ՄՈՒՐԱԲԱ'),
(102,'ru','ՄՈՒՐԱԲԱ'),
(103,'en','ՎԻՊ ՍՐԱՀ'),
(103,'ru','ՎԻՊ ՍՐԱՀ'),
(104,'en','ՄԻԼՔ ՇԵՅՔ'),
(104,'ru','ՄԻԼՔ ՇԵՅՔ'),
(105,'en','ԼԻՄՈՆԱԴ'),
(105,'ru','ԼԻՄՈՆԱԴ'),
(106,'en','ԹԱՐՄ ՀՅՈՒԹԵՐ'),
(106,'ru','ԹԱՐՄ ՀՅՈՒԹԵՐ'),
(107,'en','ԾԽԱԽՈՏ'),
(107,'ru','ԾԽԱԽՈՏ');
/*!40000 ALTER TABLE `c_groups_tr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_menu`
--

DROP TABLE IF EXISTS `c_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_menu` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_menu` int(11) DEFAULT NULL,
  `f_dish` int(11) DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_print1` tinytext DEFAULT NULL,
  `f_print2` tinytext DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_recent` tinyint(4) DEFAULT 0,
  PRIMARY KEY (`f_id`) USING BTREE,
  KEY `fk_cmenu_menu_idx` (`f_menu`) USING BTREE,
  KEY `fk_cmenu_dish_idx` (`f_dish`) USING BTREE,
  KEY `fk_cmenu_store_idx` (`f_store`) USING BTREE,
  CONSTRAINT `fk_cmenu_dish` FOREIGN KEY (`f_dish`) REFERENCES `c_goods` (`f_id`),
  CONSTRAINT `fk_cmenu_menu` FOREIGN KEY (`f_menu`) REFERENCES `c_menu_names` (`f_id`),
  CONSTRAINT `fk_cmenu_store` FOREIGN KEY (`f_store`) REFERENCES `c_storages` (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3353 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_menu`
--

LOCK TABLES `c_menu` WRITE;
/*!40000 ALTER TABLE `c_menu` DISABLE KEYS */;
INSERT INTO `c_menu` (`f_id`, `f_menu`, `f_dish`, `f_price`, `f_store`, `f_print1`, `f_print2`, `f_state`, `f_recent`) VALUES (3063,7,900388,2000,NULL,NULL,NULL,1,0),
(3064,7,900389,2000,NULL,NULL,NULL,1,0),
(3065,7,900390,1000,NULL,NULL,NULL,1,0),
(3066,7,900391,2000,NULL,NULL,NULL,1,0),
(3067,7,900392,2000,NULL,NULL,NULL,1,0),
(3068,7,900393,3000,NULL,NULL,NULL,1,0),
(3069,7,900394,1500,NULL,NULL,NULL,1,0),
(3070,7,900395,3000,NULL,NULL,NULL,1,0),
(3071,7,900396,2000,NULL,NULL,NULL,1,0),
(3072,7,900397,500,NULL,NULL,NULL,1,0),
(3073,7,900398,500,NULL,NULL,NULL,1,0),
(3074,7,900399,500,NULL,NULL,NULL,1,0),
(3075,7,900400,400,NULL,NULL,NULL,1,0),
(3076,7,900401,400,NULL,NULL,NULL,1,0),
(3077,7,900402,700,NULL,NULL,NULL,1,0),
(3078,7,900403,1000,NULL,NULL,NULL,1,0),
(3079,7,900404,1500,NULL,NULL,NULL,1,0),
(3080,7,900405,800,NULL,NULL,NULL,1,0),
(3081,7,900406,300,NULL,NULL,NULL,1,0),
(3082,7,900407,1000,NULL,NULL,NULL,1,0),
(3083,7,900408,2500,NULL,NULL,NULL,1,0),
(3084,7,900409,1500,NULL,NULL,NULL,1,0),
(3085,7,900410,800,NULL,NULL,NULL,1,0),
(3086,7,900411,800,NULL,NULL,NULL,1,0),
(3087,7,900412,1800,NULL,NULL,NULL,1,0),
(3088,7,900413,3800,NULL,NULL,NULL,1,0),
(3089,7,900414,1300,NULL,NULL,NULL,1,0),
(3090,7,900415,1200,NULL,NULL,NULL,1,0),
(3091,7,900416,1500,NULL,NULL,NULL,1,0),
(3092,7,900417,2000,NULL,NULL,NULL,1,0),
(3093,7,900418,600,NULL,'','',1,0),
(3094,7,900419,500,NULL,NULL,NULL,1,0),
(3095,7,900420,500,NULL,NULL,NULL,1,0),
(3096,7,900421,600,NULL,NULL,NULL,1,0),
(3097,7,900422,1650,NULL,NULL,NULL,1,0),
(3098,7,900423,1500,NULL,NULL,NULL,1,0),
(3099,7,900424,1500,NULL,NULL,NULL,1,0),
(3100,7,900425,1500,NULL,NULL,NULL,1,0),
(3101,7,900426,1500,NULL,NULL,NULL,1,0),
(3102,7,900427,3500,NULL,NULL,NULL,1,0),
(3103,7,900428,5000,NULL,NULL,NULL,1,0),
(3104,7,900429,0,NULL,NULL,NULL,1,0),
(3105,7,900430,700,NULL,NULL,NULL,1,0),
(3106,7,900431,1500,NULL,NULL,NULL,1,0),
(3107,7,900432,1500,NULL,NULL,NULL,1,0),
(3108,7,900433,1800,NULL,NULL,NULL,1,0),
(3109,7,900434,1800,NULL,NULL,NULL,1,0),
(3110,7,900435,1000,NULL,NULL,NULL,1,0),
(3111,7,900436,1500,NULL,NULL,NULL,1,0),
(3112,7,900437,2000,NULL,NULL,NULL,1,0),
(3113,7,900438,2000,NULL,NULL,NULL,1,0),
(3114,7,900439,3000,NULL,NULL,NULL,1,0),
(3115,7,900440,2000,NULL,NULL,NULL,1,0),
(3116,7,900441,6000,NULL,NULL,NULL,1,0),
(3117,7,900442,1200,NULL,NULL,NULL,1,0),
(3118,7,900443,1200,NULL,NULL,NULL,1,0),
(3119,7,900444,1300,NULL,NULL,NULL,1,0),
(3120,7,900445,1500,NULL,NULL,NULL,1,0),
(3121,7,900446,1300,NULL,NULL,NULL,1,0),
(3122,7,900447,400,NULL,NULL,NULL,1,0),
(3123,7,900448,2,NULL,NULL,NULL,1,0),
(3124,7,900449,2000,NULL,NULL,NULL,1,0),
(3125,7,900450,1000,NULL,NULL,NULL,1,0),
(3126,7,900451,8000,NULL,NULL,NULL,1,0),
(3127,7,900452,8000,NULL,NULL,NULL,1,0),
(3128,7,900453,1500,NULL,NULL,NULL,1,0),
(3129,7,900454,1000,NULL,NULL,NULL,1,0),
(3130,7,900455,2000,NULL,NULL,NULL,1,0),
(3131,7,900456,2000,NULL,NULL,NULL,1,0),
(3132,7,900457,2000,NULL,NULL,NULL,1,0),
(3133,7,900458,1500,NULL,NULL,NULL,1,0),
(3134,7,900459,1500,NULL,NULL,NULL,1,0),
(3135,7,900460,1500,NULL,NULL,NULL,1,0),
(3136,7,900461,2000,NULL,NULL,NULL,1,0),
(3137,7,900462,3000,NULL,NULL,NULL,1,0),
(3138,7,900463,3000,NULL,NULL,NULL,1,0),
(3139,7,900464,2000,NULL,NULL,NULL,1,0),
(3140,7,900465,4000,NULL,NULL,NULL,1,0),
(3141,7,900466,3000,NULL,NULL,NULL,1,0),
(3142,7,900467,3000,NULL,NULL,NULL,1,0),
(3143,7,900468,2000,NULL,NULL,NULL,1,0),
(3144,7,900469,2000,NULL,NULL,NULL,1,0),
(3145,7,900470,2000,NULL,NULL,NULL,1,0),
(3146,7,900471,3000,NULL,NULL,NULL,1,0),
(3147,7,900472,3000,NULL,NULL,NULL,1,0),
(3148,7,900473,3000,NULL,NULL,NULL,1,0),
(3149,7,900474,1800,NULL,NULL,NULL,1,0),
(3150,7,900475,2500,NULL,NULL,NULL,1,0),
(3151,7,900476,1800,NULL,NULL,NULL,1,0),
(3152,7,900477,2500,NULL,NULL,NULL,1,0),
(3153,7,900478,1000,NULL,NULL,NULL,1,0),
(3154,7,900479,2000,NULL,NULL,NULL,1,0),
(3155,7,900480,2000,NULL,NULL,NULL,1,0),
(3156,7,900481,2500,NULL,NULL,NULL,1,0),
(3157,7,900482,3000,NULL,'','',1,0),
(3158,7,900483,3000,NULL,'','',1,0),
(3159,7,900484,2000,NULL,NULL,NULL,1,0),
(3160,7,900485,2000,NULL,'','',1,0),
(3161,7,900486,3000,NULL,NULL,NULL,1,0),
(3162,7,900487,3000,NULL,NULL,NULL,1,0),
(3163,7,900488,6000,NULL,NULL,NULL,1,0),
(3164,7,900489,2000,NULL,'','',1,0),
(3165,7,900490,65000,NULL,NULL,NULL,1,0),
(3166,7,900491,2500,NULL,NULL,NULL,1,0),
(3167,7,900492,1000,NULL,'LUS',NULL,1,0),
(3168,7,900493,2000,NULL,NULL,NULL,1,0),
(3169,7,900494,800,NULL,NULL,NULL,1,0),
(3170,7,900495,800,NULL,NULL,NULL,1,0),
(3171,7,900496,800,NULL,NULL,NULL,1,0),
(3172,7,900497,800,NULL,NULL,NULL,1,0),
(3173,7,900498,800,NULL,NULL,NULL,1,0),
(3174,7,900499,800,NULL,NULL,NULL,1,0),
(3175,7,900500,650,NULL,NULL,NULL,1,0),
(3176,7,900501,650,NULL,NULL,NULL,1,0),
(3177,7,900502,600,NULL,NULL,NULL,1,0),
(3178,7,900503,600,NULL,NULL,NULL,1,0),
(3179,7,900504,600,NULL,NULL,NULL,1,0),
(3180,7,900505,1400,NULL,NULL,NULL,1,0),
(3181,7,900506,1400,NULL,NULL,NULL,1,0),
(3182,7,900507,1400,NULL,NULL,NULL,1,0),
(3183,7,900508,650,NULL,'','',1,0),
(3184,7,900509,800,NULL,NULL,NULL,1,0),
(3185,7,900510,800,NULL,NULL,NULL,1,0),
(3186,7,900511,750,NULL,NULL,NULL,1,0),
(3187,7,900512,800,NULL,NULL,NULL,1,0),
(3188,7,900513,1400,NULL,NULL,NULL,1,0),
(3189,7,900514,1500,NULL,NULL,NULL,1,0),
(3190,7,900515,1500,NULL,NULL,NULL,1,0),
(3191,7,900516,1000,NULL,NULL,NULL,1,0),
(3192,7,900517,1000,NULL,NULL,NULL,1,0),
(3193,7,900518,1100,NULL,NULL,NULL,1,0),
(3194,7,900519,650,NULL,NULL,NULL,1,0),
(3195,7,900520,700,NULL,NULL,NULL,1,0),
(3196,7,900521,1100,NULL,NULL,NULL,1,0),
(3197,7,900522,700,NULL,NULL,NULL,1,0),
(3198,7,900523,700,NULL,NULL,NULL,1,0),
(3199,7,900524,1000,NULL,NULL,NULL,1,0),
(3200,7,900525,1000,NULL,NULL,NULL,1,0),
(3201,7,900526,1000,NULL,NULL,NULL,1,0),
(3202,7,900527,1000,NULL,NULL,NULL,1,0),
(3203,7,900528,1000,NULL,NULL,NULL,1,0),
(3204,7,900529,650,NULL,NULL,NULL,1,0),
(3205,7,900530,650,NULL,NULL,NULL,1,0),
(3206,7,900531,650,NULL,NULL,NULL,1,0),
(3207,7,900532,650,NULL,NULL,NULL,1,0),
(3208,7,900533,650,NULL,NULL,NULL,1,0),
(3209,7,900534,650,NULL,NULL,NULL,1,0),
(3210,7,900535,650,NULL,NULL,NULL,1,0),
(3211,7,900536,500,NULL,'','',1,0),
(3212,7,900537,500,NULL,'','',1,0),
(3213,7,900538,500,NULL,NULL,NULL,1,0),
(3214,7,900539,500,NULL,'','',1,0),
(3215,7,900540,500,NULL,'','',1,0),
(3216,7,900541,500,NULL,'','',1,0),
(3217,7,900542,1500,NULL,NULL,NULL,1,0),
(3218,7,900543,600,NULL,NULL,NULL,1,0),
(3219,7,900544,2500,NULL,NULL,NULL,1,0),
(3220,7,900545,3500,NULL,NULL,NULL,1,0),
(3221,7,900546,800,NULL,NULL,NULL,1,0),
(3222,7,900547,800,NULL,NULL,NULL,1,0),
(3223,7,900548,800,NULL,NULL,NULL,1,0),
(3224,7,900549,800,NULL,NULL,NULL,1,0),
(3225,7,900550,800,NULL,NULL,NULL,1,0),
(3226,7,900551,650,NULL,NULL,NULL,1,0),
(3227,7,900552,650,NULL,NULL,NULL,1,0),
(3228,7,900553,650,NULL,NULL,NULL,1,0),
(3229,7,900554,1400,NULL,NULL,NULL,1,0),
(3230,7,900555,2500,NULL,NULL,NULL,1,0),
(3231,7,900556,1100,NULL,'','',1,0),
(3232,7,900557,1100,NULL,'','',1,0),
(3233,7,900558,2000,NULL,NULL,NULL,1,0),
(3234,7,900559,1000,NULL,'','',1,0),
(3235,7,900560,1300,NULL,NULL,NULL,1,0),
(3236,7,900561,900,NULL,'','',1,0),
(3237,7,900562,900,NULL,NULL,NULL,1,0),
(3238,7,900563,2000,NULL,NULL,NULL,1,0),
(3239,7,900564,2000,NULL,NULL,NULL,1,0),
(3240,7,900565,1000,NULL,'','',1,0),
(3241,7,900566,1000,NULL,'','',1,0),
(3242,7,900567,750,NULL,'','',1,0),
(3243,7,900568,750,NULL,'','',1,0),
(3244,7,900569,750,NULL,'','',1,0),
(3245,7,900570,950,NULL,'','',1,0),
(3246,7,900571,1100,NULL,'','',1,0),
(3247,7,900572,1100,NULL,'','',1,0),
(3248,7,900573,1100,NULL,'','',1,0),
(3249,7,900574,2000,NULL,NULL,NULL,1,0),
(3250,7,900575,800,NULL,NULL,NULL,1,0),
(3251,7,900576,800,NULL,NULL,NULL,1,0),
(3252,7,900577,2500,NULL,NULL,NULL,1,0),
(3253,7,900578,2000,NULL,NULL,NULL,1,0),
(3254,7,900579,3500,NULL,NULL,NULL,1,0),
(3255,7,900580,3100,NULL,NULL,NULL,1,0),
(3256,7,900581,1600,NULL,NULL,NULL,1,0),
(3257,7,900582,1300,NULL,NULL,NULL,1,0),
(3258,7,900583,1200,NULL,'','',1,0),
(3259,7,900584,2600,NULL,'','',1,0),
(3260,7,900585,800,NULL,NULL,NULL,1,0),
(3261,7,900586,3100,NULL,NULL,NULL,1,0),
(3262,7,900587,1200,NULL,'','',1,0),
(3263,7,900588,1200,NULL,'','',1,0),
(3264,7,900589,1200,NULL,'','',1,0),
(3265,7,900590,1100,NULL,NULL,NULL,1,0),
(3266,7,900591,25000,NULL,NULL,NULL,1,0),
(3267,7,900592,25000,NULL,NULL,NULL,1,0),
(3268,7,900593,1300,NULL,NULL,NULL,1,0),
(3269,7,900594,1400,NULL,NULL,NULL,1,0),
(3270,7,900595,1300,NULL,NULL,NULL,1,0),
(3271,7,900596,1000,NULL,NULL,NULL,1,0),
(3272,7,900597,1600,NULL,NULL,NULL,1,0),
(3273,7,900598,1800,NULL,NULL,NULL,1,0),
(3274,7,900599,2500,NULL,NULL,NULL,1,0),
(3275,7,900600,800,NULL,NULL,NULL,1,0),
(3276,7,900601,1800,NULL,NULL,NULL,1,0),
(3277,7,900602,2500,NULL,NULL,NULL,1,0),
(3278,7,900603,1800,NULL,NULL,NULL,1,0),
(3279,7,900604,1800,NULL,NULL,NULL,1,0),
(3280,7,900605,1800,NULL,NULL,NULL,1,0),
(3281,7,900606,2500,NULL,NULL,NULL,1,0),
(3282,7,900607,1800,NULL,NULL,NULL,1,0),
(3283,7,900608,2500,NULL,NULL,NULL,1,0),
(3284,7,900609,2500,NULL,NULL,NULL,1,0),
(3285,7,900610,2500,NULL,NULL,NULL,1,0),
(3286,7,900611,800,NULL,'LUS',NULL,1,0),
(3287,7,900612,1500,NULL,NULL,NULL,1,0),
(3288,7,900613,1800,NULL,NULL,NULL,1,0),
(3289,7,900614,2600,NULL,'LUS',NULL,1,0),
(3290,7,900615,250,NULL,'LUS',NULL,1,0),
(3291,7,900616,800,NULL,'LUS',NULL,1,0),
(3292,7,900617,2500,NULL,'LUS',NULL,1,0),
(3293,7,900618,3500,NULL,'LUS',NULL,1,0),
(3294,7,900619,1000,NULL,'LUS',NULL,1,0),
(3295,7,900620,3500,NULL,'LUS',NULL,1,0),
(3296,7,900621,800,NULL,'LUS',NULL,1,0),
(3297,7,900622,1100,NULL,NULL,NULL,1,0),
(3298,7,900623,1100,NULL,NULL,NULL,1,0),
(3299,7,900624,1500,NULL,NULL,NULL,1,0),
(3300,7,900625,2000,NULL,NULL,NULL,1,0),
(3301,7,900626,1300,NULL,NULL,NULL,1,0),
(3302,7,900627,1700,NULL,NULL,NULL,1,0),
(3303,7,900628,1700,NULL,'LUS',NULL,1,0),
(3304,7,900629,1000,NULL,NULL,NULL,1,0),
(3305,7,900630,800,NULL,NULL,NULL,1,0),
(3306,7,900631,1700,NULL,'LUS',NULL,1,0),
(3307,7,900632,1500,NULL,'LUS',NULL,1,0),
(3308,7,900633,3000,NULL,'LUS',NULL,1,0),
(3309,7,900634,800,NULL,'LUS',NULL,1,0),
(3310,7,900635,1000,NULL,'LUS',NULL,1,0),
(3311,7,900636,2300,NULL,'LUS',NULL,1,0),
(3312,7,900637,2200,NULL,'LUS',NULL,1,0),
(3313,7,900638,800,NULL,NULL,NULL,1,0),
(3314,7,900639,800,NULL,'LUS',NULL,1,0),
(3315,7,900640,2000,NULL,NULL,NULL,1,0),
(3316,7,900641,1800,NULL,NULL,NULL,1,0),
(3317,7,900642,2000,NULL,NULL,NULL,1,0),
(3318,7,900643,1800,NULL,NULL,NULL,1,0),
(3319,7,900644,1800,NULL,NULL,NULL,1,0),
(3320,7,900645,2200,NULL,NULL,NULL,1,0),
(3321,7,900646,1300,NULL,NULL,NULL,1,0),
(3322,7,900647,1800,NULL,NULL,NULL,1,0),
(3323,7,900648,500,NULL,NULL,NULL,1,0),
(3324,7,900649,500,NULL,NULL,NULL,1,0),
(3325,7,900650,400,NULL,NULL,NULL,1,0),
(3326,7,900651,1000,NULL,NULL,NULL,1,0),
(3327,7,900652,1000,NULL,NULL,NULL,1,0),
(3328,7,900653,1000,NULL,NULL,NULL,1,0),
(3329,7,900654,1000,NULL,NULL,NULL,1,0),
(3330,7,900655,1000,NULL,NULL,NULL,1,0),
(3331,7,900656,800,NULL,NULL,NULL,1,0),
(3332,7,900657,800,NULL,NULL,NULL,1,0),
(3333,7,900658,800,NULL,NULL,NULL,1,0),
(3334,7,900659,800,NULL,NULL,NULL,1,0),
(3335,7,900660,800,NULL,NULL,NULL,1,0),
(3336,7,900661,800,NULL,NULL,NULL,1,0),
(3337,7,900662,800,NULL,NULL,NULL,1,0),
(3338,7,900663,800,NULL,NULL,NULL,1,0),
(3339,7,900664,800,NULL,NULL,NULL,1,0),
(3340,7,900665,800,NULL,NULL,NULL,1,0),
(3341,7,900666,1500,NULL,NULL,NULL,1,0),
(3342,7,900667,250,NULL,'LUS',NULL,1,0),
(3343,7,900668,250,NULL,'LUS',NULL,1,0),
(3344,7,900669,250,NULL,'LUS',NULL,1,0),
(3345,7,900670,250,NULL,'LUS',NULL,1,0),
(3346,7,900671,1000,NULL,NULL,NULL,1,0),
(3347,7,900672,1500,NULL,NULL,NULL,1,0),
(3348,7,900673,1500,NULL,NULL,NULL,1,0),
(3349,7,900674,1500,NULL,NULL,NULL,1,0),
(3350,7,900675,1500,NULL,NULL,NULL,1,0),
(3351,7,900676,1500,NULL,NULL,NULL,1,0),
(3352,7,900677,1500,NULL,NULL,NULL,1,0);
/*!40000 ALTER TABLE `c_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_menu_names`
--

DROP TABLE IF EXISTS `c_menu_names`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_menu_names` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(32) DEFAULT NULL,
  `f_dateStart` date DEFAULT NULL,
  `f_dateEnd` date DEFAULT NULL,
  `f_comment` varchar(128) DEFAULT NULL,
  `f_enabled` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_menu_names`
--

LOCK TABLES `c_menu_names` WRITE;
/*!40000 ALTER TABLE `c_menu_names` DISABLE KEYS */;
INSERT INTO `c_menu_names` (`f_id`, `f_name`, `f_dateStart`, `f_dateEnd`, `f_comment`, `f_enabled`) VALUES (7,'Elite',NULL,NULL,'Imported from wash f_menu=4',1);
/*!40000 ALTER TABLE `c_menu_names` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_menu_names_tr`
--

DROP TABLE IF EXISTS `c_menu_names_tr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_menu_names_tr` (
  `f_menu_id` int(11) NOT NULL,
  `f_lang` varchar(8) NOT NULL,
  `f_name` varchar(255) NOT NULL,
  PRIMARY KEY (`f_menu_id`,`f_lang`),
  KEY `idx_c_menu_names_tr_lang` (`f_lang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_menu_names_tr`
--

LOCK TABLES `c_menu_names_tr` WRITE;
/*!40000 ALTER TABLE `c_menu_names_tr` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_menu_names_tr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_partners`
--

DROP TABLE IF EXISTS `c_partners`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_partners` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_category` int(11) DEFAULT 1,
  `f_state` int(11) DEFAULT 1,
  `f_group` int(11) DEFAULT 1,
  `f_taxname` varchar(128) DEFAULT '',
  `f_name` varchar(255) DEFAULT '',
  `f_taxcode` varchar(45) DEFAULT '',
  `f_contact` varchar(255) DEFAULT '',
  `f_info` varchar(256) DEFAULT '',
  `f_phone` varchar(255) DEFAULT '',
  `f_email` varchar(255) DEFAULT '',
  `f_address` varchar(255) DEFAULT '',
  `f_legal_address` varchar(255) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_cash` int(11) DEFAULT NULL,
  `f_permanent_discount` float(6,3) DEFAULT 0.000,
  `f_price_polyitic` int(11) DEFAULT 1,
  `f_price_politic` int(11) DEFAULT 1,
  `f_manager` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_partners_category` (`f_category`),
  KEY `fk_partners_state` (`f_state`),
  KEY `fk_partners_group` (`f_group`),
  KEY `fk_partners_manager` (`f_manager`),
  CONSTRAINT `fk_partners_category` FOREIGN KEY (`f_category`) REFERENCES `c_partners_category` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_partners_group` FOREIGN KEY (`f_group`) REFERENCES `c_partners_group` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_partners_manager` FOREIGN KEY (`f_manager`) REFERENCES `s_user` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_partners_state` FOREIGN KEY (`f_state`) REFERENCES `c_partners_state` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_partners`
--

LOCK TABLES `c_partners` WRITE;
/*!40000 ALTER TABLE `c_partners` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_partners` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_partners_category`
--

DROP TABLE IF EXISTS `c_partners_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_partners_category` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_partners_category`
--

LOCK TABLES `c_partners_category` WRITE;
/*!40000 ALTER TABLE `c_partners_category` DISABLE KEYS */;
INSERT INTO `c_partners_category` (`f_id`, `f_name`) VALUES (1,'Հիմնական'),
(2,'Մատակարար'),
(3,'Հաճախորդ');
/*!40000 ALTER TABLE `c_partners_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_partners_group`
--

DROP TABLE IF EXISTS `c_partners_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_partners_group` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_partners_group`
--

LOCK TABLES `c_partners_group` WRITE;
/*!40000 ALTER TABLE `c_partners_group` DISABLE KEYS */;
INSERT INTO `c_partners_group` (`f_id`, `f_name`) VALUES (1,'Հիմնական'),
(2,'Մատակարար'),
(3,'Հաճախորդ');
/*!40000 ALTER TABLE `c_partners_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_partners_state`
--

DROP TABLE IF EXISTS `c_partners_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_partners_state` (
  `f_id` int(11) NOT NULL DEFAULT 1,
  `f_name` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_partners_state`
--

LOCK TABLES `c_partners_state` WRITE;
/*!40000 ALTER TABLE `c_partners_state` DISABLE KEYS */;
INSERT INTO `c_partners_state` (`f_id`, `f_name`) VALUES (1,'Գործող'),
(2,'Չգործող');
/*!40000 ALTER TABLE `c_partners_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_qrmenu`
--

DROP TABLE IF EXISTS `c_qrmenu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_qrmenu` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_menu` int(11) NOT NULL COMMENT 'source c_menu_names.f_id',
  `f_dish` int(11) NOT NULL COMMENT 'c_goods.f_id',
  `f_group` int(11) DEFAULT NULL COMMENT 'denormalized c_goods.f_group',
  `f_price` decimal(14,2) NOT NULL DEFAULT 0.00,
  `f_queue` int(11) DEFAULT 0,
  `f_layout` varchar(8) NOT NULL DEFAULT 'grid',
  `f_enabled` tinyint(4) NOT NULL DEFAULT 1,
  `f_image_avif` varchar(512) DEFAULT NULL,
  `f_image_webp` varchar(512) DEFAULT NULL,
  `f_image_jpeg` varchar(512) DEFAULT NULL,
  `f_thumb_webp` varchar(512) DEFAULT NULL,
  `f_thumb_jpeg` varchar(512) DEFAULT NULL,
  `f_image_w` int(11) DEFAULT NULL,
  `f_image_h` int(11) DEFAULT NULL,
  `f_data` longtext DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_qrmenu_dish` (`f_dish`),
  KEY `idx_qrmenu_menu` (`f_menu`),
  KEY `idx_qrmenu_group` (`f_group`),
  KEY `idx_qrmenu_enabled_queue` (`f_enabled`,`f_queue`)
) ENGINE=InnoDB AUTO_INCREMENT=117 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_qrmenu`
--

LOCK TABLES `c_qrmenu` WRITE;
/*!40000 ALTER TABLE `c_qrmenu` DISABLE KEYS */;
INSERT INTO `c_qrmenu` (`f_id`, `f_menu`, `f_dish`, `f_group`, `f_price`, `f_queue`, `f_layout`, `f_enabled`, `f_image_avif`, `f_image_webp`, `f_image_jpeg`, `f_thumb_webp`, `f_thumb_jpeg`, `f_image_w`, `f_image_h`, `f_data`) VALUES (1,7,900388,94,2000.00,937,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(2,7,900389,94,2000.00,1066,'grid',1,NULL,NULL,'q2.jpg',NULL,'q2_t.jpg',1080,1920,NULL),
(3,7,900390,94,1000.00,42,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(4,7,900391,95,2000.00,992,'grid',1,NULL,NULL,'q4.jpg',NULL,'q4_t.jpg',1080,1920,NULL),
(5,7,900392,95,2000.00,917,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(6,7,900393,95,3000.00,1174,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(7,7,900394,95,1500.00,962,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(8,7,900395,95,3000.00,1206,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(9,7,900396,95,2000.00,1165,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(10,7,900397,97,500.00,1398,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(11,7,900398,97,500.00,1452,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(12,7,900399,97,500.00,7,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(13,7,900400,97,400.00,1475,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(14,7,900401,97,400.00,1362,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(15,7,900402,97,700.00,1312,'grid',1,NULL,NULL,'q15.jpg',NULL,'q15_t.jpg',1080,1920,NULL),
(16,7,900403,97,1000.00,1526,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(17,7,900404,98,1500.00,1583,'grid',1,NULL,NULL,'q17.jpg',NULL,'q17_t.jpg',1080,1920,NULL),
(18,7,900405,98,800.00,1512,'grid',1,NULL,NULL,'q18.jpg',NULL,'q18_t.jpg',1080,1920,NULL),
(19,7,900406,98,300.00,1544,'grid',1,NULL,NULL,'q19.jpg',NULL,'q19_t.jpg',1080,1920,NULL),
(20,7,900407,98,1000.00,18,'grid',1,NULL,NULL,'q20.jpg',NULL,'q20_t.jpg',1080,1920,NULL),
(21,7,900408,99,2500.00,1709,'grid',1,NULL,NULL,'q21.jpg',NULL,'q21_t.jpg',1080,1920,NULL),
(22,7,900409,99,1500.00,1580,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(23,7,900410,99,800.00,1653,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(24,7,900411,99,800.00,1661,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(25,7,900412,99,1800.00,1704,'grid',1,NULL,NULL,'q25.jpg',NULL,'q25_t.jpg',1080,1920,NULL),
(26,7,900413,99,3800.00,1760,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(27,7,900414,100,1300.00,1776,'grid',1,NULL,NULL,'q27.jpg',NULL,'q27_t.jpg',1080,1920,NULL),
(28,7,900415,100,1200.00,1794,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(29,7,900416,98,1500.00,1811,'grid',1,NULL,NULL,'q29.jpg',NULL,'q29_t.jpg',1080,1920,NULL),
(30,7,900417,98,2000.00,1939,'grid',1,NULL,NULL,'q30.jpg',NULL,'q30_t.jpg',1080,1920,NULL),
(31,7,900418,100,600.00,1881,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(32,7,900419,96,500.00,509,'list',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(33,7,900420,96,500.00,1002635,'list',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(34,7,900421,95,600.00,1002971,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(35,7,900422,94,1650.00,55,'grid',1,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
(36,7,900423,102,1500.00,1003272,'list',1,NULL,NULL,'q36.jpg',NULL,'q36_t.jpg',1080,1920,NULL),
(37,7,900424,102,1500.00,1003420,'list',1,NULL,NULL,'q37.jpg',NULL,'q37_t.jpg',1080,1920,NULL),
(38,7,900425,102,1500.00,1003359,'list',1,NULL,NULL,'q38.jpg',NULL,'q38_t.jpg',1080,1920,NULL),
(39,7,900426,102,1500.00,1003376,'list',1,NULL,NULL,'q39.jpg',NULL,'q39_t.jpg',1080,1920,NULL),
(40,7,900427,99,3500.00,1003522,'grid',1,NULL,NULL,'q40.jpg',NULL,'q40_t.jpg',1080,1920,NULL),
(64,7,900491,99,2500.00,0,'grid',1,NULL,NULL,'q64.jpg',NULL,'q64_t.jpg',1080,1920,NULL),
(65,7,900465,99,4000.00,0,'grid',1,NULL,NULL,'q65.jpg',NULL,'q65_t.jpg',1080,1920,NULL),
(66,7,900579,99,3500.00,0,'grid',1,NULL,NULL,'q66.jpg',NULL,'q66_t.jpg',1080,1920,NULL),
(67,7,900444,99,1300.00,0,'grid',1,NULL,NULL,'q67.jpg',NULL,'q67_t.jpg',1080,1920,NULL),
(68,7,900490,99,65000.00,0,'grid',1,NULL,NULL,'q68.jpg',NULL,'q68_t.jpg',1080,1920,NULL),
(69,7,900493,99,2000.00,0,'grid',1,NULL,NULL,'q69.jpg',NULL,'q69_t.jpg',1080,1920,NULL),
(70,7,900613,94,1800.00,0,'grid',1,NULL,NULL,'q70.jpg',NULL,'q70_t.jpg',1080,1920,NULL),
(71,7,900475,106,2500.00,0,'grid',1,NULL,NULL,'q71.jpg',NULL,'q71_t.jpg',1080,1920,NULL),
(72,7,900476,106,1800.00,0,'grid',1,NULL,NULL,'q72.jpg',NULL,'q72_t.jpg',1080,1920,NULL),
(73,7,900633,101,3000.00,0,'grid',1,NULL,NULL,'q73.jpg',NULL,'q73_t.jpg',1080,1920,NULL),
(74,7,900442,100,1200.00,0,'grid',1,NULL,NULL,'q74.jpg',NULL,'q74_t.jpg',1080,1920,NULL),
(75,7,900597,100,1600.00,0,'grid',1,NULL,NULL,'q75.jpg',NULL,'q75_t.jpg',1080,1920,NULL),
(76,7,900619,101,1000.00,0,'grid',1,NULL,NULL,'q76.jpg',NULL,'q76_t.jpg',1080,1920,NULL),
(77,7,900617,101,2500.00,0,'grid',1,NULL,NULL,'q77.jpg',NULL,'q77_t.jpg',1080,1920,NULL),
(78,7,900443,94,1200.00,0,'grid',1,NULL,NULL,'q78.jpg',NULL,'q78_t.jpg',1080,1920,NULL),
(79,7,900463,95,3000.00,0,'grid',1,NULL,NULL,'q79.jpg',NULL,'q79_t.jpg',1080,1920,NULL),
(80,7,900429,95,0.00,0,'grid',1,NULL,NULL,'q80.jpg',NULL,'q80_t.jpg',1080,1920,NULL),
(81,7,900459,105,1500.00,0,'grid',1,NULL,NULL,'q81.jpg',NULL,'q81_t.jpg',1080,1920,NULL),
(82,7,900460,105,1500.00,0,'grid',1,NULL,NULL,'q82.jpg',NULL,'q82_t.jpg',1080,1920,NULL),
(83,7,900458,105,1500.00,0,'grid',1,NULL,NULL,'q83.jpg',NULL,'q83_t.jpg',1080,1920,NULL),
(84,7,900629,98,1000.00,0,'grid',1,NULL,NULL,'q84.jpg',NULL,'q84_t.jpg',1080,1920,NULL),
(85,7,900433,94,1800.00,0,'grid',1,NULL,NULL,'q85.jpg',NULL,'q85_t.jpg',1080,1920,NULL),
(86,7,900488,99,6000.00,0,'grid',1,NULL,NULL,'q86.jpg',NULL,'q86_t.jpg',1080,1920,NULL),
(87,7,900466,99,3000.00,0,'grid',1,NULL,NULL,'q87.jpg',NULL,'q87_t.jpg',1080,1920,NULL),
(88,7,900467,99,3000.00,0,'grid',1,NULL,NULL,'q88.jpg',NULL,'q88_t.jpg',1080,1920,NULL),
(89,7,900614,101,2600.00,0,'grid',1,NULL,NULL,'q89.jpg',NULL,'q89_t.jpg',1080,1920,NULL),
(90,7,900627,101,1700.00,0,'grid',1,NULL,NULL,'q90.jpg',NULL,'q90_t.jpg',1080,1920,NULL),
(91,7,900611,101,800.00,0,'grid',1,NULL,NULL,'q91.jpg',NULL,'q91_t.jpg',1080,1920,NULL),
(92,7,900635,101,1000.00,0,'grid',1,NULL,NULL,'q92.jpg',NULL,'q92_t.jpg',1080,1920,NULL),
(93,7,900634,101,800.00,0,'grid',1,NULL,NULL,'q93.jpg',NULL,'q93_t.jpg',1080,1920,NULL),
(94,7,900457,104,2000.00,0,'grid',1,NULL,NULL,'q94.jpg',NULL,'q94_t.jpg',1080,1920,NULL),
(95,7,900456,104,2000.00,0,'grid',1,NULL,NULL,'q95.jpg',NULL,'q95_t.jpg',1080,1920,NULL),
(96,7,900462,105,3000.00,0,'grid',1,NULL,NULL,'q96.jpg',NULL,'q96_t.jpg',1080,1920,NULL),
(97,7,900461,105,2000.00,0,'grid',1,NULL,NULL,'q97.jpg',NULL,'q97_t.jpg',1080,1920,NULL),
(98,7,900484,98,2000.00,0,'grid',1,NULL,NULL,'q98.jpg',NULL,'q98_t.jpg',1080,1920,NULL),
(99,7,900621,101,800.00,0,'grid',1,NULL,NULL,'q99.jpg',NULL,'q99_t.jpg',1080,1920,NULL),
(100,7,900631,101,1700.00,0,'grid',1,NULL,NULL,'q100.jpg',NULL,'q100_t.jpg',1080,1920,NULL),
(101,7,900632,101,1500.00,0,'grid',1,NULL,NULL,'q101.jpg',NULL,'q101_t.jpg',1080,1920,NULL),
(102,7,900450,98,1000.00,0,'grid',1,NULL,NULL,'q102.jpg',NULL,'q102_t.jpg',1080,1920,NULL),
(103,7,900454,94,1000.00,0,'grid',1,NULL,NULL,'q103.jpg',NULL,'q103_t.jpg',1080,1920,NULL),
(104,7,900616,101,800.00,0,'grid',1,NULL,NULL,'q104.jpg',NULL,'q104_t.jpg',1080,1920,NULL),
(105,7,900618,101,3500.00,0,'grid',1,NULL,NULL,'q105.jpg',NULL,'q105_t.jpg',1080,1920,NULL),
(107,7,900671,98,1000.00,0,'grid',1,NULL,NULL,'q107.jpg',NULL,'q107_t.jpg',1080,1920,NULL),
(108,7,900672,98,1500.00,0,'grid',1,NULL,NULL,'q108.jpg',NULL,'q108_t.jpg',1080,1920,NULL),
(109,7,900673,98,1500.00,0,'grid',1,NULL,NULL,'q109.jpg',NULL,'q109_t.jpg',1080,1920,NULL),
(110,7,900674,98,1500.00,0,'grid',1,NULL,NULL,'q110.jpg',NULL,'q110_t.jpg',1080,1920,NULL),
(111,7,900675,98,1500.00,0,'grid',1,NULL,NULL,'q111.jpg',NULL,'q111_t.jpg',1080,1920,NULL),
(112,7,900676,98,1500.00,0,'grid',1,NULL,NULL,'q112.jpg',NULL,'q112_t.jpg',1080,1920,NULL),
(113,7,900677,98,1500.00,0,'grid',1,NULL,NULL,'q113.jpg',NULL,'q113_t.jpg',1080,1920,NULL),
(114,7,900471,105,3000.00,0,'grid',1,NULL,NULL,'q114.jpg',NULL,'q114_t.jpg',1080,1920,NULL),
(115,7,900472,105,3000.00,0,'list',1,NULL,NULL,'q115.jpg',NULL,'q115_t.jpg',1080,1920,NULL),
(116,7,900473,105,3000.00,0,'grid',1,NULL,NULL,'q116.jpg',NULL,'q116_t.jpg',1080,1920,NULL);
/*!40000 ALTER TABLE `c_qrmenu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_stoplist`
--

DROP TABLE IF EXISTS `c_stoplist`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_stoplist` (
  `f_dish` int(11) NOT NULL,
  `f_qty` float DEFAULT NULL,
  PRIMARY KEY (`f_dish`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_stoplist`
--

LOCK TABLES `c_stoplist` WRITE;
/*!40000 ALTER TABLE `c_stoplist` DISABLE KEYS */;
/*!40000 ALTER TABLE `c_stoplist` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_storages`
--

DROP TABLE IF EXISTS `c_storages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_storages` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(32) DEFAULT NULL,
  `f_outcounter` int(11) DEFAULT NULL,
  `f_inputcounter` int(11) DEFAULT NULL,
  `f_movecounter` int(11) DEFAULT NULL,
  `f_complectcounter` int(11) DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_queue` tinyint(4) DEFAULT NULL,
  `f_state` tinyint(4) DEFAULT 1,
  `f_hall` int(11) DEFAULT NULL,
  `f_have_changes` int(11) DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9003 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_storages`
--

LOCK TABLES `c_storages` WRITE;
/*!40000 ALTER TABLE `c_storages` DISABLE KEYS */;
INSERT INTO `c_storages` (`f_id`, `f_name`, `f_outcounter`, `f_inputcounter`, `f_movecounter`, `f_complectcounter`, `f_partner`, `f_queue`, `f_state`, `f_hall`, `f_have_changes`) VALUES (1,'Պահեստ',928,429,NULL,1,NULL,NULL,1,NULL,0),
(2,'Sgop',8,1,3,0,NULL,NULL,1,NULL,0);
/*!40000 ALTER TABLE `c_storages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_storages_state`
--

DROP TABLE IF EXISTS `c_storages_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_storages_state` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_storages_state`
--

LOCK TABLES `c_storages_state` WRITE;
/*!40000 ALTER TABLE `c_storages_state` DISABLE KEYS */;
INSERT INTO `c_storages_state` (`f_id`, `f_name`) VALUES (1,'Գործող'),
(2,'Փակ');
/*!40000 ALTER TABLE `c_storages_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `c_units`
--

DROP TABLE IF EXISTS `c_units`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `c_units` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(32) DEFAULT NULL,
  `f_defaultqty` float DEFAULT NULL,
  `f_fullname` tinytext DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `c_units`
--

LOCK TABLES `c_units` WRITE;
/*!40000 ALTER TABLE `c_units` DISABLE KEYS */;
INSERT INTO `c_units` (`f_id`, `f_name`, `f_defaultqty`, `f_fullname`, `lu`) VALUES (1,'հատ',1,'Հատ','2026-01-24 06:30:33'),
(2,'կգ',NULL,'Կիլոգրամ','2026-01-24 06:30:36'),
(3,'լ',NULL,'Լիտր','2026-01-24 06:30:37'),
(4,'տուփ',NULL,'Տուփ','2026-01-24 06:30:40'),
(5,'շիշ',NULL,'Շիշ','2026-01-24 06:30:42'),
(6,'պարկ',NULL,'Պարկ','2026-01-24 06:30:45'),
(7,'մ',NULL,'Մետր','2026-01-24 06:30:52'),
(8,'ժ',NULL,'Ժամ','2026-01-24 06:30:54'),
(9,'գր',NULL,'Գրամ','2026-01-24 06:30:56'),
(10,'կոմպլ',NULL,'Կոմպլեկտ','2026-01-24 06:31:00'),
(11,'կիլոգրամ',1,'կիլոգրամ','2026-08-05 05:23:44'),
(12,'Արկղ',1,'Արկղ','2026-08-05 05:47:10'),
(13,'օր',1,'օր','2026-08-05 05:47:51'),
(14,'Միավոր',1,'Միավոր','2026-08-05 05:49:14'),
(15,'խմ',1,'խմ','2026-08-05 05:50:01'),
(16,'փաթեթ',1,'փաթեթ','2026-08-05 05:51:14');
/*!40000 ALTER TABLE `c_units` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_units_trigger_bi 
BEFORE INSERT ON c_units
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER c_units_trigger_bu 
BEFORE UPDATE ON c_units
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `cash_box`
--

DROP TABLE IF EXISTS `cash_box`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_box` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_currency_id` int(11) NOT NULL DEFAULT 1,
  `f_waiter` tinyint(4) NOT NULL DEFAULT 1,
  `f_require_partner` tinyint(4) NOT NULL DEFAULT 1,
  `f_show_in_cashbox` tinyint(4) NOT NULL DEFAULT 0,
  `f_is_cash` tinyint(4) NOT NULL DEFAULT 0,
  `f_fiscal_tender` tinyint(4) NOT NULL DEFAULT 0,
  `f_queue` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_box`
--

LOCK TABLES `cash_box` WRITE;
/*!40000 ALTER TABLE `cash_box` DISABLE KEYS */;
INSERT INTO `cash_box` (`f_id`, `f_name`, `f_currency_id`, `f_waiter`, `f_require_partner`, `f_show_in_cashbox`, `f_is_cash`, `f_fiscal_tender`, `f_queue`) VALUES (1,'Կանխիկ',1,1,1,1,1,1,0),
(2,'Քարտ',1,1,1,1,0,2,0),
(3,'AMERIA',1,1,1,1,0,0,0),
(4,'Իդրամ',1,1,1,0,0,4,0),
(5,'',1,1,1,0,0,0,0),
(6,'',1,1,1,0,0,0,0),
(7,'ԹելՍել',1,1,1,0,0,7,0),
(8,'',1,1,1,0,0,0,0),
(9,'',1,1,1,0,0,9,0),
(10,'Փոխանցում 2',1,1,1,0,0,0,0),
(11,'Փոխանցում 3',1,1,1,0,0,0,0);
/*!40000 ALTER TABLE `cash_box` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cash_debts`
--

DROP TABLE IF EXISTS `cash_debts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_debts` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_doc_type` int(11) DEFAULT NULL,
  `f_doc_uuid` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_credit` decimal(14,2) DEFAULT NULL,
  `f_debit` decimal(14,2) DEFAULT NULL,
  `f_currency_id` int(11) DEFAULT NULL,
  `f_comment` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`f_id`),
  KEY `idx_cash_debts_doc` (`f_doc_uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_debts`
--

LOCK TABLES `cash_debts` WRITE;
/*!40000 ALTER TABLE `cash_debts` DISABLE KEYS */;
/*!40000 ALTER TABLE `cash_debts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cash_discrepancy`
--

DROP TABLE IF EXISTS `cash_discrepancy`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_discrepancy` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` datetime NOT NULL,
  `f_type` tinyint(4) NOT NULL,
  `f_stage` tinyint(4) NOT NULL,
  `f_amount` decimal(14,2) NOT NULL DEFAULT 0.00,
  `f_currency_id` int(11) NOT NULL DEFAULT 1,
  `f_cashbox_id` int(11) NOT NULL DEFAULT 0,
  `f_session_id` int(11) NOT NULL DEFAULT 0,
  `f_user` int(11) DEFAULT NULL,
  `f_user_counted` int(11) DEFAULT NULL,
  `f_resolved` tinyint(4) NOT NULL DEFAULT 0,
  `f_resolved_user` int(11) DEFAULT NULL,
  `f_resolved_date` datetime DEFAULT NULL,
  `f_comment` varchar(1024) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_cash_discrepancy_date` (`f_date`),
  KEY `idx_cash_discrepancy_resolved` (`f_resolved`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_discrepancy`
--

LOCK TABLES `cash_discrepancy` WRITE;
/*!40000 ALTER TABLE `cash_discrepancy` DISABLE KEYS */;
/*!40000 ALTER TABLE `cash_discrepancy` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cash_operations`
--

DROP TABLE IF EXISTS `cash_operations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_operations` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_cashbox_id` int(11) DEFAULT NULL,
  `f_session_id` int(11) DEFAULT NULL,
  `f_order_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_operation_type` int(11) DEFAULT NULL,
  `f_datetime` datetime DEFAULT NULL,
  `f_currency_id` int(11) DEFAULT 1,
  `f_comment` varchar(255) DEFAULT NULL,
  `f_debit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `f_credit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `f_affects_float` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`),
  KEY `idx_cash_ops_order` (`f_order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_operations`
--

LOCK TABLES `cash_operations` WRITE;
/*!40000 ALTER TABLE `cash_operations` DISABLE KEYS */;
/*!40000 ALTER TABLE `cash_operations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cash_operations_types`
--

DROP TABLE IF EXISTS `cash_operations_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_operations_types` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_comment` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_operations_types`
--

LOCK TABLES `cash_operations_types` WRITE;
/*!40000 ALTER TABLE `cash_operations_types` DISABLE KEYS */;
INSERT INTO `cash_operations_types` (`f_id`, `f_comment`) VALUES (1,'Sales Revenue'),
(2,'Total Expenses'),
(3,'Purchasing Costs'),
(4,'Salaries and Wages'),
(5,'Debt Recovery'),
(6,'Debt Repayment'),
(7,'Utilities'),
(8,'Cash Shortage'),
(9,'Cash Overage'),
(10,'Delivery'),
(11,'Transfer Out'),
(12,'Transfer In'),
(13,'Cash Collection');
/*!40000 ALTER TABLE `cash_operations_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cash_session`
--

DROP TABLE IF EXISTS `cash_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cash_session` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_state` int(11) DEFAULT NULL,
  `f_cashbox_id` int(11) DEFAULT NULL,
  `f_user_open` int(11) DEFAULT NULL,
  `f_user_close` int(11) DEFAULT NULL,
  `f_date_open` datetime DEFAULT NULL,
  `f_date_close` datetime DEFAULT NULL,
  `f_amount_open` decimal(12,2) DEFAULT NULL,
  `f_amount_fact` decimal(12,2) DEFAULT NULL,
  `f_amount_expected` decimal(12,2) DEFAULT NULL,
  `f_amount_difference` decimal(12,2) DEFAULT NULL,
  `f_cash_counted` tinyint(4) NOT NULL DEFAULT 0,
  `f_open_counted` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cash_session`
--

LOCK TABLES `cash_session` WRITE;
/*!40000 ALTER TABLE `cash_session` DISABLE KEYS */;
/*!40000 ALTER TABLE `cash_session` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_dish`
--

DROP TABLE IF EXISTS `d_dish`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_dish` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_part` int(11) DEFAULT NULL,
  `f_name` varchar(128) DEFAULT NULL,
  `f_color` int(11) DEFAULT NULL,
  `f_queue` int(11) DEFAULT NULL,
  `f_remind` int(11) DEFAULT NULL,
  `f_service` int(11) DEFAULT NULL,
  `f_discount` int(11) DEFAULT NULL,
  `f_comment` varchar(512) DEFAULT NULL,
  `f_recipeqty` float DEFAULT NULL,
  `f_netweight` float DEFAULT NULL,
  `f_cost` float DEFAULT NULL,
  `f_hourlypayment` int(11) DEFAULT NULL,
  `f_extra` int(11) DEFAULT NULL,
  `f_samestore` int(11) DEFAULT NULL,
  `f_barcode` text DEFAULT NULL,
  `f_adgt` varchar(8) DEFAULT NULL,
  `f_specialdiscount` float DEFAULT NULL,
  `f_image` char(36) DEFAULT NULL,
  `f_cookingtime` int(11) DEFAULT NULL,
  `f_setqty` decimal(12,2) DEFAULT NULL,
  `f_addbyqr` int(11) DEFAULT 0,
  `f_showonline` int(11) DEFAULT NULL,
  `f_dailyqty` float DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_dish_part_idx` (`f_part`),
  CONSTRAINT `fk_dish_part` FOREIGN KEY (`f_part`) REFERENCES `d_part2` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_dish`
--

LOCK TABLES `d_dish` WRITE;
/*!40000 ALTER TABLE `d_dish` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_dish` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_dish_comment`
--

DROP TABLE IF EXISTS `d_dish_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_dish_comment` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_group` int(11) DEFAULT NULL,
  `f_dish` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_dish_comment`
--

LOCK TABLES `d_dish_comment` WRITE;
/*!40000 ALTER TABLE `d_dish_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_dish_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_dish_set`
--

DROP TABLE IF EXISTS `d_dish_set`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_dish_set` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_dish` int(11) DEFAULT NULL,
  `f_part` int(11) DEFAULT NULL,
  `f_qty` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_dish_set`
--

LOCK TABLES `d_dish_set` WRITE;
/*!40000 ALTER TABLE `d_dish_set` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_dish_set` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_dish_state`
--

DROP TABLE IF EXISTS `d_dish_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_dish_state` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_dish_state`
--

LOCK TABLES `d_dish_state` WRITE;
/*!40000 ALTER TABLE `d_dish_state` DISABLE KEYS */;
INSERT INTO `d_dish_state` (`f_id`, `f_name`) VALUES (0,'Ոչ ակտիվ'),
(1,'Ակտիվ');
/*!40000 ALTER TABLE `d_dish_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_image`
--

DROP TABLE IF EXISTS `d_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_image` (
  `f_id` int(11) NOT NULL,
  `f_image` mediumblob DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_image`
--

LOCK TABLES `d_image` WRITE;
/*!40000 ALTER TABLE `d_image` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_image` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_menu`
--

DROP TABLE IF EXISTS `d_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_menu` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_menu` int(11) DEFAULT NULL,
  `f_dish` int(11) DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_print1` tinytext DEFAULT NULL,
  `f_print2` tinytext DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_recent` tinyint(4) DEFAULT 0,
  PRIMARY KEY (`f_id`),
  KEY `fk_menu_menu_idx` (`f_menu`),
  KEY `fk_menu_dish_idx` (`f_dish`),
  KEY `fk_menu_store_idx` (`f_store`),
  CONSTRAINT `fk_menu_dish` FOREIGN KEY (`f_dish`) REFERENCES `d_dish` (`f_id`),
  CONSTRAINT `fk_menu_menu` FOREIGN KEY (`f_menu`) REFERENCES `d_menu_names` (`f_id`),
  CONSTRAINT `fk_menu_store` FOREIGN KEY (`f_store`) REFERENCES `c_storages` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_menu`
--

LOCK TABLES `d_menu` WRITE;
/*!40000 ALTER TABLE `d_menu` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_menu_names`
--

DROP TABLE IF EXISTS `d_menu_names`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_menu_names` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(32) DEFAULT NULL,
  `f_dateStart` date DEFAULT NULL,
  `f_dateEnd` date DEFAULT NULL,
  `f_comment` varchar(128) DEFAULT NULL,
  `f_enabled` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_menu_names`
--

LOCK TABLES `d_menu_names` WRITE;
/*!40000 ALTER TABLE `d_menu_names` DISABLE KEYS */;
INSERT INTO `d_menu_names` (`f_id`, `f_name`, `f_dateStart`, `f_dateEnd`, `f_comment`, `f_enabled`) VALUES (1,'Ճաշացանկ','2025-02-15','2035-02-15','',1),
(2,'Cigartetye','2025-08-03','2025-08-03',NULL,1);
/*!40000 ALTER TABLE `d_menu_names` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_package`
--

DROP TABLE IF EXISTS `d_package`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_package` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_menu` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  `f_enabled` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_package`
--

LOCK TABLES `d_package` WRITE;
/*!40000 ALTER TABLE `d_package` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_package` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_package_list`
--

DROP TABLE IF EXISTS `d_package_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_package_list` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_package` int(11) DEFAULT NULL,
  `f_dish` int(11) DEFAULT NULL,
  `f_qty` decimal(14,2) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_printer` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_package_list`
--

LOCK TABLES `d_package_list` WRITE;
/*!40000 ALTER TABLE `d_package_list` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_package_list` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_part1`
--

DROP TABLE IF EXISTS `d_part1`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_part1` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(32) DEFAULT NULL,
  `f_image` char(36) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_part1`
--

LOCK TABLES `d_part1` WRITE;
/*!40000 ALTER TABLE `d_part1` DISABLE KEYS */;
INSERT INTO `d_part1` (`f_id`, `f_name`, `f_image`) VALUES (1,'Բար',NULL),
(2,'Խոհ․',NULL),
(3,'Այլ',NULL);
/*!40000 ALTER TABLE `d_part1` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_part2`
--

DROP TABLE IF EXISTS `d_part2`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_part2` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_part` int(11) DEFAULT NULL,
  `f_name` varchar(64) DEFAULT NULL,
  `f_color` int(11) DEFAULT NULL,
  `f_adgCode` varchar(32) DEFAULT NULL,
  `f_queue` int(11) DEFAULT 0,
  `f_parent` int(11) DEFAULT 0,
  `f_salary_percent` decimal(5,2) DEFAULT NULL,
  `f_position` int(11) DEFAULT NULL,
  `f_qr` tinyint(4) DEFAULT NULL,
  `f_image` char(36) DEFAULT uuid(),
  `f_taxdept` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_part2_part_idx` (`f_part`),
  CONSTRAINT `fk_part2_part` FOREIGN KEY (`f_part`) REFERENCES `d_part1` (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_part2`
--

LOCK TABLES `d_part2` WRITE;
/*!40000 ALTER TABLE `d_part2` DISABLE KEYS */;
INSERT INTO `d_part2` (`f_id`, `f_part`, `f_name`, `f_color`, `f_adgCode`, `f_queue`, `f_parent`, `f_salary_percent`, `f_position`, `f_qr`, `f_image`, `f_taxdept`) VALUES (1,1,'Այլ',-1,'56.10',0,0,0.00,0,0,'4e3ab3f0-c360-437b-b39e-bb6eaa8b5fb4',0),
(2,1,'Զովացուցիչ',-1,NULL,0,0,0.00,0,0,'6fcf752d-ce48-4f70-9039-75b7251558b2',0),
(3,1,'Տաք ուտեստ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9afcd-1924-11ef-af49-4062311b96ee',1),
(4,1,'Ապուրներ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b02d-1924-11ef-af49-4062311b96ee',1),
(5,1,'Խավարտ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b07d-1924-11ef-af49-4062311b96ee',1),
(6,1,'Հրուշակեղեն',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b0cc-1924-11ef-af49-4062311b96ee',1),
(7,1,'Էքսպրես',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b11b-1924-11ef-af49-4062311b96ee',1),
(8,1,'Սոուս',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b166-1924-11ef-af49-4062311b96ee',1),
(9,1,'Դեսերտ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b1b0-1924-11ef-af49-4062311b96ee',1),
(10,1,'Զովացուցիչ ըմպելիքներ',-1,'56.10',0,0,0.00,0,0,'ddc9b1fe-1924-11ef-af49-4062311b96ee',2),
(11,1,'Լիմոնադ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b248-1924-11ef-af49-4062311b96ee',1),
(12,1,'Ջուր',-1,'56.10',0,0,0.00,0,0,'ddc9b296-1924-11ef-af49-4062311b96ee',2),
(13,1,'Մաստակ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b2de-1924-11ef-af49-4062311b96ee',1),
(14,1,'Ծխախոտ',-1,'2402',0,0,0.00,0,0,'ddc9b327-1924-11ef-af49-4062311b96ee',2),
(15,1,'Թեյ,սուրճ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b36f-1924-11ef-af49-4062311b96ee',1),
(16,1,'հաց',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b3b9-1924-11ef-af49-4062311b96ee',1),
(17,1,'Պաղպաղակ',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b403-1924-11ef-af49-4062311b96ee',1),
(18,1,'Հատային',-1,'56.10',0,0,NULL,NULL,NULL,'ddc9b44e-1924-11ef-af49-4062311b96ee',1),
(28,1,'Ծխախոտ 2',-1,'2402',0,0,0.00,0,0,'ddc9b498192411efaf494062311b96ee',2);
/*!40000 ALTER TABLE `d_part2` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_print_aliases`
--

DROP TABLE IF EXISTS `d_print_aliases`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_print_aliases` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_alias` tinytext DEFAULT NULL,
  `f_printer` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_print_aliases`
--

LOCK TABLES `d_print_aliases` WRITE;
/*!40000 ALTER TABLE `d_print_aliases` DISABLE KEYS */;
INSERT INTO `d_print_aliases` (`f_id`, `f_alias`, `f_printer`) VALUES (1,'kit','local'),
(2,'bar','local');
/*!40000 ALTER TABLE `d_print_aliases` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_printers`
--

DROP TABLE IF EXISTS `d_printers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_printers` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_printers`
--

LOCK TABLES `d_printers` WRITE;
/*!40000 ALTER TABLE `d_printers` DISABLE KEYS */;
INSERT INTO `d_printers` (`f_id`, `f_name`) VALUES (1,''),
(2,'local'),
(3,'kit'),
(4,'bar');
/*!40000 ALTER TABLE `d_printers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_qr_list`
--

DROP TABLE IF EXISTS `d_qr_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_qr_list` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_dish` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_qty` decimal(14,2) DEFAULT NULL,
  `f_remain` decimal(14,2) DEFAULT NULL,
  `f_emarks` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_qr_list`
--

LOCK TABLES `d_qr_list` WRITE;
/*!40000 ALTER TABLE `d_qr_list` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_qr_list` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_recipes`
--

DROP TABLE IF EXISTS `d_recipes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_recipes` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_dish` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_recipe_dish_idx` (`f_dish`),
  KEY `fk_recipe_goods_idx` (`f_goods`),
  CONSTRAINT `fk_recipe_dish` FOREIGN KEY (`f_dish`) REFERENCES `d_dish` (`f_id`),
  CONSTRAINT `fk_recipe_goods` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_recipes`
--

LOCK TABLES `d_recipes` WRITE;
/*!40000 ALTER TABLE `d_recipes` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_recipes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_special`
--

DROP TABLE IF EXISTS `d_special`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_special` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_dish` int(11) DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_special`
--

LOCK TABLES `d_special` WRITE;
/*!40000 ALTER TABLE `d_special` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_special` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_stoplist`
--

DROP TABLE IF EXISTS `d_stoplist`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_stoplist` (
  `f_dish` int(11) NOT NULL,
  `f_qty` float DEFAULT NULL,
  PRIMARY KEY (`f_dish`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_stoplist`
--

LOCK TABLES `d_stoplist` WRITE;
/*!40000 ALTER TABLE `d_stoplist` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_stoplist` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `d_translator`
--

DROP TABLE IF EXISTS `d_translator`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `d_translator` (
  `f_id` int(11) NOT NULL,
  `f_mode` int(11) DEFAULT NULL,
  `f_en` tinytext DEFAULT NULL,
  `f_ru` tinytext DEFAULT NULL,
  `f_am` tinytext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `d_translator`
--

LOCK TABLES `d_translator` WRITE;
/*!40000 ALTER TABLE `d_translator` DISABLE KEYS */;
/*!40000 ALTER TABLE `d_translator` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dblist`
--

DROP TABLE IF EXISTS `dblist`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `dblist` (
  `fid` int(11) NOT NULL AUTO_INCREMENT,
  `fname` tinytext DEFAULT NULL,
  `fcomment` tinytext DEFAULT NULL,
  PRIMARY KEY (`fid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dblist`
--

LOCK TABLES `dblist` WRITE;
/*!40000 ALTER TABLE `dblist` DISABLE KEYS */;
/*!40000 ALTER TABLE `dblist` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `droid_message`
--

DROP TABLE IF EXISTS `droid_message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `droid_message` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `msg` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `droid_message`
--

LOCK TABLES `droid_message` WRITE;
/*!40000 ALTER TABLE `droid_message` DISABLE KEYS */;
/*!40000 ALTER TABLE `droid_message` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `e_cash`
--

DROP TABLE IF EXISTS `e_cash`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_cash` (
  `f_id` char(36) NOT NULL,
  `f_header` char(36) DEFAULT NULL,
  `f_cash` int(11) DEFAULT NULL,
  `f_sign` int(11) DEFAULT NULL,
  `f_remarks` varchar(1024) DEFAULT NULL,
  `f_amount` float DEFAULT NULL,
  `f_base` char(36) DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_working_session` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_ecash_base` (`f_base`),
  KEY `fk_ecash_header_idx` (`f_header`),
  KEY `fk_ecash_cashid` (`f_cash`),
  CONSTRAINT `fk_ecash_cashid` FOREIGN KEY (`f_cash`) REFERENCES `e_cash_names` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_ecash_header` FOREIGN KEY (`f_header`) REFERENCES `a_header` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_cash`
--

LOCK TABLES `e_cash` WRITE;
/*!40000 ALTER TABLE `e_cash` DISABLE KEYS */;
/*!40000 ALTER TABLE `e_cash` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER e_cash_trigger_bi 
BEFORE INSERT ON e_cash
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER e_cash_trigger_bu 
BEFORE UPDATE ON e_cash
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `e_cash_names`
--

DROP TABLE IF EXISTS `e_cash_names`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_cash_names` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(64) DEFAULT NULL,
  `f_currency` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_cash_names_currency` (`f_currency`),
  CONSTRAINT `fk_cash_names_currency` FOREIGN KEY (`f_currency`) REFERENCES `e_currency` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_cash_names`
--

LOCK TABLES `e_cash_names` WRITE;
/*!40000 ALTER TABLE `e_cash_names` DISABLE KEYS */;
INSERT INTO `e_cash_names` (`f_id`, `f_name`, `f_currency`) VALUES (1,'Կանխիկ',1),
(2,'Անկանխիկ',1),
(3,'Կոպեկ',1);
/*!40000 ALTER TABLE `e_cash_names` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `e_cash_suggest`
--

DROP TABLE IF EXISTS `e_cash_suggest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_cash_suggest` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_cash_suggest`
--

LOCK TABLES `e_cash_suggest` WRITE;
/*!40000 ALTER TABLE `e_cash_suggest` DISABLE KEYS */;
/*!40000 ALTER TABLE `e_cash_suggest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `e_currency`
--

DROP TABLE IF EXISTS `e_currency`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_currency` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_short` char(3) DEFAULT NULL,
  `f_name` varchar(32) DEFAULT NULL,
  `f_rate` float DEFAULT NULL,
  `f_symbol` varchar(2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_currency`
--

LOCK TABLES `e_currency` WRITE;
/*!40000 ALTER TABLE `e_currency` DISABLE KEYS */;
INSERT INTO `e_currency` (`f_id`, `f_short`, `f_name`, `f_rate`, `f_symbol`) VALUES (1,'AMD','Հայկական դրամ',1,'֏'),
(2,'USD','ԱՄՆ Դոլլար',400,'$');
/*!40000 ALTER TABLE `e_currency` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `e_currency_cross_rate`
--

DROP TABLE IF EXISTS `e_currency_cross_rate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_currency_cross_rate` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_currency1` int(11) DEFAULT NULL,
  `f_currency2` int(11) DEFAULT NULL,
  `f_rate` float DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_currency_cross_rate`
--

LOCK TABLES `e_currency_cross_rate` WRITE;
/*!40000 ALTER TABLE `e_currency_cross_rate` DISABLE KEYS */;
INSERT INTO `e_currency_cross_rate` (`f_id`, `f_currency1`, `f_currency2`, `f_rate`) VALUES (1,1,1,1),
(2,2,2,1),
(3,2,1,400),
(4,1,2,0.0025);
/*!40000 ALTER TABLE `e_currency_cross_rate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `e_currency_cross_rate_history`
--

DROP TABLE IF EXISTS `e_currency_cross_rate_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_currency_cross_rate_history` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_currency1` int(11) DEFAULT NULL,
  `f_currency2` int(11) DEFAULT NULL,
  `f_rate` float DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_currency_cross_rate_history`
--

LOCK TABLES `e_currency_cross_rate_history` WRITE;
/*!40000 ALTER TABLE `e_currency_cross_rate_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `e_currency_cross_rate_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `e_currency_rate_history`
--

DROP TABLE IF EXISTS `e_currency_rate_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_currency_rate_history` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_currency` int(11) DEFAULT NULL,
  `f_rate` decimal(14,3) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_currency_rate_history`
--

LOCK TABLES `e_currency_rate_history` WRITE;
/*!40000 ALTER TABLE `e_currency_rate_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `e_currency_rate_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `e_relation`
--

DROP TABLE IF EXISTS `e_relation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `e_relation` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `e_relation`
--

LOCK TABLES `e_relation` WRITE;
/*!40000 ALTER TABLE `e_relation` DISABLE KEYS */;
/*!40000 ALTER TABLE `e_relation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `external_api_key`
--

DROP TABLE IF EXISTS `external_api_key`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `external_api_key` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_partner` varchar(64) NOT NULL,
  `f_token_hash` char(64) NOT NULL,
  `f_enabled` tinyint(4) NOT NULL DEFAULT 1,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  `f_token` varchar(64) DEFAULT NULL,
  `f_table_id` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_external_api_partner_table` (`f_partner`,`f_table_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `external_api_key`
--

LOCK TABLES `external_api_key` WRITE;
/*!40000 ALTER TABLE `external_api_key` DISABLE KEYS */;
INSERT INTO `external_api_key` (`f_id`, `f_partner`, `f_token_hash`, `f_enabled`, `f_created`, `f_token`, `f_table_id`) VALUES (1,'qrneto','daeb1c73a8b50b706a84a2a4a05b81c815f34ebf41a1acdee62b2a653ac99a3e',1,'2026-10-05 22:01:43','guest-order',0),
(2,'guest','2afab5cf3377f6f6ee061829025566f64a39ad255191612e0c3c05f82547409f',1,'2026-10-16 21:28:35','buklet',0);
/*!40000 ALTER TABLE `external_api_key` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `files`
--

DROP TABLE IF EXISTS `files`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `files` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_table` tinytext DEFAULT NULL,
  `f_rec` int(11) DEFAULT NULL,
  `f_storetype` tinyint(4) DEFAULT NULL,
  `f_filename` varchar(1024) DEFAULT NULL,
  `f_filebytes` longblob DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `files`
--

LOCK TABLES `files` WRITE;
/*!40000 ALTER TABLE `files` DISABLE KEYS */;
/*!40000 ALTER TABLE `files` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fiscal_machine`
--

DROP TABLE IF EXISTS `fiscal_machine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `fiscal_machine` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(255) DEFAULT NULL,
  `f_ip` varchar(24) DEFAULT NULL,
  `f_port` int(11) DEFAULT NULL,
  `f_password` varchar(16) DEFAULT NULL,
  `f_op_pin` varchar(16) DEFAULT NULL,
  `f_op_pass` varchar(16) DEFAULT NULL,
  `f_external_pos` int(11) DEFAULT NULL,
  `f_default_dept` int(11) DEFAULT 1,
  `f_idram_ext_pos` int(11) NOT NULL DEFAULT 0,
  `f_simple_fiscal` tinyint(4) NOT NULL DEFAULT 0,
  `f_auto_fiscal` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fiscal_machine`
--

LOCK TABLES `fiscal_machine` WRITE;
/*!40000 ALTER TABLE `fiscal_machine` DISABLE KEYS */;
INSERT INTO `fiscal_machine` (`f_id`, `f_name`, `f_ip`, `f_port`, `f_password`, `f_op_pin`, `f_op_pass`, `f_external_pos`, `f_default_dept`, `f_idram_ext_pos`, `f_simple_fiscal`, `f_auto_fiscal`) VALUES (1,'1','192.168.88.4',1981,'GR1nL9zJ','3','4321',1,1,0,1,0),
(2,'2','192.168.88.10',1025,'12345678','3','3',1,1,0,1,0);
/*!40000 ALTER TABLE `fiscal_machine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `guest_order_idempotency`
--

DROP TABLE IF EXISTS `guest_order_idempotency`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `guest_order_idempotency` (
  `f_key_hash` char(64) NOT NULL,
  `f_order_id` char(36) NOT NULL,
  `f_table_id` int(11) NOT NULL DEFAULT 0,
  `f_api_key_id` int(11) DEFAULT NULL,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  `f_round_id` char(36) DEFAULT NULL,
  PRIMARY KEY (`f_key_hash`),
  KEY `idx_guest_idem_order` (`f_order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `guest_order_idempotency`
--

LOCK TABLES `guest_order_idempotency` WRITE;
/*!40000 ALTER TABLE `guest_order_idempotency` DISABLE KEYS */;
/*!40000 ALTER TABLE `guest_order_idempotency` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `guest_order_round`
--

DROP TABLE IF EXISTS `guest_order_round`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `guest_order_round` (
  `f_id` char(36) NOT NULL,
  `f_header` char(36) NOT NULL,
  `f_table_id` int(11) NOT NULL DEFAULT 0,
  `f_seq` int(11) NOT NULL,
  `f_public_token` char(48) NOT NULL,
  `f_appended` tinyint(4) NOT NULL DEFAULT 0,
  `f_created` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_guest_round_token` (`f_public_token`),
  UNIQUE KEY `uq_guest_round_header_seq` (`f_header`,`f_seq`),
  KEY `idx_guest_round_header` (`f_header`),
  KEY `idx_guest_round_table` (`f_table_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `guest_order_round`
--

LOCK TABLES `guest_order_round` WRITE;
/*!40000 ALTER TABLE `guest_order_round` DISABLE KEYS */;
/*!40000 ALTER TABLE `guest_order_round` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `h_halls`
--

DROP TABLE IF EXISTS `h_halls`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `h_halls` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(64) DEFAULT NULL,
  `f_counter` int(11) DEFAULT 0,
  `f_prefix` char(1) DEFAULT NULL,
  `f_settings` int(11) DEFAULT NULL,
  `f_counterhall` int(11) DEFAULT NULL,
  `f_onlinereport` int(11) DEFAULT 0,
  `f_shift` int(11) DEFAULT 0,
  `f_receipt_footer` text DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `f_prefix_UNIQUE` (`f_prefix`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `h_halls`
--

LOCK TABLES `h_halls` WRITE;
/*!40000 ALTER TABLE `h_halls` DISABLE KEYS */;
INSERT INTO `h_halls` (`f_id`, `f_name`, `f_counter`, `f_prefix`, `f_settings`, `f_counterhall`, `f_onlinereport`, `f_shift`, `f_receipt_footer`) VALUES (1,'ԲԱՐ',1819,'A',2,1,0,0,NULL),
(2,'ԴՈՒՐՍ',0,'D',1,1,0,0,'Անուշ-մանոշ'),
(3,'ՆԵՐՍ',1,'1',2,1,0,0,NULL),
(4,'ԱՌԱՈՒՄ',7,'0',2,1,0,0,NULL);
/*!40000 ALTER TABLE `h_halls` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `h_tables`
--

DROP TABLE IF EXISTS `h_tables`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `h_tables` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_hall` int(11) DEFAULT NULL,
  `f_name` text DEFAULT NULL,
  `f_lock` int(11) DEFAULT NULL,
  `f_locksrc` text DEFAULT NULL,
  `f_special_config` int(11) DEFAULT NULL,
  `f_locktime` timestamp NULL DEFAULT NULL,
  `f_hourly` int(11) DEFAULT NULL,
  `f_hourly_price` decimal(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`f_id`),
  KEY `fk_tables_hall_idx` (`f_hall`),
  CONSTRAINT `fk_tables_hall` FOREIGN KEY (`f_hall`) REFERENCES `h_halls` (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=82 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `h_tables`
--

LOCK TABLES `h_tables` WRITE;
/*!40000 ALTER TABLE `h_tables` DISABLE KEYS */;
INSERT INTO `h_tables` (`f_id`, `f_hall`, `f_name`, `f_lock`, `f_locksrc`, `f_special_config`, `f_locktime`, `f_hourly`, `f_hourly_price`) VALUES (1,1,'T1',0,NULL,NULL,'2025-07-22 08:42:00',NULL,0.00),
(2,1,'T2',0,'444',NULL,'2025-09-25 10:13:16',NULL,0.00),
(3,1,'T3',0,NULL,3,'2025-09-25 10:13:30',0,0.00),
(4,1,'T4',0,NULL,NULL,'2026-01-25 20:20:21',NULL,0.00),
(5,1,'T5',0,NULL,NULL,'2025-07-22 07:09:27',NULL,0.00),
(6,1,'T6',0,NULL,NULL,NULL,NULL,0.00),
(7,1,'T7',0,NULL,NULL,'2025-09-25 12:18:30',NULL,0.00),
(8,1,'T8',0,NULL,NULL,'2026-01-25 20:21:04',NULL,0.00),
(9,1,'T9',0,NULL,NULL,'2026-01-25 20:20:51',NULL,0.00),
(10,1,'T10',0,'mobilewaiter-1',NULL,NULL,NULL,0.00),
(11,1,'T11',0,NULL,NULL,'2026-01-25 20:31:51',NULL,0.00),
(12,1,'T12',0,'mobilewaiter-null',NULL,NULL,NULL,0.00),
(13,1,'T13',0,NULL,NULL,'2025-07-05 08:08:18',NULL,0.00),
(14,1,'T14',0,NULL,NULL,'2025-06-08 10:22:34',NULL,0.00),
(15,1,'T15',0,NULL,NULL,NULL,NULL,0.00),
(16,1,'T16',0,NULL,NULL,'2025-09-25 08:47:41',NULL,0.00),
(17,1,'T17',0,NULL,NULL,'2025-09-25 09:47:09',NULL,0.00),
(18,1,'T18',0,NULL,NULL,NULL,NULL,0.00),
(19,1,'T19',0,NULL,NULL,NULL,NULL,0.00),
(20,1,'T20',0,NULL,NULL,NULL,NULL,0.00),
(22,1,'T22',0,NULL,NULL,NULL,NULL,0.00),
(23,1,'T23',0,NULL,NULL,NULL,NULL,0.00),
(25,1,'T25',0,NULL,NULL,NULL,NULL,0.00),
(26,1,'T26',0,NULL,NULL,NULL,NULL,0.00),
(27,1,'T27',0,NULL,NULL,NULL,NULL,0.00),
(28,1,'T28',0,NULL,NULL,NULL,NULL,0.00),
(29,1,'T29',0,NULL,NULL,NULL,NULL,0.00),
(30,1,'T30',0,NULL,NULL,NULL,NULL,0.00),
(31,1,'T31',0,NULL,6,NULL,0,0.00),
(32,2,'D1',0,NULL,NULL,NULL,NULL,0.00),
(33,2,'D2',0,NULL,NULL,NULL,NULL,0.00),
(34,2,'D3',0,'',NULL,NULL,NULL,0.00),
(35,2,'D4',0,'',NULL,NULL,NULL,0.00),
(36,2,'D5',0,NULL,NULL,NULL,NULL,0.00),
(37,2,'D6',0,'',NULL,NULL,NULL,0.00),
(38,2,'D7',0,'',NULL,NULL,NULL,0.00),
(39,2,'D8',0,NULL,NULL,NULL,NULL,0.00),
(40,2,'D9',0,'',NULL,NULL,NULL,0.00),
(41,2,'D10',0,'',NULL,NULL,NULL,0.00),
(42,3,'N1',0,'',NULL,NULL,NULL,0.00),
(43,3,'N2',0,'',NULL,NULL,NULL,0.00),
(44,3,'N3',0,'',NULL,NULL,NULL,0.00),
(45,3,'N4',0,NULL,NULL,NULL,NULL,0.00),
(46,3,'N5',0,NULL,NULL,NULL,NULL,0.00),
(47,3,'N6',0,NULL,NULL,NULL,NULL,0.00),
(48,3,'N7',0,'',NULL,NULL,NULL,0.00),
(49,3,'N8',0,'',NULL,NULL,NULL,0.00),
(50,3,'N9',0,'',NULL,NULL,NULL,0.00),
(51,3,'N10',0,'',NULL,NULL,NULL,0.00),
(52,3,'N11',0,'',NULL,NULL,NULL,0.00),
(53,3,'N12',0,NULL,NULL,NULL,NULL,0.00),
(54,3,'N13',0,'',NULL,NULL,NULL,0.00),
(55,3,'N14',0,NULL,NULL,NULL,NULL,0.00),
(56,3,'N15',0,'',NULL,NULL,NULL,0.00),
(57,3,'N16',0,'',NULL,NULL,NULL,0.00),
(58,3,'N17',0,'',NULL,NULL,NULL,0.00),
(59,3,'N18',0,'',NULL,NULL,NULL,0.00),
(60,3,'N19',0,NULL,NULL,NULL,NULL,0.00),
(61,3,'N20',0,'',NULL,NULL,NULL,0.00),
(62,3,'N21',0,'',NULL,NULL,NULL,0.00),
(63,3,'N22',0,'',NULL,NULL,NULL,0.00),
(64,3,'N23',0,'',NULL,NULL,NULL,0.00),
(65,3,'N24',0,'',NULL,NULL,NULL,0.00),
(66,3,'N25',0,'',NULL,NULL,NULL,0.00),
(67,3,'N26',0,'',NULL,NULL,NULL,0.00),
(68,3,'N27',0,'',NULL,NULL,NULL,0.00),
(69,3,'N28',0,'',NULL,NULL,NULL,0.00),
(70,3,'N29',0,'',NULL,NULL,NULL,0.00),
(71,3,'N30',0,'',NULL,NULL,NULL,0.00),
(72,4,'H1',0,'',NULL,NULL,NULL,0.00),
(73,4,'H2',0,'',NULL,NULL,NULL,0.00),
(74,4,'H3',0,'',NULL,NULL,NULL,0.00),
(75,4,'H4',0,NULL,NULL,NULL,NULL,0.00),
(76,4,'H5',0,'',NULL,NULL,NULL,0.00),
(77,4,'H6',0,'',NULL,NULL,NULL,0.00),
(78,4,'H7',0,'',NULL,NULL,NULL,0.00),
(79,4,'H8',0,'',NULL,NULL,NULL,0.00),
(80,4,'H9',0,'',NULL,NULL,NULL,0.00),
(81,4,'H10',0,'',NULL,NULL,NULL,0.00);
/*!40000 ALTER TABLE `h_tables` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hs_room_building`
--

DROP TABLE IF EXISTS `hs_room_building`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `hs_room_building` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hs_room_building`
--

LOCK TABLES `hs_room_building` WRITE;
/*!40000 ALTER TABLE `hs_room_building` DISABLE KEYS */;
INSERT INTO `hs_room_building` (`f_id`, `f_name`) VALUES (1,'Main'),
(2,'Back building'),
(3,'BeachView');
/*!40000 ALTER TABLE `hs_room_building` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hs_room_category`
--

DROP TABLE IF EXISTS `hs_room_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `hs_room_category` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_short` char(2) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hs_room_category`
--

LOCK TABLES `hs_room_category` WRITE;
/*!40000 ALTER TABLE `hs_room_category` DISABLE KEYS */;
/*!40000 ALTER TABLE `hs_room_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hs_room_floor`
--

DROP TABLE IF EXISTS `hs_room_floor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `hs_room_floor` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hs_room_floor`
--

LOCK TABLES `hs_room_floor` WRITE;
/*!40000 ALTER TABLE `hs_room_floor` DISABLE KEYS */;
/*!40000 ALTER TABLE `hs_room_floor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hs_room_view`
--

DROP TABLE IF EXISTS `hs_room_view`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `hs_room_view` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_short` char(2) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hs_room_view`
--

LOCK TABLES `hs_room_view` WRITE;
/*!40000 ALTER TABLE `hs_room_view` DISABLE KEYS */;
/*!40000 ALTER TABLE `hs_room_view` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hs_rooms`
--

DROP TABLE IF EXISTS `hs_rooms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `hs_rooms` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_floor` int(11) DEFAULT NULL,
  `f_category` int(11) DEFAULT NULL,
  `f_view` int(11) DEFAULT NULL,
  `f_number` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hs_rooms`
--

LOCK TABLES `hs_rooms` WRITE;
/*!40000 ALTER TABLE `hs_rooms` DISABLE KEYS */;
/*!40000 ALTER TABLE `hs_rooms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `l_dictionary`
--

DROP TABLE IF EXISTS `l_dictionary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `l_dictionary` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_dict` varchar(32) DEFAULT NULL,
  `f_dict_id` int(11) DEFAULT NULL,
  `f_lang` char(2) DEFAULT NULL,
  `f_value` char(64) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_dict_and_id` (`f_dict`,`f_dict_id`,`f_lang`)
) ENGINE=InnoDB AUTO_INCREMENT=120 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `l_dictionary`
--

LOCK TABLES `l_dictionary` WRITE;
/*!40000 ALTER TABLE `l_dictionary` DISABLE KEYS */;
INSERT INTO `l_dictionary` (`f_id`, `f_dict`, `f_dict_id`, `f_lang`, `f_value`) VALUES (5,'workstations_type',1,'hy','Ռեստորան'),
(6,'workstations_type',2,'hy','Արագ սնունդ'),
(7,'workstations_type',3,'hy','Մենեջեր'),
(8,'workstations_type',4,'hy','Խանութ'),
(16,'c_partners_category',1,'hy','Ընդհանուր'),
(17,'c_partners_category',2,'hy','Գնորդ'),
(18,'c_partners_category',3,'hy','Մատակարար'),
(19,'c_partners_state',1,'hy','Գործող'),
(20,'c_partners_state',2,'hy','Չգործող'),
(21,'store_statuses',0,'hy','Սևագիր'),
(22,'store_statuses',1,'hy','Գրանցված'),
(23,'store_types',1,'hy','Պահեստի մուտք'),
(24,'store_types',2,'hy','Պահեստի ելք'),
(25,'store_types',3,'hy','Պահեստի տեղաշարժ'),
(26,'store_types',4,'hy','Կոմպլեկտավորում'),
(27,'store_types',5,'hy','Ապակոմպլեկտավորում'),
(28,'workstations_type',6,'hy','Ավտոլվացում'),
(29,'workstations_type',5,'hy','Ընդհանուր'),
(35,'cash_payment_types',1,'hy','Կանխիկ'),
(36,'cash_payment_types',2,'hy','Քարտ'),
(37,'cash_payment_types',3,'hy','Փոխանցում'),
(38,'cash_payment_types',4,'hy','Իդրամ'),
(39,'cash_payment_types',7,'hy','ԹելՍել'),
(50,'c_goods_type',1,'hy','Ապրանք'),
(51,'c_goods_type',2,'hy','Ուտեստ'),
(52,'c_goods_type',3,'hy','Ծառայություն'),
(53,'c_goods_type',4,'hy','Մոդիֆիկատոր'),
(54,'c_goods_type',5,'hy','Փաթեթ'),
(55,'c_goods_type',6,'hy','Փաթեթի անդամ'),
(56,'cash_operations_types',1,'hy','Մուտք վաճառքից'),
(57,'cash_operations_types',2,'hy','Ընդհանուր ծախսեր'),
(58,'cash_operations_types',3,'hy','Գնումներ'),
(59,'cash_operations_types',4,'hy','Աշխատավարձ'),
(60,'cash_operations_types',5,'hy','Պատրքի մարում'),
(61,'cash_operations_types',6,'hy','Հաճախորդի պարտքի մարում'),
(62,'cash_operations_types',7,'hy','Կոմունալ'),
(63,'cash_operations_types',8,'hy','Պակասնորդ'),
(64,'cash_operations_types',9,'hy','Ավելցուկ'),
(65,'cash_operations_types',10,'hy','Առաքում'),
(66,'cash_operations_types',11,'hy','Ելք, տեղափոխում'),
(67,'cash_operations_types',12,'hy','Մուտք, տեղափոխում'),
(68,'workstations_type',1,'ru','Ресторан'),
(69,'workstations_type',2,'ru','Фастфуд'),
(70,'workstations_type',3,'ru','Менеджер'),
(71,'workstations_type',4,'ru','Магазин'),
(72,'workstations_type',5,'ru','Общий'),
(73,'workstations_type',6,'ru','Автомойка'),
(74,'store_types',1,'ru','Приход на склад'),
(75,'store_types',2,'ru','Расход со склада'),
(76,'store_types',3,'ru','Перемещение'),
(77,'store_types',4,'ru','Комплектация'),
(78,'store_types',5,'ru','Разукомплектация'),
(79,'store_statuses',0,'ru','Черновик'),
(80,'store_statuses',1,'ru','Проведён'),
(81,'c_partners_state',1,'ru','Действующий'),
(82,'c_partners_state',2,'ru','Недействующий'),
(83,'c_partners_category',1,'ru','Общий'),
(84,'c_partners_category',2,'ru','Покупатель'),
(85,'c_partners_category',3,'ru','Поставщик'),
(86,'c_goods_type',1,'ru','Товар'),
(87,'c_goods_type',2,'ru','Блюдо'),
(88,'c_goods_type',3,'ru','Услуга'),
(89,'c_goods_type',4,'ru','Модификатор'),
(90,'c_goods_type',5,'ru','Пакет'),
(91,'c_goods_type',6,'ru','Член пакета'),
(92,'cash_payment_types',1,'ru','Наличные'),
(93,'cash_payment_types',2,'ru','Карта'),
(94,'cash_payment_types',3,'ru','Перевод'),
(95,'cash_payment_types',4,'ru','Идрам'),
(96,'cash_payment_types',7,'ru','ТелСелл'),
(97,'cash_operations_types',1,'ru','Приход от продаж'),
(98,'cash_operations_types',2,'ru','Общие расходы'),
(99,'cash_operations_types',3,'ru','Закупки'),
(100,'cash_operations_types',4,'ru','Зарплата'),
(101,'cash_operations_types',5,'ru','Погашение долга'),
(102,'cash_operations_types',6,'ru','Погашение долга клиента'),
(103,'cash_operations_types',7,'ru','Коммунальные'),
(104,'cash_operations_types',8,'ru','Недостача'),
(105,'cash_operations_types',9,'ru','Излишек'),
(106,'cash_operations_types',10,'ru','Доставка'),
(107,'cash_operations_types',11,'ru','Расход, перемещение'),
(108,'cash_operations_types',12,'ru','Приход, перемещение'),
(109,'cash_operations_types',13,'hy','Ինկասացիա'),
(110,'cash_operations_types',13,'ru','Инкассация'),
(111,'cash_payment_types',10,'hy','Փոխանցում 2'),
(112,'cash_payment_types',11,'hy','Փոխանցում 3'),
(113,'cash_payment_types',10,'ru','Перевод 2'),
(114,'cash_payment_types',11,'ru','Перевод 3');
/*!40000 ALTER TABLE `l_dictionary` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `l_languages`
--

DROP TABLE IF EXISTS `l_languages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `l_languages` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_short` char(2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `l_languages`
--

LOCK TABLES `l_languages` WRITE;
/*!40000 ALTER TABLE `l_languages` DISABLE KEYS */;
INSERT INTO `l_languages` (`f_id`, `f_name`, `f_short`) VALUES (1,'Armenian','hy'),
(2,'Russian','ru'),
(3,'English','en');
/*!40000 ALTER TABLE `l_languages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `log`
--

DROP TABLE IF EXISTS `log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `log` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_comp` tinytext DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_user` tinytext DEFAULT NULL,
  `f_type` int(11) DEFAULT NULL,
  `f_rec` varchar(36) DEFAULT NULL,
  `f_invoice` varchar(36) DEFAULT NULL,
  `f_reservation` varchar(36) DEFAULT NULL,
  `f_action` varchar(256) DEFAULT NULL,
  `f_value1` text DEFAULT NULL,
  `f_value2` text DEFAULT NULL,
  PRIMARY KEY (`f_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `log`
--

LOCK TABLES `log` WRITE;
/*!40000 ALTER TABLE `log` DISABLE KEYS */;
/*!40000 ALTER TABLE `log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `m_goal_product`
--

DROP TABLE IF EXISTS `m_goal_product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `m_goal_product` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_product` int(11) DEFAULT NULL,
  `f_status` int(11) DEFAULT NULL,
  `f_width` float DEFAULT NULL,
  `f_height` float DEFAULT NULL,
  `f_34` int(11) DEFAULT NULL,
  `f_36` int(11) DEFAULT NULL,
  `f_38` int(11) DEFAULT NULL,
  `f_40` int(11) DEFAULT NULL,
  `f_42` int(11) DEFAULT NULL,
  `f_44` int(11) DEFAULT NULL,
  `f_46` int(11) DEFAULT NULL,
  `f_image_url` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `m_goal_product`
--

LOCK TABLES `m_goal_product` WRITE;
/*!40000 ALTER TABLE `m_goal_product` DISABLE KEYS */;
INSERT INTO `m_goal_product` (`f_id`, `f_date`, `f_product`, `f_status`, `f_width`, `f_height`, `f_34`, `f_36`, `f_38`, `f_40`, `f_42`, `f_44`, `f_46`, `f_image_url`) VALUES (1,'2025-11-04',NULL,2,66,666,0,0,0,0,0,1,1,NULL),
(2,'2025-11-04',NULL,2,25,366,0,0,1,1,1,1,0,NULL),
(3,'2025-11-04',NULL,2,155,4,0,1,1,1,1,0,0,NULL),
(4,'2025-11-11',1,2,0,0,1,1,1,0,0,0,0,NULL),
(5,'2025-11-11',1,3,0,0,0,0,0,0,0,0,0,NULL),
(6,'2025-11-11',1,1,0,0,0,0,0,0,0,0,0,NULL),
(7,'2025-11-11',1,1,0,0,0,0,0,0,0,0,0,NULL),
(8,'2025-11-11',1,1,0,0,0,0,0,0,0,0,0,'/engine/media/production/prod_1763743181_2854.jpg'),
(9,'2025-11-15',1,1,0,20,1,1,1,0,0,0,0,'/engine/media/production/prod_1763798569_4095.jpg'),
(10,'2025-11-15',1,1,0,50,0,1,1,1,0,0,0,NULL),
(11,'2025-11-16',1,1,123,45,0,0,0,0,0,0,0,NULL),
(12,'2025-11-17',1,1,0,52,0,0,0,0,0,0,0,'/engine/media/production/prod_1763743192_1874.jpg'),
(13,'2025-11-17',1,1,0,11,1,1,0,1,1,0,0,'/engine/media/production/prod_1763629149_7490.jpg'),
(14,'2025-11-22',1,1,0,0,1,1,0,0,0,0,0,'http://localhost/engine/media/production/prod_1763795906_4756.jpg'),
(15,'2025-11-22',1,1,0,0,0,1,1,0,0,0,0,'http://localhost/engine/media/production/prod_1763798557_4179.jpg'),
(16,'2025-12-02',1,1,5,10,1,1,1,0,0,0,0,'http://localhosthttp://localhosthttp://localhosthttp://localhosthttp://localhost/engine/media/production/prod_1764664476_1436.png'),
(17,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(18,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(19,'2025-12-20',1,1,0,0,0,0,0,0,0,0,0,NULL),
(20,'2025-12-20',1,1,0,0,0,0,0,0,0,0,0,NULL),
(21,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,'/engine/media/production/prod_1766217816_8770.jpg'),
(22,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(23,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(24,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(25,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(26,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(27,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(28,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL),
(29,'2025-12-20',2,1,150,50,0,1,1,1,1,0,0,NULL),
(30,'2025-12-20',2,1,0,0,0,0,0,0,0,0,0,NULL);
/*!40000 ALTER TABLE `m_goal_product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `m_goal_product_material`
--

DROP TABLE IF EXISTS `m_goal_product_material`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `m_goal_product_material` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_product` int(11) DEFAULT NULL,
  `f_parent` int(11) DEFAULT NULL,
  `f_material` int(11) DEFAULT NULL,
  `f_code` char(16) DEFAULT NULL,
  `f_color` char(16) DEFAULT NULL,
  `f_qty1` float DEFAULT NULL,
  `f_qty2` float DEFAULT NULL,
  `f_totalqty` float DEFAULT NULL,
  `f_qtyperone` float DEFAULT NULL,
  `f_colorqty` float DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `f_reason` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=118 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `m_goal_product_material`
--

LOCK TABLES `m_goal_product_material` WRITE;
/*!40000 ALTER TABLE `m_goal_product_material` DISABLE KEYS */;
INSERT INTO `m_goal_product_material` (`f_id`, `f_product`, `f_parent`, `f_material`, `f_code`, `f_color`, `f_qty1`, `f_qty2`, `f_totalqty`, `f_qtyperone`, `f_colorqty`, `f_row`, `f_reason`) VALUES (10,8,NULL,2,'0001','',0,0,0,0,0,1,1),
(11,8,NULL,1,'0002','',0,0,0,0,0,2,1),
(13,8,NULL,1,'0003','',0,0,0,0,0,3,1),
(14,8,NULL,2,'0004','',0,0,0,0,0,4,1),
(15,9,NULL,2,'0001','',0,0,0,6.67,0,1,1),
(16,9,NULL,1,'','',0,0,0,6.67,0,2,1),
(18,10,NULL,2,'0001','',0,3,150,16.67,9,NULL,1),
(19,10,NULL,1,'','',0,0,0,16.67,0,NULL,1),
(21,10,NULL,3,'','',0,0,0,16.67,0,NULL,1),
(22,10,NULL,4,'','',0,0,0,16.67,0,NULL,1),
(23,11,NULL,2,'0001','',0,0,0,0,0,1,1),
(24,11,NULL,1,'','',0,0,0,0,0,2,1),
(26,11,NULL,2,'02','',0,0,0,0,0,3,1),
(27,11,NULL,3,'','',0,0,0,0,0,4,1),
(28,11,NULL,4,'','',0,0,0,0,0,5,1),
(29,11,NULL,1,'','',30,0,0,0,0,6,1),
(33,13,NULL,2,'0001','',12,0,0,2.75,0,1,1),
(36,13,NULL,1,'01','',0,0,0,2.75,0,6,1),
(37,13,NULL,1,'','',0,0,0,2.75,0,7,1),
(38,13,NULL,2,'002','',0,0,0,2.75,0,5,1),
(39,13,NULL,4,'','',0,0,0,2.75,0,8,1),
(40,13,NULL,4,'','',0,0,0,2.75,0,3,1),
(41,13,NULL,4,'','',0,0,0,2.75,0,2,1),
(42,13,NULL,4,'','',0,0,0,0,0,1,5),
(43,13,NULL,3,'','',0,0,0,0,0,2,2),
(44,13,NULL,2,'','',0,0,0,2.75,0,4,1),
(45,7,NULL,2,'','',0,0,0,0,0,1,3),
(46,7,NULL,3,'','',0,0,0,0,0,2,3),
(47,11,NULL,2,'','',0,0,0,0,0,1,1),
(48,11,NULL,4,'','',0,0,0,0,0,2,1),
(49,11,NULL,3,'','',0,0,0,0,0,3,1),
(53,14,NULL,8218,'','',0,0,0,0,0,1,1),
(54,14,NULL,8218,'','',0,0,0,0,0,1,2),
(58,15,NULL,8218,'','',0,5,0,0,10,1,1),
(62,16,NULL,8218,'','',0,10,100,3.33,30,1,1),
(63,16,NULL,8218,'','',0,0,0,3.33,0,2,1),
(64,16,NULL,8218,'','',2,2,20,3.33,6,3,1),
(65,16,NULL,8218,'','',2,2,10,1,0,1,2),
(66,16,NULL,8218,'','',0,0,0,3.33,0,4,1),
(67,16,NULL,8218,'','',0,0,0,3.33,0,5,1),
(68,16,NULL,8218,'','',0,0,0,0,0,2,4),
(69,17,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(70,17,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(72,18,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(73,18,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(75,19,NULL,2,'0001','',0,0,0,0,0,NULL,NULL),
(76,19,NULL,1,'','',0,0,0,0,0,NULL,NULL),
(77,19,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(78,20,NULL,2,'0001','',0,0,0,0,0,NULL,NULL),
(79,20,NULL,1,'','',0,0,0,0,0,NULL,NULL),
(80,20,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(84,22,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(85,22,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(87,23,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(88,23,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(90,24,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(91,24,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(93,25,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(94,25,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(96,26,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(97,26,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(99,27,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(100,27,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(102,28,NULL,8218,'','',0,0,0,0,0,NULL,NULL),
(103,28,NULL,301,'','',0,0,0,0,0,NULL,NULL),
(111,29,NULL,301,'301','02',10,11,550,12.5,44,1,1),
(112,29,NULL,8218,'303','09',10,12,600,12.5,48,3,1),
(113,29,NULL,8218,'','',0,100,5000,12.5,400,4,1),
(114,29,NULL,8218,'','',0,30,1500,12.5,120,2,1),
(115,29,NULL,8218,'','',0,0,0,0,1000,1,2),
(116,30,NULL,8218,'','',0,0,0,0,0,NULL,1),
(117,30,NULL,301,'','',0,0,0,0,0,NULL,1);
/*!40000 ALTER TABLE `m_goal_product_material` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `m_goal_product_reason`
--

DROP TABLE IF EXISTS `m_goal_product_reason`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `m_goal_product_reason` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `m_goal_product_reason`
--

LOCK TABLES `m_goal_product_reason` WRITE;
/*!40000 ALTER TABLE `m_goal_product_reason` DISABLE KEYS */;
INSERT INTO `m_goal_product_reason` (`f_id`, `f_name`) VALUES (1,'Գործող'),
(2,'Բռակ'),
(3,'Ուսադկա'),
(4,'Տոչկա'),
(5,'Պակաս');
/*!40000 ALTER TABLE `m_goal_product_reason` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `m_goal_product_status`
--

DROP TABLE IF EXISTS `m_goal_product_status`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `m_goal_product_status` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `m_goal_product_status`
--

LOCK TABLES `m_goal_product_status` WRITE;
/*!40000 ALTER TABLE `m_goal_product_status` DISABLE KEYS */;
INSERT INTO `m_goal_product_status` (`f_id`, `f_name`) VALUES (1,'Նոր'),
(2,'Ձևարան'),
(3,'Արտադրամաս'),
(4,'Գիծ 1'),
(5,'Գիծ 2'),
(6,'Ավարտաց');
/*!40000 ALTER TABLE `m_goal_product_status` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_actions`
--

DROP TABLE IF EXISTS `mf_actions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_actions` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_actions`
--

LOCK TABLES `mf_actions` WRITE;
/*!40000 ALTER TABLE `mf_actions` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_actions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_actions_group`
--

DROP TABLE IF EXISTS `mf_actions_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_actions_group` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  `f_goods_group` varchar(8) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_actions_group`
--

LOCK TABLES `mf_actions_group` WRITE;
/*!40000 ALTER TABLE `mf_actions_group` DISABLE KEYS */;
INSERT INTO `mf_actions_group` (`f_id`, `f_name`, `f_data`, `f_goods_group`) VALUES (1,'Pijako 591','{\"add\":{\"chdryclean\":false,\"chiron\":false,\"chnospin\":false,\"chnowhite\":false,\"chwash\":false,\"leiron\":\"\",\"lewash\":\"\",\"lsdryclean\":\"\",\"lsnospin\":\"\",\"lsnowhite\":\"\"},\"image\":\"\",\"materials\":[{\"f_code\":\"0001\",\"f_comment\":\"pisa\",\"f_material\":2,\"f_name\":\"\\u0561\\u056c\\u0574\\u0561\\u0566\\u0576\\u056b \\u0579\\u0561\\u0577\\u056f\\u0561 DEADRA 150 T\",\"f_qty\":10},{\"f_code\":\"\",\"f_comment\":\"\",\"f_material\":1,\"f_name\":\"\\u0561\\u056c\\u0574\\u0561\\u0566\\u0576\\u056b \\u0579\\u0561\\u0577\\u056f\\u0561 DEADRA 150 T\",\"f_qty\":0},{\"f_code\":\"\",\"f_comment\":\"\",\"f_material\":8218,\"f_name\":\"\\u054d\\u0572\\u0578\\u0581 24\\/600\\u0574\\u0574 ART-110220\",\"f_qty\":0}],\"meas\":[]}','6'),
(2,'Stanishki','{\"add\":{\"chdryclean\":false,\"chiron\":false,\"chnospin\":false,\"chnowhite\":false,\"chwash\":false,\"leiron\":\"\",\"lewash\":\"\",\"lsdryclean\":\"\",\"lsnospin\":\"\",\"lsnowhite\":\"\"},\"image\":\"\",\"materials\":[{\"f_code\":\"\",\"f_comment\":\"\",\"f_material\":8218,\"f_name\":\"\\u054d\\u0572\\u0578\\u0581 24\\/600\\u0574\\u0574 ART-110220\",\"f_qty\":0},{\"f_code\":\"\",\"f_comment\":\"\",\"f_material\":301,\"f_name\":\"301.02 \\u056a\\u0563\\u0578\\u0582\\u057f \\u057d\\u0587 4,8*250\",\"f_qty\":0}],\"meas\":[]}','10');
/*!40000 ALTER TABLE `mf_actions_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_actions_state`
--

DROP TABLE IF EXISTS `mf_actions_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_actions_state` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_actions_state`
--

LOCK TABLES `mf_actions_state` WRITE;
/*!40000 ALTER TABLE `mf_actions_state` DISABLE KEYS */;
INSERT INTO `mf_actions_state` (`f_id`, `f_name`) VALUES (1,'Զագատովկա'),
(2,'ՄԻջանկյալ'),
(3,'Կար'),
(4,'Օժանդակ'),
(5,'Վերջնական');
/*!40000 ALTER TABLE `mf_actions_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_daily_process`
--

DROP TABLE IF EXISTS `mf_daily_process`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_daily_process` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_worker` int(11) DEFAULT NULL,
  `f_product` int(11) DEFAULT NULL,
  `f_process` int(11) DEFAULT NULL,
  `f_qty` int(11) DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  `f_laststep` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_mfdailyprocess_date` (`f_date`),
  KEY `idx_mfdailyprocess_worker` (`f_worker`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_daily_process`
--

LOCK TABLES `mf_daily_process` WRITE;
/*!40000 ALTER TABLE `mf_daily_process` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_daily_process` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_daily_workers`
--

DROP TABLE IF EXISTS `mf_daily_workers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_daily_workers` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_worker` int(11) DEFAULT NULL,
  `f_checked` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `idx_mfdailyworkers_date_worker` (`f_date`,`f_worker`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_daily_workers`
--

LOCK TABLES `mf_daily_workers` WRITE;
/*!40000 ALTER TABLE `mf_daily_workers` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_daily_workers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_materials_in_actions`
--

DROP TABLE IF EXISTS `mf_materials_in_actions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_materials_in_actions` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_action` int(11) DEFAULT NULL,
  `f_material` int(11) DEFAULT NULL,
  `f_code` char(8) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_materials_in_actions`
--

LOCK TABLES `mf_materials_in_actions` WRITE;
/*!40000 ALTER TABLE `mf_materials_in_actions` DISABLE KEYS */;
INSERT INTO `mf_materials_in_actions` (`f_id`, `f_action`, `f_material`, `f_code`, `f_qty`, `f_comment`) VALUES (15,1,2,'0001',10,'pisa'),
(16,1,1,'',0,''),
(17,1,8218,'',0,''),
(20,2,8218,'',0,''),
(21,2,301,'',0,'');
/*!40000 ALTER TABLE `mf_materials_in_actions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_process`
--

DROP TABLE IF EXISTS `mf_process`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_process` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_rowid` int(11) DEFAULT NULL,
  `f_product` int(11) DEFAULT NULL,
  `f_process` int(11) DEFAULT NULL,
  `f_durationsec` int(11) DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  `f_goalprice` float DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_mfprocess_product` (`f_product`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_process`
--

LOCK TABLES `mf_process` WRITE;
/*!40000 ALTER TABLE `mf_process` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_process` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_process_details`
--

DROP TABLE IF EXISTS `mf_process_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_process_details` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_task` int(11) DEFAULT NULL,
  `f_process` int(11) DEFAULT NULL,
  `f_color` tinytext DEFAULT NULL,
  `f_34p` int(11) DEFAULT NULL,
  `f_36p` int(11) DEFAULT NULL,
  `f_38p` int(11) DEFAULT NULL,
  `f_40p` int(11) DEFAULT NULL,
  `f_42p` int(11) DEFAULT NULL,
  `f_44p` int(11) DEFAULT NULL,
  `f_46p` int(11) DEFAULT NULL,
  `f_48p` int(11) DEFAULT NULL,
  `f_50p` int(11) DEFAULT NULL,
  `f_52p` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_process_details`
--

LOCK TABLES `mf_process_details` WRITE;
/*!40000 ALTER TABLE `mf_process_details` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_process_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_process_details_done`
--

DROP TABLE IF EXISTS `mf_process_details_done`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_process_details_done` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_taskid` int(11) DEFAULT NULL,
  `f_processid` int(11) DEFAULT NULL,
  `f_color` tinytext DEFAULT NULL,
  `f_34d` int(11) DEFAULT NULL,
  `f_36d` int(11) DEFAULT NULL,
  `f_38d` int(11) DEFAULT NULL,
  `f_40d` int(11) DEFAULT NULL,
  `f_42d` int(11) DEFAULT NULL,
  `f_44d` int(11) DEFAULT NULL,
  `f_46d` int(11) DEFAULT NULL,
  `f_48d` int(11) DEFAULT NULL,
  `f_50d` int(11) DEFAULT NULL,
  `f_52d` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_process_details_done`
--

LOCK TABLES `mf_process_details_done` WRITE;
/*!40000 ALTER TABLE `mf_process_details_done` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_process_details_done` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_stage`
--

DROP TABLE IF EXISTS `mf_stage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_stage` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_stage`
--

LOCK TABLES `mf_stage` WRITE;
/*!40000 ALTER TABLE `mf_stage` DISABLE KEYS */;
INSERT INTO `mf_stage` (`f_id`, `f_name`) VALUES (1,'Ձևարան'),
(2,'Սոնա'),
(3,'Նարա');
/*!40000 ALTER TABLE `mf_stage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_task_stage`
--

DROP TABLE IF EXISTS `mf_task_stage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_task_stage` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_task` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_stage` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_task_stage`
--

LOCK TABLES `mf_task_stage` WRITE;
/*!40000 ALTER TABLE `mf_task_stage` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_task_stage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_task_workshop`
--

DROP TABLE IF EXISTS `mf_task_workshop`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_task_workshop` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_task` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_workshop` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_task_workshop`
--

LOCK TABLES `mf_task_workshop` WRITE;
/*!40000 ALTER TABLE `mf_task_workshop` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_task_workshop` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_tasks`
--

DROP TABLE IF EXISTS `mf_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_tasks` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_state` int(11) DEFAULT NULL,
  `f_datecreate` date DEFAULT NULL,
  `f_timecreate` time DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_product` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_ready` float DEFAULT NULL,
  `f_out` float DEFAULT NULL,
  `f_stage` int(11) DEFAULT NULL,
  `f_workshop` int(11) DEFAULT NULL,
  `f_responsible` int(11) DEFAULT NULL,
  `f_notes` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_tasks`
--

LOCK TABLES `mf_tasks` WRITE;
/*!40000 ALTER TABLE `mf_tasks` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_tasks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_tasks_output`
--

DROP TABLE IF EXISTS `mf_tasks_output`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_tasks_output` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_task` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_qty` decimal(14,3) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_tasks_output`
--

LOCK TABLES `mf_tasks_output` WRITE;
/*!40000 ALTER TABLE `mf_tasks_output` DISABLE KEYS */;
/*!40000 ALTER TABLE `mf_tasks_output` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mf_tasks_state`
--

DROP TABLE IF EXISTS `mf_tasks_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mf_tasks_state` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mf_tasks_state`
--

LOCK TABLES `mf_tasks_state` WRITE;
/*!40000 ALTER TABLE `mf_tasks_state` DISABLE KEYS */;
INSERT INTO `mf_tasks_state` (`f_id`, `f_name`) VALUES (1,'Ընդացիկ'),
(2,'Ավարտված'),
(3,'Չեղարկված');
/*!40000 ALTER TABLE `mf_tasks_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mgapp_devices`
--

DROP TABLE IF EXISTS `mgapp_devices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mgapp_devices` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_devicename` tinytext DEFAULT NULL,
  `f_fcmtoken` tinytext DEFAULT NULL,
  `f_apikey` char(36) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mgapp_devices`
--

LOCK TABLES `mgapp_devices` WRITE;
/*!40000 ALTER TABLE `mgapp_devices` DISABLE KEYS */;
/*!40000 ALTER TABLE `mgapp_devices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_additional`
--

DROP TABLE IF EXISTS `o_additional`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_additional` (
  `f_id` char(36) DEFAULT NULL,
  `f_coordinates` tinytext DEFAULT NULL,
  `f_customer` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_additional`
--

LOCK TABLES `o_additional` WRITE;
/*!40000 ALTER TABLE `o_additional` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_additional` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_body`
--

DROP TABLE IF EXISTS `o_body`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_body` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_header` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_dish` int(11) DEFAULT NULL,
  `f_qty1` float DEFAULT NULL,
  `f_qty2` float DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  `f_service` float DEFAULT NULL,
  `f_discount` float DEFAULT NULL,
  `f_total` float DEFAULT NULL,
  `f_grandtotal` float DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_print1` tinytext DEFAULT NULL,
  `f_print2` tinytext DEFAULT NULL,
  `f_comment` varchar(512) DEFAULT NULL,
  `f_remind` int(11) DEFAULT NULL,
  `f_adgcode` varchar(64) DEFAULT NULL,
  `f_removeReason` tinytext DEFAULT NULL,
  `f_timeorder` int(11) DEFAULT NULL,
  `f_package` int(11) DEFAULT 0,
  `f_canservice` tinyint(4) DEFAULT 0,
  `f_candiscount` tinyint(4) DEFAULT 0,
  `f_guest` tinyint(4) DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `f_fromtable` int(11) DEFAULT 0,
  `f_appenduser` int(11) DEFAULT NULL,
  `f_appendtime` timestamp NULL DEFAULT NULL,
  `f_printtime` timestamp NULL DEFAULT NULL,
  `f_printuser` int(11) DEFAULT NULL,
  `f_removetime` timestamp NULL DEFAULT NULL,
  `f_removeuser` int(11) DEFAULT NULL,
  `f_removeprecheck` tinyint(4) DEFAULT 0,
  `f_comment2` tinytext DEFAULT NULL,
  `f_reprint` tinyint(4) DEFAULT NULL,
  `f_emarks` varchar(128) DEFAULT NULL,
  `f_set` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_working_day` date DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `un_emarks` (`f_emarks`),
  KEY `fk_obody_dish_idx` (`f_dish`),
  KEY `fk_obody_store_idx` (`f_store`),
  KEY `fk_obdy_removeuser_idx` (`f_removeuser`),
  KEY `FK_o_body_o_body_state` (`f_state`),
  KEY `fk_obody_oheader_id` (`f_header`),
  CONSTRAINT `FK_o_body_o_body_state` FOREIGN KEY (`f_state`) REFERENCES `o_body_state` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_obdy_removeuser` FOREIGN KEY (`f_removeuser`) REFERENCES `s_user` (`f_id`),
  CONSTRAINT `fk_obody_dish` FOREIGN KEY (`f_dish`) REFERENCES `d_dish` (`f_id`),
  CONSTRAINT `fk_obody_oheader_id` FOREIGN KEY (`f_header`) REFERENCES `o_header` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_obody_store` FOREIGN KEY (`f_store`) REFERENCES `c_storages` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_body`
--

LOCK TABLES `o_body` WRITE;
/*!40000 ALTER TABLE `o_body` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_body` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_body_process`
--

DROP TABLE IF EXISTS `o_body_process`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_body_process` (
  `f_id` char(36) NOT NULL,
  `f_cookingtime` int(11) DEFAULT NULL,
  `f_append` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_print` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `f_begin` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `f_end` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_body_process`
--

LOCK TABLES `o_body_process` WRITE;
/*!40000 ALTER TABLE `o_body_process` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_body_process` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_body_state`
--

DROP TABLE IF EXISTS `o_body_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_body_state` (
  `f_id` int(11) NOT NULL,
  `f_name` varchar(128) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_body_state`
--

LOCK TABLES `o_body_state` WRITE;
/*!40000 ALTER TABLE `o_body_state` DISABLE KEYS */;
INSERT INTO `o_body_state` (`f_id`, `f_name`) VALUES (0,'Անհայտ'),
(1,'Նորմալ'),
(2,'Չեղակված առանց դուրս գրման'),
(3,'Չեղակված դուրս գրումով'),
(4,'Հավաքածու');
/*!40000 ALTER TABLE `o_body_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_credit_card`
--

DROP TABLE IF EXISTS `o_credit_card`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_credit_card` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_image` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_credit_card`
--

LOCK TABLES `o_credit_card` WRITE;
/*!40000 ALTER TABLE `o_credit_card` DISABLE KEYS */;
INSERT INTO `o_credit_card` (`f_id`, `f_name`, `f_image`) VALUES (1,'VISA','iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAACXBIWXMAAAG7AAABuwE67OPiAAAAGXRFWHRTb2Z0d2FyZQB3d3cuaW5rc2NhcGUub3Jnm+48GgAAB6RJREFUeJztmmlsXFcVgL/3Zp/xjMeJ9yXBdpzYcaQmYCcNJCQ0CEiCRKlKoraCINEqKm5/VQRREEQN9AdLK6VCFFoShIBQqgYJpKrKBihGbWISZ7ObzXbtJna8zIyd2Zf3Hj88M5733tjj/KhHsueTRpr77vLOPffcc869M1CgQIECBQoUKLBEETILBzo7nbLkLAUwms2KwWJR8iPWJ4fJEvYcbG0NpMoCwHdPXHzh7ODISx9NBuwxsw3ZagfRkD8pP0FMokBTsT24o2bZi69sXnVYeP5U1/4jF/telxUF2VaEbCvKt4wLgihAx7ra7xjERx4/eS8QtiGISM6SfMu1YCiAorBFvO3zuwEUgzHPIi0816dCy8RgLD7tCAUxz+IsPP5YYgnOWsOSV4DxK3XLATBYrJjdy/MszsIj9Pf3KwB2u52Kiop8y7PgLPktUFBAvgXIN0teAer0LxFCHj2XvaUgIpS0INjKZx1sJBQjJskzg4sCNQ4L4YTMWDimalvjsGAUBe0QRCSZoUCEj/wRxsIxVjqttLgdlFpNOSczEooSk6YPsAZRoNZhydlHrQCDBQQRqe840tB7EA/oOpi+8AaGlbt0zydjCZr/9gHhxIwCnlxVwR+2t/DXvlH2n72hau/ZtxVnxolzOBjl1asf8+b1EYIJSTd+mdXEK5ub2NuoX4DOe1PsOXWNiUg8/UwUBMa+9TlcprlTfHWtYECs3oZYvQ2TFEEa+AeJCy+jhMfTTaSrv86qgGO3R1WTB3iutRaAXl9Q9byuyIrTNDP503d9PHriKlFJ3T+T8Ugcl1l/RA8lJPZqJg8gKwpdY3521Mx9wJvdBxisGFbtYWrnaQyrnyR1dyJ7e0CO65r//vqIqryp3EVbmROAHo0C1pU40t+veAN849S1OSefYq3boXv2p1ujjEf08gB8MHY/55g5j4BHB4I0Vn6Px+q+ROxfz4AcR/b2IJauT7e5MOHnile9XVKrD3oFtGYo4PXeYQLxGZMXBYFXN69iR00J5TYzVzwBLnsCdHsCrHBaVeMowGs9d2aV/dzYVK7p5Y4Cj1S7eepML7/0rsG0/TcgGlHGu1VttKtfZbfwWH0ZAN5onJGQ2gGuLbGnv5+861XVbVhexLNra1hdbMdtNvL5KjfPr6vlyLZmtC7zvY893JgMpcuri+2q+vNjfnLd6eVUQFuZi3KbmR919dMx2ID48M+RJy6l64MJibf6RlV99rdUY0p6+F5fCC2ZFqDlwoSfgxcGdP4kG69dU6/+obZ6is0zRu2Nxrk5qX9/JjkVIABfrlsGwJEbI/wq9PB0tEjydv8Y/gwTthhEnm6uSpe15i8KAs0Ze3l3nf4A9nL3IC1vn+OdgXFdXea4p+760uUyq4mvriylPel3UpzL4QfmlQjtyhDyZxcH6a18AmJ+QG/+exrKKbeZ02VtBKh3WrEZZ1770/YG1maxiOFglCdO97Dv3x8yGUvo6g9rVv+ppkpMosCmcpfqeS5HOC8FfLG2JG3SMVnmmcsScYOdHl9Qp+HnWmtU5bkcIECRycD7X/sM339oRfodmRy7Pcqn3+lSWdl4JM6x2+pt9+3VlQBs1Clgbkc4LwW4TEa2VLrT5UueAEdvjnLkhnr1P1tRzIZStQn2eDUhcJl+tW1GkUPtDZz/ehvbq9y6+jvBKMcztsPvPhwmkhE2N5a70lakVUCvL8T9uN6CUsz7LLAz6QdSHB8Y58+31KugXf3RcAxPVB2js8XyFK0lDk7sXs/R7S26ur8kVzwmy/y2966qLi4rdHTepKPzJj/uGsBqmJlWKiGajXkrYPcKtbM6M+zDmzG5GoeFRz9VpmqjNX+A1qQFyMrsAerx+jJd7m9Obo+3+sa4pzlXdE/4eeP6cPoT0SRVc/mBeSugqdhOo8s2a/3+lmrd4UZr/kZRSMfqfw562Pj3//GLy0Nc9gQYC8eISDLdE36e7bypS223JreG1vnNh7kSogf6MWDXiuW62AtgNYg83Vyte947qVZAk8uednTXfEEueQJc8gT4YVf/nO+tdVj4ZlMF/xmZ5LJHnXFuq3JjFkVkFBRl2rLCkqxyzqmESO9iH1QBddkVsLexPOtxVWsBrRkOMNv2yEap1cS7Ox+iym6h47+3VHWNLhsnd6/X9YnLCqV/PJtOplIJ0Rq3Xdf2gS5EtlYVU2TSn8gy8/5MtFlgZgq8pthGW5kThzH7j7AVNjOH2hvo3bOJZredvvth3h3yqNrsS4Y+LSZRoL1MHQ1mS4ge+FZ40B9RORmDILCqWO8bZEXhqld7DLawzKK2FCU5Zo8vyFQsQV2RhRUOq+7CxBONcycQVfVtdNmyLghMh05Phh+psJupzEjQUhSuxfMtQL4pKCDfAuSbJa8AY+L8TwBIWI3E3bmvkRcbRunOGQAkM0i+RfensJws+S1QUIDBYlcA5KVn/QjmIkU0uesnAWIJcl4hLzYEV5NXtFdt+AGCiKzAVDjbgXGRIogIZe0HBIDRUwdeCA29/1J0ctDuNEu4bArGxeodRCNicWNQqN7yonnjocOqJR/vPOCUkn+WtpiNitViWnS7wmoJeITWg/qfvQsUKFCgQIECBZYa/wfm69R6iyeKUgAAAABJRU5ErkJggg=='),
(2,'MAESTRO','iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAACXBIWXMAAAG7AAABuwE67OPiAAAAGXRFWHRTb2Z0d2FyZQB3d3cuaW5rc2NhcGUub3Jnm+48GgAADJ5JREFUeJzdm3t41NWZxz/nNzPJJJPbhJncA8rFC9aCRS5B5SJFrWLLVWnrKqCPyK6W7aoodatP66roFgTbB6EVEaQUug9YUUBZ1Gr1sQTdrAL2QkgIgSHJJJlJTEgyM795949cJzOTzCQ/lO73efJk5pzzXudc3vOecxTnGV6v166CviLRVIEIBQpVAMEClCpAKABAcKFwCbiU4BKFCyjz++XdrKyspvOpnzofTBsbG4cEg62zQc1HmAFYBsiqDcW7BNkTCKo3HA7HGSP1BAMd0NDQkCniW4AwH5gGmI3i3QEBPkWx89w5//q8vLxzRjAdtAOkvNzaYE9djshKIN0AnfqFApconkhPd2xWSumD5DUwiIhq9NbdIch/AEMHo8SAdYAvTMIjaZnONwfKY0AOcLvdeRYzv6W9q18IeF8w32W32yviJYzbAQ11NTeJprYCznhpzzPcQZG5mZlZH8ZDpMXaUEQ0b33NKtHUPi484wGcmlLveDw1S+IhiqkHiIjW6K3bJMiiAan2FUPB82kZjodjmSD7dUC78e7NgrozJunBINTWgS0ZbLaYSPpDcwCaA4IjUaHFOGgVvJ6W4ZjXnxP6ZCcimtdbu0XBHVEb/eWvyN63kIPvwalKqHGD3iEzNRVyc1Df/AbcchPq29MhJaVPxZsCcPCszt4zOp97grhahC/97XUmBVlWxTCbYkauiVn5GpenRx/FCp5Ptzv/rS95fTrA43H/XMFPwypEkF1/QJ5bA8dP9GlQCBIsqDnfQz22AgoLQqoqm4WnjvrZfUrHF4yd5ahUxYorLMwfZopojCB32+1ZL0ejj+qAjtl+X1ibjw8RXPk4fHYkdi17IzEBtfQe1KMP0pKQxDNH/Wz8e4C2OAzvjTF2jVVXWShyhvUIX1BkRrTVIaID6urqCk2aXgJqSM9y2fAS8u8/6+7ig8QX0+fy4A+e5JBuNYSfScFTYy3cd0lYFO4WzOMjxQlh7hIRpWmyI8R4XUd+9CCy8nHDjH//Gzew+YpljD5Shb3NbwhPXeDREj8PHPahS0iVUxHYEokmzAGNntrvK2RyzzJ5/Enk1d8ZoiRAyYhJ7J22giRdsPl15pSeYUirzzD+r5bp/PSzMKdObax3z+pdGOIAKS+3iuLpkLKt25H1vzZMufqUIWz/zs+x6t0DPjmgc0t5Feag9EEZH9b/LcDWskBIma54VkRMPctCHNBgT10ODOsqKDuJPLzSMKUAVi1cS1KEUZTm8zOxqt5QWQ996qesqdupCkY3NNQu7tmmywFutzu1Y0vbBXnqWfAZMz4BPr58OokJ2VHrx9Z6cba0GSbPF4SnjoTqr4SfuVyu5M7vXQ6wWLidnvv5z48ir+0xTBmAXdOWo/ro5UpgksG9YPep9oCqEwJ5ycmWf+783mMIyN09CeXlLSDGjcmynFFYVf+hceGXLSQFjFlpoD2NtKlU7114e+dHDeDLurrRiJrU1SAYRPYfMEwJgD1Fd6HF4FBNhFFeY/Og+106vebXcbW1tfnQ4QBdBUMmBj75n/aY3kCczh0bc1ujHVDTKhyuCwkzlVmTW6FzCCi+3bNWij8xVAEATYs92jMqMOqJXg4Aje8CaDU1NSnAlSGVZ6sMFe6xZYas+/3BGtANjQkAXC29+AnX19TUpGgJCdoEICQ4oMpYB5TlXhY3TYo/0H+jOFDV2wGQaLGo6zUlwclhrRsaDRVenxp/Bs1q0J6jEw2RI+3hmqCNCSt2OAwVnlt3Mm6aZrOx5yrOCFOQEvI0kHBrc6NHawPBiOrjxDOiBWi2mPptFw9yksJ3/qLI04DMsJr8PEOFJ7Wdo9UccwKacxYzQWXssWV+BAco2h0wJKxiyrWGCgdQ/tjnlZqkRMPlT8mO0KMkWg+4ZBSMHG6oApeWfxRz27/b+06cxouRqYpL0yL0qI4hEHF4qlnfMVSJOR+9gj+GnLZP0yhPMyad3olZBdHnEw2IGPOqpfeA1ZhcHUBmUx2mlv7ji9IMG4FYk/8xwGqC+0ZFWVEElwbURqzMyUbdd49higDc+8YT+PowzmfSOJQTPiIHg2WXmCOuAAAoXBoqcg8AUD++H7KNWxKHusvIrI6+z/godwjNFuPW/5wkxY8vj85PwKWJRHcAaWlo2zZBonGz8kO7HqNVWsLKT6ckcWxImmFyrCbYdk0CaZboPU4JLk2J/K1PTld/C/WrNYYppkmQn7y6hEZz9+aoymZl30U5hskA+OX4BK4e0nfsIQqXJkr1e56u5s9BvbgOEhMMUS6juY5Hti2hyRTgrM3KnuG5+EyxB0p9IVGDDRMTWDAspkiyTGtqai0G+t2Aq4UL0F7/L3Aas0/I9bh4smEnSVPz8WnGGO+0Kl6fnsjCi2Iyvs3vl3e1wsLCFpR8GpOEiePRPnwHtfhOGMxmZcTFqK0vkfrCM/zq2iRevSaBEakDX/rMCpaMMPPRjYlMcsToTMW7WVlZTQrAW+9+DsXDcUktLUPWvIC8dQA83hgEKhhzJeqOhai77ghzYEDglRMBtpXpfOYJxrR5sicobsrTeHC0hZHxOlBYlpHp3KAAPJ6asQpVEh+HDug6/LkYee+D9vsBVdVIVTXYklG5OZCbC1degbppJuTEtqRWtQhvuXSOeAVXi3D2nHBOF7KtitwkxVCbYnqOiUkODdPAOo4EdFXocDjOdJF7vTUfh2SG/3/jkwy7czz0OBcQ0V78+vT5iqHY2fmxywEZ3i9/Dxh7LDMIVFRUsGzZvxjOV4Hr3Dn/+s7vXQ5QF1/cilIbDJc4QFRXV/Phh3Fd+YsJonii5z3jkDWjtTXwNFAZjbi5uZmKigqOHfuCt99+G5/PR3V1NW+88SZeb/dK4Pf7OXjwHd5774/ovZKbTU1N7N+/n+rq6pDy0tIT7N79GidPnuwq03Wd3btf49ixY11tmpubOXDgvykt7b6bVFLyvxQXH+7fePgiPd2xuWdZ2Bzq8dTOVciuSAy2bt3K+vUbyMnJpra2jrFjx1BeXo7dbufIkaMcPHgAp9PJnj172Lnz9wSDwqlTFezbt5f09HQOH/6EFStWMGXKFD744E+sXPkoN9wwkx07dvLKK1uYPLmIhoYGVq/+BcXFxSxatIQlSxZz1VVjmTFjBrNnz6GhoZGMjHSWL1/OtGlTWbLkbsrLT2KxmHE4nGzfvi2qAzTh1pjuFXu97n1ej1t6/61bu1quGH2p1NVWyeHijyU7yyE7d/xWvB63zLh+mrywbk0YzbXXFMlLv9kgXo9bvr9wgTz37NNSXXVanl/zn3LrrJvF63HLvy5/QO78px/KidK/dtEdeHuvFBbkhfCaOuVaWTB/btf3D95/Ry6+aKi4zlSIu8Yloy+/VPbt3ROmQ8ffHyPZGiWcC94P2udAWGomPz8fk8nE0KGFAAwdOrTjfyGVlacBKCkpYePGX5OQkIDH4+Hs2bMAnDxZQWXlaQ4dKkYpxY033gDA0qX3snbtWmbOvJF58+by2GM/ifrjXHddd77yxIkysrOzSU5uP+4vKMintPQ4kycX9SZzC+a7IvGLGDdmZGSXCeqHwIAurq1a9SxFRUWsXv0LEhK6H4tMnDiBMWO+yaZNv2HjxheZPft7AFitiaxa9Qz79r3J9u2/o76+nszMIei6TlNT6EGpxdLN7+qrx3HmzBlOnTqF2+3m+PFSJkyY0FsdX1BkbrSb5FEDZ7vd8brAip5lycnJ2Dquv2qahs1mIympPW1ms9mw2dp/ieHDh/Pyy5u57bbbyc7O6fqFFi9exJEjR5kxYyZFRdewYcNGANat+yXTpl3P/ff/iHHjxpGZmcnIkSOYOnUq1103lS1btnbJT0np7pSFhYUsXryIOXPmcfPNt3DbbQu47LLQYzhBlvV1g7zfQNJb796I4t7O721tbSR2JEhaW1uxduQNA4EASilMpvadWGnpCQoK8tE0DYvFguqR56+srCQxMZGsrKyusurqalpb2xg2LPTthdfrJTHRSlKSNUReTzQ2NqLrOna7vbdxg7sqCyAi5kZv7S6h/Tj5HwWxXpbud++olAqkZTjmorhggqT+0HFdvl/jO9rGDq+39hFEnomX7iuET5BlfV2O7o34n8zUuxeKYhOQ3G/jrxbn98lMJ9IznTsE82iBAb/UOg94XzCPj9d4GGRX9nqr5yHaOiB/MHwGiq/t2VxPuN3uVLOZhxQsBYy9WBAFF8TDyd4QkYRGT+0CgQdQTDSKb08RXIhPZyOhoaF2fDDIdxUyBZgIDPRo6R/n8XQ0SHm51ZuRMlGDKaCGBxGngixQTpAsQP86n8//H1CpHO4lopyGAAAAAElFTkSuQmCC'),
(3,'AMEX','iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAACXBIWXMAAAMJAAADCQEvBljhAAAAGXRFWHRTb2Z0d2FyZQB3d3cuaW5rc2NhcGUub3Jnm+48GgAABnxJREFUeJztmm1sW1cZx3/nXufacRM7Lw40S9LaeWlTVdCUlcHG2iwr2jShbmWARumGmqxIfOHDJnUqSIh9QKC2gEDTSsvUboOqnZi2gSoGqJCktJ0oSCthpUmb1m7SUKeJkzh24vjt+vLhOm6yazvdBFxpuT/pKNK555z7PP/7f849vgpYWFhYWFhYWCxTBEDTifcaZC2zH0Q7aLVmB/W/RQRBO60K6blrOz5xQzQf66uXJPqAKrND+z8zmcmwQZIkDrD8kgeokiQOSLrtlyuiXfro13wxtFrJ7BDMxhLA7ADMxhLA7ADMxhLA7ADMxhLA7ADMxhLA7ADMxnZHgyRB96OtfLy0xHAtls7w4sVb7Gkr/JPiO+dHeMM/CcDrDzXzyWrnhwx3MX8JRvnm6euomsZ9K8s4tMWHXRYFxx8dGGffheCivjtywBdWVeRNHsBpk3hqjafo/N3rahDAppoV/7XkAbbUlvP9e+q552MrOLjFWzT5k9fD7H9f8nCHDuhaVwPAq5dD/ODdm7n+rfUuDm72stKpi/P2cJhnzg3nrlfZbXQ/1kqjy05HnYuvNOmfHc4Eo+zuDeTGuRSZv39pPQDb/zBI/9TckjHtaKnm+U11PN5YyWO+CmQh6JuI0dnjZzaVYW2Fg2Nbm3ApMmdHo+w9fwMtzzpLOuC+lWW0VjhQNY1fXgkBUCrr03r+HWEomiw4dzKR5vVruvWfa6ulo84FwCsDoSUTXIoTgxP8pG8UAFkIBsJxdvcGmE1laChTOPKAD5cic3Fyjm+dGSKdyZf+HTigq1V/+n8aiTAyoye7794Gnjk3nBVlnO/eXWeY1+Sycy2S4Gj/OF9rrsbnsgMwOB3n7Gh00Zh8bFtdwfc+bVxXzcCz7wxxbnSGw5fGcCkyW+tcdPX4iSRVPA4bRzsaqSktYSia4Bu9AWLpTMH8ijqgxe1gc205AK9c1p/a+qpSHm5w83CDG4A3/VNEkqph7rxwwViK314P5/rn11ldbufBelfBe6saJFTN0Nx2mRc3e2nz6HvJgX8EeeLUVSbiacpLZI50NLKqTCEUT9PVG2AykS6WYnEBOrNJvDcZ493xWQCebNE3vK+v1f/G0hl+nbX5Qu5dWcb6ylIAXuofI6PpJXHy+lR2bQ+yKLxpvT0c5nNvXTK0mZRKqU3iF+0+WtwOAKaTKnZZcKjdS2uFg5mUyu7eQM6xH0oAj8PGo94K4HbNykJglwV/HokwEU/jcegVdOxKCFVbXGOC25tnIJLg1Mg0JwYnSKgalXYbX/RVUjh9KJEELkU2tPk5qqaRWXBPmyRwZPemdAYSamHbL6TgHvDUGg8lkmA0luL3w9O5mz77zrBhbDCW4o83pg39j6xy8+M+hZuzSX7+rzHG51IA7GypxiFLRQXY5q3gh59pyHttOqmyq9vPtUgCWQjKFYlwQuXpXj/HP99Mk8vO0Y5GvnrqKqOxVLH88zugVJbY0VINwK+yT1cS0OZxGlqpTV/i5YEQ7zMBshB0Zkulf2qOUDyNXRbsXKOvTZESSKka0ZRqaGNzKTp7/FwOx5EE7PtsA68+2ER5iUw4odLZ7efmbJJaZwlHHvDhVuSiAuR1wOONlbgVmbkF9d1+l4tDW7yGsfsvBDkyMM4/J2JcCMUM17/cVMULF2/lNsrtvkqq7Pptizng5FCYk0PhIiPg+U31bMuW6eF2L109AW7NpdjVozuh2e3gcLuPzm4/cwVKwuAAScCu7Ob3ZuD2Dr8z64jhmSR/G5vlSjgO6AcSKZvJ/HF3IU6bxI7m6lzCnWtrcteKCbAUezfW8kSzfrBKZjTurlnBz+5fhSwEQ9EkT2dfixs9Tn6a7c+HWHO8b5FxH2pw88L9qwFIZzTmdVOyWc6f1FyKzJnt63DIEsk8hwxFEsykdPGcNpl0tj4USXAzluIuZwmqpqFqi9f/oPyoL0j/ZJzD7V5sRdb4TWCKvX81ngYNDph/f4O+syrZBnAhFMsdUyNJld9lLaosGLdwfFzVeMM/hSRY1H988PZbZWH/B+XgxVu8dGmcs6NRvn1+JO9Rd57tvkr2bDT+YDM4YLmx7L8HWAKYHYDZWAKYHYDZWAKYHYDZWAKYHYDZWAKYHYDZSPp/Ti5XRFAC7bTZYZiHdlqSNXUvYPyg99FnMpNhj9S/81NDsqZuAF5bHuUggsBrqpDarj65YcTsaCwsLCwsLCwsTOM/D0hr2RQ5pqcAAAAASUVORK5CYII='),
(4,'MASTERCARD','iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAACXBIWXMAAAHCAAABwgHoPH1UAAAAGXRFWHRTb2Z0d2FyZQB3d3cuaW5rc2NhcGUub3Jnm+48GgAADSJJREFUeJztmntwXNV5wH/n3Mc+tJJWsiRbsh3Zsg1+hPAyAwN2MZiYV4ktUhNwyPDwULCTUkoKUyBJXVMITSZJm9LHpO1kBkIoBVKaDLSBceIBwiOMscGJwcZGBiuytBLSrvZx977O6R8ryZa8kiVbzh/t/mbuH3vOt993vu+e73znnnuhQoUKFSpUqFChQoUK/x8R06FEX3llhHh8NmeccVBs2aKmQ2dZO/9DPYPm6WG/3WQo62WxOTNwsjqnHAC9fr1BEKxA63bgYmAO0JDty7KvsxNDCi2FoUwpPduyDsRs6+/n7HrzB1O283OaCPgcgrXAGcAsrWQk+F0dVt8nJRkhwZBKR80UtnhC9jj3iy14U7Ez6QDo9vYmtP4acAPQcHRfti9Lti9LVzFd9r+mlDoeiXVGY3Z769tv7pjQzgusQfM1BBcBcqRdSfxUIxQEdqa7/H+lRMft7jAu/9C+rTChnWGOGwC9Zk0V8fjdwL1AYmz/sPPAuAEYMSYE1ZFYZ7wqdtXcHa/vHmXnec5C8C3gs8eMYch55dnIwB83ACPyQqIT9l7ZYFwsNuR7JpKVE3XqdevOIh7fA2zlOM5PBq01g8XCnN7+gXc/PvP8rSPtL/B1BDs4jvOTRWiFzBZP14fcw+EP4ndMKDvuYNeubUeIx4Gqcv3lnD9cTKMnO0ggWZ3YueBv3t4LXF92DErip5pQnjXSNpkZMNqQQNVFf2xscr5YrrvsDNDr1v0JQjzLFJyfKhowatwlTMH5EzOkkf3OhuDR2Bvluo8JgF637krgbxlndkzs/OSLSjJpu803HIq6H9bgfVw9egzT5fxRGBnn/OAf4/8ytn3UiHV7+2lo/WugtpyS4935w8UMetJJMJp5qwIarvvwuM5POQWOQguJarRvMm8rPjaib6Rz/XoDrZ/hBJ2fLAKQQhxzdb4cwf24Bm+a7/wo21oh+4Mf6i2MrKjmSK/v30xpw3EM0+U8wLw1XmrGuoNNY9u1knipJvQpcn4YEQQybIxtA2clDKWAXr8+RhB8gNazx/5hKs4fLwVith0sfmifObZdK4Hf24D2LYStEMb4Ok4mBUbsSYPiTPtT8VudQ6XBeN4dCHFSzk8Gx/PMnffMm1CmpjbCpzZNvKE6WYQKieT1z4GlpTVAiA1jhU7E+el4ssoOeoRZYxo0HQcnPB1A6GuvnYNSH3PU+E/0zne7GZQuP33rZ0TTbQ++mxz+rZXE62lC+1PL+elIgWGC5qorTLRey7Dz115LeO5ycrEYxgsvET76ryRuu4l8+1UEhsRID8IXNk5twPEYwrRInpcZeUqbtPPSxF3xHbLJcwmESSTMkeh4Fvvl+6fsLACGDTe8hB8GGM/fgij0bjVRagWi5H+47AzC0xZRSKWoap4FQmB88Y8ohAEAMfPI+iUbZqCzWbQ7+ukz0jYfa9lS/I4O3N/sYfHTTxJbsph9G+9o6tg8uSQRQrD0AYV/9XP0qWRp26ihIBJEk4uPCFbNAjcNQXFihdIEFUCyjWD2RXR/0sfcXBcqaiw1kbIFrcn2ZalqbSVXKJQGYRrY55xJxjRgKACyq5vEn20m8oV2egMfpRR2Zxfhxjuxli2h9cH7yERstNbYgHvxZUTb5pMtFIg++A0Ka3dTe9UVWBtvIrQsjFyOwQcfwXn1V8x75CES551L969eQ664ENn1M9JGI1IH1P3up1iHXsSb3459+FVY9TDhWbeTcjShCqkqHKLumdWwcgssuJL8/m2k51xBy09Wkb7qSdLxNiKqQLLnZfo++QQReqWABDJqonVzti9LPjSonlFH8VAnGBJtGJjXt5PzPAwEIRrxwQH08rPp6esDz8OvrcGd2Uj15o0kV62gtzqBdF2MfAHdP0CkpQUZjZJOpdBSUrP8HKJ3bqboeRihwkskSHxzK87K1dSsuJCwYQZq9SUY/QNwzka8gQzJwd1EdzxUmoGpt5CBT/Hqp+jv74OgiB9poN9qxrroIRLzVuDWtNEzt5pYOIh3zeP02/NBa4oixuFZl0MQkPBLB0lCKUNme7Ot2b4s5oL5FD0PsjkEICwLZ/nZRFJ9hEO1Xb/9DtlbvoK8ZgPW179JfH8HAGphG0ZLM34YEjz3U3rWXE3q+huJLlxAznEQPSky13+Jlq/ehRsEeN/+Hr2rPktMawIpqVp9CXZLM4OFApbj4D39LKEspVvk4HPHzOjIv6+m5bHFzPrFLSQHdgHg1i2BGYsZzOeJ6CL1HU/jNp2HIWDOa3fRum0DplGqLla+sxSAMBRmfiBnAViL2sg5DrKrG1FXi2prpaBCEu9/AI0zSqtkx0cYj/8TXvNMHHXU0V8qRXH7q9gXnEuw7nM0fnoZvbdtIrZwIel8nvDDDoTnYbfNR/X0EL33bqL33o0LoDXRMz9DqDX5YpHCPfcTb2kmUApDCsyP/nuU8zreRP+V/4lT1YobHqk4hj+IkjY5p5+WNx4gMuc8ckFA3Okisu/p0pJhCTIhWAPvH1kehCEDAHNhKQDs248ACvEYpgYygwCYSqP/7hFyMxsRRZfEa2/RIA2kEIh9B0jfvxVe3IYQgmDhApJ33Yl57lm4nkew5z3suXPxw7A0u5RCKIVUClNrjFyewUIBQ2mKO3ehtUYASoOOjTp9I7P6R6Sjn0Ioj4bubTQZeaQQWF56ZP2K7P0PqF+IHwRE0kPOVjXhqtK2x+4pnZZpw9BSGkYBIFi2mFAp2PkuYqiWR/bsRbfNKwVgMEuxvlTGzTvvQ//bj/AiNkpr9L4P0UHA4fu/gd2TKk2zZUsIFi0CoLjrHbyuLizTRAhB/9Xr6F1xaen6g8uwG+rJ5vPIXGnv4XYcxDJNtNbkVnwfFZ+FjjURzrqAgl0KyMxX/pTqV/6ColGN0hobn0yhgK2LgIL0QbTWOA1noyO1ZC5/rJTigNW5ffj2h6aUZIDa4qxGRBiifr2zVHYE6B8+gX7gqyXZrm6MRBXKNPD+4VuEhkQ5DgKovW4d8p+/S5geYLgg+e+9T7BwAQDV3/02hQcfxtt/ADNZS/3zzyEPd0NdHTgORr6AH4ZYnV0AOO/vxejdBcxmMDqP3GX/hdaaZP/rmKpISITDKx8lQKC8UiqGVbPxfJ/aQkkHHS8iF36JnFnHwQ3vjWzQDAEy1zU0A6QnpW28IRtm4CiNFSrwPKQKibgeeuduwkQVQgjE3g+wXvolAggMid1dutNmqHAtg65MGo/S87V58CPS3/s+RqokE0qB+5vfcuD2L2N2HCQQAq+lGS8WJdx/gGBOC0II/D3vARCLWITb7iCpB4ZSQYMQWD1vUn3wOQTga0k8f6h0R4UiW3M6QgjsT4bOWjteIpbeM5I60dKKg60KR/LJku+LzIpLzs/15cseF5UlWQtFF1wXXVcLfoDI5kAI+qptvNToQ1h76WL8Ax1o1x1pk3VJ7EWLcN/djS4WsRoaQECQzqB9n8Y5UWbeWCpVOlqPqlmA0bcLlI8MfEzXRwQOInAIY40I5SENC4QBxQEIj9gK65cic4dASFRiDsLNIHOlKhA2xtcKgJ4zL8wHbhCfdBDGoccdJNTlXwwZQtK6ZnI7wcj8IkYyKNs3Xc8C2rKUvNc3TAArYv8ycIOrT1rrBIRaERaMsPqi3O/hUW8SxIy94JdOhMyQm6Uhe1SoJnxPcLJ0vqoN8/XqCWVmniOpuTRzKodROhCpEpfD0JlgzY7tfZFE7KmTVXy8CR5qhRsE416h0lSvHDzZYRwXVW2/Fb/VOQRHnQnWxfStfsG8NvCDyKk0LoVg9nILaR17bmA1+4gy7dOJNk1tCOfS4d8jARDbtxczF172+UI6+zOl9LS8Ni+H0prBfdKbu2lg8u+6pgsh0HX2ZvnHQW6kaazMwAWr/rKQLmw5Ef0pd5BgnCowFts4craQqDdp2Ti5V/0nUwXC+tgT5ibnxlH6xgrVvbH9r+K18WdOyMIUTgW9MMALA6QhmLXh95D3tbFdY52Hcd4N1r25fX1VXfwRKcUpTci4FXEWbB7YL2PhqTMiBGEy9hPjK87Z5brHLXvJ17ffF0vGrjMso/yO5GTGBNRVJXYs+2B3PH5X1yIjkX+KUxFr09BBXfTPzS87nx9PZMK6n3xt+zNxO9IcrY7+YrpmQ8yyvRm1ybsX/vbt5cNt9o3914t4do2IuF3TYQMhUInoh06j3Wptcr4zoehkdWZXrl7qF4Mfu4XiZ1RYvkr0ull8XX46xyzbrY5XPdz6zptbywoM4T1ed7vy7b/Wnt1Qrn+iRVALiY7ZfarGarc2Zl+d2KMSU/9Iatl6e7C27w7fC28OvGCJDsLIcNkcDoBAYEihbdMqxGz7NcM27zvet0FjcR6rnW9Iea8OrGsIzCYVSgstRgVAC4k2pCZi9uqoeNqod+4R1+FMxc601PvUqlWJiM+ns4XCaVoaO8d+/zNd6Cfr54aBf7aRDwUF8xVx92D/qbBToUKFChUqVKhQoUKF//v8L/ebGkimABNAAAAAAElFTkSuQmCC'),
(5,'ARCA','iVBORw0KGgoAAAANSUhEUgAAAF4AAAA+CAIAAAAtRDtjAAAACXBIWXMAAA7EAAAOxAGVKw4bAAAWxElEQVR4nO18e3SdR3Xvb898j/PS0dO2ZD0sWbJkW8rLTuyEOCQhCY+QRwnJIqElQEuh9HJpV1sKq01vWaVAyw0XWIFLIawmlwI3hNBVAoHYie08nNiOHb9tWZJlSdbLektH5/G9Zvb9Q89zdOQ4q1krXTf+rfOH9H0ze/b8Zs+ePXvmHGJmXEI+GHN/aEyf4sGfQkTYLHw7NXrbQGQXUvGNsKsBAYCYGdCYOoyubyCYAgDWb7OSbwtIAIBRiLq/RuFVgCBmhtuD1r9GkJx9/U4GaxgxrP8GQmsEAB7bDn/yEi8AQAL+JI9vx8ykwvRZkHybdfqvA5KYPotZarQH0Nus0H8hELSLWWouIR8uUbMsLlGzLIw3LrIAASIIupBjUj5Yv6WLHYMBAkiCBOjCPpHBDK2BtyDEv2hqWHPx9SjdktEFSi1bKqa6aXwn0r1vETsMEUK4kqMtrlkTyELGhVZSwxQh1U99P39LYpGLpIZBgmINiF+/b0fn4QOdUuRRkbW+8dYrNrVU4Mx3oFL/2YCAFawVquz2keDKc936TNvI6MiE1suaQ6DU9Te1XHdNGfRP/lPtzuHiJxRh4mXEN3V39D/y1afCIXtpCc8LDu2p/7dff5rD1ZQ8hQuO8BuAAxgF/qqPn+hZ++TjLx7Yc3JoYCoILjRNUqlMQ9NKBAz11oT1F0kNgQMOUqTVUG+/aZqGkWfOKy0H+kZAErLgzWvCyMoBMFd/tmNg/be/8rMDe04zQ0qRt9EZBIrjBaEt19Vy4t8JChDg4OI8jlyOx4ufUJJKbz3VgRd2nLTM/LJMg1IpPTYelNjx7NoX2K8Gs/oBkDEIEwCUw7H1Kv7uf3voJ/tfPGWYRo7zZYbva62C+Seer66+tmF1ZZw7OmcFmkUsw2/YMQpSUAmwAuVScXHUsOZwNWIbt39/7+DAtBD5R08Iyjh6YjxTErcW1fW46Dpa/Qf5JbvHeGgPeUNc+RGKXD639mmS0f2vdD7z1F5pyDyLkhBbtzUUlcbmHxSVxj/+2ffAPUrpTkDCKEDF/RS/6iK6FsDt577HyenNYediqGGQQcU3HG2LPv9shwr0ctQAUEqPj003LFIaLKnqjxCq3r39VG/3cE759S1XbNl6K7xTvedrf/v44f7u4RUVpb//xzeWrij4yfefTCWdSDTXqbme/tr3Pv7+39u0WA0hKETH0P5dKBcExKpH/HWPffm51qNthWXVJPN7vamhnlW16+7/o5uvWPcZ9P5vOAOL2bkoathepcNNzz71as/ZIbpgZBG43uSkgt288EhIPfiEqPvCwb3t3/nKL0xzoUXPD67dUvbLvd/p62946POPvbD9GIM3XdNw90e2FJfGTh06ZZhmjvx0yr3tjk33PnA593yTEkey254EmZhZOq26M2ew49n2ro5hIUYvpPCu/tdeaf/W45+9vPKD6Hts8atsamacQpZbYpBJRde9dqzgpV0dWrGUNNdlg3WQkz5l5qmJNGAtpl+M/A51X4hGrZBthSMLcy2d9hpaNg72jf/ix6/sfaG1sDDiucE1N2wsLIkd2NszMOiFQrmjTUQf/ZP3IRil8RdA2cSJ0JzCFozC3rOD0xNJyxRSimwJ2Qpb9tjw1L7dJy5/MAKyoZ1lqMmLUEUqfO3+F473dp0nIQBozfG4fdW1Ta/uPqFUFjcMeK4HCoFMsD+ztMGuYMbJ19tyLM60zMN7j/3Nf0seP9BGJIJAWSFZ31gRjlgHXzkV+D6yqdGMktLQug1VPP4zAi0bNwkDMlJQYDRuXJ1K80yjDE4nneHBcc/xctgRgkzLAHROkJ9NzdLJQgKFm0+3m7uePeH7PLN8uq7aeEXltTc1v/z88ZzirPl87yhQBJJgHwBYccEGgNuOnTGsrOZMg7p6vNHRU5FYYSgCYYjLrly9+doa2zZaX28VSxyE76mmzeXlFRGcPnWhyEVlkDjy7hvuaL78dqX0LDUsB86bP/nBzpd2HMkZoVDYqqgqBQ+CNWhhxc+xmhxr07ArE9aNr+4+2dUxIOYsU0rc98n3FpdEhaCc8JTBick0SIBMcGaGayraePbMyOCga2T3Vim+7qaNd92zMRQtAmDZxtq1xppaf3oq2ds9ZNm5Fq2Var6mBQA5fUvX2gWdjTjrdFS0RitWLjwXkbLKzY0ta17ake2hQIXFsZq6QgSHwC4g5rm54ITigMtuGDhvP/sfB3wfMz7Rc4P1LdXvvq2l58yAZSGVZpm1UsjM9DhIQhgAz22CNuzf05Fxgmh0gZpA8YpS4wv/cE/LuhGaPAYArOCeg39Le4/V15c2ZK4JW5ax/rI68s9AJUAW8kBz8fVU+p6kVzg0HPi+XvRC9PYcO7TniOasbIPWXLE6WlMFnuyi7I3x8tSwgr0yE75t+9OvdbUPGcZsrzTo3k/cHIlaRJACrLMSGyTId9Igk0WEMApmtleSUX7w5T054gM/2HhV0/rmSur8BtLnAAloACi7/fjBrkzak9nUBIrjBbLlyko9vlNwrl8AAPa45OZU4Ud3/KZ792+3nzuX1nqBGtY6mUhOjCZkduShta5ZWxGzppHqy0nRXICagCvumJq2nnxst2aa0dMP+IpNtXffvwWAlBSNyqlEVqTLjERSsbBgzIQ2CuEqkHH8wAlpGNklecNVjUIIpHpAAAKwglUGGek+cw60YNgzUH5QUVNTWBwRY/vyqM0eRxr8VZ9+7JG9jz3yO89ZSOl6vg4837BM0yCi3NjDNI3mTeugUggmclztMtRoBXs1l9z77T99fGhwMhyetd7A9zdfv35iLD01kRk+nxBLXKFtiYlxf3Q4VTZrmUxFjcdPjHf3pEN2lqMJh62NVzQgsR3sgkKzHbRWQBa0HusOAiWtLOkMNG+qD4UsOL15lgtmqvnQsRPpR7/5a9dT81sZz9flK43P/Y9PVlSvemXn4Z/+y3M59ULR8PqWMrgvgP2caGAZakij7g/aTp7f8asDhrFQIRy2fvHYzqce3wmAmefXrMXIODrjWwiVYBogG6GrDu/r8l3PtkLzZXxf164Jb2wuERO/zGo2Vt3a4Q4MJJdu0wzDWH95naUPQaUgQlk2pVyEaxDZ9vNHf5xOuYtDJyno7x/5/C3vrU074vVXTrmOb4cWuuO4urY+cllznHu68uxG8vDCCtF1ntz8g28+nUi4pjlbixlas+sETiZwMoHr5t80Oo7KOIqMCFjBKIKwjr3WmmPHWqmS8krDsijTszBWZMCq7+nKJKeSubNJsWWJxqYy0xsEmRBzH5IwIlyyjas+Mj2t9jx3aHEA7Xm6aX3h1VurdN+/plPO0f2tOebGzJdtboDOwBlcmrpcajUawkLFna8fHN71zGHTMud5MUxYlk1zPlxr7bmeXsJP4AfJhIfSGMAcLs84xuC5fsvOWlCIqHlTfTjswBuZi9wYZILM0aEJz/VzZEpJDD60/+y6dY3FFQ9gfkutfYRWePYmM1zy8q+ODg050djCnksrtXZjo2GZZJie43W1defESsr3G5uroT3yJ5YGkEv9mULRlSm98af/8ivHVfZccKE0b9nacONtV4Sis/NidGjqycdfGh2eXuxxmOG5XiJBMCoASQUtZ7q8rq70vOkB0Aw7ZFy2qSasTkA7s1bDgJAgY3oqE/h5MqxBwE8+/mJy+poNG6sXj7Dj6LKKwa03FHS19+dUIUG+r5mBFbed3N43MurnbIxDYWPTdY1w28HeRSQljDiKt+3fN7zv5dPzvGil44XRD3x4210fMGzVA9Zsr+oe27Lj6cPnByYtK4vvwA/GRxMAQViw15w5PZKaziwuoAK1srJwTW2JkT40u2BjprMEIBoLSUOoJflnKWhocOLx7z1XWCAW277n8Z9+6cNbb2js6xrKqWKa8tC+jh8+/B+2bezc3q41G8bCMAaKqyrDdWvjPLGfkMc5LKEmvmHcqf/3nz7vpBf2GkR09buartlaYE89gcRpwKdwgxFujsVDS6/naM1O2pllWUbajx4PlBKLJjkz19RXxosLKNOzKElKYB/araqrMW1j6ZyaYUdrnkwssKYViotl4/qVdshMTjs55YWgof7xV3efvukDm0IhmRO4+27Qsrm5IAr0nM7rc5c8Cjc9v73/4Cvt845QKx2Nh7e9Z0NVvBvJDmgH2keQEEKYllQ6d3iDQE2OpyBsDlVNThsdbaOLsnGzKFtZGI7a8EezZrj2OHFwy9XRG25pyTheJu35fi7vQpBc9FE6qKhZtaK8WAhaf3mtFwR+wACUZs/TTsYPhY0HP3f373/6FtOUmYyXSS98XM+r21APIpaRuV17FpZYDdkdJ3uS05mF+UxkWVYkZhslq5Csx9QJkIDOhCNW9doK86W2rNoEpXRna/ckPlbUsOX8qYnz59NLF/jhwfF0MsOV91DP/4FKzVWWlDgci9d/+Zv3bLqu6Xe/3Nd1uisnpMxB+Ur7znu3Vq5O6PNP/OHn7jzb3rv/hSOZDABYFiprKu/5+G23frDZDhmXX7OOmRfrkRjtt20TRpzWfA6dX0OQyNmyEjNz619Qqm32ReWDI+L2iXEnx/zKysJlK8Lo/l8YfwlgQOvKT2Ridw0OpIIgJyDmcEjU1heDAXBP93Qms8RsgOqagqhxAicfyhoe1gDr4m1izechw77PveemPS//uZeUVLYiXFxsoecRjO7i2gep9EPZ84AB5jP/yHa5qP7UsieLqdNo+yKYZxlgzdFG2vCtJdSYxVy8GXZJHhFugib2w5+Y/VfYXLQZ0ar87QHIDCNwEKmAzE3WzWLiBE2fyJNeYA8iyqEqjtZRuGxZ+QCcUZo8Am8EJKA9hKp0bMP8S/JGKd2JIAEYCJWzjOUTocmfQJBY1Ppy1HAALH86SeaiYWGwdyG93xjyQrkF5PHEywiRsxbBau6IYh7GrDvjC5z2UtbwzFGz1NcYb+JwivIc1L01IAG8eeEklz0XfPOHdpduSiyLS9Qsi0vULAsDAAgIXeJoHrO3eAwAX/tRy0hn4o0qvIOwor7lbx+GAeDgS0eOHDdMc/k1+50E35dXXnYEc+s0m6ayrUtzagZqJgK6RMeyWHIMpqEUGGQa7AcEQEotiAKFmd2ZENqQFChmTVIyg5QiAKbBWrPSQko9f6ARBDSzFbPMhUhUKShNhuT5HBgz/ICkYCIoBRJMgNICgCGXvZjBjHxaCSn1jFYzTSjFM6IILCXPHCsqRQwCIIWWSw688lMTjYrKcj8SUj199poqVynRM2Alk3pNla6t9G2bz/Wb7WdF+UpZudJJOyKdEaXFAYC+QSsS5pJCb3hM9g0CQChEa2uCWFQB6OwJpdKaGUJgTZUuKQoGh62hERaCiFBShKoKdyphpB1RVhw4Lk2lzKpVDgGpDJ3pzr8Fi0a4oTYoLVbTSdHeZY2M0bo6XRD1xiYMIbisxBsaMc+PUEmJrF3tlBTrZEqeaLemp7VtU+PaoHJVICTaOq3eAeRlJ5eauir/Dx9MVJUFX/9u+Zf+ZMo18IMfFU8l+DOfnC4pVBHJKRJff7jksg2ZD39o6vX9kaEx684PTELhW4+ubFmXueV9yVdeiH7vxwVSIhoRD9yVvOqaFALxV/8Qm+x0paBohO++I3PzjcmfPVG06+XQ5BS7nti4Xv/5Zyb3HwkP95s335xsa7Ne3Bv/iz+b0AFeezX88A9zqWFGLKo+cpfz/pszymcKc2+39cWvFn349tTVWzIvvhBPu+L37px86un4jl3hv/rjqcbL0ukRGY/zb18q+MXT0du2Je+4I6nTVF6mOvrsf34k3tOXh51cXxOJqNpKv6YiCIWoslw1rPPKSoLmRnXD1U7vgN3aaa9f7951W3JlmVu/1i+IoaSIG9YEI2Oy4yzKSvwNdcE970s++k+jP/z66P13JU912rEQNa3xbYtcV2QcEoJWl6qmiuBT90098uXRz35sOhpBQRRNa4KqVSoaUdXVflWFf6IVY+dlfYMfi+ggoFRaBEF2WtfGdVszq6v8A8diAvLWm9Lr6g0QNzX5VeVBWTE3rQmiYVFbzdvela4p0b/eVRyLqxuuT26+zH33u9zmOv93LxZ7Hl29Nd201vf9PD43306SSWsCoDQEQATLgikxNSV9VyuNorhKOZIBNePLNU53hkfGiBlscSIpDp20CGjtMCYSpuOImcTrlS1GLOon01Y6ZSKgE6fN1avUJz6VGBk3UpkwNMDkB6Q0AEwmMDEmAZCghjqsKA2GR2X/eZq5BMoAgUyTA4VMBiqAYcB1tevO0ceAglLCMiENVh71D1meR6aloxFl2QxFA0NW2hEk2bJ03i9ZvrkVqnKVMo08YpSiGemKsfPV0JO/iR9pjXb2GBlntjABDz/U/+3/OXDj1sRMyddPFiaSMhTWG9ddKLNhmeKD73X/9fsD990zbRoqqw8BlUT4Mx+d2NiS2fWy3dXj11Yvm8eQEgUFsxSwpc0CTWKRrHyOeLn8AyvFrpdz7wk/fyb+8gG7f8jeuimJmUO7JYSHQrj7g+n//umxHz1WvGtPdLlvvRYVuEGATFo47uzwMKOwQIdDSyoEQFpg8YRiWBakxY7GrhfDLx+I7jkgHXf+yIz9ADkHZMNj4m++usIwcPpsaHRcPPdsuLOLhWDDEy0b/L2HeGSMzexEbS41rit8grQg4LSeMbdWBkUFWhoEARAfOSF3T0W15iuaJRGHQyrjAkCgiJkcVxBxLMqTKaEdEXiYSJiuK2DwyjLPNjlQlEoLrFAwGYTf7AofaTVeOxqrWAmlIST1Dprjk6IgpsMhmkhIIsQiqqBAMeC6tPjiw7VXc9UqJTQVF+mrmjObmvGzp4umEpKIpVBj40EiLQrjgWlICAjJo2P8+hFTSrZMv/ucFQR2USGKC7UZ0puudtbsDg+PWjm5rlxqunqtffuikeuTn7gvEbK4p9tcvUoNjRt9I2IyKQGEQ1ppPnQ8dKo1VFfjVQbUdsZq6zC1xmtHQ9e1ZS5vdCvK/ePtVusZc2Q0OHzEjBV5971/zPPp+GH7wFG7uCzdNyESGbn9RTsIbBLIOHrfkfCKUmfb5iAxKU2BFaV4Zmds67WZ2iovXhicareOnTKcOVdCRJblTGYokRQgKi5kQYhF9DO7Yk3Nfl11EIvq86OiuNA1DGtgVIQJtg3L0pZJAEnJtsVEorvPSBGeeqrgaKu1OPKabYWZH3jP371+8PzMRkFrLi3hDfVezWo1PE4jY4brkePKtdVe/7Dd2UMqABGEQG2VXt/gmAafPWe1dRquR4ZBLY3u+novUNTRY50+Y6XTumIVb2hwq8r1wLDo6TO7+4z6Naqq3O8eCHWfW9CjroZbGjPRsD43YKQydLrT9j1savHqaz3Po7O9ZlunmXEWjs6jEb1xnSclunvNiYQBQClozWuq9IZ6x7J4cMgYGTeSGXNdbUYKfu1oOJXKiu6kpJYmpyCK053W4JAw56hxPb15c/n/3f0VYuZ/fuipR7/123B4dq5qzcyQkpRirYWUGqBAZcevQOBDSiYirWcjNwCeTzPRs9ZMggRBaQZDSgoUg4Vh8Gw0bPB8lDtz0WBGhFIggZmLTr5PUuqcJuarKAUGBPF8VxdXCRQIkBJBQJwdjs9jpoNiUfgOwMn4n/rz27/41XuJmTvbz99/898n07z0jtg7DYHiWISe2PXl+qYKYmat9Z7nj/3lJ78/MekvvXf5zgErVVRkfOmfPnb3A+8yDDnz6wDQWh9/veux7z43NZF6QxH/XyIWDze21Nz+oc219auksfDDCZeQB/8P70wNoKFu+YoAAAAASUVORK5CYII=');
/*!40000 ALTER TABLE `o_credit_card` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_daily_counter`
--

DROP TABLE IF EXISTS `o_daily_counter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_daily_counter` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_cash_session_id` int(11) NOT NULL,
  `f_department` char(1) NOT NULL,
  `f_counter` int(11) DEFAULT 0,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `idx_date_dept` (`f_cash_session_id`,`f_department`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_daily_counter`
--

LOCK TABLES `o_daily_counter` WRITE;
/*!40000 ALTER TABLE `o_daily_counter` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_daily_counter` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_dish_remove_reason`
--

DROP TABLE IF EXISTS `o_dish_remove_reason`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_dish_remove_reason` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_dish_remove_reason`
--

LOCK TABLES `o_dish_remove_reason` WRITE;
/*!40000 ALTER TABLE `o_dish_remove_reason` DISABLE KEYS */;
INSERT INTO `o_dish_remove_reason` (`f_id`, `f_name`) VALUES (1,'Ուշացում'),
(2,'Մազ'),
(3,'Հաճախորդը հրաժարվեց');
/*!40000 ALTER TABLE `o_dish_remove_reason` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_draft_sale`
--

DROP TABLE IF EXISTS `o_draft_sale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_draft_sale` (
  `f_id` char(36) NOT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_saletype` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_staff` int(11) DEFAULT NULL,
  `f_amount` float DEFAULT NULL,
  `f_comment` text DEFAULT NULL,
  `f_payment` int(11) DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_debt` int(11) DEFAULT NULL,
  `f_discount` decimal(3,3) DEFAULT NULL,
  `f_datefor` date DEFAULT NULL,
  `f_cashier` int(11) DEFAULT NULL,
  `f_flag` int(11) DEFAULT NULL,
  `f_hall` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_draft_sale`
--

LOCK TABLES `o_draft_sale` WRITE;
/*!40000 ALTER TABLE `o_draft_sale` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_draft_sale` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_draft_sale_body`
--

DROP TABLE IF EXISTS `o_draft_sale_body`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_draft_sale_body` (
  `f_id` char(36) NOT NULL,
  `f_header` char(36) DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_dateappend` date DEFAULT NULL,
  `f_timeappend` time DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_back` float DEFAULT NULL,
  `f_price` float DEFAULT NULL,
  `f_dateremoved` date DEFAULT NULL,
  `f_timeremoved` time DEFAULT NULL,
  `f_userappend` int(11) DEFAULT NULL,
  `f_userremove` int(11) DEFAULT NULL,
  `f_discount` decimal(5,2) DEFAULT NULL,
  `f_special_price` int(11) DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `f_emarks` varchar(64) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_state_emarks` (`f_state`,`f_emarks`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_draft_sale_body`
--

LOCK TABLES `o_draft_sale_body` WRITE;
/*!40000 ALTER TABLE `o_draft_sale_body` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_draft_sale_body` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_draft_sale_state`
--

DROP TABLE IF EXISTS `o_draft_sale_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_draft_sale_state` (
  `f_id` tinyint(4) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_draft_sale_state`
--

LOCK TABLES `o_draft_sale_state` WRITE;
/*!40000 ALTER TABLE `o_draft_sale_state` DISABLE KEYS */;
INSERT INTO `o_draft_sale_state` (`f_id`, `f_name`) VALUES (1,'Ընդունված'),
(2,'Առաքման ենթակա'),
(3,'Կատարված'),
(4,'Չեղարկված'),
(5,'Հետ վերադարձ'),
(6,'Գրանցված հետվերադարձ');
/*!40000 ALTER TABLE `o_draft_sale_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_draft_sound`
--

DROP TABLE IF EXISTS `o_draft_sound`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_draft_sound` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_header` char(36) DEFAULT NULL,
  `f_timeconfirmed` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_draft_sound`
--

LOCK TABLES `o_draft_sound` WRITE;
/*!40000 ALTER TABLE `o_draft_sound` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_draft_sound` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_flags`
--

DROP TABLE IF EXISTS `o_flags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_flags` (
  `f_id` int(11) NOT NULL DEFAULT 0,
  `f_name` tinytext DEFAULT NULL,
  `f_enabled` int(11) DEFAULT NULL,
  `f_field` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_flags`
--

LOCK TABLES `o_flags` WRITE;
/*!40000 ALTER TABLE `o_flags` DISABLE KEYS */;
INSERT INTO `o_flags` (`f_id`, `f_name`, `f_enabled`, `f_field`) VALUES (1,'Առաքում',1,'f_1'),
(2,'Փոխված',1,'f_2'),
(3,'MyPay',1,'f_3'),
(4,'Տպել ՀՎՀՀ',1,'f_4'),
(5,'Կարճ պարտք',1,'f_5');
/*!40000 ALTER TABLE `o_flags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_goods`
--

DROP TABLE IF EXISTS `o_goods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_goods` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_header` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_type` int(11) DEFAULT NULL,
  `f_parent` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_body` char(36) DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float DEFAULT NULL,
  `f_price` float(12,2) DEFAULT NULL,
  `f_total` decimal(14,2) DEFAULT NULL,
  `f_tax` int(11) DEFAULT NULL,
  `f_sign` int(11) DEFAULT NULL,
  `f_taxdept` int(11) DEFAULT NULL,
  `f_adgcode` tinytext CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `f_storerec` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_discountfactor` float DEFAULT NULL,
  `f_discountmode` int(11) DEFAULT NULL,
  `f_return` int(11) DEFAULT NULL,
  `f_returnfrom` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_discountAmount` decimal(14,3) DEFAULT NULL,
  `f_isservice` int(11) DEFAULT NULL,
  `f_amountAccumulate` decimal(14,2) DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_emarks` varchar(255) DEFAULT NULL,
  `f_returnedqty` float DEFAULT 0,
  `f_guest` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_o_goods_emarks` (`f_emarks`),
  KEY `fk_cgoods_id_idx` (`f_goods`),
  KEY `fk_oheader_id` (`f_header`),
  KEY `fk_ogoods_return_reason` (`f_return`),
  KEY `fk_ogoods_return` (`f_returnfrom`),
  CONSTRAINT `fk_cgoods_id` FOREIGN KEY (`f_goods`) REFERENCES `c_goods` (`f_id`),
  CONSTRAINT `fk_ogoods_return` FOREIGN KEY (`f_returnfrom`) REFERENCES `o_goods` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_ogoods_return_reason` FOREIGN KEY (`f_return`) REFERENCES `o_goods_return_reason` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_oheader_id` FOREIGN KEY (`f_header`) REFERENCES `o_header` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_goods`
--

LOCK TABLES `o_goods` WRITE;
/*!40000 ALTER TABLE `o_goods` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_goods` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER o_goods_trigger_bi 
BEFORE INSERT ON o_goods
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER o_goods_trigger_bu 
BEFORE UPDATE ON o_goods
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `o_goods_loading`
--

DROP TABLE IF EXISTS `o_goods_loading`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_goods_loading` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_removed` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_store` int(11) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` float(12,2) DEFAULT NULL,
  `f_emarks` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_goods_loading`
--

LOCK TABLES `o_goods_loading` WRITE;
/*!40000 ALTER TABLE `o_goods_loading` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_goods_loading` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_goods_process`
--

DROP TABLE IF EXISTS `o_goods_process`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_goods_process` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_header` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_status` int(11) DEFAULT NULL,
  `f_daily_number` char(8) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`),
  KEY `idx_goods_process_status` (`f_status`),
  KEY `idx_goods_process_header` (`f_header`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_goods_process`
--

LOCK TABLES `o_goods_process` WRITE;
/*!40000 ALTER TABLE `o_goods_process` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_goods_process` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_goods_return_reason`
--

DROP TABLE IF EXISTS `o_goods_return_reason`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_goods_return_reason` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_goods_return_reason`
--

LOCK TABLES `o_goods_return_reason` WRITE;
/*!40000 ALTER TABLE `o_goods_return_reason` DISABLE KEYS */;
INSERT INTO `o_goods_return_reason` (`f_id`, `f_name`) VALUES (0,'-'),
(1,'Հետվերադարձ'),
(2,'Փոխանակում');
/*!40000 ALTER TABLE `o_goods_return_reason` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_goods_serial`
--

DROP TABLE IF EXISTS `o_goods_serial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_goods_serial` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_header` char(36) NOT NULL,
  `f_row` char(36) NOT NULL,
  `f_goods` int(11) NOT NULL,
  `f_serial` varchar(128) NOT NULL,
  `f_date` date DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_returned` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`),
  KEY `idx_goods_serial_header` (`f_header`),
  KEY `idx_goods_serial_row` (`f_row`),
  KEY `idx_goods_serial_serial` (`f_serial`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_goods_serial`
--

LOCK TABLES `o_goods_serial` WRITE;
/*!40000 ALTER TABLE `o_goods_serial` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_goods_serial` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_goods_type`
--

DROP TABLE IF EXISTS `o_goods_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_goods_type` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_goods_type`
--

LOCK TABLES `o_goods_type` WRITE;
/*!40000 ALTER TABLE `o_goods_type` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_goods_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_header`
--

DROP TABLE IF EXISTS `o_header`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_header` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_hallid` int(11) DEFAULT NULL,
  `f_prefix` varchar(16) DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_cash_session_id` int(11) DEFAULT NULL,
  `f_hall` int(11) DEFAULT NULL,
  `f_table` int(11) DEFAULT NULL,
  `f_dateopen` date DEFAULT NULL,
  `f_dateclose` date DEFAULT NULL,
  `f_datecash` date DEFAULT NULL,
  `f_timeopen` time DEFAULT NULL,
  `f_timeclose` time DEFAULT NULL,
  `f_cashier` int(11) DEFAULT NULL,
  `f_staff` int(11) DEFAULT 0,
  `f_comment` varchar(512) DEFAULT NULL,
  `f_print` int(11) DEFAULT 0,
  `f_amounttotal` float(10,2) DEFAULT NULL,
  `f_amountcash` float(10,2) DEFAULT NULL,
  `f_amountcard` float(10,2) DEFAULT NULL,
  `f_amountprepaid` float DEFAULT NULL,
  `f_amountbank` float DEFAULT NULL,
  `f_amountcredit` float DEFAULT NULL,
  `f_amountidram` float(10,2) DEFAULT NULL,
  `f_amountpayx` float DEFAULT NULL,
  `f_telcell` decimal(14,2) DEFAULT NULL,
  `f_amounttelcell` float DEFAULT NULL,
  `f_amountdebt` float DEFAULT NULL,
  `f_amountother` float DEFAULT NULL,
  `f_amountservice` float(10,2) DEFAULT NULL,
  `f_amountdiscount` float(10,2) DEFAULT NULL,
  `f_servicefactor` float DEFAULT 0,
  `f_discountfactor` float DEFAULT 0,
  `f_creditCardId` int(11) DEFAULT NULL,
  `f_otherid` int(11) DEFAULT NULL,
  `f_shift` int(11) DEFAULT NULL,
  `f_source` int(11) DEFAULT NULL,
  `f_saletype` int(11) DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_currentstaff` int(11) DEFAULT NULL,
  `f_guests` tinyint(4) DEFAULT 0,
  `f_precheck` tinyint(4) DEFAULT 0,
  `f_cash` float(10,2) DEFAULT NULL,
  `f_change` float(10,2) DEFAULT NULL,
  `f_hotel` decimal(14,2) DEFAULT NULL,
  `f_currency` int(11) DEFAULT NULL,
  `f_taxpayertin` tinytext DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_working_session` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  `f_public_token` char(48) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_o_header_public_token` (`f_public_token`),
  KEY `idx_oheader_date` (`f_datecash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_header`
--

LOCK TABLES `o_header` WRITE;
/*!40000 ALTER TABLE `o_header` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_header` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER o_header_trigger_bi 
BEFORE INSERT ON o_header
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER o_header_trigger_bu 
BEFORE UPDATE ON o_header
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `o_header_flags`
--

DROP TABLE IF EXISTS `o_header_flags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_header_flags` (
  `f_id` char(36) NOT NULL,
  `f_1` int(11) DEFAULT NULL,
  `f_2` int(11) DEFAULT NULL,
  `f_3` int(11) DEFAULT NULL,
  `f_4` int(11) DEFAULT NULL,
  `f_5` int(11) DEFAULT NULL,
  `f_store_check` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_header_flags`
--

LOCK TABLES `o_header_flags` WRITE;
/*!40000 ALTER TABLE `o_header_flags` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_header_flags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_header_hotel`
--

DROP TABLE IF EXISTS `o_header_hotel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_header_hotel` (
  `f_id` char(36) NOT NULL,
  `f_guestcount` tinyint(4) DEFAULT NULL,
  `f_guest` int(11) DEFAULT NULL,
  `f_checkin` date DEFAULT NULL,
  `f_checkout` date DEFAULT NULL,
  `f_roomrate` float DEFAULT NULL,
  `f_mealplan` int(11) DEFAULT NULL,
  `f_nights` int(11) DEFAULT NULL,
  `f_remarks` text DEFAULT NULL,
  `f_vatmode` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_header_hotel`
--

LOCK TABLES `o_header_hotel` WRITE;
/*!40000 ALTER TABLE `o_header_hotel` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_header_hotel` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_header_hotel_date`
--

DROP TABLE IF EXISTS `o_header_hotel_date`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_header_hotel_date` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_header` char(36) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_1` tinyint(4) DEFAULT NULL,
  `f_2` tinyint(4) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_header_hotel_date`
--

LOCK TABLES `o_header_hotel_date` WRITE;
/*!40000 ALTER TABLE `o_header_hotel_date` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_header_hotel_date` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_header_options`
--

DROP TABLE IF EXISTS `o_header_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_header_options` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_guests` tinyint(4) DEFAULT NULL,
  `f_splitted` tinyint(4) DEFAULT NULL,
  `f_car` int(11) DEFAULT NULL,
  `f_deliveryman` int(11) DEFAULT NULL,
  `f_currency` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_header_options`
--

LOCK TABLES `o_header_options` WRITE;
/*!40000 ALTER TABLE `o_header_options` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_header_options` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_header_progress`
--

DROP TABLE IF EXISTS `o_header_progress`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_header_progress` (
  `f_id` char(36) NOT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_table` int(11) DEFAULT NULL,
  `f_startwash` timestamp NULL DEFAULT NULL,
  `f_washtime` int(11) DEFAULT NULL,
  `f_startdry` timestamp NULL DEFAULT NULL,
  `f_drytime` int(11) DEFAULT NULL,
  `f_parking` timestamp NULL DEFAULT NULL,
  `f_freeparking` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_header_progress`
--

LOCK TABLES `o_header_progress` WRITE;
/*!40000 ALTER TABLE `o_header_progress` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_header_progress` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_meal_plan`
--

DROP TABLE IF EXISTS `o_meal_plan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_meal_plan` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_meal_plan`
--

LOCK TABLES `o_meal_plan` WRITE;
/*!40000 ALTER TABLE `o_meal_plan` DISABLE KEYS */;
INSERT INTO `o_meal_plan` (`f_id`, `f_name`) VALUES (1,'B/O'),
(2,'B/B'),
(3,'H/B'),
(4,'F/B');
/*!40000 ALTER TABLE `o_meal_plan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_package`
--

DROP TABLE IF EXISTS `o_package`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_package` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_header` char(36) DEFAULT NULL,
  `f_package` int(11) DEFAULT NULL,
  `f_qty` decimal(14,2) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_package`
--

LOCK TABLES `o_package` WRITE;
/*!40000 ALTER TABLE `o_package` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_package` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_pay_cl`
--

DROP TABLE IF EXISTS `o_pay_cl`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_pay_cl` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL,
  `f_code` varchar(16) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL,
  `f_name` tinytext CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_pay_cl`
--

LOCK TABLES `o_pay_cl` WRITE;
/*!40000 ALTER TABLE `o_pay_cl` DISABLE KEYS */;
INSERT INTO `o_pay_cl` (`f_id`, `f_code`, `f_name`) VALUES ('347512f8-f49c-4a7b-841d-22f75ca79118',NULL,NULL),
('44adef8a-1aad-4293-9356-4739d56ac732',NULL,NULL),
('5f57735f-8695-4a46-ba8a-8fba00e59899',NULL,NULL),
('5ff1c5ec-d399-4145-b79c-97b77e19bd45',NULL,NULL),
('638fae87-bb3a-4549-9334-37365a5ace45',NULL,NULL),
('6b2e6fbc-0968-4f87-99cb-1a82c4195268',NULL,NULL),
('708808ef-a3f0-4c5f-9f96-3c466c3c68e1',NULL,NULL),
('b8c02d59-8bdc-44b1-9dd8-1d6d5d2a49ab',NULL,NULL),
('c395f2a8-25ac-428d-bc6b-05576650e141',NULL,NULL),
('ce08c56d-975b-4758-af20-0eeb2024d427',NULL,NULL),
('deba5a37-444c-11f0-973f-8a884be02f31',NULL,NULL),
('e96b5306-8b88-45a7-8536-28184eaa57de',NULL,NULL);
/*!40000 ALTER TABLE `o_pay_cl` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_pay_other`
--

DROP TABLE IF EXISTS `o_pay_other`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_pay_other` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_pay_other`
--

LOCK TABLES `o_pay_other` WRITE;
/*!40000 ALTER TABLE `o_pay_other` DISABLE KEYS */;
INSERT INTO `o_pay_other` (`f_id`, `f_name`) VALUES (1,'Կցել սենյակին'),
(2,'Հյուրասիրություն'),
(3,'Գործընկերոչ պարտք'),
(4,'Նախաճաշ'),
(5,'Պարտք '),
(6,'IDRAM'),
(7,'TellCell');
/*!40000 ALTER TABLE `o_pay_other` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_pay_room`
--

DROP TABLE IF EXISTS `o_pay_room`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_pay_room` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL,
  `f_res` varchar(16) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL,
  `f_inv` varchar(16) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL,
  `f_room` varchar(16) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL,
  `f_guest` varchar(128) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_pay_room`
--

LOCK TABLES `o_pay_room` WRITE;
/*!40000 ALTER TABLE `o_pay_room` DISABLE KEYS */;
INSERT INTO `o_pay_room` (`f_id`, `f_res`, `f_inv`, `f_room`, `f_guest`) VALUES ('347512f8-f49c-4a7b-841d-22f75ca79118',NULL,NULL,NULL,NULL),
('44adef8a-1aad-4293-9356-4739d56ac732',NULL,NULL,NULL,NULL),
('5f57735f-8695-4a46-ba8a-8fba00e59899',NULL,NULL,NULL,NULL),
('5ff1c5ec-d399-4145-b79c-97b77e19bd45',NULL,NULL,NULL,NULL),
('638fae87-bb3a-4549-9334-37365a5ace45',NULL,NULL,NULL,NULL),
('6b2e6fbc-0968-4f87-99cb-1a82c4195268',NULL,NULL,NULL,NULL),
('708808ef-a3f0-4c5f-9f96-3c466c3c68e1',NULL,NULL,NULL,NULL),
('b8c02d59-8bdc-44b1-9dd8-1d6d5d2a49ab',NULL,NULL,NULL,NULL),
('c395f2a8-25ac-428d-bc6b-05576650e141',NULL,NULL,NULL,NULL),
('ce08c56d-975b-4758-af20-0eeb2024d427',NULL,NULL,NULL,NULL),
('deba5a37-444c-11f0-973f-8a884be02f31',NULL,NULL,NULL,NULL),
('e96b5306-8b88-45a7-8536-28184eaa57de',NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `o_pay_room` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_payment`
--

DROP TABLE IF EXISTS `o_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_payment` (
  `f_id` char(36) NOT NULL,
  `f_cash` float DEFAULT NULL,
  `f_card` float DEFAULT NULL,
  `f_prepaid` float DEFAULT NULL,
  `f_change` decimal(14,2) DEFAULT 0.00,
  `f_idram` decimal(14,2) DEFAULT 0.00,
  `f_tellcell` decimal(14,2) DEFAULT 0.00,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_payment`
--

LOCK TABLES `o_payment` WRITE;
/*!40000 ALTER TABLE `o_payment` DISABLE KEYS */;
INSERT INTO `o_payment` (`f_id`, `f_cash`, `f_card`, `f_prepaid`, `f_change`, `f_idram`, `f_tellcell`) VALUES ('5f57735f-8695-4a46-ba8a-8fba00e59899',NULL,NULL,NULL,0.00,0.00,0.00),
('638fae87-bb3a-4549-9334-37365a5ace45',NULL,NULL,NULL,0.00,0.00,0.00),
('6b2e6fbc-0968-4f87-99cb-1a82c4195268',NULL,NULL,NULL,0.00,0.00,0.00),
('708808ef-a3f0-4c5f-9f96-3c466c3c68e1',NULL,NULL,NULL,0.00,0.00,0.00),
('b8c02d59-8bdc-44b1-9dd8-1d6d5d2a49ab',NULL,NULL,NULL,0.00,0.00,0.00),
('c395f2a8-25ac-428d-bc6b-05576650e141',NULL,NULL,NULL,0.00,0.00,0.00);
/*!40000 ALTER TABLE `o_payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_preorder`
--

DROP TABLE IF EXISTS `o_preorder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_preorder` (
  `f_id` char(36) DEFAULT NULL,
  `f_datefor` date DEFAULT NULL,
  `f_timefor` time DEFAULT NULL,
  `f_guests` tinyint(4) DEFAULT NULL,
  `f_prepaidcash` decimal(14,2) DEFAULT NULL,
  `f_prepaidcard` decimal(14,2) DEFAULT NULL,
  `f_prepaidpayx` decimal(14,2) DEFAULT NULL,
  `f_fiscal` int(11) DEFAULT 0,
  `f_guestname` tinytext DEFAULT NULL,
  `f_cityledger` int(11) DEFAULT NULL,
  `f_fortable` int(11) DEFAULT NULL,
  `f_guest` int(11) DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  `f_feedback` tinytext DEFAULT NULL,
  `f_checkindate` date DEFAULT NULL,
  `f_checkoutdate` date DEFAULT NULL,
  `f_phone` tinytext DEFAULT NULL,
  `f_email` tinytext DEFAULT NULL,
  `f_passport` tinytext DEFAULT NULL,
  `f_address` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_address`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_preorder`
--

LOCK TABLES `o_preorder` WRITE;
/*!40000 ALTER TABLE `o_preorder` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_preorder` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_prepaid`
--

DROP TABLE IF EXISTS `o_prepaid`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_prepaid` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_header` char(36) DEFAULT NULL,
  `f_method` int(11) DEFAULT NULL,
  `f_amount` float DEFAULT NULL,
  `f_fiscal` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_prepaid`
--

LOCK TABLES `o_prepaid` WRITE;
/*!40000 ALTER TABLE `o_prepaid` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_prepaid` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_qr`
--

DROP TABLE IF EXISTS `o_qr`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_qr` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_header` char(36) DEFAULT NULL,
  `f_qr` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_qr`
--

LOCK TABLES `o_qr` WRITE;
/*!40000 ALTER TABLE `o_qr` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_qr` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_route`
--

DROP TABLE IF EXISTS `o_route`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_route` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_driver` int(11) DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_1` int(11) DEFAULT NULL,
  `f_2` int(11) DEFAULT NULL,
  `f_3` int(11) DEFAULT NULL,
  `f_4` int(11) DEFAULT NULL,
  `f_5` int(11) DEFAULT NULL,
  `f_6` int(11) DEFAULT NULL,
  `f_7` int(11) DEFAULT NULL,
  `f_q` int(11) DEFAULT NULL,
  `f_round` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_route`
--

LOCK TABLES `o_route` WRITE;
/*!40000 ALTER TABLE `o_route` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_route` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_route_drivers`
--

DROP TABLE IF EXISTS `o_route_drivers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_route_drivers` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_user` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_route_drivers`
--

LOCK TABLES `o_route_drivers` WRITE;
/*!40000 ALTER TABLE `o_route_drivers` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_route_drivers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_route_exec`
--

DROP TABLE IF EXISTS `o_route_exec`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_route_exec` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_partner` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_action` int(11) DEFAULT NULL,
  `f_driver` int(11) DEFAULT NULL,
  `f_action_comment` text DEFAULT NULL,
  `f_action_datetime` timestamp NULL DEFAULT NULL,
  `f_saleuuid` char(36) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_route_exec`
--

LOCK TABLES `o_route_exec` WRITE;
/*!40000 ALTER TABLE `o_route_exec` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_route_exec` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_route_round`
--

DROP TABLE IF EXISTS `o_route_round`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_route_round` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_rounds` tinyint(4) DEFAULT NULL,
  `f_started` date DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_route_round`
--

LOCK TABLES `o_route_round` WRITE;
/*!40000 ALTER TABLE `o_route_round` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_route_round` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_sale_type`
--

DROP TABLE IF EXISTS `o_sale_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_sale_type` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_sale_type`
--

LOCK TABLES `o_sale_type` WRITE;
/*!40000 ALTER TABLE `o_sale_type` DISABLE KEYS */;
INSERT INTO `o_sale_type` (`f_id`, `f_name`) VALUES (1,'Մանրածախ'),
(2,'Մեծածախ');
/*!40000 ALTER TABLE `o_sale_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_service_values`
--

DROP TABLE IF EXISTS `o_service_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_service_values` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_value` float(5,3) DEFAULT NULL,
  `f_comment` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_service_values`
--

LOCK TABLES `o_service_values` WRITE;
/*!40000 ALTER TABLE `o_service_values` DISABLE KEYS */;
INSERT INTO `o_service_values` (`f_id`, `f_value`, `f_comment`) VALUES (1,0.000,'-'),
(2,0.050,'Սպասարկում'),
(3,0.200,'VIP սպասարկում'),
(4,1.000,'Շտապ'),
(5,-0.300,'Հարթուկr');
/*!40000 ALTER TABLE `o_service_values` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_state`
--

DROP TABLE IF EXISTS `o_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_state` (
  `f_id` int(11) NOT NULL,
  `f_name` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_state`
--

LOCK TABLES `o_state` WRITE;
/*!40000 ALTER TABLE `o_state` DISABLE KEYS */;
INSERT INTO `o_state` (`f_id`, `f_name`) VALUES (0,'Անհայտ'),
(1,'Բաց'),
(2,'Փակ'),
(3,'Չեղարկված'),
(4,'Դատարկ'),
(5,'Նախնական ամրագրում'),
(6,'Բանկետ ամրագրում'),
(7,'Տեղափոխված');
/*!40000 ALTER TABLE `o_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_tax`
--

DROP TABLE IF EXISTS `o_tax`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_tax` (
  `f_id` char(36) NOT NULL,
  `f_dept` varchar(16) DEFAULT NULL,
  `f_firmname` varchar(128) DEFAULT NULL,
  `f_address` varchar(1024) DEFAULT NULL,
  `f_devnum` varchar(64) DEFAULT NULL,
  `f_serial` varchar(64) DEFAULT NULL,
  `f_fiscal` varchar(64) DEFAULT NULL,
  `f_receiptnumber` varchar(64) DEFAULT NULL,
  `f_hvhh` varchar(64) DEFAULT NULL,
  `f_fiscalmode` varchar(32) DEFAULT NULL,
  `f_time` varchar(45) DEFAULT NULL,
  `f_json` longtext DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_tax`
--

LOCK TABLES `o_tax` WRITE;
/*!40000 ALTER TABLE `o_tax` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_tax` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER o_tax_trigger_bi 
BEFORE INSERT ON o_tax
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER o_tax_trigger_bu 
BEFORE UPDATE ON o_tax
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `o_tax_debug`
--

DROP TABLE IF EXISTS `o_tax_debug`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_tax_debug` (
  `f_id` char(36) NOT NULL,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_mark` tinytext DEFAULT NULL,
  `f_message` tinytext DEFAULT NULL,
  `f_elapsed` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_tax_debug`
--

LOCK TABLES `o_tax_debug` WRITE;
/*!40000 ALTER TABLE `o_tax_debug` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_tax_debug` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_tax_log`
--

DROP TABLE IF EXISTS `o_tax_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_tax_log` (
  `f_id` char(36) NOT NULL,
  `f_order` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_time` time DEFAULT NULL,
  `f_elapsed` int(11) DEFAULT NULL,
  `f_in` longtext DEFAULT NULL,
  `f_out` longtext DEFAULT NULL,
  `f_err` text DEFAULT NULL,
  `f_result` int(11) DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_machine` int(11) DEFAULT NULL,
  `f_fiscal_machine_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_tax_log`
--

LOCK TABLES `o_tax_log` WRITE;
/*!40000 ALTER TABLE `o_tax_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_tax_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_vat_mode`
--

DROP TABLE IF EXISTS `o_vat_mode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_vat_mode` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_vat_mode`
--

LOCK TABLES `o_vat_mode` WRITE;
/*!40000 ALTER TABLE `o_vat_mode` DISABLE KEYS */;
INSERT INTO `o_vat_mode` (`f_id`, `f_name`) VALUES (1,'VAT included'),
(2,'No VAT'),
(3,'VAT not included');
/*!40000 ALTER TABLE `o_vat_mode` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `o_waiterserver_debug`
--

DROP TABLE IF EXISTS `o_waiterserver_debug`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `o_waiterserver_debug` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_json` mediumtext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `o_waiterserver_debug`
--

LOCK TABLES `o_waiterserver_debug` WRITE;
/*!40000 ALTER TABLE `o_waiterserver_debug` DISABLE KEYS */;
/*!40000 ALTER TABLE `o_waiterserver_debug` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `op_body`
--

DROP TABLE IF EXISTS `op_body`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `op_body` (
  `f_id` binary(16) NOT NULL,
  `f_header` binary(16) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` decimal(14,4) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fx_op_body_header_idx` (`f_header`),
  CONSTRAINT `fx_op_body_header` FOREIGN KEY (`f_header`) REFERENCES `op_header` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `op_body`
--

LOCK TABLES `op_body` WRITE;
/*!40000 ALTER TABLE `op_body` DISABLE KEYS */;
/*!40000 ALTER TABLE `op_body` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `op_header`
--

DROP TABLE IF EXISTS `op_header`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `op_header` (
  `f_id` binary(16) NOT NULL,
  `f_datecreate` date DEFAULT NULL,
  `f_timecreate` time DEFAULT NULL,
  `f_staff` int(11) DEFAULT NULL,
  `f_datefor` date DEFAULT NULL,
  `f_timefor` time DEFAULT NULL,
  `f_advance` decimal(14,2) DEFAULT NULL,
  `f_customer` int(11) DEFAULT NULL,
  `f_info` tinytext DEFAULT NULL,
  `f_advancetax` int(11) DEFAULT NULL,
  `f_state` tinyint(4) DEFAULT NULL,
  `f_total` decimal(14,2) DEFAULT NULL,
  `f_paymentmode` tinyint(4) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `op_header`
--

LOCK TABLES `op_header` WRITE;
/*!40000 ALTER TABLE `op_header` DISABLE KEYS */;
/*!40000 ALTER TABLE `op_header` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `op_header_state`
--

DROP TABLE IF EXISTS `op_header_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `op_header_state` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `op_header_state`
--

LOCK TABLES `op_header_state` WRITE;
/*!40000 ALTER TABLE `op_header_state` DISABLE KEYS */;
INSERT INTO `op_header_state` (`f_id`, `f_name`) VALUES (1,'Սպասում է'),
(2,'Կատարված է'),
(3,'Հեռացված');
/*!40000 ALTER TABLE `op_header_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_tracking_poll`
--

DROP TABLE IF EXISTS `order_tracking_poll`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_tracking_poll` (
  `f_token` char(48) NOT NULL,
  `f_last_poll` datetime NOT NULL,
  PRIMARY KEY (`f_token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_tracking_poll`
--

LOCK TABLES `order_tracking_poll` WRITE;
/*!40000 ALTER TABLE `order_tracking_poll` DISABLE KEYS */;
/*!40000 ALTER TABLE `order_tracking_poll` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `p_preorder_body`
--

DROP TABLE IF EXISTS `p_preorder_body`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `p_preorder_body` (
  `f_id` char(36) NOT NULL,
  `f_header` char(36) DEFAULT NULL,
  `f_goods` int(11) DEFAULT NULL,
  `f_qty` decimal(14,2) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `p_preorder_body`
--

LOCK TABLES `p_preorder_body` WRITE;
/*!40000 ALTER TABLE `p_preorder_body` DISABLE KEYS */;
/*!40000 ALTER TABLE `p_preorder_body` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `p_preorder_header`
--

DROP TABLE IF EXISTS `p_preorder_header`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `p_preorder_header` (
  `f_id` char(36) NOT NULL,
  `f_state` tinyint(4) DEFAULT NULL,
  `f_datecreated` date DEFAULT NULL,
  `f_timecreated` time DEFAULT NULL,
  `f_datefor` date DEFAULT NULL,
  `f_customer` text DEFAULT NULL,
  `f_phone` tinytext DEFAULT NULL,
  `f_prepaidfiscal` int(11) DEFAULT NULL,
  `f_prepaidcash` decimal(14,3) DEFAULT NULL,
  `f_prepaidcard` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `p_preorder_header`
--

LOCK TABLES `p_preorder_header` WRITE;
/*!40000 ALTER TABLE `p_preorder_header` DISABLE KEYS */;
/*!40000 ALTER TABLE `p_preorder_header` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `p_preorder_state`
--

DROP TABLE IF EXISTS `p_preorder_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `p_preorder_state` (
  `f_id` tinyint(4) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `p_preorder_state`
--

LOCK TABLES `p_preorder_state` WRITE;
/*!40000 ALTER TABLE `p_preorder_state` DISABLE KEYS */;
INSERT INTO `p_preorder_state` (`f_id`, `f_name`) VALUES (1,'Ընթացիկ'),
(2,'Կատարված'),
(3,'Չեղարկված');
/*!40000 ALTER TABLE `p_preorder_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `remotedb_sql`
--

DROP TABLE IF EXISTS `remotedb_sql`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `remotedb_sql` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_sql` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `remotedb_sql`
--

LOCK TABLES `remotedb_sql` WRITE;
/*!40000 ALTER TABLE `remotedb_sql` DISABLE KEYS */;
/*!40000 ALTER TABLE `remotedb_sql` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reports`
--

DROP TABLE IF EXISTS `reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_group` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_query` text DEFAULT NULL,
  `f_sumcolumn_indexes` tinytext DEFAULT NULL,
  `f_handler` tinytext DEFAULT NULL,
  `f_deletehandler` text DEFAULT NULL,
  `f_filterhandler` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reports`
--

LOCK TABLES `reports` WRITE;
/*!40000 ALTER TABLE `reports` DISABLE KEYS */;
/*!40000 ALTER TABLE `reports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reports_group`
--

DROP TABLE IF EXISTS `reports_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports_group` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_level` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reports_group`
--

LOCK TABLES `reports_group` WRITE;
/*!40000 ALTER TABLE `reports_group` DISABLE KEYS */;
INSERT INTO `reports_group` (`f_id`, `f_level`, `f_name`) VALUES (1,2,'Վաճառք');
/*!40000 ALTER TABLE `reports_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reports_handler`
--

DROP TABLE IF EXISTS `reports_handler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports_handler` (
  `f_id` varchar(36) NOT NULL,
  `f_query` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reports_handler`
--

LOCK TABLES `reports_handler` WRITE;
/*!40000 ALTER TABLE `reports_handler` DISABLE KEYS */;
/*!40000 ALTER TABLE `reports_handler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reports_permissions`
--

DROP TABLE IF EXISTS `reports_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports_permissions` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_group` int(11) DEFAULT NULL,
  `f_report` int(11) DEFAULT NULL,
  `f_access` tinyint(4) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reports_permissions`
--

LOCK TABLES `reports_permissions` WRITE;
/*!40000 ALTER TABLE `reports_permissions` DISABLE KEYS */;
INSERT INTO `reports_permissions` (`f_id`, `f_group`, `f_report`, `f_access`) VALUES (1,1,2,1);
/*!40000 ALTER TABLE `reports_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_activation`
--

DROP TABLE IF EXISTS `s_activation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_activation` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_state` int(11) DEFAULT NULL,
  `f_session` char(36) DEFAULT NULL,
  `f_ip` tinytext DEFAULT NULL,
  `f_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_code` char(8) DEFAULT NULL,
  `f_phone` char(16) DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_activation_phone` (`f_phone`,`f_state`,`f_session`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_activation`
--

LOCK TABLES `s_activation` WRITE;
/*!40000 ALTER TABLE `s_activation` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_activation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_app`
--

DROP TABLE IF EXISTS `s_app`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_app` (
  `f_app` varchar(32) NOT NULL,
  `f_version` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`f_app`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_app`
--

LOCK TABLES `s_app` WRITE;
/*!40000 ALTER TABLE `s_app` DISABLE KEYS */;
INSERT INTO `s_app` (`f_app`, `f_version`) VALUES ('ararix','1'),
('DB','261'),
('FRONTDESK','1.1.2.44'),
('LOCATION','1'),
('menu','5084'),
('SHOP','1.1.1.26'),
('sp','1'),
('WAITER','1.3.12.218');
/*!40000 ALTER TABLE `s_app` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_attendance`
--

DROP TABLE IF EXISTS `s_attendance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_attendance` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date NOT NULL,
  `f_worker` int(11) NOT NULL,
  `f_position` int(11) NOT NULL,
  `f_in` datetime NOT NULL,
  `f_out` datetime DEFAULT NULL,
  `f_break_minutes` int(11) NOT NULL DEFAULT 0,
  `f_state` tinyint(1) NOT NULL DEFAULT 0,
  `f_comment` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_worker_date` (`f_worker`,`f_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_attendance`
--

LOCK TABLES `s_attendance` WRITE;
/*!40000 ALTER TABLE `s_attendance` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_attendance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_cache`
--

DROP TABLE IF EXISTS `s_cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_cache` (
  `f_id` int(11) NOT NULL,
  `f_version` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_cache`
--

LOCK TABLES `s_cache` WRITE;
/*!40000 ALTER TABLE `s_cache` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_car`
--

DROP TABLE IF EXISTS `s_car`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_car` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_car`
--

LOCK TABLES `s_car` WRITE;
/*!40000 ALTER TABLE `s_car` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_car` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_config`
--

DROP TABLE IF EXISTS `s_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_config` (
  `f_name` tinytext CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL,
  `f_config` longtext CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_config`
--

LOCK TABLES `s_config` WRITE;
/*!40000 ALTER TABLE `s_config` DISABLE KEYS */;
INSERT INTO `s_config` (`f_name`, `f_config`) VALUES ('Sale','{\r\n\"fiscal_ip\":\"192.168.16.21\",\r\n\"fiscal_port\":1981,\r\n\"fiscal_password\":\"Qc4HB9WY\",\r\n\"fiscal_extpos\":\"false\",\r\n\"fiscal_opcode\":\"3\",\r\n\"fiscal_oppin\":\"3\",\r\n\"recipe_font_size\":24,\r\n\"recipe_paper_width\":650,\r\n\"recipe_font_family\":\"Arial LatArm Unicode\",\r\n\"recipe_printer\":\"local\"\r\n}');
/*!40000 ALTER TABLE `s_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_custom_reports`
--

DROP TABLE IF EXISTS `s_custom_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_custom_reports` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_access` smallint(6) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_sql` text DEFAULT NULL,
  `f_params` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_custom_reports`
--

LOCK TABLES `s_custom_reports` WRITE;
/*!40000 ALTER TABLE `s_custom_reports` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_custom_reports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_db`
--

DROP TABLE IF EXISTS `s_db`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_db` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_description` tinytext DEFAULT NULL,
  `f_host` tinytext DEFAULT NULL,
  `f_db` tinytext DEFAULT NULL,
  `f_user` tinytext DEFAULT NULL,
  `f_password` tinytext DEFAULT NULL,
  `f_main` smallint(6) DEFAULT 0,
  `f_syncin` int(11) DEFAULT 0,
  `f_syncout` int(11) DEFAULT 0,
  `f_synctime` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_db`
--

LOCK TABLES `s_db` WRITE;
/*!40000 ALTER TABLE `s_db` DISABLE KEYS */;
INSERT INTO `s_db` (`f_id`, `f_name`, `f_description`, `f_host`, `f_db`, `f_user`, `f_password`, `f_main`, `f_syncin`, `f_syncout`, `f_synctime`) VALUES (1,'DB Name','Db Description','127.0.0.1','cafe5','root','root5',0,0,0,'2025-02-14 22:11:46');
/*!40000 ALTER TABLE `s_db` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_db_access`
--

DROP TABLE IF EXISTS `s_db_access`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_db_access` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_db` int(11) DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_permit` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_db_access`
--

LOCK TABLES `s_db_access` WRITE;
/*!40000 ALTER TABLE `s_db_access` DISABLE KEYS */;
INSERT INTO `s_db_access` (`f_id`, `f_db`, `f_user`, `f_permit`) VALUES (3,1,1,1),
(4,1,313,1);
/*!40000 ALTER TABLE `s_db_access` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_draft`
--

DROP TABLE IF EXISTS `s_draft`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_draft` (
  `f_name` tinytext DEFAULT NULL,
  `f_value` tinytext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_draft`
--

LOCK TABLES `s_draft` WRITE;
/*!40000 ALTER TABLE `s_draft` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_draft` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_images`
--

DROP TABLE IF EXISTS `s_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_images` (
  `f_id` char(36) NOT NULL,
  `f_data` mediumtext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_images`
--

LOCK TABLES `s_images` WRITE;
/*!40000 ALTER TABLE `s_images` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_languages`
--

DROP TABLE IF EXISTS `s_languages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_languages` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_code` varchar(8) NOT NULL,
  `f_name` varchar(64) NOT NULL,
  `f_enabled` tinyint(4) NOT NULL DEFAULT 1,
  `f_sort` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `uq_s_languages_code` (`f_code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_languages`
--

LOCK TABLES `s_languages` WRITE;
/*!40000 ALTER TABLE `s_languages` DISABLE KEYS */;
INSERT INTO `s_languages` (`f_id`, `f_code`, `f_name`, `f_enabled`, `f_sort`) VALUES (1,'hy','Հայերեն',1,1),
(2,'ru','Русский',1,2),
(3,'en','English',1,3);
/*!40000 ALTER TABLE `s_languages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_log_store_price`
--

DROP TABLE IF EXISTS `s_log_store_price`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_log_store_price` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` datetime DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_base` char(36) DEFAULT NULL,
  `f_old_goods` int(11) DEFAULT NULL,
  `f_new_goods` int(11) DEFAULT NULL,
  `f_old_price` decimal(14,2) DEFAULT NULL,
  `f_new_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_log_store_price`
--

LOCK TABLES `s_log_store_price` WRITE;
/*!40000 ALTER TABLE `s_log_store_price` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_log_store_price` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_login_session`
--

DROP TABLE IF EXISTS `s_login_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_login_session` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_session` char(36) DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_iplogout` char(15) DEFAULT NULL,
  `f_datestart` date DEFAULT NULL,
  `f_timestart` time DEFAULT NULL,
  `f_dateend` date DEFAULT NULL,
  `f_timeend` time DEFAULT NULL,
  `f_iplogin` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_iplogin`)),
  PRIMARY KEY (`f_id`),
  KEY `idx_login_session` (`f_session`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_login_session`
--

LOCK TABLES `s_login_session` WRITE;
/*!40000 ALTER TABLE `s_login_session` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_login_session` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_notifications`
--

DROP TABLE IF EXISTS `s_notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_notifications` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_delivered` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `f_readed` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `f_destination` varchar(36) DEFAULT NULL,
  `f_message` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_message`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_notifications`
--

LOCK TABLES `s_notifications` WRITE;
/*!40000 ALTER TABLE `s_notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_receipt_print`
--

DROP TABLE IF EXISTS `s_receipt_print`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_receipt_print` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_station` varchar(64) DEFAULT NULL,
  `f_ip` varchar(64) DEFAULT NULL,
  `f_printer` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  UNIQUE KEY `f_station` (`f_station`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_receipt_print`
--

LOCK TABLES `s_receipt_print` WRITE;
/*!40000 ALTER TABLE `s_receipt_print` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_receipt_print` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_report_template`
--

DROP TABLE IF EXISTS `s_report_template`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_report_template` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_group` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_sql` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_report_template`
--

LOCK TABLES `s_report_template` WRITE;
/*!40000 ALTER TABLE `s_report_template` DISABLE KEYS */;
INSERT INTO `s_report_template` (`f_id`, `f_group`, `f_name`, `f_sql`) VALUES (-1,3,'Դրամի մուտք /գանձապահ, սեսիա/','SELECT s.f_id AS `Սեսիա`, CONCAT(u.f_last, \' \', u.f_first) AS `Գանձապահ`,\r\nCONCAT(date_format(f_datein, \'%d/%m/%Y\'), \' \', f_timein) AS `Սկիզբ`, CONCAT(date_format(f_dateout, \'%d/%m/%Y\'), \' \', f_timeout) AS `Ավարտ`,\r\nSUM(oh.f_amountcash) AS `Կանխիկ`, SUM(oh.f_amountcard) AS `Անկանխիկ`, SUM(oh.f_amountidram) AS `Իդրամ`\r\nfrom s_salary_inout s\r\nINNER JOIN a_header_cash hc ON hc.f_session=s.f_id\r\nINNER JOIN o_header oh ON oh.f_id=hc.f_oheader\r\nINNER JOIN s_user u ON u.f_id=s.f_user\r\nWHERE f_datein BETWEEN \'%date1\' AND \'%date2\'\r\nGROUP BY 1');
/*!40000 ALTER TABLE `s_report_template` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_report_template_access`
--

DROP TABLE IF EXISTS `s_report_template_access`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_report_template_access` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_report` int(11) DEFAULT NULL,
  `f_group` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_report_template_access`
--

LOCK TABLES `s_report_template_access` WRITE;
/*!40000 ALTER TABLE `s_report_template_access` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_report_template_access` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_report_template_params`
--

DROP TABLE IF EXISTS `s_report_template_params`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_report_template_params` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_report` int(11) DEFAULT NULL,
  `f_param_type` tinyint(4) DEFAULT NULL,
  `f_param_name` tinytext DEFAULT NULL,
  `f_replace_text` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_report_template_params`
--

LOCK TABLES `s_report_template_params` WRITE;
/*!40000 ALTER TABLE `s_report_template_params` DISABLE KEYS */;
INSERT INTO `s_report_template_params` (`f_id`, `f_report`, `f_param_type`, `f_param_name`, `f_replace_text`) VALUES (1,1,1,'Ժամանակահատվածի սկիզբ','%date1'),
(2,1,1,'Ժամանակահատվածի վերջ','%date2'),
(3,2,1,'Ժամանակահատվածի սկիզբ','%date1'),
(4,2,1,'Ժամանակահատվածի վերջ','%date2');
/*!40000 ALTER TABLE `s_report_template_params` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_salary`
--

DROP TABLE IF EXISTS `s_salary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_salary` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_type` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_staff` int(11) DEFAULT NULL,
  `f_position` int(11) DEFAULT NULL,
  `f_fixed` decimal(14,2) DEFAULT NULL,
  `f_calculated` decimal(14,2) DEFAULT NULL,
  `f_bonus` decimal(14,2) DEFAULT NULL,
  `f_fine` decimal(14,2) NOT NULL DEFAULT 0.00,
  `f_amount_credit` decimal(14,2) DEFAULT NULL,
  `f_amount_debit` decimal(14,2) DEFAULT NULL,
  `f_cashbox_id` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_salary`
--

LOCK TABLES `s_salary` WRITE;
/*!40000 ALTER TABLE `s_salary` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_salary` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_salary_attendance`
--

DROP TABLE IF EXISTS `s_salary_attendance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_salary_attendance` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_shift` int(11) DEFAULT NULL,
  `f_worker` int(11) DEFAULT NULL,
  `f_position` int(11) DEFAULT NULL,
  `f_amount` decimal(10,0) DEFAULT NULL,
  `f_indate` date DEFAULT NULL,
  `f_intime` time DEFAULT NULL,
  `f_outdate` date DEFAULT NULL,
  `f_outtime` time DEFAULT NULL,
  `f_paid` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_salary_attendance`
--

LOCK TABLES `s_salary_attendance` WRITE;
/*!40000 ALTER TABLE `s_salary_attendance` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_salary_attendance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_salary_inout`
--

DROP TABLE IF EXISTS `s_salary_inout`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_salary_inout` (
  `f_id` char(36) NOT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_datein` date DEFAULT NULL,
  `f_timein` time DEFAULT NULL,
  `f_dateout` date DEFAULT NULL,
  `f_timeout` time DEFAULT NULL,
  `f_comp` tinytext DEFAULT NULL,
  `f_hall` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_salary_inout`
--

LOCK TABLES `s_salary_inout` WRITE;
/*!40000 ALTER TABLE `s_salary_inout` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_salary_inout` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_salary_payment`
--

DROP TABLE IF EXISTS `s_salary_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_salary_payment` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT NULL,
  `f_shift` int(11) DEFAULT NULL,
  `f_cashdoc` char(36) DEFAULT NULL,
  `f_worker` int(11) DEFAULT NULL,
  `f_amount` decimal(10,0) DEFAULT NULL,
  `f_comment` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_salary_payment`
--

LOCK TABLES `s_salary_payment` WRITE;
/*!40000 ALTER TABLE `s_salary_payment` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_salary_payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_salary_payment_doc`
--

DROP TABLE IF EXISTS `s_salary_payment_doc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_salary_payment_doc` (
  `f_date` date NOT NULL,
  `f_uuid` char(36) NOT NULL,
  `f_cashbox_id` int(11) NOT NULL DEFAULT 0,
  `f_payment_type_id` int(11) NOT NULL DEFAULT 1,
  `f_currency_id` int(11) NOT NULL DEFAULT 1,
  `f_user` int(11) DEFAULT NULL,
  `f_updated` datetime DEFAULT NULL,
  PRIMARY KEY (`f_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_salary_payment_doc`
--

LOCK TABLES `s_salary_payment_doc` WRITE;
/*!40000 ALTER TABLE `s_salary_payment_doc` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_salary_payment_doc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_salary_rules`
--

DROP TABLE IF EXISTS `s_salary_rules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_salary_rules` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_position` int(11) DEFAULT NULL,
  `f_fixed` decimal(10,0) DEFAULT NULL,
  `f_min` decimal(10,0) DEFAULT NULL,
  `f_max` decimal(10,0) DEFAULT NULL,
  `f_dep` int(11) DEFAULT NULL,
  `f_total` decimal(10,0) DEFAULT NULL,
  `f_owntotal` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_salary_rules`
--

LOCK TABLES `s_salary_rules` WRITE;
/*!40000 ALTER TABLE `s_salary_rules` DISABLE KEYS */;
INSERT INTO `s_salary_rules` (`f_id`, `f_position`, `f_fixed`, `f_min`, `f_max`, `f_dep`, `f_total`, `f_owntotal`) VALUES (1,15,0,0,0,0,0,0.00),
(2,16,0,0,0,0,0,0.00),
(4,17,0,0,0,0,0,0.00),
(5,2,0,0,0,0,0,0.00),
(6,3,0,0,0,0,0,0.00),
(7,4,0,0,0,0,0,0.00),
(8,5,0,0,0,0,0,0.00);
/*!40000 ALTER TABLE `s_salary_rules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_salary_shift`
--

DROP TABLE IF EXISTS `s_salary_shift`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_salary_shift` (
  `f_id` int(11) DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_salary_shift`
--

LOCK TABLES `s_salary_shift` WRITE;
/*!40000 ALTER TABLE `s_salary_shift` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_salary_shift` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_settings_names`
--

DROP TABLE IF EXISTS `s_settings_names`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_settings_names` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` varchar(64) DEFAULT NULL,
  `f_description` varchar(128) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_settings_names`
--

LOCK TABLES `s_settings_names` WRITE;
/*!40000 ALTER TABLE `s_settings_names` DISABLE KEYS */;
INSERT INTO `s_settings_names` (`f_id`, `f_name`, `f_description`) VALUES (1,'Main',NULL),
(2,'Sale',NULL),
(3,'Planshet',NULL),
(4,'qtech',NULL),
(5,'CopyFrom',NULL),
(6,'Sale 15%',NULL);
/*!40000 ALTER TABLE `s_settings_names` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_settings_values`
--

DROP TABLE IF EXISTS `s_settings_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_settings_values` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_settings` int(11) DEFAULT NULL,
  `f_key` int(11) DEFAULT NULL,
  `f_value` text DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `fk_settings_values_s_idx` (`f_settings`),
  CONSTRAINT `fk_settings_values_s` FOREIGN KEY (`f_settings`) REFERENCES `s_settings_names` (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8669 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_settings_values`
--

LOCK TABLES `s_settings_values` WRITE;
/*!40000 ALTER TABLE `s_settings_values` DISABLE KEYS */;
INSERT INTO `s_settings_values` (`f_id`, `f_settings`, `f_key`, `f_value`) VALUES (5018,3,1,'local'),
(5019,3,2,''),
(5020,3,3,''),
(5021,3,4,''),
(5022,3,5,'192.168.10.12'),
(5023,3,6,'1111'),
(5024,3,7,'11fghjfghfg'),
(5025,3,8,'2'),
(5026,3,9,'2'),
(5027,3,10,''),
(5028,3,11,''),
(5029,3,12,''),
(5030,3,13,''),
(5031,3,14,'1'),
(5032,3,15,'true'),
(5033,3,16,'Cigartetye'),
(5034,3,17,''),
(5035,3,19,'0'),
(5036,3,20,''),
(5037,3,21,''),
(5038,3,22,''),
(5039,3,23,''),
(5040,3,24,'0'),
(5041,3,25,'0'),
(5042,3,26,'::'),
(5043,3,27,'0'),
(5044,3,28,''),
(5045,3,30,'0'),
(5046,3,31,''),
(5047,3,32,'1'),
(5048,3,33,'1'),
(5049,3,35,'2'),
(5050,3,36,''),
(5051,3,37,''),
(5052,3,38,'1'),
(5053,3,39,'3'),
(5054,3,40,'33'),
(5055,3,47,'0'),
(5056,3,48,'0'),
(5057,3,49,'0'),
(5058,3,50,'0'),
(5059,3,51,'0'),
(5060,3,52,'0'),
(5061,3,53,'1'),
(5062,3,56,''),
(5063,3,57,'0'),
(5064,3,58,'0'),
(5065,3,59,'0'),
(5066,3,60,'0'),
(5067,3,61,''),
(5068,3,62,'1'),
(5069,3,63,'0'),
(5070,3,64,'1'),
(5071,3,65,''),
(5072,3,66,''),
(5073,3,67,''),
(5074,3,68,''),
(5075,3,69,''),
(5076,3,70,''),
(5077,3,71,''),
(5078,3,73,''),
(5079,3,74,'0'),
(5080,3,75,''),
(5081,3,76,''),
(5082,3,77,''),
(5083,3,78,'0'),
(5084,3,79,'0'),
(5085,3,80,''),
(5086,3,81,'0'),
(5087,3,82,'0'),
(5088,3,83,'0'),
(5089,3,84,''),
(5090,3,85,'0'),
(5091,3,86,'0'),
(5092,3,87,''),
(5093,3,89,'0'),
(5094,3,90,''),
(5095,3,92,'0'),
(5096,3,93,'0'),
(5097,3,94,'0'),
(5098,3,95,'0'),
(5099,3,96,'0'),
(5100,3,97,''),
(5101,3,98,'0'),
(5102,3,99,'0'),
(5103,3,100,'0'),
(5104,3,101,'0'),
(5105,3,102,'Arial LatArm Unicode'),
(5106,3,103,'Arial LatArm Unicode'),
(5107,3,104,'24'),
(5108,3,105,'24'),
(5109,3,106,','),
(5110,3,107,''),
(5111,3,108,'0'),
(5112,3,109,'0'),
(5113,3,110,'0'),
(5114,3,111,''),
(5115,3,113,'0'),
(5116,3,114,''),
(5117,3,116,'1'),
(5118,3,117,'0'),
(5119,3,118,''),
(5120,3,119,''),
(5121,3,120,''),
(5122,3,121,'0'),
(6173,4,1,''),
(6174,4,2,''),
(6175,4,3,''),
(6176,4,4,''),
(6177,4,5,'10.1.0.1'),
(6178,4,6,'1981'),
(6179,4,7,'1234567'),
(6180,4,8,'1'),
(6181,4,9,'1'),
(6182,4,10,'A'),
(6183,4,11,'1'),
(6184,4,12,'1'),
(6185,4,13,''),
(6186,4,14,'2'),
(6187,4,15,'true'),
(6188,4,16,'Ճաշացանկ'),
(6189,4,17,''),
(6190,4,19,'1'),
(6191,4,20,''),
(6192,4,21,''),
(6193,4,22,''),
(6194,4,23,''),
(6195,4,24,'0'),
(6196,4,25,'0'),
(6197,4,26,'::'),
(6198,4,27,'0'),
(6199,4,28,''),
(6200,4,30,'0'),
(6201,4,31,''),
(6202,4,32,'1'),
(6203,4,33,'0'),
(6204,4,35,'2'),
(6205,4,36,'AA'),
(6206,4,37,'AC'),
(6207,4,38,'0'),
(6208,4,39,'3'),
(6209,4,40,'3'),
(6210,4,47,'0'),
(6211,4,48,'0'),
(6212,4,49,'0'),
(6213,4,50,'0'),
(6214,4,51,'0'),
(6215,4,52,'0'),
(6216,4,53,'0'),
(6217,4,56,''),
(6218,4,57,'0'),
(6219,4,58,'0'),
(6220,4,59,'0'),
(6221,4,60,'0'),
(6222,4,61,''),
(6223,4,62,'0'),
(6224,4,63,'0'),
(6225,4,64,'0'),
(6226,4,65,''),
(6227,4,66,''),
(6228,4,67,''),
(6229,4,68,''),
(6230,4,69,''),
(6231,4,70,''),
(6232,4,71,''),
(6233,4,73,''),
(6234,4,74,'0'),
(6235,4,75,''),
(6236,4,76,''),
(6237,4,77,''),
(6238,4,78,'0'),
(6239,4,79,'0'),
(6240,4,80,''),
(6241,4,81,'0'),
(6242,4,82,'0'),
(6243,4,83,'0'),
(6244,4,84,''),
(6245,4,85,'0'),
(6246,4,86,'0'),
(6247,4,87,''),
(6248,4,89,'0'),
(6249,4,90,''),
(6250,4,92,'0'),
(6251,4,93,'0'),
(6252,4,94,'0'),
(6253,4,95,'0'),
(6254,4,96,'0'),
(6255,4,97,'Arial AM'),
(6256,4,98,'0'),
(6257,4,99,'0'),
(6258,4,100,'0'),
(6259,4,101,'0'),
(6260,4,102,''),
(6261,4,103,''),
(6262,4,104,''),
(6263,4,105,''),
(6264,4,106,','),
(6265,4,107,''),
(6266,4,108,'0'),
(6267,4,109,'0'),
(6268,4,110,'0'),
(6269,4,111,''),
(6270,4,113,'0'),
(6271,4,114,''),
(6272,4,116,'1'),
(6273,4,117,'0'),
(6274,4,118,''),
(6275,4,119,''),
(6276,4,120,''),
(6277,4,121,'1'),
(6593,5,1,''),
(6594,5,2,''),
(6595,5,3,''),
(6596,5,4,''),
(6597,5,5,''),
(6598,5,6,''),
(6599,5,7,''),
(6600,5,8,''),
(6601,5,9,''),
(6602,5,10,''),
(6603,5,11,''),
(6604,5,12,''),
(6605,5,13,''),
(6606,5,14,''),
(6607,5,15,''),
(6608,5,16,''),
(6609,5,17,''),
(6610,5,19,'0'),
(6611,5,20,''),
(6612,5,21,''),
(6613,5,22,''),
(6614,5,23,''),
(6615,5,24,'0'),
(6616,5,25,'0'),
(6617,5,26,'::'),
(6618,5,27,'0'),
(6619,5,28,''),
(6620,5,30,'0'),
(6621,5,31,''),
(6622,5,32,''),
(6623,5,33,''),
(6624,5,35,''),
(6625,5,36,''),
(6626,5,37,''),
(6627,5,38,'0'),
(6628,5,39,''),
(6629,5,40,''),
(6630,5,47,'0'),
(6631,5,48,'0'),
(6632,5,49,'0'),
(6633,5,50,'0'),
(6634,5,51,'0'),
(6635,5,52,'0'),
(6636,5,53,'0'),
(6637,5,56,''),
(6638,5,57,'0'),
(6639,5,58,'0'),
(6640,5,59,'0'),
(6641,5,60,'0'),
(6642,5,61,''),
(6643,5,62,'0'),
(6644,5,63,'0'),
(6645,5,64,'0'),
(6646,5,65,''),
(6647,5,66,''),
(6648,5,67,''),
(6649,5,68,''),
(6650,5,69,''),
(6651,5,70,''),
(6652,5,71,''),
(6653,5,73,''),
(6654,5,74,'0'),
(6655,5,75,''),
(6656,5,76,''),
(6657,5,77,''),
(6658,5,78,'0'),
(6659,5,79,'0'),
(6660,5,80,''),
(6661,5,81,'0'),
(6662,5,82,'0'),
(6663,5,83,'0'),
(6664,5,84,''),
(6665,5,85,'0'),
(6666,5,86,'0'),
(6667,5,87,''),
(6668,5,89,'0'),
(6669,5,90,''),
(6670,5,92,'0'),
(6671,5,93,'0'),
(6672,5,94,'0'),
(6673,5,95,'0'),
(6674,5,96,'0'),
(6675,5,97,''),
(6676,5,98,'0'),
(6677,5,99,'0'),
(6678,5,100,'0'),
(6679,5,101,'0'),
(6680,5,102,''),
(6681,5,103,''),
(6682,5,104,''),
(6683,5,105,''),
(6684,5,106,''),
(6685,5,107,''),
(6686,5,108,'0'),
(6687,5,109,'0'),
(6688,5,110,'0'),
(6689,5,111,''),
(6690,5,113,'0'),
(6691,5,114,''),
(6692,5,116,''),
(6693,5,117,'0'),
(6694,5,118,''),
(6695,5,119,''),
(6696,5,120,''),
(6697,5,121,'0'),
(7853,6,1,''),
(7854,6,2,'0.15'),
(7855,6,3,''),
(7856,6,4,''),
(7857,6,5,''),
(7858,6,6,''),
(7859,6,7,''),
(7860,6,8,''),
(7861,6,9,'1'),
(7862,6,10,'AS'),
(7863,6,11,''),
(7864,6,12,''),
(7865,6,13,''),
(7866,6,14,'1'),
(7867,6,15,''),
(7868,6,16,'Գլխավոր'),
(7869,6,17,''),
(7870,6,19,'1'),
(7871,6,20,''),
(7872,6,21,''),
(7873,6,22,''),
(7874,6,23,''),
(7875,6,24,'0'),
(7876,6,25,'0'),
(7877,6,26,'::'),
(7878,6,27,'0'),
(7879,6,28,''),
(7880,6,30,'0'),
(7881,6,31,''),
(7882,6,32,'1'),
(7883,6,33,''),
(7884,6,35,'1'),
(7885,6,36,''),
(7886,6,37,''),
(7887,6,38,'0'),
(7888,6,39,''),
(7889,6,40,''),
(7890,6,47,'0'),
(7891,6,48,'0'),
(7892,6,49,'0'),
(7893,6,50,'0'),
(7894,6,51,'0'),
(7895,6,52,'0'),
(7896,6,53,'0'),
(7897,6,56,''),
(7898,6,57,'0'),
(7899,6,58,'0'),
(7900,6,59,'0'),
(7901,6,60,'0'),
(7902,6,61,''),
(7903,6,62,'0'),
(7904,6,63,'0'),
(7905,6,64,'0'),
(7906,6,65,''),
(7907,6,66,''),
(7908,6,67,''),
(7909,6,68,''),
(7910,6,69,''),
(7911,6,70,''),
(7912,6,71,''),
(7913,6,73,''),
(7914,6,74,'0'),
(7915,6,75,''),
(7916,6,76,''),
(7917,6,77,''),
(7918,6,78,'0'),
(7919,6,79,'0'),
(7920,6,80,''),
(7921,6,81,'0'),
(7922,6,82,'0'),
(7923,6,83,'0'),
(7924,6,84,''),
(7925,6,85,'0'),
(7926,6,86,'0'),
(7927,6,87,''),
(7928,6,89,'0'),
(7929,6,90,''),
(7930,6,92,'0'),
(7931,6,93,'0'),
(7932,6,94,'0'),
(7933,6,95,'0'),
(7934,6,96,'0'),
(7935,6,97,''),
(7936,6,98,'0'),
(7937,6,99,'0'),
(7938,6,100,'0'),
(7939,6,101,'0'),
(7940,6,102,''),
(7941,6,103,''),
(7942,6,104,''),
(7943,6,105,''),
(7944,6,106,''),
(7945,6,107,''),
(7946,6,108,'0'),
(7947,6,109,'0'),
(7948,6,110,'0'),
(7949,6,111,''),
(7950,6,113,'0'),
(7951,6,114,''),
(7952,6,116,''),
(7953,6,117,'0'),
(7954,6,118,''),
(7955,6,119,''),
(7956,6,120,''),
(7957,6,121,'0'),
(8479,2,1,'local'),
(8480,2,2,'0.1'),
(8481,2,3,''),
(8482,2,4,''),
(8483,2,9,'1'),
(8484,2,10,'A'),
(8485,2,11,'1'),
(8486,2,12,'1'),
(8487,2,13,''),
(8488,2,14,'1'),
(8489,2,16,'Գլխավոր'),
(8490,2,17,''),
(8491,2,19,'1'),
(8492,2,20,''),
(8493,2,21,''),
(8494,2,22,''),
(8495,2,23,''),
(8496,2,24,'0'),
(8497,2,25,'0'),
(8498,2,26,'0::'),
(8499,2,27,'0'),
(8500,2,28,'12'),
(8501,2,30,'0'),
(8502,2,31,'1'),
(8503,2,32,'1'),
(8504,2,35,'2'),
(8505,2,36,'Կ'),
(8506,2,37,'Ա'),
(8507,2,38,'1'),
(8508,2,47,'0'),
(8509,2,48,'0'),
(8510,2,49,'0'),
(8511,2,50,'0'),
(8512,2,51,'0'),
(8513,2,52,'0'),
(8514,2,53,'1'),
(8515,2,56,'Շնարհակալություն այցելության համար'),
(8516,2,58,'0'),
(8517,2,59,'0'),
(8518,2,60,'0'),
(8519,2,61,'650'),
(8520,2,62,'1'),
(8521,2,63,'0'),
(8522,2,64,'1'),
(8523,2,65,''),
(8524,2,66,''),
(8525,2,67,''),
(8526,2,68,''),
(8527,2,69,''),
(8528,2,70,''),
(8529,2,71,''),
(8530,2,73,'https://www.picasso.am'),
(8531,2,74,'0'),
(8532,2,75,''),
(8533,2,76,''),
(8534,2,77,''),
(8535,2,78,'0'),
(8536,2,79,'0'),
(8537,2,80,''),
(8538,2,81,'0'),
(8539,2,82,'0'),
(8540,2,83,'1'),
(8541,2,84,''),
(8542,2,85,'0'),
(8543,2,86,'0'),
(8544,2,87,''),
(8545,2,89,'0'),
(8546,2,90,''),
(8547,2,92,'0'),
(8548,2,93,'0'),
(8549,2,94,'0'),
(8550,2,95,'0'),
(8551,2,96,'0'),
(8552,2,97,'Arial AM'),
(8553,2,98,'0'),
(8554,2,99,'0'),
(8555,2,100,'0'),
(8556,2,101,'0'),
(8557,2,102,'Arial LatArm Unicode'),
(8558,2,103,'Arial LatArm Unicode'),
(8559,2,104,'14'),
(8560,2,105,'14'),
(8561,2,106,','),
(8562,2,108,'0'),
(8563,2,109,'0'),
(8564,2,110,'0'),
(8565,2,111,''),
(8566,2,113,'0'),
(8567,2,114,''),
(8568,2,116,'1'),
(8569,2,117,'0'),
(8570,2,118,'00001'),
(8571,2,119,''),
(8572,2,120,''),
(8573,2,121,'0'),
(8574,1,1,''),
(8575,1,2,'0'),
(8576,1,3,''),
(8577,1,4,''),
(8578,1,9,''),
(8579,1,10,''),
(8580,1,11,''),
(8581,1,12,''),
(8582,1,13,''),
(8583,1,14,''),
(8584,1,16,''),
(8585,1,17,''),
(8586,1,19,'0'),
(8587,1,20,''),
(8588,1,21,''),
(8589,1,22,''),
(8590,1,23,''),
(8591,1,24,'0'),
(8592,1,25,'0'),
(8593,1,26,'::'),
(8594,1,27,'0'),
(8595,1,28,'12'),
(8596,1,30,'0'),
(8597,1,31,''),
(8598,1,32,''),
(8599,1,35,''),
(8600,1,36,''),
(8601,1,37,''),
(8602,1,38,'0'),
(8603,1,47,'0'),
(8604,1,48,'0'),
(8605,1,49,'0'),
(8606,1,50,'0'),
(8607,1,51,'0'),
(8608,1,52,'0'),
(8609,1,53,'0'),
(8610,1,56,''),
(8611,1,58,'0'),
(8612,1,59,'0'),
(8613,1,60,'0'),
(8614,1,61,''),
(8615,1,62,'0'),
(8616,1,63,'0'),
(8617,1,64,'0'),
(8618,1,65,''),
(8619,1,66,''),
(8620,1,67,''),
(8621,1,68,''),
(8622,1,69,''),
(8623,1,70,''),
(8624,1,71,''),
(8625,1,73,''),
(8626,1,74,'0'),
(8627,1,75,''),
(8628,1,76,''),
(8629,1,77,''),
(8630,1,78,'0'),
(8631,1,79,'0'),
(8632,1,80,''),
(8633,1,81,'0'),
(8634,1,82,'0'),
(8635,1,83,'1'),
(8636,1,84,''),
(8637,1,85,'0'),
(8638,1,86,'0'),
(8639,1,87,''),
(8640,1,89,'0'),
(8641,1,90,''),
(8642,1,92,'0'),
(8643,1,93,'0'),
(8644,1,94,'0'),
(8645,1,95,'0'),
(8646,1,96,'0'),
(8647,1,97,'Arial LatArm Unicode'),
(8648,1,98,'0'),
(8649,1,99,'0'),
(8650,1,100,'0'),
(8651,1,101,'0'),
(8652,1,102,''),
(8653,1,103,''),
(8654,1,104,''),
(8655,1,105,''),
(8656,1,106,','),
(8657,1,108,'0'),
(8658,1,109,'0'),
(8659,1,110,'0'),
(8660,1,111,''),
(8661,1,113,'0'),
(8662,1,114,''),
(8663,1,116,'1'),
(8664,1,117,'0'),
(8665,1,118,''),
(8666,1,119,''),
(8667,1,120,''),
(8668,1,121,'0');
/*!40000 ALTER TABLE `s_settings_values` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_sync_version`
--

DROP TABLE IF EXISTS `s_sync_version`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_sync_version` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_table` tinytext DEFAULT NULL,
  `f_version` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_sync_version`
--

LOCK TABLES `s_sync_version` WRITE;
/*!40000 ALTER TABLE `s_sync_version` DISABLE KEYS */;
INSERT INTO `s_sync_version` (`f_id`, `f_table`, `f_version`) VALUES (1,'s_user_group','2019-12-31 20:00:00'),
(2,'s_user','2019-12-31 20:00:00'),
(3,'c_units','2019-12-31 20:00:00'),
(4,'c_groups','2019-12-31 20:00:00'),
(5,'c_goods','2019-12-31 20:00:00'),
(6,'c_goods_prices','2019-12-31 20:00:00'),
(7,'o_header','2019-12-31 20:00:00'),
(8,'o_tax','2019-12-31 20:00:00'),
(9,'a_header','2019-12-31 20:00:00'),
(10,'a_header_cash','2019-12-31 20:00:00'),
(11,'o_goods','2019-12-31 20:00:00'),
(12,'a_header_store','2019-12-31 20:00:00'),
(13,'a_store_draft','2019-12-31 20:00:00'),
(14,'a_store','2019-12-31 20:00:00'),
(15,'e_cash','2019-12-31 20:00:00');
/*!40000 ALTER TABLE `s_sync_version` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_syncronize`
--

DROP TABLE IF EXISTS `s_syncronize`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_syncronize` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_db` int(11) DEFAULT NULL,
  `f_table` tinytext DEFAULT NULL,
  `f_recid` char(36) DEFAULT NULL,
  `f_op` smallint(6) DEFAULT NULL,
  `f_date` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_syncronize`
--

LOCK TABLES `s_syncronize` WRITE;
/*!40000 ALTER TABLE `s_syncronize` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_syncronize` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_syncronize_in`
--

DROP TABLE IF EXISTS `s_syncronize_in`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_syncronize_in` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_table` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_syncronize_in`
--

LOCK TABLES `s_syncronize_in` WRITE;
/*!40000 ALTER TABLE `s_syncronize_in` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_syncronize_in` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_translator`
--

DROP TABLE IF EXISTS `s_translator`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_translator` (
  `f_en` tinytext DEFAULT NULL,
  `f_ru` tinytext DEFAULT NULL,
  `f_am` text DEFAULT NULL,
  UNIQUE KEY `Индекс 1` (`f_en`(100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_translator`
--

LOCK TABLES `s_translator` WRITE;
/*!40000 ALTER TABLE `s_translator` DISABLE KEYS */;
INSERT INTO `s_translator` (`f_en`, `f_ru`, `f_am`) VALUES ('(F)','(F)','(Ֆ)'),
('Accumulate','Накопление','Կուտակում'),
('Amount','Сумма','Գումար'),
('Bank transfer','Банк. перевод','Փոխանցում'),
('Breakfast','Завтрак','Նախաճաշ'),
('City Ledger','Должник','Դեբիտորական պարտք'),
('Class','Клас','Դաս'),
('Class | Name | Qty | Price | Total','Класс | Наименование | Колво | Цена | Итого','Դաս | Անվանում | Քանակ | Գին | Ընդամենը'),
('Complimentary','Подарок','Հյուրասիրություն'),
('Customer','Клиент','Հաճախորդ'),
('Date','Дата','Ամսաթիվ'),
('Department','Отдел','Բաժին'),
('Device number','Номер машины','Սարքի համար'),
('Discount','Скидка','Զեղչ'),
('Fiscal','Фискальный номер','Ֆիսկալ'),
('Idram','','Idram'),
('List of names','Список наименований','Անվանացանկ'),
('Name','Наименование','Անվանում'),
('Need to pay','К оплате','Ենթակա է վճարման'),
('No discount','Без скидки','Զեղչ չկա'),
('No service','Без обслуживания','Սպասարկում չկա'),
('Pay by IDRAM','Оплата  через IDRAM','Վճարում IDRAM-ով'),
('Payment, card','Оплата картой','Վճարումը անկանխիկ'),
('Payment, cash','Оплата наличными','Վճարումը առնձերն'),
('Preorder','Заказ','Նախնական պատվեր'),
('Present','Угощение','Հյուրասիրություն'),
('Price','Цена','Գին'),
('Printed','Распечатано','Տպված'),
('Qty','Кол-во','Քնկ'),
('Receipt #','Счёт №','Հաշիվ №'),
('Refund','Возврат средств','Վերադարձ'),
('Sample','Вариант','Օրինակ'),
('Serial','Серийный номер','Սերիալ'),
('Service','Обслуживание','Սպասարկում'),
('Service fee included','Обслуживание','Այդ թվում սպասարկում'),
('Signature','Подпись','Ստորագրություն'),
('Staff','Обслужил','Սպասարկող'),
('Table','Стол','Սեղան'),
('Tax number','Код налог.','ՀՎՀՀ'),
('Tax TIN','Tax TIN','ՀՎՀՀ'),
('Thank For Your Visit','Спасибо за визит','Շնորհակալություն այցելության համար'),
('Total','Итого','Ընդամենը'),
('Transfer to room','Перевести на счёт номера','Կցել սենյակի հաշվին'),
('ԱՀ','','ԱՀ'),
('Բաժին','Отдел','Բաժին'),
('ԳՀ','-','ԳՀ'),
('ԿՀ','НЧ','ԿՀ'),
('Ֆիսկալ','Фискальный','Ֆիսկալ'),
('Receipt number','НЧ','ԿՀ'),
('Time','Ժամ','Время'),
('Storage','ru___Storage','Պահեստ'),
('Group','ru___Group','Խումբ'),
('Goods','ru___Goods','Ապրանք'),
('Partner','ru___Partner','Գործընկեր'),
('Scancode','ru___Scancode','Բարկոդ'),
('Cost','ru___Cost','Առժեք'),
('Min qty','ru___Min qty','ՄԻն․ քնկ'),
('Store','ru___Store','Պահեստ'),
('Group of goods','ru___Group of goods','Ապրանքի խումբ'),
('Code','ru___Code','Կոդ'),
('Goods group','ru___Goods group','Ապրանքի խումբ'),
('Goods name','ru___Goods name','Ապրանքի անվանում'),
('Barcode','ru___Barcode','Բարկոդ'),
('Low level','ru___Low level','Մինիմալ քնկ'),
('Unit','ru___Unit','ՉՄ'),
('Last input price','ru___Last input price','Վերջի մուտքի գին'),
('Total cost','ru___Total cost','Ընդհանուր առժեք'),
('Retail price','ru___Retail price','Մանրածախ գին'),
('Amount retail','ru___Amount retail','Մանրածախ գումար'),
('Whosale price','ru___Whosale price','Մեծածախ գին'),
('Amount whosale','ru___Amount whosale','Մեծածախ գումար'),
('Discounted retail','ru___Discounted retail','Զեղչված մանրածախ'),
('Amount discounted retail','ru___Amount discounted retail','Մանրածախ զեղչված'),
('Discounted whosale','ru___Discounted whosale','Զեղչված մեծածախ'),
('Amount discounted whosale','ru___Amount discounted whosale','Մեծածախ զեղչված'),
('AMD','ru___AMD','ԱՄԴ'),
('USD','ru___USD','USD'),
('General form for customers','ru___General form for customers','Հաճախորդներ, ընդհանուր'),
('Customer reports by deal','ru___Customer reports by deal','Հաճախորդերի շարժ գործարքներով'),
('General costumer t-report','ru___General costumer t-report','Հաճախորդներ, T-հաշիվ'),
('Partner general report','ru___Partner general report','Գործընկերներ, ընդհանուր'),
('Partners deals','ru___Partners deals','Գործընկերներ, ըստ գործարքների'),
('General partner t-report','ru___General partner t-report','Գործընկերներ, T-հաշիվ'),
('Range history','ru___Range history','Ժամանակահատվածի պատմություն'),
('Report mode','ru___Report mode','Տեսք'),
('Date of begin','ru___Date of begin','Սկիզբ'),
('Date of end','ru___Date of end','Ավարտ'),
('Currency','ru___Currency','Տարադրամ'),
('Manager','ru___Manager','Մենեջեր'),
('Mark','ru___Mark','Նշում'),
('Consuption reason','ru___Consuption reason','Ապրանքի ելքի բացատրություն'),
('Order number','ru___Order number','Պատվերի համար'),
('Group of dish','ru___Group of dish','Ուտեստի խումբ'),
('Dish name','ru___Dish name','Ուտեստի անվանում'),
('Qty of recipe','ru___Qty of recipe','Բաղադրատոմսի քանակ'),
('Qty of sale','ru___Qty of sale','Վաճառված ուտեստի քանակ'),
('Total qty','ru___Total qty','Ընդհանուր քանակ'),
('Store doc','ru___Store doc','Պահեստի փասթաթուղթ'),
('Sale doc','ru___Sale doc','Վաճառքի փասթաթուղթ'),
('Store qty','ru___Store qty','Պահեստի քանակ'),
('Sale qty','ru___Sale qty','Վաճառք, քնկ'),
('Sale document','ru___Sale document','Վաճառքի փասթաթուղթ'),
('Payment document','ru___Payment document','Վճարման փասթաթուղթ'),
('Store document','ru___Store document','Պահեստի փասթաթուղթ'),
('Debt','ru___Debt','Պարտք'),
('Return','ru___Return','Վերադարձ'),
('Payment','ru___Payment','Վճարում'),
('Balance','ru___Balance','Բալանս'),
('Transfer','ru___Transfer','Փոխանցում'),
('Cash debt','ru___Cash debt','Կանխիկ պարտք'),
('Hall','ru___Hall','Սրահ'),
('Comment','ru___Comment','Մեկնաբանություն'),
('Wrong barcode','ru___Wrong barcode','Սխալ բարկոդ'),
('Stock remains','ru___Stock remains','Պահեստի մնացորդ'),
('Out of stock','ru___Out of stock','Վերջացած'),
('Remains','ru___Remains','Մնացորդ'),
('Qty of group','ru___Qty of group','Խմբի քնկ'),
('Overflow','ru___Overflow','Ավելցուկ'),
('Main storage','ru___Main storage','Մատակարար պահեստ'),
('Greater than','ru___Greater than','Ավել է , քան'),
('Reminder of qty','ru___Reminder of qty','Քանակի հիշացում'),
('Effectivness','ru___Effectivness','Արդյունավետություն'),
('Begin','ru___Begin','Սկիզբ'),
('Input','ru___Input','Մուտք'),
('Sale','ru___Sale','Վաճառք'),
('Output','ru___Output','Ելք'),
('Final','ru___Final','Վերջ'),
('Effectiveness','ru___Effectiveness','Արդյունավետություն'),
('Delta','ru___Delta','Փոփոխություն'),
('Goods code','ru___Goods code','Ապրանքի կոդ'),
('Point of sale','ru___Point of sale','Վաճառատեղ'),
('Address','ru___Address','Հասցե'),
('Amount, AMD','ru___Amount, AMD','Գումար,AMD'),
('Amount, USD','ru___Amount, USD','Գումար, USD'),
('Begining','ru___Begining','Սկիզբ'),
('Return goods','ru___Return goods','Ապրանքի վերադարձ'),
('Difference','ru___Difference','Տարբերություն'),
('Group code','ru___Group code','Խմբի կոդ'),
('Insufficient quantity','ru___Insufficient quantity','Բացասական քանակ'),
('Reserved','ru___Reserved','Ամրագրված'),
('In draft','ru___In draft','Սևագիր'),
('UUID','ru___UUID','UUID'),
('Salepoint','ru___Salepoint','Վաճառասրահ'),
('Date close','ru___Date close','Փակման ամսաթիվ'),
('Time close','ru___Time close','Փակման ժամ'),
('Count','ru___Count','Քանակ'),
('Table locked by another pc','ru___Table locked by another pc','Սեղանը խմբագրվում է այլ տեղ'),
('Emarks duplicate','ru___Emarks duplicate','Emarks-ը օգտագործվել է'),
('Taxpayer code duplicate','ru___Taxpayer code duplicate','այս ՀՎՀՀ -ն արդեն գրանցված է'),
('You cannot edit partner data','ru___You cannot edit partner data','Դուք չեք կարող խմբագրել տվյալները'),
('Draft sales','ru___Draft sales','Սևագիր պատվերներ'),
('Taxpayer code','ru___Taxpayer code','ՀՎՀՀ'),
('Taxpayer name','ru___Taxpayer name','Գործընկերոջ անվանում'),
('Document not found','ru___Document not found','Փասթաթուղթը չի գտնվել'),
('Document was changed','ru___Document was changed','Փասթաթուղթը փոփոխված է'),
('QR code used','ru___QR code used','QR կոդը օգտագործված է'),
('Dish sales by payment type','ru___Dish sales by payment type','am___Dish sales by payment type'),
('Dish','ru___Dish','Ուտեստ'),
('Quantity','ru___Quantity','Քանակ'),
('Start','ru___Start','Սկիզբ'),
('Select partner','ru___Select partner','Նշեք գործընկերը'),
('General t-report','ru___General t-report','am___General t-report'),
('No items to print','ru___No items to print','am___No items to print'),
('Daily shop report','ru___Daily shop report','Խանութի օրվա հաշվետվություն'),
('ID','ru___ID','ID'),
('Previous day','ru___Previous day','Նախորդ օր'),
('Income','ru___Income','Մուտք'),
('Income other','ru___Income other','Այլ մուտք'),
('Returns','ru___Returns','Վերադարձ'),
('Check','ru___Check','Ստուգում'),
('Complectation additions','ru___Complectation additions','Հավելյալ ծախսեր'),
('Type','ru___Type','Տեսակ'),
('Document type','ru___Document type','Փասթ․ տեսակ'),
('Stores','ru___Stores','am___Stores'),
('Duplicate emarks','ru___Duplicate emarks','am___Duplicate emarks'),
('Begin store','ru___Begin store','Սկիզբ պահեստ․'),
('Begin shop','ru___Begin shop','Սկիզբ խանութ․'),
('Final store','ru___Final store','Վերջնական պահեստ․'),
('Final shop','ru___Final shop','Վերջնական խանութ'),
('Retail discounted','ru___Retail discounted','am___Retail discounted'),
('Card expired','ru___Card expired','Քարտը ժամկետանց է'),
('Shifts','ru___Shifts','am___Shifts'),
('Date start','ru___Date start','am___Date start'),
('Date end','ru___Date end','am___Date end'),
('Cash','ru___Cash','am___Cash'),
('Card','ru___Card','am___Card'),
('Other','ru___Other','am___Other'),
('Out','ru___Out','am___Out'),
('Remain','ru___Remain','am___Remain'),
('Initial balance','ru___Initial balance','am___Initial balance');
/*!40000 ALTER TABLE `s_translator` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_user`
--

DROP TABLE IF EXISTS `s_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_user` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_group` int(11) DEFAULT NULL,
  `f_teamlead` int(11) DEFAULT NULL,
  `f_state` int(11) DEFAULT NULL,
  `f_first` tinytext DEFAULT NULL,
  `f_last` tinytext DEFAULT NULL,
  `f_login` tinytext DEFAULT NULL,
  `f_password` tinytext DEFAULT NULL,
  `f_altpassword` tinytext DEFAULT NULL,
  `f_config` int(11) DEFAULT NULL,
  `f_passhash` tinytext DEFAULT NULL,
  `f_firebase_token` tinytext DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_phone` varchar(16) DEFAULT NULL,
  `f_login_window` int(11) NOT NULL DEFAULT 0,
  `f_birthday` date DEFAULT NULL,
  `f_email` varchar(128) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_group` (`f_group`),
  KEY `fx_users_state` (`f_state`),
  CONSTRAINT `fk_user_group` FOREIGN KEY (`f_group`) REFERENCES `s_user_group` (`f_id`),
  CONSTRAINT `fx_users_state` FOREIGN KEY (`f_state`) REFERENCES `s_user_state` (`f_id`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=343 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_user`
--

LOCK TABLES `s_user` WRITE;
/*!40000 ALTER TABLE `s_user` DISABLE KEYS */;
INSERT INTO `s_user` (`f_id`, `f_group`, `f_teamlead`, `f_state`, `f_first`, `f_last`, `f_login`, `f_password`, `f_altpassword`, `f_config`, `f_passhash`, `f_firebase_token`, `lu`, `f_phone`, `f_login_window`, `f_birthday`, `f_email`) VALUES (1,1,NULL,1,'Վասիլի','Կուդրյաշով','admin','4a7d1ed414474e4033ac29ccb8653d9b','b3b4d2dbedc99fe843fd3dedb02f086f',2,'ab633fb3-98f1-4690-b5af-89e863099eef',NULL,'2026-11-13 20:01:59','+37455555220',1,NULL,NULL),
(2,2,NULL,1,'Դավիթ','Ղազարյան','0001','25bbdcd06c32d477f7fa1c3e4a91b032','25bbdcd06c32d477f7fa1c3e4a91b032',2,NULL,NULL,'2026-11-25 08:21:04',NULL,0,NULL,NULL),
(3,2,0,1,'Միրո','Նամալյան','0002','8c9a14ffebb7677d033ffce847991293','8c9a14ffebb7677d033ffce847991293',3,NULL,NULL,'2025-03-30 11:22:28',NULL,0,NULL,NULL),
(304,3,0,1,'Limited','Sale','0003','7cd86ecb09aa48c6e620b340f6a74592','',5,NULL,NULL,'2026-05-31 07:20:15',NULL,0,NULL,NULL),
(313,4,0,1,'Derdzakovich','Derdzak','0004','95b09698fda1f64af16708ffb859eab9','95b09698fda1f64af16708ffb859eab9',1,NULL,NULL,'2026-11-13 20:01:59','0004',1,NULL,NULL),
(315,5,0,1,'Unlimited','Sale','0005','d39934ce111a864abf40391f3da9cdf5','d39934ce111a864abf40391f3da9cdf5',5,NULL,NULL,'2025-12-19 19:55:18',NULL,0,NULL,NULL),
(337,1,NULL,1,'Հայկ','Սարգսյան',NULL,NULL,'',2,NULL,NULL,'2026-08-09 08:44:31',NULL,0,NULL,NULL),
(338,1,NULL,1,'Ռուբեն','Հովհաննիսյան',NULL,NULL,'ae2bac2e4b4da805d01b2952d7e35ba4',2,NULL,NULL,'2026-11-25 08:13:52',NULL,1,NULL,NULL),
(339,1,NULL,1,'Արնակ','Բաբաջանյան',NULL,NULL,NULL,2,NULL,NULL,'2026-01-07 11:45:56',NULL,0,NULL,NULL),
(340,1,NULL,1,'Անժելա','Գաբրիյելյան','3333','2be9bd7a3434f7038ca27d1918de58bd','2be9bd7a3434f7038ca27d1918de58bd',NULL,NULL,NULL,'2026-07-21 10:27:13',NULL,0,NULL,NULL),
(341,7,NULL,1,'Մատուցող','Մատուցողյան',NULL,NULL,'7cd86ecb09aa48c6e620b340f6a74592',NULL,NULL,NULL,'2026-05-31 07:20:15',NULL,0,NULL,NULL),
(342,2,NULL,1,'Sale1','Consultant1','0010','fc1198178c3594bfdda3ca2996eb65cb','fc1198178c3594bfdda3ca2996eb65cb',NULL,NULL,NULL,'2026-11-25 08:45:16',NULL,1,NULL,NULL);
/*!40000 ALTER TABLE `s_user` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER s_user_trigger_bi 
BEFORE INSERT ON s_user
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER s_user_trigger_bu 
BEFORE UPDATE ON s_user
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `s_user_access`
--

DROP TABLE IF EXISTS `s_user_access`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_user_access` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_group` int(11) DEFAULT NULL,
  `f_key` int(11) DEFAULT NULL,
  `f_value` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_group` (`f_group`),
  KEY `idx_value` (`f_value`),
  CONSTRAINT `fk_user_access_group` FOREIGN KEY (`f_group`) REFERENCES `s_user_group` (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=438934 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_user_access`
--

LOCK TABLES `s_user_access` WRITE;
/*!40000 ALTER TABLE `s_user_access` DISABLE KEYS */;
INSERT INTO `s_user_access` (`f_id`, `f_group`, `f_key`, `f_value`) VALUES (438281,1,1,1),
(438282,1,100,1),
(438283,1,101,1),
(438284,1,102,1),
(438285,1,103,1),
(438286,1,104,1),
(438287,1,105,1),
(438288,1,106,1),
(438289,1,109,1),
(438290,1,107,1),
(438291,1,108,1),
(438292,1,110,1),
(438293,1,200,1),
(438294,1,201,1),
(438295,1,202,1),
(438296,1,203,1),
(438297,1,204,1),
(438298,1,205,1),
(438299,1,206,1),
(438300,1,207,1),
(438301,1,208,1),
(438302,1,209,1),
(438303,1,210,1),
(438304,1,211,1),
(438305,1,300,1),
(438306,1,301,1),
(438307,1,302,1),
(438308,1,303,1),
(438309,1,304,1),
(438310,1,305,1),
(438311,1,306,1),
(438312,1,307,1),
(438313,1,308,1),
(438314,1,309,1),
(438315,1,310,1),
(438316,1,311,1),
(438317,1,322,1),
(438318,1,312,1),
(438319,1,313,1),
(438320,1,315,1),
(438321,1,317,1),
(438322,1,318,1),
(438323,1,320,1),
(438324,1,321,1),
(438325,1,400,1),
(438326,1,401,1),
(438327,1,402,1),
(438328,1,403,1),
(438329,1,404,1),
(438330,1,405,1),
(438331,1,406,1),
(438332,1,408,1),
(438333,1,409,1),
(438334,1,500,1),
(438335,1,501,1),
(438336,1,502,1),
(438337,1,503,1),
(438338,1,504,1),
(438339,1,507,1),
(438340,1,506,1),
(438341,1,505,1),
(438342,1,508,1),
(438343,1,509,1),
(438344,1,510,1),
(438345,1,511,1),
(438346,1,512,1),
(438347,1,514,1),
(438348,1,515,1),
(438349,1,516,1),
(438350,1,517,1),
(438351,1,518,1),
(438352,1,519,1),
(438353,1,520,1),
(438354,1,521,1),
(438355,1,522,1),
(438356,1,523,1),
(438357,1,524,1),
(438358,1,525,1),
(438359,1,526,1),
(438360,1,527,1),
(438361,1,528,1),
(438362,1,529,1),
(438363,1,530,1),
(438364,1,531,1),
(438365,1,532,1),
(438366,1,533,1),
(438367,1,534,1),
(438368,1,535,1),
(438369,1,537,1),
(438370,1,538,1),
(438371,1,536,1),
(438372,1,539,1),
(438373,1,605,1),
(438374,1,600,1),
(438375,1,603,1),
(438376,1,601,1),
(438377,1,602,1),
(438378,1,608,1),
(438379,1,609,1),
(438380,1,610,1),
(438381,1,612,1),
(438382,1,613,1),
(438383,1,700,1),
(438384,1,701,1),
(438385,1,702,1),
(438386,1,703,1),
(438387,1,704,1),
(438388,1,705,1),
(438389,1,706,1),
(438390,1,707,1),
(438391,1,708,1),
(438392,1,709,1),
(438393,1,710,1),
(438394,1,711,1),
(438395,1,712,1),
(438396,1,800,1),
(438397,1,801,1),
(438398,1,802,1),
(438399,1,803,1),
(438400,1,804,1),
(438401,1,807,1),
(438402,1,808,1),
(438403,1,809,1),
(438404,1,810,1),
(438405,1,811,1),
(438406,1,812,1),
(438407,1,900,1),
(438408,1,901,1),
(438409,1,902,1),
(438410,1,903,1),
(438411,1,1000,1),
(438412,1,1001,1),
(438413,1,1002,1),
(438414,1,1003,1),
(438415,1,1004,1),
(438416,1,1005,1),
(438417,1,1007,1),
(438418,1,1006,1),
(438419,1,1008,1),
(438420,1,1009,1),
(438421,1,1,1),
(438422,1,100,1),
(438423,1,101,1),
(438424,1,102,1),
(438425,1,103,1),
(438426,1,104,1),
(438427,1,105,1),
(438428,1,106,1),
(438429,1,109,1),
(438430,1,107,1),
(438431,1,108,1),
(438432,1,110,1),
(438433,1,200,1),
(438434,1,201,1),
(438435,1,202,1),
(438436,1,203,1),
(438437,1,204,1),
(438438,1,205,1),
(438439,1,206,1),
(438440,1,207,1),
(438441,1,208,1),
(438442,1,209,1),
(438443,1,210,1),
(438444,1,211,1),
(438445,1,300,1),
(438446,1,301,1),
(438447,1,302,1),
(438448,1,303,1),
(438449,1,304,1),
(438450,1,305,1),
(438451,1,306,1),
(438452,1,307,1),
(438453,1,308,1),
(438454,1,309,1),
(438455,1,310,1),
(438456,1,311,1),
(438457,1,322,1),
(438458,1,312,1),
(438459,1,313,1),
(438460,1,315,1),
(438461,1,317,1),
(438462,1,318,1),
(438463,1,320,1),
(438464,1,321,1),
(438465,1,400,1),
(438466,1,401,1),
(438467,1,402,1),
(438468,1,403,1),
(438469,1,404,1),
(438470,1,405,1),
(438471,1,406,1),
(438472,1,408,1),
(438473,1,409,1),
(438474,1,500,1),
(438475,1,501,1),
(438476,1,502,1),
(438477,1,503,1),
(438478,1,504,1),
(438479,1,507,1),
(438480,1,506,1),
(438481,1,505,1),
(438482,1,508,1),
(438483,1,509,1),
(438484,1,510,1),
(438485,1,511,1),
(438486,1,512,1),
(438487,1,514,1),
(438488,1,515,1),
(438489,1,516,1),
(438490,1,517,1),
(438491,1,518,1),
(438492,1,519,1),
(438493,1,520,1),
(438494,1,521,1),
(438495,1,522,1),
(438496,1,523,1),
(438497,1,524,1),
(438498,1,525,1),
(438499,1,526,1),
(438500,1,527,1),
(438501,1,528,1),
(438502,1,529,1),
(438503,1,530,1),
(438504,1,531,1),
(438505,1,532,1),
(438506,1,533,1),
(438507,1,534,1),
(438508,1,535,1),
(438509,1,537,1),
(438510,1,538,1),
(438511,1,536,1),
(438512,1,539,1),
(438513,1,605,1),
(438514,1,600,1),
(438515,1,603,1),
(438516,1,601,1),
(438517,1,602,1),
(438518,1,608,1),
(438519,1,609,1),
(438520,1,610,1),
(438521,1,612,1),
(438522,1,613,1),
(438523,1,700,1),
(438524,1,701,1),
(438525,1,702,1),
(438526,1,703,1),
(438527,1,704,1),
(438528,1,705,1),
(438529,1,706,1),
(438530,1,707,1),
(438531,1,708,1),
(438532,1,709,1),
(438533,1,710,1),
(438534,1,711,1),
(438535,1,712,1),
(438536,1,800,1),
(438537,1,801,1),
(438538,1,802,1),
(438539,1,803,1),
(438540,1,804,1),
(438541,1,807,1),
(438542,1,808,1),
(438543,1,809,1),
(438544,1,810,1),
(438545,1,811,1),
(438546,1,812,1),
(438547,1,900,1),
(438548,1,901,1),
(438549,1,902,1),
(438550,1,903,1),
(438551,1,1000,1),
(438552,1,1001,1),
(438553,1,1002,1),
(438554,1,1003,1),
(438555,1,1004,1),
(438556,1,1005,1),
(438557,1,1007,1),
(438558,1,1006,1),
(438559,1,1008,1),
(438560,1,1009,1),
(438561,1,1,1),
(438562,1,100,1),
(438563,1,101,1),
(438564,1,102,1),
(438565,1,103,1),
(438566,1,104,1),
(438567,1,105,1),
(438568,1,106,1),
(438569,1,109,1),
(438570,1,107,1),
(438571,1,108,1),
(438572,1,110,1),
(438573,1,200,1),
(438574,1,201,1),
(438575,1,202,1),
(438576,1,203,1),
(438577,1,204,1),
(438578,1,205,1),
(438579,1,206,1),
(438580,1,207,1),
(438581,1,208,1),
(438582,1,209,1),
(438583,1,210,1),
(438584,1,211,1),
(438585,1,300,1),
(438586,1,301,1),
(438587,1,302,1),
(438588,1,303,1),
(438589,1,304,1),
(438590,1,305,1),
(438591,1,306,1),
(438592,1,307,1),
(438593,1,308,1),
(438594,1,309,1),
(438595,1,310,1),
(438596,1,311,1),
(438597,1,322,1),
(438598,1,312,1),
(438599,1,313,1),
(438600,1,315,1),
(438601,1,317,1),
(438602,1,318,1),
(438603,1,320,1),
(438604,1,321,1),
(438605,1,400,1),
(438606,1,401,1),
(438607,1,402,1),
(438608,1,403,1),
(438609,1,404,1),
(438610,1,405,1),
(438611,1,406,1),
(438612,1,408,1),
(438613,1,409,1),
(438614,1,500,1),
(438615,1,501,1),
(438616,1,502,1),
(438617,1,503,1),
(438618,1,504,1),
(438619,1,507,1),
(438620,1,506,1),
(438621,1,505,1),
(438622,1,508,1),
(438623,1,509,1),
(438624,1,510,1),
(438625,1,511,1),
(438626,1,512,1),
(438627,1,514,1),
(438628,1,515,1),
(438629,1,516,1),
(438630,1,517,1),
(438631,1,518,1),
(438632,1,519,1),
(438633,1,520,1),
(438634,1,521,1),
(438635,1,522,1),
(438636,1,523,1),
(438637,1,524,1),
(438638,1,525,1),
(438639,1,526,1),
(438640,1,527,1),
(438641,1,528,1),
(438642,1,529,1),
(438643,1,530,1),
(438644,1,531,1),
(438645,1,532,1),
(438646,1,533,1),
(438647,1,534,1),
(438648,1,535,1),
(438649,1,537,1),
(438650,1,538,1),
(438651,1,536,1),
(438652,1,539,1),
(438653,1,605,1),
(438654,1,600,1),
(438655,1,603,1),
(438656,1,601,1),
(438657,1,602,1),
(438658,1,608,1),
(438659,1,609,1),
(438660,1,610,1),
(438661,1,612,1),
(438662,1,613,1),
(438663,1,700,1),
(438664,1,701,1),
(438665,1,702,1),
(438666,1,703,1),
(438667,1,704,1),
(438668,1,705,1),
(438669,1,706,1),
(438670,1,707,1),
(438671,1,708,1),
(438672,1,709,1),
(438673,1,710,1),
(438674,1,711,1),
(438675,1,712,1),
(438676,1,800,1),
(438677,1,801,1),
(438678,1,802,1),
(438679,1,803,1),
(438680,1,804,1),
(438681,1,807,1),
(438682,1,808,1),
(438683,1,809,1),
(438684,1,810,1),
(438685,1,811,1),
(438686,1,812,1),
(438687,1,900,1),
(438688,1,901,1),
(438689,1,902,1),
(438690,1,903,1),
(438691,1,1000,1),
(438692,1,1001,1),
(438693,1,1002,1),
(438694,1,1003,1),
(438695,1,1004,1),
(438696,1,1005,1),
(438697,1,1007,1),
(438698,1,1006,1),
(438699,1,1008,1),
(438700,1,1009,1),
(438701,1,1,1),
(438702,1,100,1),
(438703,1,101,1),
(438704,1,102,1),
(438705,1,103,1),
(438706,1,104,1),
(438707,1,105,1),
(438708,1,106,1),
(438709,1,109,1),
(438710,1,107,1),
(438711,1,108,1),
(438712,1,110,1),
(438713,1,200,1),
(438714,1,201,1),
(438715,1,202,1),
(438716,1,203,1),
(438717,1,204,1),
(438718,1,205,1),
(438719,1,206,1),
(438720,1,207,1),
(438721,1,208,1),
(438722,1,209,1),
(438723,1,210,1),
(438724,1,211,1),
(438725,1,300,1),
(438726,1,301,1),
(438727,1,302,1),
(438728,1,303,1),
(438729,1,304,1),
(438730,1,305,1),
(438731,1,306,1),
(438732,1,307,1),
(438733,1,308,1),
(438734,1,309,1),
(438735,1,310,1),
(438736,1,311,1),
(438737,1,322,1),
(438738,1,312,1),
(438739,1,313,1),
(438740,1,315,1),
(438741,1,317,1),
(438742,1,318,1),
(438743,1,320,1),
(438744,1,321,1),
(438745,1,400,1),
(438746,1,401,1),
(438747,1,402,1),
(438748,1,403,1),
(438749,1,404,1),
(438750,1,405,1),
(438751,1,406,1),
(438752,1,408,1),
(438753,1,409,1),
(438754,1,500,1),
(438755,1,501,1),
(438756,1,502,1),
(438757,1,503,1),
(438758,1,504,1),
(438759,1,507,1),
(438760,1,506,1),
(438761,1,505,1),
(438762,1,508,1),
(438763,1,509,1),
(438764,1,510,1),
(438765,1,511,1),
(438766,1,512,1),
(438767,1,514,1),
(438768,1,515,1),
(438769,1,516,1),
(438770,1,517,1),
(438771,1,518,1),
(438772,1,519,1),
(438773,1,520,1),
(438774,1,521,1),
(438775,1,522,1),
(438776,1,523,1),
(438777,1,524,1),
(438778,1,525,1),
(438779,1,526,1),
(438780,1,527,1),
(438781,1,528,1),
(438782,1,529,1),
(438783,1,530,1),
(438784,1,531,1),
(438785,1,532,1),
(438786,1,533,1),
(438787,1,534,1),
(438788,1,535,1),
(438789,1,537,1),
(438790,1,538,1),
(438791,1,536,1),
(438792,1,539,1),
(438793,1,605,1),
(438794,1,600,1),
(438795,1,603,1),
(438796,1,601,1),
(438797,1,602,1),
(438798,1,608,1),
(438799,1,609,1),
(438800,1,610,1),
(438801,1,612,1),
(438802,1,613,1),
(438803,1,700,1),
(438804,1,701,1),
(438805,1,702,1),
(438806,1,703,1),
(438807,1,704,1),
(438808,1,705,1),
(438809,1,706,1),
(438810,1,707,1),
(438811,1,708,1),
(438812,1,709,1),
(438813,1,710,1),
(438814,1,711,1),
(438815,1,712,1),
(438816,1,800,1),
(438817,1,801,1),
(438818,1,802,1),
(438819,1,803,1),
(438820,1,804,1),
(438821,1,807,1),
(438822,1,808,1),
(438823,1,809,1),
(438824,1,810,1),
(438825,1,811,1),
(438826,1,812,1),
(438827,1,900,1),
(438828,1,901,1),
(438829,1,902,1),
(438830,1,903,1),
(438831,1,1000,1),
(438832,1,1001,1),
(438833,1,1002,1),
(438834,1,1003,1),
(438835,1,1004,1),
(438836,1,1005,1),
(438837,1,1007,1),
(438838,1,1006,1),
(438839,1,1008,1),
(438840,1,1009,1),
(438877,4,100,1),
(438878,4,105,1),
(438879,4,107,1),
(438880,4,108,1),
(438881,4,109,1),
(438882,4,200,1),
(438883,4,201,1),
(438884,4,300,1),
(438885,4,303,1),
(438900,5,508,1),
(438901,5,510,1),
(438902,5,1203,1),
(438903,5,1204,1),
(438904,5,1205,1),
(438905,5,1206,1),
(438906,5,1207,1),
(438907,5,1208,1),
(438908,5,1209,1),
(438923,3,1203,1),
(438924,3,1204,1),
(438925,3,1206,1),
(438926,2,315,1),
(438927,2,500,1),
(438928,2,501,1),
(438929,2,502,1),
(438930,2,511,1),
(438931,2,1204,1),
(438932,2,1205,1),
(438933,2,1206,1);
/*!40000 ALTER TABLE `s_user_access` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_user_config`
--

DROP TABLE IF EXISTS `s_user_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_user_config` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_user` int(11) DEFAULT NULL,
  `f_settings` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_user_config`
--

LOCK TABLES `s_user_config` WRITE;
/*!40000 ALTER TABLE `s_user_config` DISABLE KEYS */;
INSERT INTO `s_user_config` (`f_id`, `f_user`, `f_settings`) VALUES (1,2,8),
(2,2,9);
/*!40000 ALTER TABLE `s_user_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_user_fingerprint`
--

DROP TABLE IF EXISTS `s_user_fingerprint`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_user_fingerprint` (
  `f_user` int(11) NOT NULL,
  `f_template` mediumblob NOT NULL,
  `f_size` int(11) NOT NULL,
  `f_updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`f_user`),
  CONSTRAINT `s_user_fingerprint_ibfk_1` FOREIGN KEY (`f_user`) REFERENCES `s_user` (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_user_fingerprint`
--

LOCK TABLES `s_user_fingerprint` WRITE;
/*!40000 ALTER TABLE `s_user_fingerprint` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_user_fingerprint` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_user_group`
--

DROP TABLE IF EXISTS `s_user_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_user_group` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `lu` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_user_group`
--

LOCK TABLES `s_user_group` WRITE;
/*!40000 ALTER TABLE `s_user_group` DISABLE KEYS */;
INSERT INTO `s_user_group` (`f_id`, `f_name`, `lu`, `f_data`) VALUES (1,'Administrator','2026-06-30 21:17:48','{\"f_count_working_time\":false,\"f_dep\":11,\"f_fixed\":10000,\"f_max\":12000,\"f_min\":0,\"f_owntotal\":0,\"f_skip_amount\":0,\"f_total\":0}'),
(2,'Մենեջեր','2026-11-22 15:59:56','{\"f_count_working_time\":false,\"f_dep\":0,\"f_fine_per_minute\":0,\"f_fixed\":10000,\"f_max\":0,\"f_maximum_fine_minutes\":0,\"f_min\":0,\"f_skip_amount\":-1,\"f_work_end_time\":\"18:00\",\"f_work_start_time\":\"09:00\"}'),
(3,'Sale limited','2026-05-20 08:31:12','{\"f_dep\":4,\"f_fixed\":1,\"f_max\":3,\"f_min\":2,\"f_owntotal\":6,\"f_total\":8}'),
(4,'Derdzak','2025-12-19 06:46:59',NULL),
(5,'Sale unlimited','2025-12-19 19:54:37',NULL),
(6,'Խոհարար','2026-05-24 19:00:09','{\"f_count_working_time\":false,\"f_dep\":1,\"f_fixed\":2000,\"f_max\":0,\"f_min\":0,\"f_skip_amount\":5000}'),
(7,'Մատուցող','2026-05-31 07:19:45','{\"f_count_working_time\":false,\"f_dep\":0,\"f_fixed\":0,\"f_max\":0,\"f_min\":0,\"f_skip_amount\":0}');
/*!40000 ALTER TABLE `s_user_group` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER s_user_group_trigger_bi 
BEFORE INSERT ON s_user_group
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER s_user_group_trigger_bu 
BEFORE UPDATE ON s_user_group
for each row BEGIN
set NEW.lu = CURRENT_TIMESTAMP();
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `s_user_photo`
--

DROP TABLE IF EXISTS `s_user_photo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_user_photo` (
  `f_id` int(11) NOT NULL,
  `f_data` mediumblob DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_user_photo`
--

LOCK TABLES `s_user_photo` WRITE;
/*!40000 ALTER TABLE `s_user_photo` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_user_photo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_user_state`
--

DROP TABLE IF EXISTS `s_user_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_user_state` (
  `f_id` int(11) NOT NULL DEFAULT 0,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_user_state`
--

LOCK TABLES `s_user_state` WRITE;
/*!40000 ALTER TABLE `s_user_state` DISABLE KEYS */;
INSERT INTO `s_user_state` (`f_id`, `f_name`) VALUES (1,'Աշխատող'),
(2,'Հեռացված');
/*!40000 ALTER TABLE `s_user_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_waiter_reports`
--

DROP TABLE IF EXISTS `s_waiter_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_waiter_reports` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_sql` text DEFAULT NULL,
  `f_logo` text DEFAULT NULL,
  `f_subtotal` tinytext DEFAULT NULL,
  `f_total` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_waiter_reports`
--

LOCK TABLES `s_waiter_reports` WRITE;
/*!40000 ALTER TABLE `s_waiter_reports` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_waiter_reports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_web_log`
--

DROP TABLE IF EXISTS `s_web_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_web_log` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_date` date DEFAULT curdate(),
  `f_time` time DEFAULT curtime(),
  `f_session` char(36) DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_path` tinytext DEFAULT NULL,
  `f_params` longtext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_web_log`
--

LOCK TABLES `s_web_log` WRITE;
/*!40000 ALTER TABLE `s_web_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_web_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `s_working_sessions`
--

DROP TABLE IF EXISTS `s_working_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `s_working_sessions` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_open` timestamp NOT NULL DEFAULT current_timestamp(),
  `f_close` timestamp NULL DEFAULT NULL,
  `f_host` tinytext DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `s_working_sessions`
--

LOCK TABLES `s_working_sessions` WRITE;
/*!40000 ALTER TABLE `s_working_sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `s_working_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_calc_queue`
--

DROP TABLE IF EXISTS `store_calc_queue`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_calc_queue` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_doc_store_out_id` char(36) DEFAULT NULL,
  `f_doc_sale_id` char(36) DEFAULT NULL,
  `f_row_sale_id` char(36) DEFAULT NULL,
  `f_store_id` int(11) DEFAULT NULL,
  `f_item_id` int(11) DEFAULT NULL,
  `f_qty` decimal(14,4) DEFAULT NULL,
  `f_status` int(11) DEFAULT 0,
  `f_create_date` datetime DEFAULT current_timestamp(),
  `f_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `calc_idx_item_store` (`f_item_id`,`f_store_id`,`f_status`),
  KEY `calc_idx_store_out` (`f_doc_store_out_id`),
  KEY `calc_idx_sale` (`f_doc_sale_id`),
  KEY `calc_idx_row_sale` (`f_row_sale_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_calc_queue`
--

LOCK TABLES `store_calc_queue` WRITE;
/*!40000 ALTER TABLE `store_calc_queue` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_calc_queue` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_document`
--

DROP TABLE IF EXISTS `store_document`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_document` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_user_id` char(16) DEFAULT NULL,
  `f_status` int(11) DEFAULT NULL,
  `f_doc_type` int(11) DEFAULT NULL,
  `f_doc_date` datetime DEFAULT NULL,
  `f_store_in` int(11) DEFAULT NULL,
  `f_store_out` int(11) DEFAULT NULL,
  `f_sum` decimal(14,2) DEFAULT NULL,
  `f_partner` int(11) DEFAULT NULL,
  `f_version` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_document`
--

LOCK TABLES `store_document` WRITE;
/*!40000 ALTER TABLE `store_document` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_document` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_inventory_document`
--

DROP TABLE IF EXISTS `store_inventory_document`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_inventory_document` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_date` datetime DEFAULT NULL,
  `f_store` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  `f_create_user` int(11) DEFAULT NULL,
  `f_create_date` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_inventory_document`
--

LOCK TABLES `store_inventory_document` WRITE;
/*!40000 ALTER TABLE `store_inventory_document` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_inventory_document` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_inventory_user`
--

DROP TABLE IF EXISTS `store_inventory_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_inventory_user` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_doc` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `f_item` int(11) DEFAULT NULL,
  `f_qty_sys` decimal(14,3) DEFAULT NULL,
  `f_qty_user` decimal(14,3) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_inventory_user`
--

LOCK TABLES `store_inventory_user` WRITE;
/*!40000 ALTER TABLE `store_inventory_user` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_inventory_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_job_progress`
--

DROP TABLE IF EXISTS `store_job_progress`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_job_progress` (
  `f_id` char(36) NOT NULL,
  `f_stage` varchar(16) NOT NULL DEFAULT '',
  `f_done` int(11) NOT NULL DEFAULT 0,
  `f_total` int(11) NOT NULL DEFAULT 0,
  `f_sub_done` int(11) NOT NULL DEFAULT 0,
  `f_sub_total` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`f_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_job_progress`
--

LOCK TABLES `store_job_progress` WRITE;
/*!40000 ALTER TABLE `store_job_progress` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_job_progress` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_moves`
--

DROP TABLE IF EXISTS `store_moves`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_moves` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_doc` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_doc_row_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_batch_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_store_id` int(11) DEFAULT NULL,
  `f_item_id` int(11) DEFAULT NULL,
  `f_qty_in` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `f_qty_out` decimal(14,4) NOT NULL DEFAULT 0.0000,
  `f_price` decimal(14,2) DEFAULT NULL,
  `f_total` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_move` (`f_store_id`,`f_item_id`),
  KEY `idx_batch` (`f_batch_id`),
  KEY `idx_doc_row` (`f_doc_row_id`),
  KEY `idx_moves_doc` (`f_doc`),
  KEY `idx_moves_doc_batch` (`f_doc`,`f_batch_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_moves`
--

LOCK TABLES `store_moves` WRITE;
/*!40000 ALTER TABLE `store_moves` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_moves` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_statuses`
--

DROP TABLE IF EXISTS `store_statuses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_statuses` (
  `f_id` int(11) NOT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_statuses`
--

LOCK TABLES `store_statuses` WRITE;
/*!40000 ALTER TABLE `store_statuses` DISABLE KEYS */;
INSERT INTO `store_statuses` (`f_id`) VALUES (0),
(1);
/*!40000 ALTER TABLE `store_statuses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_stock`
--

DROP TABLE IF EXISTS `store_stock`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_stock` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_doc` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_doc_row_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_batch_date` datetime DEFAULT NULL,
  `f_expiry_date` datetime DEFAULT NULL,
  `f_store_id` int(11) DEFAULT NULL,
  `f_item_id` int(11) DEFAULT NULL,
  `f_qty_in` decimal(14,4) NOT NULL,
  `f_qty_left` decimal(14,4) NOT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_fifo` (`f_store_id`,`f_item_id`,`f_qty_left`,`f_batch_date`),
  KEY `idx_stock_doc` (`f_doc`),
  KEY `idx_stock_item_date` (`f_store_id`,`f_item_id`,`f_batch_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_stock`
--

LOCK TABLES `store_stock` WRITE;
/*!40000 ALTER TABLE `store_stock` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_stock` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_types`
--

DROP TABLE IF EXISTS `store_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_types` (
  `f_id` int(11) NOT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_types`
--

LOCK TABLES `store_types` WRITE;
/*!40000 ALTER TABLE `store_types` DISABLE KEYS */;
INSERT INTO `store_types` (`f_id`) VALUES (1),
(2),
(3),
(4),
(5);
/*!40000 ALTER TABLE `store_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_user`
--

DROP TABLE IF EXISTS `store_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_user` (
  `f_id` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
  `f_doc` char(36) CHARACTER SET latin1 COLLATE latin1_general_ci DEFAULT NULL,
  `f_item_id` int(11) DEFAULT NULL,
  `f_qty` decimal(14,4) DEFAULT NULL,
  `f_price` decimal(14,2) DEFAULT NULL,
  `f_total` decimal(14,2) DEFAULT NULL,
  `f_comment` varchar(255) DEFAULT NULL,
  `f_row` int(11) DEFAULT NULL,
  `f_pack_item_id` int(11) DEFAULT NULL,
  `f_pack_qty` decimal(14,4) DEFAULT NULL,
  PRIMARY KEY (`f_id`),
  KEY `idx_doc` (`f_doc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_user`
--

LOCK TABLES `store_user` WRITE;
/*!40000 ALTER TABLE `store_user` DISABLE KEYS */;
/*!40000 ALTER TABLE `store_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_cache_tables`
--

DROP TABLE IF EXISTS `sys_cache_tables`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_cache_tables` (
  `f_name` varchar(128) NOT NULL,
  `f_sql` text DEFAULT NULL,
  PRIMARY KEY (`f_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_cache_tables`
--

LOCK TABLES `sys_cache_tables` WRITE;
/*!40000 ALTER TABLE `sys_cache_tables` DISABLE KEYS */;
INSERT INTO `sys_cache_tables` (`f_name`, `f_sql`) VALUES ('c_goods','select t.f_id as `Կոդ`, gg.f_name as `Խումբ`, t.f_name as `Անվանում`, u.f_name as `ՉՄ`, t.f_scancode as `Շտրիխ կոդ`, t.f_lastinputprice as `ՎԵրջին մուտքի գին`, t.f_complectout as `Կոմպլեկտի ելքի քանակ`\nfrom c_goods t\nleft join c_groups gg on gg.f_id=t.f_group \nleft join c_units as u on u.f_id=t.f_unit '),
('c_groups',NULL),
('c_partners',NULL),
('c_storages','select f_id as `Կոդ`, f_name as `Անվանում` from c_storages t'),
('c_units',NULL);
/*!40000 ALTER TABLE `sys_cache_tables` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_chat`
--

DROP TABLE IF EXISTS `sys_chat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_chat` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_state` int(11) DEFAULT NULL,
  `f_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_readed` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `f_userfrom` int(11) DEFAULT NULL,
  `f_userto` int(11) DEFAULT NULL,
  `f_body` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_body`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_chat`
--

LOCK TABLES `sys_chat` WRITE;
/*!40000 ALTER TABLE `sys_chat` DISABLE KEYS */;
INSERT INTO `sys_chat` (`f_id`, `f_state`, `f_created`, `f_readed`, `f_userfrom`, `f_userto`, `f_body`) VALUES (1,1,'2026-02-02 16:16:46','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.5.18.647\",\"debug\":true,\"enddate\":\"03\\/02\\/2026\",\"f_enddate\":\"2026-02-03\",\"f_fiscal\":0,\"f_goods\":7869,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":10,\"f_prepaidcard\":0,\"f_qty\":2,\"goods\":7869,\"goodsname\":\"SHat erkar anunov apranq jan 1981 09 05 055 555 220\",\"hostinfo\":\"home\",\"qty\":2,\"scancode\":\"1981\",\"sessionkey\":\"f6524dee-7827-4907-912d-276f32997cd3\",\"unit\":\"հատ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}'),
(2,1,'2026-02-02 18:21:39','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.5.19.656\",\"debug\":true,\"enddate\":\"03\\/02\\/2026\",\"f_enddate\":\"2026-02-03\",\"f_fiscal\":0,\"f_goods\":7869,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":0,\"f_prepaidcard\":0,\"f_qty\":1,\"goods\":7869,\"goodsname\":\"SHat erkar anunov apranq jan 1981 09 05 055 555 220\",\"hostinfo\":\"home\",\"qty\":1,\"scancode\":\"1981\",\"sessionkey\":\"465dd4c5-6a78-407e-811e-bd853ef2c236\",\"unit\":\"հատ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}'),
(3,1,'2026-02-02 18:22:09','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.5.19.656\",\"debug\":true,\"enddate\":\"03\\/02\\/2026\",\"f_enddate\":\"2026-02-03\",\"f_fiscal\":0,\"f_goods\":7869,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":0,\"f_prepaidcard\":0,\"f_qty\":1,\"goods\":7869,\"goodsname\":\"SHat erkar anunov apranq jan 1981 09 05 055 555 220\",\"hostinfo\":\"home\",\"qty\":1,\"scancode\":\"1981\",\"sessionkey\":\"465dd4c5-6a78-407e-811e-bd853ef2c236\",\"unit\":\"հատ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}'),
(4,1,'2026-02-02 18:56:42','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.5.19.656\",\"debug\":true,\"enddate\":\"03\\/02\\/2026\",\"f_enddate\":\"2026-02-03\",\"f_fiscal\":0,\"f_goods\":7869,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":0,\"f_prepaidcard\":0,\"f_qty\":1,\"goods\":7869,\"goodsname\":\"SHat erkar anunov apranq jan 1981 09 05 055 555 220\",\"hostinfo\":\"home\",\"qty\":1,\"scancode\":\"1981\",\"sessionkey\":\"20d579e2-8f24-4501-8954-b9ad28e1390e\",\"unit\":\"հատ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}'),
(5,1,'2026-02-02 18:58:27','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.5.19.658\",\"debug\":true,\"enddate\":\"03\\/02\\/2026\",\"f_enddate\":\"2026-02-03\",\"f_fiscal\":0,\"f_goods\":7869,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":0,\"f_prepaidcard\":0,\"f_qty\":1,\"goods\":7869,\"goodsname\":\"SHat erkar anunov apranq jan 1981 09 05 055 555 220\",\"hostinfo\":\"home\",\"qty\":1,\"scancode\":\"1981\",\"sessionkey\":\"7e97d957-d23f-448e-bb1a-daf726b36152\",\"unit\":\"հատ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}'),
(6,1,'2026-02-02 19:15:09','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.5.19.658\",\"debug\":true,\"enddate\":\"03\\/02\\/2026\",\"f_enddate\":\"2026-02-03\",\"f_fiscal\":0,\"f_goods\":7869,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":0,\"f_prepaidcard\":0,\"f_qty\":1,\"goods\":7869,\"goodsname\":\"SHat erkar anunov apranq jan 1981 09 05 055 555 220\",\"hostinfo\":\"home\",\"qty\":1,\"scancode\":\"1981\",\"sessionkey\":\"7e97d957-d23f-448e-bb1a-daf726b36152\",\"unit\":\"հատ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}'),
(7,1,'2026-02-02 19:36:21','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.5.19.662\",\"debug\":true,\"enddate\":\"03\\/02\\/2026\",\"f_enddate\":\"2026-02-03\",\"f_fiscal\":0,\"f_goods\":7869,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":0,\"f_prepaidcard\":0,\"f_qty\":1,\"goods\":7869,\"goodsname\":\"SHat erkar anunov apranq jan 1981 09 05 055 555 220\",\"hostinfo\":\"home\",\"qty\":1,\"scancode\":\"1981\",\"sessionkey\":\"6ab6569c-fb06-44b6-b1d4-0da0496e8902\",\"unit\":\"հատ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}'),
(8,1,'2026-02-14 13:21:33','0000-00-00 00:00:00',1,1,'{\"action\":1,\"app\":\"shop\",\"appversion\":\"1.6.26.834\",\"debug\":true,\"enddate\":\"15\\/02\\/2026\",\"f_enddate\":\"2026-02-15\",\"f_fiscal\":0,\"f_goods\":266,\"f_id\":0,\"f_message\":\"\",\"f_prepaid\":0,\"f_prepaidcard\":0,\"f_qty\":1,\"goods\":266,\"goodsname\":\"եվրոի 3.9*25 (633)\",\"hostinfo\":\"home\",\"qty\":1,\"scancode\":\"3019\",\"sessionkey\":\"b205f74a-c641-4624-8b7d-f6340c77b808\",\"unit\":\"կգ\",\"userfrom\":1,\"usermessage\":\"\",\"userto\":1}');
/*!40000 ALTER TABLE `sys_chat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_configs`
--

DROP TABLE IF EXISTS `sys_configs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_configs` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_type` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_configs`
--

LOCK TABLES `sys_configs` WRITE;
/*!40000 ALTER TABLE `sys_configs` DISABLE KEYS */;
/*!40000 ALTER TABLE `sys_configs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_configs_types`
--

DROP TABLE IF EXISTS `sys_configs_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_configs_types` (
  `f_id` int(11) NOT NULL,
  `f_name` tinytext DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_configs_types`
--

LOCK TABLES `sys_configs_types` WRITE;
/*!40000 ALTER TABLE `sys_configs_types` DISABLE KEYS */;
/*!40000 ALTER TABLE `sys_configs_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_data`
--

DROP TABLE IF EXISTS `sys_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_data` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_type` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_data`
--

LOCK TABLES `sys_data` WRITE;
/*!40000 ALTER TABLE `sys_data` DISABLE KEYS */;
INSERT INTO `sys_data` (`f_id`, `f_type`, `f_data`) VALUES (1,1,'{\"title\":\"Գույքագրման թերթիկ 2026-08-02\",\"created\":\"2026-08-02 19:44:03\",\"stores\":[{\"store_id\":0,\"store_name\":\"Բոլոր պահեստները\",\"items\":[{\"goods_id\":26424,\"code\":\"26424\",\"name\":\"ALO\",\"unit\":\"պարկ\",\"sku\":\"31265\"},{\"goods_id\":26423,\"code\":\"26423\",\"name\":\"Kilo\",\"unit\":\"հատ\",\"sku\":\"\"},{\"goods_id\":4,\"code\":\"4\",\"name\":\"Lahmajo farsh\",\"unit\":\"հատ\",\"sku\":\"\"},{\"goods_id\":825,\"code\":\"825\",\"name\":\"Աբսոլյուտ\",\"unit\":\"հատ\",\"sku\":\"825\"},{\"goods_id\":1037,\"code\":\"1037\",\"name\":\"Աղացաց սև բիբար\",\"unit\":\"տուփ\",\"sku\":\"1037\"},{\"goods_id\":24,\"code\":\"24\",\"name\":\"Լա պիցցա գառ 30\",\"unit\":\"հատ\",\"sku\":\"24\"},{\"goods_id\":578,\"code\":\"578\",\"name\":\"Լա պիցցա գար 20\",\"unit\":\"տուփ\",\"sku\":\"578\"},{\"goods_id\":25,\"code\":\"25\",\"name\":\"Լա պիցցա խոզ 35\",\"unit\":\"հատ\",\"sku\":\"25\"},{\"goods_id\":23,\"code\":\"23\",\"name\":\"Լա պիցցա պանիր 35\",\"unit\":\"հատ\",\"sku\":\"23\"},{\"goods_id\":312,\"code\":\"312\",\"name\":\"Լվացքի հեղուկ\",\"unit\":\"լ\",\"sku\":\"312\"},{\"goods_id\":15,\"code\":\"15\",\"name\":\"ԼՑՆՈՎԻ      ԳԱՐԵՋՈՒՐ      ԿԻԼԻԿԻԱ\",\"unit\":\"հատ\",\"sku\":\"AZ44444456\"},{\"goods_id\":419,\"code\":\"419\",\"name\":\"Խմոր\",\"unit\":\"հատ\",\"sku\":\"419\"},{\"goods_id\":320,\"code\":\"320\",\"name\":\"ՄԱՐՍ\",\"unit\":\"հատ\",\"sku\":\"4011100091108\"},{\"goods_id\":3,\"code\":\"3\",\"name\":\"Միս տավարի ֆիլե\",\"unit\":\"հատ\",\"sku\":\"\"},{\"goods_id\":891,\"code\":\"891\",\"name\":\"Պելմինիի ֆարշ\",\"unit\":\"շիշ\",\"sku\":\"891\"},{\"goods_id\":2,\"code\":\"2\",\"name\":\"Սոխ\",\"unit\":\"հատ\",\"sku\":\"\"},{\"goods_id\":824,\"code\":\"824\",\"name\":\"Ֆինլանդիա\",\"unit\":\"հատ\",\"sku\":\"824\"}]}]}');
/*!40000 ALTER TABLE `sys_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dayend`
--

DROP TABLE IF EXISTS `sys_dayend`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dayend` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_created` timestamp NOT NULL DEFAULT current_timestamp(),
  `f_date` date DEFAULT NULL,
  `f_hall` int(11) DEFAULT NULL,
  `f_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_data`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dayend`
--

LOCK TABLES `sys_dayend` WRITE;
/*!40000 ALTER TABLE `sys_dayend` DISABLE KEYS */;
/*!40000 ALTER TABLE `sys_dayend` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_json_config`
--

DROP TABLE IF EXISTS `sys_json_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_json_config` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_name` tinytext DEFAULT NULL,
  `f_config` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_config`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_json_config`
--

LOCK TABLES `sys_json_config` WRITE;
/*!40000 ALTER TABLE `sys_json_config` DISABLE KEYS */;
INSERT INTO `sys_json_config` (`f_id`, `f_name`, `f_config`) VALUES (1,'Main','{\"addhall\":\"\",\"availableoutstore\":[],\"cash_card_id\":0,\"cash_cash_id\":0,\"cashbox_id\":0,\"change_draft_date_to_current\":true,\"change_qty_return_items\":false,\"chatoperatoruserid\":0,\"chm_checkqty\":false,\"chm_completedorders\":false,\"chm_debts\":false,\"chm_draftsale\":false,\"chm_loaindggoods\":false,\"chm_neworder\":false,\"chm_orders\":false,\"chm_returngoods\":false,\"chm_saleoutconfirmation\":false,\"chm_storeinputcheck\":false,\"clear_sale_draft\":false,\"coincash_id\":0,\"companyaddress\":\"ԵՐԵՎԱՆ ԱՋԱՓՆՅԱԿ ԱՋԱՓՆՅԱԿ ԹԱՂԱՄԱՍ ՇԻՆԱՐԱՐՆԵՐԻ Փ. 6/1 28\",\"companybank\":\"Ինեկոբանկ\",\"companybankaccount\":\"2050032493361001\",\"companydata\":\"ՔՐԻՍՏԻՆԵ ԿՈՒԴՐՅԱՇՈՎԱ Անհատ ձեռնարկատեր  (ԱՁ)\",\"companyname\":\"ՔՐԻՍՏԻՆԵ ԿՈՒԴՐՅԱՇՈՎԱ Անհատ ձեռնարկատեր  (ԱՁ)\",\"companytin\":\"43509088\",\"copyfrom\":0,\"debug_mode\":true,\"debugmode\":true,\"default_hall\":0,\"default_hall_name\":\"\",\"default_menu\":0,\"denylogout\":false,\"discount_item_code\":0,\"first_page_title\":\"Main\",\"hall\":0,\"hide_revenue\":false,\"id\":1,\"menu\":0,\"officen_mode\":-1,\"prepaid_only_by_gift\":false,\"print_total_qty_goods\":false,\"receipt_printer\":\"\",\"receiptprinter\":\"\",\"remind_out_of_stock\":false,\"service_factor\":0,\"service_item_code\":0,\"servicefactor\":0,\"settings_name\":\"Main\",\"shop_autodiscount_card_number\":\"\",\"shop_hall_id\":0,\"shop_hall_name\":\"\",\"shop_max_days_of_history\":0,\"show_whosale_price\":false,\"smart_pictures\":false,\"storage\":0,\"store\":0,\"store_name\":\"\",\"table\":0,\"use_websocket\":true,\"waiter_server\":\"\"}'),
(2,'Sale','{\"addhall\":\"1\",\"availableoutstore\":[1,2],\"cash_card_id\":2,\"cash_cash_id\":1,\"cashbox_id\":1,\"change_draft_date_to_current\":false,\"change_qty_return_items\":true,\"chatoperatoruserid\":0,\"chm_checkqty\":true,\"chm_completedorders\":true,\"chm_debts\":true,\"chm_draftsale\":false,\"chm_loaindggoods\":true,\"chm_neworder\":true,\"chm_orders\":true,\"chm_returngoods\":true,\"chm_saleoutconfirmation\":true,\"chm_storeinputcheck\":false,\"clear_sale_draft\":true,\"coincash_id\":3,\"companyaddress\":\"\",\"companybank\":\"\",\"companybankaccount\":\"\",\"companydata\":\"\",\"companyname\":\"\",\"companytin\":\"\",\"copyfrom\":0,\"debug_mode\":true,\"debugmode\":true,\"default_hall\":0,\"default_hall_name\":\"\",\"default_menu\":1,\"denylogout\":false,\"discount_item_code\":3,\"first_page_title\":\"Sale\",\"hall\":1,\"hide_revenue\":false,\"id\":2,\"menu\":1,\"officen_mode\":-1,\"prepaid_only_by_gift\":false,\"print_total_qty_goods\":true,\"receipt_printer\":\"local\",\"receiptprinter\":\"local\",\"remind_out_of_stock\":false,\"service_factor\":0.1,\"service_item_code\":2,\"servicefactor\":0.1,\"settings_name\":\"Sale\",\"shop_autodiscount_card_number\":\"\",\"shop_hall_id\":0,\"shop_hall_name\":\"\",\"shop_max_days_of_history\":10,\"show_whosale_price\":false,\"smart_pictures\":true,\"storage\":1,\"store\":1,\"store_name\":\"Պահեստ\",\"table\":1,\"use_websocket\":true,\"waiter_server\":\"\"}'),
(3,'Planshet','{\"addhall\":\"\",\"availableoutstore\":[1,2],\"cash_card_id\":2,\"cash_cash_id\":1,\"cashbox_id\":1,\"change_draft_date_to_current\":false,\"change_qty_return_items\":true,\"chatoperatoruserid\":0,\"chm_checkqty\":false,\"chm_completedorders\":true,\"chm_debts\":false,\"chm_draftsale\":false,\"chm_loaindggoods\":true,\"chm_neworder\":true,\"chm_orders\":true,\"chm_returngoods\":false,\"chm_saleoutconfirmation\":false,\"chm_storeinputcheck\":false,\"clear_sale_draft\":false,\"coincash_id\":0,\"companyaddress\":\"\",\"companybank\":\"\",\"companybankaccount\":\"\",\"companydata\":\"\",\"companyname\":\"\",\"companytin\":\"\",\"debug_mode\":false,\"debugmode\":false,\"denylogout\":false,\"discount_item_code\":0,\"first_page_title\":\"Planshet\",\"hall\":0,\"hide_revenue\":false,\"id\":3,\"menu\":2,\"prepaid_only_by_gift\":false,\"print_total_qty_goods\":true,\"receiptprinter\":\"local\",\"remind_out_of_stock\":false,\"service_item_code\":0,\"servicefactor\":0,\"settings_name\":\"Planshet\",\"show_whosale_price\":false,\"smart_pictures\":true,\"storage\":1,\"store\":1,\"store_name\":\"Պահեստ\",\"table\":0,\"tax_dept\":\"2\",\"tax_ip\":\"192.168.10.12\",\"tax_op\":\"3\",\"tax_password\":\"11fghjfghfg\",\"tax_pin\":\"33\",\"tax_port\":\"1111\",\"use_websocket\":true,\"waiter_server\":\"\"}'),
(4,'qtech','{\"addhall\":\"1\",\"availableoutstore\":[],\"cash_card_id\":2,\"cash_cash_id\":1,\"cashbox_id\":1,\"change_draft_date_to_current\":false,\"change_qty_return_items\":false,\"chatoperatoruserid\":0,\"chm_checkqty\":false,\"chm_completedorders\":false,\"chm_debts\":false,\"chm_draftsale\":false,\"chm_loaindggoods\":false,\"chm_neworder\":false,\"chm_orders\":false,\"chm_returngoods\":false,\"chm_saleoutconfirmation\":false,\"chm_storeinputcheck\":false,\"clear_sale_draft\":true,\"coincash_id\":0,\"companyaddress\":\"\",\"companybank\":\"\",\"companybankaccount\":\"\",\"companydata\":\"\",\"companyname\":\"\",\"companytin\":\"\",\"debug_mode\":false,\"debugmode\":false,\"denylogout\":false,\"discount_item_code\":0,\"first_page_title\":\"qtech\",\"hall\":1,\"hide_revenue\":false,\"id\":4,\"menu\":1,\"prepaid_only_by_gift\":false,\"print_total_qty_goods\":false,\"receiptprinter\":\"\",\"remind_out_of_stock\":false,\"service_item_code\":0,\"servicefactor\":0,\"settings_name\":\"qtech\",\"shop_autodiscount_card_number\":\"\",\"show_whosale_price\":false,\"smart_pictures\":false,\"storage\":2,\"store\":2,\"store_name\":\"Sgop\",\"table\":1,\"tax_dept\":\"1\",\"tax_ip\":\"10.1.0.1\",\"tax_op\":\"3\",\"tax_password\":\"1234567\",\"tax_pin\":\"3\",\"tax_port\":\"1981\",\"use_websocket\":false,\"waiter_server\":\"\"}'),
(5,'CopyFrom','{\"addhall\":\"\",\"availableoutstore\":[],\"cash_card_id\":0,\"cash_cash_id\":0,\"cashbox_id\":0,\"change_draft_date_to_current\":false,\"change_qty_return_items\":false,\"chatoperatoruserid\":0,\"chm_checkqty\":false,\"chm_completedorders\":false,\"chm_debts\":false,\"chm_draftsale\":false,\"chm_loaindggoods\":false,\"chm_neworder\":false,\"chm_orders\":false,\"chm_returngoods\":false,\"chm_saleoutconfirmation\":false,\"chm_storeinputcheck\":false,\"clear_sale_draft\":false,\"coincash_id\":0,\"companyaddress\":\"\",\"companybank\":\"\",\"companybankaccount\":\"\",\"companydata\":\"\",\"companyname\":\"\",\"companytin\":\"\",\"copyfrom\":1,\"debug_mode\":false,\"debugmode\":false,\"default_hall\":0,\"default_hall_name\":\"\",\"denylogout\":false,\"discount_item_code\":0,\"first_page_title\":\"CopyFrom\",\"hall\":0,\"hide_revenue\":false,\"id\":5,\"menu\":0,\"prepaid_only_by_gift\":false,\"print_total_qty_goods\":false,\"receipt_printer\":\"\",\"receiptprinter\":\"\",\"remind_out_of_stock\":false,\"service_item_code\":0,\"servicefactor\":0,\"settings_name\":\"CopyFrom\",\"shop_autodiscount_card_number\":\"\",\"shop_hall_id\":0,\"shop_hall_name\":\"\",\"show_whosale_price\":false,\"smart_pictures\":false,\"storage\":0,\"store\":0,\"store_name\":\"\",\"table\":0,\"tax_dept\":\"\",\"tax_ip\":\"\",\"tax_op\":\"\",\"tax_password\":\"\",\"tax_pin\":\"\",\"tax_port\":\"\",\"use_websocket\":false,\"waiter_server\":\"\"}'),
(6,'Sale 15%','{\"addhall\":\"\",\"availableoutstore\":[1,2],\"cash_card_id\":1,\"cash_cash_id\":1,\"cashbox_id\":1,\"change_draft_date_to_current\":false,\"change_qty_return_items\":false,\"chatoperatoruserid\":0,\"chm_checkqty\":true,\"chm_completedorders\":true,\"chm_debts\":true,\"chm_draftsale\":false,\"chm_loaindggoods\":true,\"chm_neworder\":true,\"chm_orders\":true,\"chm_returngoods\":true,\"chm_saleoutconfirmation\":true,\"chm_storeinputcheck\":false,\"clear_sale_draft\":false,\"coincash_id\":0,\"companyaddress\":\"\",\"companybank\":\"\",\"companybankaccount\":\"\",\"companydata\":\"\",\"companyname\":\"\",\"companytin\":\"\",\"copyfrom\":0,\"debug_mode\":false,\"debugmode\":false,\"default_hall\":0,\"default_hall_name\":\"\",\"default_menu\":1,\"denylogout\":false,\"discount_item_code\":0,\"first_page_title\":\"Sale 15%\",\"hall\":0,\"hide_revenue\":false,\"id\":6,\"menu\":1,\"prepaid_only_by_gift\":false,\"print_total_qty_goods\":false,\"receipt_printer\":\"\",\"receiptprinter\":\"\",\"remind_out_of_stock\":false,\"service_factor\":0.15,\"service_item_code\":0,\"servicefactor\":0.15,\"settings_name\":\"Sale 15%\",\"shop_autodiscount_card_number\":\"\",\"shop_hall_id\":0,\"shop_hall_name\":\"\",\"shop_max_days_of_history\":0,\"show_whosale_price\":false,\"smart_pictures\":true,\"storage\":1,\"store\":1,\"store_name\":\"Պահեստ\",\"table\":0,\"tax_dept\":\"\",\"tax_external_pos\":\"false\",\"tax_ip\":\"\",\"tax_op\":\"\",\"tax_password\":\"\",\"tax_pin\":\"\",\"tax_port\":\"\",\"use_websocket\":true,\"waiter_server\":\"\"}');
/*!40000 ALTER TABLE `sys_json_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_mobile`
--

DROP TABLE IF EXISTS `sys_mobile`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_mobile` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_state` int(11) DEFAULT NULL,
  `f_order` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_order`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_mobile`
--

LOCK TABLES `sys_mobile` WRITE;
/*!40000 ALTER TABLE `sys_mobile` DISABLE KEYS */;
INSERT INTO `sys_mobile` (`f_id`, `f_state`, `f_order`) VALUES (1,1,'{\"action\":\"printservice\",\"id\":\"638fae87-bb3a-4549-9334-37365a5ace45\"}'),
(2,1,'{\"action\":\"printservice\",\"id\":\"e96b5306-8b88-45a7-8536-28184eaa57de\"}');
/*!40000 ALTER TABLE `sys_mobile` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_search_cache`
--

DROP TABLE IF EXISTS `sys_search_cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_search_cache` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_objecttype` int(11) DEFAULT NULL,
  `f_objectid` int(11) DEFAULT NULL,
  `f_text` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_search_cache`
--

LOCK TABLES `sys_search_cache` WRITE;
/*!40000 ALTER TABLE `sys_search_cache` DISABLE KEYS */;
/*!40000 ALTER TABLE `sys_search_cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_tasks`
--

DROP TABLE IF EXISTS `sys_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_tasks` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_parent` int(11) DEFAULT NULL,
  `f_user` int(11) DEFAULT NULL,
  `f_created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `f_body` text DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_tasks`
--

LOCK TABLES `sys_tasks` WRITE;
/*!40000 ALTER TABLE `sys_tasks` DISABLE KEYS */;
/*!40000 ALTER TABLE `sys_tasks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users_elina_day_end`
--

DROP TABLE IF EXISTS `users_elina_day_end`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users_elina_day_end` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_state` int(11) DEFAULT NULL,
  `f_date` date DEFAULT NULL,
  `f_hall` int(11) DEFAULT NULL,
  `f_prevday` float(12,0) DEFAULT NULL,
  `f_income` float(12,0) DEFAULT NULL,
  `f_inputother` float(12,0) DEFAULT NULL,
  `f_return` float(12,0) DEFAULT NULL,
  `f_sale` float(12,0) DEFAULT NULL,
  `f_output` float(12,0) DEFAULT NULL,
  `f_final` float(12,0) DEFAULT NULL,
  `f_check` float(12,0) DEFAULT NULL,
  `f_discount` float DEFAULT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users_elina_day_end`
--

LOCK TABLES `users_elina_day_end` WRITE;
/*!40000 ALTER TABLE `users_elina_day_end` DISABLE KEYS */;
/*!40000 ALTER TABLE `users_elina_day_end` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `workstations`
--

DROP TABLE IF EXISTS `workstations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `workstations` (
  `f_id` int(11) NOT NULL AUTO_INCREMENT,
  `f_type` int(11) DEFAULT NULL COMMENT '1 - waiter\r\n2 - smart\r\n3 - officen\r\n4 - shop',
  `f_station_account` tinytext DEFAULT NULL,
  `f_name` tinytext DEFAULT NULL,
  `f_config` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`f_config`)),
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `workstations`
--

LOCK TABLES `workstations` WRITE;
/*!40000 ALTER TABLE `workstations` DISABLE KEYS */;
INSERT INTO `workstations` (`f_id`, `f_type`, `f_station_account`, `f_name`, `f_config`) VALUES (2,1,'vasili','home','{\"allow_mix_all_payments\":true,\"bill_round_to\":100,\"cost_depend_on_service_and_discount\":true,\"customer_notification\":false,\"dlgsearchmenu_hsection_size\":240,\"dlgsearchmenu_vsection_size\":100,\"do_not_print_customer_on_receipt\":false,\"f_default_hall_id\":1,\"f_default_store_id\":1,\"f_fiscal_machine_id\":1,\"f_payment_types\":[1],\"newlook\":false,\"precheck_printer\":\"local\",\"print_final_receipt\":true,\"print_precheck\":true,\"receipt_no_discount_hint\":true,\"receipt_no_service_hint\":true,\"receipt_no_table\":true,\"receipt_phone\":\"+374 (33) 55-99-00\",\"receipt_policy\":\"Ես հաստատում եմ, որ իրերը հանձնելու պահին առկա վնասվածքները և թերությունները հայտնաբերվել և արձանագրվել են իմ և ծառայություն մատուցողի կողմից։ Ընդունում եմ, որ նշված վնասվածքները եղել են մինչև հանձնելը, և դրանց համար ծառայություն մատուցողը պատասխանատվություն չի կրում։\",\"recent_dishes_minutes\":40,\"setup_buttons\":{\"dlgface_disable_btnguests\":false,\"dlgface_disable_btninprogress\":false,\"dlgface_disable_btnmyorders\":false,\"dlgface_disable_btnnormalview\":false,\"dlgface_disable_preorders\":false,\"dglorder_disable_btntransfertable\":false,\"dlgorder_disable_btnactivate_preorder\":false,\"dlgorder_disable_btnanyqty\":false,\"dlgorder_disable_btnbackgroup\":false,\"dlgorder_disable_btnchangemenu\":false,\"dlgorder_disable_btnchangestaff\":false,\"dlgorder_disable_btndeliveryamount\":false,\"dlgorder_disable_btndiscount\":false,\"dlgorder_disable_btngroupselect\":false,\"dlgorder_disable_btnpackage\":false,\"dlgorder_disable_btnpart1\":false,\"dlgorder_disable_btnpart2\":false,\"dlgorder_disable_btnpart3\":false,\"dlgorder_disable_btnpartfavorite\":false,\"dlgorder_disable_btnpreorder_datetime\":false,\"dlgorder_disable_btnprepaid\":false,\"dlgorder_disable_btnreceiptlanguage\":false,\"dlgorder_disable_btnshowcustomerdisplay\":false,\"dlgorder_disable_btnshowhideremoved\":false,\"dlgorder_disable_btnservice\":false,\"dlgorder_disable_btnsit\":false,\"dlgorder_disable_btnstoplistmode\":false,\"dlgorder_disable_btntransferdishes\":false,\"payment_button_1\":false,\"payment_button_2\":false,\"payment_button_3\":false,\"payment_button_4\":false,\"payment_button_5\":false,\"payment_button_6\":false,\"payment_button_7\":false,\"payment_button_8\":false,\"payment_button_9\":false},\"f_cashbox_id\":1}'),
(4,5,'common','common','{\"bistro\":false,\"dont_allow_negative_remains\":false,\"f_accumulate_card_pattern\":\"1111\",\"f_auto_fiscal\":true,\"f_collection_cashbox_id\":0,\"f_discount_card_pattern\":\"0000\",\"f_present_card_pattern\":\"2211\",\"f_quick_debt_partner_id\":3,\"f_scale_dir\":\"\",\"f_scale_pattern\":\"22\",\"input_cashbox_amount_before_close\":true,\"newlook\":false,\"print_paper_width\":5,\"print_server\":\"\"}'),
(5,4,'vasili','home','{\"arcus_address\":\"127.0.0.1\",\"arcus_key\":\"893140ab-f4b7-4ea7-b6f1-d64cd3fe5559\",\"arcus_port\":82,\"f_cashbox_id\":1,\"f_default_hall_id\":1,\"f_default_store_id\":1,\"f_fiscal_machine_id\":2,\"receipt_no_discount_hint\":true,\"receipt_no_service_hint\":true,\"receipt_no_table\":true,\"receipt_phone\":\"+374 (33) 55-99-00\",\"receipt_printer\":\"local\",\"f_default_table_id\":1,\"f_precheck_font_size\":16,\"f_precheck_margins\":5}'),
(6,4,'webapi','webapi','{\"arcus_address\":\"127.0.0.1\",\"arcus_key\":\"893140ab-f4b7-4ea7-b6f1-d64cd3fe5559\",\"arcus_port\":82,\"f_cashbox_id\":1,\"f_default_hall_id\":1,\"f_default_store_id\":1,\"f_fiscal_machine_id\":2,\"receipt_no_discount_hint\":true,\"receipt_no_service_hint\":true,\"receipt_no_table\":true,\"receipt_phone\":\"+374 (33) 55-99-00\",\"receipt_printer\":\"local\",\"f_default_table_id\":1,\"f_precheck_font_size\":16,\"f_precheck_margins\":5}'),
(8,1,'mobile','localhost','{\"f_cashbox_id\":1,\"f_default_hall_id\":1,\"f_fiscal_machine_id\":1,\"f_default_store_id\":1,\"receipt_phone\":\"\",\"precheck_printer\":\"\",\"receipt_no_table\":false,\"receipt_no_service_hint\":false,\"receipt_policy\":\"\",\"receipt_no_discount_hint\":false,\"dlgsearchmenu_hsection_size\":240,\"dlgsearchmenu_vsection_size\":100,\"cost_depend_on_service_and_discount\":false,\"bill_round_to\":100,\"do_not_print_customer_on_receipt\":false,\"customer_notification\":false,\"allow_mix_all_payments\":false,\"recent_dishes_minutes\":40,\"setup_buttons\":{\"dlgface_disable_btnguests\":false,\"dlgface_disable_btninprogress\":false,\"dlgface_disable_btnmyorders\":false,\"dlgface_disable_btnnormalview\":false,\"dlgface_disable_preorders\":false,\"dglorder_disable_btntransfertable\":false,\"dlgorder_disable_btnactivate_preorder\":false,\"dlgorder_disable_btnanyqty\":false,\"dlgorder_disable_btnbackgroup\":false,\"dlgorder_disable_btnchangemenu\":false,\"dlgorder_disable_btnchangestaff\":false,\"dlgorder_disable_btndeliveryamount\":false,\"dlgorder_disable_btndiscount\":false,\"dlgorder_disable_btngroupselect\":false,\"dlgorder_disable_btnpackage\":false,\"dlgorder_disable_btnpart1\":false,\"dlgorder_disable_btnpart2\":false,\"dlgorder_disable_btnpart3\":false,\"dlgorder_disable_btnpartfavorite\":false,\"dlgorder_disable_btnpreorder_datetime\":false,\"dlgorder_disable_btnprepaid\":false,\"dlgorder_disable_btnreceiptlanguage\":false,\"dlgorder_disable_btnshowcustomerdisplay\":false,\"dlgorder_disable_btnshowhideremoved\":false,\"dlgorder_disable_btnservice\":false,\"dlgorder_disable_btnsit\":false,\"dlgorder_disable_btnstoplistmode\":false,\"dlgorder_disable_btntransferdishes\":false,\"payment_button_1\":false,\"payment_button_2\":false,\"payment_button_3\":false,\"payment_button_4\":false,\"payment_button_5\":false,\"payment_button_6\":false,\"payment_button_7\":false,\"payment_button_8\":false,\"payment_button_9\":false}}');
/*!40000 ALTER TABLE `workstations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `workstations_type`
--

DROP TABLE IF EXISTS `workstations_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `workstations_type` (
  `f_id` int(11) NOT NULL,
  PRIMARY KEY (`f_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `workstations_type`
--

LOCK TABLES `workstations_type` WRITE;
/*!40000 ALTER TABLE `workstations_type` DISABLE KEYS */;
INSERT INTO `workstations_type` (`f_id`) VALUES (1),
(2),
(3),
(4);
/*!40000 ALTER TABLE `workstations_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'picassoseed'
--

--
-- Dumping routines for database 'picassoseed'
--
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `datetime_fmt` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `datetime_fmt`(d DATETIME, mode INT) RETURNS varchar(20) CHARSET utf8mb4 COLLATE utf8mb4_general_ci
    DETERMINISTIC
BEGIN
        RETURN CASE
            WHEN mode = 1 THEN DATE_FORMAT(d, '%d/%m/%Y')
            WHEN mode = 2 THEN DATE_FORMAT(d, '%H:%i')
            ELSE DATE_FORMAT(d, '%d/%m/%Y %H:%i')
        END;
    END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `date_fmt` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `date_fmt`(d DATETIME) RETURNS varchar(10) CHARSET utf8mb4 COLLATE utf8mb4_general_ci
    DETERMINISTIC
BEGIN
        RETURN DATE_FORMAT(d, '%d/%m/%Y');
    END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `money_fmt` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `money_fmt`(val DECIMAL(12,2)) RETURNS varchar(32) CHARSET utf8mb4 COLLATE utf8mb4_general_ci
    DETERMINISTIC
BEGIN
    RETURN TRIM(TRAILING '.00' FROM FORMAT(val, 2));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_bill_info` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_bill_info`(`params` JSON
) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
DECLARE id CHAR(36) CHARACTER SET LATIN1 COLLATE LATIN1_GENERAL_CI;
SELECT JSON_VALUE(params, '$.id') INTO id;

SELECT f_config INTO @config FROM s_config WHERE f_name='Sale';

select json_arrayagg(JSON_OBJECT('f_en', f_en, 'f_am', f_am, 'f_ru', f_ru)) INTO @translator from s_translator;

SELECT JSON_OBJECT(
	'f_id', id,
	'f_prefix', h.f_prefix,
	'f_hallid', h.f_hallid,
	'f_currentstaffname', concat_ws(' ', left(u.f_last, 1), '.', u.f_first),
	'f_tablename', t.f_name,
	'f_hallname', hl.f_name,
	'f_amounttotal', h.f_amounttotal, 
	'f_amountcash', h.f_amountcash,
	'f_amountcard', h.f_amountcard,
	'f_amountidram', h.f_amountidram,
	'f_amountbank', h.f_amountbank,
	'f_amounttelcell', h.f_amountTelcell,
	'f_amountpayx', h.f_amountPayX,
	'f_amountservice', h.f_amountservice,
	'f_servicefactor', h.f_servicefactor,
	'f_discountfactor', h.f_discountfactor,
	'f_amountdiscount', h.f_amountdiscount,
	'f_state', h.f_state,
	'f_print', h.f_print,
	'f_comment', h.f_comment) 
	
	INTO @header
	FROM o_header h
	left join h_tables t on t.f_id=h.f_table 
	left join h_halls hl on hl.f_id=t.f_hall 
	LEFT join s_user u on u.f_id=h.f_currentstaff
	WHERE h.f_id=id;
	
SELECT JSON_merge(f_in, f_out) INTO @fiscal FROM o_tax_log WHERE f_state=1 AND f_order=id;

SELECT json_arrayagg(JSON_OBJECT(
	'f_name_am', d.f_name, 
	'f_name_ru', dt.f_ru,
	'f_name_en', dt.f_en,
	'f_adgt', if (length(coalesce(d.f_adgt, '')) > 0, d.f_adgt, p.f_adgcode) , 
   'f_qty1', b.f_qty1, 
   'f_qty2', b.f_qty2,
	'f_price', b.f_price, 
	'f_discount', b.f_discount, 
	'f_canservice', b.f_canservice, 
	'f_candiscount', b.f_candiscount,
	'f_state', b.f_state,
	'f_hourlypayment', d.f_hourlypayment,
	'f_extra', d.f_extra,
	'f_comment', b.f_comment,
	'f_total', b.f_total,
	'f_taxdept', p.f_taxdept, 
	'f_id', cast(d.f_id AS VARCHAR(32)) )) 
                      
	INTO @dishes
   from o_body b 
   left join d_dish d on d.f_id=b.f_dish 
   left join d_part2 p on p.f_id=d.f_part 
   left join d_translator dt on dt.f_id=d.f_id
   left join o_header o on o.f_id=b.f_header 
   WHERE b.f_state=1 and o.f_id=id;
   
SELECT JSON_OBJECT('carnumber', f_govnumber) INTO @car FROM b_car WHERE f_id=id;

RETURN JSON_OBJECT('status', 1, 'data', JSON_OBJECT(
	'config', JSON_DETAILED(@config), 
	'translator', JSON_DETAILED(@translator),
	'dishes', JSON_DETAILED(@dishes),
	'header', JSON_DETAILED(@header),
	'car', JSON_DETAILED(@car),
	'fiscal', JSON_DETAILED(@fiscal)));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_check_goods_qty` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_check_goods_qty`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
	
	DECLARE store INT DEFAULT JSON_VALUE(params, '$.store');
	DECLARE goods INT DEFAULT JSON_VALUE(params, '$.goods');
	DECLARE qty DECIMAL(14,2) default JSON_VALUE(params, '$.qty');
	select sum(f_qty) into @store_qty from a_store_sale a where f_store=store and f_goods=goods;
	select coalesce(sum(f_qty), 0) into @reserve_qty from a_store_reserve where f_state=1 and f_store=store and f_goods=goods;
	SELECT SUM(f_qty) INTO @draft_qty FROM o_draft_sale_body WHERE f_store=store AND f_goods=goods AND f_state=1;
	select @store_qty - @reserve_qty - COALESCE(@draft_qty, 0) - qty + JSON_VALUE(params, '$.oldqty') into @f_qty;
	if (@f_qty<0 OR @f_qty IS NULL) then
			RETURN JSON_OBJECT('status', 0, 'data', CONCAT_WS(' ', 'Բացասական քանակ', @f_qty, '\r\n', 'Ամրագրված', @reserve_qty, '\r\nՍևագրում', @draft_qty - JSON_VALUE(params, '$.oldqty')));
	END if;
	RETURN JSON_OBJECT('status', 1, 'storeqty', CAST(@f_qty + qty AS DECIMAL));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_create_cashdoc` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_create_cashdoc`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN

DECLARE cashdoc CHAR(36) COLLATE LATIN1_GENERAL_CI;
SET cashdoc = JSON_VALUE(params, '$.f_id');
if (cashdoc IS NULL) then
	SELECT UUID() INTO cashdoc;
ELSE 
	SELECT sf_remove_cashdoc(cashdoc) INTO @tmp;
END if;
INSERT INTO a_header (f_id, f_type, f_state, f_date, f_operator, f_currency, f_comment, f_amount) 
VALUES (cashdoc, 5, 1, JSON_VALUE(params, '$.f_date'), JSON_VALUE(params, '$.f_operator'), JSON_VALUE(params, '$.f_currency'), JSON_VALUE(params, '$.f_comment'), JSON_VALUE(params, '$.f_amount'));
INSERT INTO a_header_cash (f_id, f_cashin, f_cashout) VALUES (cashdoc, JSON_VALUE(params, '$.f_cashin'), JSON_VALUE(params, '$.f_cashout'));
if (coalesce(JSON_VALUE(params, '$.f_cashin'), 0)>0) then
	INSERT INTO e_cash (f_id, f_header, f_cash, f_sign, f_remarks, f_amount, f_row) VALUES (UUID(), cashdoc, JSON_VALUE(params, '$.f_cashin'), 1, JSON_VALUE(params, '$.f_purpose'), JSON_VALUE(params, '$.f_amount'), 0);
END if;
if (COALESCE(JSON_VALUE(params, '$.f_cashout'), 0)>0) then
	INSERT INTO e_cash (f_id, f_header, f_cash, f_sign, f_remarks, f_amount, f_row) VALUES (UUID(), cashdoc, JSON_VALUE(params, '$.f_cashout'), -1, JSON_VALUE(params, '$.f_purpose'), JSON_VALUE(params, '$.f_amount'), 0);
END if;
RETURN JSON_OBJECT('status', 1, 'cashdoc', cashdoc);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_create_dish` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_create_dish`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
RETURN JSON_OBJECT('a', '');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_create_message` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_create_message`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
INSERT INTO s_notifications (f_created, f_message) VALUES (CURRENT_TIMESTAMP, params);
RETURN JSON_OBJECT('status', 1, 'data', 'Success');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_create_order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_create_order`(`params` JSON
) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN

DECLARE table_id INTEGER DEFAULT JSON_VALUE(params, '$.f_table');
DECLARE hall_id INTEGER;
DECLARE hall_prefix CHAR(8);
DECLARE hall_counter INTEGER;
DECLARE user_id INTEGER DEFAULT JSON_VALUE(params, '$.f_staff');
DECLARE id CHAR(36)  COLLATE latin1_general_ci;
DECLARE state_id INT DEFAULT JSON_VALUE(params, '$.f_state');

DECLARE cash DECIMAL(14,2) DEFAULT COALESCE(JSON_VALUE(params, '$.order.f_amountcash'), 0);
DECLARE card decimal(14,2) DEFAULT COALESCE(JSON_VALUE(params, '$.order.f_amountcard'), 0);
DECLARE idram DECIMAL(14,2) DEFAULT COALESCE(JSON_VALUE(params, '$.order.f_amountidram'), 0);

SELECT FALSE into @isnew;
set id = JSON_VALUE(params, '$.order.f_id');
if (id IS NULL) then
	SET id = UUID();
	SELECT TRUE INTO @isnew;
END if;


if (table_id IS NULL) then
SELECT f_id INTO table_id FROM h_tables WHERE f_hall=1 AND f_id NOT IN (SELECT f_table FROM o_header WHERE f_state=1) LIMIT 1;
END if ;


if (table_id IS NULL) then
set table_id = 1;
SET state_id = 5;
END if;
SET state_id=5;

SELECT f_hall INTO hall_id FROM h_tables WHERE f_id=table_id;


SELECT t.f_hall, h.f_prefix, h.f_counter+1 
	into hall_id, hall_prefix, hall_counter
	FROM h_tables t 
	INNER JOIN h_halls h ON h.f_id=t.f_hall
	WHERE t.f_id=table_id
	FOR update;
UPDATE h_halls SET f_counter=hall_counter WHERE f_id=hall_id;

SELECT json_unquote(JSON_EXTRACT(params, '$.order')) INTO @ord;
INSERT INTO o_header (f_id, f_state, f_hall, f_table, f_prefix, f_hallid, 
	f_dateopen, f_timeopen, f_dateclose, f_timeclose, f_datecash, 
	f_cashier, f_staff, f_print, f_comment, 
	f_amounttotal, f_amountcash, f_amountcard, f_amountbank, f_amountcredit, f_amountidram, f_amounttelcell, f_amountpayx, f_amountdebt, f_amountother,
	f_amountservice, f_amountdiscount, f_servicefactor, f_discountfactor, 
	f_creditcardid, f_otherid, f_shift, f_source, f_saletype, f_partner, f_currentstaff,
	f_guests, f_precheck, f_cash, f_change, f_hotel, f_currency, f_taxpayertin, f_working_session)
	VALUES (
	id, COALESCE(state_id, 1), hall_id, table_id, hall_prefix, hall_counter, 
	CURRENT_DATE(), CURRENT_TIME(), CURRENT_DATE(), CURRENT_TIME(), CURRENT_DATE(),
	user_id, user_id, 0, '',
	0,JSON_VALUE(@ord, '$.f_amountcash'),JSON_VALUE(@ord, '$.f_amountcard'),0,0,JSON_VALUE(@ord, '$.f_amountidram'),0,0,0,0,
	0,0,0,0,
	
	0,0,0,1,1,0,user_id,
	0,0,0,0,0,1,'', JSON_VALUE(params, '$.f_working_session'))
	ON DUPLICATE KEY UPDATE 
		f_amountcash=JSON_VALUE(@ord, '$.f_amountcash'),
		f_amountcard=JSON_VALUE(@ord, '$.f_amountcard'),
		f_amountidram=JSON_VALUE(@ord, '$.f_amountidram');
	
if (@isnew) then
	INSERT INTO o_header_options (f_id) VALUES (id);
	INSERT INTO o_tax (f_id) VALUES (id);
	INSERT INTO o_pay_cl (f_id) VALUES (id);
	INSERT INTO o_pay_room (f_id) VALUES (id);
	INSERT INTO o_header_flags (f_id) VALUES (id);
	INSERT INTO o_payment (f_id) VALUES (id);
	INSERT INTO o_preorder (f_id) VALUES (id);
	INSERT INTO o_header_hotel (f_id) VALUES (id);
	INSERT INTO b_car (f_id, f_govnumber) VALUES (id, JSON_VALUE(params,'$.car_number'));
	INSERT INTO o_header_progress (f_id, f_state, f_washtime, f_drytime, f_freeparking) VALUES (id, 1, 30, 30, 60);
END if;


DELETE FROM o_body WHERE f_header=id;
SELECT JSON_extract(params, '$.items') INTO @items;
SET @i = 0;
while @i < JSON_LENGTH(@items) DO
	
	SET @bodyid = UUID();
	SELECT JSON_EXTRACT(@items, CONCAT('$[', @i, ']')) INTO @item;
	
	
	if (@i = 0) then 
		UPDATE o_header_progress SET f_washtime=JSON_VALUE(@item, '$.f_cookingtime')/2, f_drytime=JSON_VALUE(@item, '$.f_cookingtime')/2 WHERE f_id=id;
	END if;
	
	INSERT INTO o_body (f_id, f_header, f_state, f_dish, f_qty1, f_qty2, f_price, f_service, f_discount, f_total,
	f_store, f_print1, f_print2) 
	VALUES 
	(@bodyid, id, 1, JSON_VALUE(@item, '$.f_dish'), JSON_VALUE(@item, '$.f_qty'), 0, JSON_VALUE(@item, '$.f_price'), 
	COALESCE(JSON_VALUE(@item, '$.f_service'), 0), COALESCE(JSON_VALUE(@item, '$.f_discount'), 0), 0,
	COALESCE(JSON_VALUE(@item, '$.f_store'), 1), JSON_VALUE(@item, '$.f_print1'), JSON_VALUE(@item, '$.f_print2'));
	UPDATE o_body SET f_total=f_qty1*f_price WHERE f_id=@bodyid;
	SET @i = @i + 1;
END while;

UPDATE o_header SET f_amounttotal=(SELECT SUM(f_qty1*f_price) FROM o_body WHERE f_header=id) WHERE f_id=id;



RETURN JSON_OBJECT('status', 1, 'data', id,'hallid', CONCAT(hall_prefix,hall_counter));

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_get_messages` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_get_messages`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
DECLARE printer VARCHAR(64) DEFAULT JSON_VALUE(params, '$.f_destination');
SELECT json_arrayagg(JSON_OBJECT('f_id', n.f_id, 'f_data', n.f_message))
INTO @messages
FROM s_notifications  n
WHERE f_destination=printer AND f_delivered IS NULL;
RETURN JSON_OBJECT('status', 1, 'data', JSON_DETAILED(@messages));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_get_process_list` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_get_process_list`(`params` JSON
) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
SELECT coalesce(json_arrayagg(
JSON_OBJECT('f_id', o.f_id, 
'progress', ohp.f_state, 
'f_state', o.f_state, 
'f_washdate', ohp.f_startwash,
'f_washtime', ohp.f_washtime,
'f_drydate', ohp.f_startdry,
'f_drytime', ohp.f_drytime,
'f_parkingdate', ohp.f_parking,
'f_parkingtime', ohp.f_freeparking,
'f_table', o.f_table, 
'f_tablename', t.f_name, 
'f_items', i.f_items,
'f_carnumber', coalesce(c.f_govnumber, ''), 
'f_amounttotal', o.f_amounttotal,
'f_amountcash', o.f_amountcash,
'f_amountcard', o.f_amountcard,
'f_amountidram', o.f_amountidram) ORDER BY ohp.f_state, o.f_dateopen DESC, o.f_timeopen desc
), JSON_ARRAY()) INTO @result1
FROM o_header_progress ohp
LEFT JOIN o_header o ON ohp.f_id=o.f_id
LEFT JOIN h_tables t ON t.f_id=o.f_table
LEFT JOIN b_car c ON c.f_id=o.f_id
LEFT JOIN (SELECT b.f_header, COALESCE(json_arrayagg(JSON_OBJECT('f_id', b.f_id, 'f_part1name', p1.f_name, 'f_part2name', p2.f_name, 'f_dishname', d.f_name, 
'f_cookingtime', bp.f_cookingtime, 'f_begin', bp.f_begin)), JSON_ARRAY()) AS f_items
FROM o_body b
LEFT JOIN o_body_process bp ON bp.f_id=b.f_id
LEFT JOIN d_dish d ON d.f_id=b.f_dish
LEFT JOIN d_part2 p2 ON p2.f_id=d.f_part
LEFT JOIN d_part1 p1 ON p1.f_id=p2.f_part
LEFT JOIN o_header o ON o.f_id=b.f_header 
GROUP BY 1) i ON i.f_header=o.f_id
WHERE ohp.f_state BETWEEN 1 AND 5;

SELECT coalesce(json_arrayagg(
JSON_OBJECT('f_id', o.f_id, 
'progress', ohp.f_state, 
'f_state', o.f_state, 
'f_washdate', ohp.f_startwash,
'f_washtime', ohp.f_washtime,
'f_drydate', ohp.f_startdry,
'f_drytime', ohp.f_drytime,
'f_parkingdate', ohp.f_parking,
'f_parkingtime', ohp.f_freeparking,
'f_table', o.f_table, 
'f_tablename', t.f_name, 
'f_items', i.f_items,
'f_carnumber', coalesce(c.f_govnumber, ''), 
'f_amounttotal', o.f_amounttotal,
'f_amountcash', o.f_amountcash,
'f_amountcard', o.f_amountcard,
'f_amountidram', o.f_amountidram) ORDER BY ohp.f_state, o.f_dateopen DESC, o.f_timeopen asc
), JSON_ARRAY()) INTO @result2
FROM o_header o
LEFT JOIN o_header_progress ohp ON ohp.f_id=o.f_id
LEFT JOIN h_tables t ON t.f_id=o.f_table
LEFT JOIN b_car c ON c.f_id=o.f_id
LEFT JOIN (SELECT b.f_header, COALESCE(json_arrayagg(JSON_OBJECT('f_id', b.f_id,'f_part1name', p1.f_name, 'f_part2name', p2.f_name, 'f_dishname', d.f_name, 
'f_cookingtime', bp.f_cookingtime, 'f_begin', bp.f_begin)), JSON_ARRAY()) AS f_items
FROM o_body b
LEFT JOIN o_body_process bp ON bp.f_id=b.f_id
LEFT JOIN d_dish d ON d.f_id=b.f_dish
LEFT JOIN d_part2 p2 ON p2.f_id=d.f_part
LEFT JOIN d_part1 p1 ON p1.f_id=p2.f_part
LEFT JOIN o_header o ON o.f_id=b.f_header AND (o.f_state IN (1,5) OR (o.f_state=2 AND f_amountcash+f_amountcard+f_amountidram<f_amounttotal))
GROUP BY 1) i ON i.f_header=o.f_id
WHERE ((o.f_state  IN (1,5)) OR (o.f_state=2 AND f_amountcash+f_amountcard+f_amountidram<f_amounttotal)) AND ohp.f_state = 1;

RETURN JSON_OBJECT('status', 1, 'data', JSON_DETAILED(JSON_MERGE(@result1, @result2)));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_migrate_stock_a_to_store2` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_migrate_stock_a_to_store2`() RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
    MODIFIES SQL DATA
BEGIN
    DECLARE a_store_exists INT DEFAULT 0;
    DECLARE store_tbl_exists INT DEFAULT 0;
    DECLARE docs_created INT DEFAULT 0;
    DECLARE lines_created INT DEFAULT 0;
    DECLARE cleared_docs INT DEFAULT 0;

    SELECT COUNT(*)
    INTO store_tbl_exists
    FROM information_schema.tables
    WHERE table_schema = 'valshin'
      AND table_name = 'store_stock';

    IF store_tbl_exists = 0 THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'store_stock_missing');
    END IF;

    SELECT COUNT(*)
    INTO a_store_exists
    FROM information_schema.tables
    WHERE table_schema = 'cafe5'
      AND table_name = 'a_store';

    IF a_store_exists = 0 THEN
        RETURN JSON_OBJECT('status', 0, 'msg', 'a_store_missing');
    END IF;

    
    SELECT COUNT(*) INTO cleared_docs
    FROM valshin.store_document
    WHERE f_user_id = 'MIGRATE1';

    DELETE m
    FROM valshin.store_moves m
             INNER JOIN valshin.store_document d ON d.f_id = m.f_doc
    WHERE d.f_user_id = 'MIGRATE1';

    DELETE s
    FROM valshin.store_stock s
             INNER JOIN valshin.store_document d ON d.f_id = s.f_doc
    WHERE d.f_user_id = 'MIGRATE1';

    DELETE u
    FROM valshin.store_user u
             INNER JOIN valshin.store_document d ON d.f_id = u.f_doc
    WHERE d.f_user_id = 'MIGRATE1';

    DELETE FROM valshin.store_document WHERE f_user_id = 'MIGRATE1';

    DROP TEMPORARY TABLE IF EXISTS tmp_migrate_stock;
    DROP TEMPORARY TABLE IF EXISTS tmp_migrate_docs;
    DROP TEMPORARY TABLE IF EXISTS tmp_migrate_rows;

    CREATE TEMPORARY TABLE tmp_migrate_stock
    (
        store_id INT            NOT NULL,
        item_id  INT            NOT NULL,
        qty      DECIMAL(14, 4) NOT NULL,
        price    DECIMAL(14, 2) NOT NULL,
        PRIMARY KEY (store_id, item_id)
    );

    CREATE TEMPORARY TABLE tmp_migrate_docs
    (
        store_id INT                                              NOT NULL,
        doc_uuid CHAR(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
        doc_sum  DECIMAL(14, 2)                                   NOT NULL,
        PRIMARY KEY (store_id),
        UNIQUE KEY uk_doc (doc_uuid)
    );

    CREATE TEMPORARY TABLE tmp_migrate_rows
    (
        store_id INT                                              NOT NULL,
        item_id  INT                                              NOT NULL,
        qty      DECIMAL(14, 4)                                   NOT NULL,
        price    DECIMAL(14, 2)                                   NOT NULL,
        row_uuid CHAR(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
        row_num  INT                                              NOT NULL,
        doc_uuid CHAR(36) CHARACTER SET latin1 COLLATE latin1_general_ci NOT NULL,
        PRIMARY KEY (store_id, item_id),
        UNIQUE KEY uk_row (row_uuid)
    );

    INSERT INTO tmp_migrate_stock (store_id, item_id, qty, price)
    SELECT s.f_store,
           s.f_goods,
           SUM(s.f_qty * s.f_type),
           COALESCE(
                   SUM(CASE
                           WHEN s.f_type = 1 THEN s.f_qty * IFNULL(s.f_price, 0)
                           ELSE 0 END)
                       / NULLIF(SUM(CASE WHEN s.f_type = 1 THEN s.f_qty ELSE 0 END), 0),
                   0
           )
    FROM cafe5.a_store s
    GROUP BY s.f_store, s.f_goods
    HAVING SUM(s.f_qty * s.f_type) > 0;

    IF (SELECT COUNT(*) FROM tmp_migrate_stock) = 0 THEN
        DROP TEMPORARY TABLE IF EXISTS tmp_migrate_stock;
        DROP TEMPORARY TABLE IF EXISTS tmp_migrate_docs;
        DROP TEMPORARY TABLE IF EXISTS tmp_migrate_rows;
        RETURN JSON_OBJECT('status', 0, 'msg', 'nothing_to_migrate', 'docs', 0, 'lines', 0,
                           'cleared_docs', cleared_docs);
    END IF;

    INSERT INTO tmp_migrate_docs (store_id, doc_uuid, doc_sum)
    SELECT store_id,
           CAST(UUID() AS CHAR(36) CHARACTER SET latin1) COLLATE latin1_general_ci,
           ROUND(SUM(qty * price), 2)
    FROM tmp_migrate_stock
    GROUP BY store_id;

    INSERT INTO tmp_migrate_rows (store_id, item_id, qty, price, row_uuid, row_num, doc_uuid)
    SELECT t.store_id,
           t.item_id,
           t.qty,
           t.price,
           CAST(UUID() AS CHAR(36) CHARACTER SET latin1) COLLATE latin1_general_ci,
           ROW_NUMBER() OVER (PARTITION BY t.store_id ORDER BY t.item_id),
           d.doc_uuid
    FROM tmp_migrate_stock t
             INNER JOIN tmp_migrate_docs d ON d.store_id = t.store_id;

    INSERT INTO valshin.store_document (f_id, f_user_id, f_status, f_doc_type, f_doc_date,
                                        f_store_in, f_sum, f_partner, f_version, f_data)
    SELECT d.doc_uuid,
           'MIGRATE1',
           1,
           1,
           NOW(),
           d.store_id,
           IFNULL(d.doc_sum, 0),
           NULL,
           1,
           JSON_OBJECT('comment', 'Migration from a_store')
    FROM tmp_migrate_docs d;

    INSERT INTO valshin.store_user (f_id, f_doc, f_item_id, f_qty, f_price, f_total, f_comment, f_row)
    SELECT r.row_uuid,
           r.doc_uuid,
           r.item_id,
           r.qty,
           r.price,
           ROUND(r.qty * r.price, 2),
           'Migration from a_store',
           r.row_num
    FROM tmp_migrate_rows r;

    INSERT INTO valshin.store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_expiry_date,
                                     f_store_id, f_item_id, f_qty_in, f_qty_left, f_price)
    SELECT r.row_uuid,
           r.doc_uuid,
           r.row_uuid,
           NOW(),
           NULL,
           r.store_id,
           r.item_id,
           r.qty,
           r.qty,
           r.price
    FROM tmp_migrate_rows r;

    INSERT INTO valshin.store_moves (f_id, f_doc, f_doc_row_id, f_batch_id,
                                     f_store_id, f_item_id, f_qty_in, f_qty_out, f_price, f_total)
    SELECT CAST(UUID() AS CHAR(36) CHARACTER SET latin1) COLLATE latin1_general_ci,
           r.doc_uuid,
           r.row_uuid,
           r.row_uuid,
           r.store_id,
           r.item_id,
           r.qty,
           0,
           r.price,
           ROUND(r.qty * r.price, 2)
    FROM tmp_migrate_rows r;

    SELECT COUNT(*) INTO docs_created FROM tmp_migrate_docs;
    SELECT COUNT(*) INTO lines_created FROM tmp_migrate_rows;

    DROP TEMPORARY TABLE IF EXISTS tmp_migrate_stock;
    DROP TEMPORARY TABLE IF EXISTS tmp_migrate_docs;
    DROP TEMPORARY TABLE IF EXISTS tmp_migrate_rows;

    RETURN JSON_OBJECT('status', 0, 'msg', 'ok', 'docs', docs_created, 'lines', lines_created,
                       'cleared_docs', cleared_docs);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_open_store_document` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_open_store_document`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN

	DECLARE docid CHAR(36) CHARACTER SET LATIN1 COLLATE LATIN1_GENERAL_CI DEFAULT JSON_VALUE(params, '$.f_id');
	DECLARE doc_header JSON;
	DECLARE doc_body JSON;
	DECLARE doc_client JSON;
	DECLARE doc_header_store JSON;
	DECLARE doc_add JSON;
	SELECT JSON_OBJECT('f_date', f_date, 'f_partner', f_partner,  'f_userid', f_userid, 'f_type', f_type, 'f_state', f_state, 'f_payment', f_payment,
		'f_amount', f_amount, 'f_comment', f_comment, 'f_paid', f_paid, 'f_body', f_body, 'f_currency', f_currency) INTO doc_header
		FROM a_header
		WHERE f_id=docid;
	if (doc_header IS NULL) then
		RETURN JSON_OBJECT('status', 0, 'data', 'Փասթաթուղթը գոյություն չունի');
	END if;
	
	select json_arrayagg(json_object(
		'f_id', d.f_id, 
		'f_goods', d.f_goods, 
		'f_goodsname', concat(g.f_name, if(g.f_scancode is null, '', concat(' ', g.f_scancode))), 
		'f_adgt', if (length(coalesce(g.f_adg, '')) > 0, g.f_adg, gr.f_adgcode) ,
		'f_qty', d.f_qty,
		'f_unitname', u.f_name, 
		'f_price', d.f_price, 
		'f_total', d.f_total, 
		'f_reason', d.f_reason, 
		'f_type', d.f_type, 
		'f_base', d.f_base, 
		'f_comment', d.f_comment, 
		'f_validdate', v.f_date)) INTO doc_body
		from a_store_draft d 
		left join c_goods g on g.f_id=d.f_goods
		left join c_units u on u.f_id=g.f_unit
		left join a_store_valid v on v.f_id=d.f_id 
		left join c_groups gr on gr.f_id=g.f_group
		where d.f_document=docid 
		order by d.f_row;
		
	SELECT JSON_OBJECT(
		'f_storein', f_storein, 
		'f_storeout', f_storeout)
		INTO doc_header_store
		FROM a_header_store WHERE f_id=docid;
		
	select JSON_OBJECT(
		'f_id', f_id, 
		'f_date', f_date, 
		'f_costumer', f_costumer,
		'f_order', f_order,
		'f_cash', f_cash,
		'f_amount', f_amount,
		'f_storedoc', f_storedoc, 
		'f_currency', f_currency,
		'f_flag', f_flag,
		'f_source', f_source) INTO doc_client		
		from b_clients_debts where f_storedoc=docid;
	
	RETURN JSON_OBJECT('status', 1, 'data', 
		JSON_OBJECT(
			'doc_header', JSON_DETAILED(doc_header), 
			'doc_header_store', JSON_DETAILED(doc_header_store),
			'doc_body', JSON_DETAILED(doc_body),
			'doc_client', JSON_DETAILED(doc_client)));
	
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_print_complete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_print_complete`(params json) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
declare id char(36);
declare ids JSON;
declare printer varchar(32) default json_value(params, '$.printer');
SELECT JSON_EXTRACT(params, '$.ids') INTO ids;
set @i = 0;
INSERT INTO a_result (f_request, f_result) VALUES (params, ids);
while (@i < json_length(ids)) do 
    select json_unquote(json_extract(ids, concat('$[', @i, ']'))) into @id;
    insert into a_result(f_result) values (@id);
    insert into a_result(f_result) values (json_value(params, '$.side'));
    if (json_value(params, '$.side')=1) then
    insert into a_result(f_result) values ('side1');
        update o_body set f_print1=concat(f_print1, '--PRINTED') where f_id=@id;
    else 
    insert into a_result(f_result) values ('side2');
        update o_body set f_print2=concat(f_print2, '--PRINTED') where f_id=@id;                  
    end if;
    set @i = @i + 1;
end while;
return json_object('status', 1, 'data', 'Success');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_print_service` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_print_service`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
SELECT JSON_OBJECT('font_family', 'Arial LatArm Unicode', 'font_size', 20) INTO @config;
SELECT  json_arrayagg(JSON_OBJECT('f_id', h.f_id, 
	'f_amountcash', h.f_amountcash,
	'f_amountcard', h.f_amountcard,
	'f_amountidram', h.f_amountidram,
	'f_hallid', CONCAT(h.f_prefix, h.f_hallid), 
	'f_tablename', t.f_name,
	'f_staffname', CONCAT_WS(' ', LEFT(u.f_last, 1), '.', u.f_first),
	'items', json_detailed(ob.items)))
INTO @orders
FROM o_header h 
LEFT JOIN h_tables t ON t.f_id=h.f_table
LEFT JOIN s_user u ON u.f_id=h.f_staff
LEFT JOIN (SELECT b.f_header, json_arrayagg(JSON_OBJECT('f_id', b.f_id, 
	'f_dishname', d.f_name, 
	'f_qty1', b.f_qty1,
	'f_print1', b.f_print1,
	'f_print2', b.f_print2,
	'f_comment', b.f_comment)) AS items
	FROM o_body b
	LEFT JOIN d_dish d ON d.f_id=b.f_dish
	LEFT JOIN o_header oh ON oh.f_id=b.f_header
	WHERE oh.f_state IN (1, 5) AND (b.f_print1=JSON_VALUE(params, '$.printer') OR b.f_print2=JSON_VALUE(params, '$.printer'))
	GROUP BY 1) ob ON ob.f_header=h.f_id
WHERE h.f_state IN (1, 5);
RETURN JSON_OBJECT('status', 1, 'data', JSON_OBJECT('config', JSON_DETAILED(@config), 'orders', JSON_DETAILED(@orders)));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_remove_cashdoc` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_remove_cashdoc`(cashdoc CHAR(36) COLLATE LATIN1_GENERAL_CI) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN

	delete from e_cash where f_header=cashdoc;
	delete from a_header_cash where f_id=cashdoc;
	delete from a_header where f_id=cashdoc;
	RETURN JSON_OBJECT('status', 1);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_remove_store_doc` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_remove_store_doc`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN 

DECLARE removeid CHAR(36) CHARACTER SET LATIN1 COLLATE LATIN1_GENERAL_CI; 
DECLARE cashdoc CHAR(36) CHARACTER SET LATIN1 COLLATE LATIN1_GENERAL_CI;
SET removeid = JSON_VALUE(params, '$.removeid'); 


SELECT  json_arrayagg( JSON_OBJECT( 'doc',s.f_document,'date',d.f_date,'user',d.f_userid ) ) INTO @relateddocs
FROM a_store s
INNER JOIN a_header d
ON d.f_id = s.f_document
WHERE f_basedoc = removeid
AND f_document <> removeid
AND s.f_type = -1; 

IF(@relateddocs IS NOT NULL) THEN 
       RETURN JSON_OBJECT( 'status', 0, 'reason', JSON_DETAILED(@relateddocs) ); 
END if; 


SELECT  f_baseonsale
       ,f_cashuuid INTO @baseonsale
       ,cashdoc
FROM a_header_store
WHERE f_id = removeid; 
DELETE FROM a_store WHERE f_document = removeid; 
delete FROM a_store_draft WHERE f_document = removeid; 
delete FROM b_clients_debts WHERE f_storedoc = removeid; 
delete FROM a_header WHERE f_id = removeid; 
delete FROM a_header_store WHERE f_id = removeid; 
IF(cashdoc IS NOT null) THEN 
       delete FROM e_cash WHERE f_header = cashdoc; 
       delete FROM a_header_cash WHERE f_id = cashdoc; 
       delete FROM a_header  WHERE f_id = cashdoc; 
END if; 
delete FROM a_store_dish_waste WHERE f_document = removeid; 
RETURN JSON_OBJECT('status', 1); END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_set_messages_complete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_set_messages_complete`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
SELECT JSON_EXTRACT(params, '$.ids') INTO @ids;
SET @i = 0;
while (@i < JSON_LENGTH(@ids)) DO
SELECT JSON_UNQUOTE(JSON_EXTRACT(@ids, CONCAT('.[', @i, ']'))) INTO @id;
UPDATE s_notifications SET f_delivered=CURRENT_TIMESTAMP, f_readed=CURRENT_TIMESTAMP WHERE f_id=@id;
END while;
RETURN JSON_OBJECT('status', 1, 'data', 'Success');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_shop_add_goods` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_shop_add_goods`(params JSON) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
DECLARE scancode VARCHAR(32) DEFAULT JSON_VALUE(params, '$.scancode');
DECLARE qty DECIMAL(14,3) DEFAULT 0;
DECLARE goods INT DEFAULT 0;
DECLARE store INT DEFAULT JSON_VALUE(params, '$.store');


select c.f_id, c.f_code, sum(h.f_amount) as f_amount INTO goods, @f_code, @f_amount
	from b_gift_card_history h 
	inner join b_gift_card c on c.f_id=h.f_card 
	where c.f_code=scancode;
if (goods IS NOT NULL) then
	RETURN JSON_OBJECT('status', 1, 'data', JSON_DETAILED(JSON_OBJECT('type', 2, 'f_id', CAST(goods AS unsigned), 'f_code', @f_code, 'f_amount', @f_amount)));
END if;

SELECT g.f_id, g.f_name, coalesce(g.f_service, 0), coalesce(u.f_defaultqty, 0),
	if (cp.f_price1disc>0, cp.f_price1disc, cp.f_price1), if(cp.f_price2disc>0, cp.f_price2disc, cp.f_price2) 
	INTO goods, @f_name, @f_service, qty, @f_price1, @f_price2
	FROM c_goods g
	left join c_goods_multiscancode m ON g.f_id=m.f_goods 
	LEFT JOIN c_goods_prices cp ON cp.f_goods=g.f_id AND cp.f_currency=1
	LEFT JOIN c_units u ON u.f_id=g.f_unit
	WHERE m.f_id=scancode OR g.f_scancode=scancode
	LIMIT 1;
if (goods IS NULL) then
	RETURN JSON_OBJECT('status', 0, 'data', CONCAT_WS(' ', 'Անհայտ բարկոդ', scancode));
END if;

SELECT f_value INTO @f_donotcheckstore
	FROM s_settings_values s
	LEFT JOIN s_settings_names n ON n.f_id=s.f_settings
	WHERE s.f_key=86 AND n.f_name=JSON_VALUE(params, '$.settings');
	INSERT INTO a_result(f_result) VALUES (params);
	
if (@f_service=0 AND @f_donotcheckstore='0') then
	select coalesce(sum(f_type*f_qty), 0) into @store_qty from a_store a where f_store=store and f_goods=goods;
	select coalesce(sum(f_qty), 0) into @reserve_qty from a_store_reserve where f_state=1 and f_store=store and f_goods=goods;
	SELECT SUM(f_qty) INTO @draft_qty FROM o_draft_sale_body WHERE f_store=store AND f_goods=goods AND f_state=1;
	select @store_qty - @reserve_qty - COALESCE(@draft_qty, 0) - qty into @f_qty;
	
	if(@f_qty < 0 OR @f_qty IS null) then
		RETURN JSON_OBJECT('status', 0, 'data', CONCAT_WS(' ', 'Բացասական քանակ', @f_qty));
	END if;
END if;
	
RETURN JSON_OBJECT('status', 1, 'data', JSON_DETAILED(JSON_OBJECT('type', 1, 'f_id', cast(goods AS unsigned), 'storeqty', CAST(@f_qty + qty AS DECIMAL),
	'price1', CAST(@f_price1 AS DECIMAL), 'price2', cast(@f_price2 AS DECIMAL))));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_complect` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_complect`(params longtext) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE current_version int DEFAULT 0;
    DECLARE current_status int DEFAULT 0;
    DECLARE doc_uuid char(36) COLLATE latin1_general_ci DEFAULT JSON_VALUE(params, '$.doc_uuid');
    DECLARE store_out int DEFAULT CAST(JSON_VALUE(params, '$.doc_store_out') AS UNSIGNED);
    DECLARE store_in int DEFAULT CAST(JSON_VALUE(params, '$.doc_store_in') AS UNSIGNED);
    DECLARE doc_date datetime DEFAULT JSON_VALUE(params, '$.doc_date');
    DECLARE new_status int DEFAULT CAST(JSON_VALUE(params, '$.doc_status') AS UNSIGNED);
    DECLARE complect_goods int DEFAULT CAST(JSON_VALUE(params, '$.complect_goods') AS UNSIGNED);
    DECLARE complect_stock_id int DEFAULT 0;
    DECLARE complect_qty decimal(14, 4) DEFAULT CAST(JSON_VALUE(params, '$.complect_qty') AS DECIMAL(14, 4));
    DECLARE complect_row_id char(36) COLLATE latin1_general_ci DEFAULT JSON_VALUE(params, '$.complect_row_id');
    DECLARE doc_user_id char(8) DEFAULT JSON_VALUE(params, '$.doc_user_id');

    DECLARE curr_item_id INT;
    DECLARE curr_user_item_id INT;
    DECLARE curr_qty_needed DECIMAL(14, 4);
    DECLARE curr_row_id CHAR(36);
    DECLARE done INT DEFAULT FALSE;

    DECLARE take_qty DECIMAL(14, 4);
    DECLARE total_cost DECIMAL(14, 2) DEFAULT 0;
    DECLARE unit_price DECIMAL(14, 2) DEFAULT 0;
    DECLARE p_qty_arrived DECIMAL(14, 4);

    
    DECLARE item_cursor CURSOR FOR
        SELECT jt.item_id, jt.qty, jt.row_id
        FROM JSON_TABLE(params, '$.items[*]'
                        COLUMNS (
                            item_id INT PATH '$.item_id',
                            qty DECIMAL(14, 4) PATH '$.qty',
                            row_id CHAR(36) PATH '$.id'
                            )
             ) AS jt;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET sql_safe_updates = 0;
    SET current_status = -1;

    
    
    INSERT IGNORE INTO store_document (f_id, f_status, f_version) VALUES (doc_uuid, -1, 0);

    SELECT f_version, f_status
    INTO current_version, current_status
    FROM store_document
    WHERE f_id = doc_uuid FOR UPDATE;

    IF (current_version > 0 AND current_version <> CAST(JSON_VALUE(params, '$.doc_version') AS UNSIGNED)) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'version_error'));
    END IF;

    IF (IFNULL(complect_row_id, '') = '') THEN
        SET complect_row_id = UUID();
    END IF;

    SELECT IFNULL(NULLIF(f_storeid, 0), f_id)
    INTO complect_stock_id
    FROM c_goods
    WHERE f_id = complect_goods;
    IF (IFNULL(complect_stock_id, 0) = 0) THEN
        SET complect_stock_id = complect_goods;
    END IF;

    
    IF (current_status = 1) THEN
        
        IF EXISTS (SELECT 1
                   FROM store_moves sm
                            JOIN store_stock ss ON sm.f_batch_id = ss.f_id
                   WHERE ss.f_doc = doc_uuid
                     AND ss.f_qty_in > 0
                     AND sm.f_doc <> doc_uuid) THEN
            RETURN JSON_COMPACT(JSON_OBJECT('status', 2, 'msg', 'already_sold_cannot_edit'));
        END IF;

        
        
        
        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        
        DELETE FROM store_stock WHERE f_doc = doc_uuid AND f_qty_in > 0;
        DELETE FROM store_moves WHERE f_doc = doc_uuid AND f_qty_in > 0;

        
        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id                                       AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q))          AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;
    END IF;

    
    
    IF (current_status = 1) THEN
        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> doc_uuid);
    END IF;

    DELETE FROM store_moves WHERE f_doc = doc_uuid;
    DELETE FROM store_stock WHERE f_doc = doc_uuid AND f_qty_in = 0 AND f_qty_left < 0;

    
    INSERT INTO store_document (f_id, f_status, f_doc_type, f_doc_date, f_store_out, f_store_in, f_user_id, f_version,
                                f_sum, f_data)
    VALUES (doc_uuid, new_status, 4, doc_date, store_out, store_in, doc_user_id, 1, 0,
            JSON_EXTRACT(params, '$.doc_data'))
    ON DUPLICATE KEY UPDATE f_status    = VALUES(f_status),
                            f_doc_type  = VALUES(f_doc_type),
                            f_doc_date  = VALUES(f_doc_date),
                            f_store_out = VALUES(f_store_out),
                            f_store_in  = VALUES(f_store_in),
                            f_user_id   = VALUES(f_user_id),
                            f_data      = VALUES(f_data),
                            f_version   = f_version + 1;

    DELETE FROM store_user WHERE f_doc = doc_uuid;
    INSERT INTO store_user (f_id, f_doc, f_item_id, f_qty, f_comment, f_row)
    SELECT jt.row_uuid, doc_uuid, jt.item_id, jt.qty, jt.comment, jt.row
    FROM JSON_TABLE(params, '$.items[*]'
                    COLUMNS (row_uuid CHAR(36) PATH '$.id', item_id INT PATH '$.item_id',
                        qty DECIMAL(14, 4) PATH '$.qty', comment varchar(255) PATH '$.comment', row int PATH '$.row')
         ) AS jt;

    
    IF (new_status = 1) THEN
        SET total_cost = 0;
        SET done = FALSE;
        OPEN item_cursor;
        item_loop:
        LOOP
            FETCH item_cursor INTO curr_user_item_id, curr_qty_needed, curr_row_id;
            IF done THEN
                LEAVE item_loop;
            END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id)
            INTO curr_item_id
            FROM c_goods
            WHERE f_id = curr_user_item_id;
            IF (IFNULL(curr_item_id, 0) = 0) THEN
                SET curr_item_id = curr_user_item_id;
            END IF;
            SET done = FALSE;

            fifo_block:
            BEGIN
                DECLARE b_done INT DEFAULT FALSE;
                DECLARE b_id CHAR(36);
                DECLARE b_qty_left DECIMAL(14, 4);
                DECLARE b_price DECIMAL(14, 2);

                DECLARE batch_cursor CURSOR FOR
                    SELECT f_id, f_qty_left, f_price
                    FROM store_stock
                    WHERE f_item_id = curr_item_id
                      AND f_store_id = store_out
                      AND f_qty_left > 0
                    ORDER BY f_batch_date ASC;

                DECLARE CONTINUE HANDLER FOR NOT FOUND SET b_done = TRUE;

                OPEN batch_cursor;
                batch_loop:
                LOOP
                    FETCH batch_cursor INTO b_id, b_qty_left, b_price;
                    IF b_done OR curr_qty_needed <= 0 THEN
                        LEAVE batch_loop;
                    END IF;

                    SET take_qty = LEAST(curr_qty_needed, b_qty_left);
                    UPDATE store_stock SET f_qty_left = f_qty_left - take_qty WHERE f_id = b_id;

                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out,
                                             f_price, f_total)
                    VALUES (UUID(), doc_uuid, curr_row_id, b_id, store_out, curr_item_id, take_qty, b_price,
                            take_qty * b_price);

                    SET curr_qty_needed = curr_qty_needed - take_qty;
                    SET total_cost = total_cost + (take_qty * b_price);
                END LOOP;
                CLOSE batch_cursor;
            END fifo_block;

            SET done = FALSE;

            IF curr_qty_needed > 0 THEN
                RETURN JSON_COMPACT(JSON_OBJECT(
                        'status', 6,
                        'msg', 'insufficient_stock',
                        'item_id', curr_user_item_id,
                        'shortage', curr_qty_needed
                                    ));
            END IF;
        END LOOP;
        CLOSE item_cursor;

        UPDATE store_user su
            JOIN (SELECT f_doc_row_id, SUM(f_total) AS row_total, SUM(f_qty_out) AS row_qty
                  FROM store_moves
                  WHERE f_doc = doc_uuid
                    AND f_qty_out > 0
                  GROUP BY f_doc_row_id) AS sm
            ON su.f_id = sm.f_doc_row_id
        SET su.f_price = sm.row_total / NULLIF(sm.row_qty, 0),
            su.f_total = sm.row_total
        WHERE su.f_doc = doc_uuid;

        SET unit_price = CASE WHEN complect_qty > 0 THEN total_cost / complect_qty ELSE 0 END;
        SET p_qty_arrived = complect_qty;

        
        neg_block:
        BEGIN
            DECLARE done_neg INT DEFAULT FALSE;
            DECLARE neg_id CHAR(36);
            DECLARE neg_qty_abs DECIMAL(14, 4);
            DECLARE cur_neg CURSOR FOR SELECT f_id, ABS(f_qty_left)
                                       FROM store_stock
                                       WHERE f_item_id = complect_stock_id
                                         AND f_store_id = store_in
                                         AND f_qty_left < 0
                                       ORDER BY f_batch_date ASC;
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_neg = TRUE;
            OPEN cur_neg;
            neg_loop:
            LOOP
                FETCH cur_neg INTO neg_id, neg_qty_abs;
                IF done_neg OR p_qty_arrived <= 0 THEN
                    LEAVE neg_loop;
                END IF;
                SET neg_qty_abs = CASE WHEN p_qty_arrived >= neg_qty_abs THEN neg_qty_abs ELSE p_qty_arrived END;

                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in,
                                         f_price, f_total)
                VALUES (UUID(), doc_uuid, complect_row_id, neg_id, store_in, complect_stock_id, neg_qty_abs, unit_price,
                        neg_qty_abs * unit_price);

                
                UPDATE store_stock
                SET f_qty_in     = f_qty_in + neg_qty_abs,
                    f_qty_left   = f_qty_left + neg_qty_abs,
                    f_price      = unit_price,
                    f_doc        = doc_uuid,
                    f_doc_row_id = complect_row_id
                WHERE f_id = neg_id;
                UPDATE store_moves SET f_price = unit_price, f_total = f_qty_out * unit_price WHERE f_batch_id = neg_id;

                SET p_qty_arrived = p_qty_arrived - neg_qty_abs;
            END LOOP;
            CLOSE cur_neg;
        END neg_block;

        IF p_qty_arrived > 0 THEN
            INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price,
                                     f_total)
            VALUES (UUID(), doc_uuid, complect_row_id, complect_row_id, store_in, complect_stock_id, p_qty_arrived,
                    unit_price, p_qty_arrived * unit_price);

            INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id, f_qty_in,
                                     f_qty_left, f_price)
            VALUES (complect_row_id, doc_uuid, complect_row_id, doc_date, store_in, complect_stock_id, p_qty_arrived,
                    p_qty_arrived, unit_price);
        END IF;

        
    END IF;

    UPDATE store_document SET f_sum = total_cost WHERE f_id = doc_uuid;

    RETURN JSON_COMPACT(JSON_OBJECT(
            'status', 0,
            'cost', total_cost,
            'unit_price', unit_price,
            'complect_row_id', complect_row_id,
            'version', IFNULL(current_version, 0) + 1
                        ));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_complect_delete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_complect_delete`(p_doc_uuid CHAR(36)) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE v_status INT;
    
    IF NOT EXISTS (SELECT 1 FROM store_document WHERE f_id = p_doc_uuid) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'document_not_found'));
    END IF;
    SELECT f_status INTO v_status FROM store_document WHERE f_id = p_doc_uuid FOR UPDATE;
    IF v_status IS NULL THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'document_not_found'));
    END IF;

    IF v_status = 1 THEN
        SET sql_safe_updates = 0;

        IF EXISTS (SELECT 1
                   FROM store_moves sm
                            JOIN store_stock ss ON sm.f_batch_id = ss.f_id
                   WHERE ss.f_doc = p_doc_uuid
                     AND ss.f_qty_in > 0
                     AND sm.f_doc <> p_doc_uuid) THEN
            RETURN JSON_COMPACT(JSON_OBJECT('status', 2, 'msg', 'already_sold_cannot_delete'));
        END IF;

        
        
        
        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = p_doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> p_doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        DELETE FROM store_stock WHERE f_doc = p_doc_uuid AND f_qty_in > 0;
        DELETE FROM store_moves WHERE f_doc = p_doc_uuid AND f_qty_in > 0;

        
        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id                                       AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q))          AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = p_doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = p_doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = p_doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;

        DELETE ss
        FROM store_stock ss
        WHERE ss.f_doc = p_doc_uuid
          AND ss.f_qty_in = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves WHERE f_batch_id = ss.f_id AND f_doc <> p_doc_uuid);

        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = p_doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> p_doc_uuid);

        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
    END IF;

    DELETE FROM store_user WHERE f_doc = p_doc_uuid;
    DELETE FROM store_document WHERE f_id = p_doc_uuid;
    RETURN JSON_COMPACT(JSON_OBJECT('status', 0, 'msg', 'ok'));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_doc_delete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_doc_delete`(p_doc_uuid CHAR(36)) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE v_doc_type INT;
    DECLARE v_res longtext;

    SELECT f_doc_type
    INTO v_doc_type
    FROM store_document
    WHERE f_id = p_doc_uuid FOR UPDATE;

    IF v_doc_type IS NULL THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'document_not_found'));
    END IF;

    CASE v_doc_type
        WHEN 1 THEN SET v_res = sf_store2_input_delete(p_doc_uuid);
        WHEN 2 THEN SET v_res = sf_store2_output_delete(p_doc_uuid);
        WHEN 3 THEN SET v_res = sf_store2_move_delete(p_doc_uuid);
        WHEN 4 THEN SET v_res = sf_store2_complect_delete(p_doc_uuid);
        ELSE
            RETURN JSON_COMPACT(JSON_OBJECT('status', 3, 'msg', 'unknown_doc_type', 'doc_type', v_doc_type));
    END CASE;

    RETURN v_res;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_input` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_input`(params longtext) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE current_version int DEFAULT 0;
    DECLARE current_status int DEFAULT 0;
    DECLARE doc_date datetime DEFAULT JSON_VALUE(params, '$.doc_date');
    DECLARE new_status int DEFAULT CAST(JSON_VALUE(params, '$.doc_status') AS UNSIGNED);
    DECLARE store_in int DEFAULT CAST(JSON_VALUE(params, '$.doc_store_in') AS UNSIGNED);
    DECLARE doc_uuid char(36) COLLATE latin1_general_ci DEFAULT JSON_VALUE(params, '$.doc_uuid');
    DECLARE doc_user_id char(16) DEFAULT JSON_VALUE(params, '$.doc_user_id');
    DECLARE create_user int DEFAULT CAST(JSON_VALUE(params, '$.doc_create_user') AS UNSIGNED);
    DECLARE cashbox_id int DEFAULT CAST(JSON_VALUE(params, '$.cashbox_id') AS unsigned);
    DECLARE payment_type_id int DEFAULT CAST(JSON_VALUE(params, '$.payment_type_id') AS UNSIGNED);
    DECLARE doc_sum decimal(14, 2) DEFAULT CAST(JSON_VALUE(params, '$.doc_sum') AS decimal(14, 2));
    DECLARE currency_id int DEFAULT CAST(JSON_VALUE(params, '$.currency_id') AS unsigned);
    DECLARE partner_id int DEFAULT CAST(JSON_VALUE(params, '$.doc_partner') AS unsigned);
    DECLARE paid_raw longtext DEFAULT JSON_VALUE(params, '$.paid_amount');
    DECLARE paid_amount decimal(14, 2) DEFAULT 0;
    DECLARE debt_amount decimal(14, 2) DEFAULT 0;
    DECLARE session_id int DEFAULT 0;
    DECLARE method_is_cash int DEFAULT 0;
    DECLARE cash_op_dt datetime DEFAULT NULL;

    DECLARE p_user_item_id INT;
    DECLARE p_item_id INT;
    DECLARE p_qty_arrived DECIMAL(14, 4);
    DECLARE p_price DECIMAL(14, 2);
    DECLARE p_row_uuid CHAR(36) COLLATE latin1_general_ci;
    DECLARE p_expire_date DATETIME;
    DECLARE done_items INT DEFAULT FALSE;
    
    
    DECLARE job_id CHAR(36) DEFAULT NULLIF(JSON_VALUE(params, '$.job_id'), '');
    DECLARE item_total INT DEFAULT IFNULL(JSON_LENGTH(params, '$.items'), 0);
    DECLARE item_no INT DEFAULT 0;
    DECLARE neg_total INT DEFAULT 0;
    DECLARE neg_seen INT DEFAULT 0;
    DECLARE covered_qty DECIMAL(14, 4) DEFAULT 0;

    
    DECLARE cur_input CURSOR FOR
        SELECT jt.item_id, jt.qty, jt.price, jt.row_uuid, jt.expire_date
        FROM JSON_TABLE(params, '$.items[*]'
                        COLUMNS (
                            row_uuid CHAR(36) PATH '$.id',
                            item_id INT PATH '$.item_id',
                            qty DECIMAL(14, 4) PATH '$.qty',
                            price DECIMAL(14, 2) PATH '$.price',
                            expire_date DATETIME PATH '$.expire_date'
                            )) AS jt;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_items = TRUE;

    SET sql_safe_updates = 0;

    IF (paid_raw IS NULL OR paid_raw = '') THEN
        SET paid_amount = IF(IFNULL(payment_type_id, 0) > 0 OR IFNULL(cashbox_id, 0) > 0, doc_sum, 0);
    ELSE
        SET paid_amount = CAST(paid_raw AS decimal(14, 2));
    END IF;
    IF (paid_amount < 0) THEN
        SET paid_amount = 0;
    END IF;
    IF (paid_amount > doc_sum) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'paid_exceeds_sum');
    END IF;
    SET debt_amount = doc_sum - paid_amount;

    
    
    INSERT IGNORE INTO store_document (f_id, f_status, f_version) VALUES (doc_uuid, -1, 0);

    SELECT f_version, f_status
    INTO current_version, current_status
    FROM store_document
    WHERE f_id = doc_uuid FOR
    UPDATE;

    IF (current_version > 0 AND current_version <> CAST(JSON_VALUE(params, '$.doc_version') AS UNSIGNED)) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'version_conflict');
    END IF;

    DELETE FROM b_clients_debts WHERE f_storedoc = doc_uuid;
    DELETE FROM cash_debts WHERE f_doc_uuid = doc_uuid;
    DELETE FROM cash_operations WHERE f_order_id = doc_uuid;
    
    IF (current_status = 1) THEN
        
        
        
        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        
        
        
        own_batches:
        BEGIN
            DECLARE done_own INT DEFAULT FALSE;
            DECLARE o_id CHAR(36);
            DECLARE o_consumed DECIMAL(14, 4);
            DECLARE o_store INT;
            DECLARE o_item INT;
            DECLARE o_date DATETIME;
            DECLARE o_hole CHAR(36);
            DECLARE cur_own CURSOR FOR
                SELECT ss.f_id, ss.f_qty_in - ss.f_qty_left, ss.f_store_id, ss.f_item_id, ss.f_batch_date
                FROM store_stock ss
                WHERE ss.f_doc = doc_uuid
                  AND ss.f_id = ss.f_doc_row_id
                  AND EXISTS (SELECT 1 FROM store_moves sm
                              WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> doc_uuid);
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_own = TRUE;

            OPEN cur_own;
            own_loop:
            LOOP
                FETCH cur_own INTO o_id, o_consumed, o_store, o_item, o_date;
                IF done_own THEN LEAVE own_loop; END IF;
                IF o_consumed > 0 THEN
                    SET o_hole = UUID();
                    INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id,
                                             f_qty_in, f_qty_left, f_price)
                    VALUES (o_hole, NULL, NULL, o_date, o_store, o_item, 0, -o_consumed, 0);
                    UPDATE store_moves SET f_batch_id = o_hole
                    WHERE f_batch_id = o_id AND f_doc <> doc_uuid;
                END IF;
            END LOOP;
            CLOSE cur_own;
            SET done_items = FALSE;
        END own_batches;

        DELETE FROM store_moves WHERE f_doc = doc_uuid;
        DELETE FROM store_stock WHERE f_doc = doc_uuid;
    END IF;

    INSERT INTO store_document (f_id, f_user_id, f_status, f_doc_type, f_doc_date, f_store_in, f_sum, f_partner,
                                f_version, f_data)
    VALUES (doc_uuid, doc_user_id, new_status, CAST(JSON_VALUE(params, '$.doc_type') AS UNSIGNED), doc_date, store_in,
            CAST(JSON_VALUE(params, '$.doc_sum') AS DECIMAL(14, 2)), partner_id, IFNULL(current_version, 0) + 1,
            JSON_EXTRACT(params, '$.doc_data'))
    ON DUPLICATE KEY UPDATE f_status   = VALUES(f_status),
                            f_user_id  = doc_user_id,
                            f_doc_type = VALUES(f_doc_type),
                            f_doc_date = VALUES(f_doc_date),
                            f_store_in = store_in,
                            f_sum      = VALUES(f_sum),
                            f_partner  = partner_id,
                            f_version  = f_version + 1,
                            f_data     = VALUES(f_data);

    DELETE FROM store_user WHERE f_doc = doc_uuid;
    INSERT INTO store_user (f_id, f_doc, f_item_id, f_qty, f_price, f_total, f_comment, f_row,
                            f_pack_item_id, f_pack_qty)
    SELECT row_uuid,
           doc_uuid,
           item_id,
           qty,
           price,
           qty * price,
           comment,
           `row`,
           NULLIF(pack_item_id, 0),
           pack_qty
    FROM JSON_TABLE(params, '$.items[*]'
                    COLUMNS (
                        row_uuid CHAR(36) PATH '$.id',
                        item_id INT PATH '$.item_id',
                        qty DECIMAL(14, 4) PATH '$.qty',
                        price DECIMAL(14, 2) PATH '$.price',
                        comment varchar(255) PATH '$.comment',
                        `row` int PATH '$.row',
                        pack_item_id INT PATH '$.pack_item_id',
                        pack_qty DECIMAL(14, 4) PATH '$.pack_qty'
                    )) AS jt;

    IF (new_status = 1) THEN
        IF (paid_amount > 0) THEN
            IF (IFNULL(payment_type_id, 0) <= 0) THEN
                RETURN JSON_OBJECT('status', 1, 'msg', 'cashbox_required_for_paid');
            END IF;
            SET cashbox_id = payment_type_id;
            SET session_id = IFNULL((SELECT f_id
                                     FROM cash_session
                                     WHERE f_state = 1
                                       AND f_cashbox_id = cashbox_id
                                     ORDER BY f_id DESC
                                     LIMIT 1), 0);
            SET method_is_cash = IFNULL((SELECT f_is_cash
                                         FROM cash_box
                                         WHERE f_id = payment_type_id), IF(payment_type_id = 1, 1, 0));
            
            SET cash_op_dt = IF(TIME(IFNULL(doc_date, NOW())) = '00:00:00',
                                TIMESTAMP(DATE(IFNULL(doc_date, NOW())), CURTIME()),
                                doc_date);
            INSERT INTO cash_operations (f_cashbox_id, f_session_id, f_order_id, f_user, f_operation_type,
                                         f_datetime, f_credit, f_currency_id, f_affects_float)
            VALUES (cashbox_id, NULLIF(session_id, 0), doc_uuid, create_user, 3, cash_op_dt,
                    paid_amount, IFNULL(currency_id, 1), IF(method_is_cash = 1, 1, 0));
            
            IF (method_is_cash = 1 AND IFNULL(session_id, 0) > 0) THEN
                UPDATE cash_session
                SET f_amount_expected = f_amount_expected - paid_amount
                WHERE f_id = session_id;
            END IF;
        END IF;
        IF (debt_amount > 0) THEN
            IF (IFNULL(partner_id, 0) <= 0) THEN
                RETURN JSON_OBJECT('status', 1, 'msg', 'partner_required_for_debt');
            END IF;
            INSERT INTO cash_debts (f_date, f_partner, f_doc_type, f_doc_uuid, f_credit, f_debit, f_currency_id)
            VALUES (doc_date, partner_id, 1, doc_uuid, debt_amount, 0, IFNULL(currency_id, 1));
        END IF;

        SET done_items = FALSE;
        OPEN cur_input;
        input_loop:
        LOOP
            FETCH cur_input INTO p_user_item_id, p_qty_arrived, p_price, p_row_uuid, p_expire_date;
            IF done_items THEN LEAVE input_loop; END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id)
            INTO p_item_id
            FROM c_goods
            WHERE f_id = p_user_item_id;
            IF (IFNULL(p_item_id, 0) = 0) THEN
                SET p_item_id = p_user_item_id;
            END IF;
            SET done_items = FALSE;

            SET item_no = item_no + 1;
            SET neg_seen = 0;
            SET neg_total = 0;
            SET covered_qty = 0;
            SELECT COUNT(*)
            INTO neg_total
            FROM store_stock
            WHERE f_item_id = p_item_id
              AND f_store_id = store_in
              AND f_qty_left < 0;
            SET done_items = FALSE;
            IF job_id IS NOT NULL THEN
                UPDATE store_job_progress
                SET f_stage     = IF(neg_total > 0 AND p_qty_arrived > 0, 'neg', 'item'),
                    f_done      = item_no,
                    f_total     = item_total,
                    f_sub_done  = 0,
                    f_sub_total = neg_total
                WHERE f_id = job_id;
            END IF;

            
            
            
            IF neg_total > 0 AND p_qty_arrived > 0 THEN
                SELECT IFNULL(SUM(h.heal_qty), 0)
                INTO covered_qty
                FROM (SELECT LEAST(hole, p_qty_arrived - (running - hole)) AS heal_qty
                      FROM (SELECT ABS(f_qty_left) AS hole,
                                   SUM(ABS(f_qty_left)) OVER (
                                       ORDER BY f_batch_date, f_id
                                       ROWS UNBOUNDED PRECEDING
                                       ) AS running
                            FROM store_stock
                            WHERE f_item_id = p_item_id
                              AND f_store_id = store_in
                              AND f_qty_left < 0) holes
                      WHERE running - hole < p_qty_arrived) h;
                SET done_items = FALSE;
                IF covered_qty > p_qty_arrived THEN
                    SET covered_qty = p_qty_arrived;
                END IF;

                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in,
                                         f_price, f_total)
                SELECT UUID(),
                       doc_uuid,
                       p_row_uuid,
                       h.f_id,
                       store_in,
                       p_item_id,
                       h.heal_qty,
                       p_price,
                       h.heal_qty * p_price
                FROM (SELECT f_id,
                             LEAST(hole, p_qty_arrived - (running - hole)) AS heal_qty
                      FROM (SELECT f_id,
                                   ABS(f_qty_left) AS hole,
                                   SUM(ABS(f_qty_left)) OVER (
                                       ORDER BY f_batch_date, f_id
                                       ROWS UNBOUNDED PRECEDING
                                       ) AS running
                            FROM store_stock
                            WHERE f_item_id = p_item_id
                              AND f_store_id = store_in
                              AND f_qty_left < 0) holes
                      WHERE running - hole < p_qty_arrived) h
                WHERE covered_qty > 0;

                
                
                
                UPDATE store_stock ss
                    JOIN (SELECT f_batch_id, SUM(f_qty_in) AS heal_qty
                          FROM store_moves
                          WHERE f_doc = doc_uuid
                            AND f_doc_row_id = p_row_uuid
                            AND f_batch_id <> p_row_uuid
                            AND f_qty_in > 0
                          GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
                SET ss.f_qty_in   = ss.f_qty_in + sm.heal_qty,
                    ss.f_qty_left = ss.f_qty_left + sm.heal_qty,
                    ss.f_price    = p_price;

                SET p_qty_arrived = p_qty_arrived - covered_qty;

                
                UPDATE store_moves sm
                    JOIN store_moves heal
                      ON heal.f_batch_id = sm.f_batch_id
                     AND heal.f_doc = doc_uuid
                     AND heal.f_doc_row_id = p_row_uuid
                     AND heal.f_batch_id <> p_row_uuid
                     AND heal.f_qty_in > 0
                SET sm.f_price = p_price,
                    sm.f_total = sm.f_qty_out * p_price
                WHERE sm.f_qty_out > 0;

                IF job_id IS NOT NULL THEN
                    SELECT COUNT(*)
                    INTO neg_seen
                    FROM store_moves
                    WHERE f_doc = doc_uuid
                      AND f_doc_row_id = p_row_uuid
                      AND f_qty_in > 0;
                    SET done_items = FALSE;
                    UPDATE store_job_progress
                    SET f_stage     = 'neg',
                        f_done      = item_no,
                        f_total     = item_total,
                        f_sub_done  = neg_seen,
                        f_sub_total = neg_total
                    WHERE f_id = job_id;
                END IF;
            END IF;

            
            IF p_qty_arrived > 0 THEN
                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in,
                                         f_price,
                                         f_total)
                VALUES (UUID(), doc_uuid, p_row_uuid, p_row_uuid, store_in, p_item_id, p_qty_arrived, p_price,
                        p_qty_arrived * p_price);

                INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_expiry_date, f_store_id, f_item_id,
                                         f_qty_in, f_qty_left, f_price)
                VALUES (p_row_uuid, doc_uuid, p_row_uuid, doc_date, p_expire_date, store_in, p_item_id, p_qty_arrived,
                        p_qty_arrived, p_price);
            END IF;
        END LOOP;
        CLOSE cur_input;
    END IF;

    
    

    RETURN JSON_OBJECT('status', 0, 'version', IFNULL(current_version, 0) + 1, 'paid_amount', paid_amount);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_input_delete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_input_delete`(p_doc_uuid CHAR(36)) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
    DECLARE v_status INT;
    
    IF NOT EXISTS (SELECT 1 FROM store_document WHERE f_id = p_doc_uuid) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found');
    END IF;
    SELECT f_status INTO v_status FROM store_document WHERE f_id = p_doc_uuid FOR UPDATE;
    IF v_status IS NULL THEN RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found'); END IF;

    IF v_status = 1 THEN
        SET sql_safe_updates = 0;

        
        
        
        IF EXISTS (SELECT 1
                   FROM store_moves sm
                            JOIN store_stock ss ON sm.f_batch_id = ss.f_id
                   WHERE ss.f_doc = p_doc_uuid
                     AND ss.f_id = ss.f_doc_row_id
                     AND sm.f_doc <> p_doc_uuid) THEN
            RETURN JSON_OBJECT('status', 2, 'msg', 'already_sold_cannot_delete');
        END IF;

        
        
        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = p_doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> p_doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        DELETE FROM store_stock WHERE f_doc = p_doc_uuid;
        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
    END IF;

    DELETE FROM store_user WHERE f_doc = p_doc_uuid;

    
    BEGIN
        DECLARE done_rev INT DEFAULT FALSE;
        DECLARE rev_session_id INT DEFAULT 0;
        DECLARE rev_float_credit DECIMAL(14, 2) DEFAULT 0;
        DECLARE cur_rev CURSOR FOR
            SELECT f_session_id, COALESCE(SUM(f_credit), 0)
            FROM cash_operations
            WHERE f_order_id = p_doc_uuid
              AND f_session_id > 0
              AND f_affects_float = 1
            GROUP BY f_session_id;
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_rev = TRUE;
        OPEN cur_rev;
        rev_loop:
        LOOP
            FETCH cur_rev INTO rev_session_id, rev_float_credit;
            IF done_rev THEN LEAVE rev_loop; END IF;
            UPDATE cash_session
            SET f_amount_expected = f_amount_expected + rev_float_credit
            WHERE f_id = rev_session_id;
        END LOOP;
        CLOSE cur_rev;
    END;

    DELETE FROM cash_operations WHERE f_order_id = p_doc_uuid;
    DELETE FROM cash_debts WHERE f_doc_uuid = p_doc_uuid;
    DELETE FROM b_clients_debts WHERE f_storedoc = p_doc_uuid;
    DELETE FROM store_document WHERE f_id = p_doc_uuid;
    RETURN JSON_OBJECT('status', 0, 'msg', 'ok');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_input_set_paid` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_input_set_paid`(params longtext) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE doc_uuid char(36) COLLATE latin1_general_ci DEFAULT JSON_VALUE(params, '$.doc_uuid');
    DECLARE create_user int DEFAULT CAST(JSON_VALUE(params, '$.doc_create_user') AS UNSIGNED);
    DECLARE cashbox_id int DEFAULT CAST(JSON_VALUE(params, '$.cashbox_id') AS unsigned);
    DECLARE payment_type_id int DEFAULT CAST(JSON_VALUE(params, '$.payment_type_id') AS UNSIGNED);
    DECLARE currency_id int DEFAULT CAST(JSON_VALUE(params, '$.currency_id') AS unsigned);
    DECLARE paid_amount decimal(14, 2) DEFAULT CAST(JSON_VALUE(params, '$.paid_amount') AS decimal(14, 2));
    DECLARE doc_version int DEFAULT CAST(JSON_VALUE(params, '$.doc_version') AS UNSIGNED);

    DECLARE current_version int DEFAULT 0;
    DECLARE current_status int DEFAULT 0;
    DECLARE doc_sum decimal(14, 2) DEFAULT 0;
    DECLARE partner_id int DEFAULT 0;
    DECLARE doc_date datetime;
    DECLARE debt_amount decimal(14, 2) DEFAULT 0;
    DECLARE doc_data longtext;
    DECLARE session_id int DEFAULT 0;
    DECLARE method_is_cash int DEFAULT 0;
    DECLARE old_session_id int DEFAULT 0;
    DECLARE old_float_credit decimal(14, 2) DEFAULT 0;
    DECLARE cash_op_dt datetime DEFAULT NULL;

    SET sql_safe_updates = 0;

    IF NOT EXISTS (SELECT 1 FROM store_document WHERE f_id = doc_uuid) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found');
    END IF;

    SELECT f_version, f_status, f_sum, f_partner, f_doc_date, f_data
    INTO current_version, current_status, doc_sum, partner_id, doc_date, doc_data
    FROM store_document
    WHERE f_id = doc_uuid FOR UPDATE;

    IF (current_status <> 1) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_posted');
    END IF;

    IF (current_version <> doc_version) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'version_conflict');
    END IF;

    IF (paid_amount IS NULL OR paid_amount < 0) THEN
        SET paid_amount = 0;
    END IF;
    IF (paid_amount > doc_sum) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'paid_exceeds_sum');
    END IF;
    SET debt_amount = doc_sum - paid_amount;

    IF (paid_amount > 0 AND IFNULL(payment_type_id, 0) <= 0) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'cashbox_required_for_paid');
    END IF;
    IF (debt_amount > 0 AND IFNULL(partner_id, 0) <= 0) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'partner_required_for_debt');
    END IF;

    
    BEGIN
        DECLARE done_rev INT DEFAULT FALSE;
        DECLARE cur_rev CURSOR FOR
            SELECT f_session_id, COALESCE(SUM(f_credit), 0)
            FROM cash_operations
            WHERE f_order_id = doc_uuid
              AND f_session_id > 0
              AND f_affects_float = 1
            GROUP BY f_session_id;
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_rev = TRUE;
        OPEN cur_rev;
        rev_loop:
        LOOP
            FETCH cur_rev INTO old_session_id, old_float_credit;
            IF done_rev THEN LEAVE rev_loop; END IF;
            UPDATE cash_session
            SET f_amount_expected = f_amount_expected + old_float_credit
            WHERE f_id = old_session_id;
        END LOOP;
        CLOSE cur_rev;
    END;

    DELETE FROM cash_operations WHERE f_order_id = doc_uuid;
    DELETE FROM cash_debts WHERE f_doc_uuid = doc_uuid;

    IF (paid_amount > 0) THEN
        SET cashbox_id = payment_type_id;
        SET session_id = IFNULL((SELECT f_id
                                 FROM cash_session
                                 WHERE f_state = 1
                                   AND f_cashbox_id = cashbox_id
                                 ORDER BY f_id DESC
                                 LIMIT 1), 0);
        SET method_is_cash = IFNULL((SELECT f_is_cash
                                     FROM cash_box
                                     WHERE f_id = payment_type_id), IF(payment_type_id = 1, 1, 0));
        SET cash_op_dt = IF(TIME(IFNULL(doc_date, NOW())) = '00:00:00',
                            TIMESTAMP(DATE(IFNULL(doc_date, NOW())), CURTIME()),
                            doc_date);
        INSERT INTO cash_operations (f_cashbox_id, f_session_id, f_order_id, f_user, f_operation_type,
                                     f_datetime, f_credit, f_currency_id, f_affects_float)
        VALUES (cashbox_id, NULLIF(session_id, 0), doc_uuid, create_user, 3, cash_op_dt,
                paid_amount, IFNULL(currency_id, 1), IF(method_is_cash = 1, 1, 0));
        IF (method_is_cash = 1 AND IFNULL(session_id, 0) > 0) THEN
            UPDATE cash_session
            SET f_amount_expected = f_amount_expected - paid_amount
            WHERE f_id = session_id;
        END IF;
    END IF;
    IF (debt_amount > 0) THEN
        INSERT INTO cash_debts (f_date, f_partner, f_doc_type, f_doc_uuid, f_credit, f_debit, f_currency_id)
        VALUES (doc_date, partner_id, 1, doc_uuid, debt_amount, 0, IFNULL(currency_id, 1));
    END IF;

    SET doc_data = JSON_SET(
            IFNULL(doc_data, '{}'),
            '$.paid_amount', paid_amount,
            '$.cashbox_id', IFNULL(cashbox_id, 0),
            '$.payment_type_id', IFNULL(payment_type_id, 0),
            '$.currency_id', IFNULL(currency_id, 1)
        );

    UPDATE store_document
    SET f_data    = doc_data,
        f_version = f_version + 1
    WHERE f_id = doc_uuid;

    RETURN JSON_OBJECT('status', 0, 'version', current_version + 1, 'paid_amount', paid_amount);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_move` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_move`(params longtext) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE current_version int DEFAULT 0;
    DECLARE current_status int DEFAULT 0;
    DECLARE doc_uuid char(36) COLLATE latin1_general_ci DEFAULT JSON_VALUE(params, '$.doc_uuid');
    DECLARE store_out int DEFAULT CAST(JSON_VALUE(params, '$.doc_store_out') AS UNSIGNED);
    DECLARE store_in int DEFAULT CAST(JSON_VALUE(params, '$.doc_store_in') AS UNSIGNED);
    DECLARE doc_date datetime DEFAULT JSON_VALUE(params, '$.doc_date');
    DECLARE new_status int DEFAULT CAST(JSON_VALUE(params, '$.doc_status') AS UNSIGNED);
    DECLARE doc_user_id char(8) DEFAULT JSON_VALUE(params, '$.doc_user_id');

    DECLARE curr_item_id INT;
    DECLARE curr_user_item_id INT;
    DECLARE curr_qty_needed DECIMAL(14, 4);
    DECLARE curr_qty_orig DECIMAL(14, 4);
    DECLARE curr_row_id CHAR(36);
    DECLARE done INT DEFAULT FALSE;

    DECLARE take_qty DECIMAL(14, 4);
    DECLARE total_cost DECIMAL(14, 2) DEFAULT 0;
    DECLARE row_cost DECIMAL(14, 2);
    DECLARE unit_price DECIMAL(14, 2);
    DECLARE p_qty_arrived DECIMAL(14, 4);

    
    DECLARE item_cursor CURSOR FOR
        SELECT jt.item_id, jt.qty, jt.row_id
        FROM JSON_TABLE(params, '$.items[*]'
                        COLUMNS (
                            item_id INT PATH '$.item_id',
                            qty DECIMAL(14, 4) PATH '$.qty',
                            row_id CHAR(36) PATH '$.id'
                            )
             ) AS jt;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET sql_safe_updates = 0;
    SET current_status = -1;

    IF (IFNULL(store_out, 0) = 0 OR IFNULL(store_in, 0) = 0) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 4, 'msg', 'stores_required'));
    END IF;
    IF (store_out = store_in) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 5, 'msg', 'stores_must_differ'));
    END IF;

    
    
    INSERT IGNORE INTO store_document (f_id, f_status, f_version) VALUES (doc_uuid, -1, 0);

    SELECT f_version, f_status
    INTO current_version, current_status
    FROM store_document
    WHERE f_id = doc_uuid FOR UPDATE;

    IF (current_version > 0 AND current_version <> CAST(JSON_VALUE(params, '$.doc_version') AS UNSIGNED)) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'version_error'));
    END IF;

    
    IF (current_status = 1) THEN
        IF EXISTS (SELECT 1
                   FROM store_moves sm
                            JOIN store_stock ss ON sm.f_batch_id = ss.f_id
                   WHERE ss.f_doc = doc_uuid
                     AND ss.f_qty_in > 0
                     AND sm.f_doc <> doc_uuid) THEN
            RETURN JSON_COMPACT(JSON_OBJECT('status', 2, 'msg', 'already_sold_cannot_edit'));
        END IF;

        
        
        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        DELETE FROM store_stock WHERE f_doc = doc_uuid AND f_qty_in > 0;
        DELETE FROM store_moves WHERE f_doc = doc_uuid AND f_qty_in > 0;

        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id                                       AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q))          AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;
    END IF;

    
    
    IF (current_status = 1) THEN
        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> doc_uuid);
    END IF;

    DELETE FROM store_moves WHERE f_doc = doc_uuid;
    DELETE FROM store_stock WHERE f_doc = doc_uuid AND f_qty_in = 0 AND f_qty_left < 0;

    
    INSERT INTO store_document (f_id, f_status, f_doc_type, f_doc_date, f_store_out, f_store_in, f_user_id, f_version,
                                f_sum, f_data)
    VALUES (doc_uuid, new_status, 3, doc_date, store_out, store_in, doc_user_id, 1, 0,
            JSON_EXTRACT(params, '$.doc_data'))
    ON DUPLICATE KEY UPDATE f_status    = VALUES(f_status),
                            f_doc_type  = VALUES(f_doc_type),
                            f_doc_date  = VALUES(f_doc_date),
                            f_store_out = VALUES(f_store_out),
                            f_store_in  = VALUES(f_store_in),
                            f_user_id   = VALUES(f_user_id),
                            f_data      = VALUES(f_data),
                            f_version   = f_version + 1;

    DELETE FROM store_user WHERE f_doc = doc_uuid;
    INSERT INTO store_user (f_id, f_doc, f_item_id, f_qty, f_comment, f_row)
    SELECT jt.row_uuid, doc_uuid, jt.item_id, jt.qty, jt.comment, jt.row
    FROM JSON_TABLE(params, '$.items[*]'
                    COLUMNS (row_uuid CHAR(36) PATH '$.id', item_id INT PATH '$.item_id',
                        qty DECIMAL(14, 4) PATH '$.qty', comment varchar(255) PATH '$.comment', row int PATH '$.row')
         ) AS jt;

    
    IF (new_status = 1) THEN
        SET total_cost = 0;
        SET done = FALSE;
        OPEN item_cursor;
        item_loop:
        LOOP
            FETCH item_cursor INTO curr_user_item_id, curr_qty_needed, curr_row_id;
            IF done THEN
                LEAVE item_loop;
            END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id)
            INTO curr_item_id
            FROM c_goods
            WHERE f_id = curr_user_item_id;
            IF (IFNULL(curr_item_id, 0) = 0) THEN
                SET curr_item_id = curr_user_item_id;
            END IF;
            SET done = FALSE;

            SET curr_qty_orig = curr_qty_needed;
            SET row_cost = 0;

            fifo_block:
            BEGIN
                DECLARE b_done INT DEFAULT FALSE;
                DECLARE b_id CHAR(36);
                DECLARE b_qty_left DECIMAL(14, 4);
                DECLARE b_price DECIMAL(14, 2);

                DECLARE batch_cursor CURSOR FOR
                    SELECT f_id, f_qty_left, f_price
                    FROM store_stock
                    WHERE f_item_id = curr_item_id
                      AND f_store_id = store_out
                      AND f_qty_left > 0
                    ORDER BY f_batch_date ASC;

                DECLARE CONTINUE HANDLER FOR NOT FOUND SET b_done = TRUE;

                OPEN batch_cursor;
                batch_loop:
                LOOP
                    FETCH batch_cursor INTO b_id, b_qty_left, b_price;
                    IF b_done OR curr_qty_needed <= 0 THEN
                        LEAVE batch_loop;
                    END IF;

                    SET take_qty = LEAST(curr_qty_needed, b_qty_left);
                    UPDATE store_stock SET f_qty_left = f_qty_left - take_qty WHERE f_id = b_id;

                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out,
                                             f_price, f_total)
                    VALUES (UUID(), doc_uuid, curr_row_id, b_id, store_out, curr_item_id, take_qty, b_price,
                            take_qty * b_price);

                    SET curr_qty_needed = curr_qty_needed - take_qty;
                    SET row_cost = row_cost + (take_qty * b_price);
                END LOOP;
                CLOSE batch_cursor;
            END fifo_block;

            SET done = FALSE;

            IF curr_qty_needed > 0 THEN
                RETURN JSON_COMPACT(JSON_OBJECT(
                        'status', 6,
                        'msg', 'insufficient_stock',
                        'item_id', curr_user_item_id,
                        'shortage', curr_qty_needed
                                    ));
            END IF;

            SET unit_price = CASE WHEN curr_qty_orig > 0 THEN row_cost / curr_qty_orig ELSE 0 END;
            SET p_qty_arrived = curr_qty_orig;
            SET total_cost = total_cost + row_cost;

            UPDATE store_user
            SET f_price = unit_price,
                f_total = row_cost
            WHERE f_id = curr_row_id AND f_doc = doc_uuid;

            
            neg_block:
            BEGIN
                DECLARE done_neg INT DEFAULT FALSE;
                DECLARE neg_id CHAR(36);
                DECLARE neg_qty_abs DECIMAL(14, 4);
                DECLARE cur_neg CURSOR FOR SELECT f_id, ABS(f_qty_left)
                                           FROM store_stock
                                           WHERE f_item_id = curr_item_id
                                             AND f_store_id = store_in
                                             AND f_qty_left < 0
                                           ORDER BY f_batch_date ASC;
                DECLARE CONTINUE HANDLER FOR NOT FOUND SET done_neg = TRUE;
                OPEN cur_neg;
                neg_loop:
                LOOP
                    FETCH cur_neg INTO neg_id, neg_qty_abs;
                    IF done_neg OR p_qty_arrived <= 0 THEN
                        LEAVE neg_loop;
                    END IF;
                    SET neg_qty_abs = CASE WHEN p_qty_arrived >= neg_qty_abs THEN neg_qty_abs ELSE p_qty_arrived END;

                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in,
                                             f_price, f_total)
                    VALUES (UUID(), doc_uuid, curr_row_id, neg_id, store_in, curr_item_id, neg_qty_abs, unit_price,
                            neg_qty_abs * unit_price);

                    
                    UPDATE store_stock
                    SET f_qty_in     = f_qty_in + neg_qty_abs,
                        f_qty_left   = f_qty_left + neg_qty_abs,
                        f_price      = unit_price,
                        f_doc        = doc_uuid,
                        f_doc_row_id = curr_row_id
                    WHERE f_id = neg_id;
                    UPDATE store_moves SET f_price = unit_price, f_total = f_qty_out * unit_price WHERE f_batch_id = neg_id;

                    SET p_qty_arrived = p_qty_arrived - neg_qty_abs;
                END LOOP;
                CLOSE cur_neg;
            END neg_block;

            IF p_qty_arrived > 0 THEN
                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_in, f_price,
                                         f_total)
                VALUES (UUID(), doc_uuid, curr_row_id, curr_row_id, store_in, curr_item_id, p_qty_arrived,
                        unit_price, p_qty_arrived * unit_price);

                INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id, f_qty_in,
                                         f_qty_left, f_price)
                VALUES (curr_row_id, doc_uuid, curr_row_id, doc_date, store_in, curr_item_id, p_qty_arrived,
                        p_qty_arrived, unit_price);
            END IF;
        END LOOP;
        CLOSE item_cursor;
    END IF;

    UPDATE store_document SET f_sum = total_cost WHERE f_id = doc_uuid;

    RETURN JSON_COMPACT(JSON_OBJECT(
            'status', 0,
            'cost', total_cost,
            'version', IFNULL(current_version, 0) + 1
                        ));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_move_delete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_move_delete`(p_doc_uuid CHAR(36)) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE v_status INT;
    
    IF NOT EXISTS (SELECT 1 FROM store_document WHERE f_id = p_doc_uuid) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'document_not_found'));
    END IF;
    SELECT f_status INTO v_status FROM store_document WHERE f_id = p_doc_uuid FOR UPDATE;
    IF v_status IS NULL THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'document_not_found'));
    END IF;

    IF v_status = 1 THEN
        SET sql_safe_updates = 0;

        IF EXISTS (SELECT 1
                   FROM store_moves sm
                            JOIN store_stock ss ON sm.f_batch_id = ss.f_id
                   WHERE ss.f_doc = p_doc_uuid
                     AND ss.f_qty_in > 0
                     AND sm.f_doc <> p_doc_uuid) THEN
            RETURN JSON_COMPACT(JSON_OBJECT('status', 2, 'msg', 'already_sold_cannot_delete'));
        END IF;

        
        
        UPDATE store_stock ss
            JOIN (SELECT sm.f_batch_id, SUM(sm.f_qty_in) AS healed
                  FROM store_moves sm
                  WHERE sm.f_doc = p_doc_uuid
                    AND sm.f_qty_in > 0
                    AND sm.f_doc_row_id <> sm.f_batch_id
                  GROUP BY sm.f_batch_id) h ON h.f_batch_id = ss.f_id
        SET ss.f_qty_in     = ss.f_qty_in - h.healed,
            ss.f_qty_left   = ss.f_qty_left - h.healed,
            ss.f_price      = IF(ss.f_qty_in > 0, ss.f_price, 0),
            ss.f_doc        = IF(ss.f_qty_in > 0 AND ss.f_doc <> p_doc_uuid, ss.f_doc, NULL),
            ss.f_doc_row_id = IF(ss.f_doc IS NOT NULL, ss.f_doc_row_id, NULL);

        DELETE FROM store_stock WHERE f_doc = p_doc_uuid AND f_qty_in > 0;
        DELETE FROM store_moves WHERE f_doc = p_doc_uuid AND f_qty_in > 0;

        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id                                       AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q))          AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = p_doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = p_doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = p_doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;

        DELETE ss
        FROM store_stock ss
        WHERE ss.f_doc = p_doc_uuid
          AND ss.f_qty_in = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves WHERE f_batch_id = ss.f_id AND f_doc <> p_doc_uuid);

        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = p_doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> p_doc_uuid);

        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
    END IF;

    DELETE FROM store_user WHERE f_doc = p_doc_uuid;
    DELETE FROM store_document WHERE f_id = p_doc_uuid;
    RETURN JSON_COMPACT(JSON_OBJECT('status', 0, 'msg', 'ok'));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_output` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_output`(params longtext) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_general_ci
BEGIN
    DECLARE current_version int DEFAULT 0;
    DECLARE current_status int DEFAULT 0;
    DECLARE doc_uuid char(36) COLLATE latin1_general_ci DEFAULT JSON_VALUE(params, '$.doc_uuid');
    DECLARE store_id int DEFAULT JSON_VALUE(params, '$.doc_store_out');
    DECLARE doc_date datetime DEFAULT JSON_VALUE(params, '$.doc_date');
    DECLARE new_status int DEFAULT CAST(JSON_VALUE(params, '$.doc_status') AS UNSIGNED);

    DECLARE curr_item_id INT;
    DECLARE curr_user_item_id INT;
    DECLARE curr_qty_needed DECIMAL(14, 4);
    DECLARE curr_row_id CHAR(36);
    DECLARE done INT DEFAULT FALSE;

    DECLARE v_neg_id CHAR(36);
    DECLARE take_qty DECIMAL(14, 4);
    DECLARE total_cost DECIMAL(14, 2) DEFAULT 0;
    DECLARE last_input_price DECIMAL(14, 2);

    
    DECLARE item_cursor CURSOR FOR
        SELECT jt.item_id, jt.qty, jt.row_id
        FROM JSON_TABLE(params, '$.items[*]'
                        COLUMNS (
                            item_id INT PATH '$.item_id',
                            qty DECIMAL(14, 4) PATH '$.qty',
                            row_id CHAR(36) PATH '$.id'
                            )
             ) AS jt;

    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    
    SET current_status = -1;

    
    
    INSERT IGNORE INTO store_document (f_id, f_status, f_version) VALUES (doc_uuid, -1, 0);

    SELECT f_version, f_status
    INTO current_version, current_status
    FROM store_document
    WHERE f_id = doc_uuid FOR
    UPDATE;

    
    IF (current_version > 0 AND current_version <> CAST(JSON_VALUE(params, '$.doc_version') AS UNSIGNED)) THEN
        RETURN JSON_COMPACT(JSON_OBJECT('status', 1, 'msg', 'version_error'));
    END IF;

    
    IF (current_status = 1) THEN
        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id                                       AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q))          AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = doc_uuid)) hx ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;
    END IF;

    
    
    IF (current_status = 1) THEN
        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> doc_uuid);
    END IF;

    DELETE FROM store_moves WHERE f_doc = doc_uuid;
    DELETE FROM store_stock WHERE f_doc = doc_uuid AND f_qty_in = 0 AND f_qty_left < 0;

    
    INSERT INTO store_document (f_id, f_status, f_doc_type, f_doc_date, f_store_out, f_user_id, f_version, f_data)
    VALUES (doc_uuid, new_status, 2, doc_date, store_id, JSON_VALUE(params, '$.doc_user_id'), 1,
            JSON_EXTRACT(params, '$.doc_data'))
    ON DUPLICATE KEY UPDATE f_status    = VALUES(f_status),
                            f_doc_type  = VALUES(f_doc_type),
                            f_doc_date  = VALUES(f_doc_date),
                            f_store_out = VALUES(f_store_out),
                            f_user_id   = VALUES(f_user_id),
                            f_data      = VALUES(f_data),
                            f_version   = f_version + 1;

    
    DELETE FROM store_user WHERE f_doc = doc_uuid;
    INSERT INTO store_user (f_id, f_doc, f_item_id, f_qty, f_comment, f_row)
    SELECT jt.row_uuid, doc_uuid, jt.item_id, jt.qty, jt.comment, jt.row
    FROM JSON_TABLE(params, '$.items[*]'
                    COLUMNS (row_uuid CHAR(36) PATH '$.id', item_id INT PATH '$.item_id',
                        qty DECIMAL(14, 4) PATH '$.qty', comment varchar(255) PATH '$.comment', row int PATH '$.row')
         ) AS jt;

    
    IF (new_status = 1) THEN
        SET total_cost = 0;
        SET done = FALSE; 
        OPEN item_cursor;

        item_loop:
        LOOP
            FETCH item_cursor INTO curr_user_item_id, curr_qty_needed, curr_row_id;
            IF done THEN
                LEAVE item_loop;
            END IF;

            SELECT IFNULL(NULLIF(f_storeid, 0), f_id)
            INTO curr_item_id
            FROM c_goods
            WHERE f_id = curr_user_item_id;
            IF (IFNULL(curr_item_id, 0) = 0) THEN
                SET curr_item_id = curr_user_item_id;
            END IF;
            SET done = FALSE;

            fifo_block:
            BEGIN
                DECLARE b_done INT DEFAULT FALSE;
                DECLARE b_id CHAR(36);
                DECLARE b_qty_left DECIMAL(14, 4);
                DECLARE b_price DECIMAL(14, 2);

                DECLARE batch_cursor CURSOR FOR
                    SELECT f_id, f_qty_left, f_price
                    FROM store_stock
                    WHERE f_item_id = curr_item_id
                      AND f_store_id = store_id
                      AND f_qty_left > 0
                    ORDER BY f_batch_date ASC;

                
                DECLARE CONTINUE HANDLER FOR NOT FOUND SET b_done = TRUE;

                OPEN batch_cursor;
                batch_loop:
                LOOP
                    FETCH batch_cursor INTO b_id, b_qty_left, b_price;
                    IF b_done OR curr_qty_needed <= 0 THEN
                        LEAVE batch_loop;
                    END IF;

                    SET take_qty = LEAST(curr_qty_needed, b_qty_left);

                    UPDATE store_stock SET f_qty_left = f_qty_left - take_qty WHERE f_id = b_id;

                    INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out,
                                             f_price, f_total)
                    VALUES (UUID(), doc_uuid, curr_row_id, b_id, store_id, curr_item_id, take_qty, b_price,
                            take_qty * b_price);

                    SET curr_qty_needed = curr_qty_needed - take_qty;
                    SET total_cost = total_cost + (take_qty * b_price);
                END LOOP;
                CLOSE batch_cursor;
            END fifo_block;

            
            SET done = FALSE;

            
            IF curr_qty_needed > 0 THEN
                SET v_neg_id = UUID();
                SELECT IFNULL(f_lastinputprice, 0) INTO last_input_price FROM c_goods WHERE f_id = curr_item_id;

                INSERT INTO store_stock (f_id, f_doc, f_doc_row_id, f_batch_date, f_store_id, f_item_id, f_qty_in,
                                         f_qty_left, f_price)
                VALUES (v_neg_id, doc_uuid, curr_row_id, doc_date, store_id, curr_item_id, 0, -curr_qty_needed,
                        last_input_price);

                INSERT INTO store_moves (f_id, f_doc, f_doc_row_id, f_batch_id, f_store_id, f_item_id, f_qty_out,
                                         f_price, f_total)
                VALUES (UUID(), doc_uuid, curr_row_id, v_neg_id, store_id, curr_item_id, curr_qty_needed,
                        last_input_price, curr_qty_needed * last_input_price);

                SET total_cost = total_cost + (curr_qty_needed * last_input_price);
            END IF;
        END LOOP;
        CLOSE item_cursor;

        
        UPDATE store_user su
            JOIN (SELECT f_doc_row_id, SUM(f_total) AS row_total, SUM(f_qty_out) AS row_qty
                  FROM store_moves
                  WHERE f_doc = doc_uuid
                  GROUP BY f_doc_row_id) AS sm
            ON su.f_id = sm.f_doc_row_id
        SET su.f_price = sm.row_total / NULLIF(sm.row_qty, 0),
            su.f_total = sm.row_total
        WHERE su.f_doc = doc_uuid;
    END IF;

    
    UPDATE store_document SET f_sum = total_cost WHERE f_id = doc_uuid;

    RETURN JSON_COMPACT(JSON_OBJECT('status', 0, 'cost', total_cost));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_store2_output_delete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_store2_output_delete`(p_doc_uuid CHAR(36)) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
    DECLARE v_status INT;
    
    IF NOT EXISTS (SELECT 1 FROM store_document WHERE f_id = p_doc_uuid) THEN
        RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found');
    END IF;
    SELECT f_status INTO v_status FROM store_document WHERE f_id = p_doc_uuid FOR UPDATE;
    IF v_status IS NULL THEN RETURN JSON_OBJECT('status', 1, 'msg', 'document_not_found'); END IF;

    IF v_status = 1 THEN
        SET sql_safe_updates = 0;

        
        
        
        UPDATE store_moves sm_main
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sm_main.f_batch_id = x.rid AND sm_main.f_doc_row_id = x.rid
        SET sm_main.f_qty_in = sm_main.f_qty_in + x.qmerge,
            sm_main.f_total  = (sm_main.f_qty_in + x.qmerge) * sm_main.f_price;

        UPDATE store_stock sr
            INNER JOIN (SELECT b.rid, SUM(b.qmerge) AS qmerge
                        FROM (SELECT am.f_doc_row_id                                     AS rid,
                                     LEAST(o.qty_out, ss.f_qty_in, am.abs_q)             AS qmerge
                              FROM store_stock ss
                                  JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                        FROM store_moves
                                        WHERE f_doc = p_doc_uuid
                                        GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                                  JOIN (SELECT DISTINCT sm_in.f_batch_id
                                        FROM store_moves sm_in
                                        WHERE sm_in.f_qty_in > 0
                                          AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                                  JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                        FROM store_moves
                                        WHERE f_qty_in > 0
                                          AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                        GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                              WHERE ss.f_qty_left = 0
                                AND ss.f_qty_in > 0) b
                        GROUP BY b.rid) x ON sr.f_id = x.rid
        SET sr.f_qty_in = sr.f_qty_in + x.qmerge,
            sr.f_qty_left = sr.f_qty_left + x.qmerge;

        UPDATE store_stock ss
            INNER JOIN (SELECT am.f_batch_id                                       AS nid,
                               SUM(LEAST(o.qty_out, ss.f_qty_in, am.abs_q))          AS qmerge
                        FROM store_stock ss
                            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                                  FROM store_moves
                                  WHERE f_doc = p_doc_uuid
                                  GROUP BY f_batch_id) o ON o.f_batch_id = ss.f_id
                            JOIN (SELECT DISTINCT sm_in.f_batch_id
                                  FROM store_moves sm_in
                                  WHERE sm_in.f_qty_in > 0
                                    AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
                            JOIN (SELECT f_batch_id, f_doc_row_id, SUM(f_qty_in) AS abs_q
                                  FROM store_moves
                                  WHERE f_qty_in > 0
                                    AND f_doc_row_id <> f_batch_id
                                          AND f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)
                                  GROUP BY f_batch_id, f_doc_row_id) am ON am.f_batch_id = ss.f_id
                        WHERE ss.f_qty_left = 0
                          AND ss.f_qty_in > 0
                        GROUP BY am.f_batch_id) d ON ss.f_id = d.nid
        SET ss.f_qty_in = ss.f_qty_in - d.qmerge,
            ss.f_qty_left = 0;

        
        
        UPDATE store_stock ss
            JOIN (SELECT f_batch_id, SUM(f_qty_out) AS qty_out
                  FROM store_moves
                  WHERE f_doc = p_doc_uuid
                  GROUP BY f_batch_id) sm ON sm.f_batch_id = ss.f_id
            LEFT JOIN (SELECT DISTINCT sm_in.f_batch_id
                       FROM store_moves sm_in
                       WHERE sm_in.f_qty_in > 0
                         AND sm_in.f_doc_row_id <> sm_in.f_batch_id
                                          AND sm_in.f_batch_id IN (SELECT dm.f_batch_id FROM store_moves dm WHERE dm.f_doc = p_doc_uuid)) hx ON hx.f_batch_id = ss.f_id
        SET ss.f_qty_left = ss.f_qty_left + sm.qty_out
        WHERE hx.f_batch_id IS NULL;

        DELETE sm_abs
        FROM store_moves sm_abs
            INNER JOIN (SELECT DISTINCT f_batch_id AS bid
                        FROM store_moves
                        WHERE f_doc = p_doc_uuid) om ON om.bid = sm_abs.f_batch_id
        WHERE sm_abs.f_qty_in > 0
          AND sm_abs.f_doc_row_id <> sm_abs.f_batch_id;

        
        DELETE ss
        FROM store_stock ss
        WHERE ss.f_doc = p_doc_uuid
          AND ss.f_qty_in = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves WHERE f_batch_id = ss.f_id AND f_doc <> p_doc_uuid);

        DELETE ss
        FROM store_stock ss
            JOIN (SELECT DISTINCT f_batch_id AS bid FROM store_moves WHERE f_doc = p_doc_uuid) b ON b.bid = ss.f_id
        WHERE ss.f_qty_in = 0
          AND ss.f_qty_left = 0
          AND NOT EXISTS (SELECT 1 FROM store_moves sm WHERE sm.f_batch_id = ss.f_id AND sm.f_doc <> p_doc_uuid);

        DELETE FROM store_moves WHERE f_doc = p_doc_uuid;
    END IF;

    DELETE FROM store_user WHERE f_doc = p_doc_uuid;
    DELETE FROM store_document WHERE f_id = p_doc_uuid;
    RETURN JSON_OBJECT('status', 0, 'msg', 'ok');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_unknown_tr` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_unknown_tr`(`params` JSON
) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
SELECT f_en INTO @en FROM s_translator WHERE f_en=JSON_VALUE(params, '$.f_en');
if (@en IS NULL) then
INSERT INTO s_translator(f_en, f_am, f_ru) VALUES (JSON_VALUE(params, '$.f_en'), '', '');
END if;
RETURN JSON_OBJECT('status', 1, 'data', 'success');
end ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `sf_vip_init` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `sf_vip_init`(`params` JSON
) RETURNS longtext CHARSET utf8mb4 COLLATE utf8mb4_bin
BEGIN
declare part1 json;
declare part2 json;
declare dish longtext;
declare translation json;
declare tables json;
select json_arrayagg(JSON_OBJECT('f_id', f_id, 'f_name', f_name)) INTO part1 from d_part1;

select json_arrayagg(JSON_OBJECT('f_id', p.f_id, 'f_part', p.f_part, 'f_name', p.f_name, 'f_image', coalesce(s.f_data, ''))) INTO part2
                  from d_part2 p 
                  left join s_images s on s.f_id=p.f_image;

select json_arrayagg(JSON_OBJECT('f_part', d.f_part, 'f_dish', m.f_dish, 'f_name', d.f_name, 
	'f_price', m.f_price, 'f_print1', m.f_print1, 'f_print2', m.f_print2, 
   'f_image', coalesce(s.f_data, ''), 'f_comment', coalesce(d.f_comment, ''), 'f_cookingtime', d.f_cookingtime,
	'f_adgt', COALESCE(d.f_adgt, p2.f_adgCode) ))
   INTO dish
                  from d_menu m 
                  left join d_dish d on d.f_id=m.f_dish 
                  left join s_images s on s.f_id=d.f_image 
                  LEFT JOIN d_part2 p2 ON p2.f_id=d.f_part
                  where m.f_state=1 and m.f_menu=JSON_VALUE(params, '$.f_menu');
                  
SELECT json_arrayagg(JSON_OBJECT('f_en', f_en, 'f_am', f_am, 'f_ru', f_ru)) INTO translation
FROM s_translator;    

SELECT json_arrayagg(JSON_OBJECT('f_id', t.f_id, 'f_order', coalesce(h.f_id, ''), 'f_name', t.f_name)) INTO tables
FROM h_tables t
LEFT JOIN o_header h ON h.f_table=t.f_id AND h.f_state=1
WHERE t.f_hall=1;              
						
RETURN JSON_OBJECT('part1', json_detailed(part1), 'part2', json_detailed(part2), 'dish', json_detailed(dish), 'translator', json_detailed(translation),
	'tables', json_detailed(TABLES));						                 
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sf_create_return_of_sale` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sf_create_return_of_sale`(
	IN `params` JSON
)
BEGIN
DECLARE id CHAR(36) COLLATE UTF8_GENERAL_CI DEFAULT JSON_VALUE(params, '$.id');
DECLARE goods JSON;
DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;


SELECT CURRENT_TIMESTAMP() INTO @t1;

SELECT json_arrayagg(JSON_OBJECT('f_id', g.f_id, 'f_goods', g.f_goods, 'f_price', ad.f_price, 'f_qty', g.f_qty, 'f_returnfrom', g.f_returnfrom)) INTO goods
	FROM o_goods g 
	LEFT JOIN o_goods gr ON gr.f_id=g.f_returnfrom 
	LEFT JOIN a_store_draft ad ON ad.f_id=gr.f_storerec 
	WHERE g.f_header=id;
	
	SELECT CONCAT_WS(' ', 'Վերադարձ', CONCAT(oh.f_prefix, oh.f_hallid)), 
		f_amounttotal, f_datecash, f_hall , f_currency, f_id
		INTO @COMMENT, @total, @return_date, @hall, @curr, @orderid
		FROM o_header oh WHERE oh.f_id=id;
	INSERT INTO b_clients_debts (f_order, f_date, f_costumer, f_amount, f_source, f_flag, f_currency) 
		VALUES (@orderid, @return_date, JSON_VALUE(params, '$.partner'), @total*-1, 2, @hall, @curr);
	
	SET @aheader_id = UUID();
	SELECT JSON_OBJECT(
		'f_accepted', JSON_VALUE(params, '$.user'),
		'f_passed', JSON_VALUE(params, '$.user'),
		'f_invoice', '',
		'f_invoicedate', NULL,
		'f_storein', cast(JSON_VALUE(params, '$.storein') AS UNSIGNED), 
		'f_storeout', 0,
		'f_complectationcode', 0,
		'f_complectationqty', 0,
		'f_cashdoc', '',
		'f_basedonsale', 1,
		'f_saleuuid', id
	) INTO @headerbody;
	SELECT JSON_OBJECT(
		'f_id', @aheader_id,
		'f_userid', NULL,
		'f_state', 1,
		'f_nodebtop', 1,
		'f_type', 1,
		'f_date', JSON_VALUE(params, '$.date'),
		'f_operator',JSON_VALUE(params, '$.user'),
		'f_comment', @COMMENT,
		'f_partner', JSON_VALUE(params, '$.partner'),
		'f_amount', 0,
		'f_currency', JSON_VALUE(params, '$.currency'),
		'f_storein', cast(JSON_VALUE(params, '$.storein') AS UNSIGNED),
		'f_storeout', 0,
		'partner', JSON_DETAILED(JSON_OBJECT('partner', JSON_VALUE(params, '$.partner'))),
		'f_reason', 9) INTO @aheader;    
	SET @i = 0;
	SET @draft_goods = JSON_ARRAY();
	while (@i < JSON_LENGTH(goods)) DO
		SELECT JSON_EXTRACT(goods, CONCAT('$[', @i, ']')) INTO @g;
		SELECT JSON_OBJECT(
			'f_id', JSON_VALUE(@g, '$.f_id'),
			'f_goods', JSON_VALUE(@g, '$.f_goods'),
			'f_qty', JSON_VALUE(@g, '$.f_qty'),
			'f_price', JSON_VALUE(@g, '$.f_price'),
			'f_validto', NULL,
			'f_comment', '',
			'f_row', @i) INTO @d;
		SELECT JSON_MERGE(@draft_goods, @d) INTO @draft_goods;
		SET @i = @i + 1;
	END while;
	SET @store_session = UUID();
	SELECT JSON_OBJECT(
		'session', @store_session,
		'donotcheckstore', 0,
		'header', JSON_DETAILED(@aheader),
		'body', JSON_DETAILED(@headerbody),
		'goods', JSON_DETAILED(@draft_goods)
		) INTO @headerparams;
	CALL sf_create_store_document(@headerparams);

SELECT CURRENT_TIMESTAMP() INTO @t2;
INSERT INTO a_result (f_session, f_timestamp, f_done, f_elapsed, f_request, f_result) 
	VALUES (JSON_VALUE(params, '$.session'), @t1, @t2, TIMESTAMPDIFF(SECOND, @t1, @t2), params, 
	JSON_OBJECT('status', 1, 'message', 'ok'));

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sf_create_shop_order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sf_create_shop_order`(params JSON)
sp:
BEGIN

    DECLARE jfiscal json;
    DECLARE jdata json DEFAULT '{}';

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK;
            RESIGNAL;
        END;



    SELECT CURRENT_TIMESTAMP() INTO @t1;
    SELECT JSON_EXTRACT(params, '$.header') INTO @jh;
    SELECT JSON_EXTRACT(params, '$.draft') INTO @jd;
    SELECT JSON_EXTRACT(params, '$.goods') INTO @jg;
    SELECT JSON_EXTRACT(params, '$.history') INTO @jhistory;
    SELECT JSON_EXTRACT(params, '$.accumulate') INTO @jaccumulate;
    SELECT JSON_EXTRACT(params, '$.flags') INTO @flags;
    SELECT JSON_OBJECT('status', CAST(1 AS INT), 'message', '') INTO @result;
    SELECT JSON_EXTRACT(params, '$.fiscal') INTO jfiscal;
    SELECT sv.f_value
    INTO @cashid
    FROM s_settings_values sv
    WHERE sv.f_key = 32
      AND f_settings = (SELECT f_settings FROM h_halls WHERE f_id = JSON_VALUE(@jh, '$.f_hall') LIMIT 1);
    SELECT sv.f_value
    INTO @nocashid
    FROM s_settings_values sv
    WHERE sv.f_key = 35
      AND f_settings = (SELECT f_settings FROM h_halls WHERE f_id = JSON_VALUE(@jh, '$.f_hall') LIMIT 1);

    START TRANSACTION;


    SELECT f_id INTO @tid FROM o_header WHERE f_id = JSON_VALUE(@jh, '$.f_id');
    IF (@tid IS NOT NULL) THEN
        SELECT f_id INTO @t FROM a_header_cash WHERE f_oheader = JSON_VALUE(@jh, '$.f_id');
        DELETE FROM b_clients_debts WHERE f_order = JSON_VALUE(@jh, '$.f_id');
        DELETE FROM e_cash WHERE f_header = @t;
        DELETE FROM a_header_cash WHERE f_id = @t;
        DELETE FROM a_header WHERE f_id = @t;
        DELETE FROM o_goods WHERE f_header = JSON_VALUE(@jh, '$.f_id');
        DELETE FROM b_history WHERE f_id = JSON_VALUE(@jh, '$.f_id');
        DELETE FROM o_header WHERE f_id = JSON_VALUE(@jh, '$.f_id');
        DELETE FROM o_header_flags WHERE f_id = JSON_VALUE(@jh, '$.f_id');
    END IF;

    DELETE FROM o_draft_sale WHERE f_id = JSON_VALUE(@jh, '$.f_id');


    IF JSON_VALUE(@jh, '$.f_hallid') = 0 OR JSON_VALUE(@jh, '$.f_hallid') IS NULL THEN
        SELECT f_counter + 1, f_prefix
        INTO @counter, @prefix
        FROM h_halls
        WHERE f_id = JSON_VALUE(@jh, '$.f_hall') FOR
        UPDATE;
        UPDATE h_halls SET f_counter=@counter WHERE f_id = JSON_VALUE(@jh, '$.f_hall');
        SET @jh = JSON_SET(@jh, '$.f_hallid', @counter);
        SET @jh = JSON_SET(@jh, '$.f_prefix', @prefix);
        SET @result = JSON_SET(@result, '$.f_hallid', @counter);
        SET @result = JSON_SET(@result, '$.f_prefix', @prefix);
    END IF;



    SET jdata = JSON_SET(jdata, '$.f_fiscal', COALESCE(JSON_COMPACT(jfiscal), JSON_OBJECT()));
    INSERT INTO `o_header` (`f_id`, `f_hallid`, `f_prefix`, `f_state`, `f_hall`,
                            `f_table`, `f_dateOpen`, `f_dateClose`, `f_dateCash`, `f_timeOpen`,
                            `f_timeClose`, `f_cashier`, `f_staff`, `f_comment`, `f_print`,
                            `f_amountTotal`, `f_amountCash`, `f_amountCard`, `f_amountprepaid`, `f_amountBank`,
                            `f_amountcredit`, `f_amountIdram`, `f_amountTelcell`, `f_amountDebt`, `f_amountPayX`,
                            `f_amountOther`, `f_amountService`, `f_amountDiscount`,
                            `f_serviceFactor`, `f_discountFactor`, `f_creditCardId`, `f_otherId`, `f_shift`,
                            `f_source`, `f_saletype`, `f_partner`, `f_currentstaff`, `f_guests`, `f_precheck`,
                            `f_cash`, `f_change`, `f_hotel`, `f_currency`, `f_taxpayertin`, `f_data`)
    VALUES (JSON_VALUE(@jh, '$.f_id'), @counter, @prefix, JSON_VALUE(@jh, '$.f_state'), JSON_VALUE(@jh, '$.f_hall'),
            JSON_VALUE(@jh, '$.f_table'), JSON_VALUE(@jh, '$.f_dateopen'), JSON_VALUE(@jh, '$.f_dateclose'),
            JSON_VALUE(@jh, '$.f_datecash'), JSON_VALUE(@jh, '$.f_timeopen'),
            JSON_VALUE(@jh, '$.f_timeclose'), JSON_VALUE(@jh, '$.f_cashier'), JSON_VALUE(@jh, '$.f_staff'),
            JSON_VALUE(@jh, '$.f_comment'), JSON_VALUE(@jh, '$.f_print'),
            JSON_VALUE(@jh, '$.f_amounttotal'), JSON_VALUE(@jh, '$.f_amountcash'), JSON_VALUE(@jh, '$.f_amountcard'),
            JSON_VALUE(@jh, '$.f_amountprepaid'), JSON_VALUE(@jh, '$.f_amountbank'),
            JSON_VALUE(@jh, '$.f_amountcredit'), JSON_VALUE(@jh, '$.f_amountidram'),
            JSON_VALUE(@jh, '$.f_amounttelcell'), JSON_VALUE(@jh, '$.f_amountdebt'), JSON_VALUE(@jh, '$.f_amountpayx'),
            JSON_VALUE(@jh, '$.f_amountother'), JSON_VALUE(@jh, '$.f_amountservice'),
            JSON_VALUE(@jh, '$.f_amountdiscount'),
            JSON_VALUE(@jh, '$.f_servicefactor'), JSON_VALUE(@jh, '$.f_discountfactor'),
            JSON_VALUE(@jh, '$.f_creditcardid'), JSON_VALUE(@jh, '$.f_otherid'), JSON_VALUE(@jh, '$.f_shift'),
            JSON_VALUE(@jh, '$.f_source'), JSON_VALUE(@jh, '$.f_saletype'), JSON_VALUE(@jh, '$.f_partner'),
            JSON_VALUE(@jh, '$.f_currentstaff'), JSON_VALUE(@jh, '$.f_guests'), JSON_VALUE(@jh, '$.f_precheck'),
            JSON_VALUE(@jh, '$.f_cash'), JSON_VALUE(@jh, '$.f_change'), JSON_VALUE(@jh, '$.f_hotel'),
            JSON_VALUE(@jh, '$.f_currency'), JSON_VALUE(@jh, '$.f_taxpayertin'),
            jdata);



    INSERT INTO o_header_flags(f_id, f_1, f_2, f_3, f_4, f_5)
    VALUES (JSON_VALUE(@jh, '$.f_id'),
            JSON_VALUE(@flags, '$.f_1'), JSON_VALUE(@flags, '$.f_2'), JSON_VALUE(@flags, '$.f_3'),
            JSON_VALUE(@flags, '$.f_4'), JSON_VALUE(@flags, '$.f_5'));


    INSERT INTO a_result(f_request, f_result) VALUES ('tuta7', JSON_VALUE(@jh, '$.f_id'));

    INSERT INTO o_draft_sale (f_id, f_state, f_date, f_datefor)
    VALUES (JSON_VALUE(@jh, '$.f_id'), JSON_VALUE(@jh, '$.f_state'), JSON_VALUE(@jh, '$.f_datecash'),
            JSON_VALUE(@jd, 'f_delivery'));


    IF (JSON_VALUE(@jhistory, '$.f_type') > 0) THEN
        
        DELETE FROM b_history WHERE f_id = JSON_VALUE(@jh, '$.f_id');
        INSERT INTO b_history (f_id, f_type, f_card, f_value, f_data)
        VALUES (JSON_VALUE(@jh, '$.f_id'), JSON_VALUE(@jhistory, '$.f_type'), JSON_VALUE(@jhistory, '$.f_card'),
                JSON_VALUE(@jhistory, '$.f_value'), JSON_VALUE(@jhistory, '$.f_data'));
    END IF;



    IF (@jaccumulate IS NOT NULL) THEN
        IF (JSON_VALUE(@jaccumulate, '$.accumulatespend') > 0) THEN
            INSERT INTO b_gift_card_history (f_card, f_trsale, f_amount)
            VALUES (JSON_VALUE(@jaccumulate, '$.card'), JSON_VALUE(@jh, '$.f_id'),
                    COALESCE(JSON_VALUE(@jaccumulate, '$.accumulatespend'), 0) * -1);
        ELSE
            INSERT INTO b_gift_card_history (f_card, f_trsale, f_amount)
            VALUES (JSON_VALUE(@jaccumulate, '$.card'), JSON_VALUE(@jh, '$.f_id'),
                    COALESCE(JSON_VALUE(@jaccumulate, '$.accumulate'), 0));
        END IF;
    END IF;



    SET @i = 0;
    SET @needstore = 0;
    WHILE (@i < JSON_LENGTH(@jg))
        DO
            SELECT JSON_EXTRACT(@jg, CONCAT('$[', @i, ']')) INTO @g;
            SET @store = JSON_VALUE(@g, '$.f_store');
            IF (JSON_VALUE(@g, '$.f_isservice') = 0) THEN
                SET @needstore = 1;
            END IF;
            INSERT INTO `o_goods` (`f_id`, `f_header`, `f_body`, `f_store`, `f_goods`, `f_qty`,
                                   `f_price`, `f_total`, `f_tax`, `f_sign`, `f_taxdept`, `f_adgcode`, `f_row`,
                                   `f_storerec`, `f_discountfactor`, `f_discountmode`, `f_return`, `f_returnfrom`,
                                   `f_discountAmount`, `f_isservice`, `f_amountAccumulate`, `f_emarks`)
            VALUES (JSON_VALUE(@g, '$.f_id'), JSON_VALUE(@jh, '$.f_id'), '', JSON_VALUE(@g, '$.f_store'),
                    JSON_VALUE(@g, '$.f_goods'), JSON_VALUE(@g, '$.f_qty'),
                    JSON_VALUE(@g, '$.f_price'), JSON_VALUE(@g, '$.f_total'), JSON_VALUE(@g, '$.f_tax'),
                    JSON_VALUE(@g, '$.f_sign'), JSON_VALUE(@g, '$.f_taxdebt'), JSON_VALUE(@g, '$.f_adgcode'),
                    JSON_VALUE(@g, '$.f_row'),
                    JSON_VALUE(@g, '$.f_id'), JSON_VALUE(@g, '$.f_discountfactor'), JSON_VALUE(@g, '$.f_discountmode'),
                    JSON_VALUE(@g, '$.f_return'), JSON_VALUE(@g, '$.f_returnfrom'),
                    JSON_VALUE(@g, '$.f_discountamount'), JSON_VALUE(@g, '$.f_isservice'),
                    JSON_VALUE(@g, '$.f_amountaccumulate'), JSON_VALUE(@g, '$.f_emarks'));
            UPDATE a_store_sale
            SET f_qty=f_qty - JSON_VALUE(@g, '$.f_qty'),
                f_qtyprogram=f_qtyprogram - JSON_VALUE(@g, '$.f_qty')
            WHERE f_goods = JSON_VALUE(@g, '$.f_goods')
              AND f_store = JSON_VALUE(@g, '$.f_store');

            
            IF (@i = 0 AND JSON_VALUE(@jh, '$.f_saletype') = -1) THEN
                SELECT f_scancode INTO @scancode FROM c_goods WHERE f_id = JSON_VALUE(@g, '$.f_goods');
                SELECT f_id INTO @giftcardid FROM b_gift_card WHERE f_code = CONCAT('2211', @scancode);
                IF (@giftcardid IS NOT NULL) THEN
                    SELECT f_id
                    INTO @costumerid
                    FROM c_partners
                    WHERE f_phone = JSON_VALUE(params, '$.contact')
                    LIMIT 1;
                    IF (@costumerid IS NULL) THEN
                        INSERT INTO c_partners (f_phone, f_taxcode, f_contact, f_name)
                        VALUES (JSON_VALUE(params, '$.contact'), 'giftcard', JSON_VALUE(params, '$.organization'),
                                JSON_VALUE(params, '$.organization'));
                        SELECT LAST_INSERT_ID() INTO @costumerid;
                    END IF;

                    UPDATE b_gift_card
                    SET f_costumer=@costumerid,
                        f_datesaled=JSON_VALUE(@jh, '$.f_datecash'),
                        f_valid_until = DATE_ADD(CURRENT_DATE, INTERVAL 180 DAY)
                    WHERE f_id = @giftcardid;
                    INSERT INTO b_gift_card_history (f_card, f_trsale, f_amount)
                    VALUES (@giftcardid, JSON_VALUE(@jh, '$.f_id'), JSON_VALUE(@jh, '$.f_amounttotal'));
                ELSE
                    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'GIFT ERROR 1';
                END IF;
            END IF;
            SET @i = @i + 1;
        END WHILE;


    SELECT JSON_VALUE(params, '$.giftcard') INTO @giftcard;
    IF (@giftcard > 0) THEN
        IF (JSON_VALUE(@jh, '$.f_amountprepaid') > 0) THEN
            INSERT INTO b_gift_card_history (f_card, f_trsale, f_amount)
            VALUES (@giftcard, JSON_VALUE(@jh, '$.f_id'), JSON_VALUE(@jh, '$.f_amountprepaid') * -1);
        ELSE
            SET @costumerid = NULL;
            SELECT f_id INTO @costumerid FROM c_partners WHERE f_phone = JSON_VALUE(params, '$.contact');
            IF (@costumerid IS NULL) THEN
                INSERT INTO c_partners (f_phone, f_taxcode, f_contact, f_name)
                VALUES (JSON_VALUE(params, '$.contact'), 'giftcard', JSON_VALUE(params, '$.organization'),
                        JSON_VALUE(params, '$.organization'));
                SELECT LAST_INSERT_ID() INTO @costumerid;
            END IF;
            UPDATE b_gift_card SET f_costumer=@costumerid, f_datesaled=CURRENT_DATE WHERE f_id = @giftcard;
            SELECT f_code INTO @cardcode FROM b_gift_card WHERE f_id = @giftcard;
            IF (@cardcode IS NOT NULL) THEN
                SELECT f_value INTO @f_value FROM b_cards_discount WHERE f_code = @cardcode;
                IF (@f_value IS NOT NULL) THEN
                    INSERT INTO b_gift_card_history (f_card, f_trsale, f_amount)
                    VALUES (@giftcard, JSON_VALUE(@jh, '$.f_id'), JSON_VALUE(@jh, '$.f_amounttotal') * @f_value);
                END IF;
            END IF;
        END IF;
    END IF;

    

    IF (JSON_VALUE(@jh, '$.f_amountcash') > 0) THEN
        SET @cashheader = UUID();
        INSERT INTO a_header (f_id, f_userid, f_state, f_type,
                              f_operator, f_date, f_createdate, f_createtime,
                              f_partner, f_amount, f_comment, f_payment, f_paid, f_currency, f_sessionid, f_body)
        VALUES (@cashheader, CONCAT(@prefix, @counter), 1, 5,
                JSON_VALUE(@jh, '$.f_cashier'), JSON_VALUE(@jh, '$.f_datecash'), CURRENT_DATE(), CURRENT_TIME(),
                0, JSON_VALUE(@jh, '$.f_amountcash'), CONCAT('Վաճառք ', @prefix, @counter), 0,
                0, JSON_VALUE(@jh, '$.f_currency'), NULL, '{}');
        INSERT INTO a_header_cash (f_id, f_cashin, f_cashout, f_oheader, f_related)
        VALUES (@cashheader, @cashid, 0, JSON_VALUE(@jh, '$.f_id'), 1);
        INSERT INTO e_cash (f_id, f_cash, f_sign, f_header, f_remarks, f_amount, f_base, f_row)
        VALUES (UUID(), @cashid, 1, @cashheader, CONCAT('Վաճառք ', @prefix, @counter),
                JSON_VALUE(@jh, '$.f_amountcash'), '', 0);

    END IF;

    SET @amountcard = JSON_VALUE(@jh, '$.f_amountcard') + JSON_VALUE(@jh, '$.f_amountidram') +
                      JSON_VALUE(@jh, '$.f_amounttelcell');
    IF (@amountcard > 0) THEN
        SET @cashheader = UUID();
        INSERT INTO a_header (f_id, f_userid, f_state, f_type,
                              f_operator, f_date, f_createdate, f_createtime,
                              f_partner, f_amount, f_comment, f_payment, f_paid, f_currency, f_sessionid, f_body)
        VALUES (@cashheader, CONCAT(@prefix, @counter), 1, 5,
                JSON_VALUE(@jh, '$.f_cashier'), JSON_VALUE(@jh, '$.f_datecash'), CURRENT_DATE(), CURRENT_TIME(),
                0, @amountcard, CONCAT('Վաճառք ', @prefix, @counter), 0,
                0, JSON_VALUE(@jh, '$.f_currency'), NULL, '{}');
        INSERT INTO a_header_cash (f_id, f_cashin, f_cashout, f_oheader, f_related)
        VALUES (@cashheader, @nocashid, 0, JSON_VALUE(@jh, '$.f_id'), 1);
        INSERT INTO e_cash (f_id, f_cash, f_sign, f_header, f_remarks, f_amount, f_base, f_row)
        VALUES (UUID(), @nocashid, 1, @cashheader, CONCAT('Վաճառք ', @prefix, @counter), @amountcard, '', 0);

    END IF;

    SET @amountdebt = JSON_VALUE(@jh, '$.f_amountbank') + JSON_VALUE(@jh, '$.f_amountdebt');
    IF (@amountdebt > 0) THEN
        INSERT INTO `b_clients_debts` (`f_date`, `f_costumer`, `f_order`,
                                       `f_cash`, `f_amount`, `f_govnumber`, `f_storedoc`,
                                       `f_currency`, `f_source`, `f_flag`)
        VALUES (JSON_VALUE(@jh, '$.f_datecash'), JSON_VALUE(@jh, '$.f_partner'), JSON_VALUE(@jh, '$.f_id'),
                NULL, @amountdebt * -1, NULL, NULL,
                JSON_VALUE(@jh, '$.f_currency'), 1, JSON_VALUE(@jh, '$.f_hall'));

    END IF;



    IF (@needstore = 1) THEN

        SELECT f_value
        INTO @f_donotcheckstore
        FROM s_settings_values s
                 LEFT JOIN s_settings_names n ON n.f_id = s.f_settings
        WHERE s.f_key = 86
          AND n.f_name = JSON_VALUE(params, '$.settings');
        INSERT INTO a_result(f_result) VALUES (params);

        SET @aheader_id = UUID();
        SELECT JSON_OBJECT(
                       'f_accepted', JSON_VALUE(@jh, '$.f_cashier'),
                       'f_passed', JSON_VALUE(@jh, '$.f_cashier'),
                       'f_invoice', '',
                       'f_invoicedate', NULL,
                       'f_storein', 0,
                       'f_storeout', CAST(@store AS INT),
                       'f_complectationcode', 0,
                       'f_complectationqty', 0,
                       'f_cashdoc', '',
                       'f_basedonsale', 1,
                       'f_saleuuid', JSON_VALUE(@jh, '$.f_id')
               )
        INTO @headerbody;
        SELECT JSON_OBJECT(
                       'f_id', @aheader_id,
                       'f_userid', 0,
                       'f_state', 1,
                       'f_type', 2,
                       'f_date', JSON_VALUE(@jh, '$.f_datecash'),
                       'f_operator', JSON_VALUE(@jh, '$.f_cashier'),
                       'f_partner', 0,
                       'f_amount', 0,
                       'f_currency', JSON_VALUE(@jh, '$.f_currency'),
                       'f_storein', 0,
                       'f_comment', CONCAT('Վաճառք ', @prefix, @counter),
                       'f_storeout', CAST(@store AS INT),
                       'f_reason', 4)
        INTO @aheader;
        SET @i = 0;
        SET @draft_goods = JSON_ARRAY();
        WHILE (@i < JSON_LENGTH(@jg))
            DO
                SELECT JSON_EXTRACT(@jg, CONCAT('$[', @i, ']')) INTO @g;
                IF (JSON_VALUE(@g, '$.f_isservice') = 0) THEN
                    SELECT JSON_OBJECT(
                                   'f_id', JSON_VALUE(@g, '$.f_id'),
                                   'f_goods', JSON_VALUE(@g, '$.f_goods'),
                                   'f_qty', JSON_VALUE(@g, '$.f_qty'),
                                   'f_price', 0,
                                   'f_validto', NULL,
                                   'f_comment', '',
                                   'f_row', @i)
                    INTO @d;
                    SELECT JSON_MERGE(@draft_goods, @d) INTO @draft_goods;
                END IF;
                SET @i = @i + 1;
            END WHILE;
        SET @store_session = UUID();
        SELECT JSON_OBJECT(
                       'notransaction', 1,
                       'session', @store_session,
                       'donotcheckstore', @f_donotcheckstore,
                       'header', JSON_DETAILED(@aheader),
                       'body', JSON_DETAILED(@headerbody),
                       'goods', JSON_DETAILED(@draft_goods)
               )
        INTO @headerparams;
        
        
        

        CALL sf_create_store_document(@headerparams);

        
        
        IF (@f_donotcheckstore = '1') THEN

            SELECT JSON_DETAILED(f_result) INTO @store_result FROM a_result WHERE f_session = @store_session;
            IF (JSON_VALUE(@store_result, '$.status') = 0) THEN
                SELECT JSON_REPLACE(@headerparams, '$.header.f_state', 2) INTO @headerparams;
                CALL sf_create_store_document(@headerparams);
            END IF;
        END IF;

    END IF;


    UPDATE o_draft_sale SET f_state=2, f_datefor=JSON_VALUE(@jd, '$.f_delivery') WHERE f_id = JSON_VALUE(@jh, '$.f_id');

    





    IF (JSON_VALUE(@result, '$.status') = 1) THEN
        COMMIT;
    ELSE
        ROLLBACK;
    END IF;


    SELECT CURRENT_TIMESTAMP() INTO @t2;
    INSERT INTO a_result (f_session, f_timestamp, f_done, f_elapsed, f_request, f_result)
    VALUES (JSON_VALUE(params, '$.session'), @t1, @t2, TIMESTAMPDIFF(SECOND, @t1, @t2), params,
            JSON_OBJECT('status', CAST(JSON_VALUE(@result, '$.status') AS unsigned), 'message',
                        JSON_VALUE(@result, '$.message')));


END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sf_create_shop_tax` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sf_create_shop_tax`(params JSON)
BEGIN

	DECLARE order_id CHAR(36) COLLATE latin1_general_ci;
	DECLARE tax_id CHAR(36) COLLATE latin1_general_ci;
	SET order_id = JSON_VALUE(params, '$.f_order');
	UPDATE o_tax_log SET f_state=0 WHERE f_order=order_id;
	SET @reply = JSON_extract(params, '$.f_out');
	INSERT INTO o_tax_log (f_id, f_order, f_date, f_time, f_elapsed, f_in, f_out, f_err, f_result, f_state)
		VALUES (UUID(), order_id, CURRENT_DATE(), CURRENT_TIME(), JSON_VALUE(params, '$.f_elapsed'),
		JSON_extract(params, '$.f_in'), @reply, JSON_VALUE(params, '$.f_err'),
		JSON_VALUE(params, '$.f_result'), JSON_VALUE(params, '$.f_state'));
	if (JSON_VALUE(params, '$.f_state') = 1) then
		SELECT f_id INTO tax_id FROM o_tax WHERE f_id=order_id;
		if (tax_id IS NULL) then
			INSERT INTO  o_tax (f_id, f_receiptnumber) VALUES (order_id, JSON_VALUE(@reply, '$.rseq'));
		ELSE 
			UPDATE o_tax SET f_receiptnumber=JSON_VALUE(@reply, '$.rseq') WHERE f_id=order_id;
		END if;
	END if;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sf_create_store_document` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sf_create_store_document`(
    IN `params` JSON
)
sp:
BEGIN
    DECLARE
        aheaderid CHAR(36) CHARACTER SET latin1 COLLATE latin1_general_ci;
    DECLARE
        EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK;
            RESIGNAL;
        END;

    SET
        @timestartd = CURRENT_TIMESTAMP();
    

    SELECT JSON_EXTRACT(params, '$.header') INTO @header;
    SELECT JSON_VALUE(@header, '$.f_id') INTO aheaderid;
    SELECT JSON_EXTRACT(params, '$.body') INTO @header_body;
    SELECT JSON_EXTRACT(params, '$.goods') INTO @goods;
    SELECT JSON_EXTRACT(params, '$.goods_decomplectation') INTO @goods_decomplectation;
    SELECT JSON_EXTRACT(params, '$.add') INTO @additional;
    SELECT JSON_EXTRACT(params, '$.partner') INTO @partner;

    IF (aheaderid IS NULL OR LENGTH(aheaderid) = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'HEADER ID IS EMPTY';
    END IF;


    SELECT f_id, f_state, f_payment
    INTO @tid, @tstate, @payment
    FROM a_header
    WHERE f_id = aheaderid;

    IF (@tid IS NOT NULL AND @tstate = 1 AND JSON_VALUE(@header, '$.f_state') = 2) THEN
        SELECT GROUP_CONCAT(DISTINCT (d.f_userid), ' ', d.f_date SEPARATOR '\n')
        INTO @tcheck
        FROM a_store s
                 INNER JOIN a_header d ON d.f_id = s.f_document
        WHERE f_basedoc = aheaderid
          AND f_document <> aheaderid
          AND s.f_type = -1;
        IF
            (@tcheck IS NOT NULL) THEN
            INSERT INTO a_result(f_session, f_document, f_timestamp, f_done, f_elapsed, f_request, f_result)
            VALUES (JSON_VALUE(params, '$.session'), JSON_VALUE(@header, '$.f_id'), @timestartd, @timeendd,
                    TIMESTAMPDIFF(SECOND, @timestartd, @timeendd), params,
                    JSON_OBJECT('status', 0, 'message', CONCAT_WS('\n', 'Փասթաթուղթը կախված է', @tcheck)));
            LEAVE
                sp;
        END IF;
    END IF;


    IF (JSON_VALUE(params, '$.notransaction') IS NULL) THEN
        START TRANSACTION;
    END IF;

    IF (@tid IS NOT NULL) THEN
        DELETE FROM a_store_valid WHERE f_document = aheaderid;
        DELETE FROM a_store WHERE f_document = aheaderid;
        DELETE FROM a_store_draft WHERE f_document = aheaderid;
        DELETE
        FROM a_header
        WHERE f_id = aheaderid;
        DELETE
        FROM a_header_store
        WHERE f_id = aheaderid;
        DELETE
        FROM b_clients_debts
        WHERE f_storedoc = aheaderid;
        DELETE
        FROM a_complectation_additions
        WHERE f_header = aheaderid;
        IF (@payment IS NOT NULL) THEN
            SELECT sf_remove_cashdoc(@payment)
            INTO @tmp;
        END IF;
    END IF;
    SET
        @message = '';
    SET
        @status = 1;



    SET @userid = JSON_VALUE(@header, '$.f_userid');
    IF
        (@userid IS NULL OR @userid = 0) THEN
        CASE (JSON_VALUE(@header, '$.f_type'))
            WHEN 1 THEN BEGIN
                SELECT COALESCE(f_inputcounter, 0) + 1
                INTO @userid
                FROM c_storages
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
                UPDATE c_storages
                SET f_inputcounter=@userid
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
            END;
            WHEN 2 THEN BEGIN
                SELECT COALESCE(f_outcounter, 0) + 1
                INTO @userid
                FROM c_storages
                WHERE f_id = JSON_VALUE(@header, '$.f_storeout');
                UPDATE c_storages
                SET f_outcounter=@userid
                WHERE f_id = JSON_VALUE(@header, '$.f_storeout');
            END;
            WHEN 3 THEN BEGIN
                SELECT COALESCE(f_movecounter, 0) + 1
                INTO @userid
                FROM c_storages
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
                UPDATE c_storages
                SET f_movecounter=@userid
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
            END;
            WHEN 6 THEN BEGIN
                SELECT COALESCE(f_complectcounter, 0) + 1
                INTO @userid
                FROM c_storages
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
                UPDATE c_storages
                SET f_complectcounter=@userid
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
            END;
            END CASE;
    END IF;


    INSERT INTO a_header (f_id, f_userid, f_state, f_type,
                          f_operator, f_date, f_createdate, f_createtime,
                          f_partner, f_amount, f_comment, f_payment, f_paid, f_currency, f_working_session, f_body)
    VALUES (JSON_VALUE(@header, '$.f_id'), @userid, JSON_VALUE(@header, '$.f_state'), JSON_VALUE(@header, '$.f_type'),
            JSON_VALUE(@header, '$.f_operator'), JSON_VALUE(@header, '$.f_date'), CURRENT_DATE(), CURRENT_TIME(),
            JSON_VALUE(@header, '$.f_partner'), JSON_VALUE(@header, '$.f_amount'), JSON_VALUE(@header, '$.f_comment'),
            JSON_VALUE(@header, '$.f_payment'),
            JSON_VALUE(@header, '$.f_paid'), JSON_VALUE(@header, '$.f_currency'),
            JSON_VALUE(@header, '$.f_working_session'), JSON_DETAILED(@header_body));

    INSERT INTO a_header_store (f_id, f_reason, f_storein, f_storeout, f_invoice, f_saleuuid, f_body, f_baseonsale,
                                f_complectation, f_complectationqty)
    VALUES (aheaderid, JSON_VALUE(@header_body, '$.f_reason'), JSON_VALUE(@header, '$.f_storein'),
            JSON_VALUE(@header, '$.f_storeout'), JSON_VALUE(params, '$.body.f_invoice'),
            JSON_VALUE(@header_body, '$.f_saleuuid'), params, COALESCE(JSON_VALUE(@header_body, '$.f_basedonsale'), 0),
            JSON_VALUE(@header_body, '$.f_complectationcode'), JSON_VALUE(@header_body, '$.f_complectationqty'));

    SET
        @iadd = 0;
    WHILE (@iadd < JSON_LENGTH(@additional))
        DO
            SELECT JSON_EXTRACT(@additional, CONCAT('$[', @iadd, ']'))
            INTO @a;
            INSERT INTO a_complectation_additions (f_id, f_header, f_name, f_amount, f_row)
            VALUES (UUID(), aheaderid, JSON_VALUE(@a, '$.f_name'), JSON_VALUE(@a, '$.f_amount'),
                    JSON_VALUE(@a, '$.f_row'));
            SET
                @iadd = @iadd + 1;
        END WHILE;
    IF
        (@iadd > 0) THEN
        UPDATE s_draft
        SET f_value=aheaderid
        WHERE f_name = 'last_store_additions';
    END IF;



    CASE (JSON_VALUE(@header, '$.f_type'))
        WHEN 1 THEN BEGIN
            SELECT JSON_OBJECT('goods', JSON_DETAILED(@goods), 'ftype', 1, 'store', JSON_VALUE(@header, '$.f_storein'),
                               'state', JSON_VALUE(@header, '$.f_state'), 'partner', JSON_VALUE(@header, '$.f_partner'))
            INTO @goods;
            CALL sf_create_store_goods(@goods);
            SELECT @create_store_goods
            INTO @result;
            SET
                @status = JSON_VALUE(@result, '$.status');
            SET
                @message = JSON_VALUE(@result, '$.message');
        END;
        WHEN 2 THEN BEGIN
            SELECT JSON_OBJECT('goods', JSON_DETAILED(@goods), 'ftype', -1, 'store',
                               JSON_VALUE(@header, '$.f_storeout'), 'state',
                               JSON_VALUE(@header, '$.f_state'))
            INTO @goods;
            CALL sf_create_store_goods(@goods);
            SELECT @create_store_goods
            INTO @result;
            SET
                @status = JSON_VALUE(@result, '$.status');
            SET
                @message = JSON_VALUE(@result, '$.message');
        END;
        WHEN 3 THEN BEGIN
            SELECT JSON_OBJECT('goods', JSON_DETAILED(@goods), 'ftype', -1, 'store',
                               JSON_VALUE(@header, '$.f_storeout'), 'state',
                               JSON_VALUE(@header, '$.f_state'),
                               'move', 1, 'storein', JSON_VALUE(@header, '$.f_storein'))
            INTO @goods;
            CALL sf_create_store_goods(@goods);
            SELECT @create_store_goods
            INTO @result;
            SET
                @status = JSON_VALUE(@result, '$.status');
            SET
                @message = JSON_VALUE(@result, '$.message');
        END;
        WHEN 6 THEN BEGIN
            SELECT JSON_OBJECT('goods', JSON_DETAILED(@goods), 'ftype', -1, 'store',
                               JSON_VALUE(@header, '$.f_storeout'), 'state',
                               JSON_VALUE(@header, '$.f_state'))
            INTO @goods;
            CALL sf_create_store_goods(@goods);
            SELECT @create_store_goods
            INTO @result;
            SET
                @status = JSON_VALUE(@result, '$.status');
            SET
                @message = JSON_VALUE(@result, '$.message');
            IF
                (@status = 1) THEN
                SELECT JSON_EXTRACT(params, '$.complect')
                INTO @comp;
                SELECT SUM(f_qty * f_price)
                INTO @compprice
                FROM a_store_draft
                WHERE f_document = aheaderid;
                SELECT (COALESCE(SUM(f_amount), 0) + @compprice) / JSON_VALUE(@comp, '$.f_qty')
                INTO @compprice
                FROM a_complectation_additions
                WHERE f_header = aheaderid;
                SELECT JSON_OBJECT('f_goods', JSON_VALUE(@comp, '$.f_goods'), 'f_qty', JSON_VALUE(@comp, '$.f_qty'),
                                   'f_price',
                                   @compprice,
                                   'state', JSON_VALUE(@header, '$.f_state'))
                INTO @goods_complect_g;
                SELECT JSON_OBJECT('goods', JSON_ARRAY(JSON_DETAILED(@goods_complect_g)), 'ftype', 1, 'store',
                                   JSON_VALUE(@header, '$.f_storein'), 'state', JSON_VALUE(@header, '$.f_state'))
                INTO @goods_complect;
                CALL sf_create_store_goods(@goods_complect);
            END IF;
        END;
        ELSE BEGIN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'UNKNOWN DOCUMENT TYPE';
        END;
        END CASE;


    

    IF (JSON_VALUE(@partner, '$.paid') = 1 AND JSON_VALUE(@header, '$.f_state') = 1) THEN
        SELECT JSON_OBJECT('f_cashout', JSON_VALUE(@partner, '$.cash'), 'f_currency',
                           JSON_VALUE(@header, '$.f_currency'),
                           'f_amount', JSON_VALUE(@header, '$.f_amount'), 'f_purpose',
                           CONCAT('Պահեստի մուտքի վճարում ', @userid), 'f_comment',
                           CONCAT('Պահեստի մուտքի վճարում ', @userid),
                           'f_operator', JSON_VALUE(@header, '$.f_operator'), 'f_date', JSON_VALUE(@header, '$.f_date'))
        INTO @cashdoc;
        SELECT sf_create_cashdoc(@cashdoc)
        INTO @cashdocresult;
        UPDATE a_header
        SET f_payment=JSON_VALUE(@cashdocresult, '$.cashdoc')
        WHERE f_id = aheaderid;
    END IF;

    IF ((CAST(@status AS unsigned) = 1) AND (JSON_VALUE(@header, '$.f_state') = 1) AND
        JSON_VALUE(@header, '$.f_nodebtop') IS NULL) THEN
        IF (JSON_VALUE(@partner, '$.partner') > 0) THEN
            SELECT f_hall
            INTO @thall
            FROM c_storages
            WHERE f_id = JSON_VALUE(@header, '$.f_storein')
               OR f_id = JSON_VALUE(@header, '$.f_storeout');
            CASE JSON_VALUE(@header, '$.f_type')
                WHEN 1 THEN BEGIN
                    

                    IF (JSON_VALUE(@header, '$.f_reason') = 9) THEN
                        INSERT INTO b_clients_debts (f_date, f_costumer, f_amount, f_storedoc, f_currency, f_source,
                                                     f_flag)
                        VALUES (JSON_VALUE(@header, '$.f_date'), JSON_VALUE(@partner, '$.partner'),
                                JSON_VALUE(@header, '$.f_amount'),
                                aheaderid, JSON_VALUE(@header, '$.f_currency'), 1, @thall);
                    END IF;
                    
                    IF (JSON_VALUE(@partner, '$.paid') = 0 AND JSON_VALUE(@header, '$.f_reason') <> 11) THEN
                        INSERT INTO b_clients_debts (f_date, f_costumer, f_amount, f_storedoc, f_currency, f_source,
                                                     f_flag)
                        VALUES (JSON_VALUE(@header, '$.f_date'), JSON_VALUE(@partner, '$.partner'),
                                JSON_VALUE(@header, '$.f_amount') * -1,
                                aheaderid, JSON_VALUE(@header, '$.f_currency'), 2, @thall);
                    END IF;
                END;
                WHEN 2 THEN BEGIN
                    IF (JSON_VALUE(@header, '$.f_reason') = 9) THEN
                        SELECT f_amount
                        INTO @ttotal
                        FROM a_header
                        WHERE f_id = aheaderid;
                        INSERT INTO b_clients_debts (f_date, f_costumer, f_amount, f_storedoc, f_currency, f_source,
                                                     f_flag)
                        VALUES (JSON_VALUE(@header, '$.f_date'), JSON_VALUE(@partner, '$.partner'), @ttotal,
                                aheaderid, JSON_VALUE(@header, '$.f_currency'), 2, @thall);
                    END IF;
                END;
                ELSE BEGIN
                END;
                END CASE;
        END IF;
        CASE JSON_VALUE(@header, '$.f_type')
            WHEN 1 THEN UPDATE c_storages
                        SET f_have_changes=1
                        WHERE f_id = JSON_VALUE(@header, '$.f_storein');
            WHEN 2 THEN UPDATE c_storages
                        SET f_have_changes=1
                        WHERE f_id = JSON_VALUE(@header, '$.f_storeout');
            WHEN 3 THEN BEGIN
                UPDATE c_storages
                SET f_have_changes=1
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
                UPDATE c_storages
                SET f_have_changes=1
                WHERE f_id = JSON_VALUE(@header, '$.f_storeout');
            END;
            WHEN 6 THEN BEGIN
                UPDATE c_storages
                SET f_have_changes=1
                WHERE f_id = JSON_VALUE(@header, '$.f_storein');
                UPDATE c_storages
                SET f_have_changes=1
                WHERE f_id = JSON_VALUE(@header, '$.f_storeout');
            END;
            END CASE;
    END IF;

    IF (CAST(@status AS unsigned) = 1) THEN

        UPDATE a_store
        SET f_total=f_qty * f_price
        WHERE f_document = aheaderid;
        UPDATE a_store_draft
        SET f_total=f_qty * f_price
        WHERE f_document = aheaderid;
        CASE JSON_VALUE(@header, '$.f_type')
            WHEN 1 THEN UPDATE a_header
                        SET f_amount=(SELECT SUM(f_total) FROM a_store_draft WHERE f_document = aheaderid)
                        WHERE f_id = aheaderid;
            WHEN 2 THEN UPDATE a_header
                        SET f_amount=(SELECT SUM(f_total) FROM a_store_draft WHERE f_document = aheaderid)
                        WHERE f_id = aheaderid;
            WHEN 3 THEN UPDATE a_header
                        SET f_amount=(SELECT SUM(f_total)
                                      FROM a_store_draft
                                      WHERE f_document = aheaderid
                                        AND f_type = -1)
                        WHERE f_id = aheaderid;
            WHEN 6 THEN UPDATE a_header
                        SET f_amount=(SELECT SUM(f_total)
                                      FROM a_store_draft
                                      WHERE f_document = aheaderid
                                        AND f_type = -1)
                        WHERE f_id = aheaderid;
            END CASE;
        IF
            (JSON_LENGTH(@additional) > 0) THEN
            UPDATE a_header
            SET f_amount=f_amount +
                         (SELECT COALESCE(SUM(f_amount), 0) FROM a_complectation_additions WHERE f_header = aheaderid)
            WHERE f_id = aheaderid;
        END IF;
        IF
            (JSON_VALUE(params, '$.notransaction') IS NULL) THEN
            COMMIT;
        END IF;
    ELSE
        IF (JSON_VALUE(params, '$.notransaction') IS NULL) THEN
            ROLLBACK;
        END IF;
    END IF;

    SET
        @timeendd = CURRENT_TIMESTAMP;
    INSERT INTO a_result(f_session, f_document, f_timestamp, f_done, f_elapsed, f_request, f_result)
    VALUES (JSON_VALUE(params, '$.session'), JSON_VALUE(@header, '$.f_id'), @timestartd, @timeendd,
            TIMESTAMPDIFF(SECOND, @timestartd, @timeendd), params,
            JSON_OBJECT('status', CAST(@status AS unsigned), 'message', @message, 'state',
                        CAST(JSON_VALUE(@header, '$.f_state') AS unsigned)));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sf_create_store_goods` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sf_create_store_goods`(params JSON)
sf_create_store_goods:BEGIN

DECLARE storerec CHAR(36) CHARACTER SET LATIN1 COLLATE LATIN1_GENERAL_CI;
SET @ftype = JSON_VALUE(params, '$.ftype');
SET @store = JSON_VALUE(params, '$.store');
SET @state = JSON_VALUE(params, '$.state');
SET @partnerid = JSON_VALUE(params, '$.partner');
SELECT JSON_EXTRACT(params, '$.goods') INTO @tgoods;



SET @result_code = 1;
SET @result_message = '';
SET @i_csg = 0;
label1: while (@i_csg < JSON_LENGTH(@tgoods)) DO 
SELECT JSON_EXTRACT(@tgoods, CONCAT('$[', @i_csg, ']')) INTO @gg;

if (JSON_VALUE(@gg, '$.f_id') IS NULL) then
	SET @draftid = UUID();
ELSE 
	SET @draftid = JSON_VALUE(@gg, '$.f_id');
END if;
INSERT INTO a_store_draft (f_id, f_document, f_store, f_type, f_goods, 
	f_qty, f_price, f_reason, f_base, f_row, f_comment)
	VALUES (@draftid, JSON_VALUE(@header, '$.f_id'),   @store, @ftype, JSON_VALUE(@gg, '$.f_goods'), 
	JSON_VALUE(@gg, '$.f_qty'), JSON_VALUE(@gg, '$.f_price'), JSON_VALUE(@header, '$.f_reason'), @draftid, JSON_VALUE(@gg, '$.f_row'), JSON_VALUE(@gg, '$.f_comment'));
	
	SET storerec = JSON_VALUE(@gg, '$.f_storerec');
	if (storerec IS NOT NULL) then
	UPDATE o_goods SET f_storerec=@draftid WHERE f_id=storerec;
	END if;
	
if (@state = 1 AND @ftype = 1) then	
	INSERT INTO a_store (f_id, f_document, f_store, f_type, f_goods, 
		f_qty, f_price, f_reason, f_base, f_basedoc, f_draft)
		VALUES (@draftid, JSON_VALUE(@header, '$.f_id'), @store, @ftype, JSON_VALUE(@gg, '$.f_goods'), 
		JSON_VALUE(@gg, '$.f_qty'), JSON_VALUE(@gg, '$.f_price'), JSON_VALUE(@header, '$.f_reason'), @draftid, JSON_VALUE(@header, '$.f_id'), @draftid);
		
	UPDATE c_goods SET f_lastinputprice=JSON_VALUE(@gg, '$.f_price') , f_supplier=@partnerid WHERE f_id=JSON_VALUE(@gg, '$.f_goods');
END if;

if (@state=1 AND @ftype=-1) then
	SELECT JSON_OBJECT('goods', JSON_DETAILED(@gg), 'date', JSON_VALUE(params, '$.date'), 
		'store', @store, 'draftid', @draftid, 'f_document', JSON_VALUE(@header, '$.f_id'), 'move', JSON_VALUE(params, '$.move'), 'storein', JSON_VALUE(params, '$.storein')) INTO @o;
	call sf_create_store_out(@o);
	SELECT @create_store_out INTO @result;
	if (JSON_VALUE(@result, '$.status') = 0) then
		if (@result_code = 1) then
			SET @result_message = 'Բացասական քանակ\n';
		END if;
		SET @result_code=0;
		SELECT CONCAT_WS('\n', @result_message, JSON_VALUE(@result, '$.message')) INTO @result_message;
		
		
	END if;
END if;
	
SET @i_csg = @i_csg + 1;
END while label1;

select JSON_OBJECT('status', @result_code, 'message', @result_message) INTO @create_store_goods;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sf_create_store_out` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sf_create_store_out`(params JSON)
BEGIN
DECLARE adraftid CHAR(36) CHARACTER SET latin1 COLLATE latin1_general_ci;
DECLARE goods_id INT;
DECLARE goods_store_id INT;
DECLARE store_id INT;
DECLARE qty DECIMAL(14,4);


SET adraftid = JSON_VALUE(params, '$.draftid');
SELECT JSON_EXTRACT(params, '$.goods') INTO @g; 
SELECT JSON_VALUE(@g, '$.f_goods') INTO goods_id;
SELECT JSON_VALUE(params, '$.store') INTO store_id;
SET qty = JSON_VALUE(@g, '$.f_qty');
SET @baseqty=qty;
SELECT f_storeid INTO goods_store_id FROM c_goods WHERE f_id=goods_id;
select coalesce(json_arrayagg(JSON_OBJECT('f_id', s.f_id, 'f_goods', s.f_goods, 'f_qty', sm.f_qty, 
	'f_price', sm.f_price, 'f_total', sm.f_total, 'f_document', s.f_document, 'f_base', s.f_base, 
	'f_basedoc', s.f_basedoc, 'f_date', d.f_date )), JSON_ARRAY()) INTO @sa
   from a_store s 
	left join ( 
	  select sum(ss.f_qty*ss.f_type) as f_qty, ss.f_price,  sum(ss.f_total*ss.f_type) as f_total, ss.f_base 
	  from a_store ss 
	  WHERE ss.f_store=store_id AND ss.f_goods=goods_store_id
	  group by ss.f_base  
	  having sum(ss.f_qty*ss.f_type)>0 
	  ) sm on sm.f_base=s.f_id
	inner join a_header d on d.f_id=s.f_document 
		where s.f_goods=goods_store_id and s.f_store=store_id and s.f_type=1 and sm.f_qty>0 
		order by d.f_date;
		
SET @i = 0;
SET @amount = 0;
label1: while (@i < JSON_LENGTH(@sa)) DO
	SELECT JSON_EXTRACT(@sa, CONCAT('$[', @i, ']')) INTO @s; 
	if (cast(JSON_VALUE(@s, '$.f_qty') AS DOUBLE) > qty) then
		INSERT INTO a_store (f_id, f_document, f_type, f_store, f_goods, f_qty, f_price, f_base, f_basedoc, f_draft, f_reason) 
			VALUES (UUID(), JSON_VALUE(params, '$.f_document'), -1, store_id, 
			goods_store_id, qty, JSON_VALUE(@s, '$.f_price'), 
			JSON_VALUE(@s, '$.f_base'), JSON_VALUE(@s, '$.f_basedoc'), JSON_VALUE(params, '$.draftid'), JSON_VALUE(@header, '$.f_reason'));
		SET @amount = @amount + (qty * JSON_VALUE(@s, '$.f_price'));
		SET qty = 0;
	ELSE 
		INSERT INTO a_store (f_id, f_document, f_type, f_store, f_goods, f_qty, f_price, f_base, f_basedoc, f_draft, f_reason) 
			VALUES (UUID(), json_value(params, '$.f_document'), -1, store_id, 
			goods_store_id, JSON_VALUE(@s, '$.f_qty'), JSON_VALUE(@s, '$.f_price'), 
			JSON_VALUE(@s, '$.f_base'), JSON_VALUE(@s, '$.f_basedoc'), JSON_VALUE(params, '$.draftid'), JSON_VALUE(@header, '$.f_reason'));
		SET @amount = @amount + (JSON_VALUE(@s, '$.f_qty') * JSON_VALUE(@s, '$.f_price'));		
		SET qty = qty - JSON_VALUE(@s, '$.f_qty');	
	END if;
	if (qty<0.001) then
		leave label1;
	END if;
	SET @i = @i + 1;
END while label1;	

UPDATE a_store_draft SET f_price=@amount/@baseqty WHERE f_id=adraftid;

if (JSON_VALUE(params, '$.move')=1) then
	SET @newdraft = UUID();
	INSERT INTO a_store_draft (f_id, f_document, f_store, f_type, f_goods, 
		f_qty, f_price, f_reason, f_base, f_row, f_comment)
		VALUES (@newdraft, JSON_VALUE(params, '$.f_document'), JSON_VALUE(params, '$.storein'), 1, JSON_VALUE(@g, '$.f_goods'), 
		JSON_VALUE(@g, '$.f_qty'), @amount/@baseqty, JSON_VALUE(@header, '$.f_reason'), @newdraft, JSON_VALUE(@g, '$.f_row'), JSON_VALUE(@g, '$.f_comment'));
	
	INSERT INTO a_store (f_id, f_document, f_store, f_type, f_goods, 
		f_qty, f_price, f_reason, f_base, f_basedoc, f_draft)
		VALUES (@newdraft, JSON_VALUE(params, '$.f_document'), JSON_VALUE(params, '$.storein'), 1, goods_store_id, 
		JSON_VALUE(@g, '$.f_qty'), @amount/@baseqty, JSON_VALUE(@header, '$.f_reason'), @newdraft, JSON_VALUE(params, '$.f_document'), @newdraft);
END if;
	

if (qty > 0) then
	SELECT f_name, f_scancode INTO @goods_name, @goods_scancode FROM c_goods WHERE f_id=goods_id;
	select JSON_OBJECT('status', 0, 'message', CONCAT_WS(' ', @goods_name, @goods_scancode,'-:', qty)) INTO @create_store_out;
ELSE 
	SELECT JSON_OBJECT('status', 1) INTO @create_store_out;
END if ;
		
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sf_shop_process_reserve` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sf_shop_process_reserve`(params JSON)
BEGIN
	DECLARE goods_list longtext;
	DECLARE goods longtext;
	DECLARE i INT;
	DECLARE qty DECIMAL(14,2);
	DECLARE store INT;
	DECLARE goods_id INT;
	SELECT JSON_EXTRACT(params, '$.goods_list') INTO goods_list;
	SET i = 0;
	while (i < JSON_LENGTH(goods_list)) DO
		SELECT JSON_EXTRACT(goods_list, CONCAT('$[', i, ']')) INTO goods;
		SELECT JSON_VALUE(goods, '$.qty') INTO qty;
		SELECT JSON_VALUE(goods, '$.store') INTO store;
		SELECT JSON_VALUE(goods, '$.goods') INTO goods_id;
		update a_store_sale set f_qtyreserve=f_qtyreserve+qty where f_store=store and f_goods=goods_id;
		SET i = i + 1; 
	END while;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_create_preorder` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_create_preorder`(
	IN `preorder` JSON
)
BEGIN 
DECLARE result JSON; 
DECLARE id CHAR(36) DEFAULT JSON_VALUE(preorder, '$.f_id');
DECLARE table_id INT DEFAULT JSON_VALUE(preorder, '$.f_table');
DECLARE user_id INT DEFAULT JSON_VALUE(preorder, '$.f_staff');
DECLARE pdate DATE DEFAULT JSON_VALUE(preorder, '$.date');
DECLARE ptime TIME DEFAULT JSON_VALUE(preorder, '$.time');
DECLARE guest TINYTEXT DEFAULT JSON_VALUE(preorder, '$.guest');
DECLARE phone TINYTEXT DEFAULT JSON_VALUE(preorder, '$.phone');
DECLARE email TINYTEXT DEFAULT JSON_VALUE(preorder, '$.email');
DECLARE guest_count INT DEFAULT JSON_VALUE(preorder, '$.guests_count');
DECLARE amount DECIMAL DEFAULT JSON_VALUE(preorder, '$.prepaid');
DECLARE comments TINYTEXT DEFAULT JSON_VALUE(preorder, '$.comments');
DECLARE feedback TINYTEXT DEFAULT JSON_VALUE(preorder, '$.feedback');

DECLARE guest_id INT DEFAULT NULL;
DECLARE hall_id INT;
DECLARE hall_prefix CHAR(8);
DECLARE hall_counter INT;

CREATE temporary TABLE ret (f_json JSON);

SELECT f_id INTO guest_id FROM c_partners WHERE f_phone=phone;
if (guest_id IS NULL) then
	INSERT INTO c_partners (f_name, f_taxname, f_phone, f_email) VALUES (guest, guest, phone, email);
	SET guest_id = LAST_INSERT_ID();
ELSE
	UPDATE c_partners SET f_name=guest, f_taxname=guest, f_email=email, f_phone=phone WHERE f_id=guest_id;
END if;

if (id is NULL) THEN 
	select JSON_insert(preorder, '$.noret', 1) INTO preorder;
	select sp_create_order(preorder) INTO id;
	update o_preorder set f_datefor=pdate, f_timefor=ptime, f_guests=guest_count, f_prepaidcash=amount, f_guest=guest_id, f_comment=comments, f_feedback=feedback WHERE f_id=id; 
ELSE 
	UPDATE o_preorder SET f_datefor=pdate, f_timefor=ptime, f_guests=guest_count, f_prepaidcash=amount, f_guest=guest_id,
	f_comment=comments, f_feedback=feedback, f_fortable=table_id WHERE f_id=id;
	UPDATE o_header SET f_table=table_id WHERE  f_id=id;
END if; 
insert into ret VALUES (JSON_OBJECT('kStatus', 1, 'id', id));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_del_bclientsdebts` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_del_bclientsdebts`(cond CHAR (36) COLLATE LATIN1_GENERAL_CI, delmode INT)
BEGIN 
DECLARE c INT DEFAULT 0; 
IF delmode = 1 THEN
SELECT COUNT(f_id) INTO c
FROM b_clients_debts
WHERE f_order=cond; ELSEIF delmode = 2 THEN
  SELECT COUNT(f_id) INTO c
FROM b_clients_debts
WHERE f_order=cond;
ELSEIF delmode = 3 THEN
  SELECT COUNT(f_id) INTO c
FROM b_clients_debts
WHERE f_order=cond; 
ELSE SIGNAL SQLSTATE '45000'
  SET MESSAGE_TEXT = 'UNKNOWN MODE OF REMOVE';
END IF;
IF c > 1 THEN 
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REMOVE MORE THAN 1 ROW PROHIBITED'; 
END IF; 
IF delmode = 1 THEN
DELETE
FROM b_clients_debts
WHERE f_order=cond; 
ELSEIF delmode = 2 THEN
  DELETE
  FROM b_clients_debts WHERE f_order=cond; 
ELSEIF delmode = 3 THEN
  DELETE
  FROM b_clients_debts WHERE f_order=cond; 
ELSE SIGNAL SQLSTATE '45000'
  SET MESSAGE_TEXT = 'UNKNOWN MODE OF REMOVE';
END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `store_decompilation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `store_decompilation`(in p_in json, out p_out json)
begin
end ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `waiter_add_dish` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `waiter_add_dish`(f_in json, out f_out json)
sp:begin
    declare fHeader char(36) collate latin1_general_ci;
    declare menuId int;
    declare dishId int;
    declare dishMenuId int;
    declare price float;
    declare emarks tinytext;
    declare specialComment tinytext;
    declare qty1 float;
    declare guest int;
    declare row int;
    declare currentStaff int;
    set fHeader = json_value(f_in, '$.f_header');
    set menuId = json_value(f_in, '$.menuid');
    set dishMenuId = json_value(f_in, '$.f_dish_menu_id');
    set price = json_value(f_in, '$.f_price');
    set emarks = json_value(f_in, '$.f_emarks');
    set specialComment = json_value(f_in, '$.f_special_comment');
    set qty1 = json_value(f_in, '$.f_qty1');
    set guest = json_value(f_in, '$.f_quest');
    set row = json_value(f_in, '$.f_row');
    set currentStaff  = json_value(f_in, '$.f_current_staff');
    
    select f_dish, f_addbyqr
    into dishId, @f_addbyqr
                             from d_dish d
                             left join  d_menu m on m.f_dish=d.f_id
                                           where m.f_id=dishMenuId;
    
    select f_qty into @stopListQty from d_stoplist where f_dish=dishId;
    if (@stopListQty is not null and @stopListQty - qty1 < 0) then
        select JSON_OBJECT('status', 0, 'message', 'Stoplist reached') into f_out;
        leave sp;
    end if;

    select uuid() into @f_id;
    insert into o_body (f_id, f_header, f_dish, f_state, f_qty1, f_qty2,
                        f_price, f_service, f_discount, f_total, f_grandtotal,
                        f_store, f_print1, f_print2, f_remind, f_canservice, f_candiscount,
                        f_guest, f_row, f_fromtable,f_appendtime, f_appenduser, f_emarks)
    values (@f_id, fHeader, dishId, 1, qty1, 0,
            price,  0, 0, price, price,
            @f_store, @f_print1, @f_print2, @f_remind, @f_canservice, @f_candiscount,
            guest, row, 0, current_timestamp, currentStaff, emarks);

    select json_object('status', 2, 'message', 'adddish_ok') into f_out;
end ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `waiter_close_table` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `waiter_close_table`(f_in json, out f_out json)
proc_end:
begin
    declare fid char(36) collate latin1_general_ci default json_value(f_in, '$.f_id');
    update h_tables
    set f_locktime=null,
        f_locksrc=null
    where f_locksrc = json_value(f_in, '$.f_locksrc')
      and f_id = json_value(f_in, '$.f_table');
    insert into log(f_comp, f_date, f_time, f_user, f_invoice, f_action)
    values (json_value(f_in, '$.f_locksrc'), current_date, current_time,
            json_value(f_in, '$.f_current_staff_name'), fid, 'Ելք պատվերից');
    select coalesce(count(*), 0) into @f_count from o_body where f_header = fid;
    if (@f_count = 0) then
        delete from o_header where f_id = fid;
        insert into log(f_comp, f_date, f_time, f_user, f_invoice, f_action)
        values (json_value(f_in, '$.f_locksrc'), current_date, current_time,
                json_value(f_in, '$.f_current_staff_name'), fid, 'Դատարկ պատվերի հեռացում');
    else
        select coalesce(count(*), 0) into @f_count from o_body where f_header = fid and f_state=1;
        if (@f_count = 0) then
            update o_header set f_state=4 where f_id=fid;
            insert into log(f_comp, f_date, f_time, f_user, f_invoice, f_action)
        values (json_value(f_in, '$.f_locksrc'), current_date, current_time,
                json_value(f_in, '$.f_current_staff_name'), fid, 'Դատարկ պատվերի չեղարկում ');
        end if;
    end if;
    set f_out = json_object(
            'status', 1);
end ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `waiter_open_order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `waiter_open_order`(fid char(36) COLLATE latin1_general_ci, out f_header json, out f_body json)
begin
select json_object('f_id', o.f_id,
                       'f_staff', o.f_staff,
    'f_table', o.f_table,
    'f_servicefactor', o.f_servicefactor,
    'f_discountfactor', o.f_discountfactor,
                       'f_staff_name', concat_ws(' ', u1.f_last, u1.f_first))
    into f_header
    from o_header o
             left join s_user u1 on u1.f_id = o.f_cashier
    where o.f_id = fid;

    select json_arrayagg(json_object(
                   'f_id', b.f_id,
                   'f_state', b.f_state,
                   'f_dish', b.f_dish,
                   'f_dish_name', d.f_name,
                   'f_qty1', b.f_qty1,
                   'f_qty2', b.f_qty2,
                   'f_price', b.f_price,
                   'f_comment', b.f_comment,
                   'f_comment2', b.f_comment2,
                   'f_guest', b.f_guest,
                         'f_fromtable', b.f_fromtable,
                         'f_emarks', b.f_emarks,
                         'f_printtime', b.f_printtime,
                         'f_appendtime', b.f_appendtime,
                         'f_removetime', b.f_removetime
           ) ) into f_body

    from o_body b
             inner join d_dish d on d.f_id = b.f_dish
    where b.f_header = fid
    order by b.f_guest, b.f_appendtime;
end ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `waiter_open_table` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `waiter_open_table`(f_in json, out f_out json)
proc_end:
begin
    declare fid char(36) collate latin1_general_ci;
    
    SELECT h.f_id, if(t.f_special_config IS NULL, h.f_settings, t.f_special_config)
    into @f_hall, @f_config
    FROM h_tables t
             INNER JOIN h_halls h ON h.f_id = t.f_hall
    WHERE t.f_id = json_value(f_in, '$.f_table');

    
    select o.f_id, t.f_locksrc
    into fid, @f_locksrc
    from o_header o
             left join h_tables t on t.f_id = o.f_table
    where o.f_table = json_value(f_in, '$.f_table')
      and o.f_state = 1
    limit 1
    for
    update;
    
    if (@f_locksrc is not null) then
        if (@f_locksrc collate utf8mb4_general_ci <> json_value(f_in, '$.f_locksrc')) then
            set f_out = json_object('status', 0, 'message', concat_ws(',', 'Պատվերը խմբագրվում է այլ տեղ։', @f_locksrc,
                                                                      json_value(f_in, '$.f_locksrc')));
            leave proc_end;
        end if;
    end if;
    update h_tables
    set f_locktime=current_timestamp,
        f_locksrc=json_value(f_in, '$.f_locksrc')
    where f_id = json_value(f_in, '$.f_table');
    
    if (fid is null) then
        
        select f_counterhall into @f_counterhall from h_halls where f_id = @f_hall;
        select f_counter + 1, f_prefix, f_shift
        into @f_counter, @f_prefix, @f_shift
        from h_halls
        where f_id = @f_counterhall for
        update;
        update h_halls set f_counter=@f_counter where f_id = @f_counterhall;
        set fid = uuid();
        insert into o_header
        (f_id, f_hallid, f_prefix, f_state, f_hall, f_table,
         f_dateopen, f_dateclose, f_datecash, f_timeopen, f_timeclose,
         f_cashier, f_comment, f_amounttotal, f_amountcash, f_amountcard, f_amountprepaid, f_amountbank,
         f_amountcredit, f_amountidram, f_amountpayx, f_telcell, f_amounttelcell, f_amountdebt,
         f_amountother, f_amountservice, f_amountdiscount, f_creditCardId, f_otherid, f_shift,
         f_source, f_saletype, f_partner, f_currentstaff, f_cash, f_change, f_hotel, f_currency,
         f_taxpayertin, f_working_session)
        values (fid, @f_counter, @f_prefix, 1, @f_hall, json_value(f_in, '$.f_table'),
                current_date, current_date, current_date, current_time, current_time,
                json_value(f_in, '$.f_current_staff'), '', 0, 0, 0, 0, 0,
                0, 0, 0, 0, 0, 0,
                0, 0, 0, 0, 0, 0,
                0, 0, null, json_value(f_in, '$.f_current_staff'), 0, 0, 0, 1,
                null, @f_shift);

        insert into log(f_comp, f_date, f_time, f_user, f_invoice, f_action)
        values (json_value(f_in, '$.f_locksrc'), current_date, current_time,
                json_value(f_in, '$.f_current_staff_name'), fid, 'Նոր պատվեր');

    end if;

    call waiter_open_order(fid, @header, @body);

    set f_out = json_object(
            'status', 1,
            'config', json_compact(@f_config),
            'header', json_compact(@header),
            'body', json_compact(@body));

    insert into log(f_comp, f_date, f_time, f_user, f_invoice, f_action)
    values (json_value(f_in, '$.f_locksrc'), current_date, current_time,
            json_value(f_in, '$.f_current_staff_name'), fid, 'Մուտք պատվեր');

end ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-30  9:53:51

