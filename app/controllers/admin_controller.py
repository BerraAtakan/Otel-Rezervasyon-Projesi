"""Yonetici uc noktalari: CRUD (oda, oda tipi, sezon fiyati, ek hizmet, personel) ve raporlar."""
from flask import Blueprint, jsonify, request

from ..security import YONETICI, roles_required
from ..services import AdminService
from ..utils import get_json_body

bp = Blueprint("admin", __name__, url_prefix="/api/admin")
service = AdminService()

ADMIN = [{"Bearer": []}]

# Her kaynak icin: url adi -> (Swagger etiketi, ornek govde)
RESOURCES = {
    "room-types": ("Yonetici - Oda Tipleri",
                   {"tip_adi": "Aile", "kapasite": 4, "aciklama": "Aile odasi", "temel_fiyat": 3000}),
    "rooms": ("Yonetici - Odalar",
              {"oda_numarasi": "401", "kat": 4, "oda_tipi_id": 1, "durum": "bos"}),
    "season-prices": ("Yonetici - Sezon Fiyatlari",
                      {"oda_tipi_id": 1, "baslangic_tarihi": "2028-01-01",
                       "bitis_tarihi": "2028-03-31", "gecelik_fiyat": 1300}),
    "extra-services": ("Yonetici - Ek Hizmetler", {"hizmet_adi": "Transfer", "birim_fiyat": 600}),
    "staff": ("Yonetici - Personel",
              {"ad": "Deniz", "soyad": "Kara", "gorev": "kat_gorevlisi",
               "ise_giris_tarihi": "2026-12-01"}),
}


# PUT (guncelleme) icin ornek govdeler: POST ornegindeki benzersiz degerleri tekrar etmez,
# bu yuzden Swagger/Postman'de calistirinca cakisma (409) olmaz.
PUT_ORNEKLERI = {
    "room-types": {"aciklama": "Guncellenmis aciklama"},
    "rooms": {"durum": "bos"},
    "season-prices": {"gecelik_fiyat": 1250},
    "extra-services": {"birim_fiyat": 400},
    "staff": {"gorev": "resepsiyon"},
}


def _body_spec(example):
    return {
        "in": "body", "name": "body", "required": True,
        "schema": {"type": "object", "example": example},
    }


def _register_crud(name, tag, example):
    crud = service.resources[name]
    base = f"/{name}"
    item = f"/{name}/<int:record_id>"
    id_param = {"in": "path", "name": "record_id", "type": "integer", "required": True}

    @roles_required(YONETICI)
    def list_all():
        return jsonify(crud.list())

    @roles_required(YONETICI)
    def get_one(record_id):
        return jsonify(crud.get(record_id))

    @roles_required(YONETICI)
    def create():
        return jsonify(crud.create(get_json_body())), 201

    @roles_required(YONETICI)
    def update(record_id):
        return jsonify(crud.update(record_id, get_json_body()))

    @roles_required(YONETICI)
    def delete(record_id):
        return jsonify(crud.delete(record_id))

    from flasgger import swag_from

    def spec(summary, params=None, ok=200):
        return {
            "tags": [tag], "summary": summary, "security": ADMIN,
            "parameters": params or [],
            "responses": {str(ok): {"description": "Basarili"},
                          "403": {"description": "Sadece yonetici"},
                          "404": {"description": "Kayit yok"}},
        }

    bp.add_url_rule(base, f"{name}_list", swag_from(spec("Listele"))(list_all), methods=["GET"])
    bp.add_url_rule(item, f"{name}_get",
                    swag_from(spec("Tek kayit getir", [id_param]))(get_one), methods=["GET"])
    bp.add_url_rule(base, f"{name}_create",
                    swag_from(spec("Yeni kayit ekle", [_body_spec(example)], 201))(create),
                    methods=["POST"])
    bp.add_url_rule(item, f"{name}_update",
                    swag_from(spec("Guncelle (sadece gonderilen alanlar)",
                                   [id_param, _body_spec(PUT_ORNEKLERI[name])]))(update),
                    methods=["PUT"])
    bp.add_url_rule(item, f"{name}_delete",
                    swag_from(spec("Sil (baska kayitlarca kullaniliyorsa 409)", [id_param]))(delete),
                    methods=["DELETE"])


for _name, (_tag, _example) in RESOURCES.items():
    _register_crud(_name, _tag, _example)


# ---------------- Kullanici hesaplari ----------------
@bp.route("/users", methods=["GET"])
@roles_required(YONETICI)
def list_users():
    """Tum kullanici hesaplari (sifre gosterilmez)
    ---
    tags: [Yonetici - Hesaplar]
    security: [{Bearer: []}]
    responses:
      200: {description: Kullanici listesi}
    """
    return jsonify(service.list_users())


@bp.route("/users", methods=["POST"])
@roles_required(YONETICI)
def create_staff_account():
    """Personel icin giris hesabi olustur
    ---
    tags: [Yonetici - Hesaplar]
    security: [{Bearer: []}]
    description: Personelin gorevi ile rol ayni olmali (resepsiyon/yonetici). Kat gorevlisine hesap acilamaz.
    parameters:
      - in: body
        name: body
        required: true
        schema:
          type: object
          required: [kullanici_adi, sifre, rol, personel_id]
          properties:
            kullanici_adi: {type: string, example: resepsiyon3}
            sifre: {type: string, example: Sifre123}
            rol: {type: string, enum: [resepsiyon, yonetici], example: resepsiyon}
            personel_id: {type: integer, example: 4}
    responses:
      201: {description: Hesap olusturuldu}
    """
    return jsonify(service.create_staff_account(get_json_body())), 201


# ---------------- Raporlar ----------------
@bp.route("/reports/monthly", methods=["GET"])
@roles_required(YONETICI)
def monthly_report():
    """Aylik doluluk orani ve gelir raporu (sp_aylik_doluluk_gelir_raporu)
    ---
    tags: [Yonetici - Raporlar]
    security: [{Bearer: []}]
    parameters:
      - {in: query, name: yil, type: integer, required: true, example: 2026}
      - {in: query, name: ay, type: integer, required: true, example: 12}
    responses:
      200: {description: toplam_oda, dolu_oda_gece, doluluk_orani, toplam_gelir}
      400: {description: Gecersiz yil/ay}
    """
    return jsonify(service.monthly_report(request.args.get("yil"), request.args.get("ay")))


@bp.route("/reports/yearly", methods=["GET"])
@roles_required(YONETICI)
def yearly_report():
    """12 aylik doluluk ve gelir raporu (grafik icin)
    ---
    tags: [Yonetici - Raporlar]
    security: [{Bearer: []}]
    parameters:
      - {in: query, name: yil, type: integer, required: true, example: 2026}
    responses:
      200: {description: 12 aylik rapor listesi}
    """
    return jsonify(service.yearly_report(request.args.get("yil")))


@bp.route("/reservations", methods=["GET"])
@roles_required(YONETICI)
def all_reservations():
    """Tum rezervasyonlar (vw_rezervasyon_detay)
    ---
    tags: [Yonetici - Raporlar]
    security: [{Bearer: []}]
    parameters:
      - {in: query, name: durum, type: string, required: false}
    responses:
      200: {description: Rezervasyon listesi}
    """
    return jsonify(service.reservations(request.args.get("durum")))


@bp.route("/stays", methods=["GET"])
@roles_required(YONETICI)
def all_stays():
    """Tum konaklamalar ve odemeler (vw_konaklama_detay)
    ---
    tags: [Yonetici - Raporlar]
    security: [{Bearer: []}]
    responses:
      200: {description: Konaklama listesi}
    """
    return jsonify(service.stays())


@bp.route("/logs", methods=["GET"])
@roles_required(YONETICI)
def logs():
    """Islem gecmisi (IslemLog; TRIGGER'lar tarafindan doldurulur)
    ---
    tags: [Yonetici - Raporlar]
    security: [{Bearer: []}]
    parameters:
      - {in: query, name: limit, type: integer, required: false, example: 50}
      - {in: query, name: tablo_adi, type: string, required: false, enum: [rezervasyon, odeme]}
    responses:
      200: {description: Log kayitlari (en yeni once)}
    """
    return jsonify(service.logs(request.args.get("limit", 50), request.args.get("tablo_adi")))
