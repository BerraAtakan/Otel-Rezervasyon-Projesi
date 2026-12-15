"""Resepsiyon uc noktalari (resepsiyon ve yonetici rolleri)."""
from flask import Blueprint, jsonify, request

from ..security import STAFF_ROLES, current_user, roles_required
from ..services import ReceptionService
from ..utils import get_json_body

bp = Blueprint("reception", __name__, url_prefix="/api/reception")
service = ReceptionService()


@bp.route("/today", methods=["GET"])
@roles_required(*STAFF_ROLES)
def today():
    """Bugun giris ve cikis yapacak misafirler (vw_gunluk_giris_cikis)
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    responses:
      200: {description: Gunluk giris/cikis listesi}
      403: {description: Yetki yok}
    """
    return jsonify(service.today())


@bp.route("/reservations", methods=["GET"])
@roles_required(*STAFF_ROLES)
def reservations():
    """Tum rezervasyonlar (vw_rezervasyon_detay), istege bagli durum filtresi
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    parameters:
      - {in: query, name: durum, type: string, required: false, enum: [beklemede, onayli, iptal, tamamlandi]}
    responses:
      200: {description: Rezervasyon listesi}
    """
    return jsonify(service.reservations(request.args.get("durum")))


@bp.route("/stays/active", methods=["GET"])
@roles_required(*STAFF_ROLES)
def active_stays():
    """Su an otelde kalan misafirler (check-out yapilmamis konaklamalar)
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    responses:
      200: {description: Aktif konaklamalar}
    """
    return jsonify(service.active_stays())


@bp.route("/rooms/status", methods=["GET"])
@roles_required(*STAFF_ROLES)
def room_status():
    """Oda durumu ve son temizlik tarihi (vw_oda_durum_temizlik)
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    responses:
      200: {description: Oda durum listesi}
    """
    return jsonify(service.room_status())


@bp.route("/check-in", methods=["POST"])
@roles_required(*STAFF_ROLES)
def check_in():
    """Check-in (sp_misafir_giris; TRIGGER odayi 'dolu' yapar)
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [rezervasyon_id]
          properties:
            rezervasyon_id: {type: integer, example: 1}
    responses:
      201: {description: Check-in yapildi}
      400: {description: Onayli rezervasyon yok / giris zaten yapilmis}
    """
    return jsonify(service.check_in(get_json_body(), current_user())), 201


@bp.route("/check-out", methods=["POST"])
@roles_required(*STAFF_ROLES)
def check_out():
    """Check-out ve odeme (sp_misafir_cikis, TRANSACTION + ROLLBACK)
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    description: Toplam tutar (sezon fiyatlari + ek hizmetler) hesaplanir, odeme kaydedilir, oda 'temizlikte' olur. Herhangi bir adim basarisiz olursa hepsi geri alinir.
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [konaklama_id, odeme_turu]
          properties:
            konaklama_id: {type: integer, example: 2}
            odeme_turu: {type: string, enum: [nakit, kart], example: kart}
    responses:
      200: {description: Check-out yapildi, odeme alindi}
      400: {description: Zaten cikis yapilmis / gecersiz tarih / sezon fiyati yok (ROLLBACK)}
    """
    return jsonify(service.check_out(get_json_body(), current_user()))


@bp.route("/stays/<int:konaklama_id>/services", methods=["POST"])
@roles_required(*STAFF_ROLES)
def add_service(konaklama_id):
    """Konaklama hesabina ek hizmet ekle
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    parameters:
      - {in: path, name: konaklama_id, type: integer, required: true}
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [hizmet_id, adet]
          properties:
            hizmet_id: {type: integer, example: 1}
            adet: {type: integer, example: 2}
    responses:
      201: {description: Hizmet eklendi}
      404: {description: Konaklama veya hizmet yok}
      409: {description: Check-out yapilmis konaklama}
    """
    return jsonify(service.add_service(konaklama_id, get_json_body())), 201


@bp.route("/stays/<int:konaklama_id>/services", methods=["GET"])
@roles_required(*STAFF_ROLES)
def stay_services(konaklama_id):
    """Konaklamaya eklenen ek hizmetler ve toplami
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    parameters:
      - {in: path, name: konaklama_id, type: integer, required: true}
    responses:
      200: {description: Hizmet kalemleri}
      404: {description: Konaklama yok}
    """
    return jsonify(service.stay_services(konaklama_id))


@bp.route("/stays/<int:konaklama_id>/total", methods=["GET"])
@roles_required(*STAFF_ROLES)
def stay_total(konaklama_id):
    """Konaklama toplam tutari (sp_konaklama_tutari_hesapla)
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    description: Sadece check-out yapilmis (tamamlanmis) konaklamalar icin hesaplanir.
    parameters:
      - {in: path, name: konaklama_id, type: integer, required: true}
    responses:
      200: {description: Gece sayisi, konaklama ucreti, ek hizmet ucreti, toplam}
      400: {description: Konaklama henuz tamamlanmamis}
    """
    return jsonify(service.stay_total(konaklama_id))


@bp.route("/cleaning", methods=["POST"])
@roles_required(*STAFF_ROLES)
def add_cleaning():
    """Temizlik kaydi ekle (tamamlandi ise TRIGGER odayi 'bos' yapar)
    ---
    tags: [Resepsiyon]
    security: [{Bearer: []}]
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [oda_id, personel_id]
          properties:
            oda_id: {type: integer, example: 1}
            personel_id: {type: integer, description: "kat_gorevlisi personel", example: 5}
            durum: {type: string, enum: [bekliyor, yapiliyor, tamamlandi], example: tamamlandi}
    responses:
      201: {description: Temizlik kaydi olusturuldu}
    """
    return jsonify(service.add_cleaning(get_json_body())), 201
