# CLAUDE.md budama arşivi — kökten çıkarılan TAM metinler (18 Aralık 2026)

> Kök `CLAUDE.md` 57 → ~40 KB'a indirilirken kısaltılan üç bölümün ORİJİNAL metni, OLDUĞU GİBİ. Kökte kısa sürümü duruyor; ayrıntı lazımsa buraya bak (`grep`'le).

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
  utils/        # Saf fonksiyonlar (validator, board, boardSnapshot, ai, bag, gameStorage, cloudSaveMirror, gameRecord, gameSync, feedbackSync, visitTracking, ranking, leaguePoints, leagueRank, beyinLigi, onboarding, csvExport, friendInvite, liveGameRequest, profileFields, platform, offlineNotice, shareLink, shareBoardImage, pendingLiveGames, errorReporting, chunkReload, errorMessage, storeLinks, ghostClick, dragFeel, draftRescue, boardZoom, gameListOrder, randomGames, hamleAvi, hamleAviStore, kelimeAvi, kelimeAviStore, harfAgi, harfAgiStore, recentGameAvatars, headToHead, rematchSlots, awayReturn, chatRead, chatRules, webJourney, pageVisible, funnelEvents, aiLevel, tutorialScript, scoreLine, deviceLabels, adminGroups, dailySeries, outline...)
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
  rules/        # YOLA BAĞLI kurallar (`paths:` frontmatter; dosya okununca yüklenir):
                # oyun-kurallari.md = "Oyun Mekaniği Özeti"nin tam metni (18 Ara 2026)
marketing/      # reklam/tanıtım çıktıları (üretilmiş PNG + metin) — uygulamaya girmez
mobile/         # Flutter portu — kelimeki_core (saf Dart motor) + üretilmiş
                # sözlük asset'i + golden vector fixture'ları (bkz. mobile/CLAUDE.md)
```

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
| **Oyun kurallarının "neden böyle" kayıtları** (iletken hücre vakası, vergi terminolojisi, logo'nun "Çık" modalı) — kuralların KENDİSİ `.claude/rules/oyun-kurallari.md`'de (yola bağlı, bkz. "Oyun Mekaniği Özeti"), gerekçeleri orada | `docs/decisions/game-rules.md` |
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
| ROADMAP arşivi — kapanmış maddeler, fazlar ve sürüm turları (grep'lenir, baştan sona okunmaz) | `docs/decisions/roadmap-arsiv.md` (aktif cilt — YENİ kapananlar buraya, İçindekiler'in altına) · `roadmap-arsiv-cilt-2.md` (24 Eyl – 24 Kas taşımaları, DONDURULDU) · `roadmap-arsiv-cilt-1.md` (27 Ağu – 12 Eyl, DONDURULDU) |
| ROADMAP — AÇIK maddelerin uzun tasarım/analiz gövdeleri (#0 Faz B, #5, #14, #17, #23, #26, #30, #32, #43, #44, #46; 12 Ara 2026'da `ROADMAP.md`'den bölündü, başlıklar ROADMAP'te işaretçiyle duruyor; madde KAPANINCA `roadmap-arsiv.md`'ye) | `docs/decisions/roadmap-acik-ayrintilar.md` |
| App Store Connect — kapanmış vaka anlatıları (`.p8` sagası, 24.2 zincirinin koşuları, kare boru hattının kuruluşu). §16 (Guideline 2.1 reddi + cevap kağıdı) 18 Ara 2026'da buraya taşındı (kullanıcı kararı); ⚠ geri kalan cevap kağıdı `marketing/app-store/console-formlari.md`'de KALDI | `docs/decisions/app-store-gecmis.md` |
| Doküman boyutu — bölme günlüğü (hangi dosya ne zaman, hangi kuralla bölündü) | `docs/decisions/doc-size-history.md` |
| Komutlar — ~50 doğrulayıcı/üretici `npm run` betiğinin tam dökümü ve ne kilitledikleri (12 Ara 2026'da buraya taşındı) | `docs/decisions/komutlar.md` |
| Doküman boyutu bütçesi ve oturum hijyeni — tam metinler (kökte özet kaldı) | `docs/decisions/doc-size-budget.md` · `docs/decisions/session-hygiene.md` |

**Yeni bir dated not eklerken:** eğer not, kod tabanında HER YERDE geçerli
bir kural/değişmez tarif ediyorsa (Türkçe harf kuralı, migration disiplini,
web↔port senkron kuralı gibi) bu dosyada kalsın. Eğer belirli bir özelliğin/
bileşenin "neden böyle" gerekçesiyse, ilgili `docs/decisions/*.md` dosyasına
eklensin — yeni bir konu ise yeni bir dosya açıp yukarıdaki tabloya bir satır
ekle.

## Türkçe Dil Notu

Büyük/küçük harf dönüşümünde **mutlaka** `trUpper()` / `trLower()` (`src/utils/turkish.ts`) kullanılmalı. Native `toUpperCase()`/`toLowerCase()` i/İ ve ı/I harflerini yanlış dönüştürür.

Alfabetik sıralamada da aynı sebeple native `<`/`localeCompare()` (locale verilmeden) yerine **mutlaka** `trCompare()` (`src/utils/turkish.ts`, `localeCompare(..., 'tr')` sarmalayıcısı) kullanılmalı — aksi halde ş/ğ/ü/ö/ç/ı/İ gibi harfler yanlış sıralanır (`AdminDashboard.tsx`'teki Üyeler tablosunda zaten bu desen kullanılıyordu, `trCompare` bunu 1 Ağustos 2026'da paylaşılan bir yardımcıya çıkardı). **Arkadaş seçim listeleri** (`FriendsModal.tsx`'in Arkadaşlar/Ara & Ekle sekmeleri, `LiveGameCreateForm.tsx`'in arkadaş seçici, `FriendSuggestModal.tsx`) bu tarihte fark edilen bir hatayla düzeltildi: `fetchFriends()` (`list_friends` RPC'si) isme göre değil `responded_at desc`'e (en son kabul edilen önce) göre dönüyordu, `searchUsersForFriend`/`listUsersForFriend` ise backend'in `order by name`'i veritabanının varsayılan (Türkçe'ye özel olmayan) collation'ına güveniyordu — üçü de artık `trCompare` ile client tarafında (yeniden) sıralanıyor; "Tüm Üyeler" sayfalı listesinde bu sıralama her yeni sayfa geldiğinde TÜM birikmiş listeye uygulanıyor (yalnızca son sayfaya değil), aksi halde backend collation'ının sayfa sınırlarında Türkçe harfleri yanlış gruplaması düzelmeden kalırdı. `list_incoming_friend_requests` (Davetler sekmesi) bilerek dokunulmadı — bir seçim listesi değil, `created_at desc` (en yeni istek önce) burada daha anlamlı.
