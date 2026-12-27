// Kelimeki — "Harf Ağı" saf mantığı (15 Aralık 2026, ROADMAP #57).
//
// 4×4 ya da 5×5 harf tahtasında komşu (çapraz dahil) harfleri birleştirerek süre dolmadan kelime bul (4×4: 4 dk, 5×5: 5 dk).
// Seri YOK: tur süre dolunca ya da BİTİR'e basılınca biter; rekor = o tahta boyunda bir turda
// alınan en yüksek puan. Kurallar BURADA, ekran (`HarfAgi.tsx`) yalnızca çizer.
// Kararlar: docs/decisions/product-backlog.md → "Harf tahtasında kelime bulma".
//
// ⚠ Motora DOKUNMAZ: reducer/GameState/Dart motoru yok; yalnızca sözlük kümesini (`WORD_SET`) ve
//   torbanın harf dağılımını (`TILE_DATA`) okur.
// ⚠ Sözlük KÜÇÜK harfli; tahta BÜYÜK harfli. Dönüşüm yalnızca `trUpper` (I/İ ayrı taşlar).
// ⚠ "Boggle" bir marka: kodda/metinde oyunun adı olarak GEÇMEZ.
import { TILE_DATA } from '../data/tiles';
import { trCompare, trUpper } from './turkish';

export type BoardSize = 4 | 5;

/** Tur süresi tahta boyuna göre (kullanıcı kararı, 24 Ara 2026): 4×4 → 4 dk, 5×5 → 5 dk. */
export const HARF_AGI_SECONDS: Readonly<Record<BoardSize, number>> = { 4: 4 * 60, 5: 5 * 60 };
export const HARF_AGI_WARN_SECONDS = 30;
export const HARF_AGI_SIZES: readonly BoardSize[] = [4, 5];

/** En kısa geçerli kelime (kullanıcı kararı, 15 Ara 2026): 4×4'te 3, 5×5'te 4 harf. */
export const HARF_AGI_MIN_LEN: Readonly<Record<BoardSize, number>> = { 4: 3, 5: 4 };

/**
 * Tahtadaki kelime sayısı bu aralıkta olmalı; değilse tahta yeniden çekilir (kullanıcı kararı, 15 Ara
 * 2026). Amaç: rekor şansa dönmesin. ⚠ Yayından sonra DEĞİŞTİRME — eski rekorlar karşılaştırılamaz olur.
 */
export const HARF_AGI_WORD_RANGE: Readonly<Record<BoardSize, readonly [number, number]>> = {
  4: [40, 80],
  5: [50, 100],
};

/** Sonuç ekranında gösterilen kaçırılan kelime sayısı (en uzunlar). */
export const HARF_AGI_MISSED_SHOWN = 10;

/** Puan tablosu (kullanıcının verdiği tablo): 3→1 · 4→1 · 5→2 · 6→3 · 7→5 · 8+→10. Kısa kelime 0. */
export function wordPoints(length: number, size: BoardSize): number {
  if (length < HARF_AGI_MIN_LEN[size]) return 0;
  if (length >= 8) return 10;
  return ({ 3: 1, 4: 1, 5: 2, 6: 3, 7: 5 } as Record<number, number>)[length] ?? 0;
}

/** Torbanın jokersiz harfleri (98 taş): tahta bunlardan yerine konmadan çekilir. */
export const HARF_AGI_BAG: readonly string[] = Object.entries(TILE_DATA).flatMap(([l, t]) =>
  l === '?' ? [] : Array.from({ length: t.cnt }, () => l),
);

/** İki hücre komşu mu (yatay, dikey ya da çapraz; aynı hücre değil). */
export function isAdjacent(a: number, b: number, size: BoardSize): boolean {
  if (a === b) return false;
  const dr = Math.abs(Math.floor(a / size) - Math.floor(b / size));
  const dc = Math.abs((a % size) - (b % size));
  return dr <= 1 && dc <= 1;
}

/** Yol geçerli mi: hücreler tahtada, ardışıklar komşu, hiçbir hücre iki kez yok. */
export function isValidPath(path: readonly number[], size: BoardSize): boolean {
  const seen = new Set<number>();
  for (let i = 0; i < path.length; i++) {
    const c = path[i];
    if (!Number.isInteger(c) || c < 0 || c >= size * size || seen.has(c)) return false;
    if (i > 0 && !isAdjacent(path[i - 1], c, size)) return false;
    seen.add(c);
  }
  return true;
}

/**
 * Sürüklemede parmak bir hücreye girdi: yola eklenir, bir önceki hücreye dönüldüyse son hücre çıkar,
 * komşu olmayan ya da zaten yoldaki hücre YOK SAYILIR (yol değişmez).
 */
export function extendPath(path: readonly number[], cell: number, size: BoardSize): number[] {
  if (path.length === 0) return [cell];
  const last = path[path.length - 1];
  if (cell === last) return path.slice();
  if (path.length > 1 && cell === path[path.length - 2]) return path.slice(0, -1);
  if (path.includes(cell) || !isAdjacent(last, cell, size)) return path.slice();
  return [...path, cell];
}

// ── Sözlük ağacı + çözücü ───────────────────────────────────────────────────
interface Node {
  next: Map<string, Node>;
  word: boolean;
}

const trieCache = new WeakMap<ReadonlySet<string>, Node>();

/** Sözlükten (BÜYÜK harfe çevrilmiş) harf ağacı; aynı küme için bir kez kurulur. 25+ harf alınmaz. */
function trieFor(wordSet: ReadonlySet<string>): Node {
  const cached = trieCache.get(wordSet);
  if (cached) return cached;
  const root: Node = { next: new Map(), word: false };
  for (const w of wordSet) {
    const up = [...trUpper(w)];
    if (up.length < 3 || up.length > 25) continue;
    let n = root;
    for (const ch of up) {
      let nx = n.next.get(ch);
      if (!nx) {
        nx = { next: new Map(), word: false };
        n.next.set(ch, nx);
      }
      n = nx;
    }
    n.word = true;
  }
  trieCache.set(wordSet, root);
  return root;
}

/** Tahtadaki TÜM geçerli kelimeler (en kısa uzunluk kuralı uygulanmış, BÜYÜK harf, tekrarsız). */
export function solveBoard(board: readonly string[], size: BoardSize, wordSet: ReadonlySet<string>): Set<string> {
  const root = trieFor(wordSet);
  const min = HARF_AGI_MIN_LEN[size];
  const found = new Set<string>();
  const used = new Array<boolean>(board.length).fill(false);
  const dfs = (i: number, node: Node, s: string) => {
    const nx = node.next.get(board[i]);
    if (!nx) return;
    const w = s + board[i];
    if (nx.word && w.length >= min) found.add(w);
    used[i] = true;
    const r = Math.floor(i / size);
    const c = i % size;
    for (let dr = -1; dr <= 1; dr++) {
      for (let dc = -1; dc <= 1; dc++) {
        const rr = r + dr;
        const cc = c + dc;
        if ((dr || dc) && rr >= 0 && cc >= 0 && rr < size && cc < size && !used[rr * size + cc]) dfs(rr * size + cc, nx, w);
      }
    }
    used[i] = false;
  };
  for (let i = 0; i < board.length; i++) dfs(i, root, '');
  return found;
}

/** Torbadan yerine koymadan `size²` harf çeker (Fisher–Yates'in ilk adımları). */
export function drawBoard(size: BoardSize, rng: () => number = Math.random): string[] {
  const bag = HARF_AGI_BAG.slice();
  const n = size * size;
  for (let i = 0; i < n; i++) {
    const j = i + Math.floor(rng() * (bag.length - i));
    [bag[i], bag[j]] = [bag[j], bag[i]];
  }
  return bag.slice(0, n);
}

export interface GeneratedBoard {
  letters: string[];
  solutions: Set<string>;
  /** Kaç çekilişte bulundu (ölçüm/doğrulayıcı için). */
  attempts: number;
}

/**
 * Kelime sayısı `HARF_AGI_WORD_RANGE` içinde olan bir tahta üretir. `maxAttempts` dolarsa aralığa EN
 * YAKIN tahta döner (oyun hiç kilitlenmesin; ölçümde aralığa düşme oranı ~%40-50, yani pratikte olmaz).
 */
export function generateBoard(
  size: BoardSize,
  wordSet: ReadonlySet<string>,
  rng: () => number = Math.random,
  maxAttempts = 200,
): GeneratedBoard {
  const [lo, hi] = HARF_AGI_WORD_RANGE[size];
  let best: GeneratedBoard | null = null;
  let bestGap = Infinity;
  for (let a = 1; a <= maxAttempts; a++) {
    const letters = drawBoard(size, rng);
    const solutions = solveBoard(letters, size, wordSet);
    const n = solutions.size;
    const gap = n < lo ? lo - n : n > hi ? n - hi : 0;
    if (gap === 0) return { letters, solutions, attempts: a };
    if (gap < bestGap) {
      bestGap = gap;
      best = { letters, solutions, attempts: a };
    }
  }
  return best!;
}

export type SubmitResult =
  | { kind: 'ok'; word: string; points: number }
  | { kind: 'short'; word: string }
  | { kind: 'unknown'; word: string }
  | { kind: 'repeat'; word: string };

/** Parmak kalktı: yoldan kelime kurulur ve sınanır. Yol GEÇERLİ olmalı (`isValidPath`). */
export function judgeWord(
  board: readonly string[],
  path: readonly number[],
  size: BoardSize,
  solutions: ReadonlySet<string>,
  found: readonly string[],
): SubmitResult {
  const word = path.map((i) => board[i]).join('');
  if ([...word].length < HARF_AGI_MIN_LEN[size]) return { kind: 'short', word };
  if (!solutions.has(word)) return { kind: 'unknown', word };
  if (found.includes(word)) return { kind: 'repeat', word };
  return { kind: 'ok', word, points: wordPoints([...word].length, size) };
}

/** Kaçırılanlar: en uzun önce, eşitlikte Türkçe alfabe sırası; ilk `limit` tanesi. */
export function missedWords(solutions: ReadonlySet<string>, found: readonly string[], limit = HARF_AGI_MISSED_SHOWN): string[] {
  const f = new Set(found);
  return [...solutions]
    .filter((w) => !f.has(w))
    .sort((a, b) => [...b].length - [...a].length || trCompare(a, b))
    .slice(0, limit);
}

// ── Rekor ───────────────────────────────────────────────────────────────────
export interface HarfAgiRecord {
  score: number;
  words: number;
  /** En uzun bulunan kelimenin harf sayısı. */
  longest: number;
}

export const NO_RECORD: HarfAgiRecord = { score: 0, words: 0, longest: 0 };

export function recordOf(found: readonly string[], size: BoardSize): HarfAgiRecord {
  let score = 0;
  let longest = 0;
  for (const w of found) {
    const n = [...w].length;
    score += wordPoints(n, size);
    longest = Math.max(longest, n);
  }
  return { score, words: found.length, longest };
}

/** Rekor sırası (kullanıcı kararı, 15 Ara 2026): puan → kelime sayısı → en uzun kelime. */
export function isBetterRecord(a: HarfAgiRecord, b: HarfAgiRecord): boolean {
  if (a.score !== b.score) return a.score > b.score;
  if (a.words !== b.words) return a.words > b.words;
  return a.longest > b.longest;
}
