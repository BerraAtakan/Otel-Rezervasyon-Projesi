// Yonetici ekranlari: raporlar (grafikler), tanimlar (CRUD), hesaplar, konaklama gecmisi, islem gunlugu
import { api } from "../api.js";
import {
  alan, AY_ADLARI, bildir, bos, GOREV_ADI, h, hataBildir, modalAc, onayla, para, ROL_ADI, rozet, sayfaBasligi,
  sayfaliTablo, secenekler, tablo, tarih, temizle, yukleniyor,
} from "../ui.js";

const RENK = { deniz: "#18656e", findik: "#b7791f", murekkep: "#10272f", acik: "#cfd9da", yesil: "#2f7d4f", kirmizi: "#b3402f", gri: "#6e868d" };

// ---------------- Raporlar ----------------
export async function panel() {
  const yilGirdi = h("input.input", { type: "number", min: 2000, max: 2100, value: new Date().getFullYear(), style: "width:110px", "aria-label": "Yıl" });
  const govde = h("div");
  const grafikler = [];

  async function ciz() {
    grafikler.splice(0).forEach((g) => g.destroy());
    temizle(govde).append(yukleniyor());
    const yil = Number(yilGirdi.value);
    try {
      const [yillik, odalar] = await Promise.all([
        api.get(`/api/admin/reports/yearly?yil=${yil}`), api.get("/api/reception/rooms/status"),
      ]);
      const gelir = yillik.reduce((t, a) => t + Number(a.toplam_gelir), 0);
      const dolu = yillik.filter((a) => a.dolu_oda_gece > 0);
      const ort = dolu.length ? dolu.reduce((t, a) => t + Number(a.doluluk_orani), 0) / dolu.length : 0;
      const enIyi = yillik.reduce((m, a) => (Number(a.toplam_gelir) > Number(m.toplam_gelir) ? a : m), yillik[0] || { toplam_gelir: 0, ay: 1 });
      const odaSayim = ["bos", "dolu", "temizlikte", "bakimda"].map((d) => odalar.filter((o) => o.oda_durumu === d).length);

      const c1 = h("canvas", { role: "img", "aria-label": `${yil} aylık gelir grafiği` });
      const c2 = h("canvas", { role: "img", "aria-label": `${yil} aylık doluluk oranı grafiği` });
      const c3 = h("canvas", { role: "img", "aria-label": "Oda durumları grafiği" });

      temizle(govde).append(h("div.stack", {},
        h("div.kpis", {},
          h("div.kpi", {}, h("div.v.num", {}, para(gelir)), h("div.l", {}, `${yil} toplam gelir`)),
          h("div.kpi", {}, h("div.v.num", {}, `%${ort.toFixed(1)}`), h("div.l", {}, "Ortalama doluluk (faal aylar)")),
          h("div.kpi", {}, h("div.v", {}, Number(enIyi.toplam_gelir) > 0 ? AY_ADLARI[enIyi.ay - 1] : "—"), h("div.l", {}, "En yüksek gelirli ay")),
          h("div.kpi", {}, h("div.v.num", {}, odalar.length), h("div.l", {}, "Toplam oda"))),
        h("div.grid-2", {},
          h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Aylık gelir")), h("div.panel-body", {}, h("div.chart-box", {}, c1))),
          h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Aylık doluluk oranı")), h("div.panel-body", {}, h("div.chart-box", {}, c2)))),
        h("div.grid-2", {},
          h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Oda durumları (şimdi)")), h("div.panel-body", {}, h("div.chart-box", {}, c3))),
          h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Aylık ayrıntı")),
            tablo([
              { baslik: "Ay", goster: (a) => AY_ADLARI[a.ay - 1] },
              { baslik: "Dolu oda-gece", sinif: "right num", goster: (a) => a.dolu_oda_gece },
              { baslik: "Doluluk", sinif: "right num", goster: (a) => `%${Number(a.doluluk_orani).toFixed(1)}` },
              { baslik: "Gelir", sinif: "right num", goster: (a) => para(a.toplam_gelir) },
            ], yillik)))));

      const aylar = AY_ADLARI.map((a) => a.slice(0, 3));
      const Chart = window.Chart;
      Chart.defaults.font.family = '"Instrument Sans", system-ui, sans-serif';
      Chart.defaults.color = "#3d565e";
      const ortak = { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } } };
      grafikler.push(new Chart(c1, {
        type: "bar",
        data: { labels: aylar, datasets: [{ data: yillik.map((a) => Number(a.toplam_gelir)), backgroundColor: RENK.deniz, borderRadius: 4 }] },
        options: { ...ortak, scales: { y: { beginAtZero: true, ticks: { callback: (v) => new Intl.NumberFormat("tr-TR").format(v) } }, x: { grid: { display: false } } },
          plugins: { legend: { display: false }, tooltip: { callbacks: { label: (c) => para(c.parsed.y) } } } },
      }));
      grafikler.push(new Chart(c2, {
        type: "line",
        data: { labels: aylar, datasets: [{ data: yillik.map((a) => Number(a.doluluk_orani)), borderColor: RENK.findik, backgroundColor: "rgba(183,121,31,.15)", fill: true, tension: .3, pointRadius: 3 }] },
        options: { ...ortak, scales: { y: { beginAtZero: true, suggestedMax: 100, ticks: { callback: (v) => `%${v}` } }, x: { grid: { display: false } } },
          plugins: { legend: { display: false }, tooltip: { callbacks: { label: (c) => `%${c.parsed.y}` } } } },
      }));
      grafikler.push(new Chart(c3, {
        type: "doughnut",
        data: { labels: ["Boş", "Dolu", "Temizlikte", "Bakımda"], datasets: [{ data: odaSayim, backgroundColor: [RENK.yesil, RENK.gri, RENK.findik, RENK.kirmizi], borderWidth: 2, borderColor: "#fbfcfc" }] },
        options: { responsive: true, maintainAspectRatio: false, cutout: "62%", plugins: { legend: { position: "right" } } },
      }));
    } catch (e) { temizle(govde).append(h("div.alert.bad", {}, e.message)); }
  }

  yilGirdi.addEventListener("change", ciz);
  await ciz();
  return h("div.stack", {},
    sayfaBasligi("Raporlar", "Aylık doluluk ve gelir (sp_aylik_doluluk_gelir_raporu) ve güncel oda durumu.",
      h("label", { class: "row", style: "gap:.5rem;font-weight:600" }, "Yıl", yilGirdi)), govde);
}

// ---------------- Tanim (CRUD) sayfalari ----------------
const DURUM_SEC = [["bos", "Boş"], ["dolu", "Dolu"], ["temizlikte", "Temizlikte"], ["bakimda", "Bakımda"]];
const GOREV_SEC = Object.entries(GOREV_ADI);

// alan tipleri: text | number | date | select(secenek: dizi veya async fonksiyon)
const KAYITLAR = {
  "odalar": {
    baslik: "Odalar", yol: "rooms", id: "oda_id", tekil: "oda",
    aciklama: "Otelin odaları. Oda durumu normalde check-in/out ve temizlik ile otomatik değişir.",
    alanlar: [
      { k: "oda_numarasi", e: "Oda numarası", t: "text" },
      { k: "kat", e: "Kat", t: "number" },
      { k: "oda_tipi_id", e: "Oda tipi", t: "select", secenek: "tipler" },
      { k: "durum", e: "Durum", t: "select", secenek: DURUM_SEC },
    ],
    kolonlar: (c) => [["Oda", (r) => h("b", {}, r.oda_numarasi)], ["Kat", (r) => r.kat], ["Tip", (r) => c.tipler[r.oda_tipi_id] || r.oda_tipi_id], ["Durum", (r) => rozet(r.durum)]],
  },
  "oda-tipleri": {
    baslik: "Oda tipleri", yol: "room-types", id: "oda_tipi_id", tekil: "oda tipi",
    aciklama: "Her tipin kapasitesi ve sezon dışı (temel) gecelik fiyatı.",
    alanlar: [
      { k: "tip_adi", e: "Tip adı", t: "text" },
      { k: "kapasite", e: "Kapasite (kişi)", t: "number" },
      { k: "temel_fiyat", e: "Temel gecelik fiyat (₺)", t: "number" },
      { k: "aciklama", e: "Açıklama", t: "text", opsiyonel: true },
    ],
    kolonlar: () => [["Tip", (r) => h("b", {}, r.tip_adi)], ["Kapasite", (r) => r.kapasite], ["Temel fiyat", (r) => para(r.temel_fiyat)], ["Açıklama", (r) => r.aciklama || "—"]],
  },
  "sezon-fiyatlari": {
    baslik: "Sezon fiyatları", yol: "season-prices", id: "sezon_fiyati_id", tekil: "sezon fiyatı",
    aciklama: "Aynı oda tipi için tarih aralıkları çakışamaz (veritabanı bunu kendisi denetler).",
    alanlar: [
      { k: "oda_tipi_id", e: "Oda tipi", t: "select", secenek: "tipler" },
      { k: "baslangic_tarihi", e: "Başlangıç", t: "date" },
      { k: "bitis_tarihi", e: "Bitiş", t: "date" },
      { k: "gecelik_fiyat", e: "Gecelik fiyat (₺)", t: "number" },
    ],
    kolonlar: (c) => [["Oda tipi", (r) => c.tipler[r.oda_tipi_id] || r.oda_tipi_id], ["Başlangıç", (r) => tarih(r.baslangic_tarihi)], ["Bitiş", (r) => tarih(r.bitis_tarihi)], ["Gecelik", (r) => para(r.gecelik_fiyat)]],
  },
  "ek-hizmetler": {
    baslik: "Ek hizmetler", yol: "extra-services", id: "hizmet_id", tekil: "hizmet",
    aciklama: "Konaklama sırasında hesaba eklenebilen hizmetler.",
    alanlar: [
      { k: "hizmet_adi", e: "Hizmet adı", t: "text" },
      { k: "birim_fiyat", e: "Birim fiyat (₺)", t: "number" },
    ],
    kolonlar: () => [["Hizmet", (r) => h("b", {}, r.hizmet_adi)], ["Birim fiyat", (r) => para(r.birim_fiyat)]],
  },
  "personel": {
    baslik: "Personel", yol: "staff", id: "personel_id", tekil: "personel",
    aciklama: "Otel çalışanları. Giriş hesabı için Hesaplar sayfasını kullanın.",
    alanlar: [
      { k: "ad", e: "Ad", t: "text" },
      { k: "soyad", e: "Soyad", t: "text" },
      { k: "gorev", e: "Görev", t: "select", secenek: GOREV_SEC },
      { k: "ise_giris_tarihi", e: "İşe giriş tarihi", t: "date" },
    ],
    kolonlar: () => [["Ad soyad", (r) => h("b", {}, `${r.ad} ${r.soyad}`)], ["Görev", (r) => GOREV_ADI[r.gorev] || r.gorev], ["İşe giriş", (r) => tarih(r.ise_giris_tarihi)]],
  },
};

export async function kayitSayfasi(ad) {
  const cfg = KAYITLAR[ad];
  const kap = h("div");
  const ctx = { tipler: {} };

  async function yukle() {
    temizle(kap).append(yukleniyor());
    const [liste, tipler] = await Promise.all([
      api.get(`/api/admin/${cfg.yol}`),
      ad === "odalar" || ad === "sezon-fiyatlari" ? api.get("/api/admin/room-types") : Promise.resolve([]),
    ]);
    ctx.tipler = Object.fromEntries(tipler.map((t) => [t.oda_tipi_id, t.tip_adi]));
    ctx.tipListesi = tipler;
    const kolonlar = cfg.kolonlar(ctx).map(([baslik, goster]) => ({ baslik, goster }));
    kolonlar.push({ baslik: "", sinif: "actions", goster: (r) => [
      h("button.btn.secondary.small", { type: "button", onclick: () => form(r) }, "Düzenle"),
      h("button.btn.danger.small", { type: "button", onclick: () => sil(r) }, "Sil"),
    ] });
    temizle(kap).append(h("div.panel", {}, sayfaliTablo(kolonlar, liste, { bosMesaj: "Henüz kayıt yok." })));
  }

  function form(kayit) {
    const duzenleme = !!kayit;
    const girdiler = {};
    const alanlar = cfg.alanlar.map((a) => {
      let g;
      const deger = kayit ? kayit[a.k] : "";
      if (a.t === "select") {
        const sec = a.secenek === "tipler" ? ctx.tipListesi.map((t) => [t.oda_tipi_id, t.tip_adi]) : a.secenek;
        g = h("select.input", {}, secenekler(sec, deger));
      } else if (a.t === "number") g = h("input.input", { type: "number", step: "any", min: 0, value: deger ?? "" });
      else if (a.t === "date") g = h("input.input", { type: "date", value: deger ?? "" });
      else g = h("input.input", { type: "text", value: deger ?? "" });
      girdiler[a.k] = g;
      return alan(a.e + (a.opsiyonel ? " (isteğe bağlı)" : ""), g);
    });
    const hata = h("div.alert.bad", { hidden: true, role: "alert" });
    modalAc({
      baslik: duzenleme ? `${cfg.tekil[0].toLocaleUpperCase("tr") + cfg.tekil.slice(1)} düzenle` : `Yeni ${cfg.tekil}`,
      icerik: h("div.stack", { style: "gap:1rem" }, h("div.form-grid", { style: "grid-template-columns:1fr 1fr" }, alanlar), hata),
      dugmeler: [{
        ad: duzenleme ? "Değişiklikleri kaydet" : "Kaydet",
        onclick: async (kapat) => {
          const govde = {};
          for (const a of cfg.alanlar) {
            const v = girdiler[a.k].value.trim?.() ?? girdiler[a.k].value;
            if (v === "" && a.opsiyonel) continue;
            if (v === "") { hata.hidden = false; hata.textContent = `"${a.e}" alanı boş bırakılamaz.`; return; }
            govde[a.k] = a.t === "number" || (a.t === "select" && /^\d+$/.test(v) && a.k.endsWith("_id")) ? Number(v) : v;
          }
          try {
            if (duzenleme) await api.put(`/api/admin/${cfg.yol}/${kayit[cfg.id]}`, govde);
            else await api.post(`/api/admin/${cfg.yol}`, govde);
            kapat();
            bildir(duzenleme ? "Kayıt güncellendi." : "Kayıt eklendi.", "ok");
            await yukle();
          } catch (e) { hata.hidden = false; hata.textContent = e.message; }
        },
      }],
    });
  }

  async function sil(r) {
    const evet = await onayla({ baslik: "Kayıt silinsin mi?", mesaj: "Bu işlem geri alınamaz. Başka kayıtlarla ilişkili bir kayıt silinemez.", onayEtiketi: "Sil", tehlike: true });
    if (!evet) return;
    try { await api.del(`/api/admin/${cfg.yol}/${r[cfg.id]}`); bildir("Kayıt silindi.", "ok"); await yukle(); }
    catch (e) { hataBildir(e); }
  }

  await yukle();
  return h("div.stack", {},
    sayfaBasligi(cfg.baslik, cfg.aciklama, h("button.btn", { type: "button", onclick: () => form(null) }, `Yeni ${cfg.tekil} ekle`)), kap);
}

// ---------------- Hesaplar ----------------
export async function hesaplar() {
  const kap = h("div");
  async function yukle() {
    temizle(kap).append(yukleniyor());
    const liste = await api.get("/api/admin/users");
    temizle(kap).append(h("div.panel", {}, sayfaliTablo([
      { baslik: "Kullanıcı adı", goster: (u) => h("b", {}, u.kullanici_adi) },
      { baslik: "Rol", goster: (u) => ROL_ADI[u.rol] || u.rol },
      { baslik: "Sahibi", goster: (u) => u.sahip || "—" },
    ], liste)));
  }
  async function yeni() {
    const personel = (await api.get("/api/admin/staff")).filter((p) => ["resepsiyon", "yonetici"].includes(p.gorev));
    const kad = h("input.input", { autocapitalize: "none" });
    const sifre = h("input.input", { type: "password", autocomplete: "new-password" });
    const kisi = h("select.input", {}, secenekler(personel.map((p) => [p.personel_id, `${p.ad} ${p.soyad} (${GOREV_ADI[p.gorev]})`])));
    const hata = h("div.alert.bad", { hidden: true, role: "alert" });
    modalAc({
      baslik: "Personel hesabı oluştur",
      icerik: h("div.stack", { style: "gap:1rem" },
        h("p.muted", { style: "font-size:.9rem" }, "Hesabın rolü, personelin görevinden belirlenir. Kat görevlilerine hesap açılmaz."),
        alan("Personel", kisi), h("div.form-grid", {}, alan("Kullanıcı adı", kad), alan("Şifre", sifre)), hata),
      dugmeler: [{
        ad: "Hesabı oluştur",
        onclick: async (kapat) => {
          const p = personel.find((x) => String(x.personel_id) === kisi.value);
          if (!p || !kad.value.trim() || !sifre.value) { hata.hidden = false; hata.textContent = "Tüm alanları doldurun."; return; }
          try {
            await api.post("/api/admin/users", { kullanici_adi: kad.value.trim(), sifre: sifre.value, rol: p.gorev, personel_id: p.personel_id });
            kapat(); bildir("Hesap oluşturuldu.", "ok"); await yukle();
          } catch (e) { hata.hidden = false; hata.textContent = e.message; }
        },
      }],
    });
  }
  await yukle();
  return h("div.stack", {}, sayfaBasligi("Hesaplar", "Sisteme giriş yapabilen kullanıcılar.", h("button.btn", { type: "button", onclick: () => yeni().catch(hataBildir) }, "Personel hesabı ekle")), kap);
}

// ---------------- Konaklama gecmisi ----------------
export async function konaklamaGecmisi() {
  const liste = await api.get("/api/admin/stays");
  return h("div.stack", {},
    sayfaBasligi("Konaklama geçmişi", "Tüm konaklamalar ve ödemeleri."),
    h("div.panel", {}, sayfaliTablo([
      { baslik: "Misafir", goster: (k) => h("b", {}, k.misafir_adi) },
      { baslik: "Oda", goster: (k) => `${k.oda_numarasi} · ${k.oda_tipi}` },
      { baslik: "Giriş", goster: (k) => tarih(k.gercek_giris, true) },
      { baslik: "Çıkış", goster: (k) => k.gercek_cikis ? tarih(k.gercek_cikis, true) : h("span.badge.ok", {}, "Konaklıyor") },
      { baslik: "Ödeme", sinif: "right num", goster: (k) => k.odeme_tutari != null ? `${para(k.odeme_tutari)} (${k.odeme_turu})` : "—" },
    ], liste)));
}

// ---------------- Islem gunlugu ----------------
const TABLO_ADI = { rezervasyon: "Rezervasyon", odeme: "Ödeme" };
const ISLEM_ADI = { INSERT: ["Eklendi", "ok"], UPDATE: ["Güncellendi", "info"], DELETE: ["Silindi", "bad"] };

export async function gunluk() {
  const kap = h("div");
  const tabloSec = h("select.input", { style: "width:auto", "aria-label": "Tablo" }, secenekler([["", "Tüm tablolar"], ["rezervasyon", "Rezervasyon"], ["odeme", "Ödeme"]]));
  async function yukle() {
    temizle(kap).append(yukleniyor());
    try {
      const liste = await api.get(`/api/admin/logs?limit=200${tabloSec.value ? "&tablo_adi=" + tabloSec.value : ""}`);
      temizle(kap).append(h("div.panel", {}, sayfaliTablo([
        { baslik: "Zaman", goster: (l) => tarih(l.islem_tarihi, true) },
        { baslik: "Tablo", goster: (l) => `${TABLO_ADI[l.tablo_adi] || l.tablo_adi} #${l.kayit_id}` },
        { baslik: "İşlem", goster: (l) => { const [a, s] = ISLEM_ADI[l.islem_turu] || [l.islem_turu, ""]; return h(`span.badge${s ? "." + s : ""}`, {}, a); } },
        { baslik: "Ayrıntı", goster: (l) => h("details.json", {}, h("summary", {}, "Göster"),
          l.eski_deger ? h("pre.code", {}, "Önce: " + JSON.stringify(l.eski_deger, null, 1)) : null,
          l.yeni_deger ? h("pre.code", {}, "Sonra: " + JSON.stringify(l.yeni_deger, null, 1)) : null) },
      ], liste, { bosMesaj: "Günlük kaydı yok." })));
    } catch (e) { temizle(kap).append(h("div.alert.bad", {}, e.message)); }
  }
  tabloSec.addEventListener("change", yukle);
  await yukle();
  return h("div.stack", {}, sayfaBasligi("İşlem günlüğü", "Rezervasyon ve ödeme değişiklikleri veritabanı TRIGGER'ları tarafından otomatik kaydedilir.", tabloSec), kap);
}
