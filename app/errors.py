"""Ortak hata yonetimi: tum hatalar JSON olarak {"hata": "..."} seklinde doner."""
import logging

import pymysql
from flask import jsonify

log = logging.getLogger(__name__)


class ApiError(Exception):
    def __init__(self, message, status=400):
        super().__init__(message)
        self.message = message
        self.status = status


def register_error_handlers(app):
    @app.errorhandler(ApiError)
    def handle_api_error(e):
        return jsonify(hata=e.message), e.status

    @app.errorhandler(pymysql.err.MySQLError)
    def handle_db_error(e):
        code = e.args[0] if e.args else None
        msg = e.args[1] if len(e.args) > 1 else str(e)

        # TRIGGER / PROCEDURE icindeki SIGNAL SQLSTATE '45000' hatalari
        if code == 1644:
            # Prosedur/TRIGGER mesajina gore uygun HTTP kodu sec
            text = str(msg).lower()
            # ornek: "zaten rezerve edilmis", "giris zaten yapilmis", "sezon tarihleri cakisiyor"
            if "zaten" in text or "cakis" in text:
                status = 409
            elif "bulunamadi" in text and "fiyat" not in text:  # ornek: "Konaklama kaydi bulunamadi!"
                status = 404
            else:
                status = 400
            return jsonify(hata=str(msg)), status
        if code in (1213, 1205):  # deadlock / kilit bekleme zaman asimi (es zamanli islem)
            return jsonify(hata="Es zamanli bir islemle cakisti, lutfen tekrar deneyin."), 409
        if code == 1062:
            return jsonify(hata="Bu kayit zaten mevcut (tekrar eden deger)."), 409
        if code == 1451:
            return jsonify(hata="Bu kayit baska kayitlarla iliskili oldugu icin silinemez."), 409
        if code == 1452:
            return jsonify(hata="Iliskili kayit bulunamadi (gecersiz id)."), 400
        if code == 3636:  # prosedurdeki gece listesi (recursive CTE) ust siniri asildi
            return jsonify(hata="Konaklama suresi cok uzun (1000 geceden fazla) hesaplanamiyor."), 400
        if code == 3819:
            return jsonify(hata="Gonderilen veri veritabani kurallarina uymuyor."), 400
        if code in (1048, 1264, 1265, 1292, 1366, 1406):
            return jsonify(hata="Gecersiz veya eksik veri."), 400
        if code in (2003, 2006, 2013, 1045, 1049):
            log.error("Veritabani baglanti hatasi: %s", e)
            return jsonify(hata="Veritabanina baglanilamadi."), 503

        log.exception("Beklenmeyen veritabani hatasi")
        return jsonify(hata="Veritabani hatasi."), 500

    @app.errorhandler(404)
    def handle_404(_):
        return jsonify(hata="Boyle bir adres yok."), 404

    @app.errorhandler(405)
    def handle_405(_):
        return jsonify(hata="Bu adres icin bu HTTP metodu desteklenmiyor."), 405
