// Misafir ekranlari: oda arama + rezervasyon, rezervasyonlarim, konaklamalarim, fiyatlar
import { api } from "../api.js";
import {
  alan, bildir, bos, bugunISO, geceSayisi, gunEkle, h, hataBildir, modalAc, onayla, para, rozet, sayfaBasligi,
  sayfaliTablo, secenekler, tablo, tarih, temizle, yukleniyor,
} from "../ui.js";

// ---------------- Oda ara ----------------
export async function odaAra() {
  const tipler = await api.get("/api/room-types");
  const bugun = bugunISO();

  const tip = h("select.input", { name: "oda_tipi_id" }, secenekler([["", "Tüm oda tipleri"], ...tipler.map((t) => [t.oda_tipi_id, `${t.tip_adi} (${t.kapasite} kişi)`])]));
  const giris = h("input.input", { type: "date", min: bugun, value: gunEkle(bugun, 7), required: true });
  const cikis = h("input.input", { type: "date", min: gunEkle(bugun, 1), value: gunEkle(bugun, 9), required: true });
  const kisi = h("input.input", { type: "number", min: 1, max: 10, value: 2, required: true });
  const sonuc = h("div");
  const hata = h("div.alert.bad", { hidden: true, role: "alert" });

  const kapasiteyiAyarla = () => {
    const t = tipler.find((x) => String(x.oda_tipi_id) === tip.value);
    const enFazla = t ? t.kapasite : Math.max(...tipler.map((x) => x.kapasite));
    kisi.max = enFazla;
    if (Number(kisi.value) > enFazla) kisi.value = enFazla;
  };
  tip.addEventListener("change", kapasiteyiAyarla);
  kapasiteyiAyarla();
  giris.addEventListener("change", () => {
    if (!giris.value) return;
    cikis.min = gunEkle(giris.value, 1);
    if (!cikis.value || cikis.value <= giris.value) cikis.value = gunEkle(giris.value, 2);
  });

  async function ara(e) {
    e?.preventDefault();
    hata.hidden = true;
    if (!giris.value || !cikis.value || cikis.value <= giris.value) {
      hata.hidden = false; hata.textContent = "Çıkış tarihi, giriş tarihinden sonra olmalıdır."; return;
    }
    temizle(sonuc).append(yukleniyor("Müsait odalar aranıyor…"));
    try {
      const aranacak = tip.value ? tipler.filter((t) => String(t.oda_tipi_id) === tip.value) : tipler.filter((t) => t.kapasite >= Number(kisi.value));
      const parcalar = await Promise.all(aranacak.map((t) => api.get("/api/rooms/available?" + new URLSearchParams({
        oda_tipi_id: t.oda_tipi_id, giris_tarihi: giris.value, cikis_tarihi: cikis.value, kisi_sayisi: kisi.value }))));
      const liste = parcalar.flat().sort((a, b) => a.tahmini_toplam_tutar - b.tahmini_toplam_tutar);
      temizle(sonuc);
      const gece = geceSayisi(giris.value, cikis.value);
      if (!liste.length) {
        sonuc.append(bos("Bu tarihlerde müsait oda yok", "Tarihleri değiştirmeyi veya başka bir oda tipini seçmeyi deneyin."));
        return;
      }
      sonuc.append(h("p.muted", { style: "margin-bottom:.8rem" }, `${liste.length} oda müsait · ${gece} gece`),
        h("div.results", {}, liste.map((o) => odaKarti(o, gece))));
    } catch (err) {
      temizle(sonuc).append(h("div.alert.bad", {}, err.message));
    }
  }

  function odaKarti(o, gece) {
    return h("article.result", {},
      h("div.no", {}, o.oda_numarasi, h("small", {}, `${o.kat}. kat`)),
      h("div.meta", {}, h("b", {}, o.tip_adi),
        h("span.muted", {}, `${o.kapasite} kişilik · gecelik ${para(o.temel_fiyat)} ve üzeri`)),
      h("div.buy", {},
        h("div", {}, h("div.price-big.num", {}, para(o.tahmini_toplam_tutar)), h("span.faint", { style: "font-size:.82rem" }, `${gece} gece toplam (sezon fiyatıyla)`)),
        h("button.btn", { type: "button", onclick: () => rezervasyonModali(o, gece) }, "Rezervasyon yap")));
  }

  function rezervasyonModali(o, gece) {
    modalAc({
      baslik: "Rezervasyonu onayla",
      icerik: h("dl.dl", {},
        h("dt", {}, "Oda"), h("dd", {}, `${o.oda_numarasi} · ${o.tip_adi}`),
        h("dt", {}, "Giriş"), h("dd", {}, tarih(giris.value)),
        h("dt", {}, "Çıkış"), h("dd", {}, tarih(cikis.value)),
        h("dt", {}, "Süre"), h("dd", {}, `${gece} gece`),
        h("dt", {}, "Kişi sayısı"), h("dd", {}, kisi.value),
        h("dt.total", {}, "Tahmini tutar"), h("dd.total.num", {}, para(o.tahmini_toplam_tutar))),
      dugmeler: [{
        ad: "Rezervasyonu tamamla",
        onclick: async (kapat) => {
          try {
            const r = await api.post("/api/reservations", {
              oda_id: o.oda_id, giris_tarihi: giris.value, cikis_tarihi: cikis.value, kisi_sayisi: Number(kisi.value),
            });
            kapat();
            bildir(`Oda ${o.oda_numarasi} için ${tarih(giris.value)} – ${tarih(cikis.value)} rezervasyonu oluşturuldu.`, "ok", `Rezervasyon #${r.rezervasyon_id}`);
            location.hash = "#/rezervasyonlarim";
          } catch (err) {
            kapat();
            hataBildir(err); // ornegin 409: oda bu tarihlerde baska biri tarafindan ayrildi
            ara();
          }
        },
      }],
    });
  }

  const sayfa = h("div.stack", {},
    sayfaBasligi("Oda ara", "Konaklama tarihlerinizi seçin; yalnızca bu tarihlerde boş olan odalar listelenir."),
    h("form.panel", { onsubmit: ara, novalidate: true },
      h("div.panel-body.stack", { style: "gap:1rem" },
        h("div.form-grid", {},
          alan("Oda tipi", tip), alan("Giriş tarihi", giris), alan("Çıkış tarihi", cikis), alan("Kişi sayısı", kisi)),
        hata,
        h("div.form-actions", {}, h("button.btn", { type: "submit" }, "Müsait odaları göster")))),
    sonuc);
  return sayfa;
}

// ---------------- Rezervasyonlarim ----------------
export async function rezervasyonlarim() {
  const kap = h("div");
  async function yukle() {
    temizle(kap).append(yukleniyor());
    const liste = await api.get("/api/reservations/my");
    temizle(kap);
    if (!liste.length) {
      kap.append(h("div.panel", {}, bos("Henüz rezervasyonunuz yok", "Bir oda arayıp ilk rezervasyonunuzu oluşturun.",
        h("a.btn", { href: "#/oda-ara" }, "Oda ara"))));
      return;
    }
    kap.append(h("div.panel", {}, sayfaliTablo([
      { baslik: "No", goster: (r) => `#${r.rezervasyon_id}`, sinif: "num" },
      { baslik: "Oda", goster: (r) => h("span", {}, h("b", {}, r.oda_numarasi), h("span.faint", {}, ` · ${r.oda_tipi}`)) },
      { baslik: "Giriş", goster: (r) => tarih(r.giris_tarihi) },
      { baslik: "Çıkış", goster: (r) => tarih(r.cikis_tarihi) },
      { baslik: "Kişi", goster: (r) => r.kisi_sayisi, sinif: "num" },
      { baslik: "Durum", goster: (r) => rozet(r.durum) },
      { baslik: "", sinif: "actions", goster: (r) => ["onayli", "beklemede"].includes(r.durum)
        ? h("button.btn.danger.small", { type: "button", onclick: () => iptal(r) }, "İptal et") : null },
    ], liste)));
  }
  async function iptal(r) {
    const evet = await onayla({
      baslik: "Rezervasyon iptal edilsin mi?",
      mesaj: `Oda ${r.oda_numarasi}, ${tarih(r.giris_tarihi)} – ${tarih(r.cikis_tarihi)} rezervasyonu iptal edilecek.`,
      onayEtiketi: "Rezervasyonu iptal et", tehlike: true,
    });
    if (!evet) return;
    try {
      await api.del(`/api/reservations/${r.rezervasyon_id}`);
      bildir("Rezervasyon iptal edildi.", "ok");
      await yukle();
    } catch (e) { hataBildir(e); }
  }
  await yukle();
  return h("div.stack", {}, sayfaBasligi("Rezervasyonlarım", "Yaptığınız tüm rezervasyonlar ve durumları."), kap);
}

// ---------------- Konaklamalarim ----------------
export async function konaklamalarim() {
  const liste = await api.get("/api/stays/my");
  return h("div.stack", {},
    sayfaBasligi("Konaklamalarım", "Check-in yaptığınız konaklamalar ve ödemeleri."),
    h("div.panel", {}, liste.length
      ? sayfaliTablo([
        { baslik: "Oda", goster: (k) => h("span", {}, h("b", {}, k.oda_numarasi), h("span.faint", {}, ` · ${k.oda_tipi}`)) },
        { baslik: "Giriş", goster: (k) => tarih(k.gercek_giris, true) },
        { baslik: "Çıkış", goster: (k) => k.gercek_cikis ? tarih(k.gercek_cikis, true) : h("span.badge.ok", {}, "Konaklıyor") },
        { baslik: "Ödeme", sinif: "right num", goster: (k) => k.odeme_tutari != null ? `${para(k.odeme_tutari)} (${k.odeme_turu})` : "—" },
      ], liste)
      : bos("Konaklama kaydı yok", "Resepsiyon check-in yaptığında konaklamanız burada görünür.")));
}

// ---------------- Fiyatlar ----------------
export async function fiyatlar() {
  const [tipler, sezonlar, hizmetler] = await Promise.all([
    api.get("/api/room-types"), api.get("/api/season-prices"), api.get("/api/extra-services"),
  ]);
  const ad = Object.fromEntries(tipler.map((t) => [t.oda_tipi_id, t.tip_adi]));
  return h("div.stack", {},
    sayfaBasligi("Fiyatlar", "Oda tipleri, sezon fiyatları ve ek hizmetler. Sezon dışındaki geceler temel fiyattan hesaplanır."),
    h("div.types", {}, tipler.map((t) =>
      h("div.type", {}, h("h3", {}, t.tip_adi), h("div.p.num", {}, para(t.temel_fiyat)),
        h("span.muted", {}, `gecelik temel fiyat · ${t.kapasite} kişi`), t.aciklama ? h("span.faint", {}, t.aciklama) : null))),
    h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Sezon fiyatları")),
      tablo([
        { baslik: "Oda tipi", goster: (s) => ad[s.oda_tipi_id] || s.oda_tipi_id },
        { baslik: "Başlangıç", goster: (s) => tarih(s.baslangic_tarihi) },
        { baslik: "Bitiş", goster: (s) => tarih(s.bitis_tarihi) },
        { baslik: "Gecelik", sinif: "right num", goster: (s) => para(s.gecelik_fiyat) },
      ], sezonlar)),
    h("div.panel", {}, h("div.panel-head", {}, h("h2", {}, "Ek hizmetler")),
      tablo([
        { baslik: "Hizmet", goster: (x) => x.hizmet_adi },
        { baslik: "Birim fiyat", sinif: "right num", goster: (x) => para(x.birim_fiyat) },
      ], hizmetler)));
}
