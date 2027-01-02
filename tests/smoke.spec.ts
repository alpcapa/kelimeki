import { test, expect, type Locator, type Page } from '@playwright/test';
import { acArkadas, acYapayZeka } from './setupNav';
import { readFileSync } from 'node:fs';
import { tanitimiAtla } from './gameOverFixture';
import { passwordResetRedirect } from '../src/utils/passwordHost';
import { preloadWordSet } from '../src/data/wordSetLoader';
import { isAdjacent, solveBoard, type BoardSize } from '../src/utils/harfAgi';

// Kelimeki — kritik yol duman testleri. Amaç kapsamlı bir test paketi değil,
// "uygulama açılıyor, bir oyun başlatılabiliyor, YZ hamle yapabiliyor"
// düzeyinde bir güven: launch öncesi/deploy sonrası hızlı bir sağlık kontrolü.

// 18 Ağustos 2026 — karşılama katmanı eklendikten sonra `/` artık TEMİZ bir
// tarayıcıda uygulamayı DEĞİL katmanı gösteriyor (bkz. scripts/landing-plugin.js
// içindeki kapı script'i). Uygulamayı test eden aşağıdaki senaryolar bu yüzden
// kendilerini "dönen kullanıcı" olarak işaretliyor — kapının okuduğu anahtarın
// AYNISI (`src/utils/onboarding.ts` → SEEN_INTRO_KEY).
const SEEN_INTRO_KEY = 'kelimeki:seen-intro';

async function donenKullanici(page: Page): Promise<void> {
  await page.addInitScript((key) => {
    try {
      localStorage.setItem(key as string, '1');
    } catch {
      // depolama kapalıysa kapı zaten katmanı gösterir; test o durumu ölçmüyor
    }
  }, SEEN_INTRO_KEY);
}

// Daha önce oynamış (tanıtımı görmüş) kullanıcı — tanıtım açılmaz. Zorluk
// varsayılanı GİRİŞLİDE Normal; MİSAFİRDE her zaman Kolay (1 Ekim 2026,
// ROADMAP #41; `defaultAiLevel`). Bu dosyadaki testler misafir koştuğundan
// Normal'i ölçen testler onu AÇIKÇA seçiyor. Anahtar `onboarding.ts` →
// TUTORIAL_SEEN_KEY.
async function oynamisKullanici(page: Page): Promise<void> {
  await page.addInitScript(() => {
    try {
      localStorage.setItem('kelimeki:tutorial-seen', '1');
    } catch {
      // depolama kapalıysa kapı "yeni" der; test o durumu ölçmüyor
    }
  });
}

test('Setup ekranı açılır, 2 kişilik oyun başlar, YZ hamle yapar', async ({ page }) => {
  // Pas geçme onayı artık native window.confirm() DEĞİL, uygulama içi bir
  // modal (`aria-label="Pas geçme onayı"`, App.tsx `showPassConfirm`) — bu
  // dinleyici yalnızca beklenmedik bir native dialog testi kilitlemesin diye
  // güvenlik ağı olarak duruyor.
  page.on('dialog', (dialog) => dialog.accept());

  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);
  await expect(page).toHaveTitle(/Kelimeki/);

  await page.getByText('OYUNU BAŞLAT').click();

  // Misafir girişi onay modalı — her zaman çıkmayabilir. Butonun metni
  // 18 Ağustos 2026'da "Devam"dan "Oyna"ya çevrildi (kullanıcı: "Devam"
  // üyeliğe götürecekmiş gibi okunuyordu); oyun ekranındaki OYNA da aynı
  // erişilebilir adı taşıdığından locator modalın kendi `aria-label`ıyla
  // DARALTILMAK ZORUNDA — aksi halde ikisi bir arada olmasa bile niyet
  // belirsiz kalır ve ileride biri strict-mode ihlaline dönüşür.
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) {
    await devamButton.click();
  }

  // İlk ziyarette otomatik açılan "Hızlı Başlangıç" modalı. Sayfada
  // aria-label="Kapat" başka bir yerde de olabilir (telefonda AppStoreStrip),
  // o yüzden yalnızca bu modal gerçekten açıksa ve onun içindeki kapat
  // butonunu (son eklenen portal — .last()) hedefleyerek kapatıyoruz.
  await tanitimiAtla(page);

  // `exact: true` ŞART: Playwright'ın `name` eşleşmesi varsayılan olarak
  // büyük/küçük harf duyarsız ALT DİZE arıyor, ve 14 Ağustos 2026'dan beri
  // tahtanın alt şeridinde "Nasıl Oynanır?" var — "oyna" onun da içinde
  // geçtiğinden locator iki öğeye çözülüp strict mode ihlali veriyordu.
  // Görünen metin `uppercase` CSS'iyle büyük harf; erişilebilir ad ise DOM
  // metni, yani "Oyna". `exact: true` aynı zamanda büyük/küçük harfe DUYARLI
  // olduğundan tam metin yazılmak zorunda.
  const oynaButton = page.getByRole('button', { name: 'Oyna', exact: true });
  await expect(oynaButton).toBeVisible();

  // Onay modalı açılınca sayfada AYNI isimde ikinci bir "Pas Geç" butonu
  // (modalın kendi onay butonu) oluşuyor — bu yüzden oyun ekranındaki buton
  // `main` landmark'ıyla, modaldeki ise kendi aria-label'ıyla hedefleniyor.
  const pasGecButton = page.getByRole('main').getByRole('button', { name: 'Pas Geç' });
  await expect(pasGecButton).toBeEnabled();
  await pasGecButton.click();
  await page.getByLabel('Pas geçme onayı').getByRole('button', { name: 'Pas Geç' }).click();

  // Sıra YZ'ye geçince kontroller devre dışı kalır (App.tsx `canAct`).
  await expect(pasGecButton).toBeDisabled();

  // YZ hamlesini tamamlayıp sırayı geri verince kontroller tekrar aktif olur.
  await expect(pasGecButton).toBeEnabled({ timeout: 20_000 });

  // Bu noktaya ulaşmak, reducer/YZ/skor/bölge hesaplama zincirinin ucuna
  // kadar hatasız çalıştığı anlamına gelir — ErrorBoundary devreye girmedi.
  await expect(page.getByText('Bir şeyler ters gitti')).toHaveCount(0);
});

// ROADMAP #23 Faz 3 (6 Eylül 2026) — ZORLUK seçici. İlk testin kopyası +
// "Kolay" seçimi; ayrıca seviyenin gerçekten state'e YAZILDIĞI localStorage
// kaydından okunuyor (`gameStorage` → `kelimeki:game-state`, payload.state).
// ⚠ Kayıt `turnCount >= 2`'den önce YAZILMAZ (App.tsx, 31 Ağustos 2026
// "hayalet devam eden oyun" kuralı) — okuma bu yüzden YZ hamlesinden SONRA.
// Normal'de anahtar HİÇ yazılmaz (Faz 2 sözleşmesi) — negatif eş aşağıda.
const GAME_STATE_KEY = 'kelimeki:game-state';
async function kayitliSeviye(page: Page): Promise<string | undefined> {
  return page.evaluate((key) => {
    const raw = localStorage.getItem(key as string);
    if (!raw) return 'KAYIT YOK';
    const parsed = JSON.parse(raw) as { state?: { aiLevel?: string } };
    return parsed.state?.aiLevel;
  }, GAME_STATE_KEY);
}

// Setup ANA SAYFASI (12 Aralık 2026): yalnızca dört kart; her kart kendi ekranını
// açar, logonun altındaki "← Geri" ana sayfaya döndürür. Misafirin "Arkadaşınla
// Canlı" kartı ekran DEĞİŞTİRMEDEN giriş penceresini açar ve "Şimdi değil"
// ana sayfada bırakır (eskiden "Yapay Zekayla devam et" Yapay Zeka sekmesine atıyordu).
test('Ana sayfa: dört kart · Yapay Zeka ekranı ve ← Geri · misafirin Arkadaş penceresi', async ({
  page,
}) => {
  await donenKullanici(page);
  await oynamisKullanici(page);
  await page.goto('/');

  const yz = page.locator('[data-setup-mod-karti="yapay-zeka"]');
  const arkadas = page.locator('[data-setup-mod-karti="arkadas"]');
  await expect(yz).toBeVisible();
  await expect(arkadas).toBeVisible();
  await expect(page.locator('[data-hamle-avi-buton]')).toBeVisible();
  await expect(page.locator('[data-kelime-avi-buton]')).toBeVisible();
  await expect(page.locator('[data-harf-agi-buton]')).toBeVisible();
  // Form ana sayfada YOK; alt ekranda.
  await expect(page.getByText('OYUNU BAŞLAT')).toHaveCount(0);
  await expect(page.locator('[data-setup-geri]')).toHaveCount(0);

  await yz.click();
  await expect(page.getByRole('heading', { name: 'Yapay Zekaya Karşı' })).toBeVisible();
  await expect(page.getByText('OYUNU BAŞLAT')).toBeVisible();
  await expect(yz).toHaveCount(0);
  await page.locator('[data-setup-geri]').click();
  await expect(yz).toBeVisible();
  await expect(page.getByText('OYUNU BAŞLAT')).toHaveCount(0);

  // Misafir + Arkadaş: giriş penceresi ana sayfanın ÜSTÜNDE.
  await arkadas.click();
  const pencere = page.getByRole('dialog', { name: 'Arkadaşınla oynamak için giriş yap' });
  await expect(pencere).toBeVisible();
  await pencere.getByRole('button', { name: 'Şimdi değil' }).click();
  await expect(pencere).toHaveCount(0);
  await expect(yz).toBeVisible();
});

test('Zorluk: Kolay seçilip 2 kişilik oyun başlar, YZ hamle yapar, seviye kayda yazılır', async ({
  page,
}) => {
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await oynamisKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);

  // Seçici bir radyogrup; misafirde varsayılan HER ZAMAN Kolay (1 Ekim 2026,
  // oynamış olsa bile); Zor Faz 5'le (7 Eylül 2026) listeye girdi — üç
  // seviye de görünmeli.
  const zorluk = page.getByRole('radiogroup', { name: 'Zorluk' });
  await expect(zorluk.getByRole('radio', { name: 'Kolay' })).toHaveAttribute('aria-checked', 'true');
  await expect(zorluk.getByRole('radio', { name: 'Zor' })).toHaveCount(1);
  await zorluk.getByRole('radio', { name: 'Normal' }).click();
  // Seçili seviyenin açıklaması + puanı (birincilik ve ikincilik; misafir
  // olduğundan "(Puan takibi üyelik gerektirir)" eki). Tam metinler portun
  // ai_level_parity_test'iyle aynı — iki taraf ayrışırsa biri burada, öteki
  // orada düşer.
  await expect(page.getByText('Ortalama bir oyuncuyum diyorsanız burası size göre. Bu seviyede birincilik 2 k-lig puanı kazandırır, ikincilik puan kazandırmaz. (Puan takibi üyelik gerektirir)')).toBeVisible();
  await zorluk.getByRole('radio', { name: 'Kolay' }).click();
  await expect(zorluk.getByRole('radio', { name: 'Kolay' })).toHaveAttribute('aria-checked', 'true');
  await expect(page.getByText('Karşımda o kadar zor bir rakip istemiyorum diyorsanız doğru yerdesiniz. Bu seviyede birincilik 1 k-lig puanı kazandırır, ikincilik puan kazandırmaz. (Puan takibi üyelik gerektirir)')).toBeVisible();

  await page.getByText('OYUNU BAŞLAT').click();
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) {
    await devamButton.click();
  }
  await tanitimiAtla(page);

  const pasGecButton = page.getByRole('main').getByRole('button', { name: 'Pas Geç' });
  await expect(pasGecButton).toBeEnabled();
  await pasGecButton.click();
  await page.getByLabel('Pas geçme onayı').getByRole('button', { name: 'Pas Geç' }).click();
  await expect(pasGecButton).toBeDisabled();
  // Kolay'da YZ `pickTopMove` ile en iyi 4'ten rastgele seçer — motor zinciri
  // burada da ucuna kadar koşmalı.
  await expect(pasGecButton).toBeEnabled({ timeout: 20_000 });
  await expect(page.getByText('Bir şeyler ters gitti')).toHaveCount(0);

  // turnCount artık 2 → kayıt yazıldı; seviye state'e girmiş olmalı.
  await expect.poll(() => kayitliSeviye(page)).toBe('kolay');
});

// ROADMAP #23 Faz 5 (7 Eylül 2026) — Zor = GENİŞ arama (paralel diziş + çok
// çapalı kelime, `AI_LEVEL_SEARCH.zor`). Motor golden/parite kapılarıyla
// kanıtlı; bu test yalnızca tarayıcıda uçtan uca koştuğunu (Zor seçilir, YZ
// geniş aramayla hamle yapar, seviye kayda 'zor' yazılır) ve düşünme
// süresinin insan ölçeğinde kaldığını (20 sn tavanı) gösterir.
test('Zorluk: Zor seçilip oyun başlar, YZ geniş aramayla hamle yapar, seviye kayda yazılır', async ({
  page,
}) => {
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);

  const zorluk = page.getByRole('radiogroup', { name: 'Zorluk' });
  await zorluk.getByRole('radio', { name: 'Zor' }).click();
  await expect(zorluk.getByRole('radio', { name: 'Zor' })).toHaveAttribute('aria-checked', 'true');
  await expect(page.getByText('İyi oyuncuyum, genelde kazanırım diyorsanız bunu denemelisiniz. Bu seviyede birincilik 4 k-lig puanı kazandırıyor, ikincilik puan kazandırmaz. (Puan takibi üyelik gerektirir) Bol şans!')).toBeVisible();

  await page.getByText('OYUNU BAŞLAT').click();
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) {
    await devamButton.click();
  }
  await tanitimiAtla(page);

  const pasGecButton = page.getByRole('main').getByRole('button', { name: 'Pas Geç' });
  await expect(pasGecButton).toBeEnabled();
  await pasGecButton.click();
  await page.getByLabel('Pas geçme onayı').getByRole('button', { name: 'Pas Geç' }).click();
  await expect(pasGecButton).toBeDisabled();
  await expect(pasGecButton).toBeEnabled({ timeout: 20_000 });
  await expect(page.getByText('Bir şeyler ters gitti')).toHaveCount(0);

  await expect.poll(() => kayitliSeviye(page)).toBe('zor');
});

test('İlk oyun: misafire giriş penceresi ÇIKMAZ, zorluk Kolay açılır (#41)', async ({ page }) => {
  // 27 Eylül 2026, ROADMAP #41 kararları 4 ve 7. Hiç oynamamış misafir:
  // varsayılan Kolay, OYUNU BAŞLAT doğrudan tanıtımı açar — arada
  // "Giriş uyarısı" penceresi YOK.
  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);
  const zorluk = page.getByRole('radiogroup', { name: 'Zorluk' });
  await expect(zorluk.getByRole('radio', { name: 'Kolay' })).toHaveAttribute('aria-checked', 'true');
  await page.getByText('OYUNU BAŞLAT').click();
  await expect(page.getByRole('main').getByRole('button', { name: 'Oyna', exact: true })).toBeVisible();
  await expect(page.getByLabel('Giriş uyarısı')).toHaveCount(0);
});

test('Girişsiz Arkadaşınla Canlı: pencere ana sayfanın üstünde, "Şimdi değil" ana sayfada bırakır (#41)', async ({ page }) => {
  // 27 Eylül 2026, ROADMAP #41 karar 9; 12 Aralık 2026'da değişti: pencere artık
  // ana sayfada açılıyor ve kapatınca Yapay Zeka'ya ATMIYOR, ana sayfada bırakıyor.
  await donenKullanici(page);
  await page.goto('/');
  await acArkadas(page);
  const pencere = page.getByRole('dialog', { name: 'Arkadaşınla oynamak için giriş yap' });
  await expect(pencere).toBeVisible();
  await expect(pencere.getByRole('button', { name: 'Üye Ol' })).toBeVisible();
  await expect(pencere.getByRole('button', { name: 'Giriş Yap' })).toBeVisible();
  await pencere.getByRole('button', { name: 'Şimdi değil' }).click();
  await expect(pencere).toHaveCount(0);
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
});

test('Zorluk: Normal kayda aiLevel YAZMAZ — eski kayıt sözleşmesi', async ({ page }) => {
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await oynamisKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);
  // Misafirde varsayılan Kolay (1 Ekim 2026) — Normal açıkça seçiliyor.
  await page
    .getByRole('radiogroup', { name: 'Zorluk' })
    .getByRole('radio', { name: 'Normal' })
    .click();
  await page.getByText('OYUNU BAŞLAT').click();
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) {
    await devamButton.click();
  }
  await tanitimiAtla(page);
  const pasGecButton = page.getByRole('main').getByRole('button', { name: 'Pas Geç' });
  await expect(pasGecButton).toBeEnabled();
  await pasGecButton.click();
  await page.getByLabel('Pas geçme onayı').getByRole('button', { name: 'Pas Geç' }).click();
  await expect(pasGecButton).toBeEnabled({ timeout: 20_000 });
  // `undefined` = kayıt var, anahtar yok; 'KAYIT YOK' = kayıt hiç yazılmamış (o da hata).
  await expect.poll(() => kayitliSeviye(page)).toBeUndefined();
});

test('Bilinmeyen bir path da uygulamayı normal açar (SPA fallback)', async ({ page }) => {
  await page.goto('/bu-path-hic-yok');
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
});

// 14 Ağustos 2026 — kullanıcı cihazda (ana ekrana eklenmiş PWA, iPad)
// tahtanın altındaki kırmızı "Çevrimdışı" uyarısını göremediğini İKİ KEZ
// bildirdi. Kök sebep rozette değil `useOnlineStatus`'taydı: yalnızca
// `online`/`offline` OLAYLARINI dinliyordu, ve uçak modunu açmak için
// Kontrol Merkezi'ne çıkıldığında sayfa askıya alındığından olay JS'e hiç
// ulaşmıyor, durum sonsuza dek bayat `true` kalıyordu. Bu test tam o
// senaryoyu üretir: navigator.onLine'ı OLAY ATEŞLEMEDEN false yapar, sonra
// kullanıcının uygulamaya dönüşünü (visibilitychange) taklit eder.
test('Öne dönüşte bağlantı durumu yeniden okunur (kaçırılan offline olayı)', async ({
  page,
}) => {
  page.on('dialog', (dialog) => dialog.accept());

  await page.addInitScript(() => {
    (window as unknown as { __online: boolean }).__online = true;
    Object.defineProperty(Navigator.prototype, 'onLine', {
      get: () => (window as unknown as { __online: boolean }).__online,
      configurable: true,
    });
  });

  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);
  await page.getByText('OYUNU BAŞLAT').click();
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) await devamButton.click();
  await tanitimiAtla(page);
  await expect(page.getByRole('button', { name: 'Oyna', exact: true })).toBeVisible();

  const offlineLabel = page.getByText('Çevrimdışı', { exact: true });
  await expect(offlineLabel).toHaveCount(0);

  // Bağlantı gitti ama olay KAÇIRILDI (sayfa askıdaydı).
  await page.evaluate(() => {
    (window as unknown as { __online: boolean }).__online = false;
  });
  await expect(offlineLabel).toHaveCount(0);

  // Kullanıcı uygulamaya döner → durum yeniden okunmalı.
  await page.evaluate(() => document.dispatchEvent(new Event('visibilitychange')));
  await expect(offlineLabel).toBeVisible();
});

// Ağ DEĞİŞİMİ (WiFi ↔ hücresel) yanlış alarm üretmemeli — 21 Ağustos 2026.
//
// O geçişte hiçbir arayüzün ayakta olmadığı birkaç yüz milisaniyelik bir
// pencere var ve `navigator.onLine` orada gerçekten `false` oluyor: yalan
// değil, ama ANLIK. Debounce olmadan ekran "Çevrimdışı"ya atlayıp geri
// dönüyordu; kullanıcı internetinin çalıştığını bildiğinden bu yanlış alarm
// olarak okunur (kullanıcının kendi itirazı: "başka yerlere girince bunun
// doğru olmadığını görecekler"). Asimetri bilinçli: `false` doğrulanır,
// `true` ANINDA uygulanır.
test('Kısa bağlantı kesintisi (ağ değişimi) çevrimdışı uyarısı ÜRETMEZ', async ({ page }) => {
  page.on('dialog', (dialog) => dialog.accept());

  await page.addInitScript(() => {
    (window as unknown as { __online: boolean }).__online = true;
    Object.defineProperty(Navigator.prototype, 'onLine', {
      get: () => (window as unknown as { __online: boolean }).__online,
      configurable: true,
    });
  });

  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);
  await page.getByText('OYUNU BAŞLAT').click();
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) await devamButton.click();
  await tanitimiAtla(page);
  await expect(page.getByRole('button', { name: 'Oyna', exact: true })).toBeVisible();

  const offlineLabel = page.getByText('Çevrimdışı', { exact: true });
  await expect(offlineLabel).toHaveCount(0);

  // Ağ geçişi: bağlantı kısa süre gider (olay da ateşlenir) ve hemen döner.
  await page.evaluate(() => {
    (window as unknown as { __online: boolean }).__online = false;
    window.dispatchEvent(new Event('offline'));
  });
  await page.waitForTimeout(800); // doğrulama penceresinin (1500ms) İÇİ
  await expect(offlineLabel).toHaveCount(0);

  await page.evaluate(() => {
    (window as unknown as { __online: boolean }).__online = true;
    window.dispatchEvent(new Event('online'));
  });
  // Pencere dolduğunda `navigator.onLine` yine true; uyarı HİÇ çıkmamalı.
  await page.waitForTimeout(1200);
  await expect(offlineLabel).toHaveCount(0);

  // Ama GERÇEK bir kesinti hâlâ bildirilmeli — debounce, susturma değil.
  await page.evaluate(() => {
    (window as unknown as { __online: boolean }).__online = false;
    window.dispatchEvent(new Event('offline'));
  });
  await expect(offlineLabel).toBeVisible();
});

// ─────────────────────────────────────────────────────────────────────────────
// Karşılama katmanı (18 Ağustos 2026) — Bölüm 2'nin ASIL işi bu regresyon
// paketi: katmanın kendisi bir yer tutucu, ama önüne geçtiği yollar (dolaşımda
// olan `/game/:id` ve `/davet/:token` linkleri, kurulu PWA, yarım kalmış yerel
// oyunu olan kullanıcı) kırılırsa bunu HİÇBİR mevcut test yakalamıyordu.
// Kapı script'i: scripts/landing-plugin.js.
// ─────────────────────────────────────────────────────────────────────────────

test('Temiz localStorage ile / → karşılama katmanı görünür, uygulama yüklenmez', async ({
  page,
}) => {
  await page.goto('/');

  await expect(page.locator('#karsilama')).toBeVisible();
  await expect(page.locator('#karsilama-giris')).toBeVisible();
  // Şeritte OYNA YOK — sayfanın tepesindeki büyük "HEMEN OYNA" dururken
  // başlıkta ikinci bir kopya gereksizdi (18 Ağustos 2026, kullanıcı isteği).
  await expect(page.locator('#karsilama-oyna')).toHaveCount(0);

  // `#root` hem gizli hem BOŞ olmalı: gizli olması kapının CSS'ini, boş
  // olması React ağacının hiç mount edilmediğini (yani uygulama paketinin
  // indirilmediğini) kanıtlıyor — ikisi ayrı iddia.
  await expect(page.locator('#root')).toBeHidden();
  expect(await page.locator('#root').innerHTML()).toBe('');
  await expect(page.getByText('OYUNU BAŞLAT')).toHaveCount(0);
});

test('OYNA → Setup açılır, seen-intro yazılır, sayfa YENİDEN YÜKLENMEZ', async ({ page }) => {
  await page.goto('/');

  // Sayfa yeniden yüklenirse bu değişken kaybolur — geçişin `location.href`
  // ile değil dinamik import ile yapıldığının kanıtı.
  await page.evaluate(() => {
    (window as unknown as { __gecisSondasi?: boolean }).__gecisSondasi = true;
  });

  await page.locator('[data-kelimeki-oyna]').first().click();

  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
  await expect(page.locator('#karsilama')).toHaveCount(0);
  expect(await page.evaluate((k) => localStorage.getItem(k as string), SEEN_INTRO_KEY)).toBe('1');
  expect(
    await page.evaluate(() => (window as unknown as { __gecisSondasi?: boolean }).__gecisSondasi),
  ).toBe(true);
});

test('GİRİŞ → giriş penceresi açılır, URL\'de ?giris=1 KALMAZ', async ({ page }) => {
  await page.goto('/');
  await page.locator('#karsilama-giris').click();

  const dialog = page.getByRole('dialog');
  await expect(dialog).toBeVisible();
  await expect(dialog.getByRole('heading', { name: 'Giriş', exact: true })).toBeVisible();

  // App.tsx parametreyi `history.replaceState` ile temizliyor (`?contact=1`
  // ile aynı kalıp) — yenilemede pencere tekrar açılmasın diye.
  await expect.poll(() => new URL(page.url()).search).toBe('');
});

test('İkinci ziyaret (aynı localStorage) → katman HİÇ görünmez', async ({ page }) => {
  await page.goto('/');
  await page.locator('[data-kelimeki-oyna]').first().click();
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();

  await page.goto('/');

  await expect(page.locator('#karsilama')).toHaveCount(0);
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
});

// Kayıtlı bir kullanıcı Supabase oturumunu `localStorage`'da taşır
// (`sb-<proje-ref>-auth-token`) ve tarayıcı onu otomatik geri yükler — yani
// "otomatik giriş yapan" kullanıcı katmanı HİÇ görmemeli, deneyimi
// bugünküyle birebir aynı kalmalı (kullanıcı sorusu, 18 Ağustos 2026).
// Kapı proje ref'ini sabit yazmıyor, `sb-` öneki + `-auth-token` sonekiyle
// tarıyor; test ikisini de kapsıyor ki ref değişse bile kural bozulmasın.
test('Supabase oturumu olan (otomatik giriş) kullanıcı katmanı görmez', async ({ page }) => {
  await page.goto('/');
  await page.evaluate(() => {
    localStorage.setItem(
      'sb-xvqlizifakkkoqahaxsg-auth-token',
      JSON.stringify({ access_token: 'sahte' }),
    );
  });

  await page.goto('/');
  await acYapayZeka(page);

  await expect(page.locator('#karsilama')).toHaveCount(0);
  await expect(page.getByText('OYUNU BAŞLAT')).toBeVisible();
});

test('/game/:id paylaşılan oyun sayfası açılır, katman görünmez', async ({ page }) => {
  await page.goto('/game/00000000-0000-0000-0000-000000000000');

  await expect(page.locator('#karsilama')).toHaveCount(0);
  await expect(page.getByLabel('Kelimeki anasayfa')).toBeVisible();
  // Supabase bu test ortamında yapılandırılmadığından sayfa "bulunamadı"
  // dalına düşüyor — önemli olan SharedGamePage'in render OLMASI.
  await expect(page.getByText(/Bu oyun bulunamadı|Yükleniyor/)).toBeVisible();
  await expect(page.getByText('OYUNU BAŞLAT')).toHaveCount(0);
});

test('/davet/:token arkadaşlık davet sayfası açılır, katman görünmez', async ({ page }) => {
  await page.goto('/davet/abcdef1234567890');

  await expect(page.locator('#karsilama')).toHaveCount(0);
  await expect(page.getByLabel('Kelimeki anasayfa')).toBeVisible();
  await expect(page.getByText(/Bu davet linki geçersiz|Yükleniyor/)).toBeVisible();
  await expect(page.getByText('OYUNU BAŞLAT')).toHaveCount(0);

  // 25 Ağustos 2026 — sayfa artık davet cümlesinin yanında oyunu ANLATIYOR
  // (tanıtım tahtası + özellikler). Bu blok token'ın geçerliliğinden BAĞIMSIZ,
  // yalnızca "girişsiz ziyaretçi" koşuluna bağlı: geçersiz linkle gelen kişi
  // de eskiden tek satırlık bir çıkmaza düşüyordu. Tahta karşılama katmanıyla
  // AYNI kaynaktan (`landing/demoBoard.ts`) geliyor — import zinciri kopar ya
  // da bölüm sessizce düşerse burada yakalanır.
  await expect(page.getByRole('heading', { name: 'Kelimeki nedir?' })).toBeVisible();
  await expect(page.getByRole('img', { name: /Kelimeki tahtası örneği/ })).toBeVisible();
});

/**
 * 25 Ağustos 2026'da ÖLÇÜLDÜ: `/davet/:token` 2026 KB indiriyordu ve bunun
 * 789 KB'ı ~63 bin kelimelik sözlük, 787 KB'ı da oyunun tamamıydı — davet
 * sayfası ikisini de kullanmıyor. `preloadWordSet()` route kararının ardına
 * alındı, `App` dinamik import'a çevrildi; sonuç 885 KB.
 *
 * Bu test o düzeltmenin NEGATİF EŞİ: biri `preloadWordSet()`i tekrar
 * `mount()`ın başına taşırsa ya da `App`i statik import'a döndürürse burada
 * düşer. İkisi de sessiz regresyonlar — kullanıcı yalnızca "ağır açılıyor"
 * der ve sebebi görünmez.
 */
test('/davet/:token sözlüğü ve oyun paketini İNDİRMEZ', async ({ page }) => {
  const istekler: string[] = [];
  page.on('request', (r) => istekler.push(r.url()));

  await page.goto('/davet/abcdef1234567890');
  await expect(page.getByText(/Bu davet linki geçersiz|Yükleniyor/)).toBeVisible();
  await page.waitForTimeout(1500);

  // Aranan şey SÖZLÜK VERİSİ (`src/data/words.ts`, 880 KB) — birkaç satırlık
  // `wordSetLoader.ts` DEĞİL; o `boot.tsx`te statik import olduğundan her
  // zaman gelir ve zaten maliyeti yok. Dev sunucusunda kaynak yoluyla
  // (`/src/data/words.ts`), üretim derlemesinde hash'li chunk adıyla
  // (`words-*.js`) istenir — ikisi de yakalanmalı.
  expect(istekler.filter((u) => /\/(src\/data\/)?words(\.ts|-[A-Za-z0-9_]+\.js)/.test(u))).toEqual([]);
  expect(istekler.filter((u) => /\/(src\/)?App(\.tsx|-[A-Za-z0-9_]+\.js)/.test(u))).toEqual([]);
});

/**
 * ROADMAP #7 (21 Ağustos 2026). Davet linki artık `?ref=arkadas` taşıyor —
 * ama asıl hata etiketin KONMAMASI değil, YAKALANMAMASIYDI: `captureUtmSource`
 * `App.tsx`'in bir effect'indeydi ve bu route `App`'i hiç mount etmiyor
 * (`FriendInvitePage` render ediliyor). Ölçüldü: düzeltmeden önce
 * `/davet/:token?ref=arkadas` ve `/game/:id?ref=tiktok` etiketi `null`
 * bırakıyordu, yani dolaşımdaki her davet/paylaşım linki kaynağını sessizce
 * kaybediyordu. Çağrı `boot.tsx`e, route AYRIMINDAN ÖNCEYE taşındı.
 */
test('/davet/:token ve /game/:id `?ref=` etiketini YAKALAR (first-touch)', async ({ page }) => {
  await page.goto('/davet/abcdef1234567890?ref=arkadas');
  await expect(page.getByLabel('Kelimeki anasayfa')).toBeVisible();
  expect(await page.evaluate(() => localStorage.getItem('kelimeki:utm-source'))).toBe('arkadas');

  // Aynı bağlamda ikinci bir kaynakla gelmek ilk teması EZMEZ.
  await page.goto('/game/3f2504e0-4f89-11d3-9a0c-0305e82c3301?ref=tiktok');
  expect(await page.evaluate(() => localStorage.getItem('kelimeki:utm-source'))).toBe('arkadas');
});

test('/game/:id `?ref=` etiketini yakalar (temiz cihaz)', async ({ page }) => {
  await page.goto('/game/3f2504e0-4f89-11d3-9a0c-0305e82c3301?ref=tiktok');
  // `boot.tsx` DİNAMİK import ediliyor (bkz. main.tsx) — `goto` dönerken
  // henüz çalışmamış olabilir, o yüzden sayfanın gerçekten mount olmasını
  // bekle. Beklemeden okumak testi ürüne değil zamanlamaya bağlar.
  await expect(page.getByText(/Bu oyun bulunamadı|Yükleniyor/)).toBeVisible();
  expect(await page.evaluate(() => localStorage.getItem('kelimeki:utm-source'))).toBe('tiktok');
});

test('Yarım kalmış yerel oyun (kelimeki:game-state) varsa katman görünmez', async ({ page }) => {
  await page.addInitScript(() => {
    try {
      // İçeriğin geçerli bir GameState olması gerekmiyor: kapı yalnızca
      // anahtarın VARLIĞINA bakıyor (bozuk kaydı `loadGameState` zaten eliyor).
      localStorage.setItem('kelimeki:game-state', '{"version":1}');
    } catch {
      // yoksay
    }
  });

  await page.goto('/');
  await acYapayZeka(page);

  await expect(page.locator('#karsilama')).toHaveCount(0);
  await expect(page.getByText('OYUNU BAŞLAT')).toBeVisible();
});

// ── Bölüm 3: içerik + sol üst logo ────────────────────────────────────────
// Yukarıdaki testler BORUYU (kapı → geçiş → yönlendirme) kanıtlıyor; bu ikisi
// Bölüm 3'te eklenen İÇERİĞİN ve başlığın gerçekten çalıştığını kanıtlıyor.

test('Sayfa sonundaki OYNA da uygulamaya geçirir (öznitelikle bağlama)', async ({ page }) => {
  await page.goto('/');

  // Kahraman ve sayfa sonundaki düğmelerin id'si YOK — `main.tsx` onları
  // `[data-kelimeki-oyna]` ile topluca bağlıyor. Bu test o sözleşmeyi
  // koruyor: yeni bir düğme id ile eklenirse (öznitelik unutulursa) sessizce
  // ölü kalırdı.
  const oynaDugmeleri = page.locator('[data-kelimeki-oyna]');
  // kahraman + sayfa sonu + telefondaki sabit alt şerit (30 Eylül 2026).
  // Şerit `lg:hidden` — bu testin masaüstü görünümünde gizli, o yüzden
  // `.last()` değil, şeridin DIŞINDAKİ son düğme.
  await expect(oynaDugmeleri).toHaveCount(3);
  await expect(page.locator('#karsilama-alt-serit [data-kelimeki-oyna]')).toHaveCount(1);
  await page.locator('main [data-kelimeki-oyna]').last().click();

  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
  await expect(page.locator('#karsilama')).toHaveCount(0);
});

test('Logo sol üstte, GİRİŞ sağda; kaydırınca ikisi de yerinde kalır', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');

  const logo = page.locator('#karsilama-logo svg');
  await expect(page.locator('#karsilama h1')).toHaveCount(1);
  const once = (await logo.boundingBox())!;
  const giris = (await page.locator('#karsilama-giris').boundingBox())!;
  expect(once.x).toBeLessThan(20);
  expect(once.x + once.width).toBeLessThan(giris.x);

  // Gerçek kaydırma kabı `#karsilama` (belge değil — bkz. index.css).
  await page.evaluate(() => {
    document.getElementById('karsilama')!.scrollTop = 900;
  });
  await expect(logo).toBeInViewport();
  const sonra = (await logo.boundingBox())!;
  expect(sonra.x).toBeCloseTo(once.x, 0);
  expect(sonra.y).toBeCloseTo(once.y, 0);
});

test('Telefonda ilk ekranda tek "Hemen Oyna": rozetler görünürken alt şerit gizli', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 664 }); // iPhone Safari
  await page.goto('/');
  const serit = page.locator('#karsilama-alt-serit');
  await expect(serit).toHaveClass(/alt-serit-gizli/);
  await page.evaluate(() => {
    document.getElementById('karsilama')!.scrollTop = 900;
  });
  await expect(serit).not.toHaveClass(/alt-serit-gizli/);
});

test('?tanitim=1 karşılama katmanını yeniden açar (dönüş oku YOK)', async ({ page }) => {
  await page.goto('/');
  await page.locator('[data-kelimeki-oyna]').first().click();
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();

  // Setup'taki `<` dönüş oku 2 Ekim 2026'da kaldırıldı (kullanıcı isteği);
  // `?tanitim=1` kapısı duruyor — `seen-intro` yazılmışken katmanı açan TEK
  // sinyal, artık yalnızca adres çubuğundan.
  await expect(page.getByLabel('Tanıtım sayfası')).toHaveCount(0);
  await page.goto('/?tanitim=1');
  await expect(page.locator('#karsilama')).toBeVisible();
  expect(await page.evaluate((k) => localStorage.getItem(k as string), SEEN_INTRO_KEY)).toBe('1');

  // ⚠ Bu bekleme ŞART (18 Ağustos 2026'da gerçek bir flake olarak görüldü):
  // yukarıdaki `?tanitim=1` gezinmesi TAM BİR YENİDEN YÜKLEME
  // ve OYNA düğmesi katmanın PRERENDER EDİLMİŞ statik HTML'inde zaten var —
  // yani Playwright'ın görünürlük/tıklanabilirlik kontrolleri, `main.tsx`
  // henüz çalışıp `[data-kelimeki-oyna]`ya dinleyiciyi BAĞLAMADAN önce
  // geçiyor. O anda atılan tık sessizce hiçbir şey yapmıyor ve test bir
  // sonraki satırda düşüyor. `load`, modül script'i ve bağımlılıkları
  // çalıştıktan sonra tetiklendiğinden dinleyicinin varlığını garanti eder.
  await page.waitForLoadState('load');

  // Geçişte URL temizleniyor — yenilemede kullanıcı katmana geri düşmemeli.
  await page.locator('[data-kelimeki-oyna]').first().click();
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
  await expect.poll(() => new URL(page.url()).search).toBe('');
});

test('Katmanın hukuki bağlantıları uygulamada ilgili pencereyi açar', async ({ page }) => {
  await page.goto('/');
  await page.locator('[data-kelimeki-gizlilik]').click();

  const dialog = page.getByRole('dialog');
  await expect(dialog).toBeVisible();
  await expect(dialog.getByRole('heading', { name: /Gizlilik/ })).toBeVisible();
  await expect.poll(() => new URL(page.url()).search).toBe('');
});

test('Tanıtım tahtası şeridi iki görsel ve iki nokta taşır', async ({ page }) => {
  await page.goto('/');

  const serit = page.locator('#karsilama-tahta-serit');
  await expect(serit.locator('> div')).toHaveCount(2);
  await expect(page.locator('#karsilama-tahta-noktalar > span')).toHaveCount(2);

  // Kaydırma CSS ile; JS yalnızca noktayı güncelliyor.
  await serit.evaluate((el) => {
    el.scrollLeft = el.clientWidth + 16;
  });
  await expect(page.locator('#karsilama-tahta-noktalar > span').nth(1)).toHaveClass(/bg-accent/);
  await expect(page.locator('#karsilama-tahta-noktalar > span').first()).toHaveClass(/bg-border/);
});

test('FAQPage JSON-LD, ekrandaki yedi soruyla birebir eşleşir', async ({ page }) => {
  await page.goto('/');

  // Metinler `SSS` dizisinden (src/landing/Landing.tsx) TEK KAYNAKTAN
  // üretiliyor (bkz. render.tsx → renderFaqJsonLd) — bu test o senkronun
  // gerçekten tuttuğunu, sayfanın kendi HTML'inden okuyarak kanıtlıyor.
  const faq = await page.evaluate(() => {
    const scripts = Array.from(document.querySelectorAll('script[type="application/ld+json"]'));
    for (const s of scripts) {
      const data = JSON.parse(s.textContent ?? '{}');
      if (data['@type'] === 'FAQPage') return data;
    }
    return null;
  });
  expect(faq).not.toBeNull();
  const jsonSorular = faq.mainEntity.map((q: { name: string }) => q.name);

  const ekranSorular = await page.locator('#karsilama summary').allTextContents();

  expect(jsonSorular).toEqual(ekranSorular);
  expect(jsonSorular.length).toBe(7);
});

test('Sayfada tek bir h1 var, tahta demoları role="img" taşıyor', async ({ page }) => {
  await page.goto('/');

  await expect(page.locator('h1')).toHaveCount(1);
  await expect(page.locator('[role="img"][aria-label*="oyun tahtası"]')).toHaveCount(2);
});

// Kullanıcı isteği (21 Ağustos 2026): *"Bazı kullanıcılar oyundan setup'a
// dönüşü bulamıyor."* Logo BAŞTAN BERİ Setup'a dönüyordu — eksik olan
// davranış değil GÖRÜNÜRLÜKTÜ. Bu test ikisini birden koruyor: etiket
// GÖRÜNÜR ve etikete dokunmak GERÇEKTEN Setup'a döndürür.
//
// Negatif eş: `GameHeader`taki `<span>` kaldırılırsa ilk expect, etiket
// logo butonunun DIŞINA taşınırsa ikinci expect düşer.
test('Oyun ekranında logonun altında "← Çıkış" var ve Setup\'a döndürür', async ({ page }) => {
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);
  await page.getByText('OYUNU BAŞLAT').click();

  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) {
    await devamButton.click();
  }
  await tanitimiAtla(page);

  // Oyun ekranındayız: tahta çizildi.
  await expect(page.getByRole('button', { name: 'Oyna', exact: true })).toBeVisible();

  const geri = page.locator('header').getByText('← Çıkış');
  await expect(geri).toBeVisible();

  // Etiket logoyla AYNI butonun içinde olmalı — dokunma alanı ikisini
  // birden kapsıyor (kullanıcı: "Logo alanı da dahil basıldığında").
  await expect(
    page.locator('header button[aria-label="Oyundan çık"]').getByText('← Çıkış'),
  ).toBeVisible();

  await geri.click();
  // 12 Aralık 2026: "Kime karşı" sekmesi kalktı. Oyun YZ ekranından başlatıldığı için
  // çıkınca dönülen yer o alt ekran (form görünür) ve logonun altında "← Geri" var.
  await expect(page.getByText('OYUNU BAŞLAT')).toBeVisible();
  await expect(page.locator('[data-setup-geri]')).toBeVisible();
});

// 22 Ağustos 2026 — bir kullanıcı (Android) tahtaya koyduğu jokere harfini
// değiştirmek için tekrar dokunduğunda pencerenin açılmadığını, üstelik
// harfin kendiliğinden değiştiğini ("A, C oldu") bildirdi.
//
// Kök sebep ÖLÇÜLDÜ: dokunmatik tarayıcılar pointer olaylarından SONRA
// uyumluluk (compat) mousedown/mouseup/click üretiyor ve bu üçü hit-test'i
// O ANDAKİ DOM üzerinde yapıyor. Pencere `pointerup` içinde açıldığından
// (`endDrag`in joker dalı) compat click artık hücrenin değil YENİ RENDER
// EDİLMİŞ modalın üstüne düşüyor: parmağın konumuna göre ya harf
// ızgarasındaki bir taşa basıp jokeri sessizce başka harfe çeviriyor ya da
// zemine düşüp pencereyi anında kapatıyor.
//
// Bu test dokunmatik bir bağlam ister — `hasTouch` olmadan `tap()` çalışmaz
// ve compat olay zinciri hiç doğmaz, yani hata masaüstü profilinde GÖRÜNMEZ.
test.describe('dokunmatik jestler', () => {
  test.use({ hasTouch: true, isMobile: true, viewport: { width: 390, height: 844 } });

  // Rafında JOKER olan, yarım kalmış bir yerel oyun — üretim reducer'ıyla
  // kuruluyor (elle yazılmış bir fikstür sessizce şemadan kopardı).
  async function jokerliKayit(): Promise<string> {
    const { gameReducer, createInitialState } = await import('../src/game/gameReducer');
    let s = gameReducer(createInitialState(), {
      type: 'START',
      players: [
        { name: 'Misafir', isAI: false },
        { name: 'Yapay Zeka', isAI: true },
      ],
    });
    // Raf SABİTLENİYOR: `startGame` torbadan rastgele çekiyor, yani testin
    // aradığı harf (M) bazı koşularda hiç gelmiyordu — ölçüldü, gerçek bir
    // flake. Puanlar üretim dağılımından (`TILE_DATA`) okunuyor.
    const { TILE_DATA } = await import('../src/data/tiles');
    const rack = ['?', 'M', 'A', 'R', 'T', 'I', 'K'].map((letter) =>
      letter === '?'
        ? { letter: '?', pts: 0, wild: true }
        : { letter, pts: TILE_DATA[letter].pts },
    );
    s = { ...s, current: 0, players: s.players.map((p, i) => (i === 0 ? { ...p, rack } : p)) };
    return JSON.stringify({ version: 1, state: s, savedAt: Date.now() });
  }

  /** Parmak titremesi olan bir dokunuş: bas → `jitter` px kay → aynı yerde bırak.
   *  Playwright'ın `tap()`i hiç hareket üretmediğinden eşik davranışı ancak
   *  ham CDP dokunuş olaylarıyla ölçülebiliyor. */
  async function sloppyTap(page: Page, target: Locator, jitter: number): Promise<void> {
    const box = (await target.boundingBox())!;
    const x = box.x + box.width / 2;
    const y = box.y + box.height / 2;
    const cdp = await page.context().newCDPSession(page);
    const send = (type: string, px: number, py: number) =>
      cdp.send('Input.dispatchTouchEvent', {
        type,
        touchPoints: type === 'touchEnd' ? [] : [{ x: px, y: py }],
      });
    await send('touchStart', x, y);
    if (jitter > 0) {
      await send('touchMove', x + jitter, y);
      await send('touchMove', x, y);
    }
    await send('touchEnd', x, y);
    await cdp.detach();
  }

  /** Jokerli kayıttan devam edip oyun ekranını açar. */
  async function oyunEkrani(page: Page): Promise<void> {
    await donenKullanici(page);
    await page.addInitScript((payload) => {
      localStorage.setItem('kelimeki:game-state', payload as string);
    }, await jokerliKayit());
    await page.goto('/');
    await acYapayZeka(page);
    await page.getByRole('button', { name: /SIRA SENDE/i }).click();
    await tanitimiAtla(page);
  }

  test('Konmuş jokere dokunmak pencereyi açar, harfi KENDİLİĞİNDEN değiştirmez', async ({
    page,
  }) => {
    // Hücre keyfi seçilmedi: 390×844'te tahtanın bu hücresinin merkezi,
    // açılan pencerenin harf ızgarasındaki bir taşın ÜSTÜNE düşüyor —
    // hatanın en zararlı biçimi (harfin sessizce değişmesi) ancak öyle
    // görünür. Düzen değişip örtüşme kaybolursa aşağıdaki kurulum kontrolü
    // testi SESSİZCE geçirmek yerine düşürür.
    const CELL = '10,5';

    await oyunEkrani(page);

    const cell = page.locator(`[data-cell="${CELL}"]`);
    const harf = async () => (await cell.innerText()).trim().split('\n')[0];

    // Jokeri (rafta ★) seçip hücreye koy — harf seçme penceresi açılır.
    await page.locator('[data-rack]').getByText('★').first().tap();
    await cell.tap();
    await expect(page.getByRole('dialog')).toBeVisible();

    // KURULUM KONTROLÜ: hücrenin merkezi gerçekten harf ızgarasının üstünde mi?
    const ortusuyor = await page.evaluate((c) => {
      const el = document.querySelector(`[data-cell="${c}"]`)!.getBoundingClientRect();
      const x = el.x + el.width / 2;
      const y = el.y + el.height / 2;
      const grid = document.querySelector('[role="dialog"] .grid')!;
      return [...grid.children].some((d) => {
        const b = d.getBoundingClientRect();
        return x >= b.x && x <= b.x + b.width && y >= b.y && y <= b.y + b.height;
      });
    }, CELL);
    expect(
      ortusuyor,
      `Hücre ${CELL} artık harf ızgarasıyla örtüşmüyor — başka bir hücre seç, yoksa test hatayı göremez`,
    ).toBe(true);

    // 27 Ağustos 2026 — dokunma hedefi turunun devamı. Harf hücresi 48×44'tü
    // (yükseklik Material asgarisinin altında) ve satırlar arasında 6 px ölü
    // bant vardı; buradaki ıskalama YANLIŞ HARF seçtirir. Hücre artık 48×50
    // ve satırlar dikeyde aralıksız — taşın çizildiği yer değişmedi (satır
    // adımı hâlâ 50). Portla birebir aynı sayılar (`wild_letter_sheet.dart`).
    const hucreler = page.locator('[role="dialog"] .grid > div');
    const h0 = (await hucreler.nth(0).boundingBox())!;
    const h1 = (await hucreler.nth(1).boundingBox())!;
    const h6 = (await hucreler.nth(6).boundingBox())!;
    expect(h0.height).toBeCloseTo(50, 1);
    // Genişlik zaten yeterliydi ve GÖRÜNÜM GENİŞLİĞİNE bağlı (portta 390'da
    // tam 48, burada ~47.7) — sabit bir sayıya bağlamak kırılgan olurdu.
    // Zayıf eksen dikeydi; iddia orada.
    expect(h0.width).toBeGreaterThan(44);
    // Satırlar arası ölü bant SIFIR; satır adımı hâlâ 50.
    expect(h6.y - (h0.y + h0.height)).toBeCloseTo(0, 1);
    expect(h6.y - h0.y).toBeCloseTo(50, 1);
    // Yatay 6 px BİLEREK duruyor (genişlik zaten 48).
    expect(h1.x - (h0.x + h0.width)).toBeCloseTo(6, 1);
    // Taşın kendisi hâlâ 44 yüksek — büyüyen yalnızca hedef.
    const tas0 = (await hucreler.nth(0).locator('> div').boundingBox())!;
    expect(tas0.height).toBeCloseTo(44, 1);

    await page.getByRole('dialog').getByText('A', { exact: true }).first().click();
    await expect(page.getByRole('dialog')).toBeHidden();
    expect(await harf()).toBe('A');

    // >>> Bildirilen jest: konmuş jokere TEK DOKUNUŞ.
    await cell.tap();
    await expect(page.getByRole('dialog')).toBeVisible();
    expect(await harf()).toBe('A');

    // Yutulan hayalet click, GERÇEK bir seçimi engellememeli.
    await page.getByRole('dialog').getByText('B', { exact: true }).first().tap();
    await expect(page.getByRole('dialog')).toBeHidden();
    expect(await harf()).toBe('B');
  });

  // 22 Ağustos 2026 — aynı denetimin ikinci bulgusu. Sürükleme eşiği tek bir
  // sayıydı (6px) ve parmak için FAZLA DARDI: hafif titreyen bir dokunuş
  // "sürükleme" sayılıp aynı hücrede bittiğinden HİÇBİR ŞEY yapmıyordu — raf
  // taşı seçilmiyor, konmuş taş geri alınmıyor, joker penceresi açılmıyordu.
  // Kullanıcıya "dokunuşum işlemedi" olarak görünen sessiz bir kayıp.
  // Platform normları 6'nın üstünde (Android touch slop 8px), eşik artık
  // parmakta 10.
  //
  // Bu test SAYIYI değil DAVRANIŞI kilitliyor (sabitleri
  // `mobile/app/test/layout_parity_test.dart` karşılaştırıyor): 8px titreşimli
  // bir dokunuş üç jestte de işlemeli, ve gerçek bir sürükleme hâlâ çalışmalı.
  // Negatif eş: eşik 6'ya döndürülünce üç kontrol de düşüyor.
  /// JOKER OLMAYAN ilk raf taşının indeksi.
  ///
  /// ⚠ NEDEN VAR (27 Ağustos 2026, CI'da düştü): raf RASTGELE dağıtılıyor ve
  /// torbada 2 joker var. `[data-rack-tile="0"]` bir jokerse tahtaya
  /// konulduğunda "Joker Hangi Harf Olsun?" penceresi açılıyor ve o pencere
  /// (`Modal`, `z-[150]`, tam ekran) sonraki HER tıklamayı yutuyor —
  /// Playwright'ın hatası birebir buydu: *"subtree intercepts pointer
  /// events"*. Testler PR'da geçti, `main`'de düştü; yani bu bir uygulama
  /// hatası değil, testin kendi kırılganlığıydı.
  ///
  /// İndeks HER SEÇİMDEN ÖNCE yeniden hesaplanmalı: taş konunca raftan
  /// DÜŞÜYOR ve kalan taşların indeksleri kayıyor.
  const jokersizRafTasi = async (page: Page): Promise<string> => {
    const adet = await page.locator('[data-rack-tile]').count();
    for (let i = 0; i < adet; i++) {
      const sec = `[data-rack-tile="${i}"]`;
      const metin = (await page.locator(sec).innerText()).trim();
      if (!metin.includes('★')) return sec;
    }
    throw new Error('rafta jokerden başka taş yok — testi gözden geçir');
  };

  // 27 Ağustos 2026 — kullanıcı uygulamada bildirdi: *"tahtaya konan taşı
  // kaldırmak için ilk tıklama yakalamıyor. İkincide ya da üçüncüde
  // yakalanıyor."* Portta ölçüldü: hücre 26 px ve parmağın temas MERKEZİ
  // nişan noktasının altında kaldığından ıskalama BİR ALT hücreye düşüyor;
  // o hücre BOŞSA eskiden hiçbir şey olmuyordu (dahası "Önce bir harf seç."
  // yazıyordu). Kurtarma artık boş hücreleri de kapsıyor — ama YALNIZCA
  // hiçbir raf taşı seçili değilken; ikinci iddia tam olarak onu koruyor.
  test('taslak taşın ALTINDAKİ boş hücreye dokunmak taşı GERİ ALIR',
      async ({ page }) => {
    page.on('dialog', (dialog) => dialog.accept());
    await donenKullanici(page);
    await page.goto('/');
    await acYapayZeka(page);
    await page.getByText('OYUNU BAŞLAT').click();
    const devam = page.getByLabel('Giriş uyarısı').getByRole('button', { name: 'Oyna', exact: true });
    if (await devam.isVisible().catch(() => false)) await devam.click();
    await tanitimiAtla(page);
    await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeEnabled();

    const dolu = async (sel: string) =>
      (await page.locator(sel).innerText()).trim().length > 0;

    // Raftan JOKER OLMAYAN bir taş seç, ev karesine (0,0) koy.
    await page.locator(await jokersizRafTasi(page)).click();
    await page.locator('[data-cell="0,0"]').click();
    expect(await dolu('[data-cell="0,0"]')).toBe(true);

    // ⏱ 1 Eylül 2026'dan beri gerçek jest ritmi ŞART: taş konduktan sonra
    // 300 ms İÇİNDE aynı bölgeye (40 px) yapılan ikinci dokunuş artık tanım
    // gereği ÇİFT DOKUNUŞTUR (tahta zoom'u — `src/utils/boardZoom.ts`) ve
    // hücre işlemi bilerek yutulur. Testler Playwright hızında koştuğundan
    // araya insan ritmi konuyor; ölçülen davranış DEĞİŞMEDİ.
    await page.waitForTimeout(350);
    // ISKALAMA: bir alt hücre (1,0) — BOŞ. Seçim de yok (taş konunca düşer).
    await page.locator('[data-cell="1,0"]').click();
    expect(
      await dolu('[data-cell="0,0"]'),
      'taslak taş geri alınmadı — ıskalama sessizce yutuldu',
    ).toBe(false);
  });

  // 28 Ağustos 2026 — bir kullanıcı bildirdi: *"tahtaya konan taşı geri almak
  // için tıkladığında 2 harf birden geri geliyor."* Kök sebep jokerde ya da
  // reducer'da DEĞİL, YUTMANIN KAPSAMINDA: `tapPlacedTile` compat click'i
  // yalnızca JOKER dalında yutuyordu. Sıradan taş dalında o click boşalmış
  // hücreye düşüp HİÇBİR ŞEY yapmadığı için zararsız sanılıyordu — ta ki
  // yukarıdaki boş-hücre kurtarması (27 Ağustos) onu İŞ YAPAR hâle getirene
  // kadar: kurtarma komşudaki taslak taşı bulup ONU da geri alıyor.
  //
  // ÖLÇÜLDÜ (390×844, hasTouch): raf 5 → 7; doğrusu 5 → 6. Olay zinciri
  // `tapPlacedTile 0,1` → `handleCellClick 0,1` → kurtarma `0,0` →
  // `tapPlacedTile 0,0`.
  //
  // ⚠ MASAÜSTÜ PROFİLİNDE GÖRÜNMEZ ve bu testin dokunmatik blokta olmasının
  // sebebi bu: fareyle click'in hedefi az önce SÖKÜLEN taş düğümü oluyor,
  // React onu hiçbir fiber'a eşleyemiyor ve olay sessizce düşüyor. Compat
  // click ise hit-test'i O ANDAKİ DOM üzerinde yapıyor, yani hâlâ bağlı olan
  // HÜCREYE düşüyor. Aynı sınıfın üçüncü örneği (bkz. `ghostClick.ts`).
  test('taslak taşa dokunmak YALNIZCA o taşı geri alır (komşusunu değil)',
      async ({ page }) => {
    page.on('dialog', (dialog) => dialog.accept());
    await donenKullanici(page);
    await page.goto('/');
    await acYapayZeka(page);
    await page.getByText('OYUNU BAŞLAT').click();
    const devam = page.getByLabel('Giriş uyarısı').getByRole('button', { name: 'Oyna', exact: true });
    if (await devam.isVisible().catch(() => false)) await devam.click();
    await tanitimiAtla(page);
    await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeEnabled();

    const rafSayisi = () => page.locator('[data-rack-tile]').count();
    const dolu = async (sel: string) =>
      (await page.locator(sel).innerText()).trim().length > 0;

    // KOMŞU iki taslak taş: ev karesi (0,0) ve yanı (0,1). Komşuluk şart —
    // kurtarma yalnızca ortogonal komşulara bakıyor, hatanın doğduğu yer de
    // tam orası.
    await page.locator(await jokersizRafTasi(page)).tap();
    await page.locator('[data-cell="0,0"]').tap();
    await page.locator(await jokersizRafTasi(page)).tap();
    await page.locator('[data-cell="0,1"]').tap();
    await expect(page.getByRole('dialog')).toHaveCount(0);
    expect(await dolu('[data-cell="0,0"]')).toBe(true);
    expect(await dolu('[data-cell="0,1"]')).toBe(true);

    const oncesi = await rafSayisi();

    // ⏱ 1 Eylül 2026'dan beri gerçek jest ritmi ŞART: taş konduktan sonra
    // 300 ms İÇİNDE aynı bölgeye (40 px) yapılan ikinci dokunuş artık tanım
    // gereği ÇİFT DOKUNUŞTUR (tahta zoom'u — `src/utils/boardZoom.ts`) ve
    // hücre işlemi bilerek yutulur. Testler Playwright hızında koştuğundan
    // araya insan ritmi konuyor; ölçülen davranış DEĞİŞMEDİ.
    await page.waitForTimeout(350);
    // >>> Bildirilen jest: taslak taşa TEK DOKUNUŞ.
    await page.locator('[data-cell="0,1"]').tap();

    expect(
      await rafSayisi(),
      'rafa BİRDEN FAZLA taş döndü — hayalet click komşu taslağı da geri aldı',
    ).toBe(oncesi + 1);
    expect(
      await dolu('[data-cell="0,0"]'),
      'komşu taslak taş da geri alınmış',
    ).toBe(true);
    expect(await dolu('[data-cell="0,1"]')).toBe(false);
  });

  test('SEÇİLİ taş varken aynı tıklama HARFİ KOYAR (kurtarma karışmaz)',
      async ({ page }) => {
    page.on('dialog', (dialog) => dialog.accept());
    await donenKullanici(page);
    await page.goto('/');
    await acYapayZeka(page);
    await page.getByText('OYUNU BAŞLAT').click();
    const devam = page.getByLabel('Giriş uyarısı').getByRole('button', { name: 'Oyna', exact: true });
    if (await devam.isVisible().catch(() => false)) await devam.click();
    await tanitimiAtla(page);
    await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeEnabled();

    const dolu = async (sel: string) =>
      (await page.locator(sel).innerText()).trim().length > 0;

    await page.locator(await jokersizRafTasi(page)).click();
    await page.locator('[data-cell="0,0"]').click();
    // Hiçbir pencere AÇIK OLMAMALI — CI'da düşen tam olarak buydu: joker
    // konunca açılan harf penceresi (tam ekran `Modal`) sonraki tıklamayı
    // yutuyordu. İddia, seçimin gerçekten jokersiz olduğunun kanıtı.
    await expect(page.getByRole('dialog')).toHaveCount(0);

    // İKİNCİ taşı seç ve komşu hücreye koy — kurtarma buna HİÇ karışmamalı.
    // İndeks YENİDEN hesaplanıyor: ilk taş raftan düştü, indeksler kaydı.
    await page.locator(await jokersizRafTasi(page)).click();
    await page.locator('[data-cell="1,0"]').click();

    expect(await dolu('[data-cell="0,0"]')).toBe(true);
    expect(
      await dolu('[data-cell="1,0"]'),
      'seçili taş varken komşu hücreye koyma bozulmuş',
    ).toBe(true);
  });

  // 27 Ağustos 2026 — kullanıcı uygulamada İKİNCİ kez bildirdi: *"Hâlâ
  // tahtaya koyulan taşı her zaman alamıyorum. 1-2 denemeden sonra
  // alabiliyorum."* Yukarıdaki 8 px'lik test geçiyordu çünkü 8, hayalet
  // eşiğinin (10) ALTINDA. Portta ölçüldü: **12 ve 20 px kayan dokunuşlar
  // hiçbir şey yapmıyordu** — eşik aşılınca jest "sürükleme" sayılıp 30 px
  // KALDIRILMIŞ bir noktaya bırakılıyordu, üstelik raf taşı bile
  // seçilemiyordu.
  //
  // Artık iki AYRI karar var: hayalet 10 px'te belirir, bırakma ise jest
  // gerçekten bir yere gittiyse (`TAP_SLOP_ON_RELEASE` = 24) bırakma sayılır.
  for (const JITTER of [14, 22]) {
    test(`Titreşimli dokunuş (${JITTER}px, eşiğin ÜSTÜNDE) kaybolmaz`, async ({
      page,
    }) => {
      await oyunEkrani(page);
      const cell = page.locator('[data-cell="0,0"]');
      const harfi = async (loc: Locator) =>
        (await loc.innerText()).trim().split('\n')[0];

      // 1) Raf taşı seçimi — titreşimli dokunuşta da seçilmeli.
      const rackTile = page.locator('[data-rack]').getByText('M', { exact: true }).first();
      await sloppyTap(page, rackTile, JITTER);
      await expect(page.locator('[data-rack] .\\!-translate-y-\\[7px\\]')).toHaveCount(1);
      // Ve İSTEMEDEN tahtaya konmamalı: kaldırılmış nokta rafın 30 px
      // üstünü, yani tahtanın alt satırını hedefliyordu.
      expect(await harfi(cell)).toBe('');

      await cell.tap();
      expect(await harfi(cell)).toBe('M');

      // 2) Konmuş taşa titreşimli dokunuş → geri alınmalı. Düzeltmeden önce
      //    burada HİÇBİR ŞEY olmuyordu.
      // ⏱ Araya insan ritmi: 300 ms içindeki ikinci dokunuş artık çift
      //    dokunuştur (zoom, bkz. `src/utils/boardZoom.ts`).
      await page.waitForTimeout(350);
      await sloppyTap(page, cell, JITTER);
      expect(
        await harfi(cell),
        `${JITTER}px kayan dokunuş sessizce kayboldu`,
      ).toBe('');
    });
  }

  test('Titreşimli dokunuş (8px) jest olarak KAYBOLMAZ', async ({ page }) => {
    await oyunEkrani(page);
    const JITTER = 8;
    const rackTile = page.locator('[data-rack]').getByText('M', { exact: true }).first();
    const cell = page.locator('[data-cell="0,0"]');
    // ⚠ `toBeEmpty()` KULLANILAMAZ: (0,0) oyuncunun ev karesi ve boşken bile
    // içinde `HomeMark` SVG'si var — doluluk METİNDEN okunmalı.
    const harfi = async (loc: Locator) => (await loc.innerText()).trim().split('\n')[0];

    // 1) Raf taşı seçimi — seçili taş 7px yukarı kalkar.
    await sloppyTap(page, rackTile, JITTER);
    await expect(page.locator('[data-rack] .\\!-translate-y-\\[7px\\]')).toHaveCount(1);

    // 2) Yerleştirme — bu adım `onClick` yolundan gider, eşikten etkilenmez;
    //    tam da bu yüzden asimetri kullanıcıya "koyabiliyorum ama geri
    //    alamıyorum" olarak görünüyordu.
    await cell.tap();
    expect(await harfi(cell)).toBe('M');

    // 3) Konmuş taşa titreşimli dokunuş → rafa geri alınmalı.
    // ⏱ Araya insan ritmi: 300 ms içindeki ikinci dokunuş artık çift
    //    dokunuştur (zoom, bkz. `src/utils/boardZoom.ts`).
    await page.waitForTimeout(350);
    await sloppyTap(page, cell, JITTER);
    expect(await harfi(cell)).toBe('');

    // 4) Gerçek bir sürükleme, eşik büyüdü diye kaybolmamalı.
    const src = (await rackTile.boundingBox())!;
    const dst = (await page.locator('[data-cell="6,6"]').boundingBox())!;
    const cdp = await page.context().newCDPSession(page);
    const send = (type: string, x: number, y: number) =>
      cdp.send('Input.dispatchTouchEvent', {
        type,
        touchPoints: type === 'touchEnd' ? [] : [{ x, y }],
      });
    const sx = src.x + src.width / 2;
    const sy = src.y + src.height / 2;
    const tx = dst.x + dst.width / 2;
    // Sürüklenen taş parmağın DRAG_LIFT (30px) ÜZERİNDE çizilir ve bırakma
    // hedefi de o kaldırılmış noktadan hesaplanır — bu kod tabanında kayıtlı
    // bir otomasyon tuzağı.
    const ty = dst.y + dst.height / 2 + 30;
    await send('touchStart', sx, sy);
    for (let i = 1; i <= 8; i++) {
      await send('touchMove', sx + ((tx - sx) * i) / 8, sy + ((ty - sy) * i) / 8);
    }
    await send('touchEnd', tx, ty);
    await cdp.detach();
    expect(await harfi(page.locator('[data-cell="6,6"]'))).toBe('M');
  });
});
// ── Hukuki statik sayfalar (23 Ağustos 2026) ────────────────────────────────
// Play'in Data safety formu doğrudan açılan bir gizlilik politikası URL'i
// istiyor ve o form kapalı test kanalı için de zorunlu. Sayfalar SPA DEĞİL,
// derleme zamanında üretilen statik HTML (scripts/legal-plugin.js) — bu
// testler tam olarak o ayrımı koruyor: `#root` YOKSA sayfa gerçekten
// statiktir, VARSA uygulama kabuğuna düşmüşüz demektir.
const HUKUKI_SAYFALAR = [
  { yol: '/gizlilik/', baslik: 'Gizlilik Politikası' },
  { yol: '/kullanim-kosullari/', baslik: 'Kullanım Koşulları' },
  { yol: '/hesap-silme/', baslik: 'Hesap ve Veri Silme' },
];

for (const { yol, baslik } of HUKUKI_SAYFALAR) {
  test(`${yol} statik sayfa olarak açılır (SPA kabuğu değil)`, async ({ page }) => {
    await page.goto(yol);
    await expect(page.getByRole('heading', { level: 1, name: baslik })).toBeVisible();
    // Uygulama HİÇ yüklenmemeli — bu sayfalar JS'siz okunabilmeli.
    await expect(page.locator('#root')).toHaveCount(0);
    await expect(page.locator('#karsilama')).toHaveCount(0);
    // Ana sayfaya ve diğer iki hukuki sayfaya dönüş yolu var.
    for (const oteki of HUKUKI_SAYFALAR.filter((s) => s.yol !== yol)) {
      await expect(page.locator(`footer a[href="${oteki.yol}"]`)).toBeVisible();
    }
    await expect(page.locator('footer a[href="/"]')).toBeVisible();
  });
}

// ── /nasil-oynanir/ — taranabilir kurallar sayfası (31 Ağustos 2026) ───────
// NEDEN VAR (ROADMAP #6): Google AI Mode 17 Ağustos 2026'da Kelimeki'yi
// "kelime bulucu ve sözlük platformu" diye TAMAMEN UYDURDU. Sebep ölçülmüştü:
// oyunu anlatan tek zengin içerik `HelpModal` ve o YALNIZCA pencere açılınca
// render oluyordu — taranabilir HTML'de hiç yoktu.
//
// ⚠ Bu testlerin konusu "sayfa açılıyor mu" DEĞİL, **JS'siz okunabiliyor mu**.
// Client-render bu işi görmezdi: Googlebot JS çalıştırıyor ama AI/LLM
// crawler'ları çalıştırmıyor, yani sorunu DOĞURAN tarafı ıskalardı.
test('/nasil-oynanir/ JS OLMADAN okunabilir ve kendi meta\'sını taşır', async ({ page }) => {
  await page.goto('/nasil-oynanir/');

  await expect(page.getByRole('heading', { level: 1, name: 'Nasıl Oynanır' })).toBeVisible();
  // Statik olmanın kanıtı: uygulama kabuğu HİÇ yok.
  await expect(page.locator('#root')).toHaveCount(0);
  await expect(page.locator('#karsilama')).toHaveCount(0);

  // Kendi meta'sı — yoksa SPA'nın genel meta'sını miras alır ve kazancın
  // yarısı giderdi (ROADMAP #6'nın üçüncü "gizli bağ"ı).
  await expect(page).toHaveTitle(/Nasıl Oynanır/);
  await expect(page.locator('meta[name="description"]')).toHaveAttribute(
    'content',
    /nasıl oynanır/i,
  );
  await expect(page.locator('link[rel="canonical"]')).toHaveAttribute(
    'href',
    'https://kelimeki.com/nasil-oynanir/',
  );
});

// Paylaşım kartı. `/nasil-oynanir/` paylaşılabilir bir sayfa (karşılama
// katmanı ona link veriyor) ve 31 Ağustos 2026'da Bing Webmaster Tools'un
// markup raporu `/` için "JSON-LD + OpenGraph" derken bu sayfa için HİÇBİR
// şey demiyordu — çünkü statik üretici `<head>`e OG etiketi hiç yazmıyordu.
//
// ⚠ İKİ sayfa birden okunuyor: tek sayfa test edilse sabit (hardcode) bir
// başlık/URL de testi geçerdi. Değerlerin sayfaya GÖRE değiştiği kanıtlanmalı.
for (const [yol, baslikParcasi] of [
  ['/nasil-oynanir/', 'Nasıl Oynanır'],
  ['/gizlilik/', 'Gizlilik Politikası'],
] as const) {
  test(`${yol} paylaşım kartı etiketlerini taşıyor`, async ({ page }) => {
    await page.goto(yol);

    await expect(page.locator('meta[property="og:url"]')).toHaveAttribute(
      'content',
      `https://kelimeki.com${yol}`,
    );
    await expect(page.locator('meta[property="og:title"]')).toHaveAttribute(
      'content',
      new RegExp(baslikParcasi),
    );
    // Açıklama sayfanın KENDİ description'ıyla aynı olmalı — kartta genel bir
    // site açıklaması çıkarsa link paylaşan kişi yanlış sayfayı tarif eder.
    const aciklama = await page
      .locator('meta[name="description"]')
      .getAttribute('content');
    expect(aciklama && aciklama.length > 40).toBe(true);
    await expect(page.locator('meta[property="og:description"]')).toHaveAttribute(
      'content',
      aciklama!,
    );
    await expect(page.locator('meta[property="og:image"]')).toHaveAttribute(
      'content',
      'https://kelimeki.com/og-image.png',
    );
    await expect(page.locator('meta[name="twitter:card"]')).toHaveAttribute(
      'content',
      'summary_large_image',
    );
  });
}

test('/nasil-oynanir/ kurallar metnini GERÇEKTEN taşıyor (boş kabuk değil)', async ({ page }) => {
  await page.goto('/nasil-oynanir/');
  const metin = (await page.locator('main').innerText()).replace(/\s+/g, ' ');

  // Sayfanın var olma sebebi bu kelimeler: oyunu ne yapan şeyler bunlar.
  // Biri kaybolursa sayfa açılıyor ama İŞİNİ görmüyor demektir.
  for (const anahtar of ['bölge vergisi', 'Bingo', 'Joker', 'TDK']) {
    expect(metin.toLowerCase()).toContain(anahtar.toLowerCase());
  }
  // Kabaca bir hacim eşiği — "başlık var, gövde boş" hâlini yakalar.
  expect(metin.length).toBeGreaterThan(3000);
});

test('/nasil-oynanir/ içeriği HelpModal.tsx ile AYNI KAYNAKTAN — kopya değil', async ({
  page,
}) => {
  // İki kopya bu projenin en sık tekrarlayan hata sınıfı; burada üçüncü bir
  // taraf daha var: `mobile/app/test/help_text_parity_test.dart` DA
  // `HelpModal.tsx`i tarıyor. İçerik oradan çıkarsa hem bu sayfa hem o mobil
  // test sessizce ayrışır.
  //
  // ⚠ Karşılaştırma pencereyle DEĞİL KAYNAK DOSYAYLA yapılıyor. Pencereye
  // ulaşmak giriş ya da başlamış bir oyun ister (link `UserMenu`de ve tahtanın
  // alt şeridinde); o kurulum bu testin konusunu — "sayfa metni HelpModal'dan
  // mı geliyor" — daha zayıf değil daha kırılgan kanıtlardı. Dart tarafındaki
  // parite testi de aynı sebeple kaynak taraması yapıyor.
  const kaynak = readFileSync('src/components/HelpModal.tsx', 'utf8');
  const basliklar = [...kaynak.matchAll(/<Section title="([^"]+)"/g)].map((m) => m[1]);
  expect(basliklar.length).toBeGreaterThan(3);

  await page.goto('/nasil-oynanir/');
  // ⚠ Başlıklar ekranda `uppercase` ile çiziliyor ve `innerText` DÖNÜŞMÜŞ
  // metni veriyor — kaynaktaki "Bölge Vergisi" ile ekrandaki "BÖLGE VERGİSİ"
  // ham hâlde eşleşmez. Karşılaştırma bu yüzden normalleştirilmiş:
  // Türkçe locale ile büyütülüp (i→İ, ı→I) boşluklar teklenmiş.
  const norm = (t: string) => t.replace(/\s+/g, ' ').trim().toLocaleUpperCase('tr');
  const sayfaBasliklari = (await page.locator('main h3').allInnerTexts()).map(norm);
  for (const b of basliklar) {
    expect(sayfaBasliklari).toContain(norm(b));
  }

  // "Hızlı Başlangıç" maddeleri de sayfada olmalı — `QuickStart` ithal
  // edilmezse başlıklar yine tutar ama özet kaybolurdu.
  const metin = await page.locator('main').innerText();
  const ilkMadde = /<QuickItem icon="[^"]+">\s*([^<{]{10,40})/.exec(kaynak)?.[1]?.trim();
  expect(ilkMadde, 'HelpModal.tsx\'te <QuickItem> bulunamadı').toBeTruthy();
  expect(metin.replace(/\s+/g, ' ')).toContain(ilkMadde!.replace(/\s+/g, ' '));
});

test('katmandaki "Kuralların tamamı" GERÇEK bir bağlantı — robot izleyebilsin', async ({
  page,
}) => {
  // Öksüz sayfa sorunu: yalnızca sitemap'te duran bir URL zayıf keşfedilir.
  // Footer'daki hukuki bağlantılar `<button>` (SPA penceresi açıyorlar), bu
  // ise gerçek bir `<a href>` olmak ZORUNDA.
  await page.goto('/');
  const link = page.locator('a[href="/nasil-oynanir/"]');
  await expect(link).toBeVisible();

  // Yeni sekmede açılmalı: katman ilk ziyaretçinin DÖNÜŞÜM sayfası, onu
  // buradan çıkarmıyoruz (31 Ağustos 2026 kullanıcı kararı). `href` yerinde
  // durduğu için robot tarafı bundan etkilenmiyor — yukarıdaki iddia geçerli.
  await expect(link).toHaveAttribute('target', '_blank');
  await expect(link).toHaveAttribute('rel', /noopener/);

  // Gerçekten yeni bir sekme açılıyor mu — attribute'a değil DAVRANIŞA bak.
  const [yeniSekme] = await Promise.all([
    page.context().waitForEvent('page'),
    link.click(),
  ]);
  await yeniSekme.waitForLoadState();
  expect(new URL(yeniSekme.url()).pathname).toBe('/nasil-oynanir/');
  await expect(yeniSekme.getByRole('heading', { level: 1, name: 'Nasıl Oynanır' })).toBeVisible();
  // Katman AÇIK kalmalı — asıl gerekçe bu.
  expect(new URL(page.url()).pathname).toBe('/');
  await yeniSekme.close();
});

test('hukuki metin TEK KAYNAKTAN geliyor — sayfa ile pencere aynı bölümleri taşıyor', async ({
  page,
}) => {
  // `src/legal/LegalContent.tsx` hem `PrivacyModal`'ı hem `/gizlilik/`
  // sayfasını besliyor. Metin ikiye kopyalanırsa bu test düşer.
  await page.goto('/gizlilik/');
  const sayfaBolumleri = await page.locator('main h3').allInnerTexts();
  expect(sayfaBolumleri.length).toBeGreaterThan(5);

  await donenKullanici(page);
  await page.goto('/?gizlilik=1');
  const pencere = page.getByRole('dialog');
  await expect(pencere.getByRole('heading', { name: 'Gizlilik Politikası' })).toBeVisible();
  const pencereBolumleri = await pencere.locator('h3').allInnerTexts();
  expect(pencereBolumleri).toEqual(sayfaBolumleri);
});

test('/hesap-silme/ Play için gereken silme talebi yolunu anlatıyor', async ({ page }) => {
  await page.goto('/hesap-silme/');
  // Talebin iletileceği kanal çalışır durumda olmalı — Play "geçersiz silme
  // bağlantısı" gerekçesiyle reddedebiliyor.
  await expect(page.locator('main a[href="/?contact=1"]')).toBeVisible();
  // Play, hesap açtıran uygulamalarda WEB talep adresinin YANINDA uygulama
  // İÇİNDEN başlatılabilen bir yol da istiyor (ROADMAP madde 2). Sayfa 25
  // Ağustos 2026'ya kadar "uygulama içinde kendi kendine hesap silme özelliği
  // şu anda bulunmuyor" diyordu; o cümle artık YANLIŞ ve geri gelirse
  // inceleme reddi anlamına gelir.
  await expect(page.getByRole('heading', { name: /Uygulama İçinden Silme/ })).toBeVisible();
  await expect(page.getByText(/Hesabımı Sil/)).toBeVisible();
  expect(await page.locator('main').innerText()).not.toContain('kendi kendine hesap silme');
  // Süre TEK KAYNAKTAN (`SILME_SURESI_GUN`) geliyor; gizlilik politikasıyla
  // aynı sayıyı göstermek zorunda. Politikada İKİ yerde geçiyor (5. ve 8.
  // bölüm) — bu test yazılırken 8. bölümdekinin hâlâ elle yazılmış olduğu
  // ortaya çıktı ve o da sabite bağlandı.
  await expect(page.getByText(/en geç 30 gün/).first()).toBeVisible();
  await page.goto('/gizlilik/');
  const politikadaki = page.getByText(/en geç 30 gün/);
  await expect(politikadaki.first()).toBeVisible();
  expect(await politikadaki.count()).toBe(2);
});

test('/.well-known/assetlinks.json Play imza parmak iziyle statik servis ediliyor', async ({
  page,
}) => {
  // Android App Links doğrulaması bu dosyayı JSON olarak okur. İki bilinen
  // tuzak var: (1) `vercel.json`'daki yakalayıcı rewrite statik yolu yutup
  // SPA kabuğunu döndürebilir (aynı sınıf hata `/gizlilik/`'te yaşandı,
  // bkz. docs/decisions/legal-pages.md); (2) parmak izi YÜKLEME anahtarının
  // değil, Play'in ÜRETTİĞİ imza anahtarının olmalı — ve o değer App
  // signing sayfasındaki anahtar tablosundan DEĞİL, aynı sayfanın
  // "Digital Asset Links JSON" panelinden okunur (bir kez yanlış tablodan
  // okundu, bkz. marketing/play-store/console-formlari.md §6.6).
  const yanit = await page.request.get('/.well-known/assetlinks.json');
  expect(yanit.status()).toBe(200);
  expect(yanit.headers()['content-type']).toContain('json');

  const kayitlar = await yanit.json();
  expect(Array.isArray(kayitlar)).toBe(true);
  const hedef = kayitlar[0].target;

  // Paket adı `mobile/app/android/app/build.gradle.kts`'teki applicationId ile
  // BİREBİR aynı olmalı — sapması hâlinde doğrulama sessizce başarısız olur.
  const gradle = readFileSync(
    new URL('../mobile/app/android/app/build.gradle.kts', import.meta.url),
    'utf8',
  );
  const applicationId = gradle.match(/applicationId\s*=\s*"([^"]+)"/)?.[1];
  expect(hedef.package_name).toBe(applicationId);

  // Yükleme anahtarı (`B6:CD:FB:A9…`) buraya ASLA girmemeli.
  expect(hedef.sha256_cert_fingerprints).toContain(
    '2B:7D:26:11:BB:F3:E2:BC:9F:F2:41:B3:D7:11:AF:AD:35:F4:2D:5E:F5:2E:D5:35:CB:F9:8D:9A:52:66:CE:CB',
  );
  for (const parmakIzi of hedef.sha256_cert_fingerprints) {
    expect(parmakIzi.startsWith('B6:CD:FB:A9')).toBe(false);
  }
});

test('"Buradan başla" balonu boş tahtada ev karesinin yanında; taş KALDIRILINCA kaybolur', async ({
  page,
}) => {
  // NEDEN VAR: kapalı testte insanların İLK HAMLEYİ nereye yapacaklarını
  // bulamadıkları görüldü (kullanıcı isteği, 26 Ağustos 2026). Balon mutlak
  // konumlu bir katman — ızgara geometrisi değişirse SESSİZCE kayar ya da
  // tahtadan taşar, hiçbir derleyici bunu görmez.
  //
  // İddia kendi matematiğime DEĞİL, gerçek hücrenin kutusuna karşı: balonun
  // sol kenarı ev karesinin sağ kenarından tam bir ızgara boşluğu (3px)
  // sonra başlamalı ve dikeyde o kareyle aynı merkezde olmalı. Yüzde
  // yaklaşımı kullanılsaydı bu iddia düşerdi (ölçüldü: ~9px kayma).
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);
  await page.getByText('OYUNU BAŞLAT').click();
  const devam = page.getByLabel('Giriş uyarısı').getByRole('button', { name: 'Oyna' });
  if (await devam.isVisible().catch(() => false)) await devam.click();
  await tanitimiAtla(page);

  const balon = page.locator('[data-start-hint]');
  await expect(balon).toBeVisible();
  await expect(balon).toContainText('Buradan başla');

  // 2 kişilik oyunda insan oyuncu sol-üst köşede (cornersFor) → ev karesi 0,0.
  const ev = page.locator('[data-cell="0,0"]');
  const e = (await ev.boundingBox())!;
  const b = (await balon.boundingBox())!;
  expect(b.x - (e.x + e.width)).toBeGreaterThan(1);
  expect(b.x - (e.x + e.width)).toBeLessThan(6); // ızgara boşluğu = 3px
  // TOLERANS SIKI (0.75px) ve bu bilinçli: yüzde yaklaşımıyla `calc`
  // arasındaki fark bu tahta boyutunda ve 0. SATIRDA yalnızca ~1.4px —
  // 1.5px'lik bir tolerans yanlış sürümü de geçiriyordu (ölçüldü, negatif
  // eş kurulurken yakalandı). Gevşek bir iddia, hiç iddia olmamasından
  // daha kötü: yeşil yanar ama hiçbir şey kanıtlamaz.
  expect(Math.abs(b.y + b.height / 2 - (e.y + e.height / 2))).toBeLessThan(0.75);

  // Tahtadan taşmamalı.
  const izgara = page.locator('div.grid').first();
  const g = (await izgara.boundingBox())!;
  expect(b.x + b.width).toBeLessThanOrEqual(g.x + g.width + 1);

  // Balon taş KONUNCA değil, taş KALDIRILDIĞI anda gitmeli (kullanıcı
  // isteği, 26 Ağustos 2026). Raftan bir taş seçmek "kaldırmak"tır —
  // bırakma hedefinin yanında duran bir ipucu dikkat dağıtır.
  await page.locator('[data-rack-tile="0"]').click();
  await expect(balon).toHaveCount(0);

  // Konduktan sonra da geri gelmemeli (tahta artık boş değil).
  await ev.click();
  await expect(balon).toHaveCount(0);
});

test('hiç başlamamış oyun İZ BIRAKMAZ, başlamış oyun kaydedilir', async ({ page }) => {
  // NEDEN VAR (31 Ağustos 2026, bir kullanıcı bildirdi: *"oyundayken hiç
  // hamle yapmadan giriş yaparsan YZ oyunlar 1 gösteriyor ve oyun orada
  // bekliyor"*): autosave, henüz BAŞLAMAMIŞ bir oyunu (turnCount<2) da
  // yazıyordu ve onu silmek TEK bir çıkış yoluna (`handleLogoClick`)
  // bırakılmıştı. Başka her çıkış — yeniden yükleme, sekme/uygulama
  // kapatma, giriş yapıp farklı gezinme — hayalet bir "Devam Eden Oyun"
  // bırakıyordu. Üretim verisinde ölçüldü: 83 `local_game_saves` kaydının
  // 5'i turnCount<2, 5 ayrı kullanıcıda, en eskisi 31 Temmuz.
  //
  // ⚠ İKİ İDDİA BİRLİKTE: yalnızca "iz bırakmaz" iddiası olsaydı, kaydı
  // tamamen kapatan bir "düzeltme" de testi geçerdi — ikinci yarı gerçek
  // bir oyunun HÂLÂ kaydedildiğini kilitliyor.
  //
  // Bulut yolu (girişli kullanıcı, `local_game_saves`) burada test
  // EDİLEMİYOR (Supabase yok), ama koruma iki dalın da ÖNÜNDEKİ tek bir
  // `turnCount < 2` kapısı — misafir yolu onu birebir aynı şekilde geçiyor.
  await donenKullanici(page);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');
  await acYapayZeka(page);
  await page.getByText('OYUNU BAŞLAT').click();
  const devam = page.getByLabel('Giriş uyarısı').getByRole('button', { name: 'Oyna', exact: true });
  if (await devam.isVisible().catch(() => false)) await devam.click();
  await tanitimiAtla(page);
  await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeEnabled();

  const kayit = () =>
    page.evaluate(() => {
      const raw = localStorage.getItem('kelimeki:game-state');
      return raw ? (JSON.parse(raw).state?.turnCount ?? null) : null;
    });

  // ── 1) Hiç hamle yokken HİÇBİR ŞEY yazılmamalı ──────────────────────────
  expect(await kayit()).toBeNull();

  // Çıkış butonuna BASMADAN sayfayı yenile (sekme kapatmanın eşdeğeri) —
  // hatanın ortaya çıktığı yol tam olarak buydu.
  await page.reload();
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
  await acYapayZeka(page);
  expect(await kayit()).toBeNull();
  await expect(page.getByText(/Devam Eden/i)).toHaveCount(0);

  // ── 2) Gerçekten başlamış oyun HÂLÂ kaydedilir ──────────────────────────
  await page.getByText('OYUNU BAŞLAT').click();
  const devam2 = page.getByLabel('Giriş uyarısı').getByRole('button', { name: 'Oyna', exact: true });
  if (await devam2.isVisible().catch(() => false)) await devam2.click();
  await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeEnabled();
  await page.getByRole('main').getByRole('button', { name: 'Pas Geç' }).click();
  await page.getByLabel('Pas geçme onayı').getByRole('button', { name: 'Pas Geç' }).click();
  // Pas + YZ'nin cevabı = turnCount 2 ("gerçekten başladı" eşiği).
  await expect.poll(kayit, { timeout: 20_000 }).toBeGreaterThanOrEqual(2);

  await page.reload();
  // Kayıtlı oyun "Devam Eden Oyun" olarak YZ alt ekranında (12 Aralık 2026); ana sayfada kartın rozeti 1.
  await acYapayZeka(page);
  await expect(page.getByText(/Devam Eden/i).first()).toBeVisible();
});

test('`.tap-expand` konumu utility ile ÇAKIŞMIYOR — modal ✕ sağ üst köşede kalıyor', async ({
  page,
}) => {
  // NEDEN VAR (31 Ağustos 2026, bir kullanıcı "Giriş uyarısı"nda bildirdi:
  // *"Girişsiz oyun açılış uyarısı X kaymış"*): `.tap-expand` `position:
  // relative` tanımlıyordu ve KATMANSIZ yazıldığı için Tailwind'in
  // `.absolute` utility'siyle AYNI specificity'de (0,1,0) olup derlenmiş
  // CSS'te ondan SONRA geliyordu — yani onu EZİYORDU. `absolute top-3
  // right-3 ... tap-expand` taşıyan ✕'ler `relative` olup akışa giriyor ve
  // kartın SOL ÜSTÜNE düşüyordu (ölçüldü: sağ kenardan 317 px, olması
  // gereken ~13 px). Aynı sınıf dizesini taşıyan ALTI yer birden bozuktu:
  // Setup (bu test), RankInfoModal, FriendsModal, PlayerScoreCard,
  // RewardBanner, OnlineGameScreen — beşi Supabase gerektirdiğinden burada
  // yalnızca Setup'takine bakılıyor, ama sebep TEK ve ortak: index.css'teki
  // kural artık `@layer components` içinde (utilities'ten ÖNCE yayınlanır).
  //
  // ⚠ İDDİA HEM KONUM HEM HEDEF: sınıf tamamen kaldırılarak "düzeltilirse"
  // konum testi geçer ama dokunma hedefi 28×28'e düşer — ikisi birlikte
  // ölçülüyor.
  //
  // 27 Eylül 2026: "Giriş uyarısı" penceresi KALDIRILDI (ROADMAP #41) ve
  // misafirin açabildiği, bu sınıf dizesini taşıyan başka pencere kalmadı
  // (kalan dördü Supabase ister). Ölçülen şey zaten bir CSS değişmezi, bir
  // bileşen değil — bu yüzden gerçek sayfaya (derlenmiş CSS yüklü) aynı sınıf
  // dizesini taşıyan bir kart ekleniyor. Dize `PlayerScoreCard.tsx` /
  // `OnlineGameScreen.tsx`teki ✕'lerle BİREBİR; Tailwind onları oradan derliyor.
  await donenKullanici(page);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');
  await acYapayZeka(page);
  await expect(page.getByText('OYUNU BAŞLAT')).toBeVisible();
  await page.evaluate(() => {
    const k = document.createElement('div');
    k.id = 'tap-expand-olcum';
    k.className = 'fixed inset-x-4 top-20 z-[200] bg-panel rounded-2xl px-6 pb-6 pt-12';
    const x = document.createElement('button');
    x.setAttribute('aria-label', 'Kapat');
    x.className =
      'absolute top-3 right-3 text-muted hover:text-text text-lg leading-none tap-expand w-7 h-7 flex items-center justify-center rounded active:scale-90 transition-transform';
    x.textContent = '✕';
    k.appendChild(x);
    k.appendChild(document.createTextNode('ölçüm kartı'));
    document.body.appendChild(k);
  });
  const kart = page.locator('#tap-expand-olcum');
  await expect(kart).toBeVisible();

  const olcum = await kart.evaluate((k) => {
    const x = k.querySelector('[aria-label="Kapat"]') as HTMLElement;
    const rk = k.getBoundingClientRect();
    const rx = x.getBoundingClientRect();
    const after = getComputedStyle(x, '::after');
    return {
      pozisyon: getComputedStyle(x).position,
      sagdan: rk.right - rx.right,
      ustten: rx.top - rk.top,
      gorselW: rx.width,
      gorselH: rx.height,
      hedefW: parseFloat(after.width),
      hedefH: parseFloat(after.height),
    };
  });

  // Konum: `absolute` kazanmalı ve ✕ SAĞ üst köşede olmalı.
  expect(olcum.pozisyon).toBe('absolute');
  expect(olcum.sagdan).toBeLessThan(20);
  expect(olcum.ustten).toBeLessThan(20);
  // Görsel kutu küçük KALDI, dokunma hedefi 48×48.
  expect(olcum.gorselW).toBeCloseTo(28, 1);
  expect(olcum.gorselH).toBeCloseTo(28, 1);
  expect(olcum.hedefW).toBe(48);
  expect(olcum.hedefH).toBe(48);
});

test('dokunma hedefleri: modal ✕ görsel kutusunun dışından da kapanır, raf taşı hedefi taşın kendisinden büyük', async ({
  page,
}) => {
  // NEDEN VAR (27 Ağustos 2026, kullanıcı uygulamada bildirdi ve web'de de
  // aynısı ölçüldü): *"bazı tıklamalar yine biraz üstte gibi. Mesela skor
  // kartı x'de dikkatimi çekti"* + *"harfi yakalamak bazen zor oluyor"*.
  //
  // Modal ✕'leri `w-7 h-7` = 28×28'di (Material asgarisinin yarısından az),
  // raf taşının hedefi ise taşın kendisi kadardı (34.6×46) ve çevresi ölü
  // alandı. İkisi de büyütüldü, GÖRSEL HİÇ DEĞİŞMEDEN: ✕'te düzeni
  // etkilemeyen bir `::after` (`.tap-expand`, index.css), rafta ölü dolgunun
  // hedefe devredilmesi (`Rack.tsx`).
  //
  // ⚠ İDDİA GÖRÜNTÜYE DEĞİL DAVRANIŞA: ✕'in GÖRSEL kutusunun 8 px ALTINA
  // tıklanıyor — düzeltmeden önce bu tıklama boşa giderdi.
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');
  await acYapayZeka(page);
  await page.getByText('OYUNU BAŞLAT').click();
  const devam = page.getByLabel('Giriş uyarısı').getByRole('button', { name: 'Oyna', exact: true });
  if (await devam.isVisible().catch(() => false)) await devam.click();
  await tanitimiAtla(page);
  await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeEnabled();

  // ── Raf taşı ────────────────────────────────────────────────────────────
  const kutular: { hedef: DOMRect; gorsel: DOMRect }[] = [];
  for (let i = 0; i < 7; i++) {
    const hedef = (await page.locator(`[data-rack-tile="${i}"]`).boundingBox())!;
    const gorsel = (await page
      .locator(`[data-rack-tile="${i}"] > div`)
      .first()
      .boundingBox())!;
    kutular.push({ hedef: hedef as DOMRect, gorsel: gorsel as DOMRect });
    // Taşın kendisi 46 yüksek; hedef 65 (7 kalkma payı + 46 + 12 alt dolgu).
    expect(gorsel.height).toBeCloseTo(46, 1);
    expect(hedef.height).toBeCloseTo(65, 1);
    // Hedef her yönde taşı KAPSIYOR ve altında 12 px fazladan yer var —
    // parmağın temas merkezi nişan noktasının ALTINDA kaldığından
    // ıskalamalar tam oraya düşüyor (bkz. docs/decisions/touch-ux-bugs.md).
    expect(hedef.y).toBeLessThanOrEqual(gorsel.y);
    expect(hedef.y + hedef.height - (gorsel.y + gorsel.height)).toBeCloseTo(12, 1);
  }
  // Komşu hedefler ARALIKSIZ: aradaki 3 px'lik ölü boşluk kalmadı.
  for (let i = 1; i < 7; i++) {
    const bosluk = kutular[i].hedef.x - (kutular[i - 1].hedef.x + kutular[i - 1].hedef.width);
    expect(Math.abs(bosluk)).toBeLessThan(0.05);
    // Taşların ÇİZİLDİĞİ aralık ise hâlâ 3 px — görsel değişmedi.
    const gorselBosluk =
      kutular[i].gorsel.x - (kutular[i - 1].gorsel.x + kutular[i - 1].gorsel.width);
    expect(gorselBosluk).toBeCloseTo(3, 1);
  }

  // ── Modal ✕ ─────────────────────────────────────────────────────────────
  await page.getByRole('button', { name: 'Yardım' }).click();
  const baslik = page.getByRole('heading', { name: /hızlı başlangıç/i });
  await expect(baslik).toBeVisible();

  const kapat = page.locator('button[aria-label="Kapat"]').last();
  const k = (await kapat.boundingBox())!;
  // Görsel kutu KÜÇÜK KALDI — büyüyen yalnızca hedef.
  expect(k.width).toBeCloseTo(28, 1);
  expect(k.height).toBeCloseTo(28, 1);
  const genisletici = await kapat.evaluate((el) => {
    const s = getComputedStyle(el, '::after');
    return { w: s.width, h: s.height };
  });
  expect(genisletici).toEqual({ w: '48px', h: '48px' });

  // Ve asıl iddia: görsel kutunun 8 px ALTINA tıklamak modalı kapatır.
  await page.mouse.click(k.x + k.width / 2, k.y + k.height + 8);
  await expect(baslik).toHaveCount(0);
});

// ═══════════════════════════════════════════════════════════════════════
// TAHTA YAKINLAŞTIRMASI (1 Eylül 2026) — kullanıcı kararı: *"web'e de
// uygulama kararı aldım. Her yerde aynı deneyim olsun."* Davranış portla
// birebir; kararlar `src/utils/boardZoom.ts` başlığında.
//
// Dokunmatik bağlam ŞART: jest CDP dokunuş olaylarıyla üretiliyor (fare
// çift tıklaması farklı bir olay zinciri).
// ═══════════════════════════════════════════════════════════════════════
test.describe('tahta zoom', () => {
  test.use({ hasTouch: true, isMobile: true, viewport: { width: 390, height: 844 } });

  /** Yarım kalmış bir yerel oyun (rafı sabit) — zoom testleri taş koyup
   *  geri alabilsin diye. `dokunmatik jestler` bloğundaki fikstürün aynısı,
   *  orada `describe`a kapalı olduğundan burada tekrar kuruluyor. */
  async function kayit(): Promise<string> {
    const { gameReducer, createInitialState } = await import('../src/game/gameReducer');
    const { TILE_DATA } = await import('../src/data/tiles');
    let s = gameReducer(createInitialState(), {
      type: 'START',
      players: [
        { name: 'Misafir', isAI: false },
        { name: 'Yapay Zeka', isAI: true },
      ],
    });
    const rack = ['K', 'E', 'L', 'İ', 'M', 'E', '?'].map((letter) =>
      letter === '?'
        ? { letter: '?', pts: 0, wild: true }
        : { letter, pts: TILE_DATA[letter].pts },
    );
    s = { ...s, current: 0, players: s.players.map((p, i) => (i === 0 ? { ...p, rack } : p)) };
    return JSON.stringify({ version: 1, state: s, savedAt: Date.now() });
  }

  async function oyunEkrani(page: Page): Promise<void> {
    await donenKullanici(page);
    await page.addInitScript((payload) => {
      localStorage.setItem('kelimeki:game-state', payload as string);
    }, await kayit());
    await page.goto('/');
    await acYapayZeka(page);
    await page.getByRole('button', { name: /SIRA SENDE/i }).click();
    await tanitimiAtla(page);
    await expect(page.locator('[data-board-grid]')).toBeVisible();
  }

  /** Tek dokunuş — ham CDP (Playwright `tap()` locator ister, biz KOORDİNAT
   *  dokunuşu yapıyoruz: hücreler arası boşluk ve çerçeve de test ediliyor). */
  async function dokun(page: Page, x: number, y: number): Promise<void> {
    const cdp = await page.context().newCDPSession(page);
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] });
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    await cdp.detach();
  }

  /** Çift dokunuş: pencere (300 ms) İÇİNDE aynı noktaya iki dokunuş. */
  async function ciftDokun(page: Page, x: number, y: number): Promise<void> {
    await dokun(page, x, y);
    await page.waitForTimeout(60);
    await dokun(page, x, y);
    // Aç/kapa animasyonu (180 ms) + pay.
    await page.waitForTimeout(280);
  }

  /** Izgaranın uygulanmış ölçeği (transform matrisinden). */
  async function olcek(page: Page): Promise<number> {
    return page.locator('[data-board-grid]').evaluate((el) => {
      const t = getComputedStyle(el).transform;
      if (!t || t === 'none') return 1;
      return new DOMMatrixReadOnly(t).a;
    });
  }

  /** Hücrede taş var mı — mevcut testlerin `dolu` deseni (innerText). */
  async function doluMu(page: Page, cell: string): Promise<boolean> {
    return (await page.locator(`[data-cell="${cell}"]`).innerText()).trim().length > 0;
  }

  async function hucreKutusu(page: Page, r: number, c: number) {
    return (await page.locator(`[data-cell="${r},${c}"]`).boundingBox())!;
  }

  // ── Tanıtım balonu (1 Eylül 2026; 1 Ekim 2026'dan beri eğitim SIRASINDA) ─
  // Balon artık açılışta değil, eğitim balonu sırasının üçüncü halkası olarak
  // çıkıyor (menü → anlam → zoom → hamleler → torba → mesaj; ilki 2. turdan
  // sonra, `pickOnboardingHint`) ve BİR KEZ. Misafirde menü atlanır; testler
  // `anlam`ı "gösterildi" tohumlayarak zoom'u sıranın başına alıyor. Port
  // ikizi: `mobile/app/test/zoom_hint_test.dart` — metin BİREBİR aynı.
  const HINT = 'Boş kareye çift tık tahtayı büyütür. Şimdi Dene!'; // `\n` getByText'te boşluğa iner

  /** Balon bayraklarını oyun açılmadan ÖNCE tohumlar. */
  async function tohumla(
    page: Page,
    v: { shown?: number; tried?: boolean; bitenler?: string[] },
  ) {
    await page.addInitScript((val) => {
      const o = val as { shown?: number; tried?: boolean; bitenler?: string[] };
      try {
        for (const id of o.bitenler ?? ['anlam']) {
          localStorage.setItem(`kelimeki:hint-shown:${id}`, '1');
        }
        if (o.shown !== undefined) {
          localStorage.setItem('kelimeki:zoom-hint-shown', String(o.shown));
        }
        if (o.tried) localStorage.setItem('kelimeki:zoom-tried', '1');
      } catch {
        // depolama kapalıysa test zaten balonu beklemiyor
      }
    }, v);
  }

  async function sayac(page: Page): Promise<number> {
    return page.evaluate(
      () => Number(localStorage.getItem('kelimeki:zoom-hint-shown') ?? '0'),
    );
  }

  /** Bir tur: oyuncu pas geçer, YZ oynar. */
  async function pasGec(page: Page): Promise<void> {
    const pas = page.getByRole('main').getByRole('button', { name: 'Pas Geç' });
    await expect(pas).toBeEnabled({ timeout: 20_000 });
    await pas.click();
    await page.getByLabel('Pas geçme onayı').getByRole('button', { name: 'Pas Geç' }).click();
    await expect(pas).toBeDisabled();
    await expect(pas).toBeEnabled({ timeout: 20_000 });
  }

  /** Sıranın ilk balonuna kadar oyna: 2 tur (2 kişide 4 hamle). */
  async function ilkBalonaKadar(page: Page): Promise<void> {
    await pasGec(page);
    await pasGec(page);
  }

  // ⚠ REGRESYON (1 Eylül 2026, kullanıcı preview'da fark etti: *"misafirde
  // çalışmıyor mu?"*): sayaç Setup ekranında da artıyordu — balon tahta HİÇ
  // GÖRÜNMEDEN "gösterildi" sayılıyordu. Karar artık hamleye bağlı olduğu
  // için yapısal olarak imkânsız, ama sayım hâlâ kilitli.
  test('Setup ekranında sayaç ARTMAZ', async ({ page }) => {
    await donenKullanici(page);
    await page.goto('/');
    await acYapayZeka(page);
    await expect(page.getByText('OYUNU BAŞLAT')).toBeVisible();
    expect(await sayac(page)).toBe(0);
  });

  test('açılışta balon YOK; 2. turdan sonra ÇIKAR, sayaç 1 olur', async ({ page }) => {
    await tohumla(page, {});
    await oyunEkrani(page);
    await expect(page.getByText(HINT)).toHaveCount(0);
    expect(await sayac(page)).toBe(0);
    await ilkBalonaKadar(page);
    await expect(page.getByText(HINT)).toBeVisible();
    expect(await sayac(page)).toBe(1);
  });

  test('zoom balonu gösterildiyse bir daha çıkmaz — sıra HAMLELER\'e geçer',
      async ({ page }) => {
    await tohumla(page, { shown: 1 });
    await oyunEkrani(page);
    await ilkBalonaKadar(page);
    await expect(page.getByText(HINT)).toHaveCount(0);
    expect(await sayac(page)).toBe(1);
    // Alt şeritteki "Hamleler"e çapalı balon.
    const balon = page.locator('[data-hint-bubble]');
    await expect(balon).toHaveText('Buradan tüm hamleleri görebilirsin.');
    const hedef = (await page.getByRole('button', { name: /Hamleler/ }).boundingBox())!;
    const kutu = (await balon.boundingBox())!;
    expect(kutu.y + kutu.height).toBeLessThanOrEqual(hedef.y);
    expect(kutu.x).toBeGreaterThanOrEqual(hedef.x - 1);
  });

  test('zoom DENEYENE balon çıkmaz (sayaç 0 olsa bile)', async ({ page }) => {
    await tohumla(page, { tried: true });
    await oyunEkrani(page);
    await ilkBalonaKadar(page);
    await expect(page.getByText(HINT)).toHaveCount(0);
    expect(await sayac(page)).toBe(0);
  });

  test('zoom denenince balon anında kapanır ve bayrak kalıcı yazılır',
      async ({ page }) => {
    await tohumla(page, {});
    await oyunEkrani(page);
    await ilkBalonaKadar(page);
    await expect(page.getByText(HINT)).toBeVisible();

    const b = await hucreKutusu(page, 6, 6);
    await ciftDokun(page, b.x + b.width / 2, b.y + b.height / 2);
    expect(await olcek(page)).toBeCloseTo(2, 1);
    await expect(page.getByText(HINT)).toHaveCount(0);
    expect(await page.evaluate(() => localStorage.getItem('kelimeki:zoom-tried')))
      .toBe('1');
  });

  // 16 Eylül 2026 — bir oyuncu bildirdi: *"tanıtımdan sonra zoom özelliği için
  // sürekli kalan uyarı mesajı oyun oynamayı zorlaştırıyor... 3-5 saniye sonra
  // gidecek şekle getirelim. İnsanlar okumuyor."* Süre: `ZOOM_HINT_AUTO_HIDE_MS`.
  test('balon kendi kendine kapanır — ve bu "denedi" SAYILMAZ', async ({ page }) => {
    await tohumla(page, {});
    await oyunEkrani(page);
    await ilkBalonaKadar(page);
    await expect(page.getByText(HINT)).toBeVisible();

    // Hiçbir dokunuş yok: yalnızca zaman geçiyor.
    await expect(page.getByText(HINT)).toHaveCount(0, { timeout: 10_000 });
    expect(await page.evaluate(() => localStorage.getItem('kelimeki:zoom-tried')))
      .toBeNull();
    expect(await sayac(page)).toBe(1);
  });

  test('balon tahtadan TAŞMAZ (dar telefonda metin sarılır)', async ({ page }) => {
    await tohumla(page, {});
    await oyunEkrani(page);
    await ilkBalonaKadar(page);
    const balon = (await page.locator('[data-zoom-hint]').boundingBox())!;
    const vp = (await page.locator('[data-board-viewport]').boundingBox())!;
    expect(balon.x).toBeGreaterThanOrEqual(vp.x - 1);
    expect(balon.x + balon.width).toBeLessThanOrEqual(vp.x + vp.width + 1);
    // Ve gerçekten sarılmış olmalı: tek satır olsaydı bu metin taşardı.
    expect(balon.height).toBeGreaterThan(24);
  });

  // 27 Eylül 2026, kullanıcı: *"X3 üzerine göstermesi kafa karıştırıyor. Sol
  // alt bölümün ortasına beyaz boş kareyi gösteren bir mesaj balonu olsun"*.
  test('balon SOL-ALT bloğun ortasındaki boş kareyi gösterir, X3\'ü DEĞİL',
      async ({ page }) => {
    await tohumla(page, {});
    await oyunEkrani(page);
    await ilkBalonaKadar(page);
    const balon = page.locator('[data-zoom-hint]');
    await expect(balon).toHaveAttribute('data-zoom-hint-target', '10,1');
    const kutu = (await balon.boundingBox())!;
    const hedef = await hucreKutusu(page, 10, 1);
    const x3 = await hucreKutusu(page, 6, 6);
    // Balon hedef karenin hemen ÜSTÜNDE biter (kuyruk 6 px + pay)...
    expect(kutu.y + kutu.height).toBeLessThanOrEqual(hedef.y + 1);
    expect(kutu.y + kutu.height).toBeGreaterThan(hedef.y - 20);
    // ...ve merkez kareyi (X3) örtmez.
    expect(kutu.y).toBeGreaterThan(x3.y + x3.height);
  });

  test('boş kareye çift dokunuş zoom açar, tekrarı kapatır', async ({ page }) => {
    await oyunEkrani(page);
    expect(await olcek(page)).toBeCloseTo(1, 2);

    const b = await hucreKutusu(page, 6, 6);
    await ciftDokun(page, b.x + b.width / 2, b.y + b.height / 2);
    expect(await olcek(page)).toBeCloseTo(2, 1);

    await ciftDokun(page, b.x + b.width / 2, b.y + b.height / 2);
    expect(await olcek(page)).toBeCloseTo(1, 2);
  });

  test('TEK dokunuş anında taş koyar — gecikme YOK', async ({ page }) => {
    await oyunEkrani(page);
    await page.locator('[data-rack-tile="0"]').tap();
    const b = await hucreKutusu(page, 0, 0);
    await dokun(page, b.x + b.width / 2, b.y + b.height / 2);
    // Ek bekleme YOK: taş çift dokunuş penceresi kadar geciktirilemez.
    expect(await doluMu(page, '0,0')).toBe(true);
    expect(await olcek(page)).toBeCloseTo(1, 2);
  });

  test('harf seçiliyken çift dokunuş: taş KONUR ve KALIR, zoom açılır', async ({ page }) => {
    await oyunEkrani(page);
    await page.locator('[data-rack-tile="0"]').tap();
    const b = await hucreKutusu(page, 0, 0);
    await ciftDokun(page, b.x + b.width / 2, b.y + b.height / 2);

    expect(await olcek(page)).toBeCloseTo(2, 1);
    // Kullanıcı kararı: "taşı geri almadan, koyduğu yerde bırakarak".
    expect(await doluMu(page, '0,0')).toBe(true);
  });

  /** Parmakla kaydırma — CDP ile gerçek touchmove dizisi (Playwright'ın
   *  `dragTo`su pointer olayı üretiyor ama pan kodu dokunuş akışını
   *  dinliyor). Eşiği (10 px) geçmek için adım adım ilerliyor. */
  async function kaydir(page: Page, x: number, y: number, dx: number, dy: number) {
    const cdp = await page.context().newCDPSession(page);
    await cdp.send('Input.dispatchTouchEvent', {
      type: 'touchStart',
      touchPoints: [{ x, y }],
    });
    const adim = 12;
    for (let i = 1; i <= adim; i++) {
      await cdp.send('Input.dispatchTouchEvent', {
        type: 'touchMove',
        touchPoints: [{ x: x + (dx * i) / adim, y: y + (dy * i) / adim }],
      });
    }
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    await cdp.detach();
    await page.waitForTimeout(60);
  }

  /** Izgaranın uygulanmış ötelemesi (transform matrisi e/f). */
  async function oteleme(page: Page): Promise<{ x: number; y: number }> {
    return page.locator('[data-board-grid]').evaluate((el) => {
      const t = getComputedStyle(el).transform;
      if (!t || t === 'none') return { x: 0, y: 0 };
      const m = new DOMMatrixReadOnly(t);
      return { x: m.e, y: m.f };
    });
  }

  // 2 Eylül 2026 — bir kullanıcı GERÇEK oyunda bildirdi: *"Web'te zoom'da
  // ciddi problem. Zoom yapınca alt kısım altta kalıyor ve görünmüyor."*
  //
  // Kök sebep `useBoardZoom.ts`teydi: pan, sınırlama boyutunu
  // `r.width / BOARD_ZOOM_SCALE` diye veriyordu ("kutu zoom'lu ölçülüyor"
  // varsayımıyla) — ama `boxOf` GÖRÜNÜR KARE ve ölçeklenen o değil İÇİNDEKİ
  // ızgara. Sonuç: izinli öteleme menzili yarıya iniyor ve tahtanın alt/sağ
  // yarısına ASLA kaydırılamıyordu. Aç/kapa (`toggleAt`) doğru menzili
  // kullandığından odaklı açılış çalışıyor, sonra ilk pan onu geri
  // ZIPLATIYORDU. Portta böyle bir bölme YOK (`panBy(delta, gridSize)`).
  //
  // Test davranışı ölçüyor, matematiği değil: sonuna kadar kaydırınca
  // tahtanın SON satırı/sütunu görünür kareye girebilmeli.
  test('zoom açıkken SONA kadar kaydırılabilir — son satır görünür olur', async ({
    page,
  }) => {
    await oyunEkrani(page);
    const kare = (await page.locator('[data-board-viewport]').boundingBox())!;

    // Sol üstte bir kareden zoom aç (odak orada kalır).
    const b = await hucreKutusu(page, 1, 1);
    await ciftDokun(page, b.x + b.width / 2, b.y + b.height / 2);
    expect(await olcek(page)).toBeCloseTo(2, 1);

    // Sağ-alta ulaşmak için parmakla sol-yukarı doğru, kareden TAŞACAK
    // kadar kaydır (sınırlama zaten durduracak).
    for (let i = 0; i < 4; i++) {
      await kaydir(
        page,
        kare.x + kare.width * 0.8,
        kare.y + kare.height * 0.8,
        -kare.width,
        -kare.height,
      );
    }

    // İzinli en uç öteleme: içerik 2× olduğundan −(bir kare boyu).
    const o = await oteleme(page);
    expect(o.x).toBeCloseTo(-kare.width, 0);
    expect(o.y).toBeCloseTo(-kare.height, 0);

    // Ve kullanıcının gördüğü şey: son hücre görünür karenin İÇİNDE.
    // Son satır/sütun — `SIZE` üretimden okunuyor, sabit yazılmıyor.
    const { SIZE } = await import('../src/game/constants');
    const son = await hucreKutusu(page, SIZE - 1, SIZE - 1);
    expect(son.y + son.height).toBeLessThanOrEqual(kare.y + kare.height + 1);
    expect(son.y).toBeGreaterThanOrEqual(kare.y - 1);
  });

  // 2 Eylül 2026 — pan menzili düzeltildikten SONRA kullanıcı ikinci bir
  // şeyi bildirdi: *"zoom alt satırı gösteriyor artık ama deneme puanı hâlâ
  // aşağılara iniyor"*. Rozet (`+4`) zoom transform'unu İZLİYOR ama katmanı
  // kırpılmıyordu (kendi kutusundan `translate(-35%,-35%)` ile taştığı için
  // bilerek kırpma DIŞINDA bırakılmıştı) — sonuç: hedef hücre görünür
  // kareden çıkınca rozet tahtanın dışına, rafın üstüne düşüyordu.
  /** Bir ekran bölgesinde ROZETİN RENGİNE yakın piksel var mı.
   *
   *  ⚠ Bu yardımcı 2 Eylül 2026'da EKLENDİ ve sebebi bir BAŞARISIZLIK:
   *  önceki tur rozet klibini test ederken `getComputedStyle(...).clipPath`
   *  değerine bakıyordu, yani MEKANİZMANIN VARLIĞINI. Mekanizma yanlıştı
   *  (klip transform'lu katmandaydı, CSS onu transform'dan ÖNCE uyguladığı
   *  için klip de rozetle birlikte kayıyordu) — test yeşil geçti, hata
   *  kullanıcıda sürdü. Ders: kırpma/boyama iddiaları PİKSELLE ölçülür.
   *
   *  Ekran görüntüsü sayfaya geri verilip `canvas`ta çözülüyor; Node'da
   *  PNG çözücü yok, tarayıcının kendi çözücüsü kullanılıyor. */
  async function rozetRengiVarMi(
    page: Page,
    bolge: { x: number; y: number; width: number; height: number },
  ): Promise<boolean> {
    const png = (await page.screenshot({ clip: bolge })).toString('base64');
    return page.evaluate(async (b64) => {
      const bmp = await createImageBitmap(
        await (await fetch(`data:image/png;base64,${b64}`)).blob(),
      );
      const c = document.createElement('canvas');
      c.width = bmp.width;
      c.height = bmp.height;
      c.getContext('2d')!.drawImage(bmp, 0, 0);
      const d = c.getContext('2d')!.getImageData(0, 0, c.width, c.height).data;
      // Rozet zemini hamlenin geçerliliğine göre yeşil (#1FA05C) ya da
      // KIRMIZI (#E0483A). Bu fikstürde tek taş konduğundan hamle geçersiz
      // ve rozet kırmızı — kurulum kontrolü bunu ölçerek yakaladı, ilk
      // sürüm yalnızca yeşile bakıp "rozet yok" sanmıştı.
      const hedefler = [
        [31, 160, 92],
        [224, 72, 58],
      ];
      for (let i = 0; i < d.length; i += 4) {
        for (const [r, g, b] of hedefler) {
          if (
            Math.abs(d[i] - r) < 40 &&
            Math.abs(d[i + 1] - g) < 40 &&
            Math.abs(d[i + 2] - b) < 40
          ) {
            return true;
          }
        }
      }
      return false;
    }, png);
  }

  test('zoom: hamle rozeti RAFIN üstüne BOYANMAZ (piksel)', async ({ page }) => {
    await oyunEkrani(page);
    // Kullanıcının senaryosu birebir: taş tahtanın ALT bölgesinde, sonra
    // zoom tahtanın ÜSTÜNE odaklanıyor — böylece rozetin hücresi görünür
    // karenin ALTINDA kalıyor ve hatalı sürümde rozet rafın üstüne düşüyor.
    // Pan'a bile gerek yok: 2× zoom'da 10. satır zaten kareyi aşıyor.
    await page.locator('[data-rack-tile="0"]').tap();
    const hedef = await hucreKutusu(page, 10, 2);
    await dokun(page, hedef.x + hedef.width / 2, hedef.y + hedef.height / 2);
    await expect(page.locator('[data-move-badge]')).toBeVisible();

    const kare = (await page.locator('[data-board-viewport]').boundingBox())!;
    const rafKutu = (await page.locator('[data-rack]').boundingBox())!;
    // Bant RAFIN üstünden başlıyor: aradaki durum satırı ("Kelime geçersiz")
    // KIRMIZI ve rozetin kırmızısıyla karışırdı — ölçülerek bulundu.
    const bant = {
      x: 0,
      y: Math.round(rafKutu.y) - 6,
      width: Math.round(kare.x + kare.width) + 12,
      height: 300,
    };

    // KURULUM: rozet tahtanın içinde görünür, bantta yok.
    expect(
      await rozetRengiVarMi(page, {
        x: Math.round(kare.x),
        y: Math.round(kare.y),
        width: Math.round(kare.width),
        height: Math.round(kare.height),
      }),
      'kurulum: rozet tahtanın içinde görünmeli',
    ).toBe(true);
    expect(
      await rozetRengiVarMi(page, bant),
      'kurulum: rafın üstünde rozet rengi olmamalı',
    ).toBe(false);

    // Tahtanın ÜST bölgesine odaklanarak zoom aç.
    const odak = await hucreKutusu(page, 1, 1);
    await ciftDokun(page, odak.x + odak.width / 2, odak.y + odak.height / 2);
    expect(await olcek(page)).toBeCloseTo(2, 1);

    // ASIL İDDİA — kullanıcının bildirdiği hata: rozet rafın üstüne
    // boyanmamalı.
    expect(
      await rozetRengiVarMi(page, bant),
      'rozet tahtanın dışına, rafın üstüne boyanmış',
    ).toBe(false);
  });

  // 2 Eylül 2026 — kullanıcı zoom'u preview'da denedi: *"rozet artık
  // taşmıyor, alt kısım ok ama tahtanın üstünde ve sağında da taşma var"*.
  // Görünür karenin kırpması KARE ve kartın 4 px DIŞINDAYDI, yani kartın
  // 18 px'lik yuvarlak üst köşelerini de dolduruyordu. Kırpma artık kartın
  // şeklini taşıyor (`inset(0 round 18px 18px 0 0)`).
  //
  // Ölçüm FARK ölçümü: skor kutucuklarının zemini de taş tonunda olduğundan
  // mutlak sayım yanlış pozitif veriyor (ölçüldü: "43 px taşma" aslında
  // kutucuklardı). Zoom ÖNCESİ ile SONRASI karşılaştırılıyor ve fark SATIR
  // olarak sayılıyor — tek satırlık fark kırpma sınırındaki kenar
  // yumuşatması, iki ve fazlası gerçek taşma.
  test('zoom tahtayı kartın DIŞINA taşırmaz', async ({ page }) => {
    await oyunEkrani(page);
    const kart = (await page.locator('[data-board-viewport]').evaluate((el) => {
      const c = el.closest('.rounded-\\[18px\\]') as HTMLElement;
      const r = (c ?? el).getBoundingClientRect();
      return { x: r.x, y: r.y, width: r.width, height: r.height };
    })) as { x: number; y: number; width: number; height: number };

    async function tasanSatirlar(): Promise<number[]> {
      const png = (await page.screenshot()).toString('base64');
      return page.evaluate(
        async ({ b64, kart }) => {
          const bmp = await createImageBitmap(
            await (await fetch(`data:image/png;base64,${b64}`)).blob(),
          );
          const c = document.createElement('canvas');
          c.width = bmp.width;
          c.height = bmp.height;
          c.getContext('2d')!.drawImage(bmp, 0, 0);
          const d = c.getContext('2d')!
            .getImageData(0, 0, c.width, c.height)
            .data;
          // Taş zemini — camgöbeği oyuncunun tint'i (#A9E4EF).
          const tas = (i: number) =>
            Math.abs(d[i] - 169) < 25 &&
            Math.abs(d[i + 1] - 228) < 25 &&
            Math.abs(d[i + 2] - 239) < 25;
          const satirlar: number[] = [];
          for (let y = Math.max(0, Math.round(kart.y) - 30); y < kart.y; y++) {
            for (let x = Math.round(kart.x); x < kart.x + kart.width; x++) {
              if (tas((y * c.width + x) * 4)) {
                satirlar.push(y);
                break;
              }
            }
          }
          return satirlar;
        },
        { b64: png, kart },
      );
    }

    const once = await tasanSatirlar();
    const b = await hucreKutusu(page, 6, 6);
    await ciftDokun(page, b.x + b.width / 2, b.y + b.height / 2);
    expect(await olcek(page)).toBeCloseTo(2, 1);
    const sonra = await tasanSatirlar();

    const yeni = sonra.filter((y) => !once.includes(y));
    expect(
      yeni.length,
      `zoom kartın üstüne ${yeni.length} satır fazladan boyadı (${yeni.join(",")})`,
    ).toBeLessThanOrEqual(1);
  });

  // 2 Eylül 2026 — kullanıcı: *"deneme rozeti hâlâ dışarı taşıyormuş. Her
  // kenardan denedim. Onun içeride kalması lazım. Header ve kenar
  // sınırlarının altına giriyor."*
  //
  // Sebep yeni bir hata DEĞİL, bilinçli bir tercihti: rozet katmanına
  // 14 px PAY bırakılmıştı ("kenardaki rozet kesilmesin"). O pay tam
  // olarak taşmanın kendisi. Kullanıcı kararı: rozet kartın İÇİNDE kalsın,
  // gerekirse kesilsin. Pay 0 ve kırpma kartın şeklini taşıyor.
  //
  // Ölçüm FARK ölçümü: başlıktaki skor kutucuklarının kenarlığı rozetin
  // renklerine yakın (yeşil #16A34A ↔ #1FA05C, kırmızı #DC2626 ↔ #E0483A).
  // Zoom öncesi ↔ sonrası karşılaştırılınca sabit olan her şey eleniyor.
  test('zoom: hamle rozeti kartın DIŞINA hiç taşmaz (her kenar)', async ({
    page,
  }) => {
    await oyunEkrani(page);
    // ⚠ KURULUM HESAPLA SEÇİLDİ, denemeyle değil. Rozet hücrenin sol
    // üstüne 14 px taşıyor; kartın dışına çıkması için hücrenin görünür
    // karenin TAM ÜST kenarında olması gerek. Tahtanın köşesine dayamak
    // YETMEZ (ilk sürüm öyleydi ve test yanlışlıkla geçti): ızgaranın
    // 10 px dolgusu 2×'te 20 px olup taşmayı yutuyor.
    //   rozet üstü = 2·(10 + satır·28) + öteleme − 14
    // En uç öteleme −366; satır 6 için: 20 + 336 − 366 − 14 = −24 px,
    // yani kartın 24 px ÜSTÜNDE. Kullanıcının gördüğü tam bu.
    await page.locator('[data-rack-tile="0"]').tap();
    const tas = await hucreKutusu(page, 6, 6);
    await dokun(page, tas.x + tas.width / 2, tas.y + tas.height / 2);
    await expect(page.locator('[data-move-badge]')).toBeVisible();

    const kart = (await page.locator('[data-board-viewport]').evaluate((el) => {
      const k = el.closest('.rounded-\\[18px\\]') as HTMLElement;
      const r = (k ?? el).getBoundingClientRect();
      return { x: r.x, y: r.y, width: r.width, height: r.height };
    })) as { x: number; y: number; width: number; height: number };

    /** Kartın DIŞINDA rozet renginde kaç piksel var. */
    async function disaridaki(): Promise<number> {
      const png = (await page.screenshot()).toString('base64');
      return page.evaluate(
        async ({ b64, kart }) => {
          const bmp = await createImageBitmap(
            await (await fetch(`data:image/png;base64,${b64}`)).blob(),
          );
          const c = document.createElement('canvas');
          c.width = bmp.width;
          c.height = bmp.height;
          c.getContext('2d')!.drawImage(bmp, 0, 0);
          const d = c.getContext('2d')!
            .getImageData(0, 0, c.width, c.height)
            .data;
          // Tolerans DAR (12): başlıktaki oyuncu kutucuklarının yeşil/kırmızı
          // kenarlığı geniş toleransta rozetle karışıyor (ölçüldü).
          const rozet = (i: number) =>
            (Math.abs(d[i] - 31) < 12 &&
              Math.abs(d[i + 1] - 160) < 12 &&
              Math.abs(d[i + 2] - 92) < 12) ||
            (Math.abs(d[i] - 224) < 12 &&
              Math.abs(d[i + 1] - 72) < 12 &&
              Math.abs(d[i + 2] - 58) < 12);
          let n = 0;
          for (let y = 0; y < c.height; y++) {
            for (let x = 0; x < c.width; x++) {
              const icerde =
                x >= kart.x &&
                x <= kart.x + kart.width &&
                y >= kart.y &&
                y <= kart.y + kart.height;
              if (!icerde && rozet((y * c.width + x) * 4)) n++;
            }
          }
          return n;
        },
        { b64: png, kart },
      );
    }

    // DİNLENME HÂLİ: rozet zaten kartın içinde ve KESİLMİYOR — payın
    // kaldırılması bu hâli bozmuyor (ızgaranın 10 px dolgusu rozetin
    // 1×'teki ≈7 px taşmasını yutuyor).
    // ⚠ `once` SIFIR DEĞİL ve olmamalı: geçersiz hamlede kartın ALTINDAKİ
    // "Kelime geçersiz" yazısı da rozetin kırmızısında (ölçüldü: 4 piksel).
    // İddia bu yüzden MUTLAK değil FARK — sabit olan her şey eleniyor.
    const once = await disaridaki();
    const durgun = (await page.locator('[data-move-badge]').boundingBox())!;
    expect(durgun.x).toBeGreaterThanOrEqual(kart.x);
    expect(durgun.y).toBeGreaterThanOrEqual(kart.y);

    // Zoom aç ve YUKARI kaydır (dikey öteleme en uca, −366): 6. satır
    // görünür karenin üst kenarına gelir.
    // Odak taşın KENDİSİ olamaz (ilk dokunuş taşı geri alır) — komşu boş
    // kare. Yatayda rozet görünür karenin İÇİNDE kalmalı, yoksa tamamen
    // kırpılıp test hiçbir şey kanıtlamaz (ölçüldü: x=−165'te 0 piksel).
    const b = await hucreKutusu(page, 9, 6);
    await ciftDokun(page, b.x + b.width / 2, b.y + b.height / 2);
    expect(await olcek(page)).toBeCloseTo(2, 1);
    for (let i = 0; i < 4; i++) {
      await kaydir(
        page,
        kart.x + kart.width * 0.5,
        kart.y + kart.height * 0.8,
        0,
        -kart.height,
      );
    }

    const sonra = await disaridaki();
    expect(
      sonra - once,
      `rozet kartın dışına ${sonra - once} piksel boyadı`,
    ).toBeLessThanOrEqual(0);
  });

  test('KENARDAN (kareler dışı) çift dokunuş da zoom açar', async ({ page }) => {
    await oyunEkrani(page);
    const vp = (await page.locator('[data-board-viewport]').boundingBox())!;
    const ilk = await hucreKutusu(page, 0, 0);
    // Görünür karenin İÇİ ama hücrelerin DIŞI: 10 px'lik çerçeve dolgusu.
    const x = vp.x + (ilk.x - vp.x) / 2;
    const y = ilk.y + ilk.height / 2;
    expect(x).toBeLessThan(ilk.x); // gerçekten hücre dışında
    await ciftDokun(page, x, y);
    expect(await olcek(page)).toBeCloseTo(2, 1);
  });

  test('ZOOM AÇIKKEN sürükle-bırak nişan alınan kareye iner', async ({ page }) => {
    await oyunEkrani(page);
    // Sol üst köşeye odaklı zoom (hedef hücre görünür kalsın).
    const k00 = await hucreKutusu(page, 0, 0);
    await ciftDokun(page, k00.x + 2, k00.y + 2);
    expect(await olcek(page)).toBeCloseTo(2, 1);

    // Zoom SONRASI konumlar — `boundingBox` transform'u yansıtır.
    const raf = (await page.locator('[data-rack-tile="0"]').boundingBox())!;
    const hedef = await hucreKutusu(page, 1, 1);
    const cdp = await page.context().newCDPSession(page);
    const nokta = (x: number, y: number) => [{ x, y }];
    await cdp.send('Input.dispatchTouchEvent', {
      type: 'touchStart',
      touchPoints: nokta(raf.x + raf.width / 2, raf.y + raf.height / 2),
    });
    await cdp.send('Input.dispatchTouchEvent', {
      type: 'touchMove',
      touchPoints: nokta(raf.x + raf.width / 2, raf.y - 40),
    });
    // Bırakma noktası 30 px KALDIRILIYOR (DRAG_LIFT) — parmak hedefin altına.
    await cdp.send('Input.dispatchTouchEvent', {
      type: 'touchMove',
      touchPoints: nokta(hedef.x + hedef.width / 2, hedef.y + hedef.height / 2 + 30),
    });
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
    await cdp.detach();

    // Asıl iddia: `elementFromPoint` transform'u kendisi çözdüğünden taş
    // NİŞAN ALINAN hücreye iner (portta bunun için ayrı geometri gerekmişti).
    expect(await doluMu(page, '1,1')).toBe(true);
  });

  test('hamle puanı rozeti kırpma katmanının DIŞINDA', async ({ page }) => {
    await oyunEkrani(page);
    await page.locator('[data-rack-tile="0"]').tap();
    const b = await hucreKutusu(page, 0, 0);
    await dokun(page, b.x + b.width / 2, b.y + b.height / 2);
    await expect(page.locator('[data-board-badge-layer]')).toHaveCount(1);

    // YAPISAL kanıt: rozet katmanı, kırpan görünür karenin İÇİNDE olmamalı
    // (portta bu hata cihazda görüldü: kenardaki rozetin bir yanı kesiliyor).
    const icerde = await page.evaluate(() => {
      const vp = document.querySelector('[data-board-viewport]');
      const badge = document.querySelector('[data-board-badge-layer]');
      return !!(vp && badge && vp.contains(badge));
    });
    expect(icerde).toBe(false);

    // Ve rozet gerçekten hücre alanının dışına taşıyor olmalı — aksi hâlde
    // bu test hiçbir şey kanıtlamazdı.
    const rozet = (await page.locator('[data-board-badge-layer] > div > div').boundingBox())!;
    expect(rozet.x).toBeLessThan(b.x);
  });
});

// ── "Oynayarak öğren" tanıtımı (7 Eylül 2026, kullanıcı isteği) ────────────
// İlk oyunda Hızlı Başlangıç PENCERESİ yerine raylı bir mini oyun açılıyor.
// Senaryonun kendisi (koordinatlar, kelimeler, puanlar) `npm run
// verify-tutorial-script` ile motorda kilitli; bu test TARAYICIDA uçtan uca
// koştuğunu gösterir: raylar tıklanabiliyor, dört sahne ilerliyor, vergi
// onayı çıkıyor, kapanış gerçek oyuna devrediyor.
//
// ⚠ Ekranda yazan puanlar da iddia ediliyor (+12, "6 × 2 = 12") — tanıtımın
// tek gerçek riski yanlış SAYI göstermek; doğrulayıcı senaryoyu Node'da,
// bu test aynı sayıların DOM'a düştüğünü ölçüyor.
test('Tanıtım: dört sahne oynanır, vergi onayı çıkar, gerçek oyun başlar', async ({ page }) => {
  test.setTimeout(120_000);
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await page.goto('/');
  await acYapayZeka(page);

  await page.getByText('OYUNU BAŞLAT').click();
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) {
    await devamButton.click();
  }

  // Açılış penceresi YOK (1 Ekim 2026, ROADMAP #41 karar 5) — 1. sahne
  // doğrudan açılır.
  await expect(page.getByRole('dialog', { name: 'Kelimeki Tanıtım Turu' })).toHaveCount(0);

  // Tanıtım ekranı: sahne sayacı + ilk sahnenin balonu.
  await expect(page.getByText('TANITIM · 1/4')).toBeVisible();
  await expect(page.locator('[data-coach]')).toContainText('Kendi köşenden başla.');

  const oyna = page.getByRole('main').getByRole('button', { name: 'Oyna', exact: true });
  // Rafta o sahnenin harfleri mavi halkayla işaretli (7 Eylül 2026, cihaz
  // testi sonrası): taş artık kareye dokununca KENDİLİĞİNDEN gelmiyor,
  // oyuncu onu raftan alıyor.
  const vurguluTas = page.locator('[data-rack-tile] div[style*="outline"]');

  /** Harfleri raftan alıp işaretli karelere koyar, sonra "Oyna"ya basar. */
  const sahneOyna = async (hucreler: [number, number][]) => {
    // Ray: hedef kareler kesikli çerçeveyle işaretli, rafta da tam o kadar
    // harf vurgulu.
    await expect(page.locator('[data-cell][style*="dashed"]')).toHaveCount(hucreler.length);
    await expect(vurguluTas).toHaveCount(hucreler.length);
    await expect(oyna).toBeDisabled();
    for (const [r, c] of hucreler) {
      // Vurgulular yan yana ve kelime sırasında (senaryonun garantisi,
      // `verify-tutorial-script` kilitliyor) — hep ilki sıradaki harftir.
      await vurguluTas.first().click();
      await page.locator(`[data-cell="${r},${c}"]`).click();
    }
    await expect(oyna).toBeEnabled();
    // Hamle tamamlanınca söz sırası OYNA balonunun: dersin balonu KAYBOLUR
    // (7 Eylül 2026, kullanıcı: iki balon aynı anda duruyordu).
    await expect(page.getByText("Hamleni tamamlamak için OYNA'ya bas")).toBeVisible();
    await expect(page.locator('[data-coach]')).toHaveCount(0);
    // ⚠ Balonun OKU gerçekten OYNA butonunu göstermeli (7 Eylül 2026 akşamı,
    // kullanıcı bildirdi: göstermiyordu). Kök sebep Tailwind sınıf sırasıydı
    // — kap `items-center` taşırken çağıranın `items-end`i sessizce
    // yutuluyordu, kuyruk balonun ortasında kalıp rafı işaret ediyordu.
    // Hiza artık satır içi stil; bu ölçüm geri alınmayı yakalar.
    const kuyruk = (await page.locator('[data-balon="sag"] [data-balon-kuyruk]')
      .boundingBox())!;
    const oynaKutu = (await oyna.boundingBox())!;
    const kuyrukMerkez = kuyruk.x + kuyruk.width / 2;
    expect(kuyrukMerkez).toBeGreaterThanOrEqual(oynaKutu.x);
    expect(kuyrukMerkez).toBeLessThanOrEqual(oynaKutu.x + oynaKutu.width);
    // ⚠ Balon MESAJ ŞERİDİNİ ÖRTMEZ (7 Eylül 2026 akşamı, kullanıcı:
    // *"zaten orada balon duruyor ve mesajlar görünmüyor"*). Balon artık
    // şeridi de kapsayan sarmalayıcının ÜSTÜNDE; kutular çakışmamalı.
    const balonKutu = (await page.locator('[data-balon="sag"]').boundingBox())!;
    const mesajKutu = (await page.locator('[data-mesaj]').boundingBox())!;
    expect(balonKutu.y + balonKutu.height).toBeLessThanOrEqual(mesajKutu.y + 1);
    await oyna.click();
  };

  // Raf balonu kullanıcının istediği cümleyi taşıyor.
  await expect(page.getByText('Şimdi BÜYÜ kelimesini taşı')).toBeVisible();

  // ⚠ ASIL İDDİA (cihaz testinden gelen şikâyet): harf SEÇİLMEDEN kareye
  // dokunmak taş getirmez. Öncesinde tahtaya dokunmak taşı kendiliğinden
  // koyuyordu ve kullanıcı bunu "gerçekçi değil" diye bildirdi.
  await page.locator('[data-cell="0,0"]').click();
  await expect(oyna).toBeDisabled();
  // Hiçbir taş konmadı: dört hedef de hâlâ işaretli (konan taş işareti siler).
  await expect(page.locator('[data-cell][style*="dashed"]')).toHaveCount(4);

  // 1. sahne — ev karesinden ilk kelime (BÜYÜ).
  await sahneOyna([[0, 0], [0, 1], [0, 2], [0, 3]]);
  await expect(page.getByText('İlk kelimen: +12 puan.')).toBeVisible();
  // Rakip oynadıktan SONRA balon çıkıyor ve 2,6 sn kalıyor (kullanıcı:
  // dizilirken çıkan balon "çok hızlı gidiyor"du).
  await expect(page.getByText('Rakip hamlesini yaptı')).toBeVisible({ timeout: 20_000 });
  await expect(page.getByText('TANITIM · 2/4')).toBeVisible({ timeout: 20_000 });

  // 2. sahne — bölge büyümesi (ÜZENGİ).
  await sahneOyna([[1, 3], [2, 3], [3, 3], [4, 3], [5, 3]]);
  await expect(page.getByText('TANITIM · 3/4')).toBeVisible({ timeout: 20_000 });

  // 3. sahne — merkez çarpanı (İNSAN). Ekrandaki sayı motordan geliyor.
  await sahneOyna([[5, 4], [5, 5], [5, 6], [5, 7]]);
  await expect(page.getByText('6 × 2 = 12 puan!')).toBeVisible();
  await expect(page.getByText('TANITIM · 4/4')).toBeVisible({ timeout: 20_000 });

  // 4. sahne — merkez X3 + rakibin sınırına değme (FES): iki taş üç kelime
  // birden kuruyor (FES ×3 · AF ×3 · NE ×2) ve hamle vergi ödüyor.
  await expect(page.locator('[data-coach]')).toContainText('Ortadaki kare üç katı!');
  await expect(page.locator('[data-cell][style*="dashed"]')).toHaveCount(2);
  await expect(vurguluTas).toHaveCount(2);
  await vurguluTas.first().click();
  await page.locator('[data-cell="6,6"]').click();
  await vurguluTas.first().click();
  await page.locator('[data-cell="6,7"]').click();
  // Hamle tamamlanınca OYNA'yı işaret eden balon çıkar, dersinki kaybolur.
  await expect(page.getByText("Hamleni tamamlamak için OYNA'ya bas")).toBeVisible();
  await expect(page.locator('[data-coach]')).toHaveCount(0);
  await oyna.click();
  const onay = page.getByLabel('Sınır ihlali onayı');
  await expect(onay).toBeVisible();
  // Vergi ÖNCESİ puan ve rakibe giden pay — ikisi de motordan geliyor.
  await expect(onay).toContainText('58');
  await expect(onay).toContainText('19');
  await onay.getByRole('button', { name: 'Oyna', exact: true }).click();

  // Kapanış kartı → gerçek oyun.
  const bitis = page.getByLabel('Tanıtım tamamlandı');
  await expect(bitis).toBeVisible({ timeout: 20_000 });
  await expect(bitis).toContainText('Hazırsın!');
  // Kapanış, dört sahnenin dersini tek stratejiye bağlıyor (bingo değil).
  await expect(bitis).toContainText('nereye koyduğun');
  await expect(bitis).toContainText('rakibin hareket alanını');
  // Yeni düzen (ROADMAP #41 karar 6): etiket, tanıtım skoru (senaryonun son
  // skoru), sıradaki oyun — Setup'taki seçim (misafir → Kolay, 2 kişi).
  await expect(bitis).toContainText(/tanıtım tamam · 4\/4/i);
  await expect(bitis).toContainText(/sıradaki: yapay zeka · kolay · 2 kişi/i);
  await bitis.getByRole('button', { name: 'Gerçek oyuna başla' }).click();

  // Gerçek oyun ekranı: tanıtımda olmayan kontroller burada var.
  await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeVisible();
  await expect(page.getByText('TANITIM ·')).toHaveCount(0);
  await expect(page.getByText('Bir şeyler ters gitti')).toHaveCount(0);
});

// Kapı (7 Eylül 2026, kullanıcı isteği): tanıtım YALNIZCA yeni gelene, bir
// kere. Yukarıdaki test "yeni gelen" yolunu oynuyor; bu test tersini
// kanıtlıyor — daha önce oynamış bir cihazda tanıtım HİÇ açılmamalı ve
// "OYUNU BAŞLAT" doğrudan gerçek oyuna girmeli.
//
// ⚠ Kapının tamamı dört sinyale birden bakıyor (cihaz bayrakları + devam
// eden oyun + hesap yaşı); tablosu `npm run verify-tutorial-script`te saf
// fonksiyon olarak koşuyor. Burada tarayıcıdaki UÇ davranış ölçülüyor.
test('Tanıtım kapısı: daha önce oynamış cihazda tanıtım açılmaz', async ({ page }) => {
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  // 7 Eylül 2026 öncesi sürümlerin yazdığı miras bayrak = "bu cihazda
  // zaten oynanmış". Mevcut oyuncunun tam olarak taşıdığı iz.
  await page.addInitScript(() => {
    try {
      localStorage.setItem('kelimeki:seen-quickstart', '1');
    } catch {
      // depolama kapalıysa kapı zaten "gösterme" tarafında
    }
  });
  await page.goto('/');
  await acYapayZeka(page);

  await page.getByText('OYUNU BAŞLAT').click();
  const devamButton = page
    .getByLabel('Giriş uyarısı')
    .getByRole('button', { name: 'Oyna', exact: true });
  if (await devamButton.isVisible().catch(() => false)) {
    await devamButton.click();
  }

  // Doğrudan gerçek oyun: tanıtımın sayacı/atla butonu YOK, oyun
  // kontrolleri VAR.
  await expect(page.getByRole('main').getByRole('button', { name: 'Pas Geç' })).toBeVisible();
  await expect(page.getByText('TANITIM ·')).toHaveCount(0);
  await expect(page.getByRole('button', { name: 'ATLA →' })).toHaveCount(0);
  await expect(page.getByText('Bir şeyler ters gitti')).toHaveCount(0);
});

// Tanıtımı TEKRAR oynatma (Onboarding Faz 3, 8 Eylül 2026): "Nasıl oynanır?"
// penceresinin en başındaki buton tanıtımı açar ve — kritik fark — kapanışta
// GERÇEK OYUN BAŞLAMAZ, Setup'a dönülür. Kadro yok, `startLocalGame`
// çağrılmıyor; bu testin asıl kilitlediği şey o.
//
// ⚠ Cihaz "daha önce oynamış" işaretiyle geliyor (miras quickstart bayrağı):
// böylece kapının kendiliğinden açtığı tanıtımla karışmaz — burada AÇILAN
// tanıtımın tek sebebi kullanıcının butona basması olabilir.
test('Faz 3: Yardım penceresinden tanıtım tekrar oynanır, oyun BAŞLAMAZ', async ({
  page,
}) => {
  page.on('dialog', (dialog) => dialog.accept());
  await donenKullanici(page);
  await page.addInitScript(() => {
    try {
      localStorage.setItem('kelimeki:seen-quickstart', '1');
    } catch {
      // depolama kapalıysa kapı zaten "gösterme" tarafında
    }
  });
  await page.goto('/');

  await page.getByRole('button', { name: 'Yardım', exact: true }).click();
  const tekrar = page.getByRole('button', { name: 'Tanıtım turunu oyna (1 dk)' });
  await expect(tekrar).toBeVisible();
  await tekrar.click();

  // Tanıtım açıldı: açılış penceresi YOK (ROADMAP #41 karar 5), sahne sayacı.
  await expect(page.getByText('TANITIM · 1/4')).toBeVisible();

  // Atla → Setup'a DÖNER (gerçek oyun başlamaz: "Pas Geç" yok, tahta yok).
  await page.getByRole('button', { name: 'ATLA →' }).click();
  await expect(page.locator('[data-setup-mod-karti="yapay-zeka"]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Pas Geç' })).toHaveCount(0);
  await expect(page.getByText('Bir şeyler ters gitti')).toHaveCount(0);
});

// Sürükleme (7 Eylül 2026, cihaz testi sonrası): tanıtımda taş artık raftan
// alınıyor ve GERÇEK oyundaki jestle tahtaya taşınabiliyor. Telefon
// ölçüsünde koşuyor — masaüstü 720 px'te raf ile tahtanın üst satırı aynı
// anda ekrana sığmıyor (ölçüldü: bırakma noktası eksi y'ye düşüyor).
test.describe('tanıtım sürükleme', () => {
  test.use({ hasTouch: true, isMobile: true, viewport: { width: 390, height: 844 } });

  test('Vurgulu harf raftan tahtaya SÜRÜKLENEBİLİR', async ({ page }) => {
    page.on('dialog', (dialog) => dialog.accept());
    await donenKullanici(page);
    await page.goto('/');
    await acYapayZeka(page);
    await page.getByText('OYUNU BAŞLAT').click();
    const devamButton = page
      .getByLabel('Giriş uyarısı')
      .getByRole('button', { name: 'Oyna', exact: true });
    if (await devamButton.isVisible().catch(() => false)) {
      await devamButton.click();
    }
    await expect(page.getByText('TANITIM · 1/4')).toBeVisible();

    const vurgulu = page.locator('[data-rack-tile] div[style*="outline"]').first();
    await vurgulu.scrollIntoViewIfNeeded();
    const kaynak = (await vurgulu.boundingBox())!;
    const hedef = (await page.locator('[data-cell="0,0"]').boundingBox())!;

    await page.mouse.move(kaynak.x + kaynak.width / 2, kaynak.y + kaynak.height / 2);
    await page.mouse.down();
    await page.mouse.move(hedef.x + hedef.width / 2, hedef.y + hedef.height / 2, { steps: 8 });
    // Parmağın altındaki kopya: jest gerçekten "taşıyor" gibi görünmeli.
    await expect(page.locator('[data-tutorial-ghost]')).toHaveCount(1);
    await page.mouse.up();

    // Taş kondu: dört hedeften biri işaretini kaybetti.
    await expect(page.locator('[data-cell][style*="dashed"]')).toHaveCount(3);
    await expect(page.locator('[data-tutorial-ghost]')).toHaveCount(0);
    // ⚠ Jestin ardından gelen compat click taşı GERİ ALMAMALI (hayalet tık
    // sınıfı — `swallowNextClick`). 350 ms, zoom testlerindeki payla aynı.
    await page.waitForTimeout(350);
    await expect(page.locator('[data-cell][style*="dashed"]')).toHaveCount(3);
    await expect(page.getByText('Bir şeyler ters gitti')).toHaveCount(0);
  });
});

// 4 Kasım 2026 — Hamle Avı: süre biterken parmak raftaki taşın ÜZERİNDEYSE hayalet taş asılı kalıyordu
// (kullanıcı canlıda bildirdi). `Rack`, `draggable` false olunca taşın pointerup/cancel dinleyicilerini söker;
// bırakma olayını kimse yakalamadığından `setGhost(null)` hiç çalışmıyordu.
test('Hamle Avı: süre biterken sürüklenen taş ASILI KALMAZ', async ({ page }) => {
  await donenKullanici(page);
  await oynamisKullanici(page);
  await page.addInitScript(() => {
    try {
      localStorage.setItem('kelimeki:hamle-avi:v1', JSON.stringify({ best: 0, seen: [], introHidden: true }));
    } catch {
      // depolama kapalıysa tanıtım açılır ve test düşer — o durum bu testin konusu değil
    }
  });
  await page.clock.install();
  await page.goto('/');
  await page.locator('[data-hamle-avi-buton]').click();
  // "Bir daha gösterme" işaretli olsa da oyun KENDİLİĞİNDEN başlamaz: Başla/Vazgeç kutusu çıkar (7 Aralık 2026).
  await page.locator('[data-hamle-avi-intro] button', { hasText: 'Başla' }).click({ timeout: 30_000 });
  await expect(page.locator('[data-hamle-avi-sure]')).toHaveText('3:00', { timeout: 30_000 });

  const tas = page.locator('[data-rack-tile="0"]');
  const kutu = await tas.boundingBox();
  if (!kutu) throw new Error('raf taşı bulunamadı');
  const x = kutu.x + kutu.width / 2;
  const y = kutu.y + kutu.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y - 150, { steps: 8 });
  await expect(page.locator('[data-hamle-avi-hayalet]')).toHaveCount(1);

  // Fare/parmak BASILI tutulurken süre biter.
  await page.clock.fastForward(181_000);
  await expect(page.locator('[data-hamle-avi-sonuc="missed"]')).toBeVisible();
  await expect(page.locator('[data-hamle-avi-hayalet]')).toHaveCount(0);
  await page.mouse.up();
  await expect(page.locator('[data-hamle-avi-hayalet]')).toHaveCount(0);
  // Bulunamayınca doğru hamle tahtada SİLİK taşlarla görünür (çözücü 50 ms sonra çalışır).
  await page.clock.fastForward(1_000);
  await expect(page.locator('[data-hamle-avi-ipucu]').first()).toBeVisible({ timeout: 30_000 });
});

// 15 Aralık 2026 — Harf Ağı (ROADMAP #57): açılış → boy seçimi → sürükleyerek kelime → sözlükte olmayan →
// BİTİR → sonuç (bulunan + kaçırılan, puan parantezde) → anlam penceresi → rekor cihaza yazıldı.
// Tahta rastgele: test tahtayı DOM'dan okuyup aynı çözücüyle (`solveBoard`) bir kelime ve yolunu bulur.
test('Harf Ağı: sürükleyerek kelime bul, bitir, sonuç ve rekor', async ({ page }) => {
  await donenKullanici(page);
  await oynamisKullanici(page);
  await page.goto('/');
  await page.locator('[data-harf-agi-buton]').click();
  const intro = page.locator('[data-harf-agi-intro]');
  await expect(intro).toBeVisible({ timeout: 30_000 });
  await expect(intro).toContainText('evler');
  await page.locator('[data-harf-agi-boy="5"]').click();
  await page.locator('[data-harf-agi-boy="4"]').click();
  await expect(page.locator('[data-harf-agi-boy="4"]')).toHaveAttribute('aria-checked', 'true');
  await page.locator('[data-harf-agi-basla]').click();
  await expect(page.locator('[data-harf-agi-sure]')).toHaveText(/^[45]:\d\d$/);

  const size: BoardSize = 4;
  const cells = page.locator('[data-harf-agi-hucre]');
  await expect(cells).toHaveCount(16);
  const letters = (await cells.allTextContents()).map((t) => t.trim());
  const ws = await preloadWordSet();
  const words = [...solveBoard(letters, size, ws)].sort((a, b) => a.length - b.length);
  expect(words.length).toBeGreaterThanOrEqual(40);
  const findPath = (w: string): number[] | null => {
    const ch = [...w];
    const go = (p: number[]): number[] | null => {
      if (p.length === ch.length) return p;
      for (let i = 0; i < letters.length; i++) {
        if (letters[i] === ch[p.length] && !p.includes(i) && (p.length === 0 || isAdjacent(p[p.length - 1], i, size))) {
          const r = go([...p, i]);
          if (r) return r;
        }
      }
      return null;
    };
    return go([]);
  };
  const drag = async (path: number[]) => {
    const center = async (i: number) => {
      const b = await cells.nth(i).boundingBox();
      if (!b) throw new Error('hücre yok');
      return [b.x + b.width / 2, b.y + b.height / 2] as const;
    };
    const [x0, y0] = await center(path[0]);
    await page.mouse.move(x0, y0);
    await page.mouse.down();
    for (const i of path.slice(1)) {
      const [x, y] = await center(i);
      await page.mouse.move(x, y, { steps: 6 });
    }
    await page.mouse.up();
  };

  const word = words[0];
  const p = findPath(word);
  expect(p).not.toBeNull();
  await drag(p!);
  const list = page.locator('[data-harf-agi-kelimeler]');
  await expect(list).toContainText(word);
  // Kelimeler harf sayısına göre gruplu; yalnızca BULUNAN uzunluğun satırı var (tahtada hangi uzunlukların
  // olduğu oyun sırasında ele verilmez).
  const satirlar = page.locator('[data-harf-agi-uzunluk]');
  await expect(satirlar).toHaveCount(1);
  await expect(satirlar).toHaveAttribute('data-harf-agi-uzunluk', String(Math.min(8, [...word].length)));
  await expect(page.locator('[data-harf-agi-puan]')).toContainText('1');
  // Aynı kelime ikinci kez sayılmaz.
  await drag(p!);
  await expect(page.getByText('Zaten buldun')).toBeVisible();

  await page.locator('[data-harf-agi-bitir]').click();
  await page.locator('[data-harf-agi-bitir-onay]').click();
  await expect(page.locator('[data-harf-agi-sonuc]')).toContainText('Tur bitti!');
  await expect(page.locator('[data-harf-agi-rekor]')).toBeVisible();
  await expect(page.locator('[data-harf-agi-kacirilan]')).toHaveCount(words.length - 1);
  await expect(list).toContainText(`kaçırdıkların (${words.length - 1})`);
  await page.locator(`[data-harf-agi-kelime="${word}"]`).first().click();
  await expect(page.getByRole('dialog')).toContainText(word);
  const saved = await page.evaluate(() => localStorage.getItem('kelimeki:harf-agi:v1'));
  expect(JSON.parse(saved ?? '{}').best?.['4']?.score).toBe(1);
});

// `sifre.kelimeki.com` (bkz. src/utils/passwordHost.ts): web'den istenen şifre
// sıfırlama linkinin sayfası. Gerçek token CI'da yok; kilitlenen şey adresin
// karşılamayı/oyunu DEĞİL şifre sayfasını açması ve linksiz gelene yol göstermesi.
test('Şifre adresi karşılama yerine sıfırlama sayfasını açar', async ({ page }) => {
  await page.goto('http://sifre.localhost:5173/');
  await expect(page.getByText('Bu bağlantı geçersiz ya da süresi dolmuş', { exact: false })).toBeVisible();
  await expect(page.locator('#karsilama')).toHaveCount(0);
});

// Supabase izinli adresle birebir karşılaştırıyor: sondaki `/` düşerse link
// sessizce kelimeki.com'a döner ve uygulaması kurulu telefonda form açılmaz.
test('Şifre sıfırlama linki canlıda şifre adresine, başka yerde kendi köküne döner', () => {
  expect(passwordResetRedirect('https://kelimeki.com')).toBe('https://sifre.kelimeki.com/');
  expect(passwordResetRedirect('http://localhost:5173')).toBe('http://localhost:5173');
});
