// Giris / kayit ekrani
import { api, oturumKaydet } from "../api.js";
import { alan, h, hataBildir, para, temizle } from "../ui.js";

const DEMO = [
  ["Misafir", "ahmet.yilmaz"],
  ["Resepsiyon", "resepsiyon1"],
  ["Yönetici", "yonetici"],
];

async function oturumAc(kullanici_adi, sifre) {
  const s = await api.post("/api/auth/login", { kullanici_adi, sifre }, { sessiz401: true });
  oturumKaydet(s);
  return s;
}

export default async function girisSayfasi(girisSonrasi) {
  let tipler = [];
  try { tipler = await api.get("/api/room-types"); } catch { /* sunucu kapaliysa form yine de gorunsun */ }

  const hata = h("div.alert.bad", { hidden: true, role: "alert" });
  const formKap = h("div");
  let mod = "giris";

  const hataGoster = (e) => { hata.hidden = false; hata.textContent = e.message; };

  function girisFormu() {
    const kad = h("input.input", { name: "kullanici_adi", autocomplete: "username", required: true, autocapitalize: "none" });
    const sifre = h("input.input", { name: "sifre", type: "password", autocomplete: "current-password", required: true });
    const dugme = h("button.btn.block", { type: "submit" }, "Giriş yap");
    const form = h("form", { class: "stack", style: "gap:1rem", novalidate: true,
      onsubmit: async (e) => {
        e.preventDefault();
        hata.hidden = true;
        if (!kad.value.trim() || !sifre.value) return hataGoster(new Error("Kullanıcı adı ve şifre gerekli."));
        dugme.disabled = true;
        try { girisSonrasi(await oturumAc(kad.value.trim(), sifre.value)); }
        catch (err) { hataGoster(err); } finally { dugme.disabled = false; }
      } },
      alan("Kullanıcı adı", kad), alan("Şifre", sifre), dugme);

    const demo = h("div.demo", {},
      h("div", {}, h("b", {}, "Demo hesaplar"), h("p.muted", { style: "font-size:.85rem" }, "Sunum için hazır kullanıcılar (şifre: Otel1234!). Birine tıklayın, alanlar dolsun.")),
      h("div.chips", {}, DEMO.map(([ad, k]) =>
        h("button.chip", { type: "button", onclick: () => { kad.value = k; sifre.value = "Otel1234!"; sifre.focus(); } }, ad))));
    return h("div.stack", {}, form, demo);
  }

  function kayitFormu() {
    const g = (ad, tip = "text", ozel = {}) => h("input.input", { name: ad, type: tip, ...ozel });
    const ad = g("ad", "text", { required: true, autocomplete: "given-name" });
    const soyad = g("soyad", "text", { required: true, autocomplete: "family-name" });
    const tc = g("tc_pasaport_no", "text", { required: true });
    const tel = g("telefon", "tel", { autocomplete: "tel" });
    const eposta = g("eposta", "email", { autocomplete: "email" });
    const dogum = g("dogum_tarihi", "date");
    const kad = g("kullanici_adi", "text", { required: true, autocomplete: "username", autocapitalize: "none" });
    const sifre = g("sifre", "password", { required: true, autocomplete: "new-password", minlength: 6 });
    const dugme = h("button.btn.block", { type: "submit" }, "Hesap oluştur");
    return h("form", { class: "stack", style: "gap:1rem", novalidate: true,
      onsubmit: async (e) => {
        e.preventDefault();
        hata.hidden = true;
        const govde = { ad: ad.value.trim(), soyad: soyad.value.trim(), tc_pasaport_no: tc.value.trim(),
          kullanici_adi: kad.value.trim(), sifre: sifre.value };
        if (tel.value.trim()) govde.telefon = tel.value.trim();
        if (eposta.value.trim()) govde.eposta = eposta.value.trim();
        if (dogum.value) govde.dogum_tarihi = dogum.value;
        if (!govde.ad || !govde.soyad || !govde.tc_pasaport_no || !govde.kullanici_adi || !govde.sifre)
          return hataGoster(new Error("Ad, soyad, TC/pasaport no, kullanıcı adı ve şifre zorunludur."));
        dugme.disabled = true;
        try {
          await api.post("/api/auth/register", govde, { sessiz401: true });
          girisSonrasi(await oturumAc(govde.kullanici_adi, govde.sifre));
        } catch (err) { hataGoster(err); } finally { dugme.disabled = false; }
      } },
      h("div.form-grid", {}, alan("Ad", ad), alan("Soyad", soyad)),
      alan("TC kimlik / pasaport no", tc),
      h("div.form-grid", {}, alan("Telefon", tel), alan("E-posta", eposta)),
      alan("Doğum tarihi", dogum),
      h("div.form-grid", {}, alan("Kullanıcı adı", kad), alan("Şifre", sifre, "En az 6 karakter")),
      dugme);
  }

  const sekmeler = h("div.seg", { role: "group", "aria-label": "Giriş türü" });
  function ciz() {
    temizle(sekmeler).append(
      h("button", { type: "button", "aria-pressed": mod === "giris", onclick: () => { mod = "giris"; hata.hidden = true; ciz(); } }, "Giriş yap"),
      h("button", { type: "button", "aria-pressed": mod === "kayit", onclick: () => { mod = "kayit"; hata.hidden = true; ciz(); } }, "Kayıt ol"));
    temizle(formKap).append(mod === "giris" ? girisFormu() : kayitFormu());
  }
  ciz();

  const yan = h("section.auth-side", {},
    h("div", { style: "position:relative;z-index:1" },
      h("div.row", { style: "gap:.6rem;margin-bottom:2.4rem" },
        h("span", { style: "font-family:var(--font-display);font-weight:650;font-size:1.15rem;color:#fff" }, "Karadeniz Otel")),
      h("h1", {}, "Denize bakan bir oda ayırtın."),
      h("p.lead", {}, "Tarihleri seçin, müsait odaları görün ve rezervasyonunuzu birkaç adımda tamamlayın.")),
    tipler.length
      ? h("div.tiers", { "aria-label": "Oda tipleri" }, tipler.map((t) =>
        h("div.tier", {}, h("div", {}, h("b", {}, t.tip_adi), h("br"), h("span", {}, `${t.kapasite} kişiye kadar`)),
          h("div.price", {}, para(t.temel_fiyat), h("br"), h("span", { style: "font-weight:400;font-family:var(--font-body);font-size:.8rem;color:#a9c0c5" }, "gecelik başlangıç")))))
      : null);

  const ana = h("section.auth-main", {},
    h("div.auth-card", {},
      h("div", {}, h("h2", { style: "font-size:1.7rem" }, "Hoş geldiniz"),
        h("p.muted", { style: "margin-top:.3rem" }, "Misafirler, resepsiyon ve yönetim aynı yerden giriş yapar.")),
      sekmeler, hata, formKap));

  return h("div.auth", {}, yan, ana);
}
