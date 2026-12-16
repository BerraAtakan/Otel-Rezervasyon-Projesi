-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: otel_rezervasyon
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `ekhizmet`
--

DROP TABLE IF EXISTS `ekhizmet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ekhizmet` (
  `hizmet_id` int NOT NULL AUTO_INCREMENT,
  `hizmet_adi` varchar(100) NOT NULL,
  `birim_fiyat` decimal(10,2) NOT NULL,
  PRIMARY KEY (`hizmet_id`),
  UNIQUE KEY `hizmet_adi` (`hizmet_adi`),
  CONSTRAINT `chk_hizmet_fiyat` CHECK ((`birim_fiyat` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ekhizmet`
--

LOCK TABLES `ekhizmet` WRITE;
/*!40000 ALTER TABLE `ekhizmet` DISABLE KEYS */;
INSERT INTO `ekhizmet` VALUES (1,'Kahvalti',350.00),(2,'Spa',800.00),(3,'Otopark',200.00),(4,'Oda Servisi',450.00),(5,'Camasirhane',300.00);
/*!40000 ALTER TABLE `ekhizmet` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `islemlog`
--

DROP TABLE IF EXISTS `islemlog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `islemlog` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `tablo_adi` varchar(50) NOT NULL,
  `kayit_id` int NOT NULL,
  `islem_turu` varchar(20) NOT NULL,
  `eski_deger` json DEFAULT NULL,
  `yeni_deger` json DEFAULT NULL,
  `islem_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`),
  CONSTRAINT `chk_log_islem` CHECK ((`islem_turu` in (_utf8mb4'INSERT',_utf8mb4'UPDATE',_utf8mb4'DELETE')))
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `islemlog`
--

LOCK TABLES `islemlog` WRITE;
/*!40000 ALTER TABLE `islemlog` DISABLE KEYS */;
INSERT INTO `islemlog` VALUES (1,'rezervasyon',2,'UPDATE','{\"durum\": \"onayli\", \"oda_id\": 2, \"misafir_id\": 2, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-12\", \"giris_tarihi\": \"2026-12-10\"}','{\"durum\": \"onayli\", \"oda_id\": 1, \"misafir_id\": 2, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-13\", \"giris_tarihi\": \"2026-12-11\"}','2026-12-07 22:36:39'),(2,'rezervasyon',2,'UPDATE','{\"durum\": \"onayli\", \"oda_id\": 1, \"misafir_id\": 2, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-13\", \"giris_tarihi\": \"2026-12-11\"}','{\"durum\": \"onayli\", \"oda_id\": 2, \"misafir_id\": 2, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-12\", \"giris_tarihi\": \"2026-12-10\"}','2026-12-07 22:38:03'),(3,'rezervasyon',256,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 1, \"misafir_id\": 50, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','2026-12-07 22:43:26'),(4,'rezervasyon',256,'UPDATE','{\"durum\": \"onayli\", \"oda_id\": 1, \"misafir_id\": 50, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','{\"durum\": \"onayli\", \"oda_id\": 1, \"misafir_id\": 50, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-08\", \"giris_tarihi\": \"2026-12-06\"}','2026-12-07 22:51:30'),(5,'rezervasyon',257,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 20, \"misafir_id\": 49, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2027-03-03\", \"giris_tarihi\": \"2027-03-01\"}','2026-12-08 21:15:42'),(6,'rezervasyon',257,'DELETE','{\"durum\": \"onayli\", \"oda_id\": 20, \"misafir_id\": 49, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2027-03-03\", \"giris_tarihi\": \"2027-03-01\"}',NULL,'2026-12-08 21:16:34'),(7,'rezervasyon',258,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 3, \"misafir_id\": 48, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2027-02-22\", \"giris_tarihi\": \"2027-02-20\"}','2026-12-08 22:11:08'),(8,'rezervasyon',258,'UPDATE','{\"durum\": \"onayli\", \"oda_id\": 3, \"misafir_id\": 48, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2027-02-22\", \"giris_tarihi\": \"2027-02-20\"}','{\"durum\": \"iptal\", \"oda_id\": 3, \"misafir_id\": 48, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2027-02-22\", \"giris_tarihi\": \"2027-02-20\"}','2026-12-08 22:15:35'),(9,'rezervasyon',259,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 20, \"misafir_id\": 45, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-03\", \"giris_tarihi\": \"2026-12-01\"}','2026-12-08 22:46:28'),(10,'rezervasyon',259,'UPDATE','{\"durum\": \"onayli\", \"oda_id\": 20, \"misafir_id\": 45, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-03\", \"giris_tarihi\": \"2026-12-01\"}','{\"durum\": \"onayli\", \"oda_id\": 20, \"misafir_id\": 45, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','2026-12-08 22:48:02'),(11,'rezervasyon',260,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 4, \"misafir_id\": 41, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','2026-12-08 22:53:02'),(12,'rezervasyon',261,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 5, \"misafir_id\": 42, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','2026-12-08 22:53:16'),(13,'rezervasyon',262,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 8, \"misafir_id\": 46, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','2026-12-08 22:53:32'),(14,'rezervasyon',263,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 7, \"misafir_id\": 44, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','2026-12-08 22:54:42'),(15,'rezervasyon',264,'INSERT',NULL,'{\"durum\": \"onayli\", \"oda_id\": 6, \"misafir_id\": 43, \"kisi_sayisi\": 2, \"cikis_tarihi\": \"2026-12-09\", \"giris_tarihi\": \"2026-12-07\"}','2026-12-08 22:55:31'),(16,'odeme',4,'INSERT',NULL,'{\"tutar\": 3500.00, \"odeme_id\": 4, \"odeme_turu\": \"nakit\", \"konaklama_id\": 10, \"odeme_tarihi\": \"2026-12-09 18:50:41.000000\"}','2026-12-09 18:50:41'),(17,'odeme',5,'INSERT',NULL,'{\"tutar\": 3250.00, \"odeme_id\": 5, \"odeme_turu\": \"nakit\", \"konaklama_id\": 6, \"odeme_tarihi\": \"2026-12-09 18:51:27.000000\"}','2026-12-09 18:51:27'),(18,'odeme',6,'INSERT',NULL,'{\"tutar\": 3100.00, \"odeme_id\": 6, \"odeme_turu\": \"kart\", \"konaklama_id\": 7, \"odeme_tarihi\": \"2026-12-09 18:51:56.000000\"}','2026-12-09 18:51:56'),(19,'odeme',7,'INSERT',NULL,'{\"tutar\": 3450.00, \"odeme_id\": 7, \"odeme_turu\": \"nakit\", \"konaklama_id\": 8, \"odeme_tarihi\": \"2026-12-09 18:52:26.000000\"}','2026-12-09 18:52:26'),(20,'odeme',8,'INSERT',NULL,'{\"tutar\": 3600.00, \"odeme_id\": 8, \"odeme_turu\": \"kart\", \"konaklama_id\": 9, \"odeme_tarihi\": \"2026-12-09 18:52:37.000000\"}','2026-12-09 18:52:37');
/*!40000 ALTER TABLE `islemlog` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `konaklama`
--

DROP TABLE IF EXISTS `konaklama`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `konaklama` (
  `konaklama_id` int NOT NULL AUTO_INCREMENT,
  `rezervasyon_id` int NOT NULL,
  `gercek_giris` datetime NOT NULL,
  `gercek_cikis` datetime DEFAULT NULL,
  `giris_personel_id` int NOT NULL,
  `cikis_personel_id` int DEFAULT NULL,
  PRIMARY KEY (`konaklama_id`),
  UNIQUE KEY `rezervasyon_id` (`rezervasyon_id`),
  KEY `fk_konaklama_giris_personel` (`giris_personel_id`),
  KEY `fk_konaklama_cikis_personel` (`cikis_personel_id`),
  CONSTRAINT `fk_konaklama_cikis_personel` FOREIGN KEY (`cikis_personel_id`) REFERENCES `personel` (`personel_id`),
  CONSTRAINT `fk_konaklama_giris_personel` FOREIGN KEY (`giris_personel_id`) REFERENCES `personel` (`personel_id`),
  CONSTRAINT `fk_konaklama_rezervasyon` FOREIGN KEY (`rezervasyon_id`) REFERENCES `rezervasyon` (`rezervasyon_id`),
  CONSTRAINT `chk_konaklama_cikis_personel` CHECK ((((`gercek_cikis` is null) and (`cikis_personel_id` is null)) or ((`gercek_cikis` is not null) and (`cikis_personel_id` is not null)))),
  CONSTRAINT `chk_konaklama_tarih` CHECK (((`gercek_cikis` is null) or (`gercek_cikis` > `gercek_giris`)))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `konaklama`
--

LOCK TABLES `konaklama` WRITE;
/*!40000 ALTER TABLE `konaklama` DISABLE KEYS */;
INSERT INTO `konaklama` VALUES (1,256,'2026-12-06 14:00:00','2026-12-07 22:52:29',2,2),(2,2,'2026-12-07 22:54:12',NULL,2,NULL),(3,3,'2026-12-07 14:00:00','2026-12-08 22:30:37',2,2),(4,81,'2027-01-07 14:00:00',NULL,2,NULL),(5,259,'2026-12-07 14:00:00','2026-12-08 22:49:01',2,2),(6,264,'2026-12-07 14:00:00','2026-12-09 18:51:27',2,2),(7,263,'2026-12-07 14:00:00','2026-12-09 18:51:56',2,2),(8,262,'2026-12-07 14:00:00','2026-12-09 18:52:26',2,2),(9,261,'2026-12-07 14:00:00','2026-12-09 18:52:37',2,2),(10,260,'2026-12-07 14:00:00','2026-12-09 18:50:41',2,2);
/*!40000 ALTER TABLE `konaklama` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_konaklama_giris` AFTER INSERT ON `konaklama` FOR EACH ROW BEGIN
    UPDATE oda
    SET durum = 'dolu'
    WHERE oda_id = (
        SELECT oda_id
        FROM rezervasyon
        WHERE rezervasyon_id = NEW.rezervasyon_id
    );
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_konaklama_cikis` AFTER UPDATE ON `konaklama` FOR EACH ROW BEGIN
    IF OLD.gercek_cikis IS NULL
       AND NEW.gercek_cikis IS NOT NULL THEN

        UPDATE oda
        SET durum = 'temizlikte'
        WHERE oda_id = (
            SELECT oda_id
            FROM rezervasyon
            WHERE rezervasyon_id = NEW.rezervasyon_id
        );

    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `konaklamahizmeti`
--

DROP TABLE IF EXISTS `konaklamahizmeti`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `konaklamahizmeti` (
  `konaklama_hizmet_id` int NOT NULL AUTO_INCREMENT,
  `konaklama_id` int NOT NULL,
  `hizmet_id` int NOT NULL,
  `adet` int NOT NULL,
  `hizmet_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `uygulanan_birim_fiyat` decimal(10,2) NOT NULL,
  PRIMARY KEY (`konaklama_hizmet_id`),
  KEY `fk_kh_konaklama` (`konaklama_id`),
  KEY `fk_kh_hizmet` (`hizmet_id`),
  CONSTRAINT `fk_kh_hizmet` FOREIGN KEY (`hizmet_id`) REFERENCES `ekhizmet` (`hizmet_id`),
  CONSTRAINT `fk_kh_konaklama` FOREIGN KEY (`konaklama_id`) REFERENCES `konaklama` (`konaklama_id`),
  CONSTRAINT `chk_kh_adet` CHECK ((`adet` > 0)),
  CONSTRAINT `chk_kh_fiyat` CHECK ((`uygulanan_birim_fiyat` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `konaklamahizmeti`
--

LOCK TABLES `konaklamahizmeti` WRITE;
/*!40000 ALTER TABLE `konaklamahizmeti` DISABLE KEYS */;
INSERT INTO `konaklamahizmeti` VALUES (1,1,1,2,'2026-12-07 00:00:00',350.00),(2,2,2,1,'2026-12-08 00:00:00',800.00),(3,2,4,1,'2026-12-08 00:00:00',450.00),(4,3,1,2,'2026-12-08 00:00:00',350.00),(5,3,3,1,'2026-12-08 00:00:00',200.00),(6,4,2,1,'2027-01-08 00:00:00',800.00),(7,5,1,2,'2026-12-08 00:00:00',350.00),(9,10,1,2,'2026-12-09 00:00:00',350.00),(10,9,2,1,'2026-12-09 00:00:00',800.00),(11,8,3,1,'2026-12-09 00:00:00',200.00),(12,8,4,1,'2026-12-09 00:00:00',450.00),(13,7,5,1,'2026-12-09 00:00:00',300.00),(14,6,4,1,'2026-12-09 00:00:00',450.00);
/*!40000 ALTER TABLE `konaklamahizmeti` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kullanici`
--

DROP TABLE IF EXISTS `kullanici`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `kullanici` (
  `kullanici_id` int NOT NULL AUTO_INCREMENT,
  `kullanici_adi` varchar(50) NOT NULL,
  `sifre_hash` varchar(255) NOT NULL,
  `rol` varchar(20) NOT NULL,
  `misafir_id` int DEFAULT NULL,
  `personel_id` int DEFAULT NULL,
  PRIMARY KEY (`kullanici_id`),
  UNIQUE KEY `kullanici_adi` (`kullanici_adi`),
  UNIQUE KEY `misafir_id` (`misafir_id`),
  UNIQUE KEY `personel_id` (`personel_id`),
  CONSTRAINT `fk_kullanici_misafir` FOREIGN KEY (`misafir_id`) REFERENCES `misafir` (`misafir_id`),
  CONSTRAINT `fk_kullanici_personel` FOREIGN KEY (`personel_id`) REFERENCES `personel` (`personel_id`),
  CONSTRAINT `chk_kullanici_iliskisi` CHECK ((((`rol` = _utf8mb4'misafir') and (`misafir_id` is not null) and (`personel_id` is null)) or ((`rol` in (_utf8mb4'resepsiyon',_utf8mb4'yonetici')) and (`personel_id` is not null) and (`misafir_id` is null)))),
  CONSTRAINT `chk_kullanici_rol` CHECK ((`rol` in (_utf8mb4'misafir',_utf8mb4'resepsiyon',_utf8mb4'yonetici')))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kullanici`
--

LOCK TABLES `kullanici` WRITE;
/*!40000 ALTER TABLE `kullanici` DISABLE KEYS */;
INSERT INTO `kullanici` VALUES (1,'ahmet.yilmaz','TEST_HASH_001','misafir',1,NULL),(2,'mehmet.demir','TEST_HASH_002','misafir',2,NULL),(3,'ayse.kaya','TEST_HASH_003','misafir',3,NULL),(4,'fatma.celik','TEST_HASH_004','misafir',4,NULL),(5,'mustafa.sahin','TEST_HASH_005','misafir',5,NULL),(6,'yonetici','TEST_HASH_006','yonetici',NULL,1),(7,'resepsiyon1','TEST_HASH_007','resepsiyon',NULL,2),(8,'resepsiyon2','TEST_HASH_008','resepsiyon',NULL,3);
/*!40000 ALTER TABLE `kullanici` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `misafir`
--

DROP TABLE IF EXISTS `misafir`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `misafir` (
  `misafir_id` int NOT NULL AUTO_INCREMENT,
  `ad` varchar(50) NOT NULL,
  `soyad` varchar(50) NOT NULL,
  `tc_pasaport_no` varchar(20) NOT NULL,
  `telefon` varchar(20) DEFAULT NULL,
  `eposta` varchar(100) DEFAULT NULL,
  `dogum_tarihi` date DEFAULT NULL,
  PRIMARY KEY (`misafir_id`),
  UNIQUE KEY `tc_pasaport_no` (`tc_pasaport_no`),
  KEY `idx_misafir_eposta` (`eposta`)
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `misafir`
--

LOCK TABLES `misafir` WRITE;
/*!40000 ALTER TABLE `misafir` DISABLE KEYS */;
INSERT INTO `misafir` VALUES (1,'Ahmet','Yilmaz','TEST000001','05000000001','ahmet.yilmaz@example.com','1995-04-12'),(2,'Mehmet','Demir','TEST000002','05000000002','mehmet.demir@example.com','1990-08-21'),(3,'Ayse','Kaya','TEST000003','05000000003','ayse.kaya@example.com','1998-02-15'),(4,'Fatma','Celik','TEST000004','05000000004','fatma.celik@example.com','1992-11-30'),(5,'Mustafa','Sahin','TEST000005','05000000005','mustafa.sahin@example.com','1988-06-17'),(6,'Zeynep','Yildiz','TEST000006','05000000006','zeynep.yildiz@example.com','1999-03-25'),(7,'Emre','Aydin','TEST000007','05000000007','emre.aydin@example.com','1996-07-09'),(8,'Elif','Ozdemir','TEST000008','05000000008','elif.ozdemir@example.com','1997-12-04'),(9,'Burak','Arslan','TEST000009','05000000009','burak.arslan@example.com','1993-05-19'),(10,'Merve','Dogan','TEST000010','05000000010','merve.dogan@example.com','2000-09-11'),(11,'Can','Kilic','TEST000011','05000000011','can.kilic@example.com','1994-01-22'),(12,'Deniz','Aslan','TEST000012','05000000012','deniz.aslan@example.com','1991-10-13'),(13,'Esra','Koc','TEST000013','05000000013','esra.koc@example.com','1995-03-08'),(14,'Onur','Kurt','TEST000014','05000000014','onur.kurt@example.com','1989-07-27'),(15,'Buse','Acar','TEST000015','05000000015','buse.acar@example.com','2001-02-14'),(16,'Kerem','Polat','TEST000016','05000000016','kerem.polat@example.com','1997-06-05'),(17,'Ece','Sari','TEST000017','05000000017','ece.sari@example.com','1998-09-16'),(18,'Murat','Aksoy','TEST000018','05000000018','murat.aksoy@example.com','1987-12-20'),(19,'Selin','Yavuz','TEST000019','05000000019','selin.yavuz@example.com','1996-04-03'),(20,'Okan','Guler','TEST000020','05000000020','okan.guler@example.com','1992-08-29'),(21,'Gamze','Bulut','TEST000021','05000000021','gamze.bulut@example.com','1999-11-07'),(22,'Ali','Keskin','TEST000022','05000000022','ali.keskin@example.com','1986-05-18'),(23,'Seda','Tekin','TEST000023','05000000023','seda.tekin@example.com','1994-02-26'),(24,'Tolga','Avci','TEST000024','05000000024','tolga.avci@example.com','1990-06-12'),(25,'Derya','Tas','TEST000025','05000000025','derya.tas@example.com','1997-10-24'),(26,'Berk','Eren','TEST000026','05000000026','berk.eren@example.com','1995-01-09'),(27,'Ceren','Kara','TEST000027','05000000027','ceren.kara@example.com','2000-07-14'),(28,'Serkan','Coskun','TEST000028','05000000028','serkan.coskun@example.com','1988-03-31'),(29,'Nazli','Ergin','TEST000029','05000000029','nazli.ergin@example.com','1993-12-08'),(30,'Kaan','Gunes','TEST000030','05000000030','kaan.gunes@example.com','1991-04-17'),(31,'Irem','Korkmaz','TEST000031','05000000031','irem.korkmaz@example.com','1998-06-23'),(32,'Baris','Cetin','TEST000032','05000000032','baris.cetin@example.com','1989-09-05'),(33,'Asli','Kaplan','TEST000033','05000000033','asli.kaplan@example.com','1996-11-19'),(34,'Eren','Yalcin','TEST000034','05000000034','eren.yalcin@example.com','1994-07-02'),(35,'Melis','Ozkan','TEST000035','05000000035','melis.ozkan@example.com','2001-05-28'),(36,'Hakan','Karaaslan','TEST000036','05000000036','hakan.karaaslan@example.com','1985-02-11'),(37,'Yasemin','Kilic','TEST000037','05000000037','yasemin.kilic@example.com','1992-09-22'),(38,'Furkan','Ozturk','TEST000038','05000000038','furkan.ozturk@example.com','1997-01-16'),(39,'Sinem','Aydogdu','TEST000039','05000000039','sinem.aydogdu@example.com','1995-08-07'),(40,'Volkan','Sahin','TEST000040','05000000040','volkan.sahin@example.com','1987-04-26'),(41,'Ebru','Yildirim','TEST000041','05000000041','ebru.yildirim@example.com','1993-06-15'),(42,'Omer','Faruk','TEST000042','05000000042','omer.faruk@example.com','1990-12-01'),(43,'Nisa','Aksu','TEST000043','05000000043','nisa.aksu@example.com','2000-03-19'),(44,'Arda','Celik','TEST000044','05000000044','arda.celik@example.com','1999-07-30'),(45,'Sila','Duman','TEST000045','05000000045','sila.duman@example.com','1996-10-06'),(46,'Kubra','Yilmaz','TEST000046','05000000046','kubra.yilmaz@example.com','1994-05-13'),(47,'Enes','Kaya','TEST000047','05000000047','enes.kaya@example.com','1998-12-27'),(48,'Damla','Ozkan','TEST000048','05000000048','damla.ozkan@example.com','1991-02-09'),(49,'Yusuf','Demir','TEST000049','05000000049','yusuf.demir@example.com','1986-08-18'),(50,'Nehir','Arslan','TEST000050','05000000050','nehir.arslan@example.com','2002-04-21');
/*!40000 ALTER TABLE `misafir` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `oda`
--

DROP TABLE IF EXISTS `oda`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `oda` (
  `oda_id` int NOT NULL AUTO_INCREMENT,
  `oda_numarasi` varchar(10) NOT NULL,
  `kat` int NOT NULL,
  `oda_tipi_id` int NOT NULL,
  `durum` varchar(20) NOT NULL DEFAULT 'bos',
  PRIMARY KEY (`oda_id`),
  UNIQUE KEY `oda_numarasi` (`oda_numarasi`),
  KEY `fk_oda_tip` (`oda_tipi_id`),
  CONSTRAINT `fk_oda_tip` FOREIGN KEY (`oda_tipi_id`) REFERENCES `odatipi` (`oda_tipi_id`),
  CONSTRAINT `chk_oda_durum` CHECK ((`durum` in (_utf8mb4'bos',_utf8mb4'dolu',_utf8mb4'temizlikte',_utf8mb4'bakimda')))
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `oda`
--

LOCK TABLES `oda` WRITE;
/*!40000 ALTER TABLE `oda` DISABLE KEYS */;
INSERT INTO `oda` VALUES (1,'101',1,1,'dolu'),(2,'102',1,1,'dolu'),(3,'103',1,1,'temizlikte'),(4,'104',1,1,'bos'),(5,'105',1,1,'bos'),(6,'106',1,1,'bos'),(7,'107',1,1,'bos'),(8,'108',1,1,'bos'),(9,'109',1,1,'bos'),(10,'110',1,1,'bos'),(11,'201',2,2,'bos'),(12,'202',2,2,'bos'),(13,'203',2,2,'bos'),(14,'204',2,2,'bos'),(15,'205',2,2,'bos'),(16,'206',2,2,'bos'),(17,'301',3,3,'bos'),(18,'302',3,3,'bos'),(19,'303',3,3,'bos'),(20,'304',3,3,'bos');
/*!40000 ALTER TABLE `oda` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `odatipi`
--

DROP TABLE IF EXISTS `odatipi`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `odatipi` (
  `oda_tipi_id` int NOT NULL AUTO_INCREMENT,
  `tip_adi` varchar(50) NOT NULL,
  `kapasite` int NOT NULL,
  `aciklama` varchar(255) DEFAULT NULL,
  `temel_fiyat` decimal(10,2) NOT NULL,
  PRIMARY KEY (`oda_tipi_id`),
  UNIQUE KEY `tip_adi` (`tip_adi`),
  CONSTRAINT `chk_kapasite` CHECK ((`kapasite` > 0)),
  CONSTRAINT `chk_temel_fiyat` CHECK ((`temel_fiyat` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `odatipi`
--

LOCK TABLES `odatipi` WRITE;
/*!40000 ALTER TABLE `odatipi` DISABLE KEYS */;
INSERT INTO `odatipi` VALUES (1,'Standart',2,'Standart özelliklere sahip oda',1500.00),(2,'Deluxe',3,'Geniş ve konforlu oda',2500.00),(3,'Suit',4,'Lüks ve geniş konaklama odası',4000.00);
/*!40000 ALTER TABLE `odatipi` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `odeme`
--

DROP TABLE IF EXISTS `odeme`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `odeme` (
  `odeme_id` int NOT NULL AUTO_INCREMENT,
  `konaklama_id` int NOT NULL,
  `tutar` decimal(10,2) NOT NULL,
  `odeme_turu` varchar(20) NOT NULL,
  `odeme_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`odeme_id`),
  KEY `fk_odeme_konaklama` (`konaklama_id`),
  CONSTRAINT `fk_odeme_konaklama` FOREIGN KEY (`konaklama_id`) REFERENCES `konaklama` (`konaklama_id`),
  CONSTRAINT `chk_odeme_turu` CHECK ((`odeme_turu` in (_utf8mb4'nakit',_utf8mb4'kart'))),
  CONSTRAINT `chk_odeme_tutar` CHECK ((`tutar` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `odeme`
--

LOCK TABLES `odeme` WRITE;
/*!40000 ALTER TABLE `odeme` DISABLE KEYS */;
INSERT INTO `odeme` VALUES (1,1,2100.00,'nakit','2026-12-07 22:52:29'),(2,3,2300.00,'kart','2026-12-08 22:30:37'),(3,5,4300.00,'kart','2026-12-08 22:49:01'),(4,10,3500.00,'nakit','2026-12-09 18:50:41'),(5,6,3250.00,'nakit','2026-12-09 18:51:27'),(6,7,3100.00,'kart','2026-12-09 18:51:56'),(7,8,3450.00,'nakit','2026-12-09 18:52:26'),(8,9,3600.00,'kart','2026-12-09 18:52:37');
/*!40000 ALTER TABLE `odeme` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_odeme_log_insert` AFTER INSERT ON `odeme` FOR EACH ROW BEGIN
    INSERT INTO islemlog
    (tablo_adi, kayit_id, islem_turu, eski_deger, yeni_deger)
    VALUES (
        'odeme',
        NEW.odeme_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'odeme_id', NEW.odeme_id,
            'konaklama_id', NEW.konaklama_id,
            'tutar', NEW.tutar,
            'odeme_turu', NEW.odeme_turu,
            'odeme_tarihi', NEW.odeme_tarihi
        )
    );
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_odeme_log_update` AFTER UPDATE ON `odeme` FOR EACH ROW BEGIN
    INSERT INTO islemlog
    (tablo_adi, kayit_id, islem_turu, eski_deger, yeni_deger)
    VALUES (
        'odeme',
        NEW.odeme_id,
        'UPDATE',
        JSON_OBJECT(
            'odeme_id', OLD.odeme_id,
            'konaklama_id', OLD.konaklama_id,
            'tutar', OLD.tutar,
            'odeme_turu', OLD.odeme_turu,
            'odeme_tarihi', OLD.odeme_tarihi
        ),
        JSON_OBJECT(
            'odeme_id', NEW.odeme_id,
            'konaklama_id', NEW.konaklama_id,
            'tutar', NEW.tutar,
            'odeme_turu', NEW.odeme_turu,
            'odeme_tarihi', NEW.odeme_tarihi
        )
    );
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_odeme_log_delete` AFTER DELETE ON `odeme` FOR EACH ROW BEGIN
    INSERT INTO islemlog
    (tablo_adi, kayit_id, islem_turu, eski_deger, yeni_deger)
    VALUES (
        'odeme',
        OLD.odeme_id,
        'DELETE',
        JSON_OBJECT(
            'odeme_id', OLD.odeme_id,
            'konaklama_id', OLD.konaklama_id,
            'tutar', OLD.tutar,
            'odeme_turu', OLD.odeme_turu,
            'odeme_tarihi', OLD.odeme_tarihi
        ),
        NULL
    );
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `personel`
--

DROP TABLE IF EXISTS `personel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personel` (
  `personel_id` int NOT NULL AUTO_INCREMENT,
  `ad` varchar(50) NOT NULL,
  `soyad` varchar(50) NOT NULL,
  `gorev` varchar(50) NOT NULL,
  `ise_giris_tarihi` date NOT NULL,
  PRIMARY KEY (`personel_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personel`
--

LOCK TABLES `personel` WRITE;
/*!40000 ALTER TABLE `personel` DISABLE KEYS */;
INSERT INTO `personel` VALUES (1,'Ahmet','Korkmaz','yonetici','2022-03-15'),(2,'Mehmet','Aydin','resepsiyon','2023-06-10'),(3,'Zeynep','Celik','resepsiyon','2024-01-20'),(4,'Emre','Yildiz','resepsiyon','2023-09-05'),(5,'Fatma','Demir','kat_gorevlisi','2022-11-12'),(6,'Ayse','Kaya','kat_gorevlisi','2024-04-18'),(7,'Burak','Sahin','kat_gorevlisi','2023-02-25'),(8,'Elif','Arslan','kat_gorevlisi','2025-01-08');
/*!40000 ALTER TABLE `personel` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rezervasyon`
--

DROP TABLE IF EXISTS `rezervasyon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rezervasyon` (
  `rezervasyon_id` int NOT NULL AUTO_INCREMENT,
  `misafir_id` int NOT NULL,
  `oda_id` int NOT NULL,
  `giris_tarihi` date NOT NULL,
  `cikis_tarihi` date NOT NULL,
  `kisi_sayisi` int NOT NULL,
  `durum` varchar(20) NOT NULL DEFAULT 'beklemede',
  `olusturma_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`rezervasyon_id`),
  KEY `fk_rezervasyon_misafir` (`misafir_id`),
  KEY `idx_rezervasyon_oda_tarih` (`oda_id`,`giris_tarihi`,`cikis_tarihi`),
  CONSTRAINT `fk_rezervasyon_misafir` FOREIGN KEY (`misafir_id`) REFERENCES `misafir` (`misafir_id`),
  CONSTRAINT `fk_rezervasyon_oda` FOREIGN KEY (`oda_id`) REFERENCES `oda` (`oda_id`),
  CONSTRAINT `chk_rezervasyon_durum` CHECK ((`durum` in (_utf8mb4'beklemede',_utf8mb4'onayli',_utf8mb4'iptal',_utf8mb4'tamamlandi'))),
  CONSTRAINT `chk_rezervasyon_kisi` CHECK ((`kisi_sayisi` > 0)),
  CONSTRAINT `chk_rezervasyon_tarih` CHECK ((`cikis_tarihi` > `giris_tarihi`))
) ENGINE=InnoDB AUTO_INCREMENT=265 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rezervasyon`
--

LOCK TABLES `rezervasyon` WRITE;
/*!40000 ALTER TABLE `rezervasyon` DISABLE KEYS */;
INSERT INTO `rezervasyon` VALUES (1,1,1,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(2,2,2,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(3,3,3,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(4,4,4,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(5,5,5,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(6,6,6,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(7,7,7,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(8,8,8,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(9,9,9,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(10,10,10,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(11,11,11,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(12,12,12,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(13,13,13,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(14,14,14,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(15,15,15,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(16,16,16,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(17,17,17,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(18,18,18,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(19,19,19,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(20,20,20,'2026-12-10','2026-12-12',2,'onayli','2026-12-07 20:10:58'),(21,21,1,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(22,22,2,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(23,23,3,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(24,24,4,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(25,25,5,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(26,26,6,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(27,27,7,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(28,28,8,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(29,29,9,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(30,30,10,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(31,31,11,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(32,32,12,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(33,33,13,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(34,34,14,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(35,35,15,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(36,36,16,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(37,37,17,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(38,38,18,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(39,39,19,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(40,40,20,'2026-12-17','2026-12-19',2,'onayli','2026-12-07 20:10:58'),(41,41,1,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(42,42,2,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(43,43,3,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(44,44,4,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(45,45,5,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(46,46,6,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(47,47,7,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(48,48,8,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(49,49,9,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(50,50,10,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(51,1,11,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(52,2,12,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(53,3,13,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(54,4,14,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(55,5,15,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(56,6,16,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(57,7,17,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(58,8,18,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(59,9,19,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(60,10,20,'2026-12-24','2026-12-26',2,'onayli','2026-12-07 20:10:58'),(61,11,1,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(62,12,2,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(63,13,3,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(64,14,4,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(65,15,5,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(66,16,6,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(67,17,7,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(68,18,8,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(69,19,9,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(70,20,10,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(71,21,11,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(72,22,12,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(73,23,13,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(74,24,14,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(75,25,15,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(76,26,16,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(77,27,17,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(78,28,18,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(79,29,19,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(80,30,20,'2026-12-31','2027-01-02',2,'onayli','2026-12-07 20:10:58'),(81,31,1,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(82,32,2,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(83,33,3,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(84,34,4,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(85,35,5,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(86,36,6,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(87,37,7,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(88,38,8,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(89,39,9,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(90,40,10,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(91,41,11,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(92,42,12,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(93,43,13,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(94,44,14,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(95,45,15,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(96,46,16,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(97,47,17,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(98,48,18,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(99,49,19,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(100,50,20,'2027-01-07','2027-01-09',2,'onayli','2026-12-07 20:10:58'),(101,1,1,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(102,2,2,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(103,3,3,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(104,4,4,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(105,5,5,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(106,6,6,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(107,7,7,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(108,8,8,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(109,9,9,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(110,10,10,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(111,11,11,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(112,12,12,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(113,13,13,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(114,14,14,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(115,15,15,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(116,16,16,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(117,17,17,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(118,18,18,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(119,19,19,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(120,20,20,'2027-01-14','2027-01-16',2,'onayli','2026-12-07 20:10:58'),(121,21,1,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(122,22,2,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(123,23,3,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(124,24,4,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(125,25,5,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(126,26,6,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(127,27,7,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(128,28,8,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(129,29,9,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(130,30,10,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(131,31,11,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(132,32,12,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(133,33,13,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(134,34,14,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(135,35,15,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(136,36,16,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(137,37,17,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(138,38,18,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(139,39,19,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(140,40,20,'2027-01-21','2027-01-23',2,'onayli','2026-12-07 20:10:58'),(141,41,1,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(142,42,2,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(143,43,3,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(144,44,4,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(145,45,5,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(146,46,6,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(147,47,7,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(148,48,8,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(149,49,9,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(150,50,10,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(151,1,11,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(152,2,12,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(153,3,13,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(154,4,14,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(155,5,15,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(156,6,16,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(157,7,17,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(158,8,18,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(159,9,19,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(160,10,20,'2027-01-28','2027-01-30',2,'onayli','2026-12-07 20:10:58'),(161,11,1,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(162,12,2,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(163,13,3,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(164,14,4,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(165,15,5,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(166,16,6,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(167,17,7,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(168,18,8,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(169,19,9,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(170,20,10,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(171,21,11,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(172,22,12,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(173,23,13,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(174,24,14,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(175,25,15,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(176,26,16,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(177,27,17,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(178,28,18,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(179,29,19,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(180,30,20,'2027-02-04','2027-02-06',2,'onayli','2026-12-07 20:10:58'),(181,31,1,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(182,32,2,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(183,33,3,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(184,34,4,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(185,35,5,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(186,36,6,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(187,37,7,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(188,38,8,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(189,39,9,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(190,40,10,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(191,41,11,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(192,42,12,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(193,43,13,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(194,44,14,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(195,45,15,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(196,46,16,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(197,47,17,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(198,48,18,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(199,49,19,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(200,50,20,'2027-02-11','2027-02-13',2,'onayli','2026-12-07 20:10:58'),(256,50,1,'2026-12-06','2026-12-08',2,'onayli','2026-12-07 22:43:26'),(258,48,3,'2027-02-20','2027-02-22',2,'iptal','2026-12-08 22:11:08'),(259,45,20,'2026-12-07','2026-12-09',2,'onayli','2026-12-08 22:46:28'),(260,41,4,'2026-12-07','2026-12-09',2,'onayli','2026-12-08 22:53:02'),(261,42,5,'2026-12-07','2026-12-09',2,'onayli','2026-12-08 22:53:16'),(262,46,8,'2026-12-07','2026-12-09',2,'onayli','2026-12-08 22:53:32'),(263,44,7,'2026-12-07','2026-12-09',2,'onayli','2026-12-08 22:54:42'),(264,43,6,'2026-12-07','2026-12-09',2,'onayli','2026-12-08 22:55:31');
/*!40000 ALTER TABLE `rezervasyon` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_rezervasyon_cakisma` BEFORE INSERT ON `rezervasyon` FOR EACH ROW BEGIN
    IF NEW.durum <> 'iptal' AND EXISTS (
        SELECT 1
        FROM rezervasyon r
        WHERE r.oda_id = NEW.oda_id
          AND r.durum <> 'iptal'
          AND NEW.giris_tarihi < r.cikis_tarihi
          AND NEW.cikis_tarihi > r.giris_tarihi
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu oda secilen tarihlerde zaten rezerve edilmis!';
    END IF;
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_rezervasyon_log_insert` AFTER INSERT ON `rezervasyon` FOR EACH ROW BEGIN
    INSERT INTO islemlog (
        tablo_adi,
        kayit_id,
        islem_turu,
        eski_deger,
        yeni_deger
    )
    VALUES (
        'rezervasyon',
        NEW.rezervasyon_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'misafir_id', NEW.misafir_id,
            'oda_id', NEW.oda_id,
            'giris_tarihi', NEW.giris_tarihi,
            'cikis_tarihi', NEW.cikis_tarihi,
            'kisi_sayisi', NEW.kisi_sayisi,
            'durum', NEW.durum
        )
    );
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_rezervasyon_cakisma_update` BEFORE UPDATE ON `rezervasyon` FOR EACH ROW BEGIN
    IF NEW.durum <> 'iptal' AND EXISTS (
        SELECT 1
        FROM rezervasyon r
        WHERE r.oda_id = NEW.oda_id
          AND r.durum <> 'iptal'
          AND r.rezervasyon_id <> OLD.rezervasyon_id
          AND NEW.giris_tarihi < r.cikis_tarihi
          AND NEW.cikis_tarihi > r.giris_tarihi
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu oda secilen tarihlerde zaten rezerve edilmis!';
    END IF;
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_rezervasyon_log_update` AFTER UPDATE ON `rezervasyon` FOR EACH ROW BEGIN
    INSERT INTO islemlog (
        tablo_adi,
        kayit_id,
        islem_turu,
        eski_deger,
        yeni_deger
    )
    VALUES (
        'rezervasyon',
        NEW.rezervasyon_id,
        'UPDATE',
        JSON_OBJECT(
            'misafir_id', OLD.misafir_id,
            'oda_id', OLD.oda_id,
            'giris_tarihi', OLD.giris_tarihi,
            'cikis_tarihi', OLD.cikis_tarihi,
            'kisi_sayisi', OLD.kisi_sayisi,
            'durum', OLD.durum
        ),
        JSON_OBJECT(
            'misafir_id', NEW.misafir_id,
            'oda_id', NEW.oda_id,
            'giris_tarihi', NEW.giris_tarihi,
            'cikis_tarihi', NEW.cikis_tarihi,
            'kisi_sayisi', NEW.kisi_sayisi,
            'durum', NEW.durum
        )
    );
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_rezervasyon_log_delete` AFTER DELETE ON `rezervasyon` FOR EACH ROW BEGIN
    INSERT INTO islemlog (
        tablo_adi,
        kayit_id,
        islem_turu,
        eski_deger,
        yeni_deger
    )
    VALUES (
        'rezervasyon',
        OLD.rezervasyon_id,
        'DELETE',
        JSON_OBJECT(
            'misafir_id', OLD.misafir_id,
            'oda_id', OLD.oda_id,
            'giris_tarihi', OLD.giris_tarihi,
            'cikis_tarihi', OLD.cikis_tarihi,
            'kisi_sayisi', OLD.kisi_sayisi,
            'durum', OLD.durum
        ),
        NULL
    );
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `sezonfiyati`
--

DROP TABLE IF EXISTS `sezonfiyati`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sezonfiyati` (
  `sezon_fiyati_id` int NOT NULL AUTO_INCREMENT,
  `oda_tipi_id` int NOT NULL,
  `baslangic_tarihi` date NOT NULL,
  `bitis_tarihi` date NOT NULL,
  `gecelik_fiyat` decimal(10,2) NOT NULL,
  PRIMARY KEY (`sezon_fiyati_id`),
  KEY `fk_sezon_oda_tipi` (`oda_tipi_id`),
  CONSTRAINT `fk_sezon_oda_tipi` FOREIGN KEY (`oda_tipi_id`) REFERENCES `odatipi` (`oda_tipi_id`),
  CONSTRAINT `chk_gecelik_fiyat` CHECK ((`gecelik_fiyat` >= 0)),
  CONSTRAINT `chk_sezon_tarih` CHECK ((`bitis_tarihi` > `baslangic_tarihi`))
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sezonfiyati`
--

LOCK TABLES `sezonfiyati` WRITE;
/*!40000 ALTER TABLE `sezonfiyati` DISABLE KEYS */;
INSERT INTO `sezonfiyati` VALUES (1,1,'2026-01-01','2026-03-31',1200.00),(2,1,'2026-04-01','2026-09-30',1800.00),(3,1,'2026-10-01','2026-12-31',1400.00),(4,2,'2026-01-01','2026-03-31',2000.00),(5,2,'2026-04-01','2026-09-30',3000.00),(6,2,'2026-10-01','2026-12-31',2300.00),(7,3,'2026-01-01','2026-03-31',3200.00),(8,3,'2026-04-01','2026-09-30',4500.00),(9,3,'2026-10-01','2026-12-31',3600.00),(10,1,'2027-01-01','2027-03-31',1200.00),(11,1,'2027-04-01','2027-09-30',1800.00),(12,1,'2027-10-01','2027-12-31',1400.00),(13,2,'2027-01-01','2027-03-31',2000.00),(14,2,'2027-04-01','2027-09-30',3000.00),(15,2,'2027-10-01','2027-12-31',2300.00),(16,3,'2027-01-01','2027-03-31',3200.00),(17,3,'2027-04-01','2027-09-30',4500.00),(18,3,'2027-10-01','2027-12-31',3600.00);
/*!40000 ALTER TABLE `sezonfiyati` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sezon_cakisma` BEFORE INSERT ON `sezonfiyati` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1 FROM sezonfiyati s
        WHERE s.oda_tipi_id = NEW.oda_tipi_id
          AND NEW.baslangic_tarihi <= s.bitis_tarihi
          AND NEW.bitis_tarihi >= s.baslangic_tarihi
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu oda tipi icin sezon tarihleri cakisiyor!';
    END IF;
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sezon_cakisma_update` BEFORE UPDATE ON `sezonfiyati` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1 FROM sezonfiyati s
        WHERE s.oda_tipi_id = NEW.oda_tipi_id
          AND s.sezon_fiyati_id <> OLD.sezon_fiyati_id
          AND NEW.baslangic_tarihi <= s.bitis_tarihi
          AND NEW.bitis_tarihi >= s.baslangic_tarihi
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu oda tipi icin sezon tarihleri cakisiyor!';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `temizlikkaydi`
--

DROP TABLE IF EXISTS `temizlikkaydi`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `temizlikkaydi` (
  `temizlik_id` int NOT NULL AUTO_INCREMENT,
  `oda_id` int NOT NULL,
  `personel_id` int NOT NULL,
  `tarih` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `durum` varchar(20) NOT NULL,
  PRIMARY KEY (`temizlik_id`),
  KEY `fk_temizlik_oda` (`oda_id`),
  KEY `fk_temizlik_personel` (`personel_id`),
  CONSTRAINT `fk_temizlik_oda` FOREIGN KEY (`oda_id`) REFERENCES `oda` (`oda_id`),
  CONSTRAINT `fk_temizlik_personel` FOREIGN KEY (`personel_id`) REFERENCES `personel` (`personel_id`),
  CONSTRAINT `chk_temizlik_durum` CHECK ((`durum` in (_utf8mb4'bekliyor',_utf8mb4'yapiliyor',_utf8mb4'tamamlandi')))
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `temizlikkaydi`
--

LOCK TABLES `temizlikkaydi` WRITE;
/*!40000 ALTER TABLE `temizlikkaydi` DISABLE KEYS */;
INSERT INTO `temizlikkaydi` VALUES (1,1,5,'2026-12-08 21:50:27','tamamlandi'),(2,20,5,'2026-12-08 22:50:19','tamamlandi'),(3,4,5,'2026-12-09 18:53:28','tamamlandi'),(4,5,6,'2026-12-09 18:53:28','tamamlandi'),(5,6,5,'2026-12-09 18:53:28','tamamlandi'),(6,7,8,'2026-12-09 18:53:28','tamamlandi'),(7,8,7,'2026-12-09 18:53:28','tamamlandi');
/*!40000 ALTER TABLE `temizlikkaydi` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_temizlik_tamamlandi` AFTER INSERT ON `temizlikkaydi` FOR EACH ROW BEGIN
    IF NEW.durum = 'tamamlandi' THEN
        UPDATE oda
        SET durum = 'bos'
        WHERE oda_id = NEW.oda_id
          AND durum = 'temizlikte';
    END IF;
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
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_temizlik_guncelleme` AFTER UPDATE ON `temizlikkaydi` FOR EACH ROW BEGIN
    IF NEW.durum = 'tamamlandi' THEN
        UPDATE oda
        SET durum = 'bos'
        WHERE oda_id = NEW.oda_id
          AND durum = 'temizlikte';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `vw_gunluk_giris_cikis`
--

DROP TABLE IF EXISTS `vw_gunluk_giris_cikis`;
/*!50001 DROP VIEW IF EXISTS `vw_gunluk_giris_cikis`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_gunluk_giris_cikis` AS SELECT 
 1 AS `rezervasyon_id`,
 1 AS `ad`,
 1 AS `soyad`,
 1 AS `oda_numarasi`,
 1 AS `giris_tarihi`,
 1 AS `cikis_tarihi`,
 1 AS `islem_turu`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_konaklama_detay`
--

DROP TABLE IF EXISTS `vw_konaklama_detay`;
/*!50001 DROP VIEW IF EXISTS `vw_konaklama_detay`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_konaklama_detay` AS SELECT 
 1 AS `konaklama_id`,
 1 AS `rezervasyon_id`,
 1 AS `misafir_adi`,
 1 AS `oda_numarasi`,
 1 AS `oda_tipi`,
 1 AS `gercek_giris`,
 1 AS `gercek_cikis`,
 1 AS `giris_personeli`,
 1 AS `cikis_personeli`,
 1 AS `odeme_tutari`,
 1 AS `odeme_turu`,
 1 AS `odeme_tarihi`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_oda_durum_temizlik`
--

DROP TABLE IF EXISTS `vw_oda_durum_temizlik`;
/*!50001 DROP VIEW IF EXISTS `vw_oda_durum_temizlik`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_oda_durum_temizlik` AS SELECT 
 1 AS `oda_id`,
 1 AS `oda_numarasi`,
 1 AS `tip_adi`,
 1 AS `oda_durumu`,
 1 AS `son_temizlik_tarihi`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_rezervasyon_detay`
--

DROP TABLE IF EXISTS `vw_rezervasyon_detay`;
/*!50001 DROP VIEW IF EXISTS `vw_rezervasyon_detay`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_rezervasyon_detay` AS SELECT 
 1 AS `rezervasyon_id`,
 1 AS `misafir_adi`,
 1 AS `telefon`,
 1 AS `eposta`,
 1 AS `oda_numarasi`,
 1 AS `oda_tipi`,
 1 AS `giris_tarihi`,
 1 AS `cikis_tarihi`,
 1 AS `kisi_sayisi`,
 1 AS `durum`,
 1 AS `olusturma_tarihi`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'otel_rezervasyon'
--

--
-- Dumping routines for database 'otel_rezervasyon'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_aylik_doluluk_gelir_raporu` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_aylik_doluluk_gelir_raporu`(
    IN p_yil INT,
    IN p_ay INT
)
BEGIN
    DECLARE v_baslangic DATE;
    DECLARE v_bitis DATE;
    DECLARE v_toplam_oda INT;
    DECLARE v_dolu_oda_gece INT DEFAULT 0;
    DECLARE v_toplam_gelir DECIMAL(12,2) DEFAULT 0;

    IF p_ay < 1 OR p_ay > 12 OR p_yil < 2000 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gecersiz yil veya ay!';
    END IF;

    SET v_baslangic = STR_TO_DATE(
        CONCAT(p_yil, '-', LPAD(p_ay, 2, '0'), '-01'),
        '%Y-%m-%d'
    );

    SET v_bitis = DATE_ADD(v_baslangic, INTERVAL 1 MONTH);

    SELECT COUNT(*)
    INTO v_toplam_oda
    FROM oda;

    SELECT COALESCE(SUM(
        DATEDIFF(
            LEAST(
                COALESCE(DATE(k.gercek_cikis), v_bitis),
                v_bitis
            ),
            GREATEST(DATE(k.gercek_giris), v_baslangic)
        )
    ), 0)
    INTO v_dolu_oda_gece
    FROM konaklama k
    WHERE k.gercek_giris < v_bitis
      AND COALESCE(DATE(k.gercek_cikis), v_bitis) > v_baslangic;

    SELECT COALESCE(SUM(o.tutar), 0)
    INTO v_toplam_gelir
    FROM odeme o
    WHERE o.odeme_tarihi >= v_baslangic
      AND o.odeme_tarihi < v_bitis;

    SELECT
        p_yil AS yil,
        p_ay AS ay,
        v_toplam_oda AS toplam_oda,
        v_dolu_oda_gece AS dolu_oda_gece,
        ROUND(
            (v_dolu_oda_gece /
            (v_toplam_oda * DAY(LAST_DAY(v_baslangic)))) * 100,
            2
        ) AS doluluk_orani,
        v_toplam_gelir AS toplam_gelir;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_bos_oda_ara` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_bos_oda_ara`(
    IN p_oda_tipi_id INT,
    IN p_giris_tarihi DATE,
    IN p_cikis_tarihi DATE,
    IN p_kisi_sayisi INT
)
BEGIN
    -- Girdi kontrolleri
    IF p_giris_tarihi IS NULL
       OR p_cikis_tarihi IS NULL
       OR p_giris_tarihi >= p_cikis_tarihi THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gecersiz tarih araligi!';
    END IF;

    IF p_kisi_sayisi IS NULL OR p_kisi_sayisi < 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kisi sayisi en az 1 olmalidir!';
    END IF;

    IF p_oda_tipi_id IS NULL OR NOT EXISTS (
        SELECT 1
        FROM odatipi
        WHERE oda_tipi_id = p_oda_tipi_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gecersiz oda tipi!';
    END IF;

    -- Uygun odalari listele
    SELECT
        o.oda_id,
        o.oda_numarasi,
        o.kat,
        ot.tip_adi,
        ot.kapasite,
        ot.temel_fiyat,
        o.durum
    FROM oda o
    INNER JOIN odatipi ot
        ON o.oda_tipi_id = ot.oda_tipi_id
    WHERE o.oda_tipi_id = p_oda_tipi_id
      AND ot.kapasite >= p_kisi_sayisi
      AND o.durum NOT IN ('bakimda', 'temizlikte')

      -- Rezervasyon tarihleri cakismamali
      AND NOT EXISTS (
          SELECT 1
          FROM rezervasyon r
          WHERE r.oda_id = o.oda_id
            AND r.durum <> 'iptal'
            AND p_giris_tarihi < r.cikis_tarihi
            AND p_cikis_tarihi > r.giris_tarihi
      )

      -- Henuz kapatilmamis konaklama bulunmamali
      AND NOT EXISTS (
          SELECT 1
          FROM konaklama k
          INNER JOIN rezervasyon r
              ON k.rezervasyon_id = r.rezervasyon_id
          WHERE r.oda_id = o.oda_id
            AND DATE(k.gercek_giris) < p_cikis_tarihi
            AND (
                k.gercek_cikis IS NULL
                OR DATE(k.gercek_cikis) > p_giris_tarihi
            )
      )
    ORDER BY o.oda_numarasi;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_konaklama_tutari_hesapla` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_konaklama_tutari_hesapla`(
    IN p_konaklama_id INT
)
BEGIN
    DECLARE v_oda_tipi_id INT;
    DECLARE v_gercek_giris DATETIME;
    DECLARE v_gercek_cikis DATETIME;

    DECLARE v_gece_sayisi INT;
    DECLARE v_fiyatlanan_gece INT DEFAULT 0;

    DECLARE v_oda_ucreti DECIMAL(10,2) DEFAULT 0;
    DECLARE v_hizmet_ucreti DECIMAL(10,2) DEFAULT 0;

    DECLARE v_kayit_sayisi INT DEFAULT 0;

    -- Konaklama kaydini kontrol et
    SELECT COUNT(*)
    INTO v_kayit_sayisi
    FROM konaklama
    WHERE konaklama_id = p_konaklama_id;

    IF v_kayit_sayisi = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Konaklama kaydi bulunamadi!';
    END IF;

    -- Konaklama bilgilerini al
    SELECT
        o.oda_tipi_id,
        k.gercek_giris,
        k.gercek_cikis
    INTO
        v_oda_tipi_id,
        v_gercek_giris,
        v_gercek_cikis
    FROM konaklama k
    INNER JOIN rezervasyon r
        ON k.rezervasyon_id = r.rezervasyon_id
    INNER JOIN oda o
        ON r.oda_id = o.oda_id
    WHERE k.konaklama_id = p_konaklama_id;

    -- Giris ve cikis kontrolu
    IF v_gercek_giris IS NULL OR v_gercek_cikis IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Konaklama henuz tamamlanmamis!';
    END IF;

    SET v_gece_sayisi =
        DATEDIFF(DATE(v_gercek_cikis), DATE(v_gercek_giris));

    IF v_gece_sayisi <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Konaklama suresi en az bir gece olmalidir!';
    END IF;

    -- Her geceye ait sezon fiyatini hesapla
    WITH RECURSIVE geceler AS (
        SELECT DATE(v_gercek_giris) AS gece_tarihi

        UNION ALL

        SELECT DATE_ADD(gece_tarihi, INTERVAL 1 DAY)
        FROM geceler
        WHERE DATE_ADD(gece_tarihi, INTERVAL 1 DAY)
              < DATE(v_gercek_cikis)
    )
    SELECT
        COUNT(sf.sezon_fiyati_id),
        COALESCE(SUM(sf.gecelik_fiyat), 0)
    INTO
        v_fiyatlanan_gece,
        v_oda_ucreti
    FROM geceler g
    LEFT JOIN sezonfiyati sf
        ON sf.oda_tipi_id = v_oda_tipi_id
       AND g.gece_tarihi BETWEEN
           sf.baslangic_tarihi AND sf.bitis_tarihi;

    -- Her gece icin sezon fiyati bulunmali
    IF v_fiyatlanan_gece <> v_gece_sayisi THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bazi geceler icin sezon fiyati bulunamadi!';
    END IF;

    -- Ek hizmetleri hesapla
    SELECT COALESCE(
        SUM(adet * uygulanan_birim_fiyat), 0
    )
    INTO v_hizmet_ucreti
    FROM konaklamahizmeti
    WHERE konaklama_id = p_konaklama_id;

    -- Sonuclari goster
    SELECT
        p_konaklama_id AS konaklama_id,
        v_gece_sayisi AS gece_sayisi,
        v_oda_ucreti AS konaklama_ucreti,
        v_hizmet_ucreti AS ek_hizmet_ucreti,
        v_oda_ucreti + v_hizmet_ucreti AS toplam_tutar;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_misafir_cikis` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_misafir_cikis`(
    IN p_konaklama_id INT,
    IN p_personel_id INT,
    IN p_odeme_turu VARCHAR(20)
)
BEGIN
    DECLARE v_rezervasyon_id INT;
    DECLARE v_oda_tipi_id INT;
    DECLARE v_gercek_giris DATETIME;
    DECLARE v_gercek_cikis DATETIME;
    DECLARE v_oda_ucreti DECIMAL(10,2) DEFAULT 0;
    DECLARE v_hizmet_ucreti DECIMAL(10,2) DEFAULT 0;
    DECLARE v_toplam_tutar DECIMAL(10,2) DEFAULT 0;
    DECLARE v_fiyatli_gece_sayisi INT DEFAULT 0;
    DECLARE v_gece_sayisi INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM konaklama WHERE konaklama_id = p_konaklama_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Konaklama kaydi bulunamadi!';
    END IF;

    IF EXISTS (
        SELECT 1 FROM konaklama
        WHERE konaklama_id = p_konaklama_id AND gercek_cikis IS NOT NULL
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu konaklamanin cikisi zaten yapilmis!';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM personel WHERE personel_id = p_personel_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Personel bulunamadi!';
    END IF;

    IF p_odeme_turu IS NULL OR TRIM(p_odeme_turu) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Odeme turu belirtilmelidir!';
    END IF;

    SELECT k.rezervasyon_id, k.gercek_giris, NOW(), o.oda_tipi_id
    INTO v_rezervasyon_id, v_gercek_giris, v_gercek_cikis, v_oda_tipi_id
    FROM konaklama k
    INNER JOIN rezervasyon r ON k.rezervasyon_id = r.rezervasyon_id
    INNER JOIN oda o ON r.oda_id = o.oda_id
    WHERE k.konaklama_id = p_konaklama_id;

    IF DATE(v_gercek_cikis) <= DATE(v_gercek_giris) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gecersiz konaklama tarihleri!';
    END IF;

    SET v_gece_sayisi = DATEDIFF(DATE(v_gercek_cikis), DATE(v_gercek_giris));

    WITH RECURSIVE geceler AS (
        SELECT DATE(v_gercek_giris) AS gece_tarihi
        UNION ALL
        SELECT DATE_ADD(gece_tarihi, INTERVAL 1 DAY)
        FROM geceler
        WHERE gece_tarihi < DATE(v_gercek_cikis) - INTERVAL 1 DAY
    )
    SELECT COALESCE(SUM(sf.gecelik_fiyat), 0), COUNT(sf.sezon_fiyati_id)
    INTO v_oda_ucreti, v_fiyatli_gece_sayisi
    FROM geceler g
    LEFT JOIN sezonfiyati sf
        ON g.gece_tarihi BETWEEN sf.baslangic_tarihi AND sf.bitis_tarihi
       AND sf.oda_tipi_id = v_oda_tipi_id;

    IF v_fiyatli_gece_sayisi <> v_gece_sayisi THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bazi konaklama geceleri icin sezon fiyati bulunamadi!';
    END IF;

    SELECT COALESCE(SUM(adet * uygulanan_birim_fiyat), 0)
    INTO v_hizmet_ucreti
    FROM konaklamahizmeti
    WHERE konaklama_id = p_konaklama_id;

    SET v_toplam_tutar = v_oda_ucreti + v_hizmet_ucreti;

    -- Adim 1: konaklamayi kapat (TRIGGER odayi 'temizlikte' yapar)
    UPDATE konaklama
    SET gercek_cikis = v_gercek_cikis,
        cikis_personel_id = p_personel_id
    WHERE konaklama_id = p_konaklama_id;

    -- Adim 2 (YENI): rezervasyonu 'tamamlandi' yap
    UPDATE rezervasyon
    SET durum = 'tamamlandi'
    WHERE rezervasyon_id = v_rezervasyon_id;

    -- Adim 3: odemeyi kaydet (gecersiz odeme turu burada hata verir -> hepsi geri alinir)
    INSERT INTO odeme (konaklama_id, tutar, odeme_turu)
    VALUES (p_konaklama_id, v_toplam_tutar, p_odeme_turu);

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_misafir_giris` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_misafir_giris`(
    IN p_rezervasyon_id INT,
    IN p_personel_id INT
)
BEGIN
    DECLARE v_giris DATE;
    DECLARE v_cikis DATE;
    DECLARE v_oda_durum VARCHAR(20);

    IF NOT EXISTS (
        SELECT 1 FROM rezervasyon
        WHERE rezervasyon_id = p_rezervasyon_id AND durum = 'onayli'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Onayli rezervasyon bulunamadi!';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM personel WHERE personel_id = p_personel_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Personel bulunamadi!';
    END IF;

    IF EXISTS (SELECT 1 FROM konaklama WHERE rezervasyon_id = p_rezervasyon_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu rezervasyon icin giris zaten yapilmis!';
    END IF;

    SELECT r.giris_tarihi, r.cikis_tarihi, o.durum
    INTO v_giris, v_cikis, v_oda_durum
    FROM rezervasyon r
    INNER JOIN oda o ON o.oda_id = r.oda_id
    WHERE r.rezervasyon_id = p_rezervasyon_id;

    -- YENI: rezervasyon tarihi gelmeden check-in yapilamaz
    IF CURDATE() < v_giris THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Check-in tarihi henuz gelmedi!';
    END IF;

    -- YENI: rezervasyon suresi bitmisse check-in yapilamaz
    IF CURDATE() >= v_cikis THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Rezervasyon suresi dolmus, check-in yapilamaz!';
    END IF;

    -- YENI: oda hazir degilse (dolu / temizlikte / bakimda) check-in yapilamaz
    IF v_oda_durum <> 'bos' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Oda su an hazir degil (dolu, temizlikte veya bakimda)!';
    END IF;

    INSERT INTO konaklama (rezervasyon_id, gercek_giris, giris_personel_id)
    VALUES (p_rezervasyon_id, CURRENT_TIMESTAMP, p_personel_id);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_rezervasyon_olustur` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_rezervasyon_olustur`(
    IN p_misafir_id INT,
    IN p_oda_id INT,
    IN p_giris_tarihi DATE,
    IN p_cikis_tarihi DATE,
    IN p_kisi_sayisi INT
)
BEGIN
    DECLARE v_kapasite INT;

    IF p_giris_tarihi >= p_cikis_tarihi THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Giris tarihi cikis tarihinden once olmalidir!';
    END IF;

    IF p_kisi_sayisi < 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kisi sayisi en az 1 olmalidir!';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM misafir
        WHERE misafir_id = p_misafir_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Misafir bulunamadi!';
    END IF;

    SELECT ot.kapasite
    INTO v_kapasite
    FROM oda o
    INNER JOIN odatipi ot
        ON o.oda_tipi_id = ot.oda_tipi_id
    WHERE o.oda_id = p_oda_id;

    IF v_kapasite IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Oda bulunamadi!';
    END IF;

    IF p_kisi_sayisi > v_kapasite THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Kisi sayisi oda kapasitesini asiyor!';
    END IF;

    INSERT INTO rezervasyon (
        misafir_id,
        oda_id,
        giris_tarihi,
        cikis_tarihi,
        kisi_sayisi,
        durum
    )
    VALUES (
        p_misafir_id,
        p_oda_id,
        p_giris_tarihi,
        p_cikis_tarihi,
        p_kisi_sayisi,
        'onayli'
    );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `vw_gunluk_giris_cikis`
--

/*!50001 DROP VIEW IF EXISTS `vw_gunluk_giris_cikis`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_gunluk_giris_cikis` AS select `r`.`rezervasyon_id` AS `rezervasyon_id`,`m`.`ad` AS `ad`,`m`.`soyad` AS `soyad`,`o`.`oda_numarasi` AS `oda_numarasi`,`r`.`giris_tarihi` AS `giris_tarihi`,`r`.`cikis_tarihi` AS `cikis_tarihi`,(case when (`r`.`giris_tarihi` = curdate()) then 'Giris' when (`r`.`cikis_tarihi` = curdate()) then 'Cikis' end) AS `islem_turu` from ((`rezervasyon` `r` join `misafir` `m` on((`r`.`misafir_id` = `m`.`misafir_id`))) join `oda` `o` on((`r`.`oda_id` = `o`.`oda_id`))) where ((`r`.`durum` <> 'iptal') and ((`r`.`giris_tarihi` = curdate()) or (`r`.`cikis_tarihi` = curdate()))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_konaklama_detay`
--

/*!50001 DROP VIEW IF EXISTS `vw_konaklama_detay`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_konaklama_detay` AS select `k`.`konaklama_id` AS `konaklama_id`,`r`.`rezervasyon_id` AS `rezervasyon_id`,concat(`m`.`ad`,' ',`m`.`soyad`) AS `misafir_adi`,`o`.`oda_numarasi` AS `oda_numarasi`,`ot`.`tip_adi` AS `oda_tipi`,`k`.`gercek_giris` AS `gercek_giris`,`k`.`gercek_cikis` AS `gercek_cikis`,concat(`pg`.`ad`,' ',`pg`.`soyad`) AS `giris_personeli`,concat(`pc`.`ad`,' ',`pc`.`soyad`) AS `cikis_personeli`,`od`.`tutar` AS `odeme_tutari`,`od`.`odeme_turu` AS `odeme_turu`,`od`.`odeme_tarihi` AS `odeme_tarihi` from (((((((`konaklama` `k` join `rezervasyon` `r` on((`k`.`rezervasyon_id` = `r`.`rezervasyon_id`))) join `misafir` `m` on((`r`.`misafir_id` = `m`.`misafir_id`))) join `oda` `o` on((`r`.`oda_id` = `o`.`oda_id`))) join `odatipi` `ot` on((`o`.`oda_tipi_id` = `ot`.`oda_tipi_id`))) join `personel` `pg` on((`k`.`giris_personel_id` = `pg`.`personel_id`))) left join `personel` `pc` on((`k`.`cikis_personel_id` = `pc`.`personel_id`))) left join `odeme` `od` on((`k`.`konaklama_id` = `od`.`konaklama_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_oda_durum_temizlik`
--

/*!50001 DROP VIEW IF EXISTS `vw_oda_durum_temizlik`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_oda_durum_temizlik` AS select `o`.`oda_id` AS `oda_id`,`o`.`oda_numarasi` AS `oda_numarasi`,`ot`.`tip_adi` AS `tip_adi`,`o`.`durum` AS `oda_durumu`,max(`t`.`tarih`) AS `son_temizlik_tarihi` from ((`oda` `o` join `odatipi` `ot` on((`o`.`oda_tipi_id` = `ot`.`oda_tipi_id`))) left join `temizlikkaydi` `t` on((`o`.`oda_id` = `t`.`oda_id`))) group by `o`.`oda_id`,`o`.`oda_numarasi`,`ot`.`tip_adi`,`o`.`durum` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_rezervasyon_detay`
--

/*!50001 DROP VIEW IF EXISTS `vw_rezervasyon_detay`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_rezervasyon_detay` AS select `r`.`rezervasyon_id` AS `rezervasyon_id`,concat(`m`.`ad`,' ',`m`.`soyad`) AS `misafir_adi`,`m`.`telefon` AS `telefon`,`m`.`eposta` AS `eposta`,`o`.`oda_numarasi` AS `oda_numarasi`,`ot`.`tip_adi` AS `oda_tipi`,`r`.`giris_tarihi` AS `giris_tarihi`,`r`.`cikis_tarihi` AS `cikis_tarihi`,`r`.`kisi_sayisi` AS `kisi_sayisi`,`r`.`durum` AS `durum`,`r`.`olusturma_tarihi` AS `olusturma_tarihi` from (((`rezervasyon` `r` join `misafir` `m` on((`r`.`misafir_id` = `m`.`misafir_id`))) join `oda` `o` on((`r`.`oda_id` = `o`.`oda_id`))) join `odatipi` `ot` on((`o`.`oda_tipi_id` = `ot`.`oda_tipi_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-16 16:31:02
