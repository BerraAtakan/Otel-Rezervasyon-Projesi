USE otel_rezervasyon;

DELIMITER $$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_konaklama_giris`
AFTER INSERT ON `konaklama`
FOR EACH ROW
BEGIN
    UPDATE oda
    SET durum = 'dolu'
    WHERE oda_id = (
        SELECT oda_id
        FROM rezervasyon
        WHERE rezervasyon_id = NEW.rezervasyon_id
    );
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_konaklama_cikis`
AFTER UPDATE ON `konaklama`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_odeme_log_insert`
AFTER INSERT ON `odeme`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_odeme_log_update`
AFTER UPDATE ON `odeme`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_odeme_log_delete`
AFTER DELETE ON `odeme`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_rezervasyon_cakisma`
BEFORE INSERT ON `rezervasyon`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_rezervasyon_log_insert`
AFTER INSERT ON `rezervasyon`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_rezervasyon_cakisma_update`
BEFORE UPDATE ON `rezervasyon`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_rezervasyon_log_update`
AFTER UPDATE ON `rezervasyon`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_rezervasyon_log_delete`
AFTER DELETE ON `rezervasyon`
FOR EACH ROW
BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_temizlik_tamamlandi`
AFTER INSERT ON `temizlikkaydi`
FOR EACH ROW
BEGIN
    IF NEW.durum = 'tamamlandi' THEN
        UPDATE oda
        SET durum = 'bos'
        WHERE oda_id = NEW.oda_id
          AND durum = 'temizlikte';
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_temizlik_guncelleme`
AFTER UPDATE ON `temizlikkaydi`
FOR EACH ROW
BEGIN
    IF NEW.durum = 'tamamlandi' THEN
        UPDATE oda
        SET durum = 'bos'
        WHERE oda_id = NEW.oda_id
          AND durum = 'temizlikte';
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_sezon_cakisma`
BEFORE INSERT ON `sezonfiyati`
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM sezonfiyati s
        WHERE s.oda_tipi_id = NEW.oda_tipi_id
          AND NEW.baslangic_tarihi <= s.bitis_tarihi
          AND NEW.bitis_tarihi >= s.baslangic_tarihi
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu oda tipi icin sezon tarihleri cakisiyor!';
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` TRIGGER `trg_sezon_cakisma_update`
BEFORE UPDATE ON `sezonfiyati`
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM sezonfiyati s
        WHERE s.oda_tipi_id = NEW.oda_tipi_id
          AND s.sezon_fiyati_id <> OLD.sezon_fiyati_id
          AND NEW.baslangic_tarihi <= s.bitis_tarihi
          AND NEW.bitis_tarihi >= s.baslangic_tarihi
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bu oda tipi icin sezon tarihleri cakisiyor!';
    END IF;
END$$

DELIMITER ;
