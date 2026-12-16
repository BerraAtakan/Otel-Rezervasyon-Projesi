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
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-10 19:32:07
