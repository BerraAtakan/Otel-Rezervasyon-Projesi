// Uygulama iskeleti: yonlendirme (hash), yetki kontrolu, kenar cubugu.
import { api, oturum, oturumSil, oturumDolduDinle } from "./api.js";
import { bildir, h, ikon, ROL_ADI, temizle, yukleniyor } from "./ui.js";
import girisSayfasi from "./views/auth.js";
import * as misafir from "./views/guest.js";
import * as resepsiyon from "./views/reception.js";
import * as yonetici from "./views/admin.js";

const M = ["misafir"];
const P = ["resepsiyon", "yonetici"];
const Y = ["yonetici"];

// yol -> {roller, baslik, ikon, grup, goster}
const ROTALAR = {
  "/oda-ara": { roller: M, baslik: "Oda ara", ikon: "ara", goster: misafir.odaAra },
  "/rezervasyonlarim": { roller: M, baslik: "Rezervasyonlarım", ikon: "takvim", goster: misafir.rezervasyonlarim },
  "/konaklamalarim": { roller: M, baslik: "Konaklamalarım", ikon: "yatak", goster: misafir.konaklamalarim },

  "/bugun": { roller: P, baslik: "Bugün", ikon: "ev", grup: "Resepsiyon", goster: resepsiyon.bugun },
  "/oda-panosu": { roller: P, baslik: "Oda panosu", ikon: "anahtar", grup: "Resepsiyon", goster: resepsiyon.odaPanosu },
  "/rezervasyonlar": { roller: P, baslik: "Rezervasyonlar", ikon: "takvim", grup: "Resepsiyon", goster: resepsiyon.rezervasyonlar },
  "/konaklamalar": { roller: P, baslik: "Aktif konaklamalar", ikon: "yatak", grup: "Resepsiyon", goster: resepsiyon.konaklamalar },

  "/panel": { roller: Y, baslik: "Raporlar", ikon: "grafik", grup: "Yönetim", goster: yonetici.panel },
  "/konaklama-gecmisi": { roller: Y, baslik: "Konaklama geçmişi", ikon: "liste", grup: "Yönetim", goster: yonetici.konaklamaGecmisi },
  "/gunluk": { roller: Y, baslik: "İşlem günlüğü", ikon: "gunluk", grup: "Yönetim", goster: yonetici.gunluk },
  "/odalar": { roller: Y, baslik: "Odalar", ikon: "anahtar", grup: "Tanımlar", goster: () => yonetici.kayitSayfasi("odalar") },
  "/oda-tipleri": { roller: Y, baslik: "Oda tipleri", ikon: "ayar", grup: "Tanımlar", goster: () => yonetici.kayitSayfasi("oda-tipleri") },
  "/sezon-fiyatlari": { roller: Y, baslik: "Sezon fiyatları", ikon: "fiyat", grup: "Tanımlar", goster: () => yonetici.kayitSayfasi("sezon-fiyatlari") },
  "/ek-hizmetler": { roller: Y, baslik: "Ek hizmetler", ikon: "liste", grup: "Tanımlar", goster: () => yonetici.kayitSayfasi("ek-hizmetler") },
  "/personel": { roller: Y, baslik: "Personel", ikon: "kullanici", grup: "Tanımlar", goster: () => yonetici.kayitSayfasi("personel") },
  "/hesaplar": { roller: Y, baslik: "Hesaplar", ikon: "kullanici", grup: "Tanımlar", goster: yonetici.hesaplar },
  "/fiyatlar": { roller: ["misafir", ...P], baslik: "Fiyatlar", ikon: "fiyat", goster: misafir.fiyatlar },
};

const ANA_SAYFA = { misafir: "/oda-ara", resepsiyon: "/bugun", yonetici: "/panel" };
const kok = document.getElementById("app");

export const git = (yol) => { location.hash = "#" + yol; };

oturumDolduDinle(() => {
  bildir("Oturum süresi doldu, lütfen tekrar giriş yapın.", "bad");
  git("/giris");
});

function yol() {
  const h0 = location.hash.replace(/^#/, "");
  return h0 || "/";
}

function menu(rol) {
  const ogeler = Object.entries(ROTALAR).filter(([, r]) => r.roller.includes(rol));
  const kutu = h("nav.nav", { "aria-label": "Ana menü" });
  let sonGrup = null;
  for (const [adres, r] of ogeler) {
    const grup = r.grup || (sonGrup ? "Genel" : null);
    if (grup && grup !== sonGrup) kutu.append(h("div.nav-group", {}, grup));
    sonGrup = grup;
    kutu.append(h("a", { href: "#" + adres, "data-yol": adres }, ikon(r.ikon), r.baslik));
  }
  return kutu;
}

const MARKA = () => h("a.brand", { href: "#/" },
  (() => {
    const s = document.createElementNS("http://www.w3.org/2000/svg", "svg");
    s.setAttribute("viewBox", "0 0 32 32"); s.setAttribute("class", "brand-mark"); s.setAttribute("aria-hidden", "true");
    s.innerHTML = '<rect width="32" height="32" rx="8" fill="#18656e"/><path d="M5 19c3-4 5-4 8 0s5 4 8 0 4-3 6-1M5 13c3-4 5-4 8 0s5 4 8 0 4-3 6-1" fill="none" stroke="#f0c987" stroke-width="2.2" stroke-linecap="round"/>';
    return s;
  })(),
  h("span", {}, h("b", {}, "Karadeniz Otel"), h("small", {}, "Rezervasyon ve konaklama")));

function iskeletiKur(o) {
  const yan = h("aside.sidebar", { id: "yan" },
    MARKA(),
    menu(o.rol),
    h("div.who", {},
      h("div", {}, h("div.name", {}, o.kullanici_adi), h("div.role", {}, ROL_ADI[o.rol] || o.rol)),
      h("button.btn.small", { type: "button", onclick: cikis }, ikon("kapi"), "Çıkış yap")));
  const ust = h("div.topbar", {}, MARKA(),
    h("button", { type: "button", "aria-controls": "yan", "aria-expanded": "false", onclick: (e) => {
      const ac = yan.classList.toggle("open");
      e.currentTarget.setAttribute("aria-expanded", ac);
    } }, "Menü"));
  const ana = h("main.main", { id: "icerik", tabindex: "-1" });
  temizle(kok).append(h("div.shell", {}, yan, h("div", {}, ust, ana)));
  yan.addEventListener("click", (e) => { if (e.target.closest("a")) yan.classList.remove("open"); });
  return { yan, ana };
}

async function cikis() {
  oturumSil();
  git("/giris");
}

let cizim = 0;
async function yonlendir() {
  const benim = ++cizim;
  const adres = yol();
  const o = oturum();

  if (adres === "/giris") {
    if (o) return git(ANA_SAYFA[o.rol]);
    document.title = "Giriş · Karadeniz Otel";
    temizle(kok).append(await girisSayfasi((yeni) => git(ANA_SAYFA[yeni.rol])));
    return;
  }
  if (!o) return git("/giris");
  if (adres === "/") return git(ANA_SAYFA[o.rol]);

  const rota = ROTALAR[adres];
  if (!rota || !rota.roller.includes(o.rol)) {
    bildir("Bu sayfaya erişim yetkiniz yok.", "bad");
    return git(ANA_SAYFA[o.rol]);
  }

  let kabuk = document.querySelector(".shell");
  const mevcutRol = kabuk?.dataset.rol;
  let ana;
  if (!kabuk || mevcutRol !== o.rol) {
    ({ ana } = iskeletiKur(o));
    document.querySelector(".shell").dataset.rol = o.rol;
  } else {
    ana = document.getElementById("icerik");
  }
  document.querySelectorAll(".nav a").forEach((a) => {
    if (a.dataset.yol === adres) a.setAttribute("aria-current", "page"); else a.removeAttribute("aria-current");
  });
  document.title = `${rota.baslik} · Karadeniz Otel`;
  temizle(ana).append(yukleniyor());
  try {
    const icerik = await rota.goster({ oturum: o, git });
    if (benim !== cizim) return; // arada baska sayfaya gecildi
    temizle(ana).append(icerik);
    window.scrollTo(0, 0);
  } catch (e) {
    if (benim !== cizim) return;
    temizle(ana).append(h("div.alert.bad", {}, e.message || "Sayfa yüklenemedi."));
  }
}

window.addEventListener("hashchange", yonlendir);
yonlendir();
