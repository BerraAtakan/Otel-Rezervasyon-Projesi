"""Konaklama, ek hizmet, odeme ve temizlik islemleri."""
from .. import db
from ..entities import Konaklama
from .base import BaseRepository


class KonaklamaRepository(BaseRepository):
    def __init__(self):
        super().__init__(Konaklama)

    # ---- Saklı prosedurler ----
    def check_in(self, rezervasyon_id, personel_id):
        """sp_misafir_giris: konaklama kaydi acar (TRIGGER odayi 'dolu' yapar)."""
        db.call_proc("sp_misafir_giris", (rezervasyon_id, personel_id))

    def check_out(self, konaklama_id, personel_id, odeme_turu):
        """sp_misafir_cikis: TRANSACTION icinde cikis + odeme (hata olursa ROLLBACK)."""
        db.call_proc("sp_misafir_cikis", (konaklama_id, personel_id, odeme_turu))

    def calculate_total(self, konaklama_id):
        """sp_konaklama_tutari_hesapla: sezon fiyatlari + ek hizmetler."""
        rows = db.call_proc("sp_konaklama_tutari_hesapla", (konaklama_id,))
        return rows[0] if rows else None

    # ---- View'lar ----
    def detail_by_id(self, konaklama_id):
        return db.fetch_one(
            "SELECT * FROM vw_konaklama_detay WHERE konaklama_id = %s", (konaklama_id,)
        )

    def detail_by_reservation(self, rezervasyon_id):
        return db.fetch_one(
            "SELECT * FROM vw_konaklama_detay WHERE rezervasyon_id = %s", (rezervasyon_id,)
        )

    def active_stays(self):
        return db.fetch_all(
            "SELECT * FROM vw_konaklama_detay WHERE gercek_cikis IS NULL ORDER BY gercek_giris"
        )

    def all_stays(self):
        return db.fetch_all("SELECT * FROM vw_konaklama_detay ORDER BY gercek_giris DESC")

    def history_for_guest(self, misafir_id):
        return db.fetch_all(
            """
            SELECT * FROM vw_konaklama_detay
            WHERE rezervasyon_id IN (SELECT rezervasyon_id FROM rezervasyon WHERE misafir_id = %s)
            ORDER BY gercek_giris DESC
            """,
            (misafir_id,),
        )

    # ---- Ek hizmetler ----
    def add_service(self, konaklama_id, hizmet_id, adet, birim_fiyat):
        return db.insert(
            """
            INSERT INTO konaklamahizmeti (konaklama_id, hizmet_id, adet, uygulanan_birim_fiyat)
            VALUES (%s, %s, %s, %s)
            """,
            (konaklama_id, hizmet_id, adet, birim_fiyat),
        )

    def services_of(self, konaklama_id):
        return db.fetch_all(
            """
            SELECT kh.konaklama_hizmet_id, kh.hizmet_id, h.hizmet_adi, kh.adet,
                   kh.uygulanan_birim_fiyat, kh.adet * kh.uygulanan_birim_fiyat AS tutar,
                   kh.hizmet_tarihi
            FROM konaklamahizmeti kh
            JOIN ekhizmet h ON kh.hizmet_id = h.hizmet_id
            WHERE kh.konaklama_id = %s
            ORDER BY kh.hizmet_tarihi, kh.konaklama_hizmet_id
            """,
            (konaklama_id,),
        )

    def service_by_id(self, konaklama_hizmet_id):
        return db.fetch_one(
            """
            SELECT kh.konaklama_hizmet_id, kh.konaklama_id, kh.hizmet_id, h.hizmet_adi, kh.adet,
                   kh.uygulanan_birim_fiyat, kh.adet * kh.uygulanan_birim_fiyat AS tutar,
                   kh.hizmet_tarihi
            FROM konaklamahizmeti kh
            JOIN ekhizmet h ON kh.hizmet_id = h.hizmet_id
            WHERE kh.konaklama_hizmet_id = %s
            """,
            (konaklama_hizmet_id,),
        )

    # ---- Temizlik ----
    def add_cleaning(self, oda_id, personel_id, durum):
        """TRIGGER, durum 'tamamlandi' ise odayi 'bos' yapar."""
        return db.insert(
            "INSERT INTO temizlikkaydi (oda_id, personel_id, durum) VALUES (%s, %s, %s)",
            (oda_id, personel_id, durum),
        )

    def cleaning_by_id(self, temizlik_id):
        return db.fetch_one("SELECT * FROM temizlikkaydi WHERE temizlik_id = %s", (temizlik_id,))
