// Kelimeki — şifre sıfırlama adresi (`sifre.kelimeki.com`)
//
// Web'den istenen sıfırlama linki `https://kelimeki.com`a dönünce, uygulaması
// kurulu telefonda o adresi tarayıcı değil UYGULAMA açıyor (universal link /
// App Link `kelimeki.com`un TAMAMINI kapsıyor) ve "Yeni Şifre Belirle" hiç
// gelmiyordu (1 Ocak 2027, iPhone, sunucu kaydından ölçüldü). Uygulama alt alan
// adlarını üstlenmediğinden sıfırlama ayrı bir adreste yapılıyor.
//
// ⚠ Uygulamanın link kapsamına (`Runner.entitlements`, `AndroidManifest.xml`)
// bu adres ya da `*.kelimeki.com` EKLENMEMELİ: hata geri döner.
// ⚠ Adres Supabase → Authentication → URL Configuration → Redirect URLs'te
// olmalı; yoksa Supabase sessizce Site URL'e (`kelimeki.com`) düşer.

const SITE_ORIGIN = 'https://kelimeki.com';
// Sondaki `/` ŞART: Supabase izinli adresle BİREBİR karşılaştırır ve paneli
// adresi `/` ekleyerek kaydeder; `/` olmadan eşleşmez, Site URL'e düşer.
const PASSWORD_URL = 'https://sifre.kelimeki.com/';

/** Sayfa şifre adresinde mi açıldı? (`sifre.localhost` yerel deneme için.)
 *  ⚠ Aynı önek `scripts/landing-plugin.js` kapı script'inde ELLE yazılı. */
export function isPasswordHost(hostname: string): boolean {
  return hostname.startsWith('sifre.');
}

/** Sıfırlama linkinin döneceği adres. Önizleme/yerel kendi kökünde kalır. */
export function passwordResetRedirect(origin: string): string {
  return origin === SITE_ORIGIN ? PASSWORD_URL : origin;
}

/** İş bitince dönülecek yer: ana site, giriş penceresi açık. */
export const PASSWORD_DONE_URL = `${SITE_ORIGIN}/?giris=1`;
