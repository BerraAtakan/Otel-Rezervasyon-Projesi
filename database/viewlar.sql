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

-- Dump completed on 2026-12-11 23:51:14
