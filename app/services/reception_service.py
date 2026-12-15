"""Resepsiyon: check-in, check-out, ek hizmet, temizlik."""
from decimal import Decimal

import pymysql

from .. import db
from ..errors import ApiError
from ..repositories import (
    EkHizmetRepository, KonaklamaRepository, OdaRepository, PersonelRepository,
    RezervasyonRepository,
)
from ..utils import parse_int, require_fields

ODEME_TURLERI = ("nakit", "kart")
TEMIZLIK_DURUMLARI = ("bekliyor", "yapiliyor", "tamamlandi")


class ReceptionService:
    def __init__(self):
        self.rezervasyonlar = RezervasyonRepository()
        self.konaklamalar = KonaklamaRepository()
        self.ek_hizmetler = EkHizmetRepository()
        self.odalar = OdaRepository()
        self.personeller = PersonelRepository()

    # ---------- Listeler (View'lar) ----------
    def today(self):
        return self.rezervasyonlar.today_view()

    def reservations(self, durum=None):
        return self.rezervasyonlar.all_detail(durum)

    def active_stays(self):
        return self.konaklamalar.active_stays()

    def room_status(self):
        return self.odalar.status_view()

    # ---------- Check-in ----------
    def check_in(self, data, user):
        require_fields(data, ["rezervasyon_id"])
        rez_id = parse_int(data["rezervasyon_id"], "rezervasyon_id")
        self._require_personel(user)

        self.konaklamalar.check_in(rez_id, user["personel_id"])
        db.commit()
        return {
            "mesaj": "Check-in tamamlandi.",
            "konaklama": self.konaklamalar.detail_by_reservation(rez_id),
        }

    # ---------- Check-out (TRANSACTION saklı prosedurde) ----------
    def check_out(self, data, user):
        require_fields(data, ["konaklama_id", "odeme_turu"])
        konaklama_id = parse_int(data["konaklama_id"], "konaklama_id")
        odeme_turu = str(data["odeme_turu"]).strip().lower()
        if odeme_turu not in ODEME_TURLERI:
            raise ApiError("odeme_turu 'nakit' veya 'kart' olmali.", 400)
        self._require_personel(user)

        # sp_misafir_cikis: cikisi kaydeder + odemeyi yazar; hata olursa ROLLBACK yapar
        self.konaklamalar.check_out(konaklama_id, user["personel_id"], odeme_turu)

        sonuc = {
            "mesaj": "Check-out tamamlandi, odeme alindi.",
            "konaklama": self.konaklamalar.detail_by_id(konaklama_id),
        }
        try:
            sonuc["hesap_dokumu"] = self.konaklamalar.calculate_total(konaklama_id)
        except pymysql.err.MySQLError:
            sonuc["hesap_dokumu"] = None
        return sonuc

    # ---------- Ek hizmetler ----------
    def add_service(self, konaklama_id, data):
        require_fields(data, ["hizmet_id", "adet"])
        hizmet_id = parse_int(data["hizmet_id"], "hizmet_id")
        adet = parse_int(data["adet"], "adet")
        if adet < 1:
            raise ApiError("adet en az 1 olmali.", 400)

        stay = self.konaklamalar.find_by_id(konaklama_id)
        if stay is None:
            raise ApiError("Konaklama bulunamadi.", 404)
        if stay.gercek_cikis is not None:
            raise ApiError("Check-out yapilmis konaklamaya hizmet eklenemez.", 409)
        hizmet = self.ek_hizmetler.find_by_id(hizmet_id)
        if hizmet is None:
            raise ApiError("Ek hizmet bulunamadi.", 404)

        # O gunku fiyat kaydedilir; sonradan fiyat degisse bile eski hesap bozulmaz
        yeni_id = self.konaklamalar.add_service(konaklama_id, hizmet_id, adet, hizmet.birim_fiyat)
        db.commit()
        return self.konaklamalar.service_by_id(yeni_id)

    def stay_services(self, konaklama_id):
        if self.konaklamalar.find_by_id(konaklama_id) is None:
            raise ApiError("Konaklama bulunamadi.", 404)
        kalemler = self.konaklamalar.services_of(konaklama_id)
        toplam = sum((Decimal(k["tutar"]) for k in kalemler), Decimal("0"))
        return {"konaklama_id": konaklama_id, "kalemler": kalemler, "toplam_hizmet": toplam}

    def stay_total(self, konaklama_id):
        """sp_konaklama_tutari_hesapla (konaklama tamamlanmis olmali)."""
        if self.konaklamalar.find_by_id(konaklama_id) is None:
            raise ApiError("Konaklama bulunamadi.", 404)
        return self.konaklamalar.calculate_total(konaklama_id)

    # ---------- Temizlik ----------
    def add_cleaning(self, data):
        require_fields(data, ["oda_id", "personel_id"])
        oda_id = parse_int(data["oda_id"], "oda_id")
        personel_id = parse_int(data["personel_id"], "personel_id")
        durum = str(data.get("durum", "tamamlandi")).strip()
        if durum not in TEMIZLIK_DURUMLARI:
            raise ApiError("durum: " + ", ".join(TEMIZLIK_DURUMLARI), 400)

        if self.odalar.find_by_id(oda_id) is None:
            raise ApiError("Oda bulunamadi.", 404)
        personel = self.personeller.find_by_id(personel_id)
        if personel is None:
            raise ApiError("Personel bulunamadi.", 404)
        if personel.gorev != "kat_gorevlisi":
            raise ApiError("Temizlik kaydi sadece kat gorevlisi personele yazilabilir.", 400)

        temizlik_id = self.konaklamalar.add_cleaning(oda_id, personel_id, durum)
        db.commit()  # TRIGGER, 'tamamlandi' ise oda durumunu 'bos' yapar
        return {
            "temizlik": self.konaklamalar.cleaning_by_id(temizlik_id),
            "oda": self.odalar.find_by_id(oda_id).to_dict(),
        }

    @staticmethod
    def _require_personel(user):
        if not user.get("personel_id"):
            raise ApiError("Bu islem icin personel hesabi gerekli.", 403)
