"""Raporlar ve islem gecmisi (IslemLog)."""
import json

from .. import db


class RaporRepository:
    def monthly(self, yil, ay):
        """sp_aylik_doluluk_gelir_raporu saklı prosedurunu cagirir."""
        rows = db.call_proc("sp_aylik_doluluk_gelir_raporu", (yil, ay))
        return rows[0] if rows else None

    def logs(self, limit=50, tablo_adi=None):
        if tablo_adi:
            rows = db.fetch_all(
                "SELECT * FROM islemlog WHERE tablo_adi = %s ORDER BY log_id DESC LIMIT %s",
                (tablo_adi, limit),
            )
        else:
            rows = db.fetch_all("SELECT * FROM islemlog ORDER BY log_id DESC LIMIT %s", (limit,))
        # JSON sutunlari bazen metin olarak gelir; sozluge cevir
        for r in rows:
            for key in ("eski_deger", "yeni_deger"):
                if isinstance(r.get(key), (str, bytes)):
                    try:
                        r[key] = json.loads(r[key])
                    except ValueError:
                        pass
        return rows
