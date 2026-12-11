// Kelimeki — "Kelime Avı" saf mantığı (11 Aralık 2026, ROADMAP #54).
//
// 5 harfli bir kelimeyi 6 hamlede ve 5 dakikada bul; bulursan seri +1, bulamazsan seri 0.
// Hamle Avı'nın (`hamleAvi.ts`) kardeşi: seri/rekor/pas kuralları BURADA, ekran (`KelimeAvi.tsx`)
// yalnızca çizer. Kararlar: docs/decisions/product-backlog.md → "Kelime Avı".
//
// ⚠ Motora DOKUNMAZ: reducer/GameState/Dart motoru yok; yalnızca sözlük kümesini (`WORD_SET`) okur.
// ⚠ Kelime listesi KÜÇÜK harfli saklanır; karşılaştırma/ekran için `trUpper`/`trLower` (native
//   `toUpperCase` i/İ ve ı/I'yı bozar).
import { trLower, trUpper } from './turkish';

export const KELIME_AVI_SECONDS = 5 * 60;
export const KELIME_AVI_WARN_SECONDS = 30;
export const KELIME_AVI_LENGTH = 5;
export const KELIME_AVI_MAX_GUESSES = 6;
/** Her SERİDE 2 pas (pas seriyi bitirmez, seriye sayılmaz); seri bitince yeniden 2. */
export const KELIME_AVI_PASSES = 2;
/** Üst üste aynı kelime gelmesin: son N cevap havuz dışı tutulur. */
export const KELIME_AVI_RECENT = 50;

/** 29 harfli Türkçe Q klavye: 10 + 11 + 8 (alt satırın başına Sil, sonuna Gönder ekranda eklenir). */
export const KELIME_AVI_KEY_ROWS: readonly (readonly string[])[] = [
  ['E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', 'Ğ', 'Ü'],
  ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ş', 'İ'],
  ['Z', 'C', 'V', 'B', 'N', 'M', 'Ö', 'Ç'],
];

export const KELIME_AVI_LETTERS: ReadonlySet<string> = new Set(KELIME_AVI_KEY_ROWS.flat());

export type LetterState = 'ok' | 'near' | 'no';

/** Cevap havuzu = sözlükteki 5 harflilerin TAMAMI (kullanıcı kararı, 11 Ara 2026: hiçbiri çıkarılmaz). */
export function buildPool(wordSet: ReadonlySet<string>): string[] {
  const out: string[] = [];
  for (const w of wordSet) {
    if (w.length === KELIME_AVI_LENGTH) out.push(w);
  }
  return out;
}

/** Düz rastgele; son `KELIME_AVI_RECENT` cevap hariç. `rng` 0..1 (testte sabitlenebilir). */
export function pickAnswer(pool: readonly string[], recent: readonly string[], rng: () => number = Math.random): string {
  const skip = new Set(recent.slice(-KELIME_AVI_RECENT));
  let candidates = pool.filter((w) => !skip.has(w));
  if (candidates.length === 0) candidates = pool.slice();
  return candidates[Math.min(candidates.length - 1, Math.floor(rng() * candidates.length))];
}

/**
 * Tahmini cevaba göre boyar (iki geçiş: önce doğru yerler, sonra kalan harflerden "başka yerde").
 * Tekrarlayan harfte fazladan turuncu verilmez (cevapta tek A varken iki A tahmini: yalnızca biri renklenir).
 * İkisi de BÜYÜK harf ve aynı uzunlukta olmalı.
 */
export function evaluateGuess(guess: string, answer: string): LetterState[] {
  const g = [...guess];
  const a = [...answer];
  const res: LetterState[] = g.map(() => 'no');
  const left = new Map<string, number>();
  for (let i = 0; i < a.length; i++) {
    if (g[i] === a[i]) res[i] = 'ok';
    else left.set(a[i], (left.get(a[i]) ?? 0) + 1);
  }
  for (let i = 0; i < g.length; i++) {
    if (res[i] === 'ok') continue;
    const n = left.get(g[i]) ?? 0;
    if (n > 0) {
      res[i] = 'near';
      left.set(g[i], n - 1);
    }
  }
  return res;
}

const RANK: Record<LetterState, number> = { no: 0, near: 1, ok: 2 };

/** Klavye renkleri: bir harf hiçbir zaman daha zayıf duruma düşmez (ok > near > no). */
export function mergeKeyStates(
  prev: Readonly<Record<string, LetterState>>,
  guess: string,
  result: readonly LetterState[],
): Record<string, LetterState> {
  const next = { ...prev };
  [...guess].forEach((ch, i) => {
    const cur = next[ch];
    if (cur === undefined || RANK[result[i]] > RANK[cur]) next[ch] = result[i];
  });
  return next;
}

/** Tahmin geçerli mi: 5 harf, hepsi 29 harften biri, sözlükte var. Hata metni Türkçe, yoksa null. */
export function guessProblem(guess: string, wordSet: ReadonlySet<string>): string | null {
  const g = [...guess];
  if (g.length < KELIME_AVI_LENGTH) return 'Kelime 5 harfli olmalı';
  if (!g.every((c) => KELIME_AVI_LETTERS.has(c))) return 'Geçersiz harf';
  if (!wordSet.has(trLower(guess))) return 'Sözlükte yok';
  return null;
}

/** Klavyeden gelen tek karakteri harfe çevirir (i→İ, ı→I); harf değilse null. */
export function keyToLetter(key: string): string | null {
  if ([...key].length !== 1) return null;
  const up = trUpper(key);
  return KELIME_AVI_LETTERS.has(up) ? up : null;
}

// ── Seri / rekor / pas ──────────────────────────────────────────────────────
export interface RunState {
  /** Üst üste bulunan kelime sayısı. */
  streak: number;
  /** Seri içindeki tahmin toplamı (ortalama = guessSum / streak). */
  guessSum: number;
  /** Seri içindeki toplam süre (sn). */
  secondsSum: number;
  passesLeft: number;
}

export const NEW_RUN: RunState = { streak: 0, guessSum: 0, secondsSum: 0, passesLeft: KELIME_AVI_PASSES };

export function onFound(run: RunState, guesses: number, seconds: number): RunState {
  return {
    ...run,
    streak: run.streak + 1,
    guessSum: run.guessSum + guesses,
    secondsSum: run.secondsSum + Math.max(0, seconds),
  };
}

/** Bulamama / süre bitti / çıkış: seri sıfırlanır, pas hakkı yenilenir. */
export function onMissed(): RunState {
  return { ...NEW_RUN };
}

/** Pas: seriyi bozmaz, seriye sayılmaz; hak yoksa aynı durum döner. */
export function onPass(run: RunState): RunState {
  return run.passesLeft > 0 ? { ...run, passesLeft: run.passesLeft - 1 } : run;
}

export interface BestRecord {
  streak: number;
  /** Seri içi ortalama tahmin (düşük iyi); seri 0 ise 0. */
  avgGuesses: number;
  /** Seri içi toplam süre sn (düşük iyi). */
  seconds: number;
}

export const NO_RECORD: BestRecord = { streak: 0, avgGuesses: 0, seconds: 0 };

export function recordOf(run: RunState): BestRecord {
  return {
    streak: run.streak,
    avgGuesses: run.streak > 0 ? run.guessSum / run.streak : 0,
    seconds: run.secondsSum,
  };
}

/**
 * Rekor sırası (kullanıcı kararı, 11 Ara 2026): en uzun seri → eşitlikte seri içi tahmin ortalaması (düşük)
 * → o da eşitse toplam süre (düşük). `a`, `b`den İYİ mi.
 */
export function isBetterRecord(a: BestRecord, b: BestRecord): boolean {
  if (a.streak !== b.streak) return a.streak > b.streak;
  if (a.streak === 0) return false;
  if (a.avgGuesses !== b.avgGuesses) return a.avgGuesses < b.avgGuesses;
  return a.seconds < b.seconds;
}

/** Seri ilerledikçe rekor güncellenir (her bulunan kelimeden sonra çağrılır). */
export function bestAfter(best: BestRecord, run: RunState): BestRecord {
  const cand = recordOf(run);
  return isBetterRecord(cand, best) ? cand : best;
}
