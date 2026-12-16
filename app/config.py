"""Uygulama ayarlari. Degerler .env dosyasindan okunur."""
import logging
import os
import secrets
from datetime import timedelta

from dotenv import load_dotenv

load_dotenv()

log = logging.getLogger(__name__)

_ZAYIF_ANAHTAR_IZLERI = ("buraya", "degistirin", "changeme", "secret", "password")


def resolve_jwt_secret(value):
    """JWT anahtari yoksa veya zayifsa (kisa / ornek metin) rastgele guclu bir anahtar uretir.

    Kodda sabit (herkesin bilebilecegi) bir varsayilan anahtar KULLANILMAZ.
    Rastgele anahtar kullanilirsa sunucu yeniden basladiginda eski tokenlar gecersiz olur;
    kalici olmasi icin .env dosyasina JWT_SECRET_KEY yazin:
        python -c "import secrets; print(secrets.token_hex(32))"
    """
    value = (value or "").strip()
    zayif = len(value) < 32 or any(iz in value.lower() for iz in _ZAYIF_ANAHTAR_IZLERI)
    if zayif:
        log.warning(
            "JWT_SECRET_KEY tanimli degil veya zayif; gecici rastgele bir anahtar uretildi. "
            "Kalici bir anahtar icin .env dosyasina en az 32 karakterlik bir deger yazin."
        )
        return secrets.token_hex(32)
    return value


class Config:
    DB_HOST = os.getenv("DB_HOST", "localhost")
    DB_PORT = int(os.getenv("DB_PORT", "3306"))
    DB_USER = os.getenv("DB_USER", "root")
    DB_PASSWORD = os.getenv("DB_PASSWORD", "")
    DB_NAME = os.getenv("DB_NAME", "otel_rezervasyon")

    JWT_SECRET_KEY = resolve_jwt_secret(os.getenv("JWT_SECRET_KEY"))
    JWT_ACCESS_TOKEN_EXPIRES = timedelta(hours=int(os.getenv("JWT_EXPIRES_HOURS", "8")))

    # E-posta bildirimi (istege bagli). SMTP_HOST bos ise e-posta gonderilmez.
    SMTP_HOST = os.getenv("SMTP_HOST", "")
    SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
    SMTP_USER = os.getenv("SMTP_USER", "")
    SMTP_PASSWORD = os.getenv("SMTP_PASSWORD", "")
    SMTP_FROM = os.getenv("SMTP_FROM", "") or os.getenv("SMTP_USER", "")
    SMTP_USE_TLS = os.getenv("SMTP_USE_TLS", "true").lower() != "false"
