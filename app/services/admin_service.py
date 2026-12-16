"""Yonetici: oda, oda tipi, sezon fiyati, ek hizmet, personel CRUD + raporlar."""
from .. import db
from ..errors import ApiError
from ..repositories import (
    EkHizmetRepository, KonaklamaRepository, KullaniciRepository, OdaRepository,
    OdaTipiRepository, PersonelRepository, RaporRepository, RezervasyonRepository,
    SezonFiyatiRepository,
)
from ..utils import parse_date, parse_int, require_fields
from .auth_service import MIN_SIFRE, hash_password

ODA_DURUMLARI = ("bos", "dolu", "temizlikte", "bakimda")
PERSONEL_GOREVLERI = ("resepsiyon", "kat_gorevlisi", "yonetici")


class CrudService:
    """Tek bir tablo icin liste / getir / ekle / guncelle / sil islemleri."""

    def __init__(self, repo, label, validate=None):
        self.repo = repo
        self.label = label
        self.validate = validate

    def list(self):
        return [e.to_dict() for e in self.repo.find_all()]

    def get(self, record_id):
        e = self.repo.find_by_id(record_id)
        if e is None:
            raise ApiError(f"{self.label} bulunamadi.", 404)
        return e.to_dict()

    def create(self, data):
        require_fields(data, self.repo.entity.REQUIRED)
        if self.validate:
            self.validate(data)
        new_id = self.repo.insert(data)
        db.commit()
        return self.get(new_id)

    def update(self, record_id, data):
        self.get(record_id)  # yoksa 404
        if self.validate:
            self.validate(data)
        self.repo.update(record_id, data)
        db.commit()
        return self.get(record_id)

    def delete(self, record_id):
        self.get(record_id)  # yoksa 404
        self.repo.delete(record_id)  # baska tabloda kullaniliyorsa 409 doner
        db.commit()
        return {"mesaj": f"{self.label} silindi.", "id": record_id}


# ---------- Dogrulama kurallari ----------
def _validate_oda(data):
    if "durum" in data and data["durum"] not in ODA_DURUMLARI:
        raise ApiError("durum: " + ", ".join(ODA_DURUMLARI), 400)


def _validate_personel(data):
    if "gorev" in data and data["gorev"] not in PERSONEL_GOREVLERI:
        raise ApiError("gorev: " + ", ".join(PERSONEL_GOREVLERI), 400)
    if "ise_giris_tarihi" in data:
        data["ise_giris_tarihi"] = parse_date(data["ise_giris_tarihi"], "ise_giris_tarihi")


def _validate_sezon(data):
    for alan in ("baslangic_tarihi", "bitis_tarihi"):
        if alan in data:
            data[alan] = parse_date(data[alan], alan)
    if "baslangic_tarihi" in data and "bitis_tarihi" in data:
        if data["bitis_tarihi"] <= data["baslangic_tarihi"]:
            raise ApiError("bitis_tarihi baslangic_tarihi'nden sonra olmali.", 400)


def _validate_fiyat(alan):
    def check(data):
        if alan in data:
            try:
                if float(data[alan]) < 0:
                    raise ValueError
            except (ValueError, TypeError):
                raise ApiError(f"{alan} negatif olmayan bir sayi olmali.", 400)
    return check


def _validate_oda_tipi(data):
    _validate_fiyat("temel_fiyat")(data)
    if "kapasite" in data and parse_int(data["kapasite"], "kapasite") < 1:
        raise ApiError("kapasite en az 1 olmali.", 400)


class AdminService:
    def __init__(self):
        self.resources = {
            "room-types": CrudService(OdaTipiRepository(), "Oda tipi", _validate_oda_tipi),
            "rooms": CrudService(OdaRepository(), "Oda", _validate_oda),
            "season-prices": CrudService(SezonFiyatiRepository(), "Sezon fiyati", _validate_sezon),
            "extra-services": CrudService(
                EkHizmetRepository(), "Ek hizmet", _validate_fiyat("birim_fiyat")
            ),
            "staff": CrudService(PersonelRepository(), "Personel", _validate_personel),
        }
        self.personeller = PersonelRepository()
        self.kullanicilar = KullaniciRepository()
        self.rezervasyonlar = RezervasyonRepository()
        self.konaklamalar = KonaklamaRepository()
        self.raporlar = RaporRepository()

    # ---------- Kullanici hesabi (personel icin) ----------
    def list_users(self):
        return self.kullanicilar.list_with_owner()

    def create_staff_account(self, data):
        require_fields(data, ["kullanici_adi", "sifre", "rol", "personel_id"])
        rol = data["rol"]
        if rol not in ("resepsiyon", "yonetici"):
            raise ApiError("rol 'resepsiyon' veya 'yonetici' olmali.", 400)
        if len(str(data["sifre"])) < MIN_SIFRE:
            raise ApiError(f"Sifre en az {MIN_SIFRE} karakter olmali.", 400)

        personel = self.personeller.find_by_id(parse_int(data["personel_id"], "personel_id"))
        if personel is None:
            raise ApiError("Personel bulunamadi.", 404)
        if personel.gorev != rol:
            raise ApiError(f"Personelin gorevi '{personel.gorev}', rol ile uyusmuyor.", 400)
        if self.kullanicilar.username_exists(data["kullanici_adi"]):
            raise ApiError("Bu kullanici adi zaten alinmis.", 409)

        yeni_id = self.kullanicilar.insert(
            {
                "kullanici_adi": str(data["kullanici_adi"]).strip(),
                "sifre_hash": hash_password(str(data["sifre"])),
                "rol": rol,
                "personel_id": personel.personel_id,
            }
        )
        db.commit()
        return self.kullanicilar.find_by_id(yeni_id).to_dict()

    # ---------- Raporlar ----------
    def monthly_report(self, yil, ay):
        yil, ay = parse_int(yil, "yil"), parse_int(ay, "ay")
        return self.raporlar.monthly(yil, ay)

    def yearly_report(self, yil):
        """12 ayin raporu (grafik cizmek icin)."""
        yil = parse_int(yil, "yil")
        return [self.raporlar.monthly(yil, ay) for ay in range(1, 13)]

    def reservations(self, durum=None):
        return self.rezervasyonlar.all_detail(durum)

    def stays(self):
        return self.konaklamalar.all_stays()

    def logs(self, limit, tablo_adi=None):
        limit = max(1, min(parse_int(limit, "limit"), 500))
        return self.raporlar.logs(limit, tablo_adi)
