// Kelimeki — Kelime Avı cihaz deposu (11 Aralık 2026, ROADMAP #54).
//
// Yalnızca cihazda: rekor, son görülen cevaplar (tekrar olmasın) ve tanıtım penceresinin
// "bir daha gösterme" tercihi. Sunucuya GİTMEZ (web ilk sürüm; sıralama/sunucu kaydı kararı
// ilk ölçümden sonra — ROADMAP #54). Her okuma/yazma try/catch içinde: özel pencerede
// ya da engelli depoda ekran yine çalışır.
import { NO_RECORD, type BestRecord } from './kelimeAvi';

const KEY = 'kelimeki:kelime-avi:v1';

export interface KelimeAviLocal {
  best: BestRecord;
  recent: string[];
  introHidden: boolean;
}

const EMPTY: KelimeAviLocal = { best: NO_RECORD, recent: [], introHidden: false };

const num = (v: unknown): number => (Number.isFinite(v) ? Math.max(0, Number(v)) : 0);

export function loadKelimeAvi(): KelimeAviLocal {
  try {
    const raw = globalThis.localStorage?.getItem(KEY);
    if (!raw) return { ...EMPTY };
    const j = JSON.parse(raw) as Partial<KelimeAviLocal>;
    const b = (j.best ?? {}) as Partial<BestRecord>;
    return {
      best: { streak: Math.floor(num(b.streak)), avgGuesses: num(b.avgGuesses), seconds: num(b.seconds) },
      recent: Array.isArray(j.recent) ? j.recent.filter((w): w is string => typeof w === 'string') : [],
      introHidden: !!j.introHidden,
    };
  } catch {
    return { ...EMPTY };
  }
}

export function saveKelimeAvi(patch: Partial<KelimeAviLocal>): KelimeAviLocal {
  const next = { ...loadKelimeAvi(), ...patch };
  try {
    globalThis.localStorage?.setItem(KEY, JSON.stringify(next));
  } catch {
    // Depo yazılamıyor: ekran bellekteki değerle sürer.
  }
  return next;
}
