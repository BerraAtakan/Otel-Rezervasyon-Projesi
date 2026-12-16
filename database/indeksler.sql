
USE otel_rezervasyon;

-- =====================================================
-- OTEL REZERVASYON VE KONAKLAMA YONETIM SISTEMI
-- INDEKSLEME VE PERFORMANS TESTLERI
-- =====================================================

-- 1. INDEKS TANIMLARI
-- Bu indeksler veritabaninda zaten mevcuttur.
-- Tekrar olusturulmamasi icin CREATE INDEX komutlari
-- yorum satirinda birakilmistir.

-- CREATE INDEX idx_misafir_eposta
-- ON misafir(eposta);

-- CREATE INDEX idx_rezervasyon_oda_tarih
-- ON rezervasyon(oda_id, giris_tarihi, cikis_tarihi);

-- oda_numarasi UNIQUE indeks olarak tanimlidir:
-- UNIQUE KEY oda_numarasi (oda_numarasi)


-- =====================================================
-- 2. INDEKS KONTROLU
-- =====================================================

SHOW INDEX FROM misafir;
SHOW INDEX FROM rezervasyon;
SHOW INDEX FROM oda;


-- =====================================================
-- 3. MISAFIR E-POSTA INDEKSI PERFORMANS TESTI
-- =====================================================

-- Indekssiz sorgu
EXPLAIN ANALYZE
SELECT *
FROM misafir IGNORE INDEX (idx_misafir_eposta)
WHERE eposta = 'ahmet.yilmaz@example.com';

-- Indeksli sorgu
EXPLAIN ANALYZE
SELECT *
FROM misafir FORCE INDEX (idx_misafir_eposta)
WHERE eposta = 'ahmet.yilmaz@example.com';


-- =====================================================
-- 4. REZERVASYON ODA VE TARIH INDEKSI TESTI
-- =====================================================

-- Indekssiz sorgu
EXPLAIN ANALYZE
SELECT *
FROM rezervasyon
IGNORE INDEX (idx_rezervasyon_oda_tarih)
WHERE oda_id = 1
AND giris_tarihi = '2026-12-10'
AND cikis_tarihi = '2026-12-12';

-- Indeksli sorgu
EXPLAIN ANALYZE
SELECT *
FROM rezervasyon
FORCE INDEX (idx_rezervasyon_oda_tarih)
WHERE oda_id = 1
AND giris_tarihi = '2026-12-10'
AND cikis_tarihi = '2026-12-12';


-- =====================================================
-- 5. ODA NUMARASI INDEKSI PERFORMANS TESTI
-- =====================================================

-- Indekssiz sorgu
EXPLAIN ANALYZE
SELECT *
FROM oda IGNORE INDEX (oda_numarasi)
WHERE oda_numarasi = '101';

-- Indeksli sorgu
EXPLAIN ANALYZE
SELECT *
FROM oda FORCE INDEX (oda_numarasi)
WHERE oda_numarasi = '101';


-- =====================================================
-- 6. PERFORMANS TEST SONUCLARI
-- EXPLAIN ANALYZE ILE ELDE EDILEN GERCEK OLCUMLER
-- =====================================================

-- REZERVASYON:
-- Indekssiz: 0.271 ms
-- Indeksli:  0.209 ms
-- Indekssiz: Table scan
-- Indeksli:  Index lookup

-- MISAFIR:
-- Indekssiz: 0.115 ms (tekrar olcumu)
-- Indeksli:  0.0728 ms (tekrar olcumu)
-- Indekssiz: Table scan
-- Indeksli:  Index lookup

-- ODA:
-- Indekssiz: 0.0875 ms
-- Indeksli:  0.0003 ms
-- Indekssiz: Table scan
-- Indeksli: Unique index / const
--
-- Not: Ilk misafir indeks testinde 7.06 ms olculmustur.
-- Tekrarlanan testte 0.0728 ms elde edilmistir.
-- Olcumler sorgu onbellegi ve sistem yukunden etkilenebilir.


-- =====================================================
-- 7. DEGERLENDIRME
-- =====================================================

-- Indeksler, sik sorgulanan sutunlarda veri erisimini
-- hizlandirmak amaciyla kullanilmistir.
--
-- Misafir tablosunda e-posta aramalari,
-- rezervasyon tablosunda oda ve tarih aramalari,
-- oda tablosunda oda numarasi aramalari icin
-- indekslerden yararlanilmistir.
--
-- EXPLAIN ANALYZE sonuclarinda indeksli sorgularin
-- Table scan yerine Index lookup veya unique index
-- erisiminden yararlandigi gorulmustur.

