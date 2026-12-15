"""Veritabani baglantisi ve yardimci fonksiyonlar.

Her istek (request) icin tek bir baglanti acilir, istek bitince kapatilir.
Yazma islemleri yapan servisler commit() cagirmalidir; hata olursa
baglanti kapanirken islem otomatik geri alinir (ROLLBACK).
"""
import pymysql
from flask import current_app, g


def get_connection():
    if "db" not in g:
        cfg = current_app.config
        g.db = pymysql.connect(
            host=cfg["DB_HOST"],
            port=cfg["DB_PORT"],
            user=cfg["DB_USER"],
            password=cfg["DB_PASSWORD"],
            database=cfg["DB_NAME"],
            charset="utf8mb4",
            cursorclass=pymysql.cursors.DictCursor,
            autocommit=False,
        )
    return g.db


def close_connection(exc=None):
    conn = g.pop("db", None)
    if conn is not None:
        try:
            conn.rollback()  # commit edilmemis bir sey kaldiysa geri al
        except pymysql.err.MySQLError:
            pass
        conn.close()


def init_app(app):
    app.teardown_appcontext(close_connection)


# ---------- Yardimci fonksiyonlar ----------

def fetch_all(sql, params=()):
    with get_connection().cursor() as cur:
        cur.execute(sql, params)
        return list(cur.fetchall())


def fetch_one(sql, params=()):
    with get_connection().cursor() as cur:
        cur.execute(sql, params)
        return cur.fetchone()


def execute(sql, params=()):
    """INSERT/UPDATE/DELETE calistirir, etkilenen satir sayisini dondurur."""
    with get_connection().cursor() as cur:
        cur.execute(sql, params)
        return cur.rowcount


def insert(sql, params=()):
    """INSERT calistirir, yeni kaydin AUTO_INCREMENT id'sini dondurur."""
    with get_connection().cursor() as cur:
        cur.execute(sql, params)
        return cur.lastrowid


def call_proc(name, args=()):
    """Saklı prosedur (STORED PROCEDURE) cagirir, ilk sonuc kumesini dondurur."""
    with get_connection().cursor() as cur:
        cur.callproc(name, args)
        rows = list(cur.fetchall())
        while cur.nextset():  # kalan sonuc kumelerini tuket
            pass
        return rows


def commit():
    get_connection().commit()


def rollback():
    get_connection().rollback()
