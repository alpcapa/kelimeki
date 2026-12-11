/**
 * Kapı: eski derlemeden kalan sayfanın silinmiş JS parçası hatasında TEK
 * yeniden yükleme (`utils/chunkReload.ts`).
 *
 * 10 Aralık 2026: canlı derleme değişince eski bir sayfa `App-DejT__Az.js`
 * ister, dosya silinmiştir, sunucu ana sayfayı (`text/html`) döner →
 * "Bir şeyler ters gitti" ekranı. Düzeltme sayfayı kendiliğinden bir kez
 * yeniden yükler; sonsuz döngüyü yeniden yüklemeler ARASINDA yaşayan kayıt
 * (`localStorage` + derleme kimliği) keser (`swUpdate.ts`'in dersi).
 *
 * ⚠ Duman testiyle sınanamaz: tetiklemek için çalışırken değişen bir
 * dağıtım gerekiyor. Kural saf fonksiyon + kaynak taramasıyla kilitleniyor.
 */
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import {
  isStaleChunkError,
  reloadForStaleChunk,
  shouldReloadForStaleChunk,
} from '../src/utils/chunkReload';

let dusen = 0;
const kontrol = (ad: string, kosul: boolean): void => {
  console.log(`  ${kosul ? '✓' : '✗'} ${ad}`);
  if (!kosul) dusen++;
};

console.log('\nEski derleme — silinmiş JS parçası\n');

// ── Hangi hata bu sınıfa girer ────────────────────────────────────────────
kontrol(
  'Chrome MIME mesajı (canlıdan alınan GERÇEK kayıt) eşleşir',
  isStaleChunkError(
    "'text/html' is not a valid JavaScript MIME type for module script 'https://kelimeki.com/assets/App-DejT__Az.js'.",
  ),
);
kontrol('Chrome "Failed to fetch dynamically imported module" eşleşir',
  isStaleChunkError('Failed to fetch dynamically imported module: https://kelimeki.com/assets/App-x.js'));
kontrol('Firefox "error loading dynamically imported module" eşleşir',
  isStaleChunkError('error loading dynamically imported module: https://kelimeki.com/assets/App-x.js'));
kontrol('Safari "Importing a module script failed." eşleşir',
  isStaleChunkError('Importing a module script failed.'));
kontrol('büyük/küçük harf fark etmez', isStaleChunkError('FAILED TO FETCH DYNAMICALLY IMPORTED MODULE'));
kontrol('alakasız hata eşleşMEZ (gerçek çökme sessizce yutulmamalı)',
  !isStaleChunkError("Cannot read properties of undefined (reading 'players')"));
kontrol('Dart tarzı hata eşleşMEZ', !isStaleChunkError('Invalid argument(s): 0'));
kontrol('boş/undefined eşleşMEZ', !isStaleChunkError('') && !isStaleChunkError(undefined) && !isStaleChunkError(null));

// ── Döngü kapısı ──────────────────────────────────────────────────────────
console.log('\nDöngü kapısı\n');
kontrol('kayıt YOK → yeniden yüklenir (ilk deneme engellenmemeli)', shouldReloadForStaleChunk(null, 'a1b2c3d'));
kontrol('kayıttaki derleme FARKLI → yeniden yüklenir (yeni dağıtım çıkmış)',
  shouldReloadForStaleChunk({ build: 'eski111', at: 1 }, 'yeni222'));
kontrol('kayıttaki derleme AYNI → YÜKLENMEZ (döngü burada kırılır)',
  !shouldReloadForStaleChunk({ build: 'a1b2c3d', at: 1 }, 'a1b2c3d'));
kontrol('karar ZAMANA bakmaz — eski kayıt da döngüyü keser',
  !shouldReloadForStaleChunk({ build: 'a1b2c3d', at: 0 }, 'a1b2c3d'));

// ── Uçtan uca: sahte `localStorage` ile ardışık çağrılar ───────────────────
console.log('\nArdışık çağrılar (sahte depo)\n');
const depo = new Map<string, string>();
(globalThis as unknown as { localStorage: Storage }).localStorage = {
  getItem: (k: string) => depo.get(k) ?? null,
  setItem: (k: string, v: string) => void depo.set(k, v),
  removeItem: (k: string) => void depo.delete(k),
  clear: () => depo.clear(),
  key: () => null,
  length: 0,
} as Storage;

let yuklemeSayisi = 0;
const yukle = (): void => void yuklemeSayisi++;
kontrol('1. çağrı → yeniden yükler (true)', reloadForStaleChunk('b1', yukle, 1) === true && yuklemeSayisi === 1);
kontrol('AYNI derlemede 2. çağrı → bastırılır (false), reload YOK',
  reloadForStaleChunk('b1', yukle, 2) === false && yuklemeSayisi === 1);
kontrol('YENİ derlemede çağrı → yine yükler (true)',
  reloadForStaleChunk('b2', yukle, 3) === true && yuklemeSayisi === 2);

// Depo yazılamıyorsa döngü korumasız reload YAPILMAZ.
(globalThis as unknown as { localStorage: Storage }).localStorage = {
  getItem: () => null,
  setItem: () => {
    throw new Error('QuotaExceededError');
  },
} as unknown as Storage;
kontrol('depo YAZILAMIYORSA yeniden yüklemez (korumasız reload = sonsuz döngü)',
  reloadForStaleChunk('b9', yukle, 4) === false && yuklemeSayisi === 2);

// ── Kaynak taraması: çağrı yerleri ────────────────────────────────────────
// Saf fonksiyon doğru olsa bile çağrılmazsa hiçbir şey korumaz (bu proje bu
// hatayı daha önce yaşadı: kural yazıldı, çağrı yeri unutuldu).
console.log('\nÇağrı yerleri\n');
const oku = (y: string): string => readFileSync(join(process.cwd(), y), 'utf8');
const sinir = oku('src/components/ErrorBoundary.tsx');
const boot = oku('src/boot.tsx');
kontrol('ErrorBoundary `isStaleChunkError` + `reloadForStaleChunk` çağırıyor',
  sinir.includes('isStaleChunkError(') && sinir.includes('reloadForStaleChunk('));
// ⚠ Yeniden yükleme RAPORDAN ÖNCE gelmeli: aksi halde kendiliğinden iyileşen
// durum telemetriye gürültü yazar.
kontrol('ErrorBoundary: yeniden yükleme `reportClientError`tan ÖNCE',
  sinir.indexOf('reloadForStaleChunk(') < sinir.indexOf("reportClientError(error, 'boundary')"));
kontrol('boot.tsx `vite:preloadError` dinliyor ve `reloadForStaleChunk` çağırıyor',
  boot.includes("'vite:preloadError'") && boot.includes('reloadForStaleChunk('));

console.log(dusen === 0 ? '\nTamam.\n' : `\n${dusen} kontrol DÜŞTÜ.\n`);
process.exit(dusen === 0 ? 0 : 1);
