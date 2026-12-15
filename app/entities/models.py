"""Entity katmani: her sinif veritabanindaki bir tabloyu temsil eder.

TABLE     : tablo adi
PK        : birincil anahtar
WRITABLE  : API uzerinden yazilabilen (INSERT/UPDATE) sutunlar
REQUIRED  : kayit olustururken zorunlu alanlar
HIDDEN    : API cevaplarinda gizlenen alanlar (ornegin sifre)
"""
from dataclasses import asdict, dataclass, fields
from datetime import date, datetime
from decimal import Decimal
from typing import Any, ClassVar, Optional, Tuple


class Entity:
    TABLE: ClassVar[str] = ""
    PK: ClassVar[str] = ""
    WRITABLE: ClassVar[Tuple[str, ...]] = ()
    REQUIRED: ClassVar[Tuple[str, ...]] = ()
    HIDDEN: ClassVar[Tuple[str, ...]] = ()

    @classmethod
    def from_row(cls, row):
        names = {f.name for f in fields(cls)}
        return cls(**{k: v for k, v in row.items() if k in names})

    def to_dict(self):
        data = asdict(self)
        for h in self.HIDDEN:
            data.pop(h, None)
        return data


@dataclass
class OdaTipi(Entity):
    TABLE: ClassVar[str] = "odatipi"
    PK: ClassVar[str] = "oda_tipi_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = ("tip_adi", "kapasite", "aciklama", "temel_fiyat")
    REQUIRED: ClassVar[Tuple[str, ...]] = ("tip_adi", "kapasite", "temel_fiyat")

    oda_tipi_id: Optional[int] = None
    tip_adi: str = ""
    kapasite: int = 0
    aciklama: Optional[str] = None
    temel_fiyat: Decimal = Decimal("0")


@dataclass
class Oda(Entity):
    TABLE: ClassVar[str] = "oda"
    PK: ClassVar[str] = "oda_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = ("oda_numarasi", "kat", "oda_tipi_id", "durum")
    REQUIRED: ClassVar[Tuple[str, ...]] = ("oda_numarasi", "kat", "oda_tipi_id")

    oda_id: Optional[int] = None
    oda_numarasi: str = ""
    kat: int = 0
    oda_tipi_id: int = 0
    durum: str = "bos"


@dataclass
class SezonFiyati(Entity):
    TABLE: ClassVar[str] = "sezonfiyati"
    PK: ClassVar[str] = "sezon_fiyati_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = (
        "oda_tipi_id", "baslangic_tarihi", "bitis_tarihi", "gecelik_fiyat",
    )
    REQUIRED: ClassVar[Tuple[str, ...]] = WRITABLE

    sezon_fiyati_id: Optional[int] = None
    oda_tipi_id: int = 0
    baslangic_tarihi: Optional[date] = None
    bitis_tarihi: Optional[date] = None
    gecelik_fiyat: Decimal = Decimal("0")


@dataclass
class EkHizmet(Entity):
    TABLE: ClassVar[str] = "ekhizmet"
    PK: ClassVar[str] = "hizmet_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = ("hizmet_adi", "birim_fiyat")
    REQUIRED: ClassVar[Tuple[str, ...]] = WRITABLE

    hizmet_id: Optional[int] = None
    hizmet_adi: str = ""
    birim_fiyat: Decimal = Decimal("0")


@dataclass
class Personel(Entity):
    TABLE: ClassVar[str] = "personel"
    PK: ClassVar[str] = "personel_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = ("ad", "soyad", "gorev", "ise_giris_tarihi")
    REQUIRED: ClassVar[Tuple[str, ...]] = WRITABLE

    personel_id: Optional[int] = None
    ad: str = ""
    soyad: str = ""
    gorev: str = ""
    ise_giris_tarihi: Optional[date] = None


@dataclass
class Misafir(Entity):
    TABLE: ClassVar[str] = "misafir"
    PK: ClassVar[str] = "misafir_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = (
        "ad", "soyad", "tc_pasaport_no", "telefon", "eposta", "dogum_tarihi",
    )
    REQUIRED: ClassVar[Tuple[str, ...]] = ("ad", "soyad", "tc_pasaport_no")

    misafir_id: Optional[int] = None
    ad: str = ""
    soyad: str = ""
    tc_pasaport_no: str = ""
    telefon: Optional[str] = None
    eposta: Optional[str] = None
    dogum_tarihi: Optional[date] = None


@dataclass
class Kullanici(Entity):
    TABLE: ClassVar[str] = "kullanici"
    PK: ClassVar[str] = "kullanici_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = (
        "kullanici_adi", "sifre_hash", "rol", "misafir_id", "personel_id",
    )
    REQUIRED: ClassVar[Tuple[str, ...]] = ("kullanici_adi", "sifre_hash", "rol")
    HIDDEN: ClassVar[Tuple[str, ...]] = ("sifre_hash",)

    kullanici_id: Optional[int] = None
    kullanici_adi: str = ""
    sifre_hash: str = ""
    rol: str = ""
    misafir_id: Optional[int] = None
    personel_id: Optional[int] = None


@dataclass
class Rezervasyon(Entity):
    TABLE: ClassVar[str] = "rezervasyon"
    PK: ClassVar[str] = "rezervasyon_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = (
        "misafir_id", "oda_id", "giris_tarihi", "cikis_tarihi", "kisi_sayisi", "durum",
    )
    REQUIRED: ClassVar[Tuple[str, ...]] = (
        "misafir_id", "oda_id", "giris_tarihi", "cikis_tarihi", "kisi_sayisi",
    )

    rezervasyon_id: Optional[int] = None
    misafir_id: int = 0
    oda_id: int = 0
    giris_tarihi: Optional[date] = None
    cikis_tarihi: Optional[date] = None
    kisi_sayisi: int = 0
    durum: str = "beklemede"
    olusturma_tarihi: Optional[datetime] = None


@dataclass
class Konaklama(Entity):
    TABLE: ClassVar[str] = "konaklama"
    PK: ClassVar[str] = "konaklama_id"

    konaklama_id: Optional[int] = None
    rezervasyon_id: int = 0
    gercek_giris: Optional[datetime] = None
    gercek_cikis: Optional[datetime] = None
    giris_personel_id: int = 0
    cikis_personel_id: Optional[int] = None


@dataclass
class KonaklamaHizmeti(Entity):
    TABLE: ClassVar[str] = "konaklamahizmeti"
    PK: ClassVar[str] = "konaklama_hizmet_id"

    konaklama_hizmet_id: Optional[int] = None
    konaklama_id: int = 0
    hizmet_id: int = 0
    adet: int = 1
    hizmet_tarihi: Optional[datetime] = None
    uygulanan_birim_fiyat: Decimal = Decimal("0")


@dataclass
class Odeme(Entity):
    TABLE: ClassVar[str] = "odeme"
    PK: ClassVar[str] = "odeme_id"

    odeme_id: Optional[int] = None
    konaklama_id: int = 0
    tutar: Decimal = Decimal("0")
    odeme_turu: str = "nakit"
    odeme_tarihi: Optional[datetime] = None


@dataclass
class TemizlikKaydi(Entity):
    TABLE: ClassVar[str] = "temizlikkaydi"
    PK: ClassVar[str] = "temizlik_id"
    WRITABLE: ClassVar[Tuple[str, ...]] = ("oda_id", "personel_id", "durum")
    REQUIRED: ClassVar[Tuple[str, ...]] = ("oda_id", "personel_id")

    temizlik_id: Optional[int] = None
    oda_id: int = 0
    personel_id: int = 0
    tarih: Optional[datetime] = None
    durum: str = "bekliyor"


@dataclass
class IslemLog(Entity):
    TABLE: ClassVar[str] = "islemlog"
    PK: ClassVar[str] = "log_id"

    log_id: Optional[int] = None
    tablo_adi: str = ""
    kayit_id: int = 0
    islem_turu: str = ""
    eski_deger: Any = None
    yeni_deger: Any = None
    islem_tarihi: Optional[datetime] = None
