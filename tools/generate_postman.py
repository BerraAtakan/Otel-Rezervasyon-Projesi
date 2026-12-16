"""Swagger tanimindan Postman koleksiyonu uretir (veritabani gerekmez).

Kullanim (proje klasorunden):
    python tools/generate_postman.py

Cikti: postman/Otel_API.postman_collection.json

Koleksiyonun calisma mantigi:
  * Her rolun kendi token degiskeni vardir (token_misafir / token_resepsiyon / token_yonetici);
    klasorler dogru token'i otomatik kullanir. Koleksiyonu bastan sona (Runner / Newman) calistirabilirsiniz.
  * "0 - Giris" klasorundeki istekler ilk calistirilmalidir (Runner'da zaten ilk siradadir).
  * POST ile olusturulan kayitlarin id'leri degiskenlere yazilir; PUT/DELETE bunlari kullanir.
    Olusturulmadiysa 999999 kullanilir (404 doner, gercek veri silinmez).
  * Her istekte "5xx olmamali" kontrolu vardir.
  * Tam calistirma icin veritabani temiz olmalidir (SQL dosyalarini yeniden calistirin):
    ayni gun ikinci calistirmada kayit/rezervasyon cakismalari (409) dogal olarak olusur.
"""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app import create_app  # noqa: E402

CIKTI = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                     "postman", "Otel_API.postman_collection.json")

# Klasor -> kullanilacak token degiskeni
KLASOR_TOKEN = {
    "Misafir": "token_misafir",
    "Kimlik Dogrulama": "token_misafir",
    "Resepsiyon": "token_resepsiyon",
}

ID_KAYDET = [
    "var j = pm.response.json();",
    "var k = Object.keys(j).find(function (x) { return x.endsWith('_id'); });",
    "if (pm.response.code === 201 && k) { pm.collectionVariables.set('%s', j[k]); }",
]

BUGUN_SCRIPT = [
    "function p(n) { return (n < 10 ? '0' : '') + n; }",
    "function f(d) { return d.getFullYear() + '-' + p(d.getMonth() + 1) + '-' + p(d.getDate()); }",
    "var d = new Date();",
    "var e = new Date(d.getTime() + 2 * 86400000);",
    "pm.collectionVariables.set('bugun', f(d));",
    "pm.collectionVariables.set('bugun_2', f(e));",
]

SUNUCU_HATASI_YOK = [
    "pm.test('Sunucu hatasi (5xx) yok', function () { pm.expect(pm.response.code).to.be.below(500); });",
]

# Resepsiyon klasorunde mantikli calisma sirasi
RESEPSIYON_SIRASI = ["/today", "/reservations", "/stays/active", "/rooms/status", "/check-in",
                     "POST /stays/{konaklama_id}/services", "GET /stays/{konaklama_id}/services",
                     "/check-out", "/cleaning", "/total"]


def token_script(degisken):
    return [
        "if (pm.response.code === 200) {",
        f"    pm.collectionVariables.set('{degisken}', pm.response.json().access_token);",
        "}",
    ]


def olay(tur, satirlar):
    return {"listen": tur, "script": {"type": "text/javascript", "exec": satirlar}}


def ornek_deger(prop):
    if "example" in prop:
        return prop["example"]
    return {"integer": 1, "number": 1, "boolean": True}.get(prop.get("type"), "")


def govde_olustur(param):
    schema = param.get("schema", {})
    if "example" in schema:
        return schema["example"]
    return {k: ornek_deger(v) for k, v in schema.get("properties", {}).items()}


def degisken_adi(path):
    """/api/admin/season-prices/{record_id} -> season_prices_id"""
    return path.split("/")[3].replace("-", "_") + "_id"


def istek_olustur(path, method, op):
    if "{record_id}" in path and method in ("put", "delete"):
        # Guvenlik: POST ile olusturulan kaydin id'si kullanilir; olusturulmadiysa 999999 (404).
        yol = path.replace("{record_id}", "{{" + degisken_adi(path) + "}}")
    elif "{rezervasyon_id}" in path and method == "delete":
        yol = path.replace("{rezervasyon_id}", "{{iptal_id}}")
    elif "{konaklama_id}" in path:
        yol = path.replace("{konaklama_id}", "2")
    else:
        yol = re.sub(r"\{[^}]+\}", "1", path)
    sorgu, govde = [], None
    for p in op.get("parameters", []):
        if p.get("in") == "query":
            sorgu.append({"key": p["name"], "value": str(p.get("example", "")),
                          "disabled": not p.get("required", False)})
        elif p.get("in") == "body":
            govde = govde_olustur(p)

    url = {
        "raw": "{{base_url}}" + yol + ("?" + "&".join(f"{q['key']}={q['value']}" for q in sorgu
                                                     if not q["disabled"]) if any(
            not q["disabled"] for q in sorgu) else ""),
        "host": ["{{base_url}}"],
        "path": [s for s in yol.split("/") if s],
        "query": sorgu,
    }
    istek = {"method": method.upper(), "header": [], "url": url}
    if govde is not None:
        istek["header"].append({"key": "Content-Type", "value": "application/json"})
        istek["body"] = {"mode": "raw", "raw": json.dumps(govde, indent=2, ensure_ascii=False),
                         "options": {"raw": {"language": "json"}}}
    if "security" not in op:  # token gerektirmeyen uc nokta
        istek["auth"] = {"type": "noauth"}
    if op.get("description"):
        istek["description"] = op["description"]
    return istek


def govde_yaz(istek, nesne):
    istek["body"] = {"mode": "raw", "raw": json.dumps(nesne, indent=2, ensure_ascii=False),
                     "options": {"raw": {"language": "json"}}}


def main():
    spec = create_app().test_client().get("/apispec_1.json").get_json()
    klasorler = {}

    for path, metodlar in spec["paths"].items():
        for method, op in metodlar.items():
            tag = (op.get("tags") or ["Diger"])[0]
            ad = f"{method.upper()} {op.get('summary', path)}"
            item = {"name": ad, "request": istek_olustur(path, method, op)}
            olaylar = []

            if method == "post" and path.startswith("/api/admin/") and path.count("/") == 3 \
                    and path.split("/")[3] != "users":
                olaylar.append(olay("test", [l % degisken_adi(path + "/x") if "%s" in l else l
                                             for l in ID_KAYDET]))

            if method == "post" and path == "/api/reservations":
                # Bugun baslayan rezervasyon: check-in adiminda kullanilir
                item["name"] = "POST Rezervasyon yap (bugun baslayan, check-in icin)"
                govde_yaz(item["request"], {"oda_id": 5, "giris_tarihi": "{{bugun}}",
                                            "cikis_tarihi": "{{bugun_2}}", "kisi_sayisi": 2})
                olaylar.append(olay("prerequest", BUGUN_SCRIPT))
                olaylar.append(olay("test", [
                    "if (pm.response.code === 201) { pm.collectionVariables.set("
                    "'rezervasyon_id', pm.response.json().rezervasyon_id); }"]))

            if path == "/api/reception/check-in":
                item["request"]["body"]["raw"] = '{\n  "rezervasyon_id": {{rezervasyon_id}}\n}'

            olaylar.append(olay("test", SUNUCU_HATASI_YOK))
            item["event"] = olaylar
            item["_yol"] = f"{method.upper()} {path}"
            klasorler.setdefault(tag, []).append(item)

    # Misafir: iptal denemesi icin ayri (ileri tarihli) bir rezervasyon, DELETE'ten once
    misafir = klasorler["Misafir"]
    iptal_istek = json.loads(json.dumps(next(
        i for i in misafir if i["_yol"] == "POST /api/reservations")["request"]))
    govde_yaz(iptal_istek, {"oda_id": 6, "giris_tarihi": "2027-06-01",
                            "cikis_tarihi": "2027-06-03", "kisi_sayisi": 2})
    iptal_item = {
        "name": "POST Rezervasyon yap (iptal denemesi icin, ileri tarih)",
        "request": iptal_istek,
        "event": [olay("test", ["if (pm.response.code === 201) { pm.collectionVariables.set("
                                "'iptal_id', pm.response.json().rezervasyon_id); }"]),
                  olay("test", SUNUCU_HATASI_YOK)],
        "_yol": "POST /api/reservations#iptal",
    }
    sira_misafir = {"GET /api/rooms/available": 0, "POST /api/reservations": 1,
                    "GET /api/reservations/my": 2, "POST /api/reservations#iptal": 3,
                    "DELETE /api/reservations/{rezervasyon_id}": 4, "GET /api/stays/my": 5}
    misafir.append(iptal_item)
    misafir.sort(key=lambda i: sira_misafir.get(i["_yol"], 99))

    # Resepsiyon: mantikli calisma sirasi
    def sira(item):
        for i, anahtar in enumerate(RESEPSIYON_SIRASI):
            if " " in anahtar:
                m, y = anahtar.split(" ", 1)
                if item["_yol"] == f"{m} /api/reception{y}":
                    return i
            elif item["_yol"].endswith("/api/reception" + anahtar) or \
                    item["_yol"].endswith("/api/reception" + anahtar.rstrip("/")):
                return i
            elif anahtar == "/total" and item["_yol"].endswith("/total"):
                return i
        return 99
    klasorler["Resepsiyon"].sort(key=sira)
    for items in klasorler.values():
        for it in items:
            it.pop("_yol", None)

    # Rol bazli giris istekleri (her biri kendi token degiskenini doldurur)
    giris = []
    for ad, kullanici, degisken in [("Misafir", "ahmet.yilmaz", "token_misafir"),
                                    ("Resepsiyon", "resepsiyon1", "token_resepsiyon"),
                                    ("Yonetici", "yonetici", "token_yonetici")]:
        giris.append({
            "name": f"Giris - {ad} ({kullanici})",
            "event": [olay("test", token_script(degisken)), olay("test", SUNUCU_HATASI_YOK)],
            "request": {
                "method": "POST", "auth": {"type": "noauth"},
                "header": [{"key": "Content-Type", "value": "application/json"}],
                "body": {"mode": "raw", "options": {"raw": {"language": "json"}},
                         "raw": json.dumps({"kullanici_adi": kullanici, "sifre": "Otel1234!"})},
                "url": {"raw": "{{base_url}}/api/auth/login", "host": ["{{base_url}}"],
                        "path": ["api", "auth", "login"]},
            },
        })

    def bearer(degisken):
        return {"type": "bearer", "bearer": [{"key": "token", "value": "{{" + degisken + "}}",
                                              "type": "string"}]}

    klasor_listesi = []
    for tag, items in sorted(klasorler.items()):
        klasor = {"name": tag, "item": items}
        if tag in KLASOR_TOKEN:
            klasor["auth"] = bearer(KLASOR_TOKEN[tag])
        elif tag.startswith("Yonetici"):
            klasor["auth"] = bearer("token_yonetici")
        klasor_listesi.append(klasor)

    koleksiyon = {
        "info": {
            "name": "Otel Rezervasyon API",
            "description": (
                "Once '0 - Giris' klasorundeki uc giris istegini calistirin (Runner'da zaten ilk siradadir). "
                "Her rolun token'i ayri degiskende saklanir; klasorler dogru token'i otomatik kullanir. "
                "Koleksiyonu bastan sona calistirmak icin veritabani temiz olmalidir "
                "(otel_rezervasyon.sql + duzeltmeler.sql + python set_passwords.py)."),
            "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json",
        },
        "auth": bearer("token_misafir"),
        "variable": (
            [{"key": "base_url", "value": "http://localhost:5000"}]
            + [{"key": k, "value": ""} for k in ("token_misafir", "token_resepsiyon", "token_yonetici",
                                                  "bugun", "bugun_2")]
            # POST ile olusturulan kayitlarin id'leri. Baslangic 999999: POST calistirilmadan
            # PUT/DELETE gonderilirse 404 doner, gercek kayitlar silinmez.
            + [{"key": k, "value": "999999"} for k in ("rezervasyon_id", "iptal_id")]
            + [{"key": ad + "_id", "value": "999999"} for ad in
               ("room_types", "rooms", "season_prices", "extra_services", "staff")]
        ),
        "item": [{"name": "0 - Giris (once bunlari calistirin)", "item": giris}] + klasor_listesi,
    }

    os.makedirs(os.path.dirname(CIKTI), exist_ok=True)
    with open(CIKTI, "w", encoding="utf-8") as f:
        json.dump(koleksiyon, f, indent=2, ensure_ascii=False)
    toplam = sum(len(v) for v in klasorler.values())
    print(f"{toplam} istek + 3 giris istegi yazildi: {CIKTI}")


if __name__ == "__main__":
    main()
