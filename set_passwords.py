"""Test kullanicilarinin sifrelerini gercek (hash'li) sifrelerle degistirir.

SQL dosyasindaki kullanicilarin sifresi 'TEST_HASH_001' gibi sahte degerlerdir,
bu yuzden giris yapilamaz. Bu betik hepsine ayni test sifresini atar.

Kullanim:
    python set_passwords.py              (sifre: Otel1234!)
    python set_passwords.py BaskaSifre1  (kendi sifrenizi verin)

Sadece gelistirme/test icindir. Gercek sistemde herkes kendi sifresini belirler.
"""
import sys

import pymysql

from app.config import Config
from app.services.auth_service import hash_password

VARSAYILAN_SIFRE = "Otel1234!"


def main():
    sifre = sys.argv[1] if len(sys.argv) > 1 else VARSAYILAN_SIFRE
    conn = pymysql.connect(
        host=Config.DB_HOST, port=Config.DB_PORT, user=Config.DB_USER,
        password=Config.DB_PASSWORD, database=Config.DB_NAME, charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor,
    )
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT kullanici_id, kullanici_adi, rol FROM kullanici ORDER BY kullanici_id")
            kullanicilar = cur.fetchall()
            for k in kullanicilar:
                cur.execute(
                    "UPDATE kullanici SET sifre_hash = %s WHERE kullanici_id = %s",
                    (hash_password(sifre), k["kullanici_id"]),
                )
        conn.commit()
    finally:
        conn.close()

    print(f"{len(kullanicilar)} kullanicinin sifresi '{sifre}' olarak ayarlandi:\n")
    for k in kullanicilar:
        print(f"  {k['kullanici_adi']:<16} rol: {k['rol']}")


if __name__ == "__main__":
    main()
