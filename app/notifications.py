"""E-posta bildirimi (ek puan): rezervasyon onaylaninca misafire e-posta gonderilir.

SMTP ayarlari .env dosyasindan okunur. SMTP_HOST tanimli degilse hicbir sey gonderilmez
ve API normal calismaya devam eder. E-posta hatasi rezervasyonu ASLA bozmaz
(gonderim ayri bir thread'de yapilir, hatalar sadece loga yazilir).
"""
import logging
import smtplib
import threading
from email.message import EmailMessage

log = logging.getLogger(__name__)

_SMTP_ANAHTARLARI = (
    "SMTP_HOST", "SMTP_PORT", "SMTP_USER", "SMTP_PASSWORD", "SMTP_FROM", "SMTP_USE_TLS",
)


def smtp_ayarlari(config):
    """Flask config'inden sadece SMTP ayarlarini sade bir sozluge kopyalar."""
    return {k: config.get(k) for k in _SMTP_ANAHTARLARI}


def mesaj_olustur(detay, gonderen):
    """Rezervasyon detayindan (vw_rezervasyon_detay satiri) e-posta mesaji uretir."""
    msg = EmailMessage()
    msg["Subject"] = f"Rezervasyonunuz onaylandi (No: {detay['rezervasyon_id']})"
    msg["From"] = gonderen
    msg["To"] = detay["eposta"]
    tutar = detay.get("tahmini_toplam_tutar")
    msg.set_content(
        f"Sayin {detay['misafir_adi']},\n\n"
        "Rezervasyonunuz onaylanmistir.\n\n"
        f"Rezervasyon no : {detay['rezervasyon_id']}\n"
        f"Oda            : {detay['oda_numarasi']} ({detay['oda_tipi']})\n"
        f"Giris tarihi   : {detay['giris_tarihi']}\n"
        f"Cikis tarihi   : {detay['cikis_tarihi']}\n"
        f"Kisi sayisi    : {detay['kisi_sayisi']}\n"
        + (f"Tahmini tutar  : {tutar} TL\n" if tutar else "")
        + "\nSizi agirlamaktan mutluluk duyariz.\nOtel Rezervasyon Sistemi\n"
    )
    return msg


def gonder(detay, ayarlar):
    """Mesaji hemen (senkron) gonderir. Basarili ise True doner."""
    if not ayarlar.get("SMTP_HOST") or not detay.get("eposta"):
        return False
    try:
        msg = mesaj_olustur(detay, ayarlar.get("SMTP_FROM") or ayarlar.get("SMTP_USER") or "")
        with smtplib.SMTP(ayarlar["SMTP_HOST"], int(ayarlar["SMTP_PORT"]), timeout=10) as smtp:
            if ayarlar.get("SMTP_USE_TLS"):
                smtp.starttls()
            if ayarlar.get("SMTP_USER"):
                smtp.login(ayarlar["SMTP_USER"], ayarlar.get("SMTP_PASSWORD") or "")
            smtp.send_message(msg)
        log.info("Onay e-postasi gonderildi: %s", detay["eposta"])
        return True
    except Exception:  # e-posta sorunu rezervasyonu etkilememeli
        log.exception("Onay e-postasi gonderilemedi")
        return False


def rezervasyon_onay_bildir(detay, ayarlar):
    """E-postayi arka planda gonderir (istegi bekletmez). Ayar yoksa hicbir sey yapmaz."""
    if not ayarlar.get("SMTP_HOST"):
        return None
    t = threading.Thread(target=gonder, args=(dict(detay), ayarlar), daemon=True)
    t.start()
    return t
