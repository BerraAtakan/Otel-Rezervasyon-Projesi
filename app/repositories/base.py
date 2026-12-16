"""Genel CRUD islemlerini yapan temel repository.

Sutun adlari sadece Entity.WRITABLE listesinden alinir (SQL injection'a karsi
guvenli); degerler her zaman %s parametresi ile gonderilir.
"""
from .. import db
from ..errors import ApiError


class BaseRepository:
    def __init__(self, entity):
        self.entity = entity

    def find_all(self, where="", params=(), order_by=None):
        e = self.entity
        sql = f"SELECT * FROM `{e.TABLE}`"
        if where:
            sql += f" WHERE {where}"
        sql += f" ORDER BY {order_by or e.PK}"
        return [e.from_row(r) for r in db.fetch_all(sql, params)]

    def find_by_id(self, record_id):
        e = self.entity
        row = db.fetch_one(f"SELECT * FROM `{e.TABLE}` WHERE `{e.PK}` = %s", (record_id,))
        return e.from_row(row) if row else None

    def insert(self, data):
        e = self.entity
        cols = [c for c in e.WRITABLE if c in data]
        if not cols:
            raise ApiError("Kaydedilecek alan gonderilmedi.", 400)
        col_sql = ", ".join(f"`{c}`" for c in cols)
        ph_sql = ", ".join(["%s"] * len(cols))
        return db.insert(
            f"INSERT INTO `{e.TABLE}` ({col_sql}) VALUES ({ph_sql})",
            [data[c] for c in cols],
        )

    def update(self, record_id, data):
        e = self.entity
        cols = [c for c in e.WRITABLE if c in data]
        if not cols:
            raise ApiError("Guncellenecek alan gonderilmedi.", 400)
        set_sql = ", ".join(f"`{c}` = %s" for c in cols)
        db.execute(
            f"UPDATE `{e.TABLE}` SET {set_sql} WHERE `{e.PK}` = %s",
            [data[c] for c in cols] + [record_id],
        )

    def delete(self, record_id):
        e = self.entity
        db.execute(f"DELETE FROM `{e.TABLE}` WHERE `{e.PK}` = %s", (record_id,))
