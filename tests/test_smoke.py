"""Veritabani gerektirmeyen testler: yetkilendirme, dogrulama, JWT, Swagger.

Calistirmak icin:  pytest -v
"""
import pytest
from flask_jwt_extended import create_access_token

from app import create_app
from app.entities import Kullanici
from app.repositories import KullaniciRepository
from app.services.auth_service import hash_password


@pytest.fixture()
def app():
    return create_app()


@pytest.fixture()
def client(app):
    return app.test_client()


def token_for(app, rol, misafir_id=None, personel_id=None):
    with app.app_context():
        return create_access_token(
            identity="1",
            additional_claims={
                "rol": rol, "kullanici_adi": "test",
                "misafir_id": misafir_id, "personel_id": personel_id,
            },
        )


def auth(app, rol, **kw):
    return {"Authorization": f"Bearer {token_for(app, rol, **kw)}"}


# ---------- Kimlik dogrulama ----------
def test_token_olmadan_401(client):
    r = client.get("/api/auth/me")
    assert r.status_code == 401
    assert "hata" in r.get_json()


def test_gecersiz_token_401(client):
    r = client.get("/api/auth/me", headers={"Authorization": "Bearer abc.def.ghi"})
    assert r.status_code == 401


def test_login_eksik_alan_400(client):
    r = client.post("/api/auth/login", json={"kullanici_adi": "x"})
    assert r.status_code == 400
    assert "sifre" in r.get_json()["hata"]


def test_login_json_yok_400(client):
    assert client.post("/api/auth/login").status_code == 400


def test_register_eksik_alan_400(client):
    r = client.post("/api/auth/register", json={"ad": "Ayse"})
    assert r.status_code == 400


def test_login_basarili_ve_yanlis_sifre(app, client, monkeypatch):
    k = Kullanici(
        kullanici_id=7, kullanici_adi="resepsiyon1", sifre_hash=hash_password("Otel1234!"),
        rol="resepsiyon", misafir_id=None, personel_id=2,
    )
    monkeypatch.setattr(KullaniciRepository, "find_by_username", lambda self, ad: k)

    ok = client.post("/api/auth/login", json={"kullanici_adi": "resepsiyon1", "sifre": "Otel1234!"})
    assert ok.status_code == 200
    body = ok.get_json()
    assert body["rol"] == "resepsiyon" and body["personel_id"] == 2 and body["access_token"]

    bad = client.post("/api/auth/login", json={"kullanici_adi": "resepsiyon1", "sifre": "yanlis"})
    assert bad.status_code == 401


def test_sahte_hash_ile_giris_olmaz(client, monkeypatch):
    # SQL dosyasindaki TEST_HASH_001 gibi degerlerle giris yapilamamali (500 degil 401)
    k = Kullanici(kullanici_id=1, kullanici_adi="a", sifre_hash="TEST_HASH_001", rol="misafir", misafir_id=1)
    monkeypatch.setattr(KullaniciRepository, "find_by_username", lambda self, ad: k)
    r = client.post("/api/auth/login", json={"kullanici_adi": "a", "sifre": "TEST_HASH_001"})
    assert r.status_code == 401


# ---------- Rol bazli yetkilendirme ----------
@pytest.mark.parametrize("path", [
    "/api/admin/rooms", "/api/admin/staff", "/api/admin/reports/monthly?yil=2026&ay=12",
    "/api/admin/logs", "/api/admin/users",
])
def test_misafir_yonetici_sayfalarina_giremez(app, client, path):
    assert client.get(path, headers=auth(app, "misafir", misafir_id=1)).status_code == 403


def test_resepsiyon_yonetici_sayfalarina_giremez(app, client):
    h = auth(app, "resepsiyon", personel_id=2)
    assert client.get("/api/admin/rooms", headers=h).status_code == 403
    assert client.delete("/api/admin/rooms/1", headers=h).status_code == 403


@pytest.mark.parametrize("path", ["/api/reception/today", "/api/reception/stays/active"])
def test_misafir_resepsiyon_sayfalarina_giremez(app, client, path):
    assert client.get(path, headers=auth(app, "misafir", misafir_id=1)).status_code == 403


def test_resepsiyon_check_in_sadece_personel(app, client):
    h = auth(app, "misafir", misafir_id=1)
    assert client.post("/api/reception/check-in", json={"rezervasyon_id": 1}, headers=h).status_code == 403


def test_resepsiyon_misafir_listesine_giremez(app, client):
    h = auth(app, "resepsiyon", personel_id=2)
    assert client.get("/api/reservations/my", headers=h).status_code == 403


def test_admin_token_olmadan_401(client):
    assert client.get("/api/admin/rooms").status_code == 401
    assert client.post("/api/reception/check-out", json={}).status_code == 401


# ---------- Girdi dogrulama (veritabanina gitmeden) ----------
def test_bos_oda_arama_eksik_parametre_400(app, client):
    r = client.get("/api/rooms/available?oda_tipi_id=1", headers=auth(app, "misafir", misafir_id=1))
    assert r.status_code == 400


def test_bos_oda_arama_gecersiz_tarih_400(app, client):
    r = client.get(
        "/api/rooms/available?oda_tipi_id=1&giris_tarihi=01.03.2027&cikis_tarihi=2027-03-04&kisi_sayisi=2",
        headers=auth(app, "misafir", misafir_id=1),
    )
    assert r.status_code == 400


def test_rezervasyon_gecmis_tarih_400(app, client):
    r = client.post(
        "/api/reservations",
        json={"oda_id": 1, "giris_tarihi": "2020-01-01", "cikis_tarihi": "2020-01-03", "kisi_sayisi": 2},
        headers=auth(app, "misafir", misafir_id=1),
    )
    assert r.status_code == 400


def test_rezervasyon_cikis_giristen_once_400(app, client):
    r = client.post(
        "/api/reservations",
        json={"oda_id": 1, "giris_tarihi": "2030-01-05", "cikis_tarihi": "2030-01-03", "kisi_sayisi": 2},
        headers=auth(app, "misafir", misafir_id=1),
    )
    assert r.status_code == 400


def test_check_out_gecersiz_odeme_turu_400(app, client):
    r = client.post(
        "/api/reception/check-out", json={"konaklama_id": 2, "odeme_turu": "bitcoin"},
        headers=auth(app, "resepsiyon", personel_id=2),
    )
    assert r.status_code == 400


# ---------- Swagger ----------
def test_swagger_tum_uc_noktalari_listeliyor(client):
    spec = client.get("/apispec_1.json").get_json()
    paths = spec["paths"]
    for p in [
        "/api/auth/login", "/api/auth/register", "/api/rooms/available", "/api/reservations",
        "/api/reception/check-in", "/api/reception/check-out", "/api/admin/rooms",
        "/api/admin/rooms/{record_id}", "/api/admin/reports/monthly",
    ]:
        assert p in paths, p
    assert "Bearer" in spec["securityDefinitions"]


def test_swagger_arayuzu_aciliyor(client):
    assert client.get("/apidocs/").status_code == 200


# ---------- JWT anahtari ----------
def test_jwt_anahtari_yoksa_rastgele_uretilir():
    from app.config import resolve_jwt_secret
    a, b = resolve_jwt_secret(None), resolve_jwt_secret("")
    assert len(a) == 64 and len(b) == 64 and a != b


def test_jwt_zayif_veya_ornek_anahtar_reddedilir():
    from app.config import resolve_jwt_secret
    ornek = "buraya-uzun-ve-rastgele-bir-metin-yazin-123456"
    assert resolve_jwt_secret(ornek) != ornek
    assert resolve_jwt_secret("kisa") != "kisa"


def test_jwt_guclu_anahtar_aynen_kullanilir():
    from app.config import resolve_jwt_secret
    guclu = "f3a9c1d27b8e4a6f90d1c2b3a4e5f60718293a4b5c6d7e8f"
    assert resolve_jwt_secret(guclu) == guclu


def test_uygulama_kodunda_sabit_varsayilan_anahtar_yok():
    import pathlib
    kod = pathlib.Path("app/config.py").read_text(encoding="utf-8")
    assert "gelistirme-icin-varsayilan" not in kod


# ---------- E-posta bildirimi ----------
DETAY = {
    "rezervasyon_id": 7, "misafir_adi": "Ayse Yilmaz", "eposta": "ayse@example.com",
    "oda_numarasi": "104", "oda_tipi": "Standart", "giris_tarihi": "2027-03-01",
    "cikis_tarihi": "2027-03-04", "kisi_sayisi": 2, "tahmini_toplam_tutar": 3600.0,
}


class SahteSMTP:
    gonderilenler = []

    def __init__(self, host, port, timeout=None):
        self.host, self.port = host, port

    def __enter__(self):
        return self

    def __exit__(self, *a):
        return False

    def starttls(self):
        self.tls = True

    def login(self, kullanici, sifre):
        self.kullanici = kullanici

    def send_message(self, msg):
        SahteSMTP.gonderilenler.append(msg)


def test_eposta_ayarli_degilse_gonderilmez():
    from app import notifications
    assert notifications.gonder(DETAY, {"SMTP_HOST": ""}) is False
    assert notifications.rezervasyon_onay_bildir(DETAY, {"SMTP_HOST": ""}) is None


def test_eposta_icerigi_ve_gonderimi(monkeypatch):
    from app import notifications
    SahteSMTP.gonderilenler.clear()
    monkeypatch.setattr(notifications.smtplib, "SMTP", SahteSMTP)
    ayar = {"SMTP_HOST": "smtp.test", "SMTP_PORT": 587, "SMTP_USER": "otel@test.com",
            "SMTP_PASSWORD": "x", "SMTP_FROM": "otel@test.com", "SMTP_USE_TLS": True}
    assert notifications.gonder(DETAY, ayar) is True
    msg = SahteSMTP.gonderilenler[0]
    assert msg["To"] == "ayse@example.com" and "onaylandi" in msg["Subject"]
    govde = msg.get_content()
    assert "104" in govde and "2027-03-01" in govde and "3600" in govde


def test_smtp_hatasi_rezervasyonu_bozmaz(monkeypatch):
    from app import notifications

    class Bozuk(SahteSMTP):
        def send_message(self, msg):
            raise OSError("baglanti yok")

    monkeypatch.setattr(notifications.smtplib, "SMTP", Bozuk)
    ayar = {"SMTP_HOST": "smtp.test", "SMTP_PORT": 587, "SMTP_USE_TLS": False}
    assert notifications.gonder(DETAY, ayar) is False  # istisna disari sizmaz
