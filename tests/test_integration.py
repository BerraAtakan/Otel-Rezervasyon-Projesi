"""Gercek MySQL veritabani ile calisan testler (TRIGGER, PROSEDUR, VIEW, TRANSACTION).

On kosullar:
  1. database/otel_rezervasyon.sql   import edilmis olmali
  2. database/duzeltmeler.sql        calistirilmis olmali
  3. python set_passwords.py         calistirilmis olmali (test sifresi: Otel1234!)
  4. .env dosyasinda DB bilgileri dogru olmali

Veritabani hazir degilse testler otomatik ATLANIR (skip).

TEST IZOLASYONU: Testler kendi actigi kayitlari kullanir. Test oturumu bittiginde
olusturulan tum kayitlar silinir, oda durumlari ve AUTO_INCREMENT sayaclari eski haline
getirilir; yani testleri istediginiz kadar tekrar calistirabilirsiniz.
"""
from datetime import date, timedelta

import pymysql
import pytest

from app import create_app
from app.config import Config


def _baglan(autocommit=True):
    return pymysql.connect(
        host=Config.DB_HOST, port=Config.DB_PORT, user=Config.DB_USER,
        password=Config.DB_PASSWORD, database=Config.DB_NAME, charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor, autocommit=autocommit,
    )


def _db_ready():
    try:
        conn = _baglan()
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) AS n FROM kullanici WHERE sifre_hash LIKE 'pbkdf2:%'")
            sifreler = cur.fetchone()["n"] > 0
            cur.execute("SELECT COUNT(*) AS n FROM information_schema.triggers "
                        "WHERE trigger_schema = DATABASE() AND trigger_name = 'trg_sezon_cakisma'")
            yama = cur.fetchone()["n"] > 0
        conn.close()
        return sifreler and yama
    except pymysql.err.MySQLError:
        return False


pytestmark = pytest.mark.skipif(
    not _db_ready(),
    reason="MySQL yok / set_passwords.py veya database/duzeltmeler.sql calistirilmamis",
)

# Temizlenecek tablolar: (tablo, id sutunu), silme sirasi = bagimlilik sirasi (once cocuklar)
_TEMIZLIK = [
    ("odeme", "odeme_id"), ("konaklamahizmeti", "konaklama_hizmet_id"),
    ("konaklama", "konaklama_id"), ("temizlikkaydi", "temizlik_id"),
    ("rezervasyon", "rezervasyon_id"), ("kullanici", "kullanici_id"),
    ("misafir", "misafir_id"), ("sezonfiyati", "sezon_fiyati_id"),
    ("islemlog", "log_id"),  # en sonda: silme TRIGGER'lari da log yazar
]


@pytest.fixture(scope="module", autouse=True)
def veritabani_izolasyonu():
    """Testten once durumu kaydeder, testten sonra eski haline getirir."""
    conn = _baglan()
    with conn.cursor() as cur:
        cur.execute("SET SESSION information_schema_stats_expiry = 0")
        baslangic = {}
        for tablo, kolon in _TEMIZLIK:
            cur.execute(f"SELECT COALESCE(MAX({kolon}), 0) AS m FROM {tablo}")
            baslangic[tablo] = cur.fetchone()["m"]
        cur.execute("SELECT table_name AS t, AUTO_INCREMENT AS a FROM information_schema.tables "
                    "WHERE table_schema = DATABASE()")
        sayaclar = {r["t"].lower(): r["a"] for r in cur.fetchall()}
        cur.execute("SELECT oda_id, durum FROM oda")
        odalar = cur.fetchall()
    yield
    with conn.cursor() as cur:
        for tablo, kolon in _TEMIZLIK:
            cur.execute(f"DELETE FROM {tablo} WHERE {kolon} > %s", (baslangic[tablo],))
        for tablo, _ in _TEMIZLIK:
            if sayaclar.get(tablo):
                cur.execute(f"ALTER TABLE {tablo} AUTO_INCREMENT = {int(sayaclar[tablo])}")
        for o in odalar:
            cur.execute("UPDATE oda SET durum = %s WHERE oda_id = %s", (o["durum"], o["oda_id"]))
        # Testlerin actigi odalar (admin testi) zaten kendi icinde silinir
    conn.close()


@pytest.fixture(scope="module")
def sql():
    conn = _baglan()

    def calistir(sorgu, args=()):
        with conn.cursor() as cur:
            cur.execute(sorgu, args)
            return cur.fetchall()

    yield calistir
    conn.close()


@pytest.fixture(scope="module")
def client():
    return create_app().test_client()


def login(client, kullanici):
    r = client.post("/api/auth/login", json={"kullanici_adi": kullanici, "sifre": "Otel1234!"})
    assert r.status_code == 200, r.get_json()
    return {"Authorization": "Bearer " + r.get_json()["access_token"]}


@pytest.fixture(scope="module")
def misafir(client):
    return login(client, "ahmet.yilmaz")


@pytest.fixture(scope="module")
def resepsiyon(client):
    return login(client, "resepsiyon1")


@pytest.fixture(scope="module")
def yonetici(client):
    return login(client, "yonetici")


# ---------------- Yardimcilar ----------------
def bos_gelecek_aralik(client, headers, oda_tipi_id=1, oda_id=None):
    """Uzak gelecekte bos bir oda ve musait bir tarih araligi bulur (oda_id verilirse o oda icin)."""
    baslangic = date.today() + timedelta(days=400)
    for kayma in range(0, 600, 5):
        giris = baslangic + timedelta(days=kayma)
        cikis = giris + timedelta(days=2)
        r = client.get(
            f"/api/rooms/available?oda_tipi_id={oda_tipi_id}&giris_tarihi={giris}"
            f"&cikis_tarihi={cikis}&kisi_sayisi=2", headers=headers)
        uygun = [o for o in (r.get_json() if r.status_code == 200 else [])
                 if oda_id is None or o["oda_id"] == oda_id]
        if uygun:
            return uygun[0], giris, cikis
    pytest.skip("Bos oda bulunamadi")


def bugun_musait_oda(client, headers, oda_tipi_id=1):
    """Bugun baslayan, durumu 'bos' olan musait bir oda doner.

    Ornek veri tarihe bagli oldugundan once 3, sonra 2, sonra 1 gecelik pencere denenir;
    bulunan gece sayisi sonuc sozlugunde "_gece" anahtariyla verilir."""
    bugun = date.today()
    for gece in (3, 2, 1):
        r = client.get(
            f"/api/rooms/available?oda_tipi_id={oda_tipi_id}&giris_tarihi={bugun}"
            f"&cikis_tarihi={bugun + timedelta(days=gece)}&kisi_sayisi=2", headers=headers)
        adaylar = [o for o in r.get_json() if o["durum"] == "bos"]
        if adaylar:
            return dict(adaylar[0], _gece=gece)
    pytest.skip("Bugun icin 'bos' durumda musait oda yok")


def rezervasyon_yap(client, headers, oda_id, giris, cikis, kisi=2):
    r = client.post("/api/reservations", headers=headers, json={
        "oda_id": oda_id, "giris_tarihi": str(giris),
        "cikis_tarihi": str(cikis), "kisi_sayisi": kisi})
    assert r.status_code == 201, r.get_json()
    return r.get_json()["rezervasyon_id"]


def aktif_konaklama_olustur(client, misafir, resepsiyon, sql, gecmis_gun=3):
    """Bugun baslayan rezervasyon + check-in yapar, giris zamanini 'gecmis_gun' gun geriye alir
    (ayni gun check-out kurali yuzunden ve gece sayisini belirlemek icin test kurulumu)."""
    oda = bugun_musait_oda(client, misafir)
    bugun = date.today()
    rez = rezervasyon_yap(client, misafir, oda["oda_id"], bugun, bugun + timedelta(days=oda["_gece"]))
    r = client.post("/api/reception/check-in", json={"rezervasyon_id": rez}, headers=resepsiyon)
    assert r.status_code == 201, r.get_json()
    konaklama = r.get_json()["konaklama"]["konaklama_id"]
    sql("UPDATE konaklama SET gercek_giris = NOW() - INTERVAL %s DAY WHERE konaklama_id = %s",
        (gecmis_gun, konaklama))
    return oda, rez, konaklama


# ---------------- Katalog / giris ----------------
def test_saglik_ve_duzeltmeler_uygulanmis(client):
    r = client.get("/api/health")
    govde = r.get_json()
    assert r.status_code == 200 and govde["veritabani"] == "baglanti basarili"
    assert govde["sql_duzeltmeleri"] is True


def test_oda_tipleri_turkce_karakter(client):
    tipler = client.get("/api/room-types").get_json()
    assert len(tipler) >= 3
    assert any("özellik" in (t["aciklama"] or "") for t in tipler)


def test_yanlis_sifre(client):
    r = client.post("/api/auth/login", json={"kullanici_adi": "yonetici", "sifre": "yanlis"})
    assert r.status_code == 401


def test_kayit_ve_giris(client):
    ek = date.today().strftime("%H%M%S") + "x"
    r = client.post("/api/auth/register", json={
        "ad": "Test", "soyad": "Kisi", "tc_pasaport_no": "T" + ek,
        "kullanici_adi": "test" + ek, "sifre": "Sifre123"})
    assert r.status_code == 201
    r2 = client.post("/api/auth/login", json={"kullanici_adi": "test" + ek, "sifre": "Sifre123"})
    assert r2.status_code == 200 and r2.get_json()["rol"] == "misafir"


# ---------------- Rezervasyon: prosedur + TRIGGER ----------------
def test_rezervasyon_olustur_cakisma_ve_iptal(client, misafir):
    oda, giris, cikis = bos_gelecek_aralik(client, misafir)
    govde = {"oda_id": oda["oda_id"], "giris_tarihi": str(giris),
             "cikis_tarihi": str(cikis), "kisi_sayisi": 2}

    ilk = client.post("/api/reservations", json=govde, headers=misafir)
    assert ilk.status_code == 201
    rez_id = ilk.get_json()["rezervasyon_id"]

    # Ayni oda ayni tarih: veritabani TRIGGER'i engellemeli -> 409
    ikinci = client.post("/api/reservations", json=govde, headers=misafir)
    assert ikinci.status_code == 409
    assert "rezerve edilmis" in ikinci.get_json()["hata"]

    benim = client.get("/api/reservations/my", headers=misafir).get_json()
    assert rez_id in [x["rezervasyon_id"] for x in benim]

    assert client.delete(f"/api/reservations/{rez_id}", headers=misafir).status_code == 200
    assert client.delete(f"/api/reservations/{rez_id}", headers=misafir).status_code == 409
    yeniden = client.post("/api/reservations", json=govde, headers=misafir)
    assert yeniden.status_code == 201  # iptal edilince tarih tekrar alinabilir


def test_kapasite_asimi(client, misafir):
    oda, giris, cikis = bos_gelecek_aralik(client, misafir)
    r = client.post("/api/reservations", headers=misafir, json={
        "oda_id": oda["oda_id"], "giris_tarihi": str(giris),
        "cikis_tarihi": str(cikis), "kisi_sayisi": 9})
    assert r.status_code == 400 and "kapasite" in r.get_json()["hata"].lower()


def test_baska_misafirin_rezervasyonu_iptal_edilemez(client, misafir):
    baska = login(client, "mehmet.demir")
    oda, giris, cikis = bos_gelecek_aralik(client, misafir, oda_tipi_id=2)
    rez = rezervasyon_yap(client, misafir, oda["oda_id"], giris, cikis)
    assert client.delete(f"/api/reservations/{rez}", headers=baska).status_code == 403


def test_bos_oda_arama_prosedur_hatasi(client, misafir):
    r = client.get("/api/rooms/available?oda_tipi_id=99&giris_tarihi=2030-01-01"
                   "&cikis_tarihi=2030-01-03&kisi_sayisi=2", headers=misafir)
    assert r.status_code == 400 and "oda tipi" in r.get_json()["hata"].lower()


def test_temizlikteki_oda_bugun_icin_rezerve_edilemez_ileri_tarih_edilebilir(
        client, misafir, sql):
    oda = bugun_musait_oda(client, misafir, oda_tipi_id=2)
    # Not: sp_bos_oda_ara temizlikteki odalari hic listelemez; bu yuzden ileri tarih
    # once (oda hala 'bos' iken) bulunur, sonra oda 'temizlikte' yapilir.
    _, giris, cikis = bos_gelecek_aralik(client, misafir, oda_tipi_id=2, oda_id=oda["oda_id"])
    sql("UPDATE oda SET durum = 'temizlikte' WHERE oda_id = %s", (oda["oda_id"],))
    bugun = date.today()
    r = client.post("/api/reservations", headers=misafir, json={
        "oda_id": oda["oda_id"], "giris_tarihi": str(bugun),
        "cikis_tarihi": str(bugun + timedelta(days=1)), "kisi_sayisi": 2})
    assert r.status_code == 409 and "temizlikte" in r.get_json()["hata"]

    ileri = client.post("/api/reservations", headers=misafir, json={
        "oda_id": oda["oda_id"], "giris_tarihi": str(giris),
        "cikis_tarihi": str(cikis), "kisi_sayisi": 2})
    assert ileri.status_code == 201


def test_bakimdaki_oda_rezerve_edilemez(client, misafir, sql):
    oda = bugun_musait_oda(client, misafir, oda_tipi_id=3)
    sql("UPDATE oda SET durum = 'bakimda' WHERE oda_id = %s", (oda["oda_id"],))
    _, giris, cikis = bos_gelecek_aralik(client, misafir, oda_tipi_id=3)
    r = client.post("/api/reservations", headers=misafir, json={
        "oda_id": oda["oda_id"], "giris_tarihi": str(giris),
        "cikis_tarihi": str(cikis), "kisi_sayisi": 2})
    assert r.status_code == 409 and "bakimda" in r.get_json()["hata"]


# ---------------- Check-in kurallari (duzeltmeler.sql) ----------------
def test_check_in_tarih_gelmeden_yapilamaz(client, misafir, resepsiyon):
    oda, giris, cikis = bos_gelecek_aralik(client, misafir)
    rez = rezervasyon_yap(client, misafir, oda["oda_id"], giris, cikis)
    r = client.post("/api/reception/check-in", json={"rezervasyon_id": rez}, headers=resepsiyon)
    assert r.status_code == 400 and "henuz gelmedi" in r.get_json()["hata"]


def test_check_in_iki_kez_yapilamaz(client, misafir, resepsiyon, sql):
    oda = bugun_musait_oda(client, misafir, oda_tipi_id=2)
    bugun = date.today()
    rez = rezervasyon_yap(client, misafir, oda["oda_id"], bugun, bugun + timedelta(days=oda["_gece"]))
    ilk = client.post("/api/reception/check-in", json={"rezervasyon_id": rez}, headers=resepsiyon)
    assert ilk.status_code == 201
    assert sql("SELECT durum FROM oda WHERE oda_id = %s", (oda["oda_id"],))[0]["durum"] == "dolu"
    ikinci = client.post("/api/reception/check-in", json={"rezervasyon_id": rez},
                         headers=resepsiyon)
    assert ikinci.status_code == 409


def test_check_in_oda_hazir_degilse_yapilamaz(client, misafir, resepsiyon, sql):
    oda = bugun_musait_oda(client, misafir, oda_tipi_id=3)
    bugun = date.today()
    rez = rezervasyon_yap(client, misafir, oda["oda_id"], bugun, bugun + timedelta(days=oda["_gece"]))
    sql("UPDATE oda SET durum = 'temizlikte' WHERE oda_id = %s", (oda["oda_id"],))
    r = client.post("/api/reception/check-in", json={"rezervasyon_id": rez}, headers=resepsiyon)
    assert r.status_code == 400 and "hazir degil" in r.get_json()["hata"]


# ---------------- Check-out: basarili tam akis ----------------
def test_check_out_tam_akis(client, misafir, resepsiyon, sql):
    oda, rez, konaklama = aktif_konaklama_olustur(client, misafir, resepsiyon, sql, gecmis_gun=3)

    # Ek hizmetler: 2 x Kahvalti(350) + 1 x Spa(800) = 1500
    assert client.post(f"/api/reception/stays/{konaklama}/services", headers=resepsiyon,
                       json={"hizmet_id": 1, "adet": 2}).status_code == 201
    assert client.post(f"/api/reception/stays/{konaklama}/services", headers=resepsiyon,
                       json={"hizmet_id": 2, "adet": 1}).status_code == 201

    r = client.post("/api/reception/check-out", headers=resepsiyon,
                    json={"konaklama_id": konaklama, "odeme_turu": "kart"})
    assert r.status_code == 200, r.get_json()
    hesap = r.get_json()["hesap_dokumu"]

    # Beklenen oda ucreti: her gece icin o geceye ait sezon fiyati toplanir
    beklenen = 0
    for gun in range(3, 0, -1):
        gece = date.today() - timedelta(days=gun)
        beklenen += float(sql(
            "SELECT gecelik_fiyat AS f FROM sezonfiyati WHERE oda_tipi_id = 1 "
            "AND %s BETWEEN baslangic_tarihi AND bitis_tarihi", (gece,))[0]["f"])
    assert hesap["gece_sayisi"] == 3
    assert hesap["konaklama_ucreti"] == beklenen
    assert hesap["ek_hizmet_ucreti"] == 1500.0
    assert hesap["toplam_tutar"] == beklenen + 1500.0

    # Veritabani durumu: odeme yazildi, konaklama kapandi, oda 'temizlikte', rezervasyon 'tamamlandi'
    odeme = sql("SELECT tutar, odeme_turu FROM odeme WHERE konaklama_id = %s", (konaklama,))
    assert len(odeme) == 1 and float(odeme[0]["tutar"]) == beklenen + 1500.0
    assert odeme[0]["odeme_turu"] == "kart"
    assert sql("SELECT gercek_cikis FROM konaklama WHERE konaklama_id = %s",
               (konaklama,))[0]["gercek_cikis"] is not None
    assert sql("SELECT durum FROM oda WHERE oda_id = %s", (oda["oda_id"],))[0]["durum"] == "temizlikte"
    assert sql("SELECT durum FROM rezervasyon WHERE rezervasyon_id = %s",
               (rez,))[0]["durum"] == "tamamlandi"

    # Odeme INSERT'i TRIGGER ile IslemLog'a yazilmis olmali
    log = sql("SELECT islem_turu FROM islemlog WHERE tablo_adi = 'odeme' AND kayit_id = "
              "(SELECT odeme_id FROM odeme WHERE konaklama_id = %s)", (konaklama,))
    assert log and log[0]["islem_turu"] == "INSERT"

    # Ikinci check-out reddedilir; tamamlanmis rezervasyon iptal edilemez
    assert client.post("/api/reception/check-out", headers=resepsiyon,
                       json={"konaklama_id": konaklama, "odeme_turu": "kart"}).status_code == 409
    assert client.delete(f"/api/reservations/{rez}", headers=misafir).status_code == 409

    # Temizlik tamamlaninca TRIGGER odayi 'bos' yapar
    t = client.post("/api/reception/cleaning", headers=resepsiyon,
                    json={"oda_id": oda["oda_id"], "personel_id": 5})
    assert t.status_code == 201 and t.get_json()["oda"]["durum"] == "bos"

    # Tutar sorgulama prosedurunun sonucu odeme ile ayni
    toplam = client.get(f"/api/reception/stays/{konaklama}/total", headers=resepsiyon).get_json()
    assert toplam["toplam_tutar"] == beklenen + 1500.0


# ---------------- Check-out: ROLLBACK kaniti ----------------
def test_check_out_rollback_gecersiz_odeme_turu(client, misafir, resepsiyon, sql):
    """Prosedurun SON adimi (odeme INSERT) hata verince onceki TUM adimlar geri alinmali:
    konaklama kapatma, rezervasyonu tamamlama ve TRIGGER'in oda durumunu degistirmesi."""
    oda, rez, konaklama = aktif_konaklama_olustur(client, misafir, resepsiyon, sql)
    odeme_once = sql("SELECT COUNT(*) AS n FROM odeme")[0]["n"]

    with pytest.raises(pymysql.err.MySQLError) as hata:
        sql("CALL sp_misafir_cikis(%s, %s, %s)", (konaklama, 2, "bitcoin"))
    assert hata.value.args[0] == 3819  # chk_odeme_turu CHECK kisiti ihlali

    k = sql("SELECT gercek_cikis, cikis_personel_id FROM konaklama WHERE konaklama_id = %s",
            (konaklama,))[0]
    assert k["gercek_cikis"] is None and k["cikis_personel_id"] is None   # UPDATE geri alindi
    assert sql("SELECT durum FROM rezervasyon WHERE rezervasyon_id = %s",
               (rez,))[0]["durum"] == "onayli"                              # rezervasyon geri alindi
    assert sql("SELECT durum FROM oda WHERE oda_id = %s",
               (oda["oda_id"],))[0]["durum"] == "dolu"                      # TRIGGER etkisi geri alindi
    assert sql("SELECT COUNT(*) AS n FROM odeme")[0]["n"] == odeme_once     # odeme yok


def test_check_out_sezon_fiyati_yoksa_islem_yapilmaz(client, misafir, resepsiyon, sql):
    oda, rez, konaklama = aktif_konaklama_olustur(client, misafir, resepsiyon, sql)
    # Giris tarihini sezon fiyatlarinin basladigi tarihten 5 gun oncesine al: o geceler icin fiyat yok
    sql("UPDATE konaklama SET gercek_giris = "
        "(SELECT MIN(baslangic_tarihi) FROM sezonfiyati) - INTERVAL 5 DAY WHERE konaklama_id = %s",
        (konaklama,))
    r = client.post("/api/reception/check-out", headers=resepsiyon,
                    json={"konaklama_id": konaklama, "odeme_turu": "nakit"})
    assert r.status_code == 400 and "sezon fiyati" in r.get_json()["hata"]
    assert sql("SELECT gercek_cikis FROM konaklama WHERE konaklama_id = %s",
               (konaklama,))[0]["gercek_cikis"] is None
    assert sql("SELECT COUNT(*) AS n FROM odeme WHERE konaklama_id = %s",
               (konaklama,))[0]["n"] == 0


def test_ayni_gun_check_out_reddedilir(client, misafir, resepsiyon, sql):
    oda, rez, konaklama = aktif_konaklama_olustur(client, misafir, resepsiyon, sql, gecmis_gun=0)
    r = client.post("/api/reception/check-out", headers=resepsiyon,
                    json={"konaklama_id": konaklama, "odeme_turu": "nakit"})
    assert r.status_code == 400 and "Gecersiz konaklama tarihleri" in r.get_json()["hata"]


def test_olmayan_konaklama_404(client, resepsiyon):
    r = client.post("/api/reception/check-out", headers=resepsiyon,
                    json={"konaklama_id": 999999, "odeme_turu": "nakit"})
    assert r.status_code == 404


# ---------------- Resepsiyon: VIEW'lar ----------------
@pytest.mark.parametrize("yol", [
    "/api/reception/today", "/api/reception/reservations", "/api/reception/stays/active",
    "/api/reception/rooms/status",
])
def test_resepsiyon_listeleri(client, resepsiyon, yol):
    r = client.get(yol, headers=resepsiyon)
    assert r.status_code == 200 and isinstance(r.get_json(), list)


# ---------------- Yonetici ----------------
def test_rapor(client, yonetici):
    r = client.get("/api/admin/reports/monthly?yil=2026&ay=12", headers=yonetici)
    assert r.status_code == 200
    assert {"toplam_oda", "dolu_oda_gece", "doluluk_orani", "toplam_gelir"} <= set(r.get_json())
    assert client.get("/api/admin/reports/monthly?yil=2026&ay=13",
                      headers=yonetici).status_code == 400


def test_yillik_rapor_12_ay(client, yonetici):
    assert len(client.get("/api/admin/reports/yearly?yil=2026", headers=yonetici).get_json()) == 12


def test_log_trigger_kayitlari(client, yonetici):
    logs = client.get("/api/admin/logs?limit=5", headers=yonetici).get_json()
    assert logs and logs[0]["islem_turu"] in ("INSERT", "UPDATE", "DELETE")
    assert isinstance(logs[0]["yeni_deger"], (dict, type(None)))


def test_admin_oda_crud(client, yonetici):
    numara = "T" + date.today().strftime("%S%f")[:6]
    yeni = client.post("/api/admin/rooms", headers=yonetici,
                       json={"oda_numarasi": numara, "kat": 9, "oda_tipi_id": 1})
    assert yeni.status_code == 201
    oda_id = yeni.get_json()["oda_id"]
    assert client.post("/api/admin/rooms", headers=yonetici,
                       json={"oda_numarasi": numara, "kat": 9, "oda_tipi_id": 1}).status_code == 409
    guncel = client.put(f"/api/admin/rooms/{oda_id}", headers=yonetici, json={"durum": "bakimda"})
    assert guncel.get_json()["durum"] == "bakimda"
    assert client.put(f"/api/admin/rooms/{oda_id}", headers=yonetici,
                      json={"durum": "uzayda"}).status_code == 400
    assert client.delete(f"/api/admin/rooms/{oda_id}", headers=yonetici).status_code == 200
    assert client.get(f"/api/admin/rooms/{oda_id}", headers=yonetici).status_code == 404
    assert client.delete("/api/admin/rooms/1", headers=yonetici).status_code == 409


def test_sezon_fiyati_cakisan_tarih_reddedilir(client, yonetici):
    # 2027-01-01 .. 2027-03-31 araligi zaten tanimli: cakisan kayit 409 olmali
    cakisan = client.post("/api/admin/season-prices", headers=yonetici, json={
        "oda_tipi_id": 1, "baslangic_tarihi": "2027-03-15",
        "bitis_tarihi": "2027-04-15", "gecelik_fiyat": 999})
    assert cakisan.status_code == 409 and "cakisiyor" in cakisan.get_json()["hata"]

    # Cakismayan aralik kabul edilir
    yeni = client.post("/api/admin/season-prices", headers=yonetici, json={
        "oda_tipi_id": 1, "baslangic_tarihi": "2031-01-01",
        "bitis_tarihi": "2031-03-31", "gecelik_fiyat": 1300})
    assert yeni.status_code == 201
    sid = yeni.get_json()["sezon_fiyati_id"]

    # Guncelleme ile mevcut bir sezonla cakisma da engellenir
    guncel = client.put(f"/api/admin/season-prices/{sid}", headers=yonetici, json={
        "baslangic_tarihi": "2027-03-01", "bitis_tarihi": "2027-03-10"})
    assert guncel.status_code == 409
    assert client.delete(f"/api/admin/season-prices/{sid}", headers=yonetici).status_code == 200


# ---------------- Es zamanli istekler / sinirlar ----------------
def test_es_zamanli_rezervasyon_tek_kayit_olusturur(client, misafir, sql):
    """Ayni oda ve tarih icin 10 istek ayni anda gelirse sadece biri basarili olmali;
    cift rezervasyon olmamali ve hicbir istek 5xx (deadlock vb.) ile bitmemeli."""
    import threading
    oda, giris, cikis = bos_gelecek_aralik(client, misafir, oda_tipi_id=2)
    govde = {"oda_id": oda["oda_id"], "giris_tarihi": str(giris),
             "cikis_tarihi": str(cikis), "kisi_sayisi": 2}
    sonuclar, bariyer = [], threading.Barrier(10)

    def istek():
        c = create_app().test_client()  # her thread kendi istemcisini kullanir
        h = login(c, "ahmet.yilmaz")
        bariyer.wait()
        sonuclar.append(c.post("/api/reservations", json=govde, headers=h).status_code)

    threads = [threading.Thread(target=istek) for _ in range(10)]
    [t.start() for t in threads]
    [t.join() for t in threads]

    assert sonuclar.count(201) == 1, sonuclar
    assert all(s in (201, 409) for s in sonuclar), sonuclar
    n = sql("SELECT COUNT(*) AS n FROM rezervasyon WHERE oda_id = %s AND giris_tarihi = %s "
            "AND durum <> 'iptal'", (oda["oda_id"], str(giris)))[0]["n"]
    assert n == 1


def test_cok_uzun_rezervasyon_ve_arama_reddedilir(client, misafir):
    oda, giris, _ = bos_gelecek_aralik(client, misafir)
    uzun_cikis = giris + timedelta(days=400)
    r = client.post("/api/reservations", headers=misafir, json={
        "oda_id": oda["oda_id"], "giris_tarihi": str(giris),
        "cikis_tarihi": str(uzun_cikis), "kisi_sayisi": 2})
    assert r.status_code == 400 and "365" in r.get_json()["hata"]
    a = client.get(f"/api/rooms/available?oda_tipi_id=1&giris_tarihi={giris}"
                   f"&cikis_tarihi={uzun_cikis}&kisi_sayisi=2", headers=misafir)
    assert a.status_code == 400
