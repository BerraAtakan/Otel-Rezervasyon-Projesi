/*
TRANSACTION - CHECK-OUT ISLEMI
Check-out islemi tek bir transaction icerisinde gerceklestirilir:
1. konaklama tablosundaki kayit kapatilir.
2. rezervasyon tablosundaki durum 'tamamlandi' olarak guncellenir.
3. odeme tablosuna odeme kaydi eklenir.
4. konaklama tablosundaki guncelleme sonucunda calisan
   trg_konaklama_cikis trigger'i ilgili odanin durumunu
   'temizlikte' olarak degistirir.
5. Tum islemler basarili olursa COMMIT ile degisiklikler kaydedilir.
6. Herhangi bir SQL hatasinda ROLLBACK ile transaction kapsamindaki
   degisiklikler geri alinir.

Boylece konaklamanin kapatilmasi, odemenin kaydedilmesi, oda durumunun
guncellenmesi ve hata durumunda islemlerin geri alinmasi saglanir.
*/

-- CHECK-OUT TRANSACTION

-- Herhangi bir SQL hatasinda islemleri geri alir.
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
    ROLLBACK;
    RESIGNAL;
END;

-- Transaction baslatilir.
START TRANSACTION;

-- Konaklama kaydi kapatilir.
-- Bu guncelleme trg_konaklama_cikis trigger'ini calistirir.
UPDATE konaklama
SET gercek_cikis = v_gercek_cikis,
    cikis_personel_id = p_personel_id
WHERE konaklama_id = p_konaklama_id;

-- Rezervasyon durumu tamamlandi olarak guncellenir.
UPDATE rezervasyon
SET durum = 'tamamlandi'
WHERE rezervasyon_id = v_rezervasyon_id;

-- Odeme kaydi olusturulur.
INSERT INTO odeme (konaklama_id, tutar, odeme_turu)
VALUES (p_konaklama_id, v_toplam_tutar, p_odeme_turu);

-- Tum islemler basariliysa degisiklikler kaydedilir.
COMMIT;