"""Kullanici, misafir ve personel tablolarina erisim."""
from .. import db
from ..entities import Kullanici, Misafir, Personel
from .base import BaseRepository


class MisafirRepository(BaseRepository):
    def __init__(self):
        super().__init__(Misafir)

    def find_by_tc(self, tc_pasaport_no):
        row = db.fetch_one(
            "SELECT misafir_id FROM misafir WHERE tc_pasaport_no = %s", (tc_pasaport_no,)
        )
        return row["misafir_id"] if row else None


class PersonelRepository(BaseRepository):
    def __init__(self):
        super().__init__(Personel)


class KullaniciRepository(BaseRepository):
    def __init__(self):
        super().__init__(Kullanici)

    def find_by_username(self, kullanici_adi):
        row = db.fetch_one(
            "SELECT * FROM kullanici WHERE kullanici_adi = %s", (kullanici_adi,)
        )
        return Kullanici.from_row(row) if row else None

    def username_exists(self, kullanici_adi):
        return db.fetch_one(
            "SELECT 1 AS x FROM kullanici WHERE kullanici_adi = %s", (kullanici_adi,)
        ) is not None

    def list_with_owner(self):
        """Kullanicilari sahibinin adiyla birlikte listeler (sifre hash'i yok)."""
        return db.fetch_all(
            """
            SELECT k.kullanici_id, k.kullanici_adi, k.rol, k.misafir_id, k.personel_id,
                   COALESCE(CONCAT(m.ad, ' ', m.soyad), CONCAT(p.ad, ' ', p.soyad)) AS sahip
            FROM kullanici k
            LEFT JOIN misafir m ON k.misafir_id = m.misafir_id
            LEFT JOIN personel p ON k.personel_id = p.personel_id
            ORDER BY k.kullanici_id
            """
        )
