"""Kayit ve giris islemleri (JWT uretimi)."""
from flask_jwt_extended import create_access_token
from werkzeug.security import check_password_hash, generate_password_hash

from .. import db
from ..errors import ApiError
from ..repositories import KullaniciRepository, MisafirRepository, PersonelRepository
from ..security import MISAFIR
from ..utils import parse_date, require_fields

HASH_METHOD = "pbkdf2:sha256"  # tuzlu (salted) ve yavas hash; ek kurulum gerektirmez
MIN_SIFRE = 6


def hash_password(sifre):
    return generate_password_hash(sifre, method=HASH_METHOD)


class AuthService:
    def __init__(self):
        self.kullanicilar = KullaniciRepository()
        self.misafirler = MisafirRepository()
        self.personeller = PersonelRepository()

    def register_guest(self, data):
        require_fields(data, ["ad", "soyad", "tc_pasaport_no", "kullanici_adi", "sifre"])

        kullanici_adi = str(data["kullanici_adi"]).strip()
        sifre = str(data["sifre"])
        if len(kullanici_adi) < 3 or len(kullanici_adi) > 50:
            raise ApiError("Kullanici adi 3-50 karakter olmali.", 400)
        if len(sifre) < MIN_SIFRE:
            raise ApiError(f"Sifre en az {MIN_SIFRE} karakter olmali.", 400)
        eposta = data.get("eposta")
        if eposta and "@" not in str(eposta):
            raise ApiError("Gecerli bir e-posta girin.", 400)

        if self.kullanicilar.username_exists(kullanici_adi):
            raise ApiError("Bu kullanici adi zaten alinmis.", 409)
        tc = str(data["tc_pasaport_no"]).strip()
        if self.misafirler.find_by_tc(tc):
            raise ApiError("Bu TC/pasaport numarasi ile zaten bir misafir kayitli.", 409)

        misafir = {
            "ad": str(data["ad"]).strip(),
            "soyad": str(data["soyad"]).strip(),
            "tc_pasaport_no": tc,
            "telefon": data.get("telefon"),
            "eposta": eposta,
        }
        if data.get("dogum_tarihi"):
            misafir["dogum_tarihi"] = parse_date(data["dogum_tarihi"], "dogum_tarihi")

        # Iki INSERT tek islem (transaction) icinde: biri basarisiz olursa ikisi de geri alinir
        misafir_id = self.misafirler.insert(misafir)
        kullanici_id = self.kullanicilar.insert(
            {
                "kullanici_adi": kullanici_adi,
                "sifre_hash": hash_password(sifre),
                "rol": MISAFIR,
                "misafir_id": misafir_id,
            }
        )
        db.commit()
        return {
            "mesaj": "Kayit basarili. Simdi giris yapabilirsiniz.",
            "kullanici_id": kullanici_id,
            "misafir_id": misafir_id,
        }

    def login(self, data):
        require_fields(data, ["kullanici_adi", "sifre"])
        k = self.kullanicilar.find_by_username(str(data["kullanici_adi"]).strip())
        # Kullanici yoksa da yanlis sifre ile ayni mesaj: hangisinin yanlis oldugu belli olmasin
        if k is None or not check_password_hash(k.sifre_hash, str(data["sifre"])):
            raise ApiError("Kullanici adi veya sifre hatali.", 401)

        token = create_access_token(
            identity=str(k.kullanici_id),
            additional_claims={
                "rol": k.rol,
                "kullanici_adi": k.kullanici_adi,
                "misafir_id": k.misafir_id,
                "personel_id": k.personel_id,
            },
        )
        return {
            "access_token": token,
            "token_type": "Bearer",
            "rol": k.rol,
            "kullanici_adi": k.kullanici_adi,
            "misafir_id": k.misafir_id,
            "personel_id": k.personel_id,
        }

    def profile(self, user):
        """Giris yapmis kullanicinin kendi bilgileri."""
        k = self.kullanicilar.find_by_id(user["kullanici_id"])
        if k is None:
            raise ApiError("Kullanici bulunamadi.", 404)
        result = k.to_dict()
        if k.misafir_id:
            m = self.misafirler.find_by_id(k.misafir_id)
            result["profil"] = m.to_dict() if m else None
        elif k.personel_id:
            p = self.personeller.find_by_id(k.personel_id)
            result["profil"] = p.to_dict() if p else None
        return result
