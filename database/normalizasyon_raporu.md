## Veritabanı Normalizasyonu

### 1. Genel Bilgi

Otel Rezervasyon ve Konaklama Yönetim Sistemi veritabanı; veri tekrarını azaltmak, veri tutarlılığını sağlamak ve kayıt işlemlerini düzenli hale getirmek amacıyla ilişkisel veritabanı yaklaşımına göre tasarlanmıştır. Tablolar arasında birincil anahtarlar (`PRIMARY KEY`) ve yabancı anahtarlar (`FOREIGN KEY`) kullanılarak ilişkiler kurulmuştur. Misafir, oda, oda tipi, rezervasyon, konaklama, personel, ödeme ve ek hizmet gibi farklı varlıklar ayrı tablolarda tutulmuştur.

### 2. Birinci Normal Form (1NF)

Birinci normal form için her sütunda tek ve bölünemez (atomik) bir değer tutulması ve aynı tabloda tekrarlayan gruplar oluşturulmaması hedeflenmiştir:

* Misafir bilgileri `misafir` tablosunda ayrı alanlarda tutulur.

* Oda bilgileri `oda`, oda türlerine ait bilgiler `odatipi` tablosunda tutulur.

* Rezervasyon tarihleri ve rezervasyon durumu `rezervasyon` tablosunda ayrı sütunlardadır.

* Bir konaklamaya ait birden fazla ek hizmet, tekrar eden sütunlar açılmadan `konaklamahizmeti` tablosunda ayrı kayıtlar olarak saklanır.

Bu yapı, alanların tekil değerler taşımasını ve tekrarlayan sütun gruplarının oluşmamasını sağlar.

### 3. İkinci Normal Form (2NF)

İkinci normal form için tabloların 1NF'de olması ve anahtar olmayan alanların birincil anahtarın tamamına tam fonksiyonel bağımlı olması gerekir.

Veritabanındaki temel tablolarda tek sütunlu yapay birincil anahtarlar (`misafir_id`, `oda_id`, `rezervasyon_id`, `konaklama_id` vb.) kullanılarak kısmi bağımlılık önlenmiştir. Bir konaklama ile ek hizmet arasındaki çoktan-çoğa ilişki `konaklamahizmeti` ara tablosunda tutulur. Böylece hizmete ilişkin tanım bilgileri her konaklama kaydında tekrar edilmez; bağlantı tablosunda yalnızca konaklama, hizmet, adet ve o işleme ait uygulanan birim fiyat bilgileri birlikte saklanır.

### 4. Üçüncü Normal Form (3NF)

Üçüncü normal form için tabloların 2NF'de olması ve anahtar olmayan alanların birincil anahtar dışında başka bir anahtar olmayan alana bağımlı olmaması (geçişli bağımlılık bulunmaması) hedeflenmiştir. Bu amaçla farklı varlıklara ait bilgiler ayrı tablolara ayrılmıştır:

* `oda` tablosunda fiziksel oda bilgileri; `odatipi` tablosunda oda türü, kapasite ve temel fiyat bilgileri tutulur (`oda_id -> odatipi_id -> temel_fiyat` geçişli bağımlılığı önlenmiştir).

* `rezervasyon` tablosu misafir ve oda kayıtlarına yabancı anahtarlarla bağlanır; misafirin kişisel bilgileri rezervasyon tablosunda tekrar edilmez.

* `konaklama` tablosu rezervasyon ve giriş/çıkış işlemlerini gerçekleştiren personel ilişkilerini tutar.

* Personel ve misafir bilgileri kendi tablolarında saklanır.

* `ekhizmet` tablosunda genel hizmet tanımları, `konaklamahizmeti` tablosunda ise konaklama sırasında alınan hizmetler tutulur.

* Sezonluk fiyat bilgileri `sezonfiyati` tablosunda, oda türleriyle ilişkilendirilerek saklanır.

* Ödeme bilgileri `odeme` tablosunda konaklama kaydıyla ilişkilendirilir.

* Temizlik işlemleri `temizlikkaydi` tablosunda oda ve personel kayıtlarına bağlanır.

Bu ayrım sayesinde varlıklara ait tanımlayıcı bilgiler yalnızca ilgili tablolarda tutulur ve ilişkili tablolarda bu kayıtlara yabancı anahtarlar üzerinden erişilir.

### 5. İlişkisel Tasarımda Kullanılan Yapılar

Normalizasyonu desteklemek ve veri bütünlüğünü korumak için aşağıdaki kısıt ve yapılar kullanılmıştır:

* **`PRIMARY KEY`:** Tablolardaki kayıtların benzersiz olarak tanımlanmasını sağlar.

* **`FOREIGN KEY`:** Tablolar arasındaki ilişkileri kurar ve referans bütünlüğünü korur.

* **`UNIQUE`:** Oda numarası, oda tipi adı, kullanıcı adı ve benzeri alanlarda veri tekrarını engeller.

* **`CHECK`:** Kişi sayısı, tarih aralıkları, fiyat ve durum gibi alanlar için geçerli değer aralıklarını sınırlar.

* **Ara Tablo:** Konaklama ve ek hizmet arasındaki çoktan-çoğa (N:M) ilişki `konaklamahizmeti` tablosuyla yönetilir.

### 6. Sonuç

Veritabanı tasarımı, 1NF, 2NF ve 3NF ilkeleri dikkate alınarak oluşturulmuştur. Tabloların ayrıştırılması ve anahtar ilişkilerinin kurulmasıyla veri tekrarının azaltılması ve veri tutarlılığının sağlanması amaçlanmıştır.

> **Not:** Normalizasyon değerlendirmesi, iş kurallarına ve alanlar arasındaki gerçek fonksiyonel bağımlılıklara göre yapılır. Örneğin oda numarasından kat bilgisi her durumda kesin olarak türetilebiliyorsa (`oda_no -> kat`), `oda.kat` alanının ayrıca tutulup tutulmaması iş kurallarına göre yeniden değerlendirilebilir.

### 7. ER Diyagramı

Projenin varlıkları, birincil/yabancı anahtarları ve tablo ilişkileri ER diyagramında gösterilmiştir. ER diyagramı proje deposundaki `ER_Diagrami.png` dosyasıyla birlikte sunulmaktadır.