---
paths:
  - ".github/workflows/**"
  - "tests/**"
  - "mobile/app/test/**"
  - "mobile/app/integration_test/**"
  - "mobile/app/test_driver/**"
---

# CI iş akışları ve `tests/` — tam metin

> 18 Aralık 2026'da kök `CLAUDE.md`'den BİREBİR taşındı (boyut bütçesi; kanarya testi: yola bağlı kural, `paths:` listesindeki bir dosya OKUNUNCA yüklenir). Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.

⚠ **Web CI mobil testleri de koşuyor** (`.github/workflows/web-ci.yml` →
`parite` işi, 2 Eylül 2026). Sebep: mobil testlerin bir bölümü web KAYNAK
dosyalarını okuyor (`readRepoFile`; ör. `layout_parity_test.dart`
`GameOver.tsx`teki `w-[29px]` sınıfından sayı çekiyor), yani saf bir web
değişikliği bir mobil testi düşürebiliyor. Bu bir kez gerçekleşti ve `main`
kırmızıya döndü. **Mobil testlere `mobile/` dışından yeni bir dosya
okutursan** o yolun `web-ci.yml`in `paths` listesinde karşılığı olduğundan
emin ol.

⚠ **Üçüncü bir mobil iş akışı var ve o BİLEREK ayrı duruyor:**
`.github/workflows/ios-screenshots.yml` (9 Eylül 2026) mağaza ekran
görüntülerini GERÇEK iOS simülatöründe üretir (`mobile/app/integration_test/`
+ `test_driver/`). `mobile-build.yml`'e eklenmedi çünkü o dosyanın `paths`
listesi her dokunuşta tam bir macOS+Android derlemesi tetikliyor. Karar ve
ölçümler: `marketing/app-store/ekran-goruntuleri-ve-derleme.md` §13 (18 Ara 2026'da `console-formlari.md`'den taşındı; orada işaretçi var).
⚠ **Bu iş akışına bir "yönelim/manzara ölçümü" işi EKLEME** — denendi ve
elendi (10 Eylül 2026): simülatör döndürülemiyor, iOS'un kendi hatası
`UISceneErrorDomain Code=101`. Çoklu göreve açık bir iPad uygulamasında
`setPreferredOrientations` iki yönde de geçersiz; ölçümü kuran tek şey
`tester.view.physicalSize`, o da platformdan bağımsız →
`mobile/app/test/ipad_layout_test.dart` (Linux, saniyeler).

`tests/` altında üç spec var: `smoke.spec.ts` (kritik yol) ve
`text-scale.spec.ts` + `text-scale-normal.spec.ts` (yazı ölçeği; ikisi ayrı
dosya çünkü `--blink-settings` `launchOptions`ta ve Playwright onu DOSYA
düzeyinde istiyor — `describe` içinde kullanılamıyor). Ortak kurulum
`tests/gameOverFixture.ts`'te (`.spec.ts` değil, `testMatch` onu toplamaz).
