// API istemcisi: token yonetimi ve hata cevirisi.
// Arayuz Flask tarafindan yayinlaniyorsa (port 5000) ayni adres kullanilir;
// farkli bir sunucudan (ornegin python -m http.server) acilirsa API adresi asagidadir.
export const API_BASE = location.port === "5000" ? "" : "http://localhost:5000";

const KEY = "otel_oturum";
let bellek = null; // sessionStorage kullanilamazsa

export function oturum() {
  try {
    return JSON.parse(sessionStorage.getItem(KEY)) || bellek;
  } catch {
    return bellek;
  }
}

export function oturumKaydet(o) {
  bellek = o;
  try { sessionStorage.setItem(KEY, JSON.stringify(o)); } catch { /* sessizce gec */ }
}

export function oturumSil() {
  bellek = null;
  try { sessionStorage.removeItem(KEY); } catch { /* sessizce gec */ }
}

export class ApiHata extends Error {
  constructor(mesaj, durum) {
    super(mesaj);
    this.durum = durum;
  }
}

let oturumDoldu = () => {};
export function oturumDolduDinle(fn) { oturumDoldu = fn; }

export async function istek(yontem, yol, govde, { sessiz401 = false } = {}) {
  const basliklar = {};
  const o = oturum();
  if (o?.access_token) basliklar.Authorization = `Bearer ${o.access_token}`;
  if (govde !== undefined) basliklar["Content-Type"] = "application/json";

  let yanit;
  try {
    yanit = await fetch(API_BASE + yol, {
      method: yontem,
      headers: basliklar,
      body: govde !== undefined ? JSON.stringify(govde) : undefined,
    });
  } catch {
    throw new ApiHata("Sunucuya ulaşılamadı. python run.py ile sunucuyu başlattığınızdan emin olun.", 0);
  }

  let veri = null;
  try { veri = await yanit.json(); } catch { /* govde yok */ }

  if (!yanit.ok) {
    if (yanit.status === 401 && !sessiz401) {
      oturumSil();
      oturumDoldu();
      throw new ApiHata("Oturum süresi doldu, lütfen tekrar giriş yapın.", 401);
    }
    throw new ApiHata(veri?.hata || veri?.mesaj || `İstek başarısız (${yanit.status}).`, yanit.status);
  }
  return veri;
}

export const api = {
  get: (yol) => istek("GET", yol),
  post: (yol, govde, secenek) => istek("POST", yol, govde ?? {}, secenek),
  put: (yol, govde) => istek("PUT", yol, govde ?? {}),
  del: (yol) => istek("DELETE", yol),
};
