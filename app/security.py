"""JWT ile rol bazli yetkilendirme."""
from functools import wraps

from flask_jwt_extended import get_jwt, verify_jwt_in_request

from .errors import ApiError

MISAFIR = "misafir"
RESEPSIYON = "resepsiyon"
YONETICI = "yonetici"

ALL_ROLES = (MISAFIR, RESEPSIYON, YONETICI)
STAFF_ROLES = (RESEPSIYON, YONETICI)


def roles_required(*roles):
    """Endpoint'e sadece verilen rollerdeki kullanicilarin girmesine izin verir."""

    def decorator(fn):
        @wraps(fn)  # docstring (Swagger) korunur
        def wrapper(*args, **kwargs):
            verify_jwt_in_request()
            if get_jwt().get("rol") not in roles:
                raise ApiError("Bu islem icin yetkiniz yok.", 403)
            return fn(*args, **kwargs)

        return wrapper

    return decorator


def current_user():
    """Token icindeki bilgileri sade bir sozluk olarak dondurur."""
    claims = get_jwt()
    return {
        "kullanici_id": int(claims["sub"]),
        "kullanici_adi": claims.get("kullanici_adi"),
        "rol": claims.get("rol"),
        "misafir_id": claims.get("misafir_id"),
        "personel_id": claims.get("personel_id"),
    }
