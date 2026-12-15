"""Rezervasyon islemleri (saklı prosedur ve view'lar uzerinden)."""
from .. import db
from ..entities import Rezervasyon
from .base import BaseRepository


class RezervasyonRepository(BaseRepository):
    def __init__(self):
        super().__init__(Rezervasyon)

    def create_with_procedure(self, misafir_id, oda_id, giris, cikis, kisi_sayisi):
        """sp_rezervasyon_olustur: kapasite/tarih kontrolu + INSERT.
        Cakisma kontrolunu veritabanindaki TRIGGER yapar."""
        db.call_proc("sp_rezervasyon_olustur", (misafir_id, oda_id, giris, cikis, kisi_sayisi))

    def find_latest(self, misafir_id, oda_id, giris, cikis):
        return db.fetch_one(
            """
            SELECT rezervasyon_id FROM rezervasyon
            WHERE misafir_id = %s AND oda_id = %s AND giris_tarihi = %s
              AND cikis_tarihi = %s AND durum <> 'iptal'
            ORDER BY rezervasyon_id DESC LIMIT 1
            """,
            (misafir_id, oda_id, giris, cikis),
        )

    def detail_view(self, rezervasyon_id):
        return db.fetch_one(
            "SELECT * FROM vw_rezervasyon_detay WHERE rezervasyon_id = %s", (rezervasyon_id,)
        )

    def for_guest(self, misafir_id):
        """Misafirin kendi rezervasyonlari (vw_rezervasyon_detay uzerinden)."""
        return db.fetch_all(
            """
            SELECT * FROM vw_rezervasyon_detay
            WHERE rezervasyon_id IN (SELECT rezervasyon_id FROM rezervasyon WHERE misafir_id = %s)
            ORDER BY giris_tarihi DESC
            """,
            (misafir_id,),
        )

    def all_detail(self, durum=None):
        if durum:
            return db.fetch_all(
                "SELECT * FROM vw_rezervasyon_detay WHERE durum = %s ORDER BY giris_tarihi",
                (durum,),
            )
        return db.fetch_all("SELECT * FROM vw_rezervasyon_detay ORDER BY giris_tarihi")

    def today_view(self):
        """vw_gunluk_giris_cikis: bugun giris/cikis yapacak misafirler."""
        return db.fetch_all(
            "SELECT * FROM vw_gunluk_giris_cikis ORDER BY islem_turu, oda_numarasi"
        )

    def has_stay(self, rezervasyon_id):
        return db.fetch_one(
            "SELECT 1 AS x FROM konaklama WHERE rezervasyon_id = %s", (rezervasyon_id,)
        ) is not None

    def set_status(self, rezervasyon_id, durum):
        db.execute(
            "UPDATE rezervasyon SET durum = %s WHERE rezervasyon_id = %s",
            (durum, rezervasyon_id),
        )
