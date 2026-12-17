// Kelimeki — Hamle Avı cihaz deposu (3 Kasım 2026, ROADMAP #48).
//
// Cihazda tutulanlar: rekor + görülen bulmaca kimlikleri (misafirin TEK kaynağı,
// üyenin çevrimdışı tamponu) ve tanıtım penceresinin "bir daha gösterme" tercihi (YALNIZCA cihazda — sunucuya gitmez).
// Her okuma/yazma try/catch içinde: özel pencerede/engelli depoda ekran yine çalışır.
import { mergeSeen } from './hamleAvi';

const KEY = 'kelimeki:hamle-avi:v1';

export interface HamleAviLocal {
  best: number;
  seen: number[];
  /**
   * ÇÖZÜLEN (doğru hamlesi bulunan) bulmaca kimlikleri — `seen`in alt kümesi (ROADMAP #51 ön adımı, 1.1.8).
   * Sayı DEĞİL kimlik KÜMESİ: sunucu raporu çevrimdışı kuyruktan tekrar gelebildiğinden "+1" şişerdi,
   * küme birleşimi tekrarda aynı sonucu verir. Misafirin TEK kaynağı da burası (hesaba geçince birleşir).
   */
  solved: number[];
  /** Tanıtım penceresinde "Bir daha gösterme" işaretlendi. */
  introHidden: boolean;
  /**
   * İlerlemenin (best/seen/solved) SAHİBİ: hesap kimliği ya da `'guest'`; `undefined` = sahip alanından
   * önce yazılmış (eski) depo. Bkz. `claimHamleAviFor` (HA2-W7, 17 Ara 2026).
   */
  owner?: string;
}

const EMPTY: HamleAviLocal = { best: 0, seen: [], solved: [], introHidden: false };

/** Misafirin sahip etiketi — hesap kimlikleri UUID olduğundan çakışmaz. */
export const HAMLE_AVI_GUEST = 'guest';

export function loadHamleAvi(): HamleAviLocal {
  try {
    const raw = globalThis.localStorage?.getItem(KEY);
    if (!raw) return { ...EMPTY };
    const j = JSON.parse(raw) as Partial<HamleAviLocal>;
    return {
      best: Number.isFinite(j.best) ? Math.max(0, Number(j.best)) : 0,
      seen: Array.isArray(j.seen) ? j.seen.filter((n) => Number.isInteger(n)) : [],
      solved: Array.isArray(j.solved) ? j.solved.filter((n) => Number.isInteger(n)) : [],
      introHidden: !!j.introHidden,
      ...(typeof j.owner === 'string' && j.owner ? { owner: j.owner } : {}),
    };
  } catch {
    return { ...EMPTY };
  }
}

export function saveHamleAvi(patch: Partial<HamleAviLocal>): HamleAviLocal {
  const next = { ...loadHamleAvi(), ...patch };
  try {
    globalThis.localStorage?.setItem(KEY, JSON.stringify(next));
  } catch {
    // Depo yazılamıyor: ekran bellekteki değerle sürer.
  }
  return next;
}

/** Sunucu değerleriyle cihazı birleştirir (rekor: büyüğü, görülenler ve çözülenler: birleşim). */
export function mergeWithServer(server: { best: number; seen: number[]; solved: number[] }): HamleAviLocal {
  const l = loadHamleAvi();
  return saveHamleAvi({
    best: Math.max(l.best, server.best),
    seen: mergeSeen(l.seen, server.seen),
    solved: mergeSeen(l.solved, server.solved),
  });
}

/**
 * Cihazdaki ilerlemeyi o anki oturuma bağlar — ekran ilk okumadan ÖNCE çağrılır (HA2-W7, 17 Ara 2026).
 *
 * Neden: depo hesaba bağlı değildi; aynı cihazda A'dan çıkıp B ile girince A'nın rekoru/görülen/çözülen
 * kümesi açılışta `mergeWithServer` → `reportHamleAvi` ile B'nin SUNUCU satırına birleşiyordu. Sunucu
 * yalnız İLERİ gittiğinden (`greatest` + küme birleşimi) bu GERİ ALINAMAZ; k-lig Hamle Avı sekmesi
 * (ROADMAP #51, birincil ölçüt `best_streak`) açılınca sıralamayı bozar.
 *
 * Kural:
 * - Sahip aynı → dokunma.
 * - Sahipsiz (eski depo) ya da misafir deposu + girişli hesap → hesap BİR KEZ sahiplenir, veri korunur
 *   (misafirin tek kaynağı cihaz; giriş yapınca ilerlemesi hesabına geçmeli — eski davranış).
 * - Başka bir hesabın deposu (ya da hesap deposu + misafir) → ilerleme SIFIRLANIR. Kaybolan bir şey yok:
 *   o hesabın ilerlemesi zaten sunucusunda, geri girince `mergeWithServer` getirir.
 * - Tanıtım tercihi (`introHidden`) cihaza ait, hiçbir durumda silinmez.
 *
 * Dönüş: ilerleme sıfırlandıysa `true` (ekran bellekteki değerleri de tazelemeli).
 */
export function claimHamleAviFor(userId: string | null | undefined): boolean {
  const want = userId || HAMLE_AVI_GUEST;
  const l = loadHamleAvi();
  if (l.owner === want) return false;
  const claimable = l.owner === undefined || (l.owner === HAMLE_AVI_GUEST && want !== HAMLE_AVI_GUEST);
  if (claimable) {
    saveHamleAvi({ owner: want });
    return false;
  }
  saveHamleAvi({ best: 0, seen: [], solved: [], owner: want });
  return true;
}
