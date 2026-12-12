import type { Page } from '@playwright/test';

// Setup ANA SAYFASI (12 Aralık 2026): açılışta yalnızca dört kart var; "OYUNU
// BAŞLAT", Zorluk, "Devam Eden Oyun" gibi şeyler kartların açtığı ALT EKRANLARDA.
// `page.goto('/')`dan hemen sonra bir YZ formuna/listesine dokunan test bu
// yardımcıyla önce "Yapay Zekaya Karşı Oyna" ekranını açar. (`.spec.ts` değil:
// `testMatch` toplamaz — `gameOverFixture.ts` ile aynı gerekçe.)
export async function acYapayZeka(page: Page): Promise<void> {
  await page.locator('[data-setup-mod-karti="yapay-zeka"]').click();
}

export async function acArkadas(page: Page): Promise<void> {
  await page.locator('[data-setup-mod-karti="arkadas"]').click();
}
