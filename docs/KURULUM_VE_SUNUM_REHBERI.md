# Kurulum, Mimari ve Sunum Rehberi

Bu rehber projeyi ilk kez gören biri için yazıldı: nasıl çalıştırılır, kod nasıl işler ve sunumda hangi soruların
gelebileceği.

## 1. Proje ne yapıyor?

Veritabanı (MySQL) otelin verilerini tutar: odalar, misafirler, rezervasyonlar, konaklamalar, ödemeler.
**Backend** (bu proje, Flask) kullanıcı ile veritabanı arasındaki katmandır. Her işlemi bir **REST API** olarak sunar.

> Benzetme: veritabanı **depo**, backend ise **görevli**. Görevli isteği alır, kullanıcının kim olduğunu ve
> yetkisini kontrol eder, depodan gerekeni getirir ve cevabı döner.

Üç rol vardır: **misafir** (oda arar, rezervasyon yapar), **resepsiyon** (check-in/out, ek hizmet, ödeme),
**yönetici** (oda/fiyat/personel yönetimi, raporlar).

## 2. Çalıştırma (Windows)

1. **Veritabanı:** MySQL Workbench → *Server → Data Import* → `database/otel_rezervasyon.sql`.
   Sonra *File → Open SQL Script* → `database/duzeltmeler.sql` → ⚡ Execute.
2. **Terminal** (proje klasöründe):
   ```bat
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. `.env.example` dosyasını `.env` olarak kopyalayın; `DB_PASSWORD` satırına MySQL şifrenizi yazın.
4. Test kullanıcılarına şifre atayın: `python set_passwords.py` (hepsi `Otel1234!` olur).
5. Başlatın: `python run.py`
6. Tarayıcıda **http://localhost:5000/apidocs/** (Swagger). Giriş yapmak için `POST /api/auth/login` ile token alın,
   sağ üstteki **Authorize** butonuna `Bearer <token>` yazın.
7. Doğrulama: `pytest -v` (tüm testler geçmeli) ve `http://localhost:5000/api/health` (`sql_duzeltmeleri: true`).

### Sık karşılaşılan hatalar

| Hata | Çözüm |
|---|---|
| `Access denied for user 'root'` | `.env` içindeki `DB_PASSWORD` yanlış |
| `Veritabanina baglanilamadi` (503) | MySQL servisi çalışmıyor (Windows → Hizmetler → MySQL80 → Başlat) |
| `No module named flask` | `venv\Scripts\activate` çalıştırılmadı |
| `Kullanici adi veya sifre hatali` | `python set_passwords.py` çalıştırılmadı |
| `/api/health` içinde `sql_duzeltmeleri: false` | `database/duzeltmeler.sql` çalıştırılmadı |
| `JWT_SECRET_KEY ... zayif` uyarısı | Sorun değil; kalıcı anahtar için `.env` içine `JWT_SECRET_KEY` yazın |

## 3. Kod nasıl çalışır? (katmanlı mimari)

Örnek istek: misafir oda rezerve ediyor → `POST /api/reservations`

| Katman | Klasör | Görevi | Örnekte |
|---|---|---|---|
| **Controller** | `app/controllers` | HTTP isteğini alır, JWT ve rolü kontrol eder | İsteği alır, kullanıcı giriş yapmış mı bakar |
| **Service** | `app/services` | İş kuralları ve doğrulama | Tarih geçmişte mi? Oda bakımda mı? Fiyatı tahmin eder, e-posta gönderir |
| **Repository** | `app/repositories` | Sadece veritabanı erişimi (SQL, prosedür, view) | `sp_rezervasyon_olustur` prosedürünü çağırır |
| **Entity** | `app/entities` | Tabloları temsil eden sınıflar | `Rezervasyon`, `Oda`, `Misafir` … |

Çakışma kontrolü uygulama kodunda değil **veritabanında** (TRIGGER) yapılır; oda o tarihlerde doluysa MySQL hata verir,
API bunu **409** olarak döner.

Önemli dosyalar: `app/security.py` (JWT + `@roles_required`), `app/errors.py` (veritabanı hatalarını anlaşılır cevaplara çevirir),
`app/notifications.py` (e-posta), `database/duzeltmeler.sql` (ek iş kuralları).

## 4. Ek iş kuralları (`database/duzeltmeler.sql`)

| Kural | Nerede | Neden |
|---|---|---|
| Check-in yalnızca rezervasyon tarihleri içinde ve oda `bos` ise yapılır | `sp_misafir_giris` | Gelecek tarihli rezervasyona erken giriş ve dolu/temizlikteki odaya giriş engellenir |
| Check-out'ta rezervasyon `tamamlandi` olur | `sp_misafir_cikis` (aynı TRANSACTION) | Biten konaklamanın rezervasyonu açık kalmaz; ödeme hata verirse bu da geri alınır |
| Aynı oda tipi için sezon tarihleri çakışamaz | `trg_sezon_cakisma`, `trg_sezon_cakisma_update` | Çakışırsa bir gece iki kez fiyatlanır ve tutar hesabı bozulur |

Bilinen tasarım kararları:
- Aynı gün check-in + check-out yapılamaz (orijinal prosedürün kuralı; en az bir gece gerekir).
- `sp_bos_oda_ara` temizlikteki odaları hiç listelemez. API ise temizlikteki odaya **ileri tarihli** rezervasyona izin verir
  (o tarihe kadar temizlenir), **bugün** için vermez.
- Tek rezervasyon / arama en fazla 365 gece olabilir (API 400 döner).
- Aynı odaya aynı anda gelen rezervasyon istekleri oda satırı kilitlenerek sırayla işlenir; biri başarılı olur, diğerleri 409 alır.
- Bir konaklama 1000 geceden uzunsa prosedürdeki özyinelemeli sorgu sınırı aşılır (API 400 döner).

## 5. Sunumda gelebilecek sorular

**JWT nedir?** Giriş yapınca sunucunun verdiği imzalı jetondur; içinde kullanıcı ve rol bilgisi vardır. Her istekte gönderilir,
sunucu imzayı ve rolü kontrol eder. İmza anahtarı `.env` içindeki `JWT_SECRET_KEY`'dir; kodda sabit anahtar yoktur.

**Çakışan rezervasyon nerede engelleniyor?** Veritabanında, `trg_rezervasyon_cakisma` ve `trg_rezervasyon_cakisma_update`
TRIGGER'larında. Uygulama kodunu atlayan bir SQL ile de eklenemez.

**Şifreler nasıl saklanıyor?** PBKDF2-SHA256 ile tuzlanmış hash olarak; düz metin saklanmaz.

**SQL injection'a karşı ne yaptınız?** Tüm değerler `%s` parametresiyle gönderilir; SQL metnine eklenmez.
Sütun adları yalnızca Entity sınıflarındaki sabit listelerden gelir.

**TRANSACTION nerede?** `sp_misafir_cikis`: konaklamayı kapatır, rezervasyonu tamamlar, ödemeyi yazar (TRIGGER oda durumunu
günceller). Herhangi bir adım hata verirse `ROLLBACK` olur. Kanıt: README'deki ROLLBACK gösterimi ve
`test_check_out_rollback_gecersiz_odeme_turu` testi.

**Prosedür ve view'lar API'den nasıl çağrılıyor?** Repository katmanında `cursor.callproc(...)` ve `SELECT * FROM vw_...`.

**Neden 409, neden 400?** 400 hatalı veri, 401 giriş yok, 403 yetki yok, 404 kayıt yok, 409 çakışma / zaten yapılmış.

**Testler gerçekten çalışıyor mu?** `pytest -v` → gerçek MySQL üzerinde TRIGGER, prosedür, check-out ve ROLLBACK dahil
testler çalışır; test sonunda veritabanı eski haline döner.

## 6. Video için sıra (ödev şartı)

1. Çakışan rezervasyon denemesi → 409 (README senaryo 1)
2. TRIGGER'ların çalışması → senaryo 5 (IslemLog), 7 (oda `dolu`), 12 (oda `bos`), 17 (sezon çakışması)
3. Başarısız check-out'ta ROLLBACK → README'deki "TRANSACTION / ROLLBACK gösterimi"
4. Başarılı check-out → senaryo 10 · Yetkilendirme → senaryo 14

## 7. Ekibin tamamlaması gerekenler (backend dışı)

| Madde | Not |
|---|---|
| Frontend (misafir / resepsiyon / yönetici ekranları) | Backend hazır; `/apidocs/` içindeki uç noktaları kullanır |
| Rapor: ER diyagramı, 3NF açıklaması, indeksli/indekssiz sorgu süresi karşılaştırması | `database/otel_rezervasyon.sql` içinde `idx_misafir_eposta` ve `idx_rezervasyon_oda_tarih` indeksleri var |
| YouTube videosu | Bölüm 6'daki sıra |
| Ek puan: e-posta (hazır), grafikli rapor (`GET /api/admin/reports/yearly` 12 aylık veri döner), çoklu otel | |
