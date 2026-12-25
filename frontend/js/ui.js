// Kucuk arayuz yardimcilari: DOM olusturma (XSS'e karsi textContent), bildirim, modal, bicimlendirme.

/** h("div.sinif", {onclick: fn}, "metin", baskaNode) */
export function h(etiket, ozellikler, ...cocuklar) {
  const [ad, ...siniflar] = etiket.split(".");
  const el = document.createElement(ad || "div");
  if (siniflar.length) el.className = siniflar.join(" ");
  for (const [k, v] of Object.entries(ozellikler || {})) {
    if (k.startsWith("aria-") && typeof v === "boolean") { el.setAttribute(k, String(v)); continue; }
    if (v === undefined || v === null || v === false) continue;
    if (k.startsWith("on") && typeof v === "function") el.addEventListener(k.slice(2), v);
    else if (k === "class") el.className += (el.className ? " " : "") + v;
    else if (k === "dataset") Object.assign(el.dataset, v);
    else if (v === true) el.setAttribute(k, "");
    else el.setAttribute(k, v);
  }
  ekle(el, cocuklar);
  return el;
}

function ekle(el, cocuklar) {
  for (const c of cocuklar.flat(Infinity)) {
    if (c === null || c === undefined || c === false) continue;
    el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  }
}

export function temizle(el) { el.replaceChildren(); return el; }

const AYLAR = ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"];
export const AY_ADLARI = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"];

/** "2026-12-15" veya "2026-12-15 14:00:00" -> "15 Ara 2026" (saat dilimi kaymasi olmadan) */
export function tarih(s, saatli = false) {
  if (!s) return "—";
  const m = String(s).match(/^(\d{4})-(\d{2})-(\d{2})(?:[ T](\d{2}):(\d{2}))?/);
  if (!m) return String(s);
  const metin = `${Number(m[3])} ${AYLAR[Number(m[2]) - 1]} ${m[1]}`;
  return saatli && m[4] ? `${metin}, ${m[4]}:${m[5]}` : metin;
}

export function para(n) {
  if (n === null || n === undefined || n === "") return "—";
  return new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", maximumFractionDigits: 2 }).format(Number(n));
}

export function bugunISO() {
  const d = new Date();
  const p = (x) => String(x).padStart(2, "0");
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
}

export function gunEkle(iso, gun) {
  const [y, m, d] = iso.split("-").map(Number);
  const t = new Date(y, m - 1, d + gun);
  const p = (x) => String(x).padStart(2, "0");
  return `${t.getFullYear()}-${p(t.getMonth() + 1)}-${p(t.getDate())}`;
}

export function geceSayisi(giris, cikis) {
  const [a, b, c] = giris.split("-").map(Number);
  const [x, y, z] = cikis.split("-").map(Number);
  return Math.round((Date.UTC(x, y - 1, z) - Date.UTC(a, b - 1, c)) / 86400000);
}

const DURUM = {
  onayli: ["Onaylı", "ok"], beklemede: ["Beklemede", "warn"], iptal: ["İptal", "bad"], tamamlandi: ["Tamamlandı", "info"],
  bos: ["Boş", "ok"], dolu: ["Dolu", ""], temizlikte: ["Temizlikte", "warn"], bakimda: ["Bakımda", "bad"],
  Giris: ["Giriş", "ok"], Cikis: ["Çıkış", "warn"],
  bekliyor: ["Bekliyor", "warn"], yapiliyor: ["Yapılıyor", "info"],
};
export const durumAdi = (d) => (DURUM[d] ? DURUM[d][0] : d);
export function rozet(durum) {
  const [ad, sinif] = DURUM[durum] || [durum, ""];
  return h(`span.badge${sinif ? "." + sinif : ""}`, {}, ad);
}

export const ROL_ADI = { misafir: "Misafir", resepsiyon: "Resepsiyon", yonetici: "Yönetici" };
export const GOREV_ADI = { yonetici: "Yönetici", resepsiyon: "Resepsiyon", kat_gorevlisi: "Kat görevlisi" };

// ---------- Bildirim ----------
function toastKutusu() {
  let k = document.querySelector(".toasts");
  if (!k) {
    k = h("div.toasts", { role: "status", "aria-live": "polite" });
    document.body.append(k);
  }
  return k;
}

export function bildir(mesaj, tur = "ok", baslik) {
  const t = h(`div.toast.${tur}`, {}, baslik ? h("b", {}, baslik) : null, mesaj);
  toastKutusu().append(t);
  setTimeout(() => t.remove(), tur === "bad" ? 7000 : 4000);
}

export const hataBildir = (e) => bildir(e.message || "Beklenmeyen bir hata oluştu.", "bad", "İşlem yapılamadı");

// ---------- Modal ----------
/** modalAc({baslik, icerik: Node, dugmeler: [{ad, sinif, onclick: async (kapat)=>{}}]}) */
export function modalAc({ baslik, icerik, dugmeler = [], kapatEtiketi = "Vazgeç" }) {
  const onceki = document.activeElement;
  const kapat = () => {
    overlay.remove();
    document.removeEventListener("keydown", tus);
    onceki?.focus?.();
  };
  const tus = (e) => { if (e.key === "Escape") kapat(); };
  const dugmeEl = dugmeler.map((d) =>
    h(`button.btn${d.sinif ? "." + d.sinif : ""}`, {
      type: "button",
      onclick: async (e) => {
        const b = e.currentTarget;
        b.disabled = true;
        try { await d.onclick(kapat); } finally { if (document.body.contains(b)) b.disabled = false; }
      },
    }, d.ad));
  const modal = h("div.modal", { role: "dialog", "aria-modal": "true", "aria-label": baslik },
    h("div.modal-head", {}, h("h2", {}, baslik), h("button.x", { type: "button", "aria-label": "Kapat", onclick: kapat }, "×")),
    h("div.modal-body", {}, icerik),
    h("div.modal-foot", {}, h("button.btn.secondary", { type: "button", onclick: kapat }, kapatEtiketi), dugmeEl));
  const overlay = h("div.overlay", { onmousedown: (e) => { if (e.target === overlay) kapat(); } }, modal);
  document.body.append(overlay);
  document.addEventListener("keydown", tus);
  (modal.querySelector("input, select, textarea") || modal.querySelector(".btn:not(.secondary)") || modal.querySelector(".x"))?.focus();
  return kapat;
}

export function onayla({ baslik, mesaj, onayEtiketi = "Onayla", tehlike = false }) {
  return new Promise((coz) => {
    let karar = false;
    const kapat = modalAc({
      baslik,
      icerik: h("p", { class: "muted" }, mesaj),
      dugmeler: [{ ad: onayEtiketi, sinif: tehlike ? "danger" : "", onclick: async (k) => { karar = true; k(); coz(true); } }],
    });
    // Vazgec / ESC / disari tiklama durumunda false don
    const izle = new MutationObserver(() => {
      if (!document.querySelector(".overlay")) { izle.disconnect(); if (!karar) coz(false); }
    });
    izle.observe(document.body, { childList: true });
    void kapat;
  });
}

// ---------- Ortak bilesenler ----------
export const yukleniyor = (metin = "Yükleniyor…") => h("div.loading", {}, h("div.spinner"), metin);

export function bos(baslik, aciklama, eylem) {
  return h("div.empty", {}, h("b", {}, baslik), aciklama ? h("p", {}, aciklama) : null, eylem || null);
}

export function sayfaBasligi(baslik, aciklama, ...sag) {
  return h("div.page-head", {},
    h("div", {}, h("h1", {}, baslik), aciklama ? h("p", {}, aciklama) : null),
    sag.length ? h("div.row", {}, sag) : null);
}

/** Tablo: kolonlar [{baslik, goster: (satir)=>Node|string, sinif}] */
export function tablo(kolonlar, satirlar, { bosMesaj = "Kayıt bulunamadı." } = {}) {
  if (!satirlar.length) return bos(bosMesaj);
  return h("div.table-wrap", {}, h("table.table", {},
    h("thead", {}, h("tr", {}, kolonlar.map((k) => h("th", { class: k.sinif }, k.baslik)))),
    h("tbody", {}, satirlar.map((s) =>
      h("tr", {}, kolonlar.map((k) => h("td", { class: k.sinif }, k.goster(s))))))));
}

/** Sayfalamali tablo: ayni kolonlarla, 20'serli */
export function sayfaliTablo(kolonlar, satirlar, opts = {}) {
  const boyut = opts.boyut || 20;
  let sayfa = 0;
  const kap = h("div");
  const ciz = () => {
    temizle(kap);
    const toplam = Math.max(1, Math.ceil(satirlar.length / boyut));
    sayfa = Math.min(sayfa, toplam - 1);
    kap.append(tablo(kolonlar, satirlar.slice(sayfa * boyut, (sayfa + 1) * boyut), opts));
    if (satirlar.length > boyut) {
      kap.append(h("div.pager", {},
        `${satirlar.length} kayıt · Sayfa ${sayfa + 1}/${toplam}`,
        h("button.btn.secondary.small", { disabled: sayfa === 0, onclick: () => { sayfa--; ciz(); } }, "Önceki"),
        h("button.btn.secondary.small", { disabled: sayfa >= toplam - 1, onclick: () => { sayfa++; ciz(); } }, "Sonraki")));
    }
  };
  ciz();
  return kap;
}

export function alan(etiket, girdi, ipucu) {
  const id = "f" + Math.random().toString(36).slice(2, 8);
  girdi.id = id;
  return h("div.field", {}, h("label", { for: id }, etiket), girdi, ipucu ? h("span.hint", {}, ipucu) : null);
}

export function secenekler(liste, secili) {
  return liste.map(([deger, ad]) => h("option", { value: deger, selected: String(deger) === String(secili) }, ad));
}

/** Verilen async fonksiyonu yukleniyor/hata durumlariyla bir kapsayiciya yazar. */
export async function yukle(kap, fn) {
  temizle(kap).append(yukleniyor());
  try {
    const icerik = await fn();
    temizle(kap).append(icerik);
  } catch (e) {
    temizle(kap).append(h("div.alert.bad", {}, e.message));
  }
}

export const ikon = (ad) => {
  const yollar = {
    ara: "M11 4a7 7 0 105 12l4 4M11 4a7 7 0 010 14",
    liste: "M5 6h14M5 12h14M5 18h14",
    ev: "M4 11l8-7 8 7v9H4z",
    fiyat: "M12 3v18M16 7.5c0-1.7-1.8-3-4-3s-4 1.3-4 3 1.8 2.6 4 3 4 1.3 4 3-1.8 3-4 3-4-1.3-4-3",
    takvim: "M5 5h14v15H5zM5 10h14M9 3v4M15 3v6",
    anahtar: "M8 15a4 4 0 110-8 4 4 0 010 8zm3-3l9 0m-3 0v3m-3-3v2",
    grafik: "M5 20V10m7 10V4m7 16v-7",
    kullanici: "M12 12a4 4 0 100-8 4 4 0 000 8zM4 20c0-4 4-6 8-6s8 2 8 6",
    ayar: "M4 7h10M18 7h2M4 17h2M10 17h10M14 5v4M8 15v4",
    gunluk: "M7 3h10v18H7zM10 8h4M10 12h4M10 16h2",
    kapi: "M9 4h9v16H9M3 12h10m-3-3l3 3-3 3",
    yatak: "M3 18V8m0 6h18v4M21 14v-3a3 3 0 00-3-3H11v6",
  };
  const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  svg.setAttribute("viewBox", "0 0 24 24");
  svg.setAttribute("fill", "none");
  svg.setAttribute("stroke", "currentColor");
  svg.setAttribute("stroke-width", "1.8");
  svg.setAttribute("stroke-linecap", "round");
  svg.setAttribute("stroke-linejoin", "round");
  svg.setAttribute("aria-hidden", "true");
  const p = document.createElementNS("http://www.w3.org/2000/svg", "path");
  p.setAttribute("d", yollar[ad] || yollar.liste);
  svg.append(p);
  return svg;
};
