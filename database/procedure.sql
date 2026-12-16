
USE otel_rezervasyon;

DELIMITER $$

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

END$$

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
END$$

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
        WHERE rezervasyon_id = p_rezervasyon_id
          AND durum = 'onayli'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Onayli rezervasyon bulunamadi!';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM personel
        WHERE personel_id = p_personel_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Personel bulunamadi!';
    END IF;

    IF EXISTS (
        SELECT 1 FROM konaklama
        WHERE rezervasyon_id = p_rezervasyon_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu rezervasyon icin giris zaten yapilmis!';
    END IF;

    SELECT r.giris_tarihi, r.cikis_tarihi, o.durum
    INTO v_giris, v_cikis, v_oda_durum
    FROM rezervasyon r
    INNER JOIN oda o ON o.oda_id = r.oda_id
    WHERE r.rezervasyon_id = p_rezervasyon_id;

    -- Rezervasyon tarihi gelmeden check-in yapilamaz
    IF CURDATE() < v_giris THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Check-in tarihi henuz gelmedi!';
    END IF;

    -- Rezervasyon suresi bitmisse check-in yapilamaz
    IF CURDATE() >= v_cikis THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Rezervasyon suresi dolmus, check-in yapilamaz!';
    END IF;

    -- Oda hazir degilse check-in yapilamaz
    IF v_oda_durum <> 'bos' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Oda su an hazir degil (dolu, temizlikte veya bakimda)!';
    END IF;

    INSERT INTO konaklama (
        rezervasyon_id,
        gercek_giris,
        giris_personel_id
    )
    VALUES (
        p_rezervasyon_id,
        CURRENT_TIMESTAMP,
        p_personel_id
    );
END$$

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

    IF NOT EXISTS (
        SELECT 1 FROM konaklama
        WHERE konaklama_id = p_konaklama_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Konaklama kaydi bulunamadi!';
    END IF;

    IF EXISTS (
        SELECT 1 FROM konaklama
        WHERE konaklama_id = p_konaklama_id
          AND gercek_cikis IS NOT NULL
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu konaklamanin cikisi zaten yapilmis!';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM personel
        WHERE personel_id = p_personel_id
    ) THEN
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
    INNER JOIN rezervasyon r
        ON k.rezervasyon_id = r.rezervasyon_id
    INNER JOIN oda o
        ON r.oda_id = o.oda_id
    WHERE k.konaklama_id = p_konaklama_id;

    IF DATE(v_gercek_cikis) <= DATE(v_gercek_giris) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gecersiz konaklama tarihleri!';
    END IF;

    SET v_gece_sayisi =
        DATEDIFF(DATE(v_gercek_cikis), DATE(v_gercek_giris));

    WITH RECURSIVE geceler AS (
        SELECT DATE(v_gercek_giris) AS gece_tarihi
        UNION ALL
        SELECT DATE_ADD(gece_tarihi, INTERVAL 1 DAY)
        FROM geceler
        WHERE gece_tarihi < DATE(v_gercek_cikis) - INTERVAL 1 DAY
    )
    SELECT
        COALESCE(SUM(sf.gecelik_fiyat), 0),
        COUNT(sf.sezon_fiyati_id)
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

    -- Adim 1: konaklamayi kapat
    UPDATE konaklama
    SET gercek_cikis = v_gercek_cikis,
        cikis_personel_id = p_personel_id
    WHERE konaklama_id = p_konaklama_id;

    -- Adim 2: rezervasyonu tamamlandi yap
    UPDATE rezervasyon
    SET durum = 'tamamlandi'
    WHERE rezervasyon_id = v_rezervasyon_id;

    -- Adim 3: odemeyi kaydet
    INSERT INTO odeme (konaklama_id, tutar, odeme_turu)
    VALUES (p_konaklama_id, v_toplam_tutar, p_odeme_turu);

    COMMIT;
END$$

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

END$$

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

END$$



DELIMITER ;
