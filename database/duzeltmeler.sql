-- =====================================================================
-- DUZELTMELER (otel_rezervasyon.sql dosyasindan SONRA calistirilir)
--
-- Orijinal betik degistirilmedi; bu dosya sadece asagidaki is kurallarini ekler.
-- Birden fazla kez calistirilabilir (DROP IF EXISTS kullanilir).
--
--  1) sp_misafir_giris : Check-in sadece rezervasyon tarihleri icinde ve oda 'bos' ise yapilabilir
--  2) sp_misafir_cikis : Check-out'ta rezervasyon durumu 'tamamlandi' olur (ayni TRANSACTION icinde)
--  3) trg_sezon_cakisma* : Ayni oda tipi icin sezon tarihleri cakisamaz
--
-- Calistirma:  mysql -u root -p otel_rezervasyon < database/duzeltmeler.sql
-- Workbench :  File > Open SQL Script > bu dosya > simsek (Execute) simgesi
-- =====================================================================

USE otel_rezervasyon;

-- ---------------------------------------------------------------------
-- 1) CHECK-IN: tarih ve oda durumu kontrolu
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_misafir_giris;

DELIMITER ;;
CREATE PROCEDURE sp_misafir_giris(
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

-- ---------------------------------------------------------------------
-- 2) CHECK-OUT: rezervasyon durumu 'tamamlandi' olur (ayni TRANSACTION)
--    Adimlar: konaklama kapat -> rezervasyonu tamamla -> odeme kaydet
--    (oda durumunu trg_konaklama_cikis TRIGGER'i 'temizlikte' yapar)
--    Herhangi bir adim hata verirse hepsi ROLLBACK ile geri alinir.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_misafir_cikis;

DELIMITER ;;
CREATE PROCEDURE sp_misafir_cikis(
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

-- ---------------------------------------------------------------------
-- 3) SEZON FIYATI: ayni oda tipi icin tarih araliklari cakisamaz
--    (cakisirsa sp_*_tutar prosedurleri bir geceyi iki kez sayardi)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_sezon_cakisma;
DROP TRIGGER IF EXISTS trg_sezon_cakisma_update;

DELIMITER ;;
CREATE TRIGGER trg_sezon_cakisma
BEFORE INSERT ON sezonfiyati
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM sezonfiyati s
        WHERE s.oda_tipi_id = NEW.oda_tipi_id
          AND NEW.baslangic_tarihi <= s.bitis_tarihi
          AND NEW.bitis_tarihi >= s.baslangic_tarihi
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu oda tipi icin sezon tarihleri cakisiyor!';
    END IF;
END ;;

CREATE TRIGGER trg_sezon_cakisma_update
BEFORE UPDATE ON sezonfiyati
FOR EACH ROW
BEGIN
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
END ;;
DELIMITER ;
