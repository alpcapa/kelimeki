// Kelimeki — Hamle Avı doğrulayıcısı (3 Kasım 2026, ROADMAP #48).
//
// 1) Saf mantık: seri/rekor kuralları, "görülenler" seçimi (tekrar YOK), birleşim.
// 2) BANKA TAZELİĞİ: bankadan örnek pozisyonlar motorla YENİDEN çözülür ve
//    anahtar (`k`) tutmalı — puan/vergi/bölge kuralı değişirse banka sessizce
//    bayatlardı (bu proje o sınıf hatayı birkaç kez yaşadı). Bankayı
//    `npm run generate-hamle-avi-bank` ile yeniden üret.
// 3) Biçim: 7 harflik raf, tahta sınırları, tekil kimlik.
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { preloadWordSet } from '../src/data/wordSetLoader';
import { gameReducer } from '../src/game/gameReducer';
import {
  HAMLE_AVI_SECONDS, isCorrect, mergeSeen, netGain, onFound, onMissed, pickNext,
  positionToState, shouldWarnOnLeave, type HamleAviPosition,
} from '../src/utils/hamleAvi';
import { solve, replayDelta } from './lib/hamle-avi-solver';
import { findBestNetMove } from '../src/utils/hamleAviSolve';
import { HAMLE_AVI_GUEST, claimHamleAviFor, loadHamleAvi, mergeWithServer, saveHamleAvi } from '../src/utils/hamleAviStore';

let fail = 0;
const ok = (c: boolean, m: string) => { if (!c) { fail++; console.log('✗ ' + m); } };

// 4) Cihaz deposunun SAHİBİ (HA2-W7, 17 Ara 2026): başka hesabın ilerlemesi yeni hesaba birleşmez.
{
  const mem = new Map<string, string>();
  (globalThis as { localStorage?: unknown }).localStorage = {
    getItem: (k: string) => mem.get(k) ?? null,
    setItem: (k: string, v: string) => void mem.set(k, v),
    removeItem: (k: string) => void mem.delete(k),
  };
  const A = '11111111-1111-1111-1111-111111111111';
  const B = '22222222-2222-2222-2222-222222222222';
  // Eski (sahipsiz) depo: ilk giren hesap sahiplenir, veri korunur.
  saveHamleAvi({ best: 5, seen: [1, 2, 3], solved: [2], introHidden: true });
  ok(claimHamleAviFor(A) === false, 'sahipsiz depo: sıfırlama olmamalı');
  ok(loadHamleAvi().owner === A && loadHamleAvi().best === 5, 'sahipsiz depo A tarafından sahiplenilmeli, rekor korunmalı');
  ok(claimHamleAviFor(A) === false && loadHamleAvi().seen.length === 3, 'aynı sahip: dokunulmamalı');
  // A'nın deposu + B girişi → sıfırlanır; tanıtım tercihi kalır; sunucudaki B birleşir.
  ok(claimHamleAviFor(B) === true, 'başka hesap: sıfırlama bildirilmeli');
  const b = loadHamleAvi();
  ok(b.owner === B && b.best === 0 && b.seen.length === 0 && b.solved.length === 0, "A'nın ilerlemesi B'ye geçmemeli");
  ok(b.introHidden === true, 'tanıtım tercihi cihaza ait, korunmalı');
  const m = mergeWithServer({ best: 2, seen: [9], solved: [] });
  ok(m.owner === B && m.best === 2 && m.seen.join() === '9', 'sunucu birleşimi sahibi korumalı');
  // Hesap deposu + misafir → sıfırlanır (B'nin verisi misafire kalmaz).
  ok(claimHamleAviFor(null) === true && loadHamleAvi().owner === HAMLE_AVI_GUEST && loadHamleAvi().best === 0, 'hesap deposu misafire geçmemeli');
  // Misafir ilerlemesi + giriş → hesap BİR KEZ sahiplenir.
  saveHamleAvi({ best: 4, seen: [7] });
  ok(claimHamleAviFor(A) === false && loadHamleAvi().owner === A && loadHamleAvi().best === 4, 'misafir ilerlemesi girişte hesaba geçmeli');
  ok(claimHamleAviFor(B) === true && loadHamleAvi().best === 0, 'A sahiplendikten sonra B alamamalı');
  // Misafir → misafir: sahipsiz depo misafirce sahiplenilir.
  mem.clear();
  saveHamleAvi({ best: 3, seen: [1] });
  ok(claimHamleAviFor(undefined) === false && loadHamleAvi().owner === HAMLE_AVI_GUEST && loadHamleAvi().best === 3, 'sahipsiz depo misafirce sahiplenilmeli');
  (globalThis as { localStorage?: unknown }).localStorage = undefined;
}

const bank: HamleAviPosition[] = JSON.parse(readFileSync(resolve(process.cwd(), 'src/data/hamleAviBank.json'), 'utf8'));
ok(bank.length > 0, 'banka boş');
ok(HAMLE_AVI_SECONDS === 180, 'süre 3 dk olmalı (kullanıcı kararı 3 Kas 2026)');

// 3) biçim
ok(new Set(bank.map((p) => p.id)).size === bank.length, 'kimlikler tekil değil');
for (const p of bank) {
  ok(p.r.length === 7, `#${p.id}: raf 7 değil`);
  ok(p.o === 0 || p.o === 1, `#${p.id}: sahip 0/1 değil`);
  ok(p.t.every(([r, c]) => r >= 0 && r < 13 && c >= 0 && c < 13), `#${p.id}: tahta dışı taş`);
  ok(p.k >= 10 && p.w.length >= 3, `#${p.id}: kalite filtresi ihlali`);
}

// 1) saf mantık
let s = { streak: 0, best: 4 };
s = onFound(s); s = onFound(s);
ok(s.streak === 2 && s.best === 4, 'seri 2, rekor 4 kalmalı');
ok(shouldWarnOnLeave(s), 'seri varken çıkış uyarısı gerekir');
for (let i = 0; i < 3; i++) s = onFound(s);
ok(s.best === 5, 'rekor yükselmeli');
s = onMissed(s);
ok(s.streak === 0 && s.best === 5, 'kaçırınca seri 0, rekor korunur');
ok(!shouldWarnOnLeave(s), 'seri 0 iken uyarı gereksiz');

const seen = new Set<number>();
const solved = new Set<number>();
const rnd = (() => { let a = 7; return () => ((a = (a * 1664525 + 1013904223) >>> 0) / 4294967296); })();
// Taze evre: her bulmaca BİR kez gelir, görülen tekrar çıkmaz.
for (let i = 0; i < bank.length; i++) {
  const p = pickNext(bank, seen, solved, rnd);
  ok(!!p && !seen.has(p.id), 'görülen bulmaca taze evrede tekrar çıktı');
  if (p) seen.add(p.id);
}
// Hepsi GÖRÜLDÜ ama hiçbiri ÇÖZÜLMEDİ → banka bitmiş SAYILMAZ (2 Ara 2026 hatası).
ok(pickNext(bank, seen, solved, rnd) !== null, 'görüldü ≠ çözüldü: çözülmemişler geri gelmeli');
// Çözülmemişler döner; çözülenler bir daha çıkmaz; az önceki bulmaca başka aday varken çıkmaz.
solved.add(bank[0].id); solved.add(bank[1].id);
for (let i = 0; i < 200; i++) {
  const p = pickNext(bank, seen, solved, rnd, bank[2].id);
  ok(!!p && !solved.has(p.id) && p.id !== bank[2].id, 'çözülen ya da az önceki bulmaca çıktı');
}
// Tek aday kalınca (az önceki de o) yine o gelir — kilitlenme yok.
const hepsi = new Set(bank.map((p) => p.id)); hepsi.delete(bank[5].id);
ok(pickNext(bank, seen, hepsi, rnd, bank[5].id)?.id === bank[5].id, 'tek çözülmemiş bulmaca avoidId olsa da gelmeli');
// Yalnızca hepsi ÇÖZÜLÜNCE null.
ok(pickNext(bank, seen, new Set(bank.map((p) => p.id)), rnd) === null, 'hepsi çözülünce null dönmeli');
ok(JSON.stringify(mergeSeen([3, 1], [2, 3])) === '[1,2,3]', 'birleşim sıralı ve tekil olmalı');

// 2) tazelik
async function main() {
  await preloadWordSet();
  const sample = bank.filter((_, i) => i % Math.max(1, Math.floor(bank.length / 25)) === 0).slice(0, 25);
  for (const p of sample) {
    const st = positionToState(p, 'Sen');
    const sol = solve(st, 300);
    ok(sol.bestNet === p.k, `#${p.id}: bayat banka — anahtar ${p.k}, motor ${sol.bestNet}`);
    if (sol.best) {
      const d = replayDelta(st, sol.best);
      ok(d === p.k, `#${p.id}: reducer farkı ${d} ≠ anahtar ${p.k}`);
      ok(isCorrect(d ?? -1, p), `#${p.id}: en iyi hamle "doğru" sayılmadı`);
    }
    ok(!isCorrect(p.k - 1, p), `#${p.id}: anahtarın altı doğru sayıldı`);
    // Cihazdaki çözücü (süre bitince doğru hamleyi tahtada göstermek için) bankayı üreten çözücüyle AYNI anahtarı vermeli.
    const cli = findBestNetMove(st);
    ok(!!cli && cli.net === p.k, `#${p.id}: cihaz çözücüsü ${cli?.net} ≠ anahtar ${p.k}`);
  }
  // PLAY yolu: pas geçmek skor farkı 0 → doğru değil
  const st0 = positionToState(sample[0], 'Sen');
  ok(netGain(st0, gameReducer(st0, { type: 'PASS' })) === 0, 'pas net 0 olmalı');
  console.log(fail === 0 ? `✓ hamle-avi: ${bank.length} pozisyon, ${sample.length} yeniden çözüldü` : `✗ ${fail} hata`);
  process.exit(fail === 0 ? 0 : 1);
}
main();
