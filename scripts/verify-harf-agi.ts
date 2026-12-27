// Kelimeki — Harf Ağı doğrulayıcısı (15 Aralık 2026, ROADMAP #57).
//
// 1) Sabitler: kullanıcı kararları (4×4 4 dk · 5×5 5 dk, en kısa kelime 3/4, puan tablosu, kelime aralığı).
// 2) Torba: jokersiz 98 taş, tahta yerinden çekiliş.
// 3) Yol: komşuluk (çapraz dahil), tekrar yok, geri dönünce kısalma.
// 4) Çözücü: bilinen bir tahtada bilinen kelimeler; kısa/bilinmeyen/tekrar ayrımı; I ↔ İ ayrı.
// 5) Üretici: kelime sayısı aralıkta, deneme sayısı ve süre makul (tarayıcı anında üretmeli).
// 6) Rekor sırası: puan → kelime sayısı → en uzun.
import { preloadWordSet, getWordSet } from '../src/data/wordSetLoader';
import {
  HARF_AGI_BAG, HARF_AGI_MIN_LEN, HARF_AGI_SECONDS, HARF_AGI_WORD_RANGE, extendPath, generateBoard,
  isAdjacent, isBetterRecord, isValidPath, judgeWord, missedWords, recordOf, solveBoard, wordPoints,
  type BoardSize,
} from '../src/utils/harfAgi';

let fail = 0;
const ok = (c: boolean, m: string) => { if (!c) { fail++; console.log('✗ ' + m); } };
const eq = (a: unknown, b: unknown, m: string) => ok(JSON.stringify(a) === JSON.stringify(b), `${m}: ${JSON.stringify(a)} ≠ ${JSON.stringify(b)}`);

await preloadWordSet();
const ws = getWordSet();

// 1) Sabitler
eq(HARF_AGI_SECONDS, { 4: 240, 5: 300 }, 'süre 4×4: 4 dk, 5×5: 5 dk');
eq(HARF_AGI_MIN_LEN, { 4: 3, 5: 4 }, 'en kısa kelime 4×4: 3, 5×5: 4');
eq([3, 4, 5, 6, 7, 8, 12].map((n) => wordPoints(n, 4)), [1, 1, 2, 3, 5, 10, 10], '4×4 puan tablosu');
eq([3, 4, 5, 6, 7, 8].map((n) => wordPoints(n, 5)), [0, 1, 2, 3, 5, 10], '5×5 puan tablosu (3 harf geçersiz)');
eq(HARF_AGI_WORD_RANGE, { 4: [40, 80], 5: [50, 100] }, 'kelime aralığı — yayından sonra DEĞİŞMEZ (rekorlar)');

// 2) Torba
ok(HARF_AGI_BAG.length === 98, `torba jokersiz 98 taş olmalı (şimdi ${HARF_AGI_BAG.length})`);
ok(!HARF_AGI_BAG.includes('?'), 'torbada joker olmamalı');
ok(HARF_AGI_BAG.includes('I') && HARF_AGI_BAG.includes('İ'), 'I ve İ ayrı harfler olmalı');

// 3) Yol
ok(isAdjacent(0, 5, 4) && isAdjacent(0, 1, 4) && isAdjacent(0, 4, 4), '0 köşesi sağ/alt/çapraz komşu');
ok(!isAdjacent(3, 4, 4), 'satır sonu sonraki satırın başına komşu DEĞİL');
ok(!isAdjacent(0, 2, 4) && !isAdjacent(5, 5, 4), 'uzak/aynı hücre komşu değil');
ok(isValidPath([0, 1, 5, 4], 4) && !isValidPath([0, 1, 0], 4) && !isValidPath([0, 2], 4), 'yol kuralı');
eq(extendPath([0, 1, 2], 1, 4), [0, 1], 'önceki hücreye dönünce kısalır');
eq(extendPath([0, 1], 3, 4), [0, 1], 'komşu olmayan hücre yok sayılır');
eq(extendPath([0, 1, 5], 0, 4), [0, 1, 5], 'yoldaki eski hücre yok sayılır');

// 4) Çözücü — analiz sayfasındaki örnek tahta (15 Ara 2026)
const B = [...'NÇRANARĞİFİTSLLÜ'];
const sol = solveBoard(B, 4, ws);
for (const w of ['NAR', 'ARAÇ', 'İNANÇ', 'İRFAN', 'LİRA', 'FLÜT', 'SİNARİT']) ok(sol.has(w), `örnek tahtada ${w} bulunmalı`);
ok(sol.size === 62, `örnek tahta 62 kelime (şimdi ${sol.size}) — sözlük değiştiyse sayıyı güncelle`);
ok(![...sol].some((w) => [...w].length < 3), '4×4 çözümünde 3 harften kısa kelime olmamalı');
// N(4) A(5) R(6)
eq(judgeWord(B, [4, 5, 6], 4, sol, []), { kind: 'ok', word: 'NAR', points: 1 }, 'NAR geçerli, 1 puan');
eq(judgeWord(B, [4, 5, 6], 4, sol, ['NAR']).kind, 'repeat', 'tekrar');
eq(judgeWord(B, [4, 5], 4, sol, []).kind, 'short', 'kısa');
eq(judgeWord(B, [0, 1, 2], 4, sol, []).kind, 'unknown', 'sözlükte yok (NÇR)');
const sol5 = solveBoard([...'LMLECSĞAİETIEEEYAŞKLZALDÜ'], 5, ws);
ok(![...sol5].some((w) => [...w].length < 4), '5×5 çözümünde 4 harften kısa kelime olmamalı');
ok(sol5.has('SIĞLA') && sol5.has('AİLECE'), '5×5 örnekte SIĞLA ve AİLECE (I ve İ ayrı)');
eq(missedWords(sol, ['SİNARİT'], 3), ['SİNARA', 'TİFLİS', 'TİRFİL'], 'kaçırılanlar: en uzun önce, Türkçe sıra');

// 5) Üretici
let seed = 12345;
const rng = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);
for (const size of [4, 5] as BoardSize[]) {
  const [lo, hi] = HARF_AGI_WORD_RANGE[size];
  const N = 60;
  let inRange = 0, attempts = 0, maxAttempts = 0;
  const t0 = performance.now();
  for (let k = 0; k < N; k++) {
    const g = generateBoard(size, ws, rng);
    if (g.solutions.size >= lo && g.solutions.size <= hi) inRange++;
    attempts += g.attempts;
    maxAttempts = Math.max(maxAttempts, g.attempts);
    ok(g.letters.length === size * size, 'tahta boyu');
  }
  const ms = (performance.now() - t0) / N;
  console.log(`${size}×${size}: ${inRange}/${N} aralıkta · ortalama ${(attempts / N).toFixed(1)} deneme (en çok ${maxAttempts}) · tahta başına ${ms.toFixed(1)} ms (Node; ağaç kurulumu dahil ilk tahtada)`);
  ok(inRange === N, `${size}×${size}: aralık dışı tahta üretildi`);
}

// 6) Rekor
ok(isBetterRecord({ score: 10, words: 5, longest: 4 }, { score: 9, words: 9, longest: 8 }), 'puan önce');
ok(isBetterRecord({ score: 10, words: 6, longest: 4 }, { score: 10, words: 5, longest: 8 }), 'eşit puanda kelime sayısı');
ok(isBetterRecord({ score: 10, words: 5, longest: 6 }, { score: 10, words: 5, longest: 5 }), 'sonra en uzun');
ok(!isBetterRecord({ score: 10, words: 5, longest: 5 }, { score: 10, words: 5, longest: 5 }), 'eşit rekor geçmez');
eq(recordOf(['NAR', 'İNANÇ', 'SİNARİT'], 4), { score: 8, words: 3, longest: 7 }, 'recordOf');

if (fail) { console.log(`\n${fail} hata`); process.exit(1); }
console.log('✓ Harf Ağı doğrulandı');
