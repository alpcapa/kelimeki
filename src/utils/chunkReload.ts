/**
 * ESKİ DERLEMEDEN KALAN SAYFA — silinmiş JS parçası için TEK yeniden yükleme
 * (11 Aralık 2026).
 *
 * ## Vaka
 *
 * Admin → Hatalar'da bir ÇÖKME satırı: `'text/html' is not a valid JavaScript
 * MIME type for module script 'https://kelimeki.com/assets/App-DejT__Az.js'`
 * (web, `/auth`, derleme `3ae31f6`, 1 cihaz). Canlı derleme o gün `cc2846c`
 * idi. Mekanik:
 *
 * ```
 * eski sekme / eski önbellek → derleme 3ae31f6'nın HTML'i
 *   → `lazy(() => import('./App'))` eski dosya adını ister (App-DejT__Az.js)
 *   → yeni dağıtım o dosyayı SİLMİŞ; SPA yedeği ana sayfayı (text/html) döner
 *   → tarayıcı onu kod olarak yükleyemez → `ErrorBoundary` → "Bir şeyler ters gitti"
 * ```
 *
 * Kullanıcı "Yeniden Yükle"ye basınca düzeliyordu ama her web dağıtımından
 * sonra eski bir sekmeyi/önbelleği açık tutan HERKES bu ekranı görebilir.
 *
 * ## Kural
 *
 * Bu hata sınıfı yakalanınca sayfa **kendiliğinden bir kez** yeniden yüklenir.
 *
 * ⚠ **Döngü sınırı yeniden yüklemeler ARASINDA yaşamalı** — `utils/swUpdate.ts`
 * ile AYNI ders (19 Eylül 2026): modül içindeki bir bayrak `reload` ile ölür
 * ve döngüyü hiç görmez. Kayıt `localStorage`da, **derleme kimliğiyle**:
 * - kayıt YOK → yeniden yükle,
 * - kayıttaki derleme ŞİMDİKİNDEN farklı → yeniden yüklenmişti ve derleme
 *   gerçekten değişti (yeni bir dağıtım daha çıkmış), yeniden yükle,
 * - kayıttaki derleme ŞİMDİKİYLE aynı → yeniden yükleme HİÇBİR ŞEYİ
 *   değiştirmedi (ör. CDN hâlâ eski dosyayı sunuyor), **YÜKLEME** — hata
 *   olağan yolla (`ErrorBoundary` + telemetri) görünür kalır.
 *
 * ## Telemetri
 *
 * Yeniden yükleme tetiklenirse hata RAPORLANMAZ: kendiliğinden iyileşen,
 * bilinen bir durum gürültüdür (`errorReporting.ts`: "bir kayıt birinin
 * bakması gereken bir şey demek olmalı"). Yükleme BASTIRILIRSA (aynı derleme)
 * hata olağan yolla düşer — o gerçekten bakılması gereken bir şeydir.
 *
 * Port ikizi YOK: Flutter'da derleme-zamanı JS parçası kavramı yok.
 */

/** `localStorage` anahtarı — yeniden yüklemeyi aşar (bkz. yukarı). */
export const CHUNK_RELOAD_KEY = 'kelimeki-chunk-yukleme';

export interface ChunkReloadKaydi {
  /** Yeniden yükleme tetiklendiği ANDA çalışan (eski) derlemenin kimliği. */
  build: string;
  /** Epoch ms — yalnızca teşhis için; karar zamana BAKMAZ. */
  at: number;
}

// Tarayıcıya göre metin değişiyor — hepsi İngilizce ASCII, bu yüzden
// `trLower` değil `/i` (Türkçe `I`→`ı` eşlemesi eşleşmeyi BOZARDI).
//   Chrome:  "Failed to fetch dynamically imported module: …"
//            "'text/html' is not a valid JavaScript MIME type for module script …"
//   Firefox: "error loading dynamically imported module: …"
//   Safari:  "Importing a module script failed."
//   Vite:    "Unable to preload CSS for …"
const STALE_CHUNK_PATTERNS: RegExp[] = [
  /failed to fetch dynamically imported module/i,
  /error loading dynamically imported module/i,
  /importing a module script failed/i,
  /is not a valid javascript mime type/i,
  /unable to preload css/i,
];

/** Bu hata mesajı "eski derlemenin parçası artık yok" sınıfından mı? */
export function isStaleChunkError(message: string | undefined | null): boolean {
  if (!message) return false;
  return STALE_CHUNK_PATTERNS.some((p) => p.test(message));
}

/**
 * Yeniden yüklenmeli mi? Karar ZAMANA bakmaz, yalnızca derleme kimliğine
 * (`swUpdate.shouldApplySwUpdate` ile aynı sözleşme).
 */
export function shouldReloadForStaleChunk(
  kayit: ChunkReloadKaydi | null,
  simdikiBuild: string,
): boolean {
  if (!kayit) return true;
  return kayit.build !== simdikiBuild;
}

/** Kayıt okunur; depo kapalıysa (gizli sekme vb.) `null` döner. */
export function readChunkReloadKaydi(): ChunkReloadKaydi | null {
  try {
    const ham = localStorage.getItem(CHUNK_RELOAD_KEY);
    if (!ham) return null;
    const v = JSON.parse(ham) as Partial<ChunkReloadKaydi>;
    return typeof v?.build === 'string' && typeof v?.at === 'number'
      ? { build: v.build, at: v.at }
      : null;
  } catch {
    return null;
  }
}

/** Yeniden yüklemeden HEMEN ÖNCE çağrılır. Yazılamadıysa `false` döner. */
export function writeChunkReloadKaydi(build: string, simdi: number): boolean {
  try {
    localStorage.setItem(CHUNK_RELOAD_KEY, JSON.stringify({ build, at: simdi }));
    return true;
  } catch {
    return false;
  }
}

/**
 * Silinmiş parça hatasında sayfayı BİR KEZ yeniden yükler.
 *
 * Yeniden yükleme TETİKLENDİYSE `true` (çağıran hatayı raporlamaz/yutar),
 * bastırıldıysa `false` (hata olağan yolla görünür kalır).
 *
 * ⚠ Kayıt yazılamıyorsa (depo kapalı) yeniden YÜKLEMEZ: döngü korumasız
 * bir reload, bu projenin bir kez yaşadığı sonsuz döngüdür (`swUpdate.ts`).
 */
export function reloadForStaleChunk(
  build: string = __KELIMEKI_BUILD__,
  reload: () => void = () => window.location.reload(),
  simdi: number = Date.now(),
): boolean {
  if (!shouldReloadForStaleChunk(readChunkReloadKaydi(), build)) return false;
  if (!writeChunkReloadKaydi(build, simdi)) return false;
  reload();
  return true;
}
