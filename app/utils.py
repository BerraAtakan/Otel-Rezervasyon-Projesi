"""Kucuk yardimci fonksiyonlar (dogrulama, tarih cevirme)."""
from datetime import date, datetime

from flask import request

from .errors import ApiError


def get_json_body():
    body = request.get_json(silent=True)
    if not isinstance(body, dict):
        raise ApiError("Gecerli bir JSON govdesi gonderilmeli.", 400)
    return body


def require_fields(data, fields):
    missing = [f for f in fields if data.get(f) is None or data.get(f) == ""]
    if missing:
        raise ApiError("Eksik alanlar: " + ", ".join(missing), 400)


def parse_date(value, field="tarih"):
    if isinstance(value, date):
        return value
    try:
        return datetime.strptime(str(value), "%Y-%m-%d").date()
    except (ValueError, TypeError):
        raise ApiError(f"{field} YYYY-AA-GG bicininde olmali (ornek 2026-12-31).", 400)


def parse_int(value, field):
    try:
        return int(value)
    except (ValueError, TypeError):
        raise ApiError(f"{field} sayi olmali.", 400)
