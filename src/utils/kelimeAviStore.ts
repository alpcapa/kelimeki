// Kelimeki — Kelime Avı cihaz deposu (11 Aralık 2026, ROADMAP #54).
//
// Cihazda: rekor, son görülen cevaplar (tekrar olmasın) ve tanıtım penceresinin "bir daha gösterme"
// tercihi. Rekor GİRİŞLİ hesapta sunucuya da yazılır (ROADMAP #58, 19 Ara 2026: `kelime_avi_stats`,
// `lib/kelimeAviApi.ts`); "son görülen cevaplar" ve tanıtım tercihi YALNIZCA cihazda kalır. Misafirin rekoru
// cihazda kalır, girişte birleşir. Sahip alanı: `claimKelimeAviFor`. Her okuma/yazma try/catch içinde:
// özel pencerede ya da engelli depoda ekran yine çalışır.
import { isBetterRecord, NO_RECORD, type BestRecord } from './kelimeAvi';

const KEY = 'kelimeki:kelime-avi:v1';

export interface KelimeAviLocal {
  best: BestRecord;
  recent: string[];
  introHidden: boolean;
  /** Rekorun SAHİBİ: hesap kimliği ya da `'guest'`; `undefined` = eski depo. Bkz. `claimKelimeAviFor`. */
  owner?: string;
}

/** Misafirin sahip etiketi — hesap kimlikleri UUID olduğundan çakışmaz. */
export const KELIME_AVI_GUEST = 'guest';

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
      ...(typeof j.owner === 'string' && j.owner ? { owner: j.owner } : {}),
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

/** Sunucu rekoruyla cihazı birleştirir: `isBetterRecord` sırasıyla İYİ olan kalır. */
export function mergeKelimeAviWithServer(server: BestRecord): KelimeAviLocal {
  const l = loadKelimeAvi();
  return isBetterRecord(server, l.best) ? saveKelimeAvi({ best: server }) : l;
}

/**
 * Cihazdaki rekoru o anki oturuma bağlar (`claimHarfAgiFor` / `claimHamleAviFor` ikizi, HA2-W7 dersi):
 * sunucu rekoru yalnızca İLERİ gittiğinden, A'nın rekoru B'nin satırına yazılırsa GERİ ALINAMAZ.
 * Sahip aynı → dokunma · sahipsiz (eski depo) ya da misafir + girişli hesap → hesap BİR KEZ sahiplenir ·
 * başka hesabın deposu (ya da hesap + misafir) → rekor SIFIRLANIR (sunucuda duruyor, geri girince gelir).
 * "Son görülen cevaplar" ve tanıtım tercihi cihaza ait, silinmez. Dönüş: sıfırlandıysa `true`.
 */
export function claimKelimeAviFor(userId: string | null | undefined): boolean {
  const want = userId || KELIME_AVI_GUEST;
  const l = loadKelimeAvi();
  if (l.owner === want) return false;
  const claimable = l.owner === undefined || (l.owner === KELIME_AVI_GUEST && want !== KELIME_AVI_GUEST);
  if (claimable) {
    saveKelimeAvi({ owner: want });
    return false;
  }
  saveKelimeAvi({ best: { ...NO_RECORD }, owner: want });
  return true;
}
