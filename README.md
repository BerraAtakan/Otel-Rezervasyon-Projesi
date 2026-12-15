# Otel Rezervasyon ve Konaklama Yönetim Sistemi — Backend

Veritabanı Yönetim Sistemleri dersi projesi. Flask (Python) + MySQL ile geliştirilmiş REST API.

- **Backend:** Flask, katmanlı mimari (Entity → Repository → Service → Controller)
- **Veritabanı:** MySQL 8 (tablolar, TRIGGER, STORED PROCEDURE, VIEW, TRANSACTION → `database/otel_rezervasyon.sql`)
- **Kimlik doğrulama:** JWT + rol bazlı yetkilendirme (`misafir`, `resepsiyon`, `yonetici`)
- **Dokümantasyon:** Swagger UI (`/apidocs/`) ve Postman koleksiyonu (`postman/`)

## Klasör yapısı

```
otel-backend/
├── app/
│   ├── entities/        # Entity: tabloları temsil eden sınıflar
│   ├── repositories/    # Repository: tüm SQL, saklı prosedür ve view çağrıları
│   ├── services/        # Service: iş kuralları ve doğrulama
│   ├── controllers/     # Controller: REST uç noktaları (Blueprint) + Swagger açıklamaları
│   ├── db.py            # Veritabanı bağlantısı (istek başına tek bağlantı)
│   ├── security.py      # JWT rol kontrolü (@roles_required)
│   └── errors.py        # Ortak hata yönetimi (TRIGGER/PROCEDURE hataları dahil)
├── database/            # otel_rezervasyon.sql (ana betik) + duzeltmeler.sql (ek iş kuralları)
├── postman/             # Postman koleksiyonu
├── docs/                # Kurulum, mimari ve sunum rehberi (Türkçe)
├── tests/               # Otomatik testler (pytest)
├── tools/               # Postman koleksiyonu üreten betik
├── set_passwords.py     # Test kullanıcılarına gerçek şifre atar
└── run.py               # Uygulamayı başlatır
```

## Kurulum (Windows)

**1. Veritabanını kurun** (iki SQL dosyası, bu sırayla)

MySQL Workbench ile: *Server → Data Import → Import from Self-Contained File* → `database/otel_rezervasyon.sql`.
Ardından *File → Open SQL Script* → `database/duzeltmeler.sql` → ⚡ (Execute).
(Komut satırı: `mysql -u root -p < database/otel_rezervasyon.sql` ve
`mysql -u root -p otel_rezervasyon < database/duzeltmeler.sql`.)

`duzeltmeler.sql` orijinal betiği değiştirmez; üç iş kuralı ekler: check-in tarih/oda kontrolü,
check-out'ta rezervasyonun `tamamlandi` olması (aynı TRANSACTION içinde) ve sezon tarihlerinin çakışmaması.
Birden fazla kez çalıştırılabilir. Çalıştırılıp çalıştırılmadığı `GET /api/health` cevabındaki
`sql_duzeltmeleri` alanından görülür.

**2. Python ortamını hazırlayın**

```bat
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

**3. Ayar dosyasını oluşturun**

`.env.example` dosyasını `.env` adıyla kopyalayın ve MySQL şifrenizi yazın:

```
DB_PASSWORD=mysql_sifreniz
JWT_SECRET_KEY=<python -c "import secrets; print(secrets.token_hex(32))" çıktısı>
```

`JWT_SECRET_KEY` boş bırakılırsa her başlatmada geçici rastgele bir anahtar üretilir (kodda sabit
anahtar yoktur); kalıcı olması için yukarıdaki komutla üretilen değeri yazın.

**4. Test kullanıcılarına şifre atayın** (SQL dosyasındaki şifreler sahte `TEST_HASH_xxx` değerleridir)

```bat
python set_passwords.py
```

**5. Uygulamayı başlatın**

```bat
python run.py
```

- API: http://localhost:5000
- Swagger arayüzü: http://localhost:5000/apidocs/
- Sağlık kontrolü: http://localhost:5000/api/health

### Test kullanıcıları (şifre: `Otel1234!`)

| Kullanıcı adı | Rol | Not |
|---|---|---|
| `ahmet.yilmaz`, `mehmet.demir`, `ayse.kaya`, `fatma.celik`, `mustafa.sahin` | misafir | |
| `resepsiyon1`, `resepsiyon2` | resepsiyon | |
| `yonetici` | yonetici | |

### Swagger'da giriş yapma

1. `POST /api/auth/login` ile giriş yapın, cevaptaki `access_token` değerini kopyalayın.
2. Sağ üstteki **Authorize** butonuna `Bearer <token>` yazın (başında `Bearer` kelimesi olmalı).

### Postman

`postman/Otel_API.postman_collection.json` dosyasını Postman'e **Import** edin.

- İlk klasördeki (`0 - Giris`) üç giriş isteği her rol için ayrı token kaydeder
  (`token_misafir`, `token_resepsiyon`, `token_yonetici`); diğer klasörler doğru token'ı otomatik kullanır.
- POST ile oluşturulan kayıtların id'leri değişkenlere yazılır, PUT/DELETE bunları kullanır
  (oluşturulmadıysa 999999 kullanılır: 404 döner, gerçek veri silinmez).
- Koleksiyon **bastan sona (Runner)** çalıştırılabilir: 58 isteğin tamamı 2xx döner, her istekte "5xx olmamalı" testi vardır.
- Tam çalıştırma için veritabanı temiz olmalıdır (iki SQL dosyasını yeniden içe aktarıp `python set_passwords.py`
  çalıştırın); aynı gün ikinci çalıştırmada kayıt/rezervasyon çakışmaları (409) doğaldır.
- Uç noktalar değişirse `python tools/generate_postman.py` ile koleksiyon yeniden üretilir.

## Roller ve yetkiler

| Alan | misafir | resepsiyon | yonetici |
|---|:-:|:-:|:-:|
| Kayıt / giriş, katalog (oda tipleri, fiyatlar, hizmetler) | ✔ | ✔ | ✔ |
| Boş oda arama, rezervasyon yapma / iptal | ✔ (kendi adına) | ✔ | ✔ |
| Rezervasyonlarım, geçmiş konaklamalarım | ✔ | | |
| Günlük giriş/çıkış listesi, check-in, check-out, ek hizmet, temizlik | | ✔ | ✔ |
| Oda, oda tipi, sezon fiyatı, ek hizmet, personel CRUD | | | ✔ |
| Personel hesabı açma, raporlar, işlem logu | | | ✔ |

## REST API uç noktaları

**Kimlik doğrulama**

| Metot | Adres | Açıklama |
|---|---|---|
| POST | `/api/auth/register` | Misafir kaydı |
| POST | `/api/auth/login` | Giriş, JWT token döner |
| GET | `/api/auth/me` | Kendi bilgilerim |

**Katalog (token gerekmez)**

| Metot | Adres |
|---|---|
| GET | `/api/room-types` |
| GET | `/api/season-prices?oda_tipi_id=` |
| GET | `/api/extra-services` |

**Misafir**

| Metot | Adres | Açıklama |
|---|---|---|
| GET | `/api/rooms/available?oda_tipi_id=&giris_tarihi=&cikis_tarihi=&kisi_sayisi=` | Boş oda arama (`sp_bos_oda_ara`) |
| POST | `/api/reservations` | Rezervasyon (`sp_rezervasyon_olustur` + çakışma TRIGGER'ı) |
| GET | `/api/reservations/my` | Rezervasyonlarım (`vw_rezervasyon_detay`) |
| DELETE | `/api/reservations/{id}` | Rezervasyon iptali |
| GET | `/api/stays/my` | Geçmiş konaklamalarım (`vw_konaklama_detay`) |

**Resepsiyon** (`/api/reception/...`)

| Metot | Adres | Açıklama |
|---|---|---|
| GET | `/today` | Bugünün giriş/çıkışları (`vw_gunluk_giris_cikis`) |
| GET | `/reservations` | Rezervasyon listesi (`?durum=`) |
| GET | `/stays/active` | Şu an otelde kalanlar |
| GET | `/rooms/status` | Oda durumu + son temizlik (`vw_oda_durum_temizlik`) |
| POST | `/check-in` | Check-in (`sp_misafir_giris`) |
| POST | `/check-out` | Check-out + ödeme (`sp_misafir_cikis`, TRANSACTION) |
| POST / GET | `/stays/{id}/services` | Ek hizmet ekle / listele |
| GET | `/stays/{id}/total` | Toplam tutar (`sp_konaklama_tutari_hesapla`) |
| POST | `/cleaning` | Temizlik kaydı (TRIGGER odayı `bos` yapar) |

**Yönetici** (`/api/admin/...`)

| Kaynak | Adres (GET liste, GET/PUT/DELETE `/{id}`, POST) |
|---|---|
| Oda tipleri | `/room-types` |
| Odalar | `/rooms` |
| Sezon fiyatları | `/season-prices` |
| Ek hizmetler | `/extra-services` |
| Personel | `/staff` |
| Hesaplar | `GET/POST /users` |
| Raporlar | `GET /reports/monthly?yil=&ay=` (`sp_aylik_doluluk_gelir_raporu`), `GET /reports/yearly?yil=` |
| Diğer | `GET /reservations`, `GET /stays`, `GET /logs` (IslemLog) |

## Ders gereksinimlerinin karşılığı

| Gereksinim | Nerede |
|---|---|
| Çakışan rezervasyon engeli (veritabanı seviyesinde) | `trg_rezervasyon_cakisma` / `trg_rezervasyon_cakisma_update` → API'de HTTP 409 |
| Check-in/out → oda durumu TRIGGER'ları | `trg_konaklama_giris` (→ `dolu`), `trg_konaklama_cikis` (→ `temizlikte`) |
| Temizlik → oda durumu TRIGGER'ları | `trg_temizlik_tamamlandi`, `trg_temizlik_guncelleme` (→ `bos`) |
| IslemLog TRIGGER'ları | `trg_rezervasyon_log_*`, `trg_odeme_log_*` → `GET /api/admin/logs` |
| Saklı prosedürlerin API'den çağrılması | `app/repositories/` altında `db.call_proc(...)` |
| View'ların API'den çağrılması | `vw_gunluk_giris_cikis`, `vw_oda_durum_temizlik`, `vw_rezervasyon_detay`, `vw_konaklama_detay` |
| Check-out TRANSACTION + ROLLBACK | `sp_misafir_cikis` → `POST /api/reception/check-out` |
| JWT + rol bazlı yetki | `app/security.py` (`@roles_required`) |
| Katmanlı mimari | `entities` / `repositories` / `services` / `controllers` |
| Check-in kuralları, sezon çakışma engeli, check-out'ta rezervasyon tamamlama | `database/duzeltmeler.sql` (`sp_misafir_giris`, `sp_misafir_cikis`, `trg_sezon_cakisma*`) |
| E-posta bildirimi (ek puan) | `app/notifications.py`; `.env` içinde `SMTP_HOST` tanımlıysa rezervasyon onayında misafire e-posta gider |
| Eş zamanlı rezervasyon güvenliği | Oda satırı `SELECT ... FOR UPDATE` ile kilitlenir (`OdaRepository.find_by_id_for_update`); aynı odaya paralel istekler sırayla işlenir, çift kayıt ve deadlock olmaz |
| Şifre güvenliği | PBKDF2-SHA256 (tuzlu hash), düz metin şifre saklanmaz |

## Video / sunum için test senaryoları

Her senaryo gerçek MySQL 8 üzerinde denenmiştir (`otel_rezervasyon.sql` + `duzeltmeler.sql`). Sıfırlamak için
iki SQL dosyasını sırayla yeniden çalıştırıp `python set_passwords.py` çalıştırın. Swagger'da (`/apidocs/`) sırayla izleyin:

| # | Kullanıcı | İstek | Beklenen sonuç |
|---|---|---|---|
| 1 | `ahmet.yilmaz` | `POST /api/reservations` `{"oda_id":1,"giris_tarihi":"2026-12-17","cikis_tarihi":"2026-12-19","kisi_sayisi":2}` | **409** "Bu oda secilen tarihlerde zaten rezerve edilmis!" (TRIGGER) |
| 2 | `ahmet.yilmaz` | `GET /api/rooms/available?oda_tipi_id=1&giris_tarihi=2027-03-01&cikis_tarihi=2027-03-04&kisi_sayisi=2` | **200** boş odalar + `tahmini_toplam_tutar` (`sp_bos_oda_ara`) |
| 3 | `ahmet.yilmaz` | `POST /api/reservations` `{"oda_id":4,"giris_tarihi":"2027-03-01","cikis_tarihi":"2027-03-04","kisi_sayisi":2}` | **201** (`sp_rezervasyon_olustur`) |
| 4 | `ahmet.yilmaz` | aynı isteği `"kisi_sayisi":5` ile | **400** "Kisi sayisi oda kapasitesini asiyor!" |
| 5 | `yonetici` | `GET /api/admin/logs?limit=3` | 3. adımdaki INSERT `IslemLog` içinde görünür (TRIGGER) |
| 6 | `resepsiyon1` | `POST /api/reception/check-in` `{"rezervasyon_id": <3. adımdaki id>}` | **400** "Check-in tarihi henuz gelmedi!" |
| 7 | `ahmet.yilmaz` | `POST /api/reservations` `{"oda_id":5,"giris_tarihi":"<bugün>","cikis_tarihi":"<bugün+2 gün>","kisi_sayisi":2}`; sonra `resepsiyon1` ile check-in | **201**, check-in **201**; oda 105 `dolu` olur (TRIGGER) |
| 8 | `resepsiyon1` | aynı check-in'i tekrar | **409** "Bu rezervasyon icin giris zaten yapilmis!" |
| 9 | `resepsiyon1` | `POST /api/reception/stays/2/services` `{"hizmet_id":1,"adet":2}` | **201** hizmet eklendi (o günkü birim fiyat saklanır) |
| 10 | `resepsiyon1` | `POST /api/reception/check-out` `{"konaklama_id":2,"odeme_turu":"kart"}` | **200**; ödeme kaydedilir, oda 102 `temizlikte`, rezervasyon 2 `tamamlandi` olur; `hesap_dokumu` gece sayısı + sezon fiyatları + ek hizmetleri gösterir (tutar bugünün tarihine göre değişir) |
| 11 | `resepsiyon1` | aynı check-out'u tekrar | **409** "Bu konaklamanin cikisi zaten yapilmis!" |
| 12 | `resepsiyon1` | `POST /api/reception/cleaning` `{"oda_id":2,"personel_id":5}` | **201**; TRIGGER odayı `temizlikte` → `bos` yapar |
| 13 | `resepsiyon1` | `POST /api/reception/check-out` `{"konaklama_id":4,"odeme_turu":"nakit"}` | **400** "Gecersiz konaklama tarihleri!" (giriş tarihi gelecekte), hiçbir şey değişmez |
| 14 | `ahmet.yilmaz` | `GET /api/admin/rooms` | **403** yetki yok; token olmadan **401** |
| 15 | `yonetici` | `GET /api/admin/reports/monthly?yil=2026&ay=12` | **200** doluluk oranı ve gelir (`sp_aylik_doluluk_gelir_raporu`) |
| 16 | `yonetici` | `DELETE /api/admin/rooms/1` | **409** oda rezervasyonlarda kullanıldığı için silinemez |
| 17 | `yonetici` | `POST /api/admin/season-prices` `{"oda_tipi_id":1,"baslangic_tarihi":"2027-03-15","bitis_tarihi":"2027-04-15","gecelik_fiyat":999}` | **409** "Bu oda tipi icin sezon tarihleri cakisiyor!" (TRIGGER) |

### TRANSACTION / ROLLBACK gösterimi (MySQL Workbench'te)

API ödeme türünü (`nakit`/`kart`) baştan doğruladığı için ROLLBACK'i en net şekilde prosedürü doğrudan
çağırarak göstermek mümkündür. Geçersiz ödeme türü, prosedürün **son** adımında (`INSERT INTO odeme`) hata verir;
daha önce yapılan **üç değişiklik de geri alınır**: konaklamanın kapatılması, rezervasyonun `tamamlandi` yapılması
ve TRIGGER'ın odayı `temizlikte` yapması.

```sql
-- 1) 7. adımda oluşan aktif konaklamanın girişini geçmişe alın (aynı gün check-out kuralına takılmamak için)
UPDATE konaklama SET gercek_giris = NOW() - INTERVAL 3 DAY WHERE konaklama_id = <aktif konaklama id>;

-- 2) Geçersiz ödeme türü ile çıkış deneyin
CALL sp_misafir_cikis(<aktif konaklama id>, 2, 'bitcoin');
-- ERROR 3819: Check constraint 'chk_odeme_turu' is violated.

-- 3) Hiçbir şey değişmemiş olmalı
SELECT gercek_cikis, cikis_personel_id FROM konaklama WHERE konaklama_id = <aktif konaklama id>;  -- NULL, NULL
SELECT durum FROM rezervasyon WHERE rezervasyon_id = <rezervasyon id>;                           -- onayli
SELECT durum FROM oda WHERE oda_id = 5;                                                          -- dolu
SELECT COUNT(*) FROM odeme;                                                                      -- değişmedi
```

Bu davranış `tests/test_integration.py::test_check_out_rollback_gecersiz_odeme_turu` testiyle otomatik doğrulanır.

## Testler

```bat
pytest -v
```

- `tests/test_smoke.py` (32 test): veritabanı gerektirmez; yetkilendirme, JWT, girdi doğrulama, Swagger, JWT anahtarı, e-posta.
- `tests/test_integration.py` (29 test): gerçek MySQL üzerinde TRIGGER (çakışma → 409), saklı prosedürler, VIEW'lar,
  check-in kuralları, **başarılı check-out (ödeme + oda + rezervasyon durumu + IslemLog)**, **ROLLBACK kanıtı**,
  sezon çakışması, **eş zamanlı rezervasyon (10 paralel istek → tek kayıt)** ve admin CRUD. Veritabanı veya `duzeltmeler.sql` yoksa otomatik atlanır.
  Testler oturum sonunda oluşturdukları tüm kayıtları siler, oda durumlarını ve AUTO_INCREMENT sayaçlarını eski haline getirir;
  istediğiniz kadar tekrar çalıştırılabilir.

## Hata formatı

Tüm hatalar `{"hata": "açıklama"}` biçiminde döner. 400 geçersiz veri, 401 giriş gerekli, 403 yetki yok,
404 kayıt yok, 409 çakışma / başka kayıtlarca kullanılıyor.
