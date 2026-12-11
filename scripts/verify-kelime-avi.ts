// Kelimeki — Kelime Avı doğrulayıcısı (11 Aralık 2026, ROADMAP #54).
//
// 1) Havuz: sözlükteki 5 harflilerin TAMAMI (5.745, hiçbiri çıkarılmaz — kullanıcı kararı) ve hepsi
//    29 harfli klavyeyle yazılabilir (yazılamayan bir cevap oyunu kilitlerdi).
// 2) Boyama: tekrarlayan harf kuralı (fazladan turuncu YOK), klavye renginin geri düşmemesi.
// 3) Seri/rekor/pas: rekor sırası (seri → ortalama tahmin → süre), pas seriyi bozmaz, 2 hak.
// 4) Türkçe: i/İ ve ı/I, klavye 29 harf, doğrulama büyük/küçük harf farkını doğru kurar.
import { preloadWordSet, getWordSet } from '../src/data/wordSetLoader';
import {
  KELIME_AVI_KEY_ROWS, KELIME_AVI_LETTERS, KELIME_AVI_MAX_GUESSES, KELIME_AVI_PASSES,
  KELIME_AVI_SECONDS, NEW_RUN, bestAfter, buildPool, evaluateGuess, guessProblem,
  isBetterRecord, keyToLetter, mergeKeyStates, onFound, onMissed, onPass, pickAnswer,
  recordOf, type LetterState,
} from '../src/utils/kelimeAvi';
import { trUpper } from '../src/utils/turkish';

let fail = 0;
const ok = (c: boolean, m: string) => { if (!c) { fail++; console.log('✗ ' + m); } };
const eq = (a: unknown, b: unknown, m: string) => ok(JSON.stringify(a) === JSON.stringify(b), `${m}: ${JSON.stringify(a)} ≠ ${JSON.stringify(b)}`);

await preloadWordSet();
const ws = getWordSet();

// Sabitler (kullanıcı kararları, 11 Ara 2026)
ok(KELIME_AVI_SECONDS === 300, 'süre 5 dk olmalı');
ok(KELIME_AVI_MAX_GUESSES === 6, '6 hamle olmalı');
ok(KELIME_AVI_PASSES === 2, 'seri başına 2 pas olmalı');
ok(KELIME_AVI_LETTERS.size === 29, 'klavye 29 harf olmalı');
eq(KELIME_AVI_KEY_ROWS.map((r) => r.length), [10, 11, 8], 'klavye satırları 10+11+8');

// 1) Havuz
const pool = buildPool(ws);
ok(pool.length === 5745, `havuz 5.745 olmalı (şimdi ${pool.length}) — sözlük değiştiyse ROADMAP #54 sayısını da güncelle`);
let typable = 0;
for (const w of pool) if ([...trUpper(w)].every((c) => KELIME_AVI_LETTERS.has(c))) typable++;
ok(typable === pool.length, `havuzda klavyeyle yazılamayan ${pool.length - typable} kelime var`);
const rng = () => 0.5;
ok(pool.includes(pickAnswer(pool, [], rng)), 'seçilen cevap havuzda değil');
const first = pickAnswer(pool, [], rng);
ok(pickAnswer(pool, [first], rng) !== first, 'son cevap tekrar seçildi');
ok(pickAnswer(['abcde'.replace('abcde', 'kalem')], ['kalem'], rng) === 'kalem', 'havuz tükenince tekrar serbest olmalı');

// 2) Boyama
const E = (g: string, a: string) => evaluateGuess(g, a).join(',');
eq(E('KALEM', 'KALEM'), 'ok,ok,ok,ok,ok', 'tam eşleşme');
eq(E('BUTİK', 'BULUT'), 'ok,ok,near,no,no', 'BUTİK/BULUT');
eq(E('AAAAB', 'KALEM'), 'no,ok,no,no,no', 'AAAAB/KALEM: cevapta tek A var, doğru yerdeki alır, fazladan turuncu YOK');
eq(E('ALAAA', 'KALEM'), 'near,near,no,no,no', 'ALAAA/KALEM: tek A yalnızca bir kez renklenir');
eq(E('ERKEK', 'KEREM'), 'near,near,near,ok,no', 'ERKEK/KEREM: iki E, cevapta iki E');
let k: Record<string, LetterState> = {};
k = mergeKeyStates(k, 'KİTAP', ['no', 'no', 'near', 'no', 'no']);
k = mergeKeyStates(k, 'BUTİK', ['ok', 'ok', 'ok', 'no', 'no']);
ok(k['T'] === 'ok', 'klavye: near → ok yükselmeli');
k = mergeKeyStates(k, 'TAKAS', ['no', 'no', 'no', 'no', 'no']);
ok(k['T'] === 'ok', 'klavye: ok → no düşmemeli');

// 3) Seri / rekor / pas
let run = NEW_RUN;
run = onPass(run); run = onPass(run); run = onPass(run);
ok(run.passesLeft === 0 && run.streak === 0, 'pas: 2 hak, seriye sayılmaz, 3. pas etkisiz');
run = onFound(onFound(NEW_RUN, 3, 100), 5, 80);
eq([run.streak, run.guessSum, run.secondsSum], [2, 8, 180], 'onFound toplamları');
ok(onPass(run).streak === 2, 'pas seriyi bozmamalı');
eq(onMissed(), NEW_RUN, 'kaçırınca seri + pas yenilenir');
const r = (streak: number, avgGuesses: number, seconds: number) => ({ streak, avgGuesses, seconds });
ok(isBetterRecord(r(3, 5, 900), r(2, 1, 10)), 'uzun seri kazanır');
ok(isBetterRecord(r(3, 3, 900), r(3, 4, 10)), 'eşit seride düşük ortalama kazanır');
ok(isBetterRecord(r(3, 4, 100), r(3, 4, 200)), 'ortalama da eşitse az süre kazanır');
ok(!isBetterRecord(r(0, 0, 5), r(0, 0, 9)), 'seri 0 rekor sayılmaz');
ok(bestAfter(r(2, 3, 50), onFound(NEW_RUN, 4, 60)).streak === 2, 'daha kısa seri rekoru ezmez');
eq(recordOf(run), r(2, 4, 180), 'recordOf');

// 4) Türkçe
ok(keyToLetter('i') === 'İ' && keyToLetter('ı') === 'I' && keyToLetter('I') === 'I' && keyToLetter('İ') === 'İ', 'i/İ ı/I eşlemesi');
ok(keyToLetter('q') === null && keyToLetter('w') === null && keyToLetter('x') === null && keyToLetter('1') === null, 'Türkçe alfabede olmayan harfler');
ok(keyToLetter('ğ') === 'Ğ' && keyToLetter('ş') === 'Ş', 'ğ/ş');
eq(guessProblem('KAL', ws), 'Kelime 5 harfli olmalı', 'kısa tahmin');
eq(guessProblem('XQZWV', ws), 'Geçersiz harf', 'geçersiz harf');
eq(guessProblem('ZZZZZ', ws), 'Sözlükte yok', 'sözlükte yok');
eq(guessProblem('KİTAP', ws), null, 'geçerli tahmin (İ → i eşlemesi)');
eq(guessProblem('KALEM', ws), null, 'geçerli tahmin');

if (fail) { console.log(`\n${fail} başarısız`); process.exit(1); }
console.log(`Kelime Avı doğrulandı (havuz ${pool.length}).`);
