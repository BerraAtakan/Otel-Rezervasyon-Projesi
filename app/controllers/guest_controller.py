"""Katalog (herkese acik) ve misafir uc noktalari."""
from flask import Blueprint, jsonify, request

from ..security import ALL_ROLES, MISAFIR, current_user, roles_required
from ..services import GuestService
from ..utils import get_json_body

bp = Blueprint("guest", __name__, url_prefix="/api")
service = GuestService()


# ---------------- Katalog (token gerekmez) ----------------
@bp.route("/room-types", methods=["GET"])
def room_types():
    """Oda tipleri
    ---
    tags: [Katalog]
    responses:
      200: {description: Oda tipi listesi}
    """
    return jsonify(service.room_types())


@bp.route("/season-prices", methods=["GET"])
def season_prices():
    """Sezon fiyatlari
    ---
    tags: [Katalog]
    parameters:
      - {in: query, name: oda_tipi_id, type: integer, required: false}
    responses:
      200: {description: Sezon fiyat listesi}
    """
    tip = request.args.get("oda_tipi_id", type=int)
    return jsonify(service.season_prices(tip))


@bp.route("/extra-services", methods=["GET"])
def extra_services():
    """Ek hizmetler (kahvalti, spa, otopark ...)
    ---
    tags: [Katalog]
    responses:
      200: {description: Ek hizmet listesi}
    """
    return jsonify(service.extra_services())


# ---------------- Bos oda arama ----------------
@bp.route("/rooms/available", methods=["GET"])
@roles_required(*ALL_ROLES)
def available_rooms():
    """Tarih araligi ve oda tipine gore bos odalar (sp_bos_oda_ara)
    ---
    tags: [Misafir]
    security: [{Bearer: []}]
    parameters:
      - {in: query, name: oda_tipi_id, type: integer, required: true, example: 1}
      - {in: query, name: giris_tarihi, type: string, required: true, example: "2027-03-01"}
      - {in: query, name: cikis_tarihi, type: string, required: true, example: "2027-03-04"}
      - {in: query, name: kisi_sayisi, type: integer, required: true, example: 2}
    responses:
      200: {description: Uygun odalar ve tahmini toplam tutar}
      400: {description: Gecersiz tarih/kisi sayisi/oda tipi}
    """
    return jsonify(service.search_rooms(request.args))


# ---------------- Rezervasyon ----------------
@bp.route("/reservations", methods=["POST"])
@roles_required(*ALL_ROLES)
def create_reservation():
    """Rezervasyon yap (sp_rezervasyon_olustur + cakisma TRIGGER'i)
    ---
    tags: [Misafir]
    security: [{Bearer: []}]
    description: Misafir kendi adina rezervasyon yapar. Resepsiyon/yonetici ayrica misafir_id gondermelidir.
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [oda_id, giris_tarihi, cikis_tarihi, kisi_sayisi]
          properties:
            oda_id: {type: integer, example: 4}
            giris_tarihi: {type: string, example: "2027-03-01"}
            cikis_tarihi: {type: string, example: "2027-03-04"}
            kisi_sayisi: {type: integer, example: 2}
            misafir_id: {type: integer, description: "Sadece personel icin"}
    responses:
      201: {description: Rezervasyon olusturuldu}
      400: {description: Gecersiz veri veya kapasite asimi}
      409: {description: Oda bu tarihlerde zaten rezerve (TRIGGER) veya bakimda}
    """
    return jsonify(service.create_reservation(get_json_body(), current_user())), 201


@bp.route("/reservations/my", methods=["GET"])
@roles_required(MISAFIR)
def my_reservations():
    """Rezervasyonlarim (vw_rezervasyon_detay)
    ---
    tags: [Misafir]
    security: [{Bearer: []}]
    responses:
      200: {description: Misafirin rezervasyonlari}
    """
    return jsonify(service.my_reservations(current_user()))


@bp.route("/reservations/<int:rezervasyon_id>", methods=["DELETE"])
@roles_required(*ALL_ROLES)
def cancel_reservation(rezervasyon_id):
    """Rezervasyonu iptal et (durum = 'iptal')
    ---
    tags: [Misafir]
    security: [{Bearer: []}]
    parameters:
      - {in: path, name: rezervasyon_id, type: integer, required: true}
    responses:
      200: {description: Iptal edildi}
      403: {description: Rezervasyon baska bir misafire ait}
      404: {description: Rezervasyon yok}
      409: {description: Zaten iptal / giris yapilmis}
    """
    return jsonify(service.cancel_reservation(rezervasyon_id, current_user()))


# ---------------- Gecmis konaklamalar ----------------
@bp.route("/stays/my", methods=["GET"])
@roles_required(MISAFIR)
def my_stays():
    """Gecmis konaklamalarim (vw_konaklama_detay)
    ---
    tags: [Misafir]
    security: [{Bearer: []}]
    responses:
      200: {description: Konaklama gecmisi}
    """
    return jsonify(service.my_stays(current_user()))
