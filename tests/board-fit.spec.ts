import { test, expect, type Page } from '@playwright/test';
import { acYapayZeka } from './setupNav';
import { tanitimiAtla } from './gameOverFixture';
import { BOARD_MIN_PX, BOTTOM_STRIP_MIN_HEIGHT_PX } from '../src/utils/boardFit';

// Kelimeki — tahtanın YÜKSEKLİK bütçesi kapısı.
//
// 22 Eylül 2026, kullanıcı bildirdi: *"Samsung katlanabilirde tahta yatay
// iPad gibi görünüyordu, raf ve butonlar ekranın altında kalıyordu, oynamak
// imkânsız."* Sebep: tahta yalnızca GENİŞLİKTEN boyutlanıyordu, layout'un
// hiçbir yerinde "ne kadar boyum kaldı" sorusu yoktu.
//
// ⚠ BU TESTİN ÖLÇTÜĞÜ ŞEY BİR SAYI DEĞİL, BİR DAVRANIŞ: "alt şerit (raf +
// butonlar) görünür alanın içinde mi". `boardFit.ts`teki `BOARD_CHROME_PX`
// ölçülmüş bir sabittir ve başlık/raf/buton şeridi değişirse BAYATLAR —
// o bayatlamayı yakalayan tek şey bu test.
//
// ⚠ Neden `smoke.spec.ts`e eklenmedi: orası TEK bir viewport'ta kritik yolu
// koşuyor; burada aynı akış DÖRT viewport'ta tekrarlanıyor ve testin konusu
// tamamen farklı (düzen, kural değil).

// ⚠ DOSYA GENELİNDE DOKUNMATİK PROFİL. Varsayılan proje `Desktop Chrome`,
// yani `(pointer: coarse)` EŞLEŞMEZ — `LandscapeBlock`un kapısının yarısı
// orada hiç açılmaz ve "blok çıkmalı/çıkmamalı" iddialarının tamamı anlamsız
// olurdu (biri yanlış geçerdi, öteki bedavadan). Ölçülen davranış gerçek
// cihazın davranışı: dokunmatik + verilen viewport.
test.use({ hasTouch: true, isMobile: true });

const SEEN_INTRO_KEY = 'kelimeki:seen-intro';

async function oyunaGir(page: Page): Promise<void> {
  await page.addInitScript((key) => {
    try {
      localStorage.setItem(key as string, '1');
    } catch {
      // depolama kapalıysa kapı katmanı gösterir; bu test onu ölçmüyor
    }
  }, SEEN_INTRO_KEY);
  await page.goto('/');
  await acYapayZeka(page);
  await page.getByText('OYUNU BAŞLAT').click();
  const devam = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devam.isVisible().catch(() => false)) {
    await devam.click();
  }
  await tanitimiAtla(page);
  await expect(page.getByRole('button', { name: 'Pas Geç' }).first()).toBeVisible();
}

// "Geniş ama KISA" viewport'lar — hatanın çıktığı sınıfın tamamı. Üçü de
// 975px'lik eski sabit sütundan kısa; ölçülen taşmalar sırasıyla 195 · 143 ·
// 163 px idi.
const GENIS_AMA_KISA = [
  { ad: 'açık katlanabilir, yatay', w: 1104, h: 768 },
  { ad: 'yatay iPad', w: 1180, h: 820 },
  { ad: 'dizüstü 1440×800', w: 1440, h: 800 },
];

for (const c of GENIS_AMA_KISA) {
  test(`${c.ad}: raf ve butonlar ekranın İÇİNDE`, async ({ page }) => {
    await page.setViewportSize({ width: c.w, height: c.h });
    await oyunaGir(page);

    // Alt şeridin en altındaki buton — bunun altı görünür alanı aşarsa
    // oyuncu her hamlede kaydırmak zorunda kalır (bildirilen hata).
    const pasGec = page.getByRole('button', { name: 'Pas Geç' }).first();
    const kutu = await pasGec.boundingBox();
    expect(kutu, 'Pas Geç butonu bulunamadı').not.toBeNull();
    expect(
      Math.round(kutu!.y + kutu!.height),
      `alt şerit ${c.w}×${c.h} görünümünde ekranın altına taşıyor`,
    ).toBeLessThanOrEqual(c.h);

    // Tahta yine de OYNANABİLİR kalmalı — sığdırmak uğruna minicik bir
    // tahta, kırpmadan daha iyi değildir.
    const tahta = await page.locator('[data-board-viewport]').boundingBox();
    expect(tahta!.height, 'tahta oynanamayacak kadar küçüldü').toBeGreaterThanOrEqual(
      BOARD_MIN_PX - 24,
    );

    // ⚠ Bu görünümlerde YER VAR, yani TAM EKRAN blok ÇIKMAMALI. Blok sert
    // (kapatılamaz), o yüzden yanlış tetiklenmesi uygulamayı tamamen
    // kullanılamaz yapardı — eski `#landscape-block`un iPad'de düştüğü tuzak.
    expect(c.h).toBeGreaterThanOrEqual(BOTTOM_STRIP_MIN_HEIGHT_PX);
    await expect(page.getByText('Telefonunuzu dikeye çevirin')).toBeHidden();
  });
}

// Filigran tavanı (23 Eylül 2026) — yükseklik bütçesi tahtayı küçültünce
// punto ekran genişliğinden geldiği için tavanda kalıyordu ve "2"/"X2"
// tahtadan taşıyordu (kullanıcı, iPad'de ana ekrana eklenmiş web uygulaması).
// Ölçülen: ÇİZİLEN punto = hesaplanan `font-size` × uygulanan `scale()`
// ↔ ızgara genişliği.
async function filigranOlculeri(page: Page) {
  return page.evaluate(() => {
    const layer = document.querySelector('[data-watermarks]') as HTMLElement;
    const w = layer.getBoundingClientRect().width;
    // Ölçek `transform` matrisinden (offsetWidth tamsayıya yuvarlanıyor,
    // oranı ~0,1% kaydırıyordu).
    const cizilen = (el: HTMLElement) => {
      const cs = getComputedStyle(el);
      const olcek = cs.transform === 'none' ? 1 : new DOMMatrixReadOnly(cs.transform).a;
      return parseFloat(cs.fontSize) * olcek;
    };
    const x2El = document.querySelector('[data-watermark-x2]') as HTMLElement;
    const r = document.createRange();
    r.selectNodeContents(x2El);
    return {
      w,
      kose: cizilen(layer.firstElementChild as HTMLElement),
      x2: cizilen(x2El),
      x2W: r.getBoundingClientRect().width,
    };
  });
}

for (const c of [...GENIS_AMA_KISA, { ad: 'dikey telefon', w: 393, h: 852 }]) {
  test(`${c.ad}: filigranlar tahtaya göre ölçekli (taşmaz)`, async ({ page }) => {
    await page.setViewportSize({ width: c.w, height: c.h });
    await oyunaGir(page);
    const o = await filigranOlculeri(page);
    // Oran tavanı: web'in en dar ekranındaki oran (102,4/276 ve 76,8/276).
    expect(o.kose / o.w, 'köşe rakamı tahtaya göre fazla büyük').toBeLessThanOrEqual(0.3711);
    expect(o.x2 / o.w, '"X2" tahtaya göre fazla büyük').toBeLessThanOrEqual(0.2791);
    // "X2" 5×5 merkez bölgesinin içinde kalıyor.
    expect(o.x2W, '"X2" merkez bölgesinden taşıyor').toBeLessThan((o.w * 5) / 13);
  });
}

// Taş harfi/puanı tavanı (26 Eylül 2026) — filigranla AYNI hata sınıfı:
// punto ekran genişliğinden (vw), tahta yükseklikten boyutlanıyor. iPad
// Safari'de sekme çubuğu + mağaza bandı sayfayı 1194×630'a indirince hücre
// 18,8 px, harf 24 px'e (hücrenin %128'i) çıkıyordu (kullanıcı ekran
// görüntüsüyle bildirdi). Tavan `index.css` → `.tile-board-letter`.
async function tasOlculeri(page: Page) {
  // Joker OLMAYAN ilk raf taşı (27 Eylül 2026): torbadaki 100 taşın 2'si
  // joker; raftaki ilk taş joker çıkınca tahtaya koymak "Joker Hangi Harf
  // Olsun?" penceresini açıyor ve bu adım ~40 koşuda bir düşüyordu (CI'da
  // iki kez, yerelde 42 koşuda bir; hata bağlamında pencere göründü).
  await page.locator('[data-rack-tile]').filter({ hasNotText: '★' }).first().click();
  await page.locator('[data-board-grid] > *').first().click();
  const harf = page.locator('[data-board-grid] .tile-board-letter').first();
  await expect(harf).toBeVisible();
  return page.evaluate(() => {
    const g = document.querySelector('[data-board-grid]') as HTMLElement;
    const hucre = (g.firstElementChild as HTMLElement).getBoundingClientRect().width;
    const px = (sel: string) =>
      parseFloat(getComputedStyle(g.querySelector(sel) as HTMLElement).fontSize);
    return {
      hucre,
      harf: px('.tile-board-letter'),
      puan: px('.tile-board-pts'),
      x3: px('.board-x3-label'),
    };
  });
}

const TAS_GORUNUMLERI = [
  // Kullanıcının vakası — tavan BURADA bağlamalı.
  { ad: 'iPad Safari yatay, sekmeler + bant', w: 1194, h: 630, harf: null, puan: null, x3: null },
  ...GENIS_AMA_KISA.map((c) => ({ ...c, harf: null, puan: null, x3: null })),
  // Tavanın hiç BAĞLAMAMASI gereken yerler: punto eskisiyle birebir aynı
  // (vw clamp'i — port ikiziyle kilitli, `tile_font_size_test.dart`).
  { ad: 'dikey telefon 320', w: 320, h: 640, harf: 14, puan: 6, x3: 9 },
  { ad: 'dikey telefon 390', w: 390, h: 844, harf: 14.82, puan: 6.24, x3: 10.14 },
  { ad: 'iPad ana ekran uygulaması', w: 1194, h: 834, harf: 24, puan: 10, x3: 16 },
];

for (const c of TAS_GORUNUMLERI) {
  test(`${c.ad}: taş harfi ve X3 hücreye sığıyor`, async ({ page }) => {
    await page.setViewportSize({ width: c.w, height: c.h });
    await oyunaGir(page);
    const o = await tasOlculeri(page);
    // En dar telefondaki oran %76 — hiçbir görünüm ondan büyük olmamalı.
    expect(o.harf / o.hucre, 'taş harfi hücreye göre fazla büyük').toBeLessThanOrEqual(0.78);
    if (c.harf !== null) expect(o.harf).toBeCloseTo(c.harf, 1);
    if (c.puan !== null) expect(o.puan).toBeCloseTo(c.puan, 1);
    // Merkezdeki X3 etiketi — aynı sınıf (en dar telefonda %49, iPad
    // ana ekranında %47; tavansız iPad Safari'de %85'ti).
    expect(o.x3 / o.hucre, 'X3 etiketi hücreye göre fazla büyük').toBeLessThanOrEqual(0.52);
    if (c.x3 !== null) expect(o.x3).toBeCloseTo(c.x3, 1);
  });
}

// iPad Safari yatay — 23 Eylül 2026, kullanıcının ekran görüntüsünden
// ölçüldü: ekran 1180×820 ama adres + sekme çubuğu + mağaza bandı sayfayı
// ~619px'e indiriyor (eşik 632). Blok HER açılışta çıkıyordu. Ekran (screen)
// bir tablet olduğu için artık çıkmamalı — viewport ne kadar kısa olursa olsun.
test('iPad Safari yatay (kısa sayfa): blok ÇIKMAZ', async ({ browser }) => {
  const ctx = await browser.newContext({
    viewport: { width: 1180, height: 619 },
    screen: { width: 820, height: 1180 }, // iOS `screen`i hep dikey verir
    hasTouch: true,
    isMobile: true,
  });
  const page = await ctx.newPage();
  expect(619).toBeLessThan(BOTTOM_STRIP_MIN_HEIGHT_PX); // yükseklik kapısı AÇIK
  await oyunaGir(page);
  await page.waitForTimeout(800); // yokluk iddiası: bloğa çıkma fırsatı ver
  await expect(page.getByText('Telefonunuzu dikeye çevirin')).toBeHidden();
  await ctx.close();
});

// ⚠ Bütçe OYUN EKRANINA ait — 23 Eylül 2026, kullanıcı iPad Safari yatayda
// bildirdi: *"tanıtım bölümü de sorunlu hale gelmiş, eskisi gibi görünmeli"*.
// Karşılama katmanının vitrin tahtasının ALTINDA raf/buton şeridi yok, yani
// bütçenin çıkardığı 308px'in orada karşılığı da yok; Safari'nin çubukları
// sayfayı ~619px'e indirince tahta TABANA (324px) düşüyordu. Filigran puntosu
// ekran GENİŞLİĞİNDEN geldiği için tavanda kalıp taşıyordu ve #609'un
// `scale()` düzeltmesi orayı kurtaramaz: karşılama katmanı derleme zamanında
// statik HTML'e basılıyor, `useLayoutEffect` HİÇ koşmuyor.
//
// Ölçülen: düzeltme öncesi 300px, sonrası 656px (aynı viewport).
test('karşılama katmanı: vitrin tahtası yükseklik bütçesinden ETKİLENMEZ', async ({
  browser,
}) => {
  const ctx = await browser.newContext({
    viewport: { width: 1180, height: 619 },
    screen: { width: 820, height: 1180 },
    hasTouch: true,
    isMobile: true,
  });
  const page = await ctx.newPage();
  expect(619).toBeLessThan(BOTTOM_STRIP_MIN_HEIGHT_PX); // bütçe bağlayıcı OLURDU
  await page.goto('/');

  const tahta = page.locator('[data-board-viewport]').first();
  await tahta.scrollIntoViewIfNeeded();
  const kutu = await tahta.boundingBox();
  // Genişlikten boyutlanan tahta bu viewport'ta doyuyor; bütçe devreye
  // girseydi TABANA inerdi. Aradaki fark ölçüyü kesin yapıyor.
  expect(
    Math.round(kutu!.width),
    'vitrin tahtası yükseklik bütçesine takılmış (eskisi gibi görünmüyor)',
  ).toBeGreaterThan(BOARD_MIN_PX);

  // Filigran statik HTML'de ölçeklenemiyor, o yüzden tek güvence tahtanın
  // kendi genişliği: "X2" merkez bölgesinin içinde kalmalı.
  const x2W = await page.evaluate(() => {
    const el = document.querySelector('[data-watermark-x2]') as HTMLElement;
    const r = document.createRange();
    r.selectNodeContents(el);
    return r.getBoundingClientRect().width;
  });
  expect(x2W, '"X2" merkez bölgesinden taşıyor').toBeLessThan((kutu!.width * 5) / 13);
  await ctx.close();
});

test('dikey telefon: düzen DEĞİŞMEDİ (yükseklik sınırı hiç devreye girmiyor)', async ({
  page,
}) => {
  // Regresyon kapısı: sınırın bağlayıcı olduğu tek yer "geniş ama kısa"
  // viewport. Dar ekranda kısıt hâlâ GENİŞLİK olmalı — 22 Eylül 2026'da
  // ölçülen 369px tahta değişmemeli.
  await page.setViewportSize({ width: 393, height: 852 });
  await oyunaGir(page);
  const tahta = await page.locator('[data-board-viewport]').boundingBox();
  expect(Math.round(tahta!.width)).toBe(369);
  await expect(page.getByText('Telefonunuzu dikeye çevirin')).toBeHidden();
});

// ⚠ Bloğun KENDİSİ — 22 Eylül 2026, kullanıcı kararı: *"Telefonda web'in
// yatay çalışması gerekmiyor. Her durumda sadece dikey konuma getirin demek
// yeterli. Ama boş ekranda, arka planda bozuk görüntü vb olmadan."*
test('telefon YATAY: tam ekran blok çıkar, arkada bozuk düzen GÖRÜNMEZ', async ({ page }) => {
  // ⚠ SIRA GERÇEKÇİ: önce DİKEYDE oyuna gir, sonra çevir. Doğrudan yatayda
  // açmak denendi ve test "OYUNU BAŞLAT"a ulaşamadı — çünkü blok zaten
  // Setup'ın üstünde. Bu bir test zorluğu değil, ürünün doğru davranışı:
  // yatayda hiçbir şey tıklanamaz, tek çıkış çevirmek.
  await page.setViewportSize({ width: 390, height: 844 });
  await oyunaGir(page);
  await expect(page.locator('[data-board-viewport]')).toBeVisible();

  // Kullanıcının bildirdiği viewport (iPhone 12/13/14 Pro yatay; ekran
  // görüntüsü 2532×1170 fiziksel, DPR 3'ten hesaplandı).
  await page.setViewportSize({ width: 844, height: 390 });
  await expect(page.getByText('Telefonunuzu dikeye çevirin')).toBeVisible();

  // ⚠ ASIL İDDİA: blok arkayı GERÇEKTEN kapatıyor. `toBeInViewport`
  // KULLANILMAZ — o geometriye bakar, üstü ÖRTÜLÜ olmasına değil; tahta
  // DOM'da ve ekranda kalmaya devam eder (kaplayıcı, sökücü değil — oyun
  // durumu korunsun, çevirince kaldığın yerden devam et). Kullanıcının
  // şikâyeti "arka planda bozuk görüntü" olduğuna göre ölçülecek şey ÖRTME:
  // tam ekran kaplama + opak zemin.
  const blok = page.locator('[data-landscape-block]');
  expect(await blok.boundingBox()).toEqual({ x: 0, y: 0, width: 844, height: 390 });
  const opak = await blok.evaluate((el) => {
    const m = getComputedStyle(el).backgroundColor.match(/rgba?\(([^)]+)\)/);
    const p = m ? m[1].split(',').map((n) => parseFloat(n)) : [];
    return p.length < 4 || p[3] === 1; // alfa yoksa ya da 1 ise opak
  });
  expect(opak, 'blok saydam — arkadaki bozuk düzen görünür').toBe(true);

  // ⚠ KAPATILAMAZ: kapanabilseydi geriye yine bozuk düzen kalırdı.
  await expect(blok.getByRole('button')).toHaveCount(0);

  // Dikeye dönünce blok kalkar ve oyun kaldığı yerden görünür.
  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.getByText('Telefonunuzu dikeye çevirin')).toBeHidden();
  await expect(page.locator('[data-board-viewport]')).toBeVisible();
});

test('YAZARKEN blok çıkmaz — ekran klavyesi viewport\'u kısaltsa bile', async ({ page }) => {
  // Kullanıcı bildirdi (22 Eylül 2026): *"Ama iPad'da klavye varsa, yatay
  // olmadan mesaj yazılamıyor. Bu durumu da düşün."*
  //
  // iPad'in KENDİSİ eşiğin üstünde (yatayda 820px boy > 632), yani hiçbir
  // koşulda bloklanmıyor. Ama aynı kök sebep DİKEY telefonda gerçek bir
  // arıza: Android Chrome ekran klavyesi açılınca layout viewport'unu
  // küçültüyor (844 → ~450). Kapı yalnızca yüksekliğe baksaydı ekran TAM
  // MESAJ YAZARKEN "çevirin" derdi.
  await page.addInitScript((key) => {
    try {
      localStorage.setItem(key as string, '1');
    } catch {
      // depolama kapalıysa kapı katmanı gösterir; bu test onu ölçmüyor
    }
  }, SEEN_INTRO_KEY);
  // ⚠ `screen` SABİTLENİR. Playwright `setViewportSize`ta `window.screen`i
  // de viewport'a eşitliyor (`test.use({ screen })` bunu ENGELLEMİYOR —
  // 24 Kasım 2026'da ölçüldü: screen=[390,450]). Klavyeyi taklit etmek için
  // viewport 390×450'ye inince `LandscapeBlock.telefon()`un oran koşulu
  // (#966, `PHONE_MIN_ASPECT` 1,6) 450/390 = 1,15 ile "telefon değil" der ve
  // blok HİÇ çıkmaz: `toBeHidden` bedavadan geçer, `toBeVisible` düşer
  // (20 Kasım 2026'dan beri CI'da kırmızıydı). Gerçek telefonda klavye
  // `screen`i değiştirmez, yalnızca layout viewport'unu kısaltır.
  await page.addInitScript(() => {
    Object.defineProperty(window.screen, 'width', { get: () => 390 });
    Object.defineProperty(window.screen, 'height', { get: () => 844 });
  });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');

  // ⚠ Metin alanı TESTİN KENDİSİ tarafından ekleniyor ve bu bilinçli: asıl
  // hedef yüzey Canlı oyun sohbeti, o da iki gerçek oturum gerektirdiği için
  // otomatik testte açılamıyor (bkz. TESTING.md); Setup'ın kendi input'ları
  // ise akış durumuna bağlı (misafirde ilk ekranda görünmüyorlar), yani
  // testi ilgisiz bir yüzeyin düzenine bağlardı. Ölçülen kural zaten
  // yüzeyden bağımsız: ODAKTAKİ bir metin alanı bloğu bastırır.
  const alan = page.locator('[data-test-input]');
  await page.evaluate(() => {
    const el = document.createElement('input');
    el.type = 'text';
    el.setAttribute('data-test-input', '');
    el.style.cssText = 'position:fixed;top:0;left:0;z-index:2147483647';
    document.body.appendChild(el);
    el.focus();
  });
  await expect(alan).toBeFocused();

  // Klavyenin açılması = layout viewport'unun kısalması.
  await page.setViewportSize({ width: 390, height: 450 });

  // ⚠ BEKLEMEDEN ÖLÇME — YOKLUK iddiaları yarışa açıktır. `toBeHidden()`
  // ilk denemede geçer, çünkü blok medya sorgusu olayından SONRAKİ React
  // turunda gelir; kapı kaldırılsa bile test yeşil kalırdı (bu tam olarak
  // yaşandı, 22 Eylül 2026). Bekleme, bileşendeki 500 ms'lik
  // `focusout` gecikmesinden de uzun.
  await page.waitForTimeout(800);
  await expect(page.getByText('Telefonunuzu dikeye çevirin')).toBeHidden();

  // Odak gidince klavye kapanır ve blok geri gelir — bileşendeki 500 ms'lik
  // gecikmeyi `toBeVisible`ın kendi beklemesi karşılıyor.
  await alan.blur();
  await expect(page.getByText('Telefonunuzu dikeye çevirin')).toBeVisible();
});
