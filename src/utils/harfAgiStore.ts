// Kelimeki — Harf Ağı cihaz deposu (15 Aralık 2026, ROADMAP #57).
//
// Yalnızca cihazda: her tahta boyunun rekoru, son seçilen boy ve açılış penceresinin "bir daha
// gösterme" tercihi. Sunucuya GİTMEZ (web ilk sürüm; sunucu kaydı/ölçüm sonra, #56 kalıbıyla).
// Her okuma/yazma try/catch içinde: özel pencerede ya da engelli depoda ekran yine çalışır.
import { NO_RECORD, type BoardSize, type HarfAgiRecord } from './harfAgi';

const KEY = 'kelimeki:harf-agi:v1';

export interface HarfAgiLocal {
  best: Record<BoardSize, HarfAgiRecord>;
  size: BoardSize;
  introHidden: boolean;
}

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
