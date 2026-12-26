# Karadeniz Otel Proje Raporu

## 1. Yönetici Özeti

Karadeniz Otel, otel odalarının ve oda tiplerinin yönetilmesi, sezon fiyatlarının tanımlanması, misafirlerin rezervasyon oluşturması, resepsiyon işlemlerinin yürütülmesi ve yöneticinin raporları takip etmesi için geliştirilmiş web tabanlı bir otel rezervasyon ve konaklama yönetim sistemidir.

Proje üç ana teknik parçadan oluşur: MySQL veritabanı, Python Flask tabanlı REST API ve HTML/CSS/JavaScript arayüzü. Veritabanı ilişkisel kayıtları ve iş kurallarını tutar; backend kullanıcı isteklerini doğrular, yetki kontrolü yapar ve veritabanı işlemlerini yürütür; frontend ise misafir, resepsiyon ve yönetici ekranlarını sunar.

| Bileşen | Projedeki yapı |
|---|---|
| Veritabanı | MySQL 8; 13 tablo, 4 view, 6 stored procedure ve ana betikte 14 trigger tanımı. |
| Backend | Python Flask, PyMySQL, Flask-JWT-Extended, katmanlı mimari. |
| Frontend | Saf HTML, CSS ve JavaScript ES Modules; Chart.js. |
| Dokümantasyon ve test | Swagger/Flasgger, Postman koleksiyonu ve pytest test dosyaları. |

## 2. Projenin Amacı ve Kapsamı

Projenin temel amacı, otel rezervasyon ve konaklama süreçlerini tek bir sistem üzerinden düzenli, izlenebilir ve tutarlı biçimde yönetmektir. Manuel kayıtların yol açabileceği tarih çakışmaları, yanlış oda durumu, eksik ödeme kaydı ve işlem geçmişinin izlenememesi gibi sorunların azaltılması hedeflenmiştir.

### 2.1. Sistemin kapsadığı işlemler

- Misafir kaydı ve kullanıcı girişi.
- Oda tiplerinin, oda kapasitesinin, oda durumlarının ve sezon fiyatlarının görüntülenmesi.
- Belirli tarihler ve kişi sayısı için müsait oda arama.
- Rezervasyon oluşturma, misafirin kendi rezervasyonlarını görüntülemesi ve iptal etmesi.
- Resepsiyon tarafından günlük giriş/çıkış takibi, check-in ve check-out işlemleri.
- Konaklamaya ek hizmet eklenmesi ve konaklama toplamının hesaplanması.
- Temizlik kaydı oluşturulması ve oda durumunun güncellenmesi.
- Yönetici tarafından tanım kayıtlarının yönetilmesi, personel hesabı oluşturulması, log ve gelir/doluluk raporlarının görüntülenmesi.

### 2.2. Kullanıcı rolleri

| Rol | Temel yetkiler |
|---|---|
| Misafir | Kayıt/giriş, oda ve fiyat inceleme, müsait oda arama, kendi rezervasyonlarını oluşturma/iptal etme ve kendi konaklamalarını görüntüleme. |
| Resepsiyon | Günlük işlemler, rezervasyon ve oda durumlarını görüntüleme, check-in/check-out, ek hizmet ve temizlik kaydı. |
| Yönetici | Resepsiyon işlemleri yanında oda, oda tipi, sezon fiyatı, ek hizmet, personel ve kullanıcı yönetimi; rapor ve işlem günlüğü. |

## 3. Kullanılan Teknolojiler ve Genel Mimari

| Katman | Teknoloji / dosya | Görevi |
|---|---|---|
| Veritabanı | MySQL 8; database/otel_rezervasyon.sql | Tablolar, ilişkiler, kısıtlar, örnek veriler, trigger, procedure ve view tanımları. |
| Backend | Python, Flask | HTTP isteklerini karşılar, REST API sağlar ve frontend'i aynı sunucudan yayımlar. |
| Veri erişimi | PyMySQL; repositories/ | Parametreli SQL sorguları, CRUD, view ve stored procedure çağrıları. |
| Kimlik doğrulama | Flask-JWT-Extended | JWT token üretimi ve isteklerde token doğrulaması. |
| Dokümantasyon | Flasgger / Swagger UI | API uç noktalarının tarayıcıdan incelenmesi ve denenmesi. |
| Frontend | HTML, CSS, JavaScript ES Modules | Kullanıcı ekranları ve etkileşimleri. |
| Grafikler | Chart.js | Yönetici panelindeki gelir, doluluk ve oda durumu grafiklerini oluşturur. |
| Test | pytest; Postman | Backend davranışlarını ve API senaryolarını kontrol etmek için kullanılır. |

### 3.1. Backend katmanlı mimarisi

Backend kaynak kodu Entity → Repository → Service → Controller katmanlarına ayrılmıştır. Bu ayrım, veritabanı erişimini iş kurallarından ve HTTP isteklerini karşılayan uç noktalardan ayırır.

| Katman | Dosya yolu | Sorumluluk |
|---|---|---|
| Entity | app/entities/models.py | Veritabanı tablolarını temsil eden sınıflar ve alan bilgileri. |
| Repository | app/repositories/ | SQL sorguları, kayıt ekleme/güncelleme/silme, view ve stored procedure erişimi. |
| Service | app/services/ | Rezervasyon, kimlik doğrulama, check-in/out ve yönetim kuralları. |
| Controller | app/controllers/ | Flask Blueprint uç noktaları; istek verisini servislere aktarır ve yanıt üretir. |
| Ortak altyapı | app/db.py, security.py, errors.py | Veritabanı bağlantısı, JWT rol kontrolü ve merkezi hata yönetimi. |

## 4. Görev Dağılımı ve Bireysel Katkılar

Görev dağılımı, önceki ekip planı ve kaynak klasörlerinin yapısı esas alınarak aşağıda gösterilmiştir. Raporun teknik anlatımı sistemin tamamını kapsar; bu bölüm ise hangi parçanın kim tarafından geliştirildiğini ayırır.

| Ekip üyesi | Sorumlu olduğu işler | Dosya / çıktı karşılığı |
|---|---|---|
| Berra Atakan | Veritabanı tasarımı ve SQL çalışmaları; tablo yapıları, ilişkiler, anahtarlar, kısıtlar ve örnek veriler. Eksik SQL parçalarının tamamlanması ve veritabanı iş kurallarının bütünleştirilmesi. Frontend tarafında ana HTML giriş dosyası, ortak UI yardımcıları, CSS tasarımı, misafir ve yönetici ekranları. | database/ SQL dosyaları ve ER diyagramı; frontend/index.html; frontend/css/app.css; frontend/js/ui.js; frontend/js/views/guest.js; frontend/js/views/admin.js |
| Beyan Alalı | Python Flask backend geliştirmesi; REST API uç noktaları, controller/service/repository katmanları, JWT kimlik doğrulama ve rol kontrolü, veritabanı bağlantı katmanı, hata yönetimi. Frontend tarafında uygulama yönlendirme/oturum akışı, API istemcisi, giriş-kayıt ve resepsiyon ekranları; grafik kütüphanesi ve fontların projeye eklenmesi. | app/ altındaki backend modülleri; frontend/js/app.js; frontend/js/api.js; frontend/js/views/auth.js; frontend/js/views/reception.js; frontend/vendor/chart.umd.js; frontend/vendor/fonts/ |

### 4.1. Katkıların birlikte çalışması

Berra'nın hazırladığı SQL şeması ve iş kuralları, Beyan'ın geliştirdiği backend tarafından kullanılır. Backend, veritabanına doğrudan erişmek yerine repository katmanını kullanır; servis katmanı iş kurallarını yürütür. Frontend dosyaları ise api.js üzerinden bu REST uç noktalarına istek gönderir. Böylece görevler ayrı geliştirilmiş olsa da sistemin çalışması için birbirine bağlıdır.

## 5. Veritabanı Tasarımı

MySQL dışa aktarımında 13 tablo, 4 view, 6 stored procedure ve 14 trigger tanımı bulunmaktadır. Veritabanı adı otel_rezervasyon olarak kullanılmıştır.

| Tablo | Kullanım amacı |
|---|---|
| odatipi | Standart, Deluxe ve Suit gibi oda türlerini; kapasite ve temel fiyat bilgilerini tutar. |
| oda | Oda numarası, kat, oda tipi ve oda durumunu saklar. |
| sezonfiyati | Oda tipine göre tarih aralıklı gecelik fiyatları tutar. |
| misafir | Misafir kimlik ve iletişim bilgilerini saklar. |
| kullanici | Sisteme giriş yapan kullanıcı adı, parola özeti ve rol bilgilerini tutar. |
| personel | Otel çalışanları ve görev bilgileri. |
| rezervasyon | Misafir, oda, giriş/çıkış tarihleri, kişi sayısı ve rezervasyon durumunu ilişkilendirir. |
| konaklama | Gerçekleşen check-in/check-out zamanları ve işlemi yapan personeli tutar. |
| ekhizmet | Kahvaltı, spa ve benzeri ek hizmet tanımları. |
| konaklamahizmeti | Konaklama sırasında alınan hizmetleri, adet ve uygulanan birim fiyatla saklar. |
| odeme | Konaklama için alınan ödeme tutarı ve ödeme türü. |
| temizlikkaydi | Oda temizlik işlemi, durum ve ilgili personel kaydı. |
| islemlog | Rezervasyon ve ödeme işlemleri gibi olayların geçmişi. |

### 5.1. Örnek veri miktarları

| Tablo | Kayıt sayısı | Tablo | Kayıt sayısı |
|---|---|---|---|
| odatipi | 3 | oda | 20 |
| sezonfiyati | 18 | misafir | 50 |
| personel | 8 | kullanici | 8 |
| rezervasyon | 208 | konaklama | 10 |
| ekhizmet | 5 | konaklamahizmeti | 13 |
| odeme | 8 | temizlikkaydi | 7 |
| islemlog | 20 | | |

### 5.2. İlişkiler ve bütünlük

Şema; oda–oda tipi, sezon fiyatı–oda tipi, rezervasyon–misafir, rezervasyon–oda, konaklama–rezervasyon, konaklama–personel, konaklama hizmeti–ek hizmet, ödeme–konaklama ve temizlik kaydı–oda/personel ilişkileri üzerine kuruludur. Bu ilişkiler yabancı anahtarlarla desteklenmiştir.

SQL tanımlarında rezervasyon çıkış tarihinin giriş tarihinden sonra olması, kişi sayısının pozitif olması, ödeme tutarının pozitif olması, ödeme türünün nakit/kart olması ve sezon fiyatı bitiş tarihinin başlangıç tarihinden sonra olması gibi CHECK kısıtları yer alır. Rezervasyon tablosunda oda ve tarih alanlarını birlikte kullanan idx_rezervasyon_oda_tarih indeksi de tanımlanmıştır.

### 5.3. View tanımları

| View | Amaç |
|---|---|
| vw_gunluk_giris_cikis | Bugün giriş veya çıkış yapması beklenen rezervasyonları listeler. |
| vw_rezervasyon_detay | Rezervasyon bilgilerini misafir ve oda bilgileriyle birlikte sunar. |
| vw_konaklama_detay | Konaklama kayıtlarını ilişkili rezervasyon/misafir/oda bilgileriyle detaylandırır. |
| vw_oda_durum_temizlik | Oda durumunu ve son temizlik kaydı bilgilerini görüntüler. |

## 6. Veritabanı İş Kuralları

### 6.1. Trigger'lar

Projede veritabanı işlemlerinin otomatik kontrol edilmesi, oda durumlarının güncellenmesi, rezervasyon çakışmalarının önlenmesi ve işlem geçmişinin tutulması amacıyla 14 adet trigger kullanılmıştır.

| Trigger Adı | Çalışma Zamanı | Görevi |
|---|---|---|
| `trg_konaklama_giris` | AFTER INSERT ON konaklama | Yeni konaklama kaydı oluşturulduğunda ilgili odanın durumunu `dolu` olarak günceller. |
| `trg_konaklama_cikis` | AFTER UPDATE ON konaklama | Gerçek çıkış tarihi NULL değerinden dolu bir değere geçtiğinde odanın durumunu `temizlikte` olarak günceller. |
| `trg_odeme_log_insert` | AFTER INSERT ON odeme | Yeni ödeme kaydını işlem günlüğüne (`islemlog`) ekler. |
| `trg_odeme_log_update` | AFTER UPDATE ON odeme | Ödeme kaydındaki değişiklikleri eski ve yeni değerleriyle işlem günlüğüne kaydeder. |
| `trg_odeme_log_delete` | AFTER DELETE ON odeme | Silinen ödeme kaydının eski bilgilerini işlem günlüğüne kaydeder. |
| `trg_rezervasyon_cakisma` | BEFORE INSERT ON rezervasyon | Aynı oda için tarih aralığı çakışan ve iptal edilmemiş rezervasyonların eklenmesini engeller. |
| `trg_rezervasyon_log_insert` | AFTER INSERT ON rezervasyon | Yeni rezervasyon kaydını işlem günlüğüne ekler. |
| `trg_rezervasyon_cakisma_update` | BEFORE UPDATE ON rezervasyon | Rezervasyon güncellenirken aynı oda için tarih çakışması oluşmasını engeller. Mevcut rezervasyonun kendisini kontrol dışında tutar. |
| `trg_rezervasyon_log_update` | AFTER UPDATE ON rezervasyon | Rezervasyon üzerindeki değişiklikleri eski ve yeni değerleriyle işlem günlüğüne kaydeder. |
| `trg_rezervasyon_log_delete` | AFTER DELETE ON rezervasyon | Silinen rezervasyonun eski bilgilerini işlem günlüğüne kaydeder. |
| `trg_temizlik_tamamlandi` | AFTER INSERT ON temizlikkaydi | Yeni temizlik kaydının durumu `tamamlandi` ise ve oda `temizlikte` durumundaysa odayı `bos` olarak günceller. |
| `trg_temizlik_guncelleme` | AFTER UPDATE ON temizlikkaydi | Temizlik kaydı `tamamlandi` durumuna getirildiğinde ve oda `temizlikte` durumundaysa odayı `bos` olarak günceller. |
| `trg_sezon_cakisma` | BEFORE INSERT ON sezonfiyati | Aynı oda tipi için tarih aralıkları çakışan sezon fiyatlarının eklenmesini engeller. |
| `trg_sezon_cakisma_update` | BEFORE UPDATE ON sezonfiyati | Sezon fiyatı güncellenirken aynı oda tipi için tarih aralığı çakışmasını engeller. |

**Trigger'ların Genel Amacı:**

- Oda durumlarının konaklama ve temizlik işlemlerine göre otomatik güncellenmesini sağlamak.
- Aynı odanın aynı tarih aralığında birden fazla rezervasyona verilmesini önlemek.
- Ödeme ve rezervasyon işlemlerindeki değişiklikleri işlem günlüğünde saklamak.
- Sezon fiyatlarının tarih aralıklarının çakışmasını engellemek.

### 6.2. Stored procedure'ler

| Procedure | Görevi |
|---|---|
| sp_bos_oda_ara | Girilen tarih, oda tipi ve kişi sayısına göre müsait odaları ve tahmini tutarı bulur. |
| sp_rezervasyon_olustur | Rezervasyon oluşturma işlemini veritabanı tarafında yürütür. |
| sp_misafir_giris | Check-in işlemini gerçekleştirir; rezervasyon tarihini ve oda durumunu da kontrol eder. |
| sp_misafir_cikis | Check-out, rezervasyonun tamamlandı durumuna alınması ve ödemenin kaydedilmesini transaction içinde yürütür. |
| sp_konaklama_tutari_hesapla | Konaklama geceleri ve ek hizmetlerden toplam tutarı hesaplar. |
| sp_aylik_doluluk_gelir_raporu | Seçilen ay için gelir ve doluluk raporu üretir. |

### 6.3. Check-out transaction ve rollback

sp_misafir_cikis prosedürü START TRANSACTION ile başlar. Önce konaklama kaydının varlığı ve daha önce kapatılıp kapatılmadığı kontrol edilir. Ardından personel ve ödeme türü doğrulanır; gerçek giriş/çıkış tarihleri, oda tipi ve fiyat bilgileri kullanılarak oda ücreti hesaplanır. Ek hizmet toplamı da eklenir. Sonrasında konaklama kapatılır, ilişkili rezervasyon tamamlandi durumuna getirilir ve ödeme kaydı eklenir. İşlemler başarılıysa COMMIT çalışır.

Prosedürde SQLEXCEPTION durumunda çalışan EXIT HANDLER, ROLLBACK çağırır ve hatayı RESIGNAL ile tekrar iletir. Böylece ödeme ekleme veya başka bir adım başarısız olduğunda konaklama/rezervasyon değişikliklerinin tek başına kalması önlenir.

## 7. Python Backend ve REST API

Backend, Flask ile geliştirilmiş bir REST API'dir. create_app uygulama fabrikası Flask uygulamasını oluşturur, MySQL bağlantı katmanını başlatır, hata yönetimini ve JWT altyapısını kaydeder, controller Blueprint'lerini ekler ve Swagger dokümantasyonunu etkinleştirir. Frontend dosyaları da aynı Flask sunucusundan yayımlanabilir.

### 7.1. Veritabanı bağlantısı ve repository yaklaşımı

app/db.py, her HTTP isteği için tek bir MySQL bağlantısı oluşturur. Bağlantı PyMySQL ve DictCursor kullanır; autocommit kapalıdır. Servis katmanı başarılı yazma işlemlerinden sonra commit çağırır. İstek sonunda commit edilmemiş bir işlem kalmışsa bağlantı kapatılırken rollback uygulanır.

BaseRepository, Entity sınıflarının izin verdiği yazılabilir alanları kullanarak genel listeleme, kimliğe göre bulma, ekleme, güncelleme ve silme işlemlerini sağlar. Değerler parametreli SQL ile gönderilir; kolon isimleri Entity.WRITABLE listesinden seçilir.

### 7.2. Controller ve Service sorumlulukları

| Modül | İçerik |
|---|---|
| auth_controller / AuthService | Misafir kaydı, giriş, JWT token üretimi ve profil bilgisi. |
| guest_controller / GuestService | Oda tipi, sezon fiyatı, ek hizmet kataloğu, müsait oda arama ve misafir rezervasyonları. |
| reception_controller / ReceptionService | Günlük liste, oda durumu, check-in, check-out, ek hizmet, konaklama toplamı ve temizlik. |
| admin_controller / AdminService | Kullanıcı/personel yönetimi, oda ve tanım kayıtları, rezervasyon/konaklama listeleri, işlem logları ve raporlar. |

### 7.3. API uç noktalarının özeti

| Alan | Metot ve örnek uç noktalar |
|---|---|
| Kimlik doğrulama | POST /api/auth/register; POST /api/auth/login; GET /api/auth/me |
| Katalog | GET /api/room-types; GET /api/season-prices; GET /api/extra-services |
| Misafir | GET /api/rooms/available; POST /api/reservations; GET /api/reservations/my; DELETE /api/reservations/{id}; GET /api/stays/my |
| Resepsiyon | GET /api/reception/today; GET /api/reception/reservations; GET /api/reception/stays/active; GET /api/reception/rooms/status; POST /api/reception/check-in; POST /api/reception/check-out; POST /api/reception/cleaning |
| Yönetici | /api/admin/rooms; /api/admin/room-types; /api/admin/season-prices; /api/admin/extra-services; /api/admin/staff; /api/admin/users; /api/admin/reports/monthly; /api/admin/reports/yearly; /api/admin/logs |

Yönetici kaynaklarında listeleme ve CRUD işlemleri bulunur. Rapor uç noktaları aylık ve yıllık gelir/doluluk verilerini sağlar. Resepsiyon uç noktaları check-in/out ve temizlik gibi operasyonel işlemleri yürütür.

### 7.4. Hata yanıtları

Backend, beklenen doğrulama ve iş kuralı hatalarını uygun HTTP durum kodlarıyla döndürür. README ve testlerde çakışan rezervasyon için 409, eksik veya geçersiz alanlar için 400, giriş yapılmamış istekler için 401, yetkisiz rol için 403 ve bulunamayan kayıtlar için 404 örnekleri yer alır. SQL trigger/procedure hataları merkezi hata yönetimiyle API yanıtına dönüştürülür.

## 8. Frontend ve Kullanıcı Arayüzleri

Frontend, tek sayfalı uygulama (SPA) yaklaşımıyla JavaScript modüllerine ayrılmıştır. index.html, app.css dosyasını ve Chart.js kütüphanesini yükler; #app kapsayıcısı uygulama ekranlarının yerleştirildiği alandır. js/app.js, oturum ve role göre sayfa yönlendirmesini gerçekleştirir.

### 8.1. Berra tarafından geliştirilen arayüz parçaları

| Dosya | Görevi |
|---|---|
| frontend/index.html | Türkçe HTML başlangıç belgesi; UTF-8, viewport, sayfa başlığı, #app alanı, CSS ve JS modüllerinin yüklenmesi. |
| frontend/css/app.css | Renk değişkenleri, yazı tipleri, butonlar, formlar, tablolar, rozetler, modal ve kart tasarımları; responsive düzen. |
| frontend/js/ui.js | DOM elemanı üretimi ve tekrar kullanılan ortak arayüz yardımcıları. |
| frontend/js/views/guest.js | Oda arama, rezervasyonlarım, konaklamalarım ve fiyatlar ekranları. |
| frontend/js/views/admin.js | Yönetici paneli, grafikler, tanım kayıtlarının yönetimi, hesaplar, konaklama geçmişi ve log ekranları. |

### 8.2. ui.js ortak yardımcıları

ui.js, ekranların aynı yöntemlerle oluşturulmasını sağlayan ortak fonksiyonları barındırır. h() DOM elemanı üretimi için; temizle() bir kapsayıcıyı temizlemek için; tarih ve para fonksiyonları gösterim biçimlendirmesi için; modalAc() ve onayla() kullanıcı etkileşimleri için; bildir() ve hataBildir() geri bildirim için; tablo() ve sayfaliTablo() listeleme için; alan() ve secenekler() form alanları için kullanılır.

### 8.3. Misafir ekranları – guest.js

- Oda arama: oda tiplerini API'den alır; giriş/çıkış tarihi, oda tipi ve kişi sayısı bilgileriyle müsaitlik sorgusu yapar; sonuçlarda oda ve tahmini fiyat bilgisi gösterir.
- Rezervasyon oluşturma: seçilen oda için onay özeti sunar ve onaydan sonra rezervasyon isteği gönderir.
- Rezervasyonlarım: giriş yapan misafirin kendi rezervasyonlarını listeler; uygun durumdaki rezervasyonların iptalini sağlar.
- Konaklamalarım: misafirin geçmiş konaklama kayıtlarını gösterir.
- Fiyatlar: oda tipleri ve sezon fiyatı bilgilerini görüntüler.

### 8.4. Yönetici ekranları – admin.js

- Panel: yıllık rapor verileri ve grafikler; gelir, doluluk ve oda durumu göstergeleri.
- Tanım yönetimi: odalar, oda tipleri, sezon fiyatları, ek hizmetler ve personel kayıtları için listeleme, ekleme, düzenleme ve silme akışları.
- Hesaplar: kullanıcı hesaplarını görüntüleme ve personel hesabı oluşturma.
- Konaklama geçmişi: tamamlanan veya geçmiş konaklama kayıtlarını inceleme.
- Günlük/işlem kayıtları: işlem günlüğü kayıtlarını listeleme.

### 8.5. Beyan tarafından geliştirilen arayüz parçaları

| Dosya | Görevi |
|---|---|
| frontend/js/app.js | Hash tabanlı yönlendirme, rol bazlı menü ve sayfa erişimi, ortak uygulama iskeleti, oturum süresi dolunca giriş ekranına yönlendirme. |
| frontend/js/api.js | fetch tabanlı API istemcisi; JWT token'ı Authorization başlığına ekleme; oturum saklama/silme; HTTP hatalarını ApiHata üzerinden iletme. |
| frontend/js/views/auth.js | Giriş ve misafir kayıt ekranları. |
| frontend/js/views/reception.js | Günlük operasyon, oda panosu, rezervasyonlar, aktif konaklamalar, check-in/check-out, ek hizmet, makbuz ve temizlik akışları. |
| frontend/vendor/chart.umd.js | Yönetici grafiklerinde kullanılan Chart.js kütüphanesi. |
| frontend/vendor/fonts/ | Bricolage Grotesque ve Instrument Sans yazı tiplerinin yerel dosyaları. |

### 8.6. Görsel tasarım ve erişilebilirlik

app.css içerisinde koyu mürekkep, deniz yeşili ve kehribar tonları CSS değişkenleriyle yönetilir. Bricolage Grotesque ve Instrument Sans yazı tipleri yerel WOFF2 dosyalarından yüklenir. Form, tablo, buton, modal, bildirim, KPI kartı ve oda panosu gibi bileşenlerin ortak stilleri tanımlanmıştır. 900 px ve 520 px genişlikleri için medya sorguları bulunur; prefers-reduced-motion tercihi olan kullanıcılar için hareketler azaltılır.

## 9. Uçtan Uca İş Akışları

### 9.1. Misafirin rezervasyon yapması

1. Misafir giriş yapar veya yeni hesap oluşturur.
2. Frontend oda tiplerini ve ilgili katalog verilerini API üzerinden yükler.
3. Misafir giriş/çıkış tarihini ve kişi sayısını seçer.
4. Frontend müsait oda arama isteğini gönderir; backend parametreleri doğrular ve repository üzerinden sp_bos_oda_ara prosedürünü çağırır.
5. Uygun odalar ve tahmini tutarlar ekranda listelenir.
6. Misafir oda seçip rezervasyonu onaylar.
7. Backend rezervasyon oluşturma prosedürünü çalıştırır; trigger çakışmayı tekrar kontrol eder.
8. Başarılı yanıt sonrası frontend rezervasyon listesini yeniler.

### 9.2. Check-in

Resepsiyon rezervasyonu seçerek check-in isteği gönderir. Backend kullanıcının personel hesabı ve rolünü kontrol eder. sp_misafir_giris; rezervasyon durumunu, personeli, daha önce check-in yapılıp yapılmadığını, giriş/çıkış tarih aralığını ve odanın boş durumda olmasını denetler. Konaklama kaydı oluşturulunca trg_konaklama_giris oda durumunu dolu yapar.

### 9.3. Check-out ve ödeme

Resepsiyon ödeme türünü seçerek check-out isteği gönderir. Servis katmanı ödeme türünü doğrular ve sp_misafir_cikis prosedürünü çağırır. Prosedür konaklama gecelerini ve sezon fiyatlarını, ek hizmetleri ve toplam tutarı hesaplar; konaklamayı kapatır, rezervasyonu tamamlandı yapar ve ödeme kaydı ekler. İşlem sırasında hata oluşursa transaction geri alınır. Konaklama çıkış trigger'ı odayı temizlikte durumuna geçirir.

### 9.4. Temizlik ve odanın yeniden müsait olması

Resepsiyon temizlik kaydı oluştururken oda ve kat görevlisi personeli seçer. Temizlik kaydı tamamlandı durumunda kaydedildiğinde ilgili trigger oda durumunu boş olarak günceller. Böylece oda yeni rezervasyon için yeniden değerlendirilebilir.

### 9.5. Yönetici raporları

Yönetici paneli aylık/yıllık rapor API uç noktalarından gelir ve doluluk verilerini alır. admin.js bu verileri KPI kartları ve Chart.js grafikleriyle sunar. Yönetici ayrıca oda durumunu, konaklama geçmişini ve işlem günlüğünü inceleyebilir.

## 10. Güvenlik ve Hata Yönetimi

- **JWT tabanlı kimlik doğrulama:** başarılı girişte access token üretilir; API istemcisi token'ı Bearer biçiminde Authorization başlığına ekler.
- **Rol bazlı yetkilendirme:** roles_required dekoratörü token içindeki rolü kontrol eder. Misafir, resepsiyon ve yönetici rolleri için farklı izin kümeleri tanımlanmıştır.
- **Parola saklama:** AuthService, Werkzeug PBKDF2-SHA256 yöntemiyle tuzlu parola özeti üretir; düz metin parola saklamaz.
- **SQL güvenliği:** BaseRepository değerleri parametreli sorgularla gönderir; yazılabilir kolonlar Entity alan listesiyle sınırlandırılır.
- **Ortam değişkenleri:** veritabanı bağlantı ve JWT anahtarı gibi ayarlar .env üzerinden alınır; JWT anahtarı kaynak koda sabit olarak yazılmaz.
- **İşlem güvenliği:** check-out gibi birden fazla yazma adımı içeren işlemler transaction ile yönetilir; hata halinde rollback uygulanır.
- **Merkezi hata yönetimi:** doğrulama, yetki, bulunamayan kayıt ve SQL iş kuralı hataları API yanıtlarına dönüştürülür.

## 11. Test ve Doğrulama Yaklaşımı

Projenin backend kısmında pytest test dosyaları ve Postman koleksiyonu bulunmaktadır. Test kaynaklarında kimlik doğrulama, rol kısıtlamaları, hatalı girişler, rezervasyon çakışmaları, oda kapasitesi, check-in/out, rollback, raporlar, log trigger'ları, yönetici CRUD işlemleri ve eş zamanlı rezervasyon senaryoları ele alınmıştır.

| Test kaynağı | Kapsam |
|---|---|
| tests/test_smoke.py | JWT, giriş/kayıt doğrulamaları, rol erişimi, temel API hata senaryoları ve Swagger erişimi. |
| tests/test_integration.py | Rezervasyon, kapasite, check-in/check-out, rollback, sezon fiyatı çakışması, rapor, log, CRUD ve eş zamanlı rezervasyon. |
| tests/test_frontend.py | Frontend dosyaları ve arayüz kaynakları için temel kontroller. |
| postman/Otel_API.postman_collection.json | README'ye göre 59 istekten oluşan API koleksiyonu; rol token'ları ve senaryo akışları. |

## 12. Sonuç

Karadeniz Otel projesi; oda, misafir, rezervasyon, konaklama, ödeme ve temizlik süreçlerini ilişkisel bir veritabanı ve web arayüzü üzerinden yönetmek üzere tasarlanmıştır. MySQL tarafında tablolar, ilişkiler, kısıtlar, view'lar, stored procedure'ler ve trigger'lar; Flask tarafında REST API, katmanlı mimari ve rol bazlı erişim; frontend tarafında ise misafir, resepsiyon ve yönetici ekranları geliştirilmiştir.

Berra Atakan veritabanı tasarımı ve SQL çalışmalarının yanı sıra ortak arayüz yardımcıları, stil dosyası, HTML başlangıç dosyası, misafir ve yönetici ekranlarından sorumludur. Beyan Alalı Python backend katmanları, API ve güvenlik altyapısı ile uygulama yönlendirmesi, API istemcisi, giriş/kayıt ve resepsiyon ekranlarını geliştirmiştir. Bu bileşenlerin entegrasyonu sayesinde kullanıcı işlemleri arayüzden backend'e, oradan da veritabanına aktarılır.
