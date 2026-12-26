// Resepsiyon ekranlari: bugun, oda panosu, rezervasyonlar, aktif konaklamalar (+ check-in / check-out)
import { api } from "../api.js";
import {
  alan, bildir, bos, bugunISO, durumAdi, geceSayisi, h, hataBildir, modalAc, para, rozet, sayfaBasligi,
  sayfaliTablo, secenekler, tablo, tarih, temizle, yukle, yukleniyor,
} from "../ui.js";

// ---------- Ortak islemler ----------
export async function checkInYap(rezervasyon, sonra) {
  try {
    const s = await api.post("/api/reception/check-in", { rezervasyon_id: rezervasyon.rezervasyon_id });
    bildir(`${s.konaklama?.misafir_adi || "Misafir"} · oda ${s.konaklama?.oda_numarasi || rezervasyon.oda_numarasi}`, "ok", "Check-in tamamlandı");
    await sonra?.();
  } catch (e) { hataBildir(e); }
}

export async function checkOutAc(k, sonra) {
  let kalemler = { kalemler: [], toplam_hizmet: 0 };
  try { kalemler = await api.get(`/api/reception/stays/${k.konaklama_id}/services`); } catch { /* hizmet yoksa devam */ }
  const odeme = { deger: "kart" };
  const secim = h("div.radio-cards", {}, [["kart", "Kart"], ["nakit", "Nakit"]].map(([v, ad]) =>
    h("label", {}, h("input", { type: "radio", name: "odeme", value: v, checked: v === "kart", onchange: () => { odeme.deger = v; } }), ad)));

  modalAc({
    baslik: `Check-out · Oda ${k.oda_numarasi}`,
    icerik: h("div.stack", { style: "gap:1rem" },
      h("dl.dl", {},
        h("dt", {}, "Misafir"), h("dd", {}, k.misafir_adi),
        h("dt", {}, "Giriş"), h("dd", {}, tarih(k.gercek_giris, true)),
        h("dt", {}, "Ek hizmetler"), h("dd.num", {}, kalemler.kalemler.length ? para(kalemler.toplam_hizmet) : "Yok")),
      h("p.muted", { style: "font-size:.9rem" }, "Konaklama ücreti sezon fiyatlarına göre hesaplanır. Ödeme, çıkış ve oda durumu tek işlemde kaydedilir; bir adım başarısız olursa hiçbiri uygulanmaz."),
      h("div.field", {}, h("span.label", {}, "Ödeme türü"), secim)),
    dugmeler: [{
      ad: "Check-out yap ve ödemeyi al",
      onclick: async (kapat) => {
        try {
          const s = await api.post("/api/reception/check-out", { konaklama_id: k.konaklama_id, odeme_turu: odeme.deger });
          kapat();
          makbuz(k, s, odeme.deger);
          await sonra?.();
        } catch (e) {
          kapat();
          bildir(`${e.message} İşlem geri alındı; konaklama ve oda durumu değişmedi.`, "bad", "Check-out yapılamadı");
        }
      },
    }],
  });
}

function makbuz(k, sonuc, odemeTuru) {
  const d = sonuc.hesap_dokumu || {};
  modalAc({
    baslik: "Check-out tamamlandı",
    kapatEtiketi: "Kapat",
    icerik: h("div.stack", { style: "gap:1rem" },
      h("p.muted", {}, `Oda ${k.oda_numarasi} temizlik için işaretlendi.`),
      h("dl.dl", {},
        h("dt", {}, "Misafir"), h("dd", {}, k.misafir_adi),
        d.gece_sayisi != null ? [h("dt", {}, "Gece sayısı"), h("dd.num", {}, d.gece_sayisi)] : null,
        d.konaklama_ucreti != null ? [h("dt", {}, "Konaklama ücreti"), h("dd.num", {}, para(d.konaklama_ucreti))] : null,
        d.ek_hizmet_ucreti != null ? [h("dt", {}, "Ek hizmetler"), h("dd.num", {}, para(d.ek_hizmet_ucreti))] : null,
        h("dt", {}, "Ödeme türü"), h("dd", {}, odemeTuru === "kart" ? "Kart" : "Nakit"),
        d.toplam_tutar != null ? [h("dt.total", {}, "Tahsil edilen"), h("dd.total.num", {}, para(d.toplam_tutar))] : null)),
  });
}

export function hizmetEkleAc(k, sonra) {
  const sec = h("select.input");
  const adet = h("input.input", { type: "number", min: 1, max: 99, value: 1 });
  api.get("/api/extra-services").then((l) => {
    sec.append(...secenekler(l.map((x) => [x.hizmet_id, `${x.hizmet_adi} · ${para(x.birim_fiyat)}`])));
  });
  modalAc({
    baslik: `Ek hizmet ekle · Oda ${k.oda_numarasi}`,
    icerik: h("div.form-grid", {}, alan("Hizmet", sec), alan("Adet", adet)),
    dugmeler: [{
      ad: "Hizmeti ekle",
      onclick: async (kapat) => {
        try {
          await api.post(`/api/reception/stays/${k.konaklama_id}/services`, { hizmet_id: Number(sec.value), adet: Number(adet.value) });
          kapat();
          bildir("Hizmet konaklama hesabına eklendi.", "ok");
          await sonra?.();
        } catch (e) { hataBildir(e); }
      },
    }],
  });
}

const kpi = (v, l) => h("div.kpi", {}, h("div.v.num", {}, v), h("div.l", {}, l));

// ---------- Bugun ----------
export async function bugun() {
  const kap = h("div");
  async function ciz() {
    const [liste, aktif, odalar] = await Promise.all([
      api.get("/api/reception/today"), api.get("/api/reception/stays/active"), api.get("/api/reception/rooms/status"),
    ]);
    const konaklamaBul = (rezId) => aktif.find((a) => a.rezervasyon_id === rezId);
    const girisler = liste.filter((x) => x.islem_turu === "Giris");
    const cikislar = liste.filter((x) => x.islem_turu === "Cikis");
    const bosOda = odalar.filter((o) => o.oda_durumu === "bos").length;

    temizle(kap).append(h("div.stack", {},
      h("div.kpis", {}, kpi(girisler.length, "Bugün gelecek"), kpi(cikislar.length, "Bugün ayrılacak"),
        kpi(aktif.length, "Konaklayan misafir"), kpi(bosOda, "Hazır boş oda")),
      h("div.grid-2", {},
        h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Gelenler")),
          tablo([
            { baslik: "Misafir", goster: (x) => `${x.ad} ${x.soyad}` },
            { baslik: "Oda", goster: (x) => h("b", {}, x.oda_numarasi) },
            { baslik: "Çıkış", goster: (x) => tarih(x.cikis_tarihi) },
            { baslik: "", sinif: "actions", goster: (x) => konaklamaBul(x.rezervasyon_id)
              ? h("span.badge.ok", {}, "Giriş yapıldı")
              : h("button.btn.small", { type: "button", onclick: () => checkInYap(x, ciz) }, "Check-in") },
          ], girisler, { bosMesaj: "Bugün gelecek misafir yok." })),
        h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Ayrılanlar")),
          tablo([
            { baslik: "Misafir", goster: (x) => `${x.ad} ${x.soyad}` },
            { baslik: "Oda", goster: (x) => h("b", {}, x.oda_numarasi) },
            { baslik: "Giriş", goster: (x) => tarih(x.giris_tarihi) },
            { baslik: "", sinif: "actions", goster: (x) => {
              const k = konaklamaBul(x.rezervasyon_id);
              return k ? h("button.btn.amber.small", { type: "button", onclick: () => checkOutAc(k, ciz) }, "Check-out")
                : h("span.faint", {}, "Konaklama kapalı");
            } },
          ], cikislar, { bosMesaj: "Bugün ayrılacak misafir yok." })))));
  }
  await ciz();
  return h("div.stack", {}, sayfaBasligi("Bugün", tarih(bugunISO()) + " tarihli giriş ve çıkışlar."), kap);
}

// ---------- Oda panosu ----------
const DURUMLAR = ["bos", "dolu", "temizlikte", "bakimda"];

export async function odaPanosu() {
  const kap = h("div");
  let filtre = null;

  async function ciz() {
    const odalar = await api.get("/api/reception/rooms/status");
    const sayim = Object.fromEntries(DURUMLAR.map((d) => [d, odalar.filter((o) => o.oda_durumu === d).length]));
    const katlar = new Map();
    for (const o of odalar) {
      const kat = Math.floor(Number(o.oda_numarasi) / 100) || 0;
      if (!katlar.has(kat)) katlar.set(kat, []);
      katlar.get(kat).push(o);
    }

    const filtreler = h("div.legend", { role: "group", "aria-label": "Duruma göre filtrele" },
      h("button.chip", { type: "button", "aria-pressed": filtre === null, onclick: () => { filtre = null; ciz(); } }, "Tümü", h("span.c", {}, odalar.length)),
      DURUMLAR.map((d) => h("button.chip", { type: "button", "aria-pressed": filtre === d, onclick: () => { filtre = filtre === d ? null : d; ciz(); } },
        h(`span.dot.${d}`), durumAdi(d), h("span.c", {}, sayim[d]))));

    const pano = h("div.rack", {}, [...katlar.entries()].sort((a, b) => a[0] - b[0]).map(([kat, liste]) =>
      h("div.rack-floor", {}, h("h3", {}, `${kat}. kat`),
        h("div.rack-hooks", {}, liste.map((o) =>
          h("button.key", {
            type: "button", "data-s": o.oda_durumu, class: filtre && filtre !== o.oda_durumu ? "dim" : "",
            "aria-label": `Oda ${o.oda_numarasi}, ${o.tip_adi}, ${durumAdi(o.oda_durumu)}`,
            onclick: () => odaModali(o, ciz),
          }, h("span.n", {}, o.oda_numarasi), h("span.t", {}, o.tip_adi), h("span.s", {}, durumAdi(o.oda_durumu))))))));

    temizle(kap).append(h("div.stack", {}, filtreler, pano));
  }
  await ciz();
  return h("div.stack", {},
    sayfaBasligi("Oda panosu", "Her anahtar bir oda. Duruma göre renklenir; ayrıntı ve işlem için anahtara tıklayın."), kap);
}

async function odaModali(o, sonra) {
  const govde = h("div.stack", { style: "gap:1rem" },
    h("dl.dl", {},
      h("dt", {}, "Oda tipi"), h("dd", {}, o.tip_adi),
      h("dt", {}, "Durum"), h("dd", {}, rozet(o.oda_durumu)),
      h("dt", {}, "Son temizlik"), h("dd", {}, o.son_temizlik_tarihi ? tarih(o.son_temizlik_tarihi, true) : "Kayıt yok")));
  const dugmeler = [];
  let kapatModal;

  if (o.oda_durumu === "temizlikte") {
    const personel = h("select.input");
    const durum = h("select.input", {}, secenekler([["tamamlandi", "Tamamlandı (oda boşa çıkar)"], ["yapiliyor", "Yapılıyor"]]));
    api.get("/api/reception/housekeepers").then((l) =>
      personel.append(...secenekler(l.map((p) => [p.personel_id, `${p.ad} ${p.soyad}`]))));
    govde.append(h("div.form-grid", {}, alan("Temizleyen personel", personel), alan("Temizlik durumu", durum)));
    dugmeler.push({
      ad: "Temizlik kaydı ekle",
      onclick: async (kapat) => {
        try {
          await api.post("/api/reception/cleaning", { oda_id: o.oda_id, personel_id: Number(personel.value), durum: durum.value });
          kapat();
          bildir(durum.value === "tamamlandi" ? `Oda ${o.oda_numarasi} temizlendi ve boşa çıktı.` : "Temizlik kaydı eklendi.", "ok");
          await sonra();
        } catch (e) { hataBildir(e); }
      },
    });
  } else if (o.oda_durumu === "dolu") {
    const aktif = await api.get("/api/reception/stays/active").catch(() => []);
    const k = aktif.find((a) => a.oda_numarasi === o.oda_numarasi);
    if (k) {
      govde.append(h("div.alert.info", {}, `${k.misafir_adi} bu odada kalıyor (giriş: ${tarih(k.gercek_giris, true)}).`));
      dugmeler.push({ ad: "Check-out yap", sinif: "amber", onclick: async (kapat) => { kapat(); checkOutAc(k, sonra); } });
    } else govde.append(h("p.muted", {}, "Aktif konaklama kaydı bulunamadı."));
  } else if (o.oda_durumu === "bos") {
    govde.append(h("p.muted", {}, "Oda temiz ve rezervasyona hazır."));
  } else {
    govde.append(h("p.muted", {}, "Oda bakımda; yönetici Odalar sayfasından durumu değiştirebilir."));
  }
  kapatModal = modalAc({ baslik: `Oda ${o.oda_numarasi}`, icerik: govde, dugmeler, kapatEtiketi: "Kapat" });
}

// ---------- Rezervasyonlar ----------
export async function rezervasyonlar() {
  const kap = h("div");
  const durum = h("select.input", { style: "width:auto", "aria-label": "Durum" },
    secenekler([["", "Tüm durumlar"], ["onayli", "Onaylı"], ["beklemede", "Beklemede"], ["tamamlandi", "Tamamlandı"], ["iptal", "İptal"]], "onayli"));
  const ara = h("input.input", { type: "search", placeholder: "Misafir veya oda ara", style: "width:min(260px,100%)", "aria-label": "Ara" });
  let veri = [];
  const bugunTarih = bugunISO();

  function ciz() {
    const q = ara.value.trim().toLocaleLowerCase("tr");
    const liste = veri.filter((r) => !q || `${r.misafir_adi} ${r.oda_numarasi} ${r.telefon || ""}`.toLocaleLowerCase("tr").includes(q));
    temizle(kap).append(h("div.panel", {}, sayfaliTablo([
      { baslik: "No", goster: (r) => `#${r.rezervasyon_id}`, sinif: "num" },
      { baslik: "Misafir", goster: (r) => h("span", {}, h("b", {}, r.misafir_adi), h("br"), h("span.faint", {}, r.telefon || "")) },
      { baslik: "Oda", goster: (r) => `${r.oda_numarasi} · ${r.oda_tipi}` },
      { baslik: "Giriş", goster: (r) => tarih(r.giris_tarihi) },
      { baslik: "Çıkış", goster: (r) => tarih(r.cikis_tarihi) },
      { baslik: "Durum", goster: (r) => rozet(r.durum) },
      { baslik: "", sinif: "actions", goster: (r) => {
        if (r.durum !== "onayli") return null;
        const zamaniVar = r.giris_tarihi <= bugunTarih && r.cikis_tarihi > bugunTarih;
        return h("button.btn.small", {
          type: "button", disabled: !zamaniVar,
          title: zamaniVar ? "Check-in yap" : "Check-in yalnızca konaklama tarihleri içinde yapılabilir",
          onclick: () => checkInYap(r, yenile),
        }, "Check-in");
      } },
    ], liste, { bosMesaj: "Bu filtreyle eşleşen rezervasyon yok." })));
  }
  async function yenile() {
    temizle(kap).append(yukleniyor());
    try {
      veri = await api.get("/api/reception/reservations" + (durum.value ? `?durum=${durum.value}` : ""));
      ciz();
    } catch (e) { temizle(kap).append(h("div.alert.bad", {}, e.message)); }
  }
  durum.addEventListener("change", yenile);
  ara.addEventListener("input", ciz);
  await yenile();
  return h("div.stack", {},
    sayfaBasligi("Rezervasyonlar", "Check-in, konaklama tarihleri içinde onaylı rezervasyonlar için yapılabilir.", durum, ara), kap);
}

// ---------- Aktif konaklamalar ----------
export async function konaklamalar() {
  const kap = h("div");
  async function ciz() {
    const aktif = await api.get("/api/reception/stays/active");
    if (!aktif.length) { temizle(kap).append(h("div.panel", {}, bos("Şu an konaklayan misafir yok", "Check-in yapılan misafirler burada görünür."))); return; }
    temizle(kap).append(h("div.stays", {}, aktif.map((k) => kart(k))));
  }
  function kart(k) {
    const hizmetKutusu = h("div.lines");
    const yenileHizmet = async () => {
      try {
        const s = await api.get(`/api/reception/stays/${k.konaklama_id}/services`);
        temizle(hizmetKutusu);
        if (!s.kalemler.length) hizmetKutusu.append(h("span.faint", {}, "Ek hizmet yok"));
        s.kalemler.forEach((x) => hizmetKutusu.append(h("div", {}, h("span", {}, `${x.adet} × ${x.hizmet_adi}`), h("span.num", {}, para(x.tutar)))));
        if (s.kalemler.length) hizmetKutusu.append(h("div", { style: "font-weight:600;border-top:1px solid var(--line-soft);padding-top:.3rem" }, h("span", {}, "Hizmet toplamı"), h("span.num", {}, para(s.toplam_hizmet))));
      } catch (e) { temizle(hizmetKutusu).append(h("span.faint", {}, e.message)); }
    };
    yenileHizmet();
    const gece = Math.max(0, geceSayisi(String(k.gercek_giris).slice(0, 10), bugunISO()));
    return h("article.stay", {},
      h("div.stay-top", {}, h("div", {}, h("div.room", {}, k.oda_numarasi), h("span.muted", {}, k.oda_tipi)),
        h("div", { style: "text-align:right" }, h("b", {}, k.misafir_adi), h("br"), h("span.faint", { style: "font-size:.85rem" }, `${gece} gecedir konaklıyor`))),
      h("div.stay-body", {}, h("div.lines", {}, h("div", {}, h("span.muted", {}, "Giriş"), h("span", {}, tarih(k.gercek_giris, true))),
        h("div", {}, h("span.muted", {}, "Karşılayan"), h("span", {}, k.giris_personeli || "—"))), hizmetKutusu),
      h("div.stay-foot", {},
        h("button.btn.secondary.small", { type: "button", onclick: () => hizmetEkleAc(k, yenileHizmet) }, "Hizmet ekle"),
        h("button.btn.amber.small", { type: "button", onclick: () => checkOutAc(k, ciz) }, "Check-out")));
  }
  await ciz();
  return h("div.stack", {}, sayfaBasligi("Aktif konaklamalar", "Odada kalan misafirler. Ek hizmet ekleyin veya check-out yapın."), kap);
}
