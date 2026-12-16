"""Misafir tarafi: katalog, bos oda arama, rezervasyon yapma/iptal, gecmis."""
from datetime import date, timedelta

from flask import current_app

from .. import db, notifications
from ..errors import ApiError
from ..repositories import (
    EkHizmetRepository, KonaklamaRepository, OdaRepository, OdaTipiRepository,
    RezervasyonRepository, SezonFiyatiRepository,
)
from ..security import MISAFIR
from ..utils import parse_date, parse_int, require_fields

MAX_GECE = 365  # tek rezervasyon / arama icin en fazla gece sayisi


class GuestService:
    def __init__(self):
        self.oda_tipleri = OdaTipiRepository()
        self.odalar = OdaRepository()
        self.sezon = SezonFiyatiRepository()
        self.ek_hizmetler = EkHizmetRepository()
        self.rezervasyonlar = RezervasyonRepository()
        self.konaklamalar = KonaklamaRepository()

    # ---------- Katalog (herkese acik) ----------
    def room_types(self):
        return [t.to_dict() for t in self.oda_tipleri.find_all()]

    def season_prices(self, oda_tipi_id=None):
        if oda_tipi_id:
            return self.sezon.for_room_type(oda_tipi_id)
        return [s.to_dict() for s in self.sezon.find_all(order_by="oda_tipi_id, baslangic_tarihi")]

    def extra_services(self):
        return [h.to_dict() for h in self.ek_hizmetler.find_all()]

    # ---------- Bos oda arama ----------
    def search_rooms(self, args):
        require_fields(args, ["oda_tipi_id", "giris_tarihi", "cikis_tarihi", "kisi_sayisi"])
        tip = parse_int(args["oda_tipi_id"], "oda_tipi_id")
        giris = parse_date(args["giris_tarihi"], "giris_tarihi")
        cikis = parse_date(args["cikis_tarihi"], "cikis_tarihi")
        kisi = parse_int(args["kisi_sayisi"], "kisi_sayisi")
        if (cikis - giris).days > MAX_GECE:
            raise ApiError(f"En fazla {MAX_GECE} gece icin arama yapilabilir.", 400)
        rooms = self.odalar.search_available(tip, giris, cikis, kisi)
        tahmin = self._estimate(tip, giris, cikis)
        for r in rooms:
            r["tahmini_toplam_tutar"] = tahmin
        return rooms

    def _estimate(self, oda_tipi_id, giris, cikis):
        """Her gece icin o geceye ait sezon fiyatini toplar. Fiyat yoksa None."""
        fiyatlar = self.sezon.for_room_type(oda_tipi_id)
        toplam = 0
        gece = giris
        while gece < cikis:
            satir = next(
                (f for f in fiyatlar if f["baslangic_tarihi"] <= gece <= f["bitis_tarihi"]), None
            )
            if satir is None:
                return None
            toplam += float(satir["gecelik_fiyat"])
            gece += timedelta(days=1)
        return round(toplam, 2)

    # ---------- Rezervasyon ----------
    def create_reservation(self, data, user):
        require_fields(data, ["oda_id", "giris_tarihi", "cikis_tarihi", "kisi_sayisi"])

        if user["rol"] == MISAFIR:
            misafir_id = user["misafir_id"]
        else:  # resepsiyon/yonetici misafir adina rezervasyon yapabilir
            require_fields(data, ["misafir_id"])
            misafir_id = parse_int(data["misafir_id"], "misafir_id")

        oda_id = parse_int(data["oda_id"], "oda_id")
        giris = parse_date(data["giris_tarihi"], "giris_tarihi")
        cikis = parse_date(data["cikis_tarihi"], "cikis_tarihi")
        kisi = parse_int(data["kisi_sayisi"], "kisi_sayisi")

        if giris < date.today():
            raise ApiError("Giris tarihi gecmis bir tarih olamaz.", 400)
        if cikis <= giris:
            raise ApiError("Cikis tarihi giris tarihinden sonra olmali.", 400)

        if (cikis - giris).days > MAX_GECE:
            raise ApiError(f"En fazla {MAX_GECE} gece icin rezervasyon yapilabilir.", 400)

        # Odayi kilitleyerek oku: ayni odaya es zamanli gelen istekler sirayla islenir
        oda = self.odalar.find_by_id_for_update(oda_id)
        if oda is None:
            raise ApiError("Oda bulunamadi.", 404)
        if oda.durum == "bakimda":
            raise ApiError("Bu oda su an bakimda, rezervasyon yapilamaz.", 409)
        # Temizlikteki oda ileri tarih icin rezerve edilebilir (o zamana kadar hazir olur);
        # ama giris tarihi bugun (veya gecmis) ise oda henuz hazir degildir.
        if oda.durum == "temizlikte" and giris <= date.today():
            raise ApiError("Bu oda su an temizlikte, bugun icin rezervasyon yapilamaz.", 409)

        # Kapasite kontrolu prosedurde, cakisma kontrolu TRIGGER'da (veritabani seviyesinde)
        self.rezervasyonlar.create_with_procedure(misafir_id, oda_id, giris, cikis, kisi)
        db.commit()

        yeni = self.rezervasyonlar.find_latest(misafir_id, oda_id, giris, cikis)
        detay = self.rezervasyonlar.detail_view(yeni["rezervasyon_id"])
        detay["tahmini_toplam_tutar"] = self._estimate(oda.oda_tipi_id, giris, cikis)

        # Onay e-postasi (SMTP ayarli degilse hicbir sey yapmaz; hata rezervasyonu bozmaz)
        notifications.rezervasyon_onay_bildir(detay, notifications.smtp_ayarlari(current_app.config))
        return detay

    def my_reservations(self, user):
        return self.rezervasyonlar.for_guest(self._require_guest(user))

    def cancel_reservation(self, rezervasyon_id, user):
        rez = self.rezervasyonlar.find_by_id(rezervasyon_id)
        if rez is None:
            raise ApiError("Rezervasyon bulunamadi.", 404)
        # Misafir sadece kendi rezervasyonunu iptal edebilir
        if user["rol"] == MISAFIR and rez.misafir_id != user["misafir_id"]:
            raise ApiError("Bu rezervasyon size ait degil.", 403)
        if rez.durum == "iptal":
            raise ApiError("Rezervasyon zaten iptal edilmis.", 409)
        if rez.durum == "tamamlandi" or self.rezervasyonlar.has_stay(rezervasyon_id):
            raise ApiError("Giris yapilmis veya tamamlanmis rezervasyon iptal edilemez.", 409)

        self.rezervasyonlar.set_status(rezervasyon_id, "iptal")
        db.commit()
        return {"mesaj": "Rezervasyon iptal edildi.", "rezervasyon_id": rezervasyon_id}

    # ---------- Gecmis konaklamalar ----------
    def my_stays(self, user):
        return self.konaklamalar.history_for_guest(self._require_guest(user))

    @staticmethod
    def _require_guest(user):
        if not user.get("misafir_id"):
            raise ApiError("Bu islem sadece misafir hesaplari icindir.", 403)
        return user["misafir_id"]
