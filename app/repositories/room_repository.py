"""Oda, oda tipi, sezon fiyati ve ek hizmet tablolarina erisim."""
from .. import db
from ..entities import EkHizmet, Oda, OdaTipi, SezonFiyati
from .base import BaseRepository


class OdaTipiRepository(BaseRepository):
    def __init__(self):
        super().__init__(OdaTipi)


class EkHizmetRepository(BaseRepository):
    def __init__(self):
        super().__init__(EkHizmet)


class SezonFiyatiRepository(BaseRepository):
    def __init__(self):
        super().__init__(SezonFiyati)

    def for_room_type(self, oda_tipi_id):
        return db.fetch_all(
            "SELECT * FROM sezonfiyati WHERE oda_tipi_id = %s ORDER BY baslangic_tarihi",
            (oda_tipi_id,),
        )


class OdaRepository(BaseRepository):
    def __init__(self):
        super().__init__(Oda)

    def find_by_id_for_update(self, oda_id):
        """Odayi okur ve satiri KILITLER (islem bitene kadar). Ayni oda icin es zamanli
        rezervasyonlar sirayla islenir; boylece cift rezervasyon ve deadlock olmaz."""
        row = db.fetch_one("SELECT * FROM oda WHERE oda_id = %s FOR UPDATE", (oda_id,))
        return Oda.from_row(row) if row else None

    def search_available(self, oda_tipi_id, giris, cikis, kisi_sayisi):
        """sp_bos_oda_ara saklı prosedurunu cagirir."""
        return db.call_proc("sp_bos_oda_ara", (oda_tipi_id, giris, cikis, kisi_sayisi))

    def status_view(self):
        """vw_oda_durum_temizlik gorunumu (oda durumu + son temizlik tarihi)."""
        return db.fetch_all("SELECT * FROM vw_oda_durum_temizlik ORDER BY oda_numarasi")
