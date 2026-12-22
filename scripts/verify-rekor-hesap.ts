/**
 * Kapı: Harf Ağı + Kelime Avı rekoru HESABA bağlı (ROADMAP #58, 19 Aralık 2026).
 *
 * İki şeyi kilitler: (1) cihaz deposunun SAHİP kuralı (`claimHarfAgiFor` / `claimKelimeAviFor`) ve sunucu
 * birleştirmesi — A'nın rekoru B'nin hesabına geçemez (sunucu yalnızca İLERİ gittiğinden geri alınamaz;
 * Hamle Avı HA2-W7 dersi); (2) çağrı yerleri: ekran `best`i okumadan ÖNCE sahiplenir, effect `userId`ye
 * (user NESNESİ değil) bağlı, sunucu SQL'i cihazdaki rekor sırasını (satır karşılaştırması) kullanıyor.
 * Port ikizi kuralı `mobile/app/test/*_store_test.dart`ta.
 */
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

const mem = new Map<string, string>();
(globalThis as unknown as { localStorage: Storage }).localStorage = {
  getItem: (k: string) => mem.get(k) ?? null,
  setItem: (k: string, v: string) => void mem.set(k, v),
  removeItem: (k: string) => void mem.delete(k),
  clear: () => mem.clear(),
  key: () => null,
  length: 0,
} as Storage;

const { claimHarfAgiFor, loadHarfAgi, mergeHarfAgiWithServer, saveHarfAgi } = await import('../src/utils/harfAgiStore');
const { claimKelimeAviFor, loadKelimeAvi, mergeKelimeAviWithServer, saveKelimeAvi } = await import(
  '../src/utils/kelimeAviStore'
);

let dusen = 0;
const kontrol = (ad: string, kosul: boolean): void => {
  console.log(`  ${kosul ? '✓' : '✗'} ${ad}`);
  if (!kosul) dusen++;
};

const A = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
const B = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';

console.log('\nHarf Ağı — sahip kuralı\n');
mem.clear();
saveHarfAgi({ best: { 4: { score: 50, words: 8, longest: 6 }, 5: { score: 0, words: 0, longest: 0 } }, introHidden: true, size: 5 });
kontrol('eski (sahipsiz) depo + hesap → sahiplenir, rekor KORUNUR', !claimHarfAgiFor(A) && loadHarfAgi().best[4].score === 50);
kontrol('sahip aynı → dokunmaz', !claimHarfAgiFor(A) && loadHarfAgi().owner === A);
kontrol('A deposu + B → rekor SIFIRLANIR', claimHarfAgiFor(B) && loadHarfAgi().best[4].score === 0 && loadHarfAgi().owner === B);
kontrol('boy ve tanıtım tercihi cihazın: silinmez', loadHarfAgi().size === 5 && loadHarfAgi().introHidden);
kontrol('hesap deposu + misafir → SIFIRLANIR', (saveHarfAgi({ best: { 4: { score: 9, words: 1, longest: 3 }, 5: { score: 0, words: 0, longest: 0 } } }), claimHarfAgiFor(null)) && loadHarfAgi().best[4].score === 0);
saveHarfAgi({ best: { 4: { score: 9, words: 1, longest: 3 }, 5: { score: 0, words: 0, longest: 0 } } });
kontrol('misafir deposu + hesap → hesap sahiplenir, rekor KORUNUR (girişte birleşir)', !claimHarfAgiFor(A) && loadHarfAgi().best[4].score === 9);
mem.clear();
saveHarfAgi({ best: { 4: { score: 50, words: 8, longest: 6 }, 5: { score: 7, words: 2, longest: 4 } } });
mergeHarfAgiWithServer({ 4: { score: 50, words: 9, longest: 5 }, 5: { score: 3, words: 9, longest: 9 } });
kontrol('birleştirme: puan eşitse kelime sayısı belirler (sunucu 9 > 8)', loadHarfAgi().best[4].words === 9);
kontrol('birleştirme: düşük puan, çok kelime YİNE düşük (5×5 cihazda kalır)', loadHarfAgi().best[5].score === 7);

console.log('\nKelime Avı — sahip kuralı\n');
mem.clear();
saveKelimeAvi({ best: { streak: 5, avgGuesses: 3, seconds: 150 }, recent: ['kalem'], introHidden: true });
kontrol('eski depo + hesap → sahiplenir, rekor KORUNUR', !claimKelimeAviFor(A) && loadKelimeAvi().best.streak === 5);
kontrol('A deposu + B → rekor SIFIRLANIR', claimKelimeAviFor(B) && loadKelimeAvi().best.streak === 0);
kontrol('son görülen cevaplar ve tanıtım tercihi cihazın: silinmez', loadKelimeAvi().recent[0] === 'kalem' && loadKelimeAvi().introHidden);
saveKelimeAvi({ best: { streak: 5, avgGuesses: 3, seconds: 150 } });
mergeKelimeAviWithServer({ streak: 4, avgGuesses: 1, seconds: 10 });
kontrol('birleştirme: daha kısa seri, daha iyi ortalama YİNE geride', loadKelimeAvi().best.streak === 5);
mergeKelimeAviWithServer({ streak: 5, avgGuesses: 2.5, seconds: 400 });
kontrol('birleştirme: eşit seri → düşük ortalama kazanır', loadKelimeAvi().best.avgGuesses === 2.5);
mergeKelimeAviWithServer({ streak: 5, avgGuesses: 2.5, seconds: 300 });
kontrol('birleştirme: eşit seri+ortalama → düşük süre kazanır', loadKelimeAvi().best.seconds === 300);

console.log('\nÇağrı yerleri + sunucu sırası (kaynak taraması)\n');
const oku = (p: string) => readFileSync(join(process.cwd(), p), 'utf-8');
for (const [dosya, claim, api] of [
  ['src/components/HarfAgi.tsx', 'claimHarfAgiFor', 'reportHarfAgiRecords'],
  ['src/components/KelimeAvi.tsx', 'claimKelimeAviFor', 'reportKelimeAviRecord'],
] as const) {
  const s = oku(dosya);
  kontrol(`${dosya}: sahiplenme ilk okumadan ÖNCE`, s.indexOf(`useState(() => ${claim}(userId))`) > 0 && s.indexOf(`useState(() => ${claim}(userId))`) < s.indexOf('useState(() => load'));
  kontrol(`${dosya}: effect userId'ye bağlı (user nesnesine DEĞİL)`, /\}, \[userId\]\);/.test(s) && !/\[user\]/.test(s));
  kontrol(`${dosya}: rekor sunucuya yazılıyor`, s.includes(`void ${api}(`));
}
const app = oku('src/App.tsx');
kontrol('App.tsx: iki ekrana userId veriliyor', app.includes('<KelimeAvi userId={user?.id ?? null}') && app.includes('<HarfAgi userId={user?.id ?? null}'));

const mig = readdirSync(join(process.cwd(), 'supabase/migrations')).find((f) => f.endsWith('_harf_agi_kelime_avi_rekor.sql'));
kontrol('migration dosyası var', !!mig);
if (mig) {
  const sql = oku(`supabase/migrations/${mig}`);
  kontrol('SQL: Harf Ağı sırası = (puan, kelime, en uzun) satır karşılaştırması', sql.includes('(excluded.score, excluded.words, excluded.longest) > (s.score, s.words, s.longest)'));
  kontrol('SQL: Kelime Avı sırası = seri ↑, ort. tahmin ↓, süre ↓', /excluded\.streak > s\.streak[\s\S]*excluded\.avg_guesses < s\.avg_guesses[\s\S]*excluded\.seconds < s\.seconds/.test(sql));
  kontrol('SQL: iki tablo da hesap silinince gider (on delete cascade)', (sql.match(/references auth\.users \(id\) on delete cascade/g) ?? []).length === 2);
  kontrol('SQL: istemciye tablo grant YOK, RPC yalnız authenticated', !/grant [^;]*on public\.(harf_agi|kelime_avi)_stats to (anon|authenticated)/.test(sql) && !/to anon;/.test(sql.replace(/revoke[^;]*;/g, '')));
}

console.log(dusen ? `\n✗ ${dusen} kontrol düştü\n` : '\n✓ Rekor hesap bağı doğrulandı\n');
process.exit(dusen ? 1 : 0);
