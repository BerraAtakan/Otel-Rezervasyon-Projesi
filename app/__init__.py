"""Otel Rezervasyon ve Konaklama Yonetim Sistemi - Flask uygulama fabrikasi."""
from datetime import date, datetime, timedelta
from decimal import Decimal

from flask import Flask, jsonify
from flask.json.provider import DefaultJSONProvider
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from flasgger import Swagger

from . import db
from .config import Config
from .errors import register_error_handlers

SWAGGER_TEMPLATE = {
    "swagger": "2.0",
    "info": {
        "title": "Otel Rezervasyon ve Konaklama Yonetim Sistemi API",
        "description": (
            "Veritabani Yonetim Sistemleri dersi projesi.\n\n"
            "Kullanim: once /api/auth/login ile giris yapin, donen access_token degerini "
            "sag ustteki 'Authorize' butonuna 'Bearer <token>' seklinde yapistirin."
        ),
        "version": "1.0.0",
    },
    "securityDefinitions": {
        "Bearer": {
            "type": "apiKey",
            "name": "Authorization",
            "in": "header",
            "description": "Ornek: Bearer eyJhbGciOi...",
        }
    },
}


class AppJSONProvider(DefaultJSONProvider):
    """Tarih/saat ve Decimal degerlerini okunabilir JSON'a cevirir."""

    ensure_ascii = False  # Turkce karakterler bozulmasin
    sort_keys = False

    @staticmethod
    def default(o):
        if isinstance(o, datetime):
            return o.isoformat(sep=" ")
        if isinstance(o, date):
            return o.isoformat()
        if isinstance(o, Decimal):
            return float(o)
        if isinstance(o, timedelta):
            return str(o)
        return DefaultJSONProvider.default(o)


def create_app(config_class=Config):
    app = Flask(__name__)
    app.config.from_object(config_class)
    app.json = AppJSONProvider(app)

    CORS(app)  # frontend farkli portta calisabilsin
    db.init_app(app)
    register_error_handlers(app)
    _setup_jwt(app)

    from .controllers import admin_controller, auth_controller, guest_controller, reception_controller

    app.register_blueprint(auth_controller.bp)
    app.register_blueprint(guest_controller.bp)
    app.register_blueprint(reception_controller.bp)
    app.register_blueprint(admin_controller.bp)

    Swagger(app, template=SWAGGER_TEMPLATE)  # arayuz: /apidocs/

    @app.route("/api/health")
    def health():
        """Sunucu ve veritabani durumu
        ---
        tags: [Sistem]
        responses:
          200: {description: Calisiyor}
          503: {description: Veritabanina baglanilamadi}
        """
        db.fetch_one("SELECT 1 AS ok")
        # database/duzeltmeler.sql uygulanmis mi? (sezon cakisma TRIGGER'i var mi)
        uygulandi = db.fetch_one(
            "SELECT COUNT(*) AS n FROM information_schema.triggers "
            "WHERE trigger_schema = DATABASE() AND trigger_name = 'trg_sezon_cakisma'"
        )["n"] > 0
        sonuc = {"durum": "calisiyor", "veritabani": "baglanti basarili",
                 "sql_duzeltmeleri": uygulandi}
        if not uygulandi:
            sonuc["uyari"] = ("database/duzeltmeler.sql henuz calistirilmamis; "
                              "check-in tarih kontrolu ve sezon cakisma kurali devrede degil.")
        return jsonify(sonuc)

    return app


def _setup_jwt(app):
    jwt = JWTManager(app)

    @jwt.unauthorized_loader
    def missing_token(_reason):
        return jsonify(hata="Giris gerekli: Authorization: Bearer <token> basligi gonderin."), 401

    @jwt.invalid_token_loader
    def invalid_token(_reason):
        return jsonify(hata="Gecersiz token."), 401

    @jwt.expired_token_loader
    def expired_token(_header, _payload):
        return jsonify(hata="Token suresi dolmus, tekrar giris yapin."), 401
