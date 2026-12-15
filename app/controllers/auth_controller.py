"""Kimlik dogrulama uc noktalari: kayit, giris, profil."""
from flask import Blueprint, jsonify

from ..security import ALL_ROLES, current_user, roles_required
from ..services import AuthService
from ..utils import get_json_body

bp = Blueprint("auth", __name__, url_prefix="/api/auth")
service = AuthService()


@bp.route("/register", methods=["POST"])
def register():
    """Misafir kaydi
    ---
    tags: [Kimlik Dogrulama]
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [ad, soyad, tc_pasaport_no, kullanici_adi, sifre]
          properties:
            ad: {type: string, example: Ayse}
            soyad: {type: string, example: Yilmaz}
            tc_pasaport_no: {type: string, example: "12345678901"}
            telefon: {type: string, example: "05001112233"}
            eposta: {type: string, example: ayse@example.com}
            dogum_tarihi: {type: string, example: "2000-05-20"}
            kullanici_adi: {type: string, example: ayse.yilmaz}
            sifre: {type: string, example: Sifre123}
    responses:
      201: {description: Kayit basarili}
      400: {description: Eksik veya gecersiz alan}
      409: {description: Kullanici adi veya TC zaten kayitli}
    """
    return jsonify(service.register_guest(get_json_body())), 201


@bp.route("/login", methods=["POST"])
def login():
    """Giris yap, JWT token al
    ---
    tags: [Kimlik Dogrulama]
    description: Donen access_token degerini Swagger'da "Authorize" butonuna "Bearer <token>" seklinde yapistirin.
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [kullanici_adi, sifre]
          properties:
            kullanici_adi: {type: string, example: ahmet.yilmaz}
            sifre: {type: string, example: Otel1234!}
    responses:
      200: {description: Giris basarili, token doner}
      401: {description: Kullanici adi veya sifre hatali}
    """
    return jsonify(service.login(get_json_body()))


@bp.route("/me", methods=["GET"])
@roles_required(*ALL_ROLES)
def me():
    """Giris yapmis kullanicinin bilgileri
    ---
    tags: [Kimlik Dogrulama]
    security: [{Bearer: []}]
    responses:
      200: {description: Kullanici ve profil bilgisi}
      401: {description: Token yok veya gecersiz}
    """
    return jsonify(service.profile(current_user()))
