// Kelimeki — Harf Ağı cihaz deposu (15 Aralık 2026, ROADMAP #57).
//
// Cihazda: her tahta boyunun rekoru, son seçilen boy ve açılış penceresinin "bir daha gösterme" tercihi.
// Rekor GİRİŞLİ hesapta sunucuya da yazılır (ROADMAP #58, 19 Ara 2026: `harf_agi_stats`, `lib/harfAgiApi.ts`);
// misafirin rekoru yalnızca cihazda kalır, girişte birleşir. Sahip alanı: `claimHarfAgiFor`.
// Her okuma/yazma try/catch içinde: özel pencerede ya da engelli depoda ekran yine çalışır.
import { isBetterRecord, NO_RECORD, type BoardSize, type HarfAgiRecord } from './harfAgi';

const KEY = 'kelimeki:harf-agi:v1';

export interface HarfAgiLocal {
  best: Record<BoardSize, HarfAgiRecord>;
  size: BoardSize;
  introHidden: boolean;
  /**
   * Rekorların SAHİBİ: hesap kimliği ya da `'guest'`; `undefined` = sahip alanından önce yazılmış (eski) depo.
   * Bkz. `claimHarfAgiFor` (ROADMAP #58, 19 Ara 2026).
   */
  owner?: string;
}

/** Misafirin sahip etiketi — hesap kimlikleri UUID olduğundan çakışmaz. */
export const HARF_AGI_GUEST = 'guest';

const empty = (): HarfAgiLocal => ({ best: { 4: { ...NO_RECORD }, 5: { ...NO_RECORD } }, size: 4, introHidden: false });

const num = (v: unknown): number => (Number.isFinite(v) ? Math.max(0, Math.floor(Number(v))) : 0);
const rec = (v: unknown): HarfAgiRecord => {
  const r = (v ?? {}) as Partial<HarfAgiRecord>;
  return { score: num(r.score), words: num(r.words), longest: num(r.longest) };
};

export function loadHarfAgi(): HarfAgiLocal {
  try {
    const raw = globalThis.localStorage?.getItem(KEY);
    if (!raw) return empty();
    const j = JSON.parse(raw) as Partial<HarfAgiLocal> & { best?: Record<string, unknown> };
    return {
      best: { 4: rec(j.best?.['4']), 5: rec(j.best?.['5']) },
      size: j.size === 5 ? 5 : 4,
      introHidden: !!j.introHidden,
      ...(typeof j.owner === 'string' && j.owner ? { owner: j.owner } : {}),
    };
  } catch {
    return empty();
  }
}

export function saveHarfAgi(patch: Partial<HarfAgiLocal>): HarfAgiLocal {
  const next = { ...loadHarfAgi(), ...patch };
  try {
    globalThis.localStorage?.setItem(KEY, JSON.stringify(next));
  } catch {
    // Depo yazılamıyor: ekran bellekteki değerle sürer.
  }
  return next;
}

/** Sunucu rekorlarıyla cihazı birleştirir: her boyda `isBetterRecord` sırasıyla İYİ olan kalır. */
export function mergeHarfAgiWithServer(server: Record<BoardSize, HarfAgiRecord>): HarfAgiLocal {
  const l = loadHarfAgi();
  const pick = (s: BoardSize) => (isBetterRecord(server[s], l.best[s]) ? server[s] : l.best[s]);
  return saveHarfAgi({ best: { 4: pick(4), 5: pick(5) } });
}

/**
 * Cihazdaki rekorları o anki oturuma bağlar — ekran ilk okumadan ÖNCE çağrılır (`claimHamleAviFor` ikizi, HA2-W7).
 *
 * Neden: sunucu rekoru yalnızca İLERİ gider; aynı cihazda A'dan çıkıp B girince A'nın rekoru B'nin SUNUCU
 * satırına birleşirse GERİ ALINAMAZ. Kural: sahip aynı → dokunma · sahipsiz (eski depo) ya da misafir deposu +
 * girişli hesap → hesap BİR KEZ sahiplenir, rekor korunur (misafirin tek kaynağı cihaz) · başka bir hesabın
 * deposu (ya da hesap deposu + misafir) → rekorlar SIFIRLANIR (o hesabın rekoru sunucusunda; geri girince
 * `mergeHarfAgiWithServer` getirir). Boy tercihi ve tanıtım tercihi cihaza ait, silinmez.
 * Dönüş: rekorlar sıfırlandıysa `true` (ekran bellekteki değerleri tazelemeli).
 */
export function claimHarfAgiFor(userId: string | null | undefined): boolean {
  const want = userId || HARF_AGI_GUEST;
  const l = loadHarfAgi();
  if (l.owner === want) return false;
  const claimable = l.owner === undefined || (l.owner === HARF_AGI_GUEST && want !== HARF_AGI_GUEST);
  if (claimable) {
    saveHarfAgi({ owner: want });
    return false;
  }
  saveHarfAgi({ best: { 4: { ...NO_RECORD }, 5: { ...NO_RECORD } }, owner: want });
  return true;
}
