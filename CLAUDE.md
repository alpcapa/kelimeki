# Kelimeki — Claude Code Rehberi

## Proje Nedir?

Türkçe kelime oyunu. 13×13 tahtada köşe bölgeleriyle oynanan özgün bir mekanik. React + TypeScript, Vite ile build edilir, Vercel'e deploy edilir. Backend opsiyonel — Supabase env değişkenleri yoksa uygulama tamamen offline çalışır.

## Tech Stack

- **UI:** React 18 + TypeScript
- **Build:** Vite 5
- **Stil:** Tailwind CSS (nömorfik tasarım dili)
- **Backend (opsiyonel):** Supabase (auth, lider tablosu, istatistik, kelime anlamları)
- **Deploy:** Vercel

## Komutlar

```bash
npm run build   # TypeScript derleme + üretim build
npm run dev     # Geliştirme sunucusu
npm run preview # Üretim derlemesini yerelde önizle
npm run lint    # tsc --noEmit (ayrı bir ESLint kurulumu yok)
npm run test    # Playwright duman testleri (tests/*.spec.ts)
npm run generate-golden-vectors  # Flutter portu parite fixture'ları (bkz. "Flutter / Mobil Port")
npm run generate-meanings-db     # Flutter portu için meanings.json → SQLite asset'i
npm run generate-demo-board-dart # Karşılama tahtası → portun intro ekranı için demo_board_data.dart
npm run verify-cloud-save-mirror # Bulut kaydı offline karar mantığı (saf fonksiyon kontrolleri)
npm run verify-draft-rescue      # Iskalanan dokunuşun en yakın taslak taşına yönlendirilmesi
npm run verify-swap-invariants   # Taş değiştirme: taslak taşlar yok olmuyor + senkron rafı yeniden sıralarsa seçim düşüyor + torbada kalandan fazla taş değiştirilemiyor
npm run verify-live-draft        # Canlı oyunda TASLAK kuralı (5 Kas 2026): rakip oynayınca/ekrandan çıkıp girince kalır; YALNIZCA hücre çakışması ya da raf uyuşmazlığı atar (`liveDraft.ts` + `SYNC_ONLINE_STATE`; port ikizi `live_draft_test` + core `testLiveDraft`)
npm run verify-edge-engine-parity # Motorun ÜÇÜNCÜ kopyası (supabase/functions/_game/) src/'den ayrışmadı mı — play-ai-turn onu kullanıyor
npm run verify-game-list-order   # Liste sıralaması: "sıra bende" artan ↔ "sıra rakipte" azalan, null en sona
npm run verify-recent-game-avatars # "Son Oynananlar" avatar çözümü: eşleme OYUNLA sınırlı mı (yanlış yüz koruması)
npm run verify-rematch-slots     # Rövanş kadrosu: ilk koltuk çağıran, YZ'ler sonda (create_online_game kısıtları)
npm run verify-head-to-head      # Kafa kafaya oran çubuğu: üç dilim TAM 100 eder mi (kümülatif yuvarlama)
npm run verify-fetch-my-games    # Oyun geçmişi: ağ hatası ↔ boş liste ayrımı (sahte Supabase ucu)
npm run verify-device-labels     # Admin cihaz AĞACI (Platform ▸ Marka ▸ Model ▸ Sürüm): model KODU → marka öneki + marka×sürüm çaprazı (canlıdan alınmış gerçek kodlar)
npm run verify-admin-groups      # Admin AÇILIR tabloları: `?ref=` → kanal öneki (fbi Facebook DEĞİL) + (platform, sürüm) ağacı ve sürümün SAYISAL sıralaması
npm run verify-league-tiers      # k-lig kademe/ödül tablosu: migration SQL'i ↔ leagueRank.ts
npm run verify-beyin-ligi        # Beyin Ligi giriş eşiği: `beyin_ligi_siralama` SQL'i ↔ beyinLigi.ts (↔ beyin_ligi.dart)
npm run verify-own-row-pin       # k-lig listelerinde sabit "senin sıran" satırı: satır YÜKLÜ ama görünmüyorsa gösterilir (ownRowPin.ts ↔ own_row_pin.dart)
npm run verify-league-points     # k-lig PUAN tablosu (seviyeye göre): league_points_for SQL ↔ leaguePoints.ts ↔ league_points.dart
npm run verify-sql-engine-parity # motorun DÖRDÜNCÜ (SQL) kopyası ↔ src/ sabitleri ve hata metinleri
npm run simulate-ai-levels       # YZ↔YZ kadran ölçümü (ROADMAP #23): üretimin findAIMoves+pickTopMove çiftiyle "en iyi N'den rastgele" ↔ Normal; `-- --oyun 200 --n 2,3,4`
npm run generate-hamle-avi-bank # Hamle Avı pozisyon bankası (`src/data/hamleAviBank.json`, ~1000 pozisyon, ~50 dk) — `-- --n 1000 --tohum 1`
npm run verify-hamle-avi         # Hamle Avı: seri/rekor kuralları + tekrar yok + BANKA TAZELİĞİ (örnekler motorla yeniden çözülür; puan/vergi kuralı değişirse düşer)
npm run measure-hamle-avi       # "Hamle Avı" fizibilite ölçümü: N rastgele pozisyonda vergi DAHİL 1./2./3. puan açıklığı + çözücü süresi + reducer doğrulaması (`-- --n 50 --tohum 1 --json yol`); motora dokunmaz
npm run generate-initial-main-view-golden # Giriş sekmesi kuralı: web→port davranış golden'ı (CI tazeliği zorluyor)
npm run verify-live-games-load    # Canlı oyun listesi: düşen istek sessizce tekrarlanır (boş liste sanılmaz) — ağ hatası VE geçici sunucu hatası (504/503/502/408); 500 ve 429 bilerek DIŞARIDA
npm run verify-random-games     # Rastgele Oyuncu: kurucu/kabul eden oyun yalnız Devam Edenler'e (dört kova), açık koltuk YZ sanılmaz, ilan rozetleri ŞİŞİRMEZ, esnek kadro kuralları
npm run verify-shared-realtime    # Canlı oyun aboneliği: üç çağıran → TEK Realtime kanalı (sunucu maliyeti çarpanı)
npm run verify-tutorial-script   # "Oynayarak öğren" tanıtımı: senaryo GERÇEK motorda oynatılır (ekrandaki puanlar dahil)
npm run verify-demo-board        # Karşılama katmanındaki tanıtım tahtaları + ilk ekran kesiti sözlüğe karşı doğrulanır
npm run verify-remaining-tiles   # "Kalan Taşlar" dökümü ↔ oyun sonu raf düşümü değişmezi
npm run check-doc-size           # doküman boyutu bütçesi (bkz. "Doküman Boyutu Bütçesi")
npm run verify-draft-rescue      # ıskalanan dokunuşun en yakın taslak taşına yönlendirilmesi
npm run verify-hook-order        # React hook sırası: erken `return` altında hook YOK (React #300 kapısı)
npm run verify-error-reporting   # istemci hata telemetrisi: ne kaydedilir/kaydedilmez, tekrar bastırma, hız sınırı
npm run verify-error-messages    # kullanıcıya gösterilen hata metni: ham makine çıktısı (504 gövdesi, SQLSTATE dökümü) ekrana DÜŞMÜYOR mu
npm run verify-auth-user-identity # oturum kimliği: aynı içerik → aynı nesne + `null` olay DEPOYA sorulmadan çıkış sayılmaz + KAYNAK TARAMASI (hiçbir effect bağımlılığı bare `user` değil — port'un `AccountScope` değişmezi)
npm run verify-sw-update-loop    # service worker güncellemesi: yeniden yükleme DÖNGÜSÜ kapısı (derleme değişmediyse ikinci kez yükleme YOK) + çağrı yerinin kaynak taraması
npm run verify-chunk-reload     # eski derlemeden kalan sayfa: silinmiş JS parçası (`text/html` MIME hatası) → TEK kendiliğinden yeniden yükleme; döngü sınırı derleme kimliğiyle `localStorage`da (`utils/chunkReload.ts`)
npm run verify-invite-queue      # davet kuyruğu: token RPC'den ÖNCE alınıyor mu (çift çağrı) + geçici arızada geri konuyor mu + ÇİFT YOL duruyor mu
npm run verify-store-badges      # mağaza rozetleri + Smart App Banner (app-id tek kaynak `storeLinks.ts`): sıra/yükseklik/clear space/`?ref=` taşıma — kuralların tam listesi `docs/decisions/marketing-assets.md` → "verify-store-badges neyi kilitler"
npm run verify-push-payload      # FCM yükünün ŞEKLİ: çakıştırma etiketi doğru seviyede mi, önekler çakışıyor mu + iOS rozeti (`aps.badge`) ve sürüm kapısı (`ROZET_ILK_SURUM`)
npm run verify-away-return       # "uzun aradan sonra öne dönüş = ekrana yeniden giriş" eşiği
npm run verify-chat-read         # Canlı sohbetin okundu kararı: sunucu ↔ cihaz damgasının büyüğü, bilinmeyen sunucuya tohum YAZILMAZ
npm run verify-funnel-events     # Huni v2: eski cihaz → `mevcut`, İstanbul günü, gizlilik metni bayrağı + olay listesi ↔ migration SQL'i
npm run verify-web-journey       # Web ziyaretçi yolculuğu (admin → "Ziyaretçi Yolculuğu"): misafir/üye kapısı, adım tekrarı + adım listesi ↔ migration SQL'i + anonim cihaz kodu (UUID değilse gönderilmez)
npm run augment-dictionary       # Sözlüğe elle madde ekleme (GTS'siz — bkz. "Sözlüğe Kelime/Anlam Ekleme")
npm run build:dict               # Sözlüğün TAM üretimi — 100 MB'lık GTS kaynağını ister
npm run generate-logo-paths      # LogoMark.tsx + portun logo_mark_data.dart'ını birlikte üretir
npm run generate-klig-paths      # KLigMark.tsx + portun klig_mark_data.dart'ını birlikte üretir
npm run generate-icons           # favicon / app icon (public/) — og-image DEĞİL
npm run generate-og-image        # public/og-image.png (sosyal paylaşım kartı)
npm run generate-play-assets     # Play mağaza ikonu (512) + öne çıkan görsel (1024×500) + Promotional content kartı (1920×1080, metinsiz)
npm run generate-meta-teaser    # Meta teaser kampanyası Aşama 1 görselleri (3 kanca × feed/story; `npm run build` ÖNCE) — marketing/meta-reklam/kampanya-teaser-ekim-2026.md
npm run generate-store-header    # marketing/store/ — mağaza başlık görseli (4096×2304, ≤1 MB)
npm run preview-store-frames     # App Store karelerinin YEREL önizlemesi (iPhone + iPad, ~14 sn, Linux) — mağazaya giden set yine CI'ın
# Öteki pazarlama üreticileri (generate-reel, generate-fb-cover) bu listede
# DEĞİL, kendi kararlarıyla birlikte docs/decisions/marketing-assets.md'de.
```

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
ölçümler: `marketing/app-store/console-formlari.md` §13.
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

**`npm run test` neyi kapsıyor, neyi kapsamıyor:** `tests/smoke.spec.ts` kapsamlı bir test paketi DEĞİL — "uygulama açılıyor, 2 kişilik bir oyun başlatılabiliyor, YZ hamle yapıyor, bilinmeyen bir path SPA fallback'iyle açılıyor" düzeyinde bir kritik-yol kontrolü. Buraya kadar hatasız gelmek reducer/YZ/skor/bölge hesaplama zincirinin ucuna kadar çalıştığı ve `ErrorBoundary`'nin devreye girmediği anlamına geliyor.

Projenin geri kalanının çok büyük bölümü (Canlı oyun, mesajlaşma, e-posta bildirimleri, admin paneli) **yapısı gereği otomatik test edilemiyor**: iki ayrı gerçek oturum, gerçek gelen kutusu ve gerçek Supabase Auth gerektiriyor. Bunlar için elle koşulan kontrol listesi ayrı bir dosyada: **`TESTING.md`** (admin paneli kontrolleri **`docs/testing-admin.md`**'de, tarihli regresyon turları **`docs/testing-turlari.md`**'de). Yeni bir Canlı oyun/mesajlaşma/e-posta özelliği eklendiğinde o listeyi de güncelle — `CLAUDE.md`/`README.md` senkron kontrolüyle aynı refleks.

## İlk Oyun: Tanıtım Ekranı (7 Eylül 2026)

İlk oyunda Hızlı Başlangıç PENCERESİ açılmaz; yerine raylı, 60 saniyelik bir
mini oyun gelir (`TutorialGame` + `utils/tutorialScript.ts`). Aynı kural
kümesine bağlı üç yüzey daha var: **eğitim balonları** (`pickOnboardingHint` —
1 Ekim 2026'dan beri SIRA: menü → anlam → zoom → hamleler → torba → mesaj,
birer kez, 2. turdan sonra 4'er tur arayla; **+ SIRAYA GİRMEYEN `joker`**, 25 Kasım
2026: torba boş + sırası gelenin rafında joker → rafa çapalı, 7 sn, iki cümle),
**tekrar oynama** (`TUTORIAL_REPLAY_CTA`, yalnızca Setup'tan açılan pencerede)
ve **oyun sonu kutlaması** (`pickFirstWinCelebration`). Dördünün de kararı
`utils/onboarding.ts`'te SAF FONKSİYON — koşula bileşen içinde karar verme.

**Dört değişmez:**

1. **Tanıtım motora DOKUNMAZ.** Yeni reducer action'ı ya da yeni `GameState`
   alanı YOK; senaryo mevcut `PLACE_TILE`/`PLAY` ile sürülür. Motorun dört
   kopyası olduğu için bu bilinçli bir sınır.
2. **Tanıtım bir "oyun" DEĞİLDİR.** Kendi `useReducer`'ı var; kayıt, bulut
   kaydı, `logGameStart`, `games` satırı, k-lig, istatistik ve terk-edilme
   cezası ÇALIŞMAZ. Gerçek oyun tanıtım kapanınca başlar.
3. **Senaryoyu, metni, ipucu sırasını/tavanını ya da motorun puan/vergi/
   çarpan kuralını değiştiren `npm run verify-tutorial-script` koşar** —
   tanıtım EKRANDA puan yazıyor, kural değişince metin sessizce bayatlar.
4. **Port ikizi AYNI PR'da:** `mobile/app/lib/src/ui/tutorial/*` +
   `util/onboarding.dart`. `tutorial_parity_test.dart` web kaynağını OKUR
   (metin/sayı/koordinat/süre ayrışırsa web CI'ın `parite` işi düşer),
   `tutorial_script_test.dart` senaryoyu Dart motorunda oynatır.

⚠ **Kapı tek bayrağa bakmaz** — *"sadece yeni gelenlere bir kere"*
(kullanıcı isteği): `shouldShowTutorial` dört sinyali birden okur ve
varsayılan GÖSTERME tarafındadır.

Sahneler, kapanış penceresi, kapının dört sinyali, ipucu metinleri/sırası,
ölçüm (`tutorial_events`) ve tuzaklar: `docs/decisions/onboarding.md`.

## Çalışma İlkesi: Önce Etki Analizi, Sonra Doküman Senkronu

Kullanıcı isteği (6 Ağustos 2026, **projenin tamamı için** — web, backend,
mobil port, hepsi): *"yapılacak her geliştirmenin etkilemesi muhtemel
yerleri iyi analiz etmek gerekiyor"* ve *"her tamamladığın işten sonra
ilgili dosyaları kontrol edip güncellemeyi unutma"*.

Bu bir nezaket kuralı değil; bu kodtabanının somut deneyimi. Aşağıdaki
bölümlerin ÇOĞU aslında bu iki adımın atlanmasıyla doğmuş hataların
kaydı — "rozet zinciri yukarı takip edilmedi" (bkz. `CountBadge`),
"filtrelerin hepsi okunmadan 'zaten eler' denildi" (bkz.
`check_invite_expiry`), "iki istemci aynı satıra yazarken sıra garanti
sanıldı" (bkz. `local_game_saves` yarışı), "README kelime sayısı koddan
koptu" (bkz. "Belgeleri Güncel Tutma").

**İŞE BAŞLAMADAN ÖNCE — üç soru:**

1. **Bu kodun ikinci bir okuyucusu/yazarı var mı?** Aynı tabloya yazan
   öteki istemci (web ↔ mobil!), aynı JSON'u ayrıştıran öteki taraf, aynı
   üreticiden beslenen ikinci dosya, aynı fixture'a bakan testler.
2. **Değiştirdiğim şey bir ZİNCİRİN halkası mı?** Bir sayaç/rozet/filtre
   ise onu KAPSAYAN her seviye de güncellenmeli; bir filtre ise aynı veriyi
   eleyen TÜM filtreler tek tek okunmalı ("şu zaten eler" varsayımı bu
   projede iki kez yanlış çıktı).
3. **Derleyicinin göremeyeceği hangi değişmeze dokunuyorum?** Türkçe dil
   kuralı (`trUpper`/`trLower`/`trCompare`), migration senkronu, Edge
   Function `verify_jwt`, golden vector paritesi, üretilmiş dosyalar
   (logo/k-lig/meanings.db/words_tr.txt), Terms/Privacy kapsamı.

**İŞ BİTTİĞİNDE — `git status` oku ve dokunduğun her alanın eşini güncelle:**

| Dokunduğun yer | Aynı PR'da güncellenecek |
|---|---|
| Yeni dosya/component/hook, klasör yapısı, somut rakamlar | `CLAUDE.md` + `README.md` ("Belgeleri Güncel Tutma") |
| `src/game/`, `src/utils/` motor dosyaları | `npm run generate-golden-vectors` + Dart core testleri |
| Motorun **DÖRDÜNCÜ** kopyası: `supabase/migrations/`'deki `_km_*` fonksiyonları (`submit_move` hamleyi kendi hesaplıyor) | `src/`'deki kural değişirse SQL aynası da ELLE güncellenmeli. **`npm run verify-sql-engine-parity` sabitleri ve hata metinlerini kilitler** (CI'da); davranış paritesi ayrı kanıtlandı (2.641 gerçek hamle yeniden oynatıldı) ve `move_shadow_diffs` tablosu sürekli ölçüyor |
| Motorun **ÜÇÜNCÜ** kopyası: `supabase/functions/_game/` (`ai.ts`/`validator.ts`/`board.ts`/`constants.ts`/`types.ts`/`turkish.ts`/`tiles.ts`/`random.ts`) | `src/`'deki eşi değişirse ELLE kopyala **ve** `play-ai-turn`'ü yeniden deploy et. **`npm run verify-edge-engine-parity` bu ayrışmayı yakalar** (CI'da koşuyor) — golden vector'lar GÖREMEZ (yalnızca web↔port'u kanıtlar), derleyici de göremez (`tsconfig.json` yalnızca `src`'i içeriyor). Kapı 5 Eylül 2026'da, iki motor değişikliği (YZ köşe açılışı · bölge "iletken hücre" kuralı) buraya hiç işlenmediği ve aylarca CANLIDA kaldığı için eklendi |
| `src/data/meanings.json` | `npm run generate-meanings-db` |
| k-lig PUAN formülü (`league_points_for` SQL · `leaguePoints.ts` · `league_points.dart`) | Üçü birlikte + `npm run verify-league-points` (CI'da). Sunucuda formülü ASLA inline `case` olarak yeniden yazma — 6 Eylül 2026'ya kadar BEŞ kopyaydı (biri yalnızca canlıdan görülebiliyordu), betik altıncısını yakalar |
| `LogoMark`/`KLigMark` | `npm run generate-logo-paths` / `generate-klig-paths` (ikisi de web+Dart yazar) |
| Canlı oyun / mesajlaşma / e-posta özelliği | `TESTING.md` (elle koşulan liste) |
| Bir sayacı/rozeti besleyen alan (`PendingLiveGameCounts` gibi) | Rozet zincirinin HER seviyesi: alt sekme → üst sekme → uygulama ikonu (`useAppIconBadge`) → giriş varsayılanı (`decideInitialMainView`). Yeni alan bunlara GİRMELİ Mİ, ayrıca karar ver — "bekleyen iş" ile "haber" aynı şey değil (3 Eylül 2026) |
| `mobile/app/` — sunucuya/platforma dokunan bir şey | `mobile/TESTING.md` (cihazda koşulan ÖZELLİK listesi; arkadaşlık/Canlı oyun için `mobile/docs/testing-arkadaslar-canli.md`, tarihli etkileşim/görünüm turları için `mobile/docs/testing-ux-turlari.md`, sunucuya düşen telemetri/huni satırları için `mobile/docs/testing-olcum.md`, k-lig için `mobile/docs/testing-klig.md`) |
| `mobile/app/` ya da `mobile/kelimeki_core/` altında HERHANGİ bir dosya | `ROADMAP.md` → "Sıradaki sürüme binecekler" tablosuna bir satır — **kendi PR'ını da say**; bu tablo DÖRT kez eksik yakalandı ve bir kez sürümü bir gün geciktirdi. Refleks: `git log --oneline <mağazadaki-paketin-commiti>..origin/main -- mobile/app mobile/kelimeki_core` |
| Konsol/CI KURULUMU (secret girildi, depo açıldı, token üretildi, sözleşme imzalandı) | İlgili `console-formlari.md`'nin **durum tablosu**. Dokümanlar neyin GEREKTİĞİNİ yazar; neyin YAPILDIĞINI yazan bir yer yoksa her oturum aynı soruyu baştan sorar (9 Eylül 2026'da yaşandı: bir gün önce açılmış depo kullanıcıya tekrar soruldu). Değerler gizli, **durum değil** |
| Migration | Canlıya uygula + doğrula + `list_migrations` ile dosya adını eşleştir |
| Migration bir tablo YARATIYOR | Aynı migration'da `grant` (30 Ekim 2026'dan sonra Supabase otomatik vermiyor; istemciler tabloları doğrudan okuyor) |
| Migration bir kolonu **nullable** yapıyor (ya da FK'yi `cascade`→`set null` çeviriyor) | `database.types.ts` **ve** portun `fromJson`'ı — bu bir SÖZLEŞME değişikliği (bkz. `docs/decisions/account-deletion.md` → "SET NULL'ın bedeli") |
| Yeni kullanıcı verisi ya da görünürlük değişikliği | `TermsModal`/`PrivacyModal` |
| Tanıtım senaryosu (`src/utils/tutorialScript.ts`), `TutorialGame.tsx`in metin/süreleri, `utils/onboarding.ts`in kapısı **ya da bağlamsal ipucu metinleri/sırası/tavanı** ya da motorun puan/vergi/çarpan kuralı | `npm run verify-tutorial-script` (CI'da) — tanıtım EKRANDA puan yazıyor, kural değişince metin sessizce bayatlar. **Port ikizi AYNI PR'da:** `mobile/app/lib/src/ui/tutorial/*` + `util/onboarding.dart`; `tutorial_parity_test.dart` web kaynağını okur (metin/sayı ayrışırsa web CI'ın `parite` işi düşer), `tutorial_script_test.dart` senaryoyu Dart motorunda oynatır |
| `src/lib/pwa.ts` — güncelleme/yeniden yükleme yolu | `npm run verify-sw-update-loop` (CI'da). ⚠ **Sayfayı yeniden yükleyen her kod, yüklemeler ARASINDA bir sınır taşımak zorunda:** modül içindeki bir bayrak (`applyUpdate = null` gibi) yalnızca tek bir sayfa ömrü içinde çalışır, `reload` o ömrü bitirdiği için döngüyü HİÇ görmez. 19 Eylül 2026'da ana ekrandan açılan iOS PWA'sı sonsuz döngüye girdi ve arıza ÜÇ tur boyunca auth katmanında arandı. Sınır `sessionStorage` + derleme kimliğinde (`utils/swUpdate.ts`) |
| `src/utils/chunkReload.ts` / `ErrorBoundary` / `boot.tsx`in `vite:preloadError` dinleyicisi — silinmiş JS parçasında yeniden yükleme | `npm run verify-chunk-reload` (CI'da). ⚠ **`swUpdate.ts` ile AYNI sözleşme:** yeniden yükleme yapan her yol sınırını yüklemeler ARASINDA (`localStorage` + derleme kimliği) taşımak zorunda; yeniden yükleme tetiklenirse hata raporlanMAZ (gürültü), bastırılırsa raporlanır. Vaka (10 Ara 2026, canlı `client_errors`): `App-DejT__Az.js` silinmişti, Vercel `200 text/html` dönüyordu. Ayrıntı: `docs/decisions/pwa-and-android.md` |
| Oturuma bağlı YENİ bir `useEffect` | Bağımlılık **`user?.id`** olmalı, `user` NESNESİ ASLA — port'un yazılı değişmezi (`mobile/app/lib/src/auth/account_scope.dart`, PORT_BRIEF §7). Supabase her auth olayında taze bir `User` nesnesi verir; nesneye bağlanan effect bir olayı tam bir veri turuna çevirir. 19 Eylül 2026'da 20 effect birden ihlal ediyordu ve uygulama saniyede ~19 istek atıyordu. Kapı: `npm run verify-auth-user-identity` (kaynak taraması, CI'da) |
| Kullanıcıya hata metni gösteren YENİ bir `catch` | `friendlyErrorMessage` (`utils/errorMessage.ts` ↔ `util/error_message.dart`) — ham `err.message` EKRANA BASMA. 13 Eylül 2026'da ham bir 504 gövdesi (`{"message":"Gateway Timeout"}`) giriş penceresinde göründü, üstelik App Store ekran kaydı çekilirken. Kapılar: `npm run verify-error-messages` (CI'da) + `error_message_parity_test.dart`. ⚠ Supabase hatasını yeniden fırlatırken `code`'u DÜŞÜRME (`rethrowSupabase`, `api.ts`) — "sunucunun Türkçe reddi" (P0001) ile "makine hatası" ayrımı ona dayanıyor. Admin paneli bilerek dışarıda |
| `logGameFinish` (`src/lib/api.ts`) | Port ikizi `mobile/app/lib/src/data/games_api.dart` — iki istemci AYNI tabloya (`game_finishes`) yazıyor, biri bir alanı atlarsa admin panelinde o platform sessizce "Diğer"e düşer. Port yarısı (`platform` alanı) 25 Eylül 2026'da `main`'e girdi (#565); mağazadaki 1.1.0 (665) paketinde YOK, sahaya bir sonraki paketle iner |
| `App.tsx`'teki joker/mesaj/raf desenleri | `OnlineGameScreen.tsx` (ikisi deseni paylaşıyor) |
| `Setup.tsx`'in "devam eden oyun" kartı | `LiveGamesTab.tsx`'in aktif oyun kartı — ikisi AYNI düzeni paylaşıyor ve kullanıcı onları iki sekmede yan yana görüyor (2 Eylül 2026: biri düzeltilip öteki unutuldu, kart ayrıştı; port ikizi `ui/devam_eden_govde.dart`) |
| Bir Dart↔Kotlin/Swift MethodChannel adı ya da bildirim kanalı kimliği | Parite testi (`notification_*_parity_test.dart`) — derleyici görmez, uyuşmazlık SESSİZ arızadır |
| `register_push_token` gibi bir RPC'ye parametre EKLEME | Eski imzayı `drop` et, `create or replace` YETMEZ — iki imza yan yana kalır ve eski istemcinin çağrısı "function is not unique" (42725) verir |
| Bir RPC'nin **dönüş tipini** değiştirme (`returns table`a sütun ekleme) | `create or replace` YETMEZ → `drop` + `create`. ⚠ **Sonra `proacl`i OKU** (`select proacl from pg_proc where proname = …`) ve merge ÖNCESİYLE karşılaştır: Supabase yeni fonksiyona varsayılan olarak **`anon`a da execute veriyor** ve `revoke ... from public` doğrudan verilmiş bir grant'i DÜŞÜRMEZ — 16 Eylül 2026'da `admin_list_members`te canlıda ölçüldü, `anon` geri gelmişti. `security definer` / `search_path` / grant'lerin tamamı da drop ile düşer, ELLE geri kur |
| `mobile/` DIŞINDA bir dosya (port işi sırasında) | kök `CLAUDE.md`/`README.md` — port dokümanı TEK BAŞINA yetmez |
| `ROADMAP.md`'deki bir madde/faz KAPANDI (✅ · YAPILDI · CANLIDA · SAHADA) | Aynı PR'da `docs/decisions/roadmap-arsiv.md`'ye TAŞI — ROADMAP yalnızca AÇIK maddeleri tutar. Başlığı/numarayı/satırları değiştirme (atıflar kırılır); dosyanın kendi kuralıydı, uygulanmayınca %45'i kapanmış işe döndü (2 Eylül 2026) |

⚠ **Her iş ve KARAR aynı turda repoya yazılır — kod değişmese bile**
(29 Eylül 2026, kullanıcı: *"tüm yapılan işler yazılmalı ki sürekli güncel
kalalım"*). Oturumlar birbirini GÖRMEZ, ortak hafıza yalnızca repo. Sohbette
verilen karar ya da repo dışında yapılan iş (Ads Manager, konsol, mağaza,
Supabase paneli) ilgili kütüğe/durum tablosuna, yoksa `ROADMAP.md`'ye tarihli
bir satır olur; "sonra yazarım" yok. Vaka: Meta'da `kare` reklamı bir oturumda
kapatıldı, yazılmadı, ertesi oturum kullanıcıya "kapalı görünüyor, siz mi
kapattınız?" diye sordu.

Mobil portun kendi (daha ayrıntılı, Dart'a özgü) sürümü: `mobile/CLAUDE.md`,
"Etki Analizi" ve "Parça Bitirme Kontrol Listesi" bölümleri — orada tek
komutluk bir grep taraması da var.

## Bağımlılık Sınıfı — `dependencies` = TARAYICIYA GİDEN

Yeni bir paket eklerken sınıfı "kim import ediyor" sorusuyla seç: `src/`
altındaki bir dosya import ediyorsa `dependencies`, yalnızca `scripts/` /
`tests/` / build yapılandırması kullanıyorsa `devDependencies`. **Bir
scriptin çağırdığı CLI de bir bağımlılıktır** — transitif olarak "zaten var"
olması onu bildirmemek için gerekçe değil.

Temizlik geçişinde (5 Eylül 2026) iki yönde de ihlal bulundu ve düzeltildi:
üç `@fontsource/*` paketi `dependencies`'teydi ama `src/`'de hiç import
edilmiyordu (fontlar repoda duruyor, bkz. "Font Yükleme Stratejisi";
paketlere yalnızca derleme-zamanı görsel üreticileri erişiyor), buna karşılık
14 npm script'in çağırdığı `esbuild` hiç bildirilmemişti. Ölçümler:
`docs/decisions/roadmap-arsiv-cilt-1.md` → "Temizlik geçişi".

## Git / Branch Kuralı

- Branch adı: `claude/<kısa-açıklama>` formatı
- Her feature/fix ayrı branch → PR → main'e merge
- Main'e merge = Vercel otomatik deploy tetiklenir

⚠ **"Merge et" denince, MERGE MOBİL DERLEMEYİ TETİKLİYORSA ÖNCE UYAR**
(12 Eylül 2026, kullanıcı isteği: *"merge et dediğimde mobil tetiklenecekse
uyar önce"*). Merge, PR'ın yapmadığı şeyi yapar: `main`'e mobil bir dosya
girdiği anda `mobile-build.yml` **yayınlar** — `mobile-latest`teki
`.aab`/`.apk` EZİLİR (mağazaya gidecek paket artık indirilemez), Appetize
tazelenir ve **TestFlight'a yeni bir build yüklenir**. Yani merge yalnızca
kodu birleştirmiyor, SÜRÜM DURUMUNU değiştiriyor.

**Merge'den önce koş ve sonucu SÖYLE:**

```
git diff --name-only origin/main...HEAD \
  | grep -E '^(mobile/|\.github/workflows/mobile-build\.yml)' \
  | grep -vE '^mobile/docs/|\.md$'
```
⚠ İki aşamalı, çünkü `grep -E` negatif lookahead DESTEKLEMEZ — tek satırlık
`(?!docs/)` denemesi *"warning: ? at start of expression"* verip **hiçbir
şey eşleştirmiyor**, yani uyarı sessizce hiç çıkmaz (denendi, 12 Eylül
2026). Elemeyi ikinci `grep -v` yapıyor.

⚠ **COMMIT'TEN SONRA koş.** `origin/main...HEAD` yalnızca COMMIT'LENMİŞ
farkı görür; çalışma ağacında duran (henüz `git add`lenmemiş) mobil bir
değişiklik bu komuta GÖRÜNMEZ ve sonuç yanlışlıkla "eşleşme: 0" çıkar —
yani uyarı yine sessizce kaybolur. 12 Eylül 2026'da tam bu sırayla koşuldu
ve boş liste döndü; o turda gerçekten mobil değişiklik yoktu, ama olsaydı
yakalanmayacaktı. **Sağlama:** komut dosya adlarını da bassın; hiç dosya
basmıyorsa ölçtüğün şey diff DEĞİL, boşluktur — önce commit'le, sonra
tekrar koş. (En sağlamı PR'ın kendi dosya listesi üzerinden bakmak.)

Eşleşme varsa uyarı tek cümle: *"Bu merge mobil derlemeyi tetikler →
`mobile-latest` ezilecek ve TestFlight'a yeni build gidecek; sürüm senkronu
(`mobile/docs/surumler.md` → 'SÜRÜM SENKRONU') buna göre güncellenmeli."*
Eşleşme yoksa merge sürüm durumuna DOKUNMAZ, uyarıya gerek yok.

⚠ Tetikleyici `mobile/**`; `mobile/**.md` ve `mobile/docs/**` HARİÇ, artı
`mobile-build.yml`in kendisi DAHİL. Kök `CLAUDE.md`/`README.md`/`docs/` gibi
depo kökündeki dosyalar tetiklemez.

**Mobil sürüm TRENİ — HER PAZARTESİ (1 Ekim 2026, kullanıcı kararı; ilk kesim
12 Ekim; 25 Eylül–1 Ekim arası 2 haftaydı, iş azalınca 2 haftaya dönülebilir).** `mobile/` (docs/`.md` hariç) dokunan bir iş, acil
değilse, **taslak PR** olarak açılır (`[Sonraki sürüm] …`) ve MERGE EDİLMEZ;
hepsi kesim günü birlikte merge edilir. Web+port birlikte değişiyorsa iki PR'a
böl, web yarısı hemen gider. Acil istisnanın tanımı, takvim ve ilk kesim:
`mobile/docs/surumler.md` → "SÜRÜM TRENİ".

**Bir dal PR'sız BIRAKILMAZ (4 Eylül 2026, kullanıcı isteği).** Oturum
biterken dalda iş varsa iki seçenek vardır: PR aç, ya da dalı sil. Üçüncü
seçenek — "dursun, sonra bakarız" — bu depoda İKİ gerçek işi kaybetti:
`origin`'de duran sekiz eski `claude/*` dalı tarandığında, ikisinin `main`'e
HİÇ girmemiş iş taşıdığı görüldü (mağaza başlık görseli üreticisi, 22
Ağustos; ve kullanıcının bildirdiği bir hatanın web+port düzeltmesi, 21
Ağustos). İkisi de iki hafta boyunca kayıptı ve yalnızca dal temizliği
sırasında, tesadüfen bulundu. Kurtarma bedeli ayrıca düz bir cherry-pick
değildi: `main` o arada ilerlediğinden ikisi de elle uyarlandı (PR #441).
Bir dalı bilerek açık bırakıyorsan nedenini ve sıradaki adımı `ROADMAP.md`'ye
yaz — dalın kendisi bir hatırlatıcı DEĞİL, kimse ona bakmıyor.

⚠ **"Bu dal merge edilmiş mi?" sorusunu commit sayısıyla cevaplama.** Depo
**squash** merge ediyor (commit'ler `main`'de ayrı SHA olarak GÖRÜNMEZ),
oturumun klonu sığ olabiliyor (`git fetch --unshallow`), ve Türkçe metinde
`grep` harf duyarlı (İ/ı için `trUpper`/`trLower` refleksi). `git cherry` de
tek başına yetmez. Doğrusu: commit'in getirdiği İÇERİĞİ `main`'de ara. Üç
tuzağın tam tablosu ve vakası: `docs/decisions/supabase-ops.md`.

⚠ **Dal silme:** ajan `workflow_dispatch`i (dal temizliği,
`ios-screenshots.yml`…) kendisi başlatabilir (1 Ekim 2026'dan beri). Sıra
değişmez: önce `dry_run` AÇIK, listeyi kullanıcıya göster, onay gelince
KAPALI ile tekrar — silme geri alınamaz. Yetkinin geçmişi:
`docs/decisions/supabase-ops.md` → "Dal silme yetkisi".

## Belgeleri Güncel Tutma

Anlamlı bir değişiklik yapıldığında (yeni dosya/component/util/hook, klasör yapısı değişikliği, sözlük kelime sayısı gibi somut rakamlar, migration/akış değişikliği vb.) **standart olarak** hem bu dosyayı (`CLAUDE.md`) hem de `README.md`'yi kontrol et ve gerekiyorsa aynı PR'da güncelle — özellikle "Klasör Yapısı" (burada) ve "Proje Yapısı" (`README.md`) ağaçları, ve `README.md`'deki kelime sayısı gibi rakamlar zamanla koddan kopabiliyor (23 Temmuz 2026'da fark edildi: README hâlâ eski **92.503** kelime rakamını taşıyordu, gerçek liste sonradan yapılan çok-sözcüklü madde temizlikleriyle ~64 bine düşmüştü; ayrıca `ErrorBoundary`/`PlayerBadge`/`useModalA11y`/`useOnlineStatus`/`gameStorage`/`gameSync`/`feedbackSync`/`onboarding`/`ranking`/`visitTracking` gibi dosyalar hiç listeye girmemişti). Bu bir "fırsat bulunca yapılır" işi değil — migration senkron kontrolü (aşağıda, "Migration'lar" bölümü) gibi asıl işin bir parçası say.

## Deploy Doğrulaması — "düzelttim" ≠ "canlıda"

Kullanıcı isteği (15 Ağustos 2026): *"bu yaşanan deploy sorunlarını kalıcı
olarak çözecek bir sistem geliştir"*. O gün aynı hata İKİ KEZ tekrarlandı:
düzeltme yazıldı, testler yeşildi, kullanıcı **BAYAT bir derlemeyi** test
edip "düzelmemiş" dedi. Kural (Parça 19: *"'deploy oldu mu?' kontrolü
teşhisin parçasıdır"*) zaten vardı ve yine atlandı — bu yüzden çözüm bir
kural değil bir MEKANİZMA: derleme kimliği artık ürünün İÇİNDE.

| Yüzey | Nereden | Ne zaman |
|---|---|---|
| `kelimeki.com` | Vercel | `main`'e her merge |
| `alpcapa.github.io/kelimeki` (Flutter test ortamı) | Actions `mobile-build.yml` → Pages | YALNIZCA `main`'e push **ve** `mobile/**` değiştiyse |
| Supabase (migration / Edge Function) | MCP ile doğrudan | Anında — dal/merge ile İLGİSİZ |

**Feature dalındaki bir commit sitede ASLA görünmez**; PR açmak da yetmez
(workflow PR'da bilerek yayınlamıyor). Üçüncü satır tersine bir tuzak:
sunucu değişikliği anında canlıdır, yani istemci düzeltmesi henüz yokken
sunucu davranışı değişmiş olabilir.

**Derleme kimliği:** web'de `<meta name="kelimeki-build">` +
`window.__KELIMEKI_BUILD__` (`vite.config.ts`, Vercel
`VERCEL_GIT_COMMIT_SHA`; yerelde `yerel`) — görünmez, çünkü normal
kullanıcıya sha göstermenin anlamı yok, devtools/`view-source` yeter.
Mobilde GÖRÜNÜR karşılığı Setup teşhis satırındaki `Derleme a1b2c3d · …`
(`mobile/app/lib/src/config/env.dart`, CI `--dart-define` ile veriyor).
**Bir düzeltmenin kullanıcıda görüneceğini söylemeden önce o sha'yı iste
ya da ekran görüntüsünden oku** — eşleşmiyorsa tartışılacak bir hata yok,
deploy bekleniyor demektir. **Web'de sha'yı ajan KENDİ okur** (2 Eylül
2026'da ölçüldü, ajan vekili üzerinden) — deploy doğrulamasının en kesin
yolu, kullanıcıdan ekran görüntüsü beklemeye gerek YOK:
```
curl -s https://kelimeki.com/ | grep kelimeki-build
kelimeki-build" content="ea0a1c8"
```
⚠ `WebFetch` bunu YAPAMAZ (içeriği markdown'a çevirir, `<meta>` etiketini
göstermez) ve Flutter/Pages yüzeyi için kanıtlanmadı. Ayrıntı (bu oturumun
gözlem sınırı, merge sonrası dal hijyeni, PR'da CI koşmazsa ne yapılacağı):
`mobile/CLAUDE.md` → "Deploy Doğrulaması".

⚠ **`main`'e merge YAYIN GARANTİSİ DEĞİL — Vercel bir commit'i sessizce
atlayabiliyor** (4 Eylül 2026'da ölçüldü: merge yeşildi, dağıtım listesinde
o commit için HİÇ satır yoktu, üretim 30+ dakika bir öncekinde kaldı; hata
mesajı yok, düşen iş yok). **Tek kanıt sha** — `curl` ile OKU.

**Kurtarma:** dalın Preview'ını Production'a yükselt (squash merge'te ağaç
aynı; bedeli: sayfa DALIN sha'sını bildirir). ⚠ **Günlük kota 100
deployment (Hobby)** — dolunca merge yayına çıkmaz, Redeploy 402 alır
(pencere KAYAN 24 saat — 20-30 dk sonra tekrar dene). `vercel.json` → `ignoreCommand` (`scripts/vercel-ignore-build.mjs`):
yalnızca `*.md`/`docs/`/`mobile/`/`marketing/`/`supabase/`/`tests/`/
`.github/`/`.claude/` değiştiren push DERLENMEZ — siteye giren bir dosyayı
bu klasörlere koyma. Ayrıntı: `docs/decisions/supabase-ops.md` → "Vercel'in
atladığı commit" + "Vercel günlük dağıtım kotası".

## Flutter / Mobil Port (`mobile/`)

5 Ağustos 2026'da başladı — iOS+Android için Flutter portu. **Tüm port
kararları/yapısı AYRI bir rehberde: `mobile/CLAUDE.md`** (bu dosyayla aynı
"anlamlı değişiklikte aynı PR'da güncelle" disiplinine tabidir). Web tarafını
ilgilendiren iki kanca:

- **Motor dosyalarına dokunan her PR golden vector'ları yeniden üretmeli:**
  `src/game/` ya da `src/utils/`'ın kural dosyaları (validator, ai, board,
  bag, ranking, leaguePoints, turkish, random, tiles, gameReducer, constants,
  types) değişirse `npm run generate-golden-vectors` koşulup
  `mobile/kelimeki_core` Dart testleri (`dart run test/run_all.dart`) aynı
  PR'da geçirilmeli — Dart motoru web motorunun birebir kopyası, parite bu
  fixture'larla kanıtlanıyor. Ayrıntı: `mobile/CLAUDE.md`, "Golden Vector İş
  Akışı".
- **`src/data/meanings.json` değişirse `npm run generate-meanings-db`
  koşulmalı:** Flutter portu anlamları JSON olarak DEĞİL, build-time'da
  üretilen bir SQLite asset'i olarak taşıyor (mobilde 6.5 MB JSON parse
  etmemek için) — script `mobile/app/assets/dictionary/meanings.db`'yi
  yeniden üretir. Web tarafı bu değişiklikten hiç etkilenmiyor, hâlâ
  `src/data/meanings.ts` üzerinden JSON'u kendisi yüklüyor. Ayrıntı:
  `mobile/CLAUDE.md`, "Üst Düzey Kararlar" #4.
- **Marka (wordmark) üreticileri iki tarafı birden yazar:** `npm run
  generate-logo-paths` ve `npm run generate-klig-paths`, web bileşenlerinin
  (`LogoMark.tsx`/`KLigMark.tsx`) yanında Flutter portunun path verisini de
  (`mobile/app/lib/src/ui/game/logo_mark_data.dart`,
  `mobile/app/lib/src/ui/score/klig_mark_data.dart`) üretir — logo/marka
  değişirse tek komut yeter, elle senkron YOK.
- **Play Store imzalama `mobile/` DIŞINDA da dosya değiştirdi (22 Ağustos
  2026):** `.github/workflows/mobile-build.yml`'in `android` işi artık `.apk`
  yanında imzalı bir `.aab` da üretiyor (Play `.apk` kabul etmiyor). Adım
  `ANDROID_KEYSTORE_BASE64` secret'ı yokken sessizce atlanıyor, yani bu
  değişiklik mevcut Appetize/web akışlarını HİÇ etkilemiyor. **24 Ağustos
  2026'da aynı adım `.aab`'yi `mobile-latest` prerelease'ine de yüklemeye
  başladı** — öncesinde paket yalnızca artefakttı, yani indirmek için GitHub
  oturumu + zip açma gerekiyordu (iPad'den yükleyen için `.apk`nın çözülmüş
  probleminin aynısı). Karar/ölçüm/tuzaklar (özellikle: keystore repoya
  girmez, Play App Signing'e kaydolma zorunluluğu ve `assetlinks.json`'a
  HANGİ parmak izinin gireceği): `mobile/CLAUDE.md` → "Play Store İmzalama
  ve `.aab`". Play Console'a girilecek formların cevap kağıdı (Data safety
  eşlemesi dahil): `marketing/play-store/console-formlari.md`; **iOS ikizi**
  (App Store Connect formları, DSA trader kararı, gönderim kapıları):
  `marketing/app-store/console-formlari.md`.
- **`src/utils/random.ts`'teki `setRandomSource()`** yalnızca bu fixture
  üreticisi için var — üretim kodu hiç çağırmaz, davranış değişmedi
  (varsayılan `Math.random`).


## Doküman Boyutu Bütçesi — `npm run check-doc-size`

Kullanıcı isteği (24 Ağustos 2026): *"md dosyalarının büyümesinden dolayı
sürekli hata alıyor ve senin işlerin takılıyordu. Dosyaları böldük ve
düzeldi. Bundan sonra tekrar aynı şeyin yaşanmaması için gerekli kontrolleri
koyup ona göre zamanında önlem alalım."*

Ders aynı gün İKİ kez alındı ve ikincisi belirleyici: bölmek sorunu
çözmedi, YER DEĞİŞTİRDİ. Yani "bir gün fark ederiz" işe yaramıyor, ölçüm
otomatik olmak zorunda. Vaka: bölme günlüğü.

`npm run check-doc-size` (bağımlılıksız node betiği) repodaki her `.md`
dosyasını ölçüp üç sınıfa ayırır — çünkü maliyetleri farklı:

| Sınıf | Ne | Uyarı / Sınır |
|---|---|---|
| **auto** | Her turda bağlama YÜKLENİR: `CLAUDE.md`, `mobile/CLAUDE.md` | 80 KB / **120 KB** |
| **active** | BAŞTAN SONA okunur ve büyümeye devam eder: `TESTING*`, `README`, `ROADMAP` | 120 KB / **200 KB** |
| **reference** | Yalnızca GREP'lenir: `docs/decisions/*`, `mobile/docs/parca-log*` | 260 KB / **400 KB** (15 Eyl 2026'da 200/300'den yükseltildi — aşağı bkz.) |
| **frozen** | Dondurulmuş arşiv; okuması opt-in, tek kural BÜYÜMEMESİ | kendi tavanı |

**Sınır aşılınca ne yapılır** (betik zaten yazdırıyor):
- **auto** → tarihli "neden böyle" anlatılarını `docs/decisions/*.md` ya da
  `mobile/docs/*.md`'ye taşı; burada yalnızca HER YERDE geçerli kural/
  değişmez kalsın.
- **active** → bir bölüm sınırından kes. Kesme noktası boyut değil İÇERİĞİN
  TÜRÜ olsun (tek oturum ↔ iki oturum, normal kullanıcı ↔ admin — örnek:
  `TESTING.md` → `docs/testing-admin.md`).
- **reference** → **önce BÖLME.** Bu dosyalar grep'leniyor, baştan sona
  okunmuyor; bölmek çoğu zaman baytı yer değiştirmekten ibaret. Sırayla:
  (1) bayat/aşılmış anlatıyı buda, (2) hâlâ büyükse bir **cilt** dondur
  (`FROZEN` listesi, örnek `mobile/docs/parca-log*.md`).
- **frozen** → arşive yazılmış demektir; girişi AKTİF cilde taşı.

⚠ **Bölme refleksi yalnızca baştan sona OKUNAN dosyalar için** — bir dosya
uyarı bandına girdiğinde ilk soru *"nasıl bölerim"* DEĞİL, ***"bunu baştan
sona okuyan var mı?"*** (`reference` sınıfının 29 Ağustos 2026'da neden
eklendiği, bölmenin bu repoda ödenmiş bedeli: bölme günlüğü).

**CI'da koşuyor:** `.github/workflows/docs-size.yml`, yalnızca `**/*.md`
değiştiğinde. `npm install` ve derleme YOK (saniyeler) — bu repoda
"yalnızca doküman değişikliği ücretsizdir" kuralı bilerek korunuyor.

⚠ **Uyarı bandındaki dosyayı bir sonraki dokunuşunda böl.** Uyarı, sınıra
çarpmadan önce hareket etme fırsatıdır; biriktirilirse kontrolün anlamı
kalmaz.

⚠ **İKİNCİ bir ölçü var: EN BÜYÜK BÖLÜM (15 Eylül 2026).** `reference`
sınıfında dosya boyutu VEKİL bir sayıdır — kimse baştan sona okumaz, grep
bir bölüme düşürür ve okunan o bölümdür. Betik bu yüzden her `reference`
dosyasının en büyük **yaprak bölümünü** de ölçüyor ve **40 KB**'ı aşanı
yazdırıyor. Bu bir UYARI, kapı DEĞİL (CI'ı düşürseydi ilgisiz her PR'ı bir
doküman ameliyatına rehin alırdı) ve **ilacı bölmek değil, bloğa ALT BAŞLIK
koymak** — dosya aynı kalır, grep'in düştüğü parça küçülür.

Bölüm ölçüsü `##`'den `######`'ya kadar HER seviyede kesiyor (kod çiti
içindeki `# ...` başlık sayılmaz) — grep seni en yakın başlıktan sonraki
parçaya bırakır, o başlık hangi seviyede olursa olsun. **Ders, yeni bir ölçü
eklerken: ölçünün kestiği şey ile reçetenin değiştirdiği şey AYNI olmalı;**
değilse kontrol bir iş emri değil sabit bir gürültü üretir ve gürültü
okunmaz. Bandın 260/400'e çıkarılması, ilk (yalnızca `##` kesen) sürümün
sekiz dosyalık gürültü duvarına dönüşmesi ve düzeltmenin ölçümleri: bölme
günlüğü.

⚠ **Alt sınır da var:** betik 0 baytlık her `.md`'yi ve tabanının altına
düşen altı baştan sona okunan dosyayı (`ROADMAP`, iki `CLAUDE`, `README`,
iki `TESTING`) da düşürür — bir dosyanın BOŞALMASI da bir arıza.

**Bölme günlüğü — hangi dosya ne zaman, hangi kuralla bölündü:**
`docs/decisions/doc-size-history.md` (26 Ağustos'ta beş dosyanın birden
boşaltılması, 3 Eylül `mobile/TESTING.md`, 4 Eylül `mobile/CLAUDE.md`,
7 Eylül `TESTING.md`). Örnekler oradan okunur; buradaki kural yeter.

**Her kesme noktası boyut değil, İÇERİĞİN TÜRÜ:** kural ↔ anlatı, tek
oturum ↔ iki oturum, normal kullanıcı ↔ admin. Hiçbir satır
değiştirilmez, bölüm numaraları korunur — atıflar kırılmasın diye.

## Oturum Hijyeni — yeni oturum ÖNERİSİ ajanın işi (3 Eylül 2026)

Kullanıcı isteği, sözleri birebir: *"Bana gerektiğinde yeni session önerisi
yap"*. Gerekçe aynı gün yaşandı: tek bir oturum "avatar boyutu → APK →
canlıda çökme" zincirini taşıdı, birkaç kez sıkıştırma (compaction) yedi.
Sıkıştırma repoyu etkilemez, ama erken turların ÖLÇÜMLERİ özete iner.

**Kullanıcıdan beklenmiyor — bunu ben söyleyeceğim.** Bir iş kapandığında
(merge edildi, doğrulandı) ve sıradaki iş ONDAN BAĞIMSIZSA, tek cümlelik bir
öneri: *"Bu iş kapandı; sıradakine `/clear` ile temiz bir oturumda başlamak
daha verimli olur."*

| Öner | ÖNERME |
|---|---|
| İş kapandı + sıradaki konu ilgisiz | Zincir sürüyor: teşhis → düzeltme → PR → merge → doğrulama |
| Oturumda zaten sıkıştırma olduysa ve yeni bir konuya geçiliyorsa | Kullanıcı bir hata bildirmiş ve bağlam DEĞERLİ (bugünkü React #300 turu: eski turların kararları teşhisi hızlandırdı) |
| Çok okuma gerektiren bir tur başlıyorsa (cihaz testi turu, doküman bölme, sözlük işi) | Yalnızca "uzun sürdü" diye — süre değil KONU DEĞİŞİMİ ölçüt |

⚠ **Öneriyle birlikte devir notunu da ver:** dal adı, açık PR numarası,
bekleyen iş. Yeni oturum repoyu okuyabilir ama bu üçünü tahmin edemez.

⚠ **DEVİR NOTU KISA OLUR — en fazla 5-6 madde işareti, tablo/başlık YOK**
(12 Eylül 2026, kullanıcı: *"Kısa devir notu, yine hikaye yazmışsın. Bir
daha yapma."*). Notun işi yeni oturumu **konumlandırmak**, ona dosyayı
özetlemek değil: sıradaki iş + nerede kaldığı + varsa TEK tehlike. Gerekçe,
ölçüm, tarihçe ve "nerede ne var" tablosu zaten repoda — devir notunda
tekrar edilirse hem uzun hem bayat olur. Ayrıntı gerekiyorsa notta dosya
adı yeter.

## Karar Kayıtları (`docs/decisions/`) — geçmiş, arşivlenmiş

Bu dosya artık **yaşayan bir indeks**: mimari, komutlar, klasör yapısı,
oyun kuralları ve asla ihlal edilmemesi gereken değişmezleri tutar. Tarihli
"neden böyle yapıldı" anlatıları/post-mortem'ler — Karşılama Katmanı,
Admin Paneli, Canlı Oyun/Arkadaşlık, Mesajlaşma, k-lig, Reklam görselleri,
Hukuki sayfalar, SEO, Telemetri, Bileşen notları, dokunmatik/hover hata
sınıfları, PWA/Android notları, sözlük işlemleri, ürün fikir listesi —
**`docs/decisions/*.md`** altına taşındı (24 Ağustos 2026, context split).

**Neden:** bu dosya context penceresini her turda ~200K token dolduruyordu
ve oturumlar sürekli "autocompact thrashing" ile kesiliyordu. Tarihçe
gerçek/değerli (proje aynı hatayı iki kez yapmıyor çünkü burada yazılı),
ama HER TURDA hazır bulunması gerekmiyor — yalnızca o alanda çalışırken.

**Bir konuda çalışırken ilgili dosyayı OKU** (aşağıdaki tablo), koddaki
"bkz. CLAUDE.md, 'X bölümü'" gibi atıflar artık o dosyaların içinde arıyor
olabilir — atıf bulunamazsa önce buradaki tabloya bak.

| Konu | Dosya |
|---|---|
| Onboarding — "Oynayarak öğren" tanıtımı (senaryo, raylar, yalıtım, doğrulayıcı) + **"İlk Oyun: Tanıtım Ekranı" bölümünün tamamı** (15 Eyl 2026'da buraya taşındı: sahneler, karşılama penceresi, kapının dört sinyali, ipucu metinleri/sırası/tavanı, `tutorial_events` ölçümü, port ikizi) | `docs/decisions/onboarding.md` |
| Karşılama katmanı (`/`, landing/) — statik SEO sayfası, kapı script'i, tanıtım tahtası | `docs/decisions/landing-page.md` |
| Bileşen post-mortem'leri — **hesap/kimlik** (RemainingTilesModal, GameOver, CountBadge, UserMenu, RelationIcons, AuthModal, AccountSettingsModal, avatar) | `docs/decisions/components-account.md` |
| Bileşen post-mortem'leri — **skor/k-lig** (ScoreCard, k-lig rebrand'i, Leaderboard) | `docs/decisions/components-score.md` |
| Bileşen post-mortem'leri — **oyun ekranı/kabuk** (Setup, PlayerAvatarRow, LandscapeHint, AddToHomeScreen/AppStoreStrip, useAppIconBadge, Board, GameHeader, HelpModal, LogoMark, useModalA11y, TermsModal/PrivacyModal) + port dalı teslim dersi | `docs/decisions/components.md` |
| Dokunmatik/hover hata sınıfları (ghost click, drag threshold, sticky hover) + iOS Safari form zoom post-mortem'i + **tahta yakınlaştırması ve joker düzenleme yolunun tam kaydı** (15 Eyl 2026'da `CLAUDE.md`'den taşındı) | `docs/decisions/touch-ux-bugs.md` |
| PWA servis çalışanı / Android uyumluluğu | `docs/decisions/pwa-and-android.md` |
| Sözlüğe kelime/anlam ekleme prosedürü + kelime listesi code-splitting | `docs/decisions/dictionary.md` |
| Admin paneli (tüm sekmeler, rozet zinciri, büyüme grafikleri, kaynak hunisi, retention) | `docs/decisions/admin-panel.md` |
| **Oyun kurallarının "neden böyle" kayıtları** (iletken hücre vakası, vergi terminolojisi, logo'nun "Çık" modalı) — kuralların KENDİSİ bu dosyada, gerekçeleri orada | `docs/decisions/game-rules.md` |
| k-lig ödül & rütbe sistemi + **Beyin Ligi** (OHP alt ligi, 2 Eki 2026) | `docs/decisions/league-system.md` |
| Seviyeli YZ (Kolay · Normal · Zor): motor (top-N ↔ geniş arama), puan tablosu, ölçümler, parite kapıları, sözleşmeler, kadranlar + **motor sözleşmesinin tam dökümü** (15 Eyl 2026'da `CLAUDE.md`'den taşındı) | `docs/decisions/ai-levels.md` |
| Arkadaşlık sistemi (istek/kabul, davet linki ve `/davet/:token` sayfası, işlemsel e-postalar) | `docs/decisions/friends.md` |
| Canlı Oyun — Faz 2-3.6 (veri modeli, RPC'ler, zaman aşımı, cron) | `docs/decisions/live-game.md` |
| Canlı oyun EKRANI (`OnlineGameScreen.tsx`) — sürükleme, joker, raf, senkron | `docs/decisions/online-game-screen.md` |
| Oyun içi mesajlaşma (Faz 1: mesajlaşma, Faz 2: sessize alma/raporlama) | `docs/decisions/chat-moderation.md` |
| Reklam/pazarlama görselleri (sponsored post, Play Store vitrini, FB kapağı, reel) | `docs/decisions/marketing-assets.md` |
| Hukuki statik sayfalar (`/gizlilik/`, `/kullanim-kosullari/`, `/hesap-silme/`) | `docs/decisions/legal-pages.md` |
| Uygulama içinden hesap silme (kaskad, anonimleştirme, `delete-my-account`) | `docs/decisions/account-deletion.md` |
| SEO (GSC/Bing, reindex adımları) | `docs/decisions/seo.md` |
| İstemci hata telemetrisi (`client_errors`, admin "Hatalar" sekmesi) | `docs/decisions/telemetry.md` |
| Ölçüm v2: `funnel_events`, tüm platformlar, kohort hunisi (PR 1 sunucu+web yayında; gizlilik metni yarısı ROADMAP #36, mobil PR 2) | `docs/decisions/funnel-v2.md` |
| Yerel oyunun kalıcılığı, terk-edilme cezası, offline kuyruk | `docs/decisions/local-game-persistence.md` |
| E-posta gönderenleri (`noreply@` ↔ `destek@`), Zoho rozeti, inbound webhook kurulumu | `docs/decisions/support-email.md` |
| Supabase işletimi: Brevo SMTP/teslimat geçmişi, SPF-DKIM-DMARC'ın gerçek hâli, migration geçmişinin kopması, dal temizliği, Edge Function deploy tuzakları + **"bu dal merge edilmiş mi" üç tuzağı** (15 Eyl 2026'da `CLAUDE.md`'den taşındı) | `docs/decisions/supabase-ops.md` |
| Takım Ligi — 2'şer kişilik takım oyunu (TASARIM ONAYLANDI, PARKTA, kod yok — hedef 19 Ekim treni, ROADMAP #44): kurallar, akışlar, puanlama, açık sorular | `docs/decisions/team-league.md` |
| Rastgele Oyuncu — açık ilanla yabancıyla 2/4 kişilik Canlı oyun (sunucu canlıda · web + port ikizi yazıldı, taslak PR, ROADMAP #45): kurulum, yatay şerit, sınırlar, sunucu tuzakları, port kararları (§13) | `docs/decisions/random-opponent.md` |
| Sonraya bırakılan ürün fikirleri (karar verildi, henüz yapılmadı) | `docs/decisions/product-backlog.md` |
| ROADMAP arşivi — kapanmış maddeler, fazlar ve sürüm turları (grep'lenir, baştan sona okunmaz) | `docs/decisions/roadmap-arsiv.md` (aktif cilt — YENİ kapananlar buraya) · `roadmap-arsiv-cilt-1.md` (27 Ağu – 12 Eyl, DONDURULDU) |
| ROADMAP — AÇIK maddelerin uzun tasarım/analiz gövdeleri (#0 Faz B, #5, #14, #17, #23, #26, #30, #32, #43, #44, #46; 12 Ara 2026'da `ROADMAP.md`'den bölündü, başlıklar ROADMAP'te işaretçiyle duruyor; madde KAPANINCA `roadmap-arsiv.md`'ye) | `docs/decisions/roadmap-acik-ayrintilar.md` |
| App Store Connect — kapanmış vaka anlatıları (`.p8` sagası, 24.2 zincirinin koşuları, kare boru hattının kuruluşu). ⚠ Cevap kağıdı `marketing/app-store/console-formlari.md`'de KALDI | `docs/decisions/app-store-gecmis.md` |
| Doküman boyutu — bölme günlüğü (hangi dosya ne zaman, hangi kuralla bölündü) | `docs/decisions/doc-size-history.md` |

**Yeni bir dated not eklerken:** eğer not, kod tabanında HER YERDE geçerli
bir kural/değişmez tarif ediyorsa (Türkçe harf kuralı, migration disiplini,
web↔port senkron kuralı gibi) bu dosyada kalsın. Eğer belirli bir özelliğin/
bileşenin "neden böyle" gerekçesiyse, ilgili `docs/decisions/*.md` dosyasına
eklensin — yeni bir konu ise yeni bir dosya açıp yukarıdaki tabloya bir satır
ekle.

## Klasör Yapısı

```
src/
  main.tsx      # ince kabuk: fontlar + derleme kimliği + kapı kararı (katman mı uygulama mı)
  boot.tsx      # uygulamanın gerçek açılışı — main.tsx DİNAMİK import eder (bkz. "Karşılama Katmanı").
                # `App` ve iki route sayfası buradan da LAZY yükleniyor: /davet ve /game
                # oyunun tamamını ve sözlüğü indirmesin diye (2026 → 885 KB, ölçüldü)
  landing/      # karşılama katmanı — derleme zamanında statik HTML (bkz. "Karşılama Katmanı")
  legal/        # SPA DIŞINDAKİ statik sayfaların üreticisi (`STATIC_PAGES`):
                # /gizlilik/ · /kullanim-kosullari/ · /hesap-silme/ + /nasil-oynanir/
                # ⚠ Dizin adı TARİHSEL — sonuncusu hukuki DEĞİL, SEO sayfası
                # (ROADMAP #6). İçeriğini KOPYALAMIYOR, HelpModal'dan İTHAL ediyor.
                # ⚠ Sayfa YOLLARININ tek kaynağı burada DEĞİL, scripts/static-pages.js'te
                # (`Sayfa.yol`un tipi + service worker denylist'i oradan türer; yeni
                # sayfa oraya girmeden derleme geçmez). src/ altında olamaz: dosya iki
                # composite projeye birden girip TS6305 veriyor — bkz. pwa-and-android.md
    Landing.tsx     # sayfanın tamamı; SUNUCUDA render edilir (hook/olay/tarayıcı globali YOK)
    BolgeKesiti.tsx # ilk ekrandaki 7×5 tahta kesiti (bölge dış hattı `buildRoundedOutlinePath`, ROADMAP #41)
    ilkEkranKesiti.ts # kesitin verisi — `verify-demo-board` sınar, porta ÜRETİLMEZ
    LandingLogo.tsx # logoyu üç kez çizmek için SVG sprite (path verisi LogoMark'tan)
    OzellikIkonlari.tsx # "Neler var" altı özellik ikonu (Material DEĞİL — ilkel şekiller; portun ozellik_ikonlari.dart'ıyla ELLE senkron, `icon_parity_test.dart` ile testli)
    demoBoard.ts    # tanıtım tahtasının taşları — `npm run verify-demo-board` ile doğrulanır;
                    # iki tahta da (2 ve 4 kişilik) `npm run generate-demo-board-dart` ile porta üretilir
    render.tsx      # `renderToStaticMarkup` sarmalayıcısı (Node'da koşar)
  components/   # React UI bileşenleri
  game/         # Oyun mantığı ve durum yönetimi
    constants.ts    # Tahta sabitleri, köşe hesapları, bonus konumları
    gameReducer.ts  # useReducer tabanlı oyun state makinesi
    types.ts        # GameState, Player, Tile tipleri
  utils/        # Saf fonksiyonlar (validator, board, boardSnapshot, ai, bag, gameStorage, cloudSaveMirror, gameRecord, gameSync, feedbackSync, visitTracking, ranking, leaguePoints, leagueRank, beyinLigi, onboarding, csvExport, friendInvite, liveGameRequest, profileFields, platform, offlineNotice, shareLink, shareBoardImage, pendingLiveGames, errorReporting, chunkReload, errorMessage, storeLinks, ghostClick, dragFeel, draftRescue, boardZoom, gameListOrder, randomGames, hamleAvi, hamleAviStore, recentGameAvatars, headToHead, rematchSlots, awayReturn, chatRead, chatRules, webJourney, pageVisible, funnelEvents, aiLevel, tutorialScript, scoreLine, deviceLabels, adminGroups, dailySeries, outline...)
  data/         # Kelime listesi (~63k), harf dağılımı, kelime anlamları, wordSetLoader (lazy chunk)
  lib/          # Supabase istemcisi ve API sarmalayıcısı
  fonts/        # @font-face tanımları (main.tsx import eder) + files/*.woff2 — bunlardan
                # mplus-rounded-1c-800-subset.woff2 ÜRETİLMİŞ, yalnızca RankSeal'ın harfi
                # (yeniden üretimi: "k-lig Ödül & Rütbe Sistemi" → Rütbe Rozeti Fontu)
  hooks/        # useAuth, useModalA11y, useOnlineStatus, useAppIconBadge, useNicknameAvailability, useRankScores, useBoardZoom, useOnboardingHints, useInviteShare, usePlayerDirectory
.claude/        # oturum kurulumu: hooks/session-start.sh — npm install + Flutter
                # stable + iki paketin pub get'i (bkz. mobile/CLAUDE.md, "Flutter
                # SDK bu ortamda HAZIR"). Amacı: Dart testleri YERELDE koşsun,
                # kanıt yalnızca CI olmasın.
marketing/      # reklam/tanıtım çıktıları (üretilmiş PNG + metin) — uygulamaya girmez
mobile/         # Flutter portu — kelimeki_core (saf Dart motor) + üretilmiş
                # sözlük asset'i + golden vector fixture'ları (bkz. mobile/CLAUDE.md)
```

## Kritik Sabitler (src/game/constants.ts)

| Sabit | Değer | Açıklama |
|-------|-------|----------|
| `SIZE` | 13 | Tahta boyutu (13×13) |
| `CORNER` | 4 | Köşe bölgesi kenar uzunluğu (4×4) |
| `RACK_SIZE` | 7 | Raftaki taş sayısı |
| `BINGO_BONUS` | 25 | 7 taşın hepsini tek hamlede kullanma bonusu |
| `MAX_PASS_ROUNDS` | 2 | Üst üste pas → oyun bitişi |

## Oyun Mekaniği Özeti

- **Köşe bölgeleri:** 4 köşe (0=sol-üst, 1=sağ-üst, 2=sol-alt, 3=sağ-alt), her biri 4×4. 2 oyuncuda her oyuncu tek bir köşeye sahiptir (1. oyuncu sol-üst=0, 2. oyuncu sağ-alt=3). 4 oyuncuda her oyuncu tek bir köşeye sahiptir (0,1,2,3 sırasıyla). Bir oyuncunun sahip olduğu köşeler `Player.corners: number[]` alanında tutulur (`cornersFor`, `src/game/constants.ts`).
- **Başlangıç karesi:** Her köşenin en uç tek hücresi (`cornerCell`, `src/game/constants.ts`) o oyuncunun zorunlu başlangıç noktasıdır — Board'da bir ev işaretiyle (`HomeMark`) gösterilir. İlk hamle mutlaka bu hücreye değmelidir (sadece 4×4 köşe bölgesine düşmesi yetmez); oradan tahtaya doğru genişlenir.
  ⚠ **YZ'nin köşe açılışı kuralın İKİ yönünü de kullanmak zorunda** — kelime ev karesinden geriye de uzayabilir; `tryCornerStart` bir dönem yalnızca ileri uzatıyordu ve köşe 3'teki YZ her oyuna 29 puan geride başlıyordu (ölçüldü, 17 Ağustos 2026). Döngü SIRASI davranışın parçası: `consider` eşit puanda İLK bulunanı tutuyor, sıra değişirse web ↔ Dart paritesi sessizce kırılır. Vaka kaydı: `docs/decisions/ai-levels.md` → "Köşe açılışı asimetrisi".
  **`ai.ts`'in kelime havuzu 2-7 harfle sınırlı** (`getWordPool`) — yani YZ 8+ harfli bir kelimeyi tahtadaki bir harfe ekleyerek bile ASLA kurmaz, çünkü o kelimeler havuza hiç girmiyor. Bu, kuralın değil YZ'nin kendi kısıtı (raf 7 + çapa 1 = 8 harf kurallara uygun olurdu) ve bu düzeltmeyle DEĞİŞMEDİ.
- **Genişleyen bölge:** Bir oyuncunun bölgesi köşe bölgesiyle sınırlı değil — köşesinden başlayıp, yalnızca kendi taşlarıyla ortogonal olarak bağlı hücrelere doğru genişler (`computeTerritory`/`computeAllTerritories`, `src/utils/validator.ts`). Genişleme monoton ve sadece oyuncunun kendi bölgesinden mümkündür: rakip taşları zinciri taşımaz. Her hamleden sonra tahtadan yeniden hesaplanır; `Board.tsx` bu dinamik bölgeleri hem boş hücre tonlamasında hem de bölgenin tam dış hattında (`buildOutline`) gösterir. Sonuç olarak, bir oyuncu vergi ödeyerek rakip bölgesine koyduğu taşı kendi zincirine (köşesine kadar kesintisiz kendi taşlarıyla) bağlarsa, o hücre bir sonraki hesaplamada kendi bölgesine geçer ve rakibin bölgesi orada küçülür — izole (zincire bağlanmayan) bir taş ise rakibin bölgesinde kalmaya devam eder. Bu, rakibin kendi 4×4 köşe bloğu için de geçerlidir — o blok hiçbir koşulda dokunulmaz değildir, yalnızca henüz kimse tarafından fethedilmemiş hücreler için taban/varsayılan sahiplik sağlar (bir kale fethi gibi düşünülebilir): rakip kendi köşesinden (ya da önce izole bıraktığı bir taşı sonradan zincirine bağlayarak) kesintisiz kendi taşlarıyla bu blokun içine kadar ulaşırsa, o hücreler — teorik olarak blok tamamen de olsa — asıl sahibinden rakibe geçer. Bir hücre aynı anda tek taş barındırdığından iki oyuncunun bölgesi asla çakışmaz (`computeAllTerritories` tüm oyuncuların "fetih zincirini" önce ayrı ayrı hesaplayıp köşe bloklarındaki taban iddiayı buna göre çözer).
  **İstisna — kendi 4×4 köşe bloğunun İÇİNDEKİ boş hücreler zinciri taşır:** Yukarıdaki "boş hücreler zinciri taşımaz" kuralı yalnızca bloğun *dışındaki* boş hücreler için geçerli. Bir oyuncunun kendi köşe bloğu içindeki, henüz kimse tarafından ele geçirilmemiş (fiilen rakip taşı bulunmayan) hücreler baştan itibaren o oyuncu için "geçit" sayılır (`computeConqueredChain` artık bu hücreleri de zincirin başlangıç tohumuna dahil ediyor) — böylece o oyuncu 4×4 bloğun HERHANGİ bir kenarına bitişik yeni bir taş koyduğunda (taş kendi renginde olduğu sürece), köşenin tam ucundaki başlangıç hücresinden fiilen taş taş ilerlemiş olmasına gerek kalmadan bölgesi oraya kadar hemen büyür. Örnek: bir oyuncunun 4×4 bloğunda hiç taş olmayan bir satırın hemen üzerine kendi renginde 4 harf (`MÜJD` gibi) koyup mevcut bir rakip taşına (`E`) bağlanarak kelime kurarsa — `MÜJD` bloğun boş (ama kendine ait) hücresine bitişik olduğundan bölgesine dahil olur, ama `E` rakibe ait GERÇEK bir taş olduğundan (zincir bloğun dışında hâlâ yalnızca gerçek bağlı taşlar üzerinden ilerlediğinden) bölgeye dahil olmaz ve rengini korur. **Bloğun içine sızmış DESTEKSİZ rakip taşı da geçittir (24 Ağustos 2026 — kural DEĞİŞTİ):** Kendi bloğunun içindeki bir hücre, üzerinde rakip taşı olsa bile, o taş **rakibin KENDİ zincirine bağlı değilse** senin zincirini kesmez — hücre **iletken**dir, üzerinden geçilir. Rakip bölgesini oraya gerçekten taşımışsa (taş kendi zincirine bağlıysa) hiçbir şey değişmez: hücre onundur, zinciri keser, sen oraya oynarsan vergi ödersin. **İletken hücre zincire ÜYE olmaz, yalnızca geçirir.** İstisna kendiliğinden dar kalıyor: blok DIŞINDAKİ bölgen zaten yalnızca kendi taşlarından oluştuğundan bu kural **sadece kendi 4×4 bloğunun içinde** çalışabilir; tarafsız alandaki izole bir rakip taşı hâlâ zinciri keser. Vakanın kendisi, "üye olmaz" kararının gerekçesi, iki geçişli uygulama ve `territory.json`ın nasıl kanıtlandığı: `docs/decisions/game-rules.md`.
- **Merkez bonus bölgesi:** Köşeler 4×4'e küçülünce ortada kalan şerit otomatik olarak 5×5'lik bir kare olur (`BONUS_ZONE`/`inBonusZone`, `src/game/constants.ts`) — tüm klasik bonus kareleri (K2/H2/H3) kaldırıldı, yerine bu tek bölge geldi. Bu bölgedeki bir hücreye o turda **yeni** bir taş konursa kelimenin puanı x2 olur — klasik bonus kare gibi, yalnızca hücre ilk kullanıldığı turda etkilidir (`wordPoints`, `src/utils/validator.ts`). Önceden (önceki bir turda) o hücreye konmuş bir taşa sırf bağlanmak/geçmek x2 kazandırmaz. Tahtanın tam ortasındaki tek hücre ayrıca X3'tür (üç kat kelime) — aynı şekilde yalnızca o hücreye o tur yeni bir taş konursa. X2 ve X3 hiçbir zaman aynı kelimede birleşmez: bir kelimenin yeni taşlarından biri X3 hücresindeyse o kelime tamamen ×3 sayılır — kelimenin başka bir yeni taşı ayrıca X2 bölgesine düşse bile üstüne X2 eklenmez (`wordPoints`, `src/utils/validator.ts`). X3'e hiç değmeyen bir kelime, yeni bir taşıyla X2 bölgesine düşerse sadece ×2 olur. (Aynı hamlede oluşan farklı kelimeler birbirinden bağımsızdır — biri X3, diğeri X2 alabilir, ama bunun sebebi iki ayrı kelimenin kendi kurallarını uygulaması, tek bir kelimenin çarpanları birleştirmesi değildir.) Board'da bölgenin arka planına büyük bir "X2" filigranı yazılır (köşelerdeki oyuncu numarası filigranıyla aynı mantık); merkez hücre altın zeminden ayrılan turuncu bir zeminle kendi "X3" etiketini taşır.
- **Köşeye giriş:** İlk hamleden sonra bir rakibin bölgesine taş koymanın hiçbir ön koşulu yok — her zaman serbest (eski "ihlal"/breach durumu kaldırıldı).
- **Bölge vergisi:** Bu turda konan taşlardan biri bir rakip bölgesinin (genişlemiş dinamik alan) içine düşüyorsa (girme) ya da kendisi bölgenin dışında kalsa bile sınırına bitişikse (değme), hamlenin puanından bir pay bölge sahi(pleri)ne aktarılır. Etkileşilen rakip bölge sayısına (n) göre oynayanın payı küçülür: n=1'de 2/3 oynayanda kalır, 1/3 tek bölge sahibine gider; n=2'de yarısı (1/2) oynayanda kalır, kalan yarısı iki bölge sahibi arasında eşit paylaşılır (kişi başı 1/4); n=3'te 1/3 oynayanda kalır, kalan 2/3 üç bölge sahibi arasında eşit paylaşılır (kişi başı 2/9) — genel formül, her bölge sahibinin payı `basePts*(n+1)/(6n)` (`computeInvasionSplit`, `src/utils/validator.ts`). İnsan oyuncu için "Oyna" öncesinde onay modalı (`invasionConfirm` state) gösterilir. YZ için de aynı kural otomatik uygulanır (`findAIMove` kendi bölge genişlemesini hesaba katarak güvenli/güvensiz hamleleri karşılaştırır).
  **Terminoloji — iki terim, ikisi de doğru:** **`sınır ihlali` EYLEMİN adı** (onay diyaloğu başlığı `Sınır İhlali!` — `App.tsx`/`OnlineGameScreen.tsx`/portun `invasion_confirm.dart`'ı; `MoveHistoryModal` rozeti `Sınır İhlali`), **`bölge vergisi` o eylemin BEDELİNİN adı** (`HelpModal`'ın "Bölge Vergisi" bölümü, `submit_move`'un hata mesajları, bu doküman). ⚠ **Yeni bir yüzey eklerken bu ikiliği koru, ÜÇÜNCÜ bir terim üretme** — bir kez üretildi ("sınır ihlal vergisi") ve temizlendi. Vaka ve temizliğin kapsamı: `docs/decisions/game-rules.md`.
- **Oyun bitişi:** Raf boş + torba boş → oyun biter. Her oyuncunun kendi elinde kalan raf taşlarının puanı kendi skorundan düşülür — rafını bitiren oyuncuya diğerlerinin kalan taş puanları eklenmez (`endGame`, `src/game/gameReducer.ts`). Alternatif: tüm oyuncular arka arkaya MAX_PASS_ROUNDS tur puansız geçerse (pas VEYA taş değiştirme — ikisi de skoru etkilemediğinden ve taş değiştirme torbadaki taş sayısını azaltmadığından aynı sayaca dahildir, yoksa oyuncular sürekli taş değiştirerek oyunu hiç bitirmeyebilirdi) biter. İstisna: oyunu bitiren hamledeki taşların TAMAMI jokerse (başka hiçbir harf yoksa) ekstra bir bitiş bonusu kazanılır — 1 joker +25, 2 joker +50 (`jokerFinishBonus`, `src/game/constants.ts`). **Rafta kalan JOKER de düşer (24 Kasım 2026, kullanıcı kararı): −10 (J'nin puanı, `JOKER_END_PENALTY`)** — eskiden joker 0 puandı, rafta bekletmek bedavaydı; artık oyunu rakip bitirirse risk var. Tek yardımcı `rackEndTotal`/`rackEndValue` (`src/game/constants.ts`), her raf düşümü ondan geçer; J'nin puanı sabit kabul edildiği için 10 türetilmiyor, gömülü. **DÖRT kopya:** reducer `endGame` · Dart `rackEndTotal` · SQL `submit_move` + `check_turn_timeout` (migration `*_joker_end_penalty.sql`; `verify-sql-engine-parity` kilitler) · ekranlar (`GameOver.tsx`, `game_over_modal.dart`). Gerekçe ve yayın sırası: `docs/decisions/game-rules.md` → "Rafta kalan joker −10".
- **Tahta yakınlaştırması (1 Eylül 2026):** Tahtanın İÇİNE çift dokunuş 2×
  yakınlaştırır (dokunulan noktaya odaklı), zoom açıkken tahta parmakla
  kaydırılır, tekrar çift dokunuş eski hâline döndürür. Kapsam yalnızca
  tahta — raf/başlık/butonlar kımıldamaz. **Tek dokunuşlar birebir korunur
  ve GECİKMEZ**; çift yalnızca boş kareye/boşluğa/çerçeveye dokunuşla
  başlar, taşa dokunuş çift BAŞLATAMAZ. Kaynak `src/utils/boardZoom.ts` +
  `src/hooks/useBoardZoom.ts`; iki oyun ekranı da aynı hook'u kullanır.
  **Port ile AYNI davranış** (kullanıcı kararı: *"her yerde aynı deneyim
  olsun"*) — `mobile/app/lib/src/ui/game/board_zoom.dart`; biri değişirse
  öteki de. **Açılış balonu 4 sn sonra KENDİ KENDİNE kapanır**
  (`ZOOM_HINT_AUTO_HIDE_MS` ↔ port `kZoomHintAutoHide`; 16 Eylül 2026,
  oyuncu bildirdi: *"sürekli kalan uyarı oyun oynamayı zorlaştırıyor"*)
  ⚠ ama bu kapanma **"denedi" SAYILMAZ**: `markZoomTried` çağrılmaz, yani
  hiç denemeyen oyuncu balonu ikinci açılışta yine görür. Balonun kuralı
  (`shouldShowZoomHint`, tavan 2 + "denedi mi"), metnin iki tarafta BİREBİR
  aynı olma zorunluluğu, kabul edilen yan etki ve ölçümler:
  `docs/decisions/touch-ux-bugs.md`.
- **Joker (`?`):** 2 adet, 0 puan, oynanırken herhangi bir Türkçe harfe dönüşür. **Tahtaya konmuş bir jokerin `0` puanı KIRMIZI yazılır** (token `red`/`kRed`, 28 Ağustos 2026 kullanıcı isteği) — jokerin nereye harcandığı tahtada görünsün diye; RAF taşı bilinçli olarak dışarıda (orada ★ zaten ayırt ediyor). `Tile.tsx` ↔ `tile_widget.dart`, ikisi de testli. Tahtaya bu turda konmuş (henüz "Oyna" ile onaylanmamış) bir jokere tekrar dokunmak artık onu geri almaz — `WildcardModal` tekrar açılır (başlık "Jokeri Hangi Harfe Çevir?") ve seçilen yeni harf `SET_WILD_LETTER` action'ıyla (`src/game/gameReducer.ts`) hücredeki `wildLetter`'ı günceller; taş geri alınmaz. Geri alma bu modda hâlâ iki yoldan mümkün: modaldeki "Geri Al" butonu (`RECALL_CELL` dispatch eder) ya da taşı doğrudan rafa sürükleyerek (mevcut sürükle-bırak `RECALL_CELL` yolu, dokunmadan ayrışır — sürükleme hâlâ eski davranışı korur, yalnızca hareketsiz dokunuş/tık yeni davranışa geçti). Sıradan (joker olmayan) yerleştirilmiş bir taşa dokunmak hâlâ doğrudan geri alır, davranış değişmedi. `App.tsx` (yerel/YZ oyun) ve `OnlineGameScreen.tsx` (Canlı oyun) aynı deseni birebir paylaşıyor (`pendingWild.editing` bayrağı) — biri değişirse diğeri de güncellenmeli.
  ⚠ **Dokunmatikte joker dalı `swallowNextClick()` KURMAK ZORUNDA** (`src/utils/ghostClick.ts`). **Kural: Sınıf 1'de "bu click zaten hiçbir şey yapmıyor" gerekçesiyle yutmayı ATLAMA** — bu varsayım bir kez geçersiz kalıp iki taşı birden geri aldırdı. Flutter portu ETKİLENMEZ (compat click yok). Olay zinciri, ölçümler ve üç vakanın tamamı: `docs/decisions/touch-ux-bugs.md` → "Joker düzenleme yolu".
- **YZ seviyesi (Kolay / Normal / Zor — ROADMAP #23):** `findAIMove(..., level)` (`src/utils/ai.ts`); en iyi N `AI_LEVEL_TOP_N`, arama genişliği `AI_LEVEL_SEARCH` (`src/game/constants.ts`). Seviye `GameState.aiLevel?` — **Normal JSON'a YAZILMAZ**. Terminoloji tek: **Zorluk: Kolay · Normal · Zor**. ⚠ **Rakibin rafına bakan hiçbir yol YOK** (kullanıcı kararı, 7 Eylül 2026: hiledir). ⚠ **Motorun üç kopyası + port ikizi AYNI PR'da:** Dart `aiLevelTopN`/`aiLevelSearch`, Edge `_game/constants.ts`, `util/ai_level.dart` + `ui/ai_level_badge.dart` (`ai_level_parity_test.dart` kilitler). ⚠ `leaguePoints`in `level`ine JS varsayılanı VERME — `verify-league-points` ariteyi `.length`le okuyor. **TASARIM KAYDI, bir şey değiştirmeden ÖNCE oku:** `docs/decisions/ai-levels.md` (motor sözleşmesinin tam dökümü, rastgelelik, yüzeyler, ölçümler, parite kapıları).
- **Torba:** Oyuncu sayısından bağımsız olarak sabit 100 taş (Türkçe dağılım, `src/data/tiles.ts`). ⚠ Büyütmeyi yeniden önermeden önce `docs/decisions/game-rules.md` → "Torba neden 100" (186 denemesi ve `BAG_SCALE_BY_PLAYER_COUNT` ölçümle elendi).
- **Taş değiştirme — üst sınır TORBADAKİ taş sayısı (14 Eylül 2026):** Torbada kaç taş kaldıysa en fazla o kadar değiştirilebilir (`maxSwapCount`); metin tek kaynakta (`swapLimitMessage`) ve uyarı SEÇİM anında çıkar, "Değiştir"e basılınca değil. ⚠ **DÖRT kopya:** reducer (`TOGGLE_SWAP_TILE` + `CONFIRM_SWAP`) · Dart ikizi · `submit_move`'un `exchange` dalı · **`play-ai-turn`** (YZ rafın TAMAMINI gönderiyordu — sunucu kapısı tek başına giderse YZ Canlı'da sessizce pas geçer, **migration ile Edge deploy'u birlikte gider**). Kapılar: `verify-swap-invariants` + `verify-sql-engine-parity`. Vaka: `docs/decisions/game-rules.md`.
- **Teslim olma (kademeli):** Bir oyuncu teslim olduğunda (`Player.surrendered`, `SURRENDER` action, `src/game/gameReducer.ts`) oyun tümüyle bitmez — o oyuncu sırayı devretmeden çekilir, kalan oyuncular (YZ ve/veya diğer hotseat oyuncuları) oynamaya devam eder; sıra rotasyonu ve pas-turu sayacı yalnızca teslim olmamış oyuncuları sayar (`nextActiveIndex`/`activePlayerCount`). Teslim olan oyuncunun puanı dondurulmaz, **sıfırlanır** (`score: 0`) ve rafında kalan kullanılmamış taşlar torbaya geri karıştırılır (`shuffle`) — böylece o taşlar kalan oyuncular için tamamen kaybolmaz. Oyun yalnızca teslim sonrası aktif oyuncu sayısı 1'e düşünce biter: 2 kişilik oyunda tek teslim bunu anında tetikler; 4 kişilikte sırasıyla 3 → 2 → (üçüncü teslimde) 1 aktif oyuncuya iner ve o son kalan oyuncu kazanır — sıralama, teslim olanları puanlarından bağımsız olarak her zaman en sona koyan `rankPlayers` (`src/utils/ranking.ts`) ile hesaplanır ve hem `GameOver` hem `buildGameRecord`'un (`App.tsx`) skor kaydı bunu kullanır. **Logo artık teslim ETMEZ (29 Temmuz 2026):** logoya tıklamak HER DURUMDA (onay sorulmadan, kimin sırası olduğuna bakılmadan) doğrudan Setup'a döner (`handleLogoClick`, `App.tsx`). `SURRENDER` action'ı ve yukarıdaki kademeli teslim mekaniği DURUYOR, ama yerel oyunda hesap sahibi için onu tetikleyen TEK yol 7 günlük terk edilme kuralı (`takePendingAbandonedGame`, gecikmeli -2 ceza) — anlık bir "Çık" kararı artık mümkün değil. `games.players` jsonb'sindeki her satırda hâlâ `surrendered` alanı var; `GameHistoryModal` yalnızca teslim olan oyuncunun KENDİ satırında "Teslim Oldu" rozeti gösterir. Kaldırılan "Çık" modalının ne yaptığı ve hotseat dalının neden hiç tetiklenmediği: `docs/decisions/game-rules.md`.
- **Teslim olanın bölgesi doğal alana döner:** Bir oyuncu teslim olduğunda bölgesi (`computeAllTerritories`, `src/utils/validator.ts`) — hem kendi köşesi hem daha önce fethettiği hücreler dahil — o oyuncu için boş `Set` olarak hesaplanır: kimseye ait olmayan, sahipsiz/"doğal" alana döner. Sonuç: Board'daki kalın dış hat çizgisi kalkar (`buildOutline`, `src/components/Board.tsx` aynı fonksiyonu tüketir), ve o bölgeye giren/sınırına değen kimse artık bölge vergisi ödemez (`computeInvasionSplit` de aynı `computeAllTerritories`'i kullandığından otomatik yansır). YZ'nin hamle değerlendirmesi de (`src/utils/ai.ts`) aynı fonksiyonu çağırdığından, YZ'ler teslim olmuş oyuncunun eski bölgesini serbestçe (paylaşımsız) kullanır.
- **Devam eden oyunun kalıcılığı, 7 günlük terk-edilme cezası ve offline
  kuyruğu:** kendi dosyasına taşındı —
  `docs/decisions/local-game-persistence.md` (misafir localStorage ↔
  girişli `local_game_saves` ayrımı, `savedGame` akışı, gecikmeli -2 cezası
  ve e-postası, `cloudSaveMirror` offline aynası, `gameSync` kuyruğu).
## Font Yükleme Stratejisi

Fontlar kendi sunucumuzdan `.woff2` + `font-display: swap`. Logo bir font
DEĞİL (statik SVG path, `LogoMark`); ilk boyamada görünen Space Grotesk 700
/ Space Mono 400-700 `public/fonts/`'tan `<link rel="preload">` ile iner.
⚠ **"Kısa süre görünüp kendiliğinden düzeliyor" tarifi = FOUT sinyali** —
yeni bir yerde görülürse önce preload edilmemiş ağırlıklara bak; desen:
dosyayı `public/fonts/`'a taşı, `index.html`'e preload, `vite.config.ts`
`includeAssets`'e ekle. Tam kayıt (PWA güncellemesinin FOUT'u neden bir
açılış daha tekrarlattığı, 1 Ağustos yanlış teşhisi):
`docs/decisions/components.md` → "Font Yükleme Stratejisi".

## Form Input'ları — iOS Safari Zoom Kuralı

`input`/`textarea`/`select` elemanının hesaplanan font-size'ı **her zaman
≥16px** kalmalı; kural `index.css`'te elemente göre ve `!important` ile
uygulanıyor (`input, textarea, select { font-size: 16px !important; }`),
yani yeni bir form/modal bunu kendiliğinden miras alır — `text-sm`/`text-xs`
sınıfı verilse bile. Aksi hâlde iOS Safari odaklanınca sayfayı yakınlaştırır
ve geri açmaz. Neden `!important` (ilk düzeltmenin yanlış `@layer`
gerekçesi, Tailwind v3'ün native `@layer` üretmediğinin ölçümü):
`docs/decisions/touch-ux-bugs.md` → "iOS Safari Zoom Bug'ı".

## Türkçe Dil Notu

Büyük/küçük harf dönüşümünde **mutlaka** `trUpper()` / `trLower()` (`src/utils/turkish.ts`) kullanılmalı. Native `toUpperCase()`/`toLowerCase()` i/İ ve ı/I harflerini yanlış dönüştürür.

Alfabetik sıralamada da aynı sebeple native `<`/`localeCompare()` (locale verilmeden) yerine **mutlaka** `trCompare()` (`src/utils/turkish.ts`, `localeCompare(..., 'tr')` sarmalayıcısı) kullanılmalı — aksi halde ş/ğ/ü/ö/ç/ı/İ gibi harfler yanlış sıralanır (`AdminDashboard.tsx`'teki Üyeler tablosunda zaten bu desen kullanılıyordu, `trCompare` bunu 1 Ağustos 2026'da paylaşılan bir yardımcıya çıkardı). **Arkadaş seçim listeleri** (`FriendsModal.tsx`'in Arkadaşlar/Ara & Ekle sekmeleri, `LiveGameCreateForm.tsx`'in arkadaş seçici, `FriendSuggestModal.tsx`) bu tarihte fark edilen bir hatayla düzeltildi: `fetchFriends()` (`list_friends` RPC'si) isme göre değil `responded_at desc`'e (en son kabul edilen önce) göre dönüyordu, `searchUsersForFriend`/`listUsersForFriend` ise backend'in `order by name`'i veritabanının varsayılan (Türkçe'ye özel olmayan) collation'ına güveniyordu — üçü de artık `trCompare` ile client tarafında (yeniden) sıralanıyor; "Tüm Üyeler" sayfalı listesinde bu sıralama her yeni sayfa geldiğinde TÜM birikmiş listeye uygulanıyor (yalnızca son sayfaya değil), aksi halde backend collation'ının sayfa sınırlarında Türkçe harfleri yanlış gruplaması düzelmeden kalırdı. `list_incoming_friend_requests` (Davetler sekmesi) bilerek dokunulmadı — bir seçim listesi değil, `created_at desc` (en yeni istek önce) burada daha anlamlı.

## Supabase

Env değişkenleri olmadan uygulama offline çalışır — `useAuth` içindeki
`configured` flag'i `false` olur ve tüm hesap/lider tablosu özellikleri
gizlenir. Lokal geliştirmede Supabase gerekmez.

**Tarihli anlatılar/post-mortem'ler `docs/decisions/supabase-ops.md`'ye
taşındı** (Brevo SMTP'ye geçiş ve teslimat sorunu, SPF/DKIM/DMARC'ın gerçek
hâli, `feedback-reply`/`admin-send-message`'ın doğuşu, migration geçmişinin
iki kez repodan kopması, workflow'ların kaldırılması, dal temizliği). Burada
yalnızca HER SEFERİNDE uygulanacak kurallar var.

### E-posta — üç ayrı sistem, karıştırma

| Ne | Nereden | Yapılandırma nerede |
|---|---|---|
| Auth mailleri (kayıt onayı, şifre sıfırlama) | Brevo **SMTP** | Supabase Dashboard → Authentication → Emails (repoda İZ YOK) |
| Uygulamanın gönderdiği mailler | Brevo **Transactional API** | `BREVO_API_KEY` Edge Function secret'ı (repoda İZ YOK) |
| Gelen mail | **Zoho** (`destek@`) | Zoho paneli + DNS |

Şablonların kaynağı `supabase/email-templates/*.html` ama **otomatik
okunmaz** — her değişiklik Dashboard'a ELLE yapıştırılır. "Mailde branding
yok" denirse ilk bakılacak yer burasıdır.

⚠ **Gönderen seçimi zorunlu:** `noreply@` = makine konuşuyor, `destek@` =
insan konuşuyor (`_shared/email.ts` → `KELIMEKI_SENDER` ↔
`KELIMEKI_SUPPORT_SENDER`). `sendBrevoEmail`'e `sender` verilmezse noreply@
kullanılır. Yeni bir mail gönderen fonksiyon yazarken ikisinden birini SEÇ,
üçüncü bir adres uydurma. Ayrıntı: `docs/decisions/support-email.md`.

⚠ **Kurumsal ad tek: `Kelimeki Destek`** (29 Eylül 2026, kullanıcı:
*"standartımız bu olacak"*). Mail imzası (`Saygılarımızla, Kelimeki Destek`)
ve destek@'in gönderen adı bunu kullanır — "Müşteri Hizmetleri" gibi ikinci
bir ad UYDURMA. Zoho'dan elle
yazılan cevapların görünen adı da aynı (Zoho → Send Mail As, doğrulandı).

### Migration'lar — CI YOK, her migration ELLE uygulanır

Kullanıcı iPad'den çalışıyor; bunu tetikleyecek bir CLI/CI erişimi yok.
**Migration dosyasını repoya eklemek TEK BAŞINA YETMEZ.** Her seferinde:

1. Dosyayı `supabase/migrations/` altına yaz.
2. SQL'i kullanıcıya açıkça göster.
3. Supabase MCP ile canlıya uygula, sonra `execute_sql` ile DOĞRULA.
4. Uyguladığını açıkça söyle — sessizce dosya eklemekle yetinme.
5. **ZORUNLU:** `list_migrations` çağır, gerçek versiyon numarasını dosya
   adındaki zaman damgasıyla karşılaştır; tutmuyorsa `git mv` ile düzelt ve
   commit'e dahil et. (Bu adım atlandığı için 23 Temmuz 2026'da ayrı bir PR
   açmak gerekti.)

⚠ **TABLO YARATAN migration `grant` da yazmak ZORUNDA (30 Ekim 2026'dan
itibaren).** Supabase `public`te yaratılan YENİ tablolara Data API iznini
otomatik vermeyi bırakıyor; izinsiz doğan tablo PostgREST'ten
`permission denied` verir. Bizi ilgilendiriyor çünkü istemciler RPC'lerin
yanında **tabloları doğrudan da okuyor** (`.from('games')` gibi; web 25,
port 22, Edge 15 tablo).

```sql
grant select on public.<tablo> to anon;                              -- misafir okuyacaksa
grant select, insert, update, delete on public.<tablo> to authenticated;
grant select, insert, update, delete on public.<tablo> to service_role;
```

⚠ Bu bir şablon değil ÜST SINIR — **ihtiyaca göre daralt** (canlıda 35
tablonun 6'sında `authenticated` select bile YOK, bilerek). `grant` RLS'in
YERİNE geçmez. **Mevcut tablolar etkilenmiyor, geriye dönük iş yok;** tek
istisna migration'ların sıfırdan oynatıldığı yer (yeni proje, preview
branch, `db reset`) — 28 migration'ın yalnızca 5'inde açık `grant` var.
Duyuru, ölçümler ve o istisnanın bugünkü riski:
`docs/decisions/supabase-ops.md` → "Data API izinleri".

### Edge Function deploy — `deploy_edge_function`'ın İKİ tuzağı

1. **Dosya yerleşimi:** `entrypoint_path: "source/index.ts"` VER, entrypoint
   dosyasının adını da `"source/index.ts"` YAP, kardeş bağımlılıkları
   (`_shared/email.ts`) `source/` öneki OLMADAN adlandır. Doğru göreli yol
   her zaman `'../_shared/email.ts'`.
2. **`verify_jwt` sessizce sıfırlanır:** parametre geçilmezse araç `true`
   varsayar ve önceki değeri KORUMAZ. **Her deploy'dan ÖNCE
   `list_edge_functions` ile mevcut değeri oku ve AYNI değeri açıkça geçir.**
   `false` olması gereken SEKİZ fonksiyon (5 Eylül 2026'da canlıdan sayıldı,
   30 Eylül'de `notify-admin-alerts` eklendi):
   `notify-deadline-warnings`, `notify-friend-request-reminders`,
   `notify-turn-timeout-surrender`, `notify-welcome`,
   `sweep-unconfirmed-accounts`, `inbound-email`, `notify-your-turn`,
   `notify-admin-alerts`.
   Hepsi bir cron/webhook hedefi, yani gerçekten herkese açık bir POST
   ucu olmak zorunda; güvenlik geçişi (5 Eylül 2026) üçünü ayrıca okuyup
   doğru yazıldıklarını (atomik iddia, taze pencere, hedefi gövdeden değil
   canlı durumdan alma) kayda geçirdi.
   ⚠ Liste 30 Ağustos'ta SEKİZDİ; sekizinci `push-selftest` teşhis
   fonksiyonuydu ve temizlik geçişinde canlıdan silindi (aşağı bkz.).
   **Yeni bir fonksiyon `verify_jwt: false` alacaksa buraya YAZ** — bu liste
   deploy öncesi okunan tek envanter, eksik kalırsa bir sonraki deploy onu
   sessizce `true`ya çevirir.



## Web'de Yapılacak İşler (mobil porttan gelen fikirler)

Bekleme listesi, kod DEĞİL; uygulanan madde buradan silinip kendi tarihli
notuna taşınır. Şu an bekleyen madde YOK.
