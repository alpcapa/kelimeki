# Kelimeki

**Kelimeki**, köşe bölgeleri ve akıllı yapay zeka rakiple oynanan, mobil öncelikli **Türkçe kelime oyunudur**. Vite + React + TypeScript + Tailwind CSS ile geliştirilmiştir.

## Oyun

- **13×13 tahta** — çapraz kelime yerleştirmeli klasik bir tahta oyunu mekaniği; ortadaki 5×5 altın bölge her kelimeyi x2 yapar, tam merkez ayrıca X3 (üç kat kelime).
- **Köşe bölgeleri** — Her oyuncu 4×4'lük bir köşeden başlar (2 kişilik oyunda sol-üst ↔ sağ-alt, 4 kişilik oyunda dört köşenin her biri bir oyuncuda). İlk hamle köşenin ev işaretli tek karesine değmek zorundadır. İlk hamleden sonra bir rakibin bölgesine taş koymanın hiçbir ön koşulu yok — her zaman serbest.
- **Genişleyen bölge** — Bir oyuncunun bölgesi 4×4 köşeyle sınırlı değil; köşesinden başlayıp yalnızca kendi taşlarıyla ortogonal olarak bağlı hücrelere doğru genişler, her hamleden sonra yeniden hesaplanır. Rakip bölgesine vergi ödeyerek konan bir taş, kendi zincirine bağlıysa artık oynayanın bölgesine geçer.
- **Bölge vergisi** — Bir hamle rakip bölgesinin içine düşerse (girme) ya da dışarıdan sınırına bitişik olursa (değme), hamlenin puanından bir pay bölge sahibine aktarılır. Etkileşilen rakip bölge sayısına (n) göre: n=1'de 2/3 oynayanda kalır, 1/3 bölge sahibine gider; n=2'de yarısı oynayanda kalır, kalan yarısı iki sahip arasında eşit bölünür (kişi başı 1/4); n=3'te 1/3 oynayanda kalır, kalan 2/3 üç sahip arasında eşit bölünür (kişi başı 2/9) — genel formül `basePts*(n+1)/(6n)`. Hamle öncesinde onay penceresi gösterilir.
- **Akıllı YZ** — Rafından heceleyebildiği, sözlükçe geçerli en yüksek puanlı hamleyi arar; çapraz kelimeleri de doğrular.
- **Zorluk (Kolay · Normal · Zor)** — Yapay Zeka oyununun başında seçilir ve oyun boyunca değişmez (4 kişilikte üç YZ'ye birden). Normal = en iyi hamle; Kolay = en iyi 4 hamleden rastgele biri; Zor = GENİŞ aramayla en iyi hamle (paralel diziş + çok çapalı kelime — Normal'in hiç denemediği hamle sınıfları; YZ↔YZ'de Normal'i %70-72 yeniyor, ROADMAP #23 Faz 5). k-lig puanı seviyeye göre: birinci Kolay +1 / Normal +2 / Zor +4, 4 kişilikte ikinci 0 / +1 / +2, teslim her seviyede -2. Canlı oyunda seviye yok (Normal). YZ oyununun kartlarında ve tahta altındaki şeritte seviye rozeti (Kolay yeşil · Normal turuncu · Zor kırmızı); Canlı oyunda rozet yok. Web ve Flutter portunda aynı seçici/rozet/puan (parite testli).
- **Tam sözlük** — TDK Güncel Türkçe Sözlük (12. baskı) kaynaklı **~63 bin oynanabilir kelime**, anlamlarıyla birlikte.
- **Türkçe alfabe** — Ç, Ğ, İ, Ö, Ş, Ü dahil tam harf dağılımı ve puanlar. Joker (`?`) desteklenir. Torba, oyuncu sayısından bağımsız olarak sabit 100 taş.
- **Bingo bonusu** — 7 taşın tamamını tek hamlede kullanınca +25 puan.
- **k-lig ödül & rütbe sistemi** — Puana bağlı 9 kademeli rütbe mührü (Çaylak 0 → Meraklı 50 → Oyuncu 100 → Usta 250 → Şampiyon 500 → Destan 1000 → Efsane 2500 → Uzaylı 5000 → Kozmik 10000 — damga güncel puandan türetilir, puan gerilerse kademe de düşer; Kozmik en üst kademedir) ve aynı eşiklere bağlı tek seferlik ödüller (**ödül = eşik/10**: 50 → +5, 100 → +10, 250 → +25, 500 → +50, 1000 → +100, 2500 → +250, 5000 → +500, 10000 → +1000; verilen ödül puan sonradan gerilese de geri alınmaz). Ödül/rütbe/100'lük puan eşikleri, damga+konfeti animasyonlu bir kutlama banner'ıyla bir kez bildirilir; rütbe gerilerse üzgün bir bilgilendirme banner'ı çıkar. Kademelerin ve ödüllerin tam listesi oyun içindeki "Nasıl oynanır?" ekranında da var.
- **Dokunmatik** — Mobil öncelikli düzen; harf seç → kareye dokun → **Oyna**.

## Teknoloji

- [Vite 6](https://vite.dev/)
- [React 18](https://react.dev/) + TypeScript
- [Tailwind CSS](https://tailwindcss.com/)
- [Supabase](https://supabase.com/) — opsiyonel (auth, lider tablosu, istatistikler)
- [Vercel](https://vercel.com/) ile dağıtım

## Geliştirme

```bash
npm install      # bağımlılıkları yükle
npm run dev      # geliştirme sunucusu (http://localhost:5173)
npm run build    # üretim derlemesi (dist/)
npm run preview  # derlemeyi yerelde önizle
npm run lint     # TypeScript tip kontrolü
npm run test     # Playwright testleri (tests/*.spec.ts — duman + yazı ölçeği)

# Birim test çatısı yok; riskli saf mantık ayrı doğrulama betikleriyle sınanır:
npm run verify-cloud-save-mirror # bulut kaydının çevrimdışı karar mantığı
npm run verify-fetch-my-games    # oyun geçmişi: ağ hatası ↔ boş liste ayrımı
npm run verify-random-games       # Rastgele Oyuncu: kova sınıflandırması, açık koltuk ≠ YZ, rozetler değişmez
npm run verify-live-games-load    # canlı oyun listesi: düşen istek sessizce tekrarlanır
npm run verify-shared-realtime    # canlı oyun aboneliği: üç çağıran → tek Realtime kanalı
npm run verify-tutorial-script   # "oynayarak öğren" tanıtımı: senaryo gerçek motorda oynatılır (ekrandaki puanlar dahil)
npm run verify-demo-board        # karşılama katmanındaki tanıtım tahtaları + ilk ekran kesiti sözlüğe karşı doğrulanır
npm run verify-remaining-tiles   # "Kalan Taşlar" dökümü ↔ oyun sonu raf düşümü
npm run verify-swap-invariants   # taş değiştirme: taslak taşlar yok olmuyor + senkron seçimi düşürüyor + torbada kalandan fazla taş değiştirilemiyor
npm run verify-edge-engine-parity # motorun üçüncü kopyası (Edge Function) src/'den ayrışmadı mı
npm run verify-error-reporting   # istemci hata telemetrisi: ne kaydedilir/kaydedilmez, tekrar bastırma, hız sınırı
npm run verify-away-return       # "uzun aradan sonra öne dönüş = ekrana yeniden giriş" eşiği
npm run verify-chat-read         # Canlı sohbetin okundu kararı (sunucu ↔ cihaz damgası)
npm run verify-funnel-events     # Huni v2: eski cihaz → `mevcut`, İstanbul günü, gizlilik metni bayrağı + olay listesi ↔ SQL
npm run verify-web-journey       # Web ziyaretçi yolculuğu: misafir/üye kapısı + adım listesi ↔ SQL

# Üretilmiş dosyalar — kaynağı değişince ELLE yeniden üretilir:
npm run generate-logo-paths  # LogoMark.tsx + portun logo_mark_data.dart'ı (tek komut, iki taraf)
npm run generate-klig-paths  # KLigMark.tsx + portun klig_mark_data.dart'ı
npm run generate-icons       # favicon / app icon (public/) — og-image DEĞİL
npm run generate-og-image    # public/og-image.png (sosyal paylaşım kartı)
npm run generate-play-assets # Play mağaza ikonu + öne çıkan görsel + Promotional content kartı (1920×1080)
npm run generate-store-header # marketing/store/ — mağaza başlık görseli (4096×2304, ≤1 MB)
npm run preview-store-frames  # App Store karelerinin YEREL önizlemesi (iPhone + iPad, ~14 sn, Linux) — mağazaya giden set yine CI'ın
npm run generate-golden-vectors  # Flutter portu parite fixture'ları (motor değişince ZORUNLU)
npm run generate-meanings-db     # meanings.json → portun SQLite asset'i
npm run verify-league-tiers      # k-lig kademe/ödül tablosu: migration SQL'i ↔ TS
npm run verify-league-points     # k-lig puan tablosu (Kolay/Normal/Zor): SQL ↔ TS ↔ Dart
npm run verify-beyin-ligi        # Beyin Ligi giriş eşiği (5 oyun): SQL view ↔ TS (↔ Dart)
npm run verify-own-row-pin       # k-lig: sabit "senin sıran" satırı kararı (satır yüklü ama görünmüyorsa gösterilir)
npm run simulate-ai-levels       # YZ seviye kadranı: üretimin findAIMoves+pickTopMove çiftiyle "en iyi N'den rastgele" ↔ Normal, YZ↔YZ (ROADMAP #23)
npm run generate-initial-main-view-golden # giriş sekmesi kuralı: web→port davranış golden'ı
npm run generate-demo-board-dart # karşılama tahtası → portun tanıtım ekranı için demo_board_data.dart
```

`npm run test` kritik yolu kontrol eder (uygulama açılıyor, oyun başlıyor, YZ
oynuyor, SPA fallback çalışıyor) — kapsamlı bir paket değil. Canlı oyun,
mesajlaşma, e-posta bildirimleri gibi iki gerçek oturum ve gerçek gelen kutusu
gerektiren akışların elle koşulan kontrol listesi: [`TESTING.md`](TESTING.md) (admin paneli kontrolleri: [`docs/testing-admin.md`](docs/testing-admin.md), mesajlaşma: [`docs/testing-mesajlasma.md`](docs/testing-mesajlasma.md), k-lig: [`docs/testing-klig.md`](docs/testing-klig.md)).

Flutter portunun kendi testleri `mobile/app`'te `flutter test` ile koşar
(veri katmanı sahte uçlarla sınanır); gerçek Supabase/platform davranışının
cihazda koşulan listesi: [`mobile/TESTING.md`](mobile/TESTING.md) (hesap: [`mobile/docs/testing-hesap.md`](mobile/docs/testing-hesap.md), tarihli sürüm turları: [`mobile/docs/testing-surum-turlari.md`](mobile/docs/testing-surum-turlari.md), arkadaşlık + Canlı oyun turları: [`mobile/docs/testing-arkadaslar-canli.md`](mobile/docs/testing-arkadaslar-canli.md); tarihli etkileşim/görünüm turları: [`mobile/docs/testing-ux-turlari.md`](mobile/docs/testing-ux-turlari.md); telemetri/huni satırları: [`mobile/docs/testing-olcum.md`](mobile/docs/testing-olcum.md); k-lig: [`mobile/docs/testing-klig.md`](mobile/docs/testing-klig.md)). Derlemeyi
(imzasız iOS + Android APK + web) doğrulayan GitHub Actions iş akışı
`mobile/**` dokunan her PR'da ve `main`e her push'ta otomatik koşar:
`.github/workflows/mobile-build.yml`.

Web tarafında `lint`+`build`+`test`'i koşturan ayrı bir iş akışı var
(18 Ağustos 2026'da eklendi — `src/**`/`scripts/**`/`tests/**` dokunan her
PR'da ve `main`e her push'ta): `.github/workflows/web-ci.yml`. Aynı iş akışı
2 Eylül 2026'dan beri **mobil test paketini de** koşuyor (`parite` işi):
mobil testlerin bir bölümü web kaynak dosyalarını okuyor, yani saf bir web
değişikliği bir mobil testi düşürebiliyor — bir kez düşürdü de.

## Proje Yapısı

```
src/
├── main.tsx                     # ince kabuk: fontlar + derleme kimliği + "karşılama katmanı mı, uygulama mı" kararı
├── boot.tsx                     # uygulamanın gerçek açılışı (React ağacı, PWA, /game//davet path eşlemesi) — main.tsx DİNAMİK import eder
├── components/
│   ├── Board.tsx                # 13×13 oyun tahtası (köşe renkleri, dinamik bölge hatları, bonus bölgesi)
│   ├── Rack.tsx                 # oyuncunun harf kutusu
│   ├── Tile.tsx                 # tek harf bileşeni
│   ├── GameHeader.tsx           # skor, sıra göstergesi
│   ├── HintBubble.tsx           # arayüz öğesine çapalı eğitim balonu (menü/hamleler/torba/mesaj)
│   ├── GameOver.tsx             # oyun sonu ekranı
│   ├── Setup.tsx                # oyun başlangıç / oyuncu kurulum ekranı
│   ├── LogoMark.tsx             # "kelimeki" logosu — statik SVG path (üretilmiş, bkz. scripts/generate-logo-paths.mjs), font bağımsız
│   ├── UserMenu.tsx             # hesap menüsü (giriş / hesap ayarları / skor kartı)
│   ├── TutorialGame.tsx         # ilk oyunda açılan "oynayarak öğren" tanıtımı — raylı, 4 sahne, gerçek motorla oynanır (kendi useReducer'ı; kayıt/telemetri/k-lig ÇALIŞMAZ). "Nasıl oynanır?" penceresinden TEKRAR de oynanır (o modda kapanışta oyun başlamaz)
│   ├── HarfAgi.tsx              # "Harf Ağı" ekranı (4×4/5×5 harf tahtası, 4/5 dk, komşu harfleri sürükleyerek kelime; boy başına rekor, girişliyse hesaba bağlı (#58); motora dokunmaz)
│   ├── KelimeAvi.tsx            # "Kelime Avı" ekranı (5 dk, 6 hamlede 5 harfli kelimeyi bul; sanal 29 harfli klavye; kendi state'i, rekor girişliyse hesaba bağlı (#58); motora dokunmaz)
│   ├── HamleAvi.tsx             # "Hamle Avı" bulmaca ekranı (3 dk, en iyi hamleyi bul; kendi useReducer'ı — kayıt/k-lig ÇALIŞMAZ); Setup ana sayfasında `HamleAviButton.tsx` (mini oyun kartları) + `SetupModeCards.tsx` (iki asıl oyun kartı) + `KIcon.tsx` (favicon'dan altı çizgili "k") + `SetupLogo.tsx` (alt ekranlarda logo + "← Geri")
│   ├── HelpModal.tsx            # nasıl oynanır sayfası (artık kendiliğinden AÇILMIYOR — tanıtım onun yerini aldı; Yardım linkinden ve /nasil-oynanir/ten erişilir)
│   ├── AuthModal.tsx            # giriş / kayıt / şifre sıfırlama
│   ├── PasswordResetPage.tsx    # sifre.kelimeki.com sayfası: web'den istenen sıfırlama linki (neden ayrı adres: utils/passwordHost.ts; açılışı bootPassword.tsx)
│   ├── ResetPasswordModal.tsx   # şifre sıfırlama e-postasındaki bağlantıdan sonra yeni şifre belirleme
│   ├── AccountSettingsModal.tsx # profil düzenleme (avatar, kullanıcı adı) + "Hesabımı Sil" girişi
│   ├── DeleteAccountModal.tsx   # hesabı uygulama içinden silme onayı (açılışta kuru çalıştırma raporu)
│   ├── PasskeySection.tsx       # Hesap Ayarları'ndaki "Passkey'ler" bölümü: liste · ekle · sil (ROADMAP #43)
│   ├── ScoreCard.tsx            # oyuncu istatistikleri
│   ├── ScoreStatsSection.tsx    # "Oyuncu / Oyun İstatistikleri" kutu ızgarası (ScoreCard ve PlayerScoreCard ortak)
│   ├── RecentGamesSection.tsx   # Setup'taki "Yapay Zeka"/"Arkadaşınla" sekmelerinde son 5 biten oyun listesi
│   ├── GameHistoryModal.tsx     # geçmiş oyunların listesi (kalp: favori · balon: sohbet arşivi · dosya: hamle dökümü · karta tıkla: tahta önizlemesi), Tümü/Favoriler filtresi
│   ├── GameBoardPreview.tsx     # bir oyunun bitiş anındaki tahtasının salt-okunur önizlemesi
│   ├── MoveHistoryModal.tsx     # oyun geçmişi (hamle hamle)
│   ├── ChatThread.tsx           # oyun içi mesajlaşma: paylaşılan sohbet baloncuğu listesi (canlı + arşiv)
│   ├── ChatModal.tsx            # oyun içi mesajlaşma: Canlı oyunda gerçek sohbet penceresi (yalnızca Canlı oyunlar)
│   ├── ChatRulesModal.tsx       # Sohbet Kuralları onayı: ilk mesajdan önce BİR KEZ (metin `utils/chatRules.ts`te)
│   ├── ChatSettingsModal.tsx    # oyun içi mesajlaşma Faz 2: kişi engelleme / rapor etme ayarları (ChatModal'ın dişli ikonundan açılır)
│   ├── GameChatHistoryModal.tsx # oyun içi mesajlaşma: bitmiş bir oyunun dondurulmuş sohbet kaydının salt-okunur görünümü
│   ├── Leaderboard.tsx          # lider tablosu (k-lig) — Puan Ligi / Beyin Ligi sekmeleri
│   ├── BeyinLigiList.tsx        # k-lig'in OHP alt ligi (puansız, ≥5 oyun)
│   ├── KLigMark.tsx             # "k-lig" logosu — statik SVG path (üretilmiş, bkz. scripts/generate-klig-paths.mjs), font bağımsız
│   ├── RankSeal.tsx             # k-lig rütbe rozeti (kurdeleli roset SVG — k-lig satırları, Skor Kartı başlığı, tanıtım sayfası, ödül banner'ı)
│   ├── RankInfoModal.tsx        # Skor Kartı'ndaki mühre dokununca açılan rütbe bilgi popup'ı (puan + ödül payı + sıradaki hedef)
│   ├── RewardBanner.tsx         # k-lig kutlama/düşüş banner'ı (rütbe atlama · puan eşiği ödülü · 100'lük kilometre taşı · rütbe gerileme — damga+konfeti animasyonu)
│   ├── LeagueRewardsHost.tsx    # görülmemiş league_rewards kayıtlarını çekip tek birleşik RewardBanner gösteren sürücü
│   ├── CountBadge.tsx           # ortak kırmızı sayaç rozeti (sekme başlıkları, "Arkadaşlar" satırı vb.)
│   ├── MeaningModal.tsx         # kelime anlamı penceresi
│   ├── RemainingTilesModal.tsx  # torbada kalan taşlar
│   ├── WildcardModal.tsx        # joker taşı harf seçimi
│   ├── FeedbackModal.tsx        # görüş/şikayet bildirme formu
│   ├── AdminDashboard.tsx       # admin paneli: üyeler, oyunlar, büyüme (aktif oyuncu/aktivasyon/retention/kaynak hunisi/tanıtım turu/oyun dağılımı/YZ dengesi), geri bildirim + şikayetler (yalnızca is_admin); metrik tanımları "?" rozetlerinin açtığı popup'ta
│   ├── MemberMessageModal.tsx   # admin panelinden bir üyeye serbest metinli mesaj gönderme compose modalı
│   ├── AdminBlockedWordsModal.tsx   # admin paneli Şikayetler → "Kelime Süzgeci": küfür süzgecinin listesi (ekle/çıkar; süzgeç SUNUCUDA, ROADMAP #37)
│   ├── AdminChatTranscriptModal.tsx # admin paneli Şikayetler sekmesi: bitmiş bir Canlı oyunun tam sohbet dökümü
│   ├── PlayerScoreCard.tsx      # bir oyuncunun ScoreCard'ının salt-okunur görünümü (admin panelinden ve k-lig'den açılır)
│   ├── GrowthChart.tsx          # admin büyüme grafiği (generic zaman serisi çizgi grafiği)
│   ├── StackedBucketChart.tsx  # admin yığılmış çubuk grafiği — "Aktif Saatler" (2 saatlik dilimler) VE "Aktif Günler" (haftanın günleri) ortak kullanıyor; kova sözlükleri de burada
│   ├── SplitPieChart.tsx       # admin pasta grafiği — "Oyun Dağılımı"nın iki pastası (Oyun Tipi · Masa) aynı bileşenden; efsane aynı zamanda tablo (etiket + ham sayı + yüzde)
│   ├── PrivacyModal.tsx         # gizlilik politikası
│   ├── TermsModal.tsx           # kullanım koşulları
│   ├── Modal.tsx                # paylaşılan modal kabuğu
│   ├── ActionIcons.tsx          # Oyun ekranı alt buton satırı: ikonlar + ortak sınıf (ikon üstte, yazı altta)
│   ├── ActionSheet.tsx          # iOS tarzı alttan açılan aksiyon menüsü (ör. tahta önizlemesi → Paylaş/Kapat)
│   ├── SharedGamePage.tsx       # herkese açık /game/:id sayfası (girişsiz de erişilebilir)
│   ├── FriendsModal.tsx         # Arkadaşlar penceresi — sekmesiz tek ekran: davet (doğrudan paylaşım), arama, gelen istek kartları, OYNA + ⋯ menüsü
│   ├── InviteShareFallback.tsx  # paylaşım sayfası olmayan tarayıcıda "WhatsApp'ta gönder" + "Linki kopyala"
│   ├── ScrollArea.tsx  # kendi içinde kayan liste + HER ZAMAN görünen ince kaydırma çubuğu (iOS çubuğu yalnızca kaydırırken gösteriyor)
│   ├── FriendInvitePage.tsx     # herkese açık /davet/:token sayfası (girişsiz de erişilebilir) — davet kartı + oyunun tanıtımı (tahta/ikonlar landing/ ile tek kaynak)
│   ├── LiveGamesTab.tsx         # Canlı sekmesi: davet bekleyen/aktif/rakip bekleyen oyun listesi + Kabul/Reddet + girişsiz uyarı penceresi
│   ├── LiveGameCreateForm.tsx   # Canlı oyun kurulumu: oyuncu sayısı + oyuncu renginde koltuk kartları + arkadaş seçici + davet gönderme
│   ├── actionButton.ts          # Setup'ın turuncu "Yeni Oyun Başlat" düğmesi (YZ + Arkadaşınla listeleri) — "altta sabit" iOS Safari'de denendi, geri alındı
│   ├── FriendSuggestModal.tsx   # bir Canlı davet kabul edildikten sonra, henüz arkadaş olunmayan katılımcılara toplu istek gönderme önerisi
│   ├── FriendModerationModal.tsx # arkadaş satırındaki 🚫/🚩 rozetinden açılan geri alma paneli (sessizden çıkar / raporu geri çek)
│   ├── BlockedUsersModal.tsx     # "Engellediklerim": engellediğin/şikayet ettiğin HERKES (arkadaş olmayan dahil) → Engeli Kaldır / Şikayeti Geri Çek
│   ├── BlockConfirmModal.tsx     # "Engelle" onayı — arkadaşlık isteği kartı + oyun daveti kartı ortak kullanır
│   ├── OnlineGameScreen.tsx     # gerçek Canlı oyun ekranı — Board/Rack/GameHeader'ı Supabase state'ine (Realtime) bağlar
│   ├── RelationIcons.tsx        # arkadaşlık ilişkisi ikonları (ekle · bekliyor · kabul et · çıkar) — FriendsModal ve PlayerScoreCard ortak; üçünün path'i Flutter portuyla aynı fonttan, "bekliyor" (kişi + kum saati) elle çizildi ve porta parite testiyle bağlandı
│   ├── Avatar.tsx               # profil fotoğrafı bileşeni
│   ├── RandomGamesStrip.tsx     # Rastgele Oyuncu: "Devam Edenler" üstündeki yatay ilan şeridi (Kabul) + benim bekleyen ilanım için "Bekliyor n/N" satırı
│   ├── PlayerAvatarRow.tsx      # oyun kartlarında "N Kişilik Oyun" başlığı yerine geçen katılımcı avatarları (YZ → robot, misafir → "?")
│   ├── PlayerBadge.tsx          # renkli oyuncu sıra/koltuk rozeti
│   ├── AiLevelBadge.tsx         # YZ zorluk rozeti (Kolay/Zor; Normal'de render edilmez) — 4 oyun kartı + Setup "devam eden oyun" satırı
│   ├── LandscapeBlock.tsx       # TAM EKRAN, kapatılamaz "Telefonunuzu dikeye çevirin" bloğu — ölçüt YATAY DEĞİL yetersiz YÜKSEKLİK (iPad bloklanmaz), metin alanı odaktayken bastırılır (klavye viewport'u kısaltıyor); TEK mount noktası boot.tsx
│   ├── ErrorBoundary.tsx        # kök seviye React crash yakalayıcı
│   ├── LoadingNote.tsx          # ortak "Yükleniyor…" göstergesi (Flutter portundaki KLoadingNote ile birebir)
│   └── AppStoreStrip.tsx        # ana ekrandan açılan uygulamada "mağazada" şeridi
├── game/
│   ├── types.ts       # GameState, Player, Tile tipleri
│   ├── constants.ts   # tahta sabitleri, köşe hesapları, bonus konumları
│   └── gameReducer.ts # useReducer ile oyun durum makinesi
├── data/
│   ├── words.ts          # Türkçe kelime listesi (~63 bin kelime, üretilmiş)
│   ├── wordSetLoader.ts  # words.ts'i ayrı bir chunk olarak lazy-load eder
│   ├── meanings.json     # kelime → anlamlar (tembel yüklenir, ~6,2 MB — service worker precache'inde BİLEREK yok)
│   ├── meanings.ts       # anlam yükleyici
│   └── tiles.ts          # Türkçe harf dağılımı ve puanlar (100 taş)
├── utils/
│   ├── validator.ts    # kelime doğrulama, bölge kuralları, puanlama
│   ├── ai.ts           # YZ oyuncu mantığı
│   ├── board.ts        # tahta yardımcıları (kelime bulma, hücre key)
│   ├── boardSnapshot.ts # oyun sonu tahtasının games.board_snapshot JSON'una serileştirilmesi/geri yüklenmesi
│   ├── bag.ts          # taş torbası (buildBag, drawTiles)
│   ├── outline.ts      # bölge/bonus dış hat SVG path üretimi
│   ├── dailySeries.ts  # günlük serilerde boş günleri sıfırla doldurur + İstanbul günü (admin line grafikleri)
│   ├── turkish.ts      # trUpper / trLower (i/İ, ı/I dönüşümü) + trCompare (Türkçe alfabetik sıralama)
│   ├── random.ts       # karıştırma
│   ├── ranking.ts      # oyun sonu sıralama (teslim olanlar en sona)
│   ├── gameRecord.ts   # buildGameRecord — bir GameState'ten games tablosuna yazılacak kaydı üretir (canlı oyun bitişi ve gecikmeli terk-edilme kaydı ortak)
│   ├── gameStorage.ts  # devam eden oyunun localStorage kalıcılığı + terk temizliği (yalnızca misafir/girişsiz kullanıcı — girişli kullanıcı sunucudaki local_game_saves'i kullanır, cihazlar arası + çoklu oyun, bkz. lib/api.ts)
│   ├── cloudSaveMirror.ts # girişli kullanıcının devam eden oyunu için offline ayna/önbellek/silme kuyruğu (write-behind) + saf karar fonksiyonları
│   ├── gameSync.ts      # bitmiş oyunlar için çevrimdışı/misafir kuyruğu
│   ├── feedbackSync.ts # geri bildirim formu için çevrimdışı kuyruk
│   ├── onboarding.ts   # ilk açılış / tanıtım / zoom balonu bayrakları + bağlamsal ipuçlarının kararı (pickOnboardingHint)
│   ├── dragFeel.ts     # sürükleme jestinin "hissi" (eşikler, parmağın üstünde kaldırma, hayalet görseli) — App + OnlineGameScreen + TutorialGame ortak
│   ├── tutorialScript.ts # tanıtımın senaryosu: 4 sahne + rakibin 4 cevabı, senaryolu torba/raf, beklenen puanlar (npm run verify-tutorial-script kilitler)
│   ├── harfAgi.ts / harfAgiStore.ts # Harf Ağı saf mantığı (puan tablosu, komşuluk/yol, sözlük ağacıyla çözücü, kelime aralıklı tahta üretici, rekor) + cihaz deposu (+ hesap sahibi/birleştirme, #58); `npm run verify-harf-agi` · `verify-rekor-hesap`
│   ├── kelimeAvi.ts / kelimeAviStore.ts # Kelime Avı saf mantığı (havuz, boyama, klavye rengi, seri/rekor/pas) + cihaz deposu (+ hesap sahibi/birleştirme, #58); `npm run verify-kelime-avi` · `verify-rekor-hesap`
│   ├── hamleAvi.ts / hamleAviStore.ts # Hamle Avı saf mantığı (doğru/yanlış, seri-rekor, görülenler) + cihaz deposu; banka `data/hamleAviBank.json` (npm run generate-hamle-avi-bank; npm run verify-hamle-avi bankayı motorla yeniden çözer)
│   ├── visitTracking.ts # anonim misafir ziyaret kimliği, cihaz/standalone tespiti, UTM kaynağı
│   ├── deviceLabels.ts # admin cihaz tablolarının saf etiketleyicileri: model KODUNDAN marka (SM- → Samsung), platform/OS sürümü etiketleri + iki açılır ağaç (marka→model, cihaz→OS sürümü) (npm run verify-device-labels kilitler)
│   ├── adminGroups.ts  # admin AÇILIR tablolarının gruplayıcıları: `?ref=` etiketi → kanal (ig-bio → Instagram, fbi → Diğer) ve (platform, sürüm) ağacı + sürümün SAYISAL sıralaması (npm run verify-admin-groups kilitler)
│   ├── platform.ts     # bu istemcinin platformu ('web') — telemetri, tek kaynak
│   ├── offlineNotice.ts # sunucuya ulaşılamadığında gösterilen metinler + ağ hatası tespiti (Flutter portuyla testli olarak senkron)
│   ├── shareBoardImage.ts # bir DOM düğümünü (tahta önizlemesi) paylaşılabilir PNG'ye çevirir (html-to-image)
│   ├── shareLink.ts    # ?ref=arkadas etiketli davet linki + native paylaşım/panoya kopyalama (Setup ve karşılama katmanı ORTAK — iki ayrı uygulama sessizce ayrışmasın diye)
│   ├── boardZoom.ts    # tahtanın çift dokunuşla 2× büyütülmesi: çift dokunuş dedektörü, pan sınırlama, transform matrisi (saf; portun board_zoom.dart'ıyla senkron)
│   ├── boardFit.ts     # tahtanın YÜKSEKLİK bütçesi — "geniş ama kısa" viewport'ta (açık katlanabilir, yatay tablet, kısa dizüstü) raf ve butonlar ekranın altında kalmasın diye; ölçülmüş sabitler + `LandscapeHint`in eşiği
│   ├── draftRescue.ts  # ıskalanan dokunuşu en yakın taslak taşa yönlendirir (npm run verify-draft-rescue)
│   ├── ghostClick.ts   # bir jestin ardından gelen "hayalet" click'i yutar (dokunmatikte compat mouse olayları O ANDAKİ DOM'a düşer) — dört çağrı yeri ortak
│   ├── errorReporting.ts # istemci hata telemetrisi (client_errors) — beklenen durumlar BİLEREK kaydedilmez, saatte 10 kayıt tavanı (zaman penceresi, süreç ömrü DEĞİL)
│   ├── chunkReload.ts   # eski derlemeden kalan sayfa: silinmiş JS parçasında TEK kendiliğinden yeniden yükleme (döngü sınırı localStorage + derleme kimliği)
│   ├── errorMessage.ts  # kullanıcıya gösterilen hata metninin son kapısı: ham makine çıktısı (504 gövdesi, SQLSTATE dökümü) yerine Türkçe cümle, ham metin telemetriye (Flutter portuyla testli olarak senkron)
│   ├── chatRead.ts      # Canlı sohbetin okundu kararı — sunucu (`online_game_chat_reads`) ↔ cihaz damgasının büyüğü; kapı `verify-chat-read`
│   ├── chatRules.ts     # Sohbet Kuralları onayı — metin + sürüm (`CHAT_RULES_VERSION`) tek kaynak; ilk mesajdan önce BİR KEZ, hesaba bağlı (`accept_chat_rules`)
│   ├── funnelEvents.ts  # Huni v2 — cihaz başına anonim olaylar (`funnel_events`: land/visit/signup/game_start/game_finish), admin'de kohort tablosu; kapı `verify-funnel-events`
│   ├── webJourney.ts    # Web ziyaretçi yolculuğu — sekme başına oturum + cihazın anonim kodu (`web_sessions.anon_id`, 18 Ekim 2026; admin Huni v2 "Mağaza (cihaz)"), admin'de "nerede ayrıldı"; kapı `verify-web-journey`
│   ├── pageVisible.ts   # Web telemetrisinin ortak eşiği: sayfa hiç GÖRÜNMEDEN hiçbir ping gitmez (uygulama içi tarayıcının arka plan yüklemesi ziyaret sayılmasın)
│   ├── storeLinks.ts    # mağaza rozetleri (ROADMAP #26): URL'ler (`null` = yayında değil → rozet HİÇ çizilmez), sıra (App Store önce — Apple'ın yazılı kuralı) ve yerleşim ölçüleri
│   ├── friendInvite.ts # bekleyen arkadaşlık davet token'ı kuyruğu + davet linki/metni (`?ref=arkadas`) + WhatsApp adresi
│   ├── liveGameRequest.ts # "bu arkadaşla oyun kur" isteği (Arkadaşlar → OYNA): App kurulum ekranına döner, LiveGamesTab formu ön seçimli açar
│   ├── csvExport.ts    # admin paneli tabloları/grafikleri için CSV indirme yardımcısı
│   ├── beyinLigi.ts    # Beyin Ligi eşiği (BEYIN_LIGI_MIN_GAMES) — SQL view ↔ Dart ile verify-beyin-ligi kilitler
│   ├── leaguePoints.ts # k-lig puanı hesaplama — (rank, count, surrendered, level); SQL league_points_for ↔ Dart ile verify-league-points kilitler
│   ├── aiLevel.ts      # YZ zorluğunun ürün yüzü: etiketler, Setup'ta seçilebilir seviyeler (üçü de), null→Normal ayrıştırma
│   ├── leagueRank.ts   # k-lig rütbe kademeleri (Çaylak→Kozmik, 9 kademe: eşik/renk/ödül — sunucudaki _award_league_rewards VE portun league_rank.dart'ı ile ELLE senkron, üç kopya)
│   ├── randomGames.ts     # Rastgele Oyuncu saf kuralları: kova süzgeci, açık koltuk ≠ YZ, esnek kadro, şerit süzgeci (`npm run verify-random-games`)
│   ├── pendingLiveGames.ts # Canlı taraftaki "bekleyen iş" sayısı (bekleyen davet + sırası sende olan oyun) — Setup rozeti ve PWA ikon rozeti ortak
│   ├── gameListOrder.ts # devam eden oyun/davet listelerinin sıralaması: "sıra bende" bitmeye en yakın ÜSTTE, "sıra rakipte" en geç ÜSTTE, son tarihi olmayan en sona (npm run verify-game-list-order; portun game_list_order.dart'ıyla senkron)
│   ├── scoreLine.ts    # kart altı puan satırının HİZASI (devam eden + son oynanan kartlar): her puan kendi avatarının tam altında — hücre eni avatar adımı, kaydırma binişmenin yarısı (portun score_line.dart'ıyla aynı formül)
│   ├── recentGameAvatars.ts # "Son Oynananlar" satırındaki rakip avatarının çözümü — eşleme OYUNLA sınırlı (donmuş players anlık görüntüsü user_id taşımadığından isimle eşleme yanlış yüz gösterebilirdi)
│   ├── headToHead.ts   # skor kartındaki kafa kafaya oran çubuğunun dilimleri — kümülatif yuvarlama, üç dilim TAM 100 eder (npm run verify-head-to-head; portun head_to_head.dart'ıyla senkron)
│   ├── rematchSlots.ts # "Tekrar Oyna" kadrosu: ilk koltuk ÇAĞIRAN, YZ'ler SONDA (create_online_game'in üç kısıtı) — oyun ekranı ve oyun geçmişi ORTAK kullanır (npm run verify-rematch-slots; portun rematchSlots'uyla senkron)
│   └── profileFields.ts # cinsiyet seçenekleri, GG/AA/YYYY ↔ ISO tarih dönüşümü (AuthModal ve AccountSettingsModal ortak)
├── legal/            # SPA dışındaki statik sayfaların üreticisi — /gizlilik/, /kullanim-kosullari/,
│                    # /hesap-silme/ (hukuki) + /nasil-oynanir/ (SEO; içeriği HelpModal'dan ithal).
│                    # Sayfa yollarının tek kaynağı scripts/static-pages.js: hem sayfa tipini
│                    # hem service worker'ın gezinme fallback muafiyet listesini besler
├── landing/
│   ├── Landing.tsx     # karşılama katmanının tamamı (derleme/dev zamanında statik HTML'e render edilip index.html'e gömülür) — SUNUCUDA render edilir, hook/olay/tarayıcı globali YOK
│   ├── BolgeKesiti.tsx # ilk ekrandaki 7×5 tahta kesiti — bölge dış hattı oyunun buildRoundedOutlinePath'iyle (ROADMAP #41)
│   ├── LandingLogo.tsx # logoyu üç kez çizmek için SVG sprite'ı (path verisi LogoMark'tan; üç ham kopya gzip'te 10 KB yiyordu)
│   ├── OzellikIkonlari.tsx # "Neler var" bölümündeki altı özellik ikonu — Material DEĞİL, ilkel şekillerden (portun ozellik_ikonlari.dart'ıyla ELLE senkron)
│   ├── ilkEkranKesiti.ts # kesitin haritası/harfleri (SAAT · KUL) — npm run verify-demo-board sözlüğe karşı sınar; porta ÜRETİLMEZ
│   ├── demoBoard.ts    # tanıtım tahtalarının (2 ve 4 kişilik) taşları — gerçek Board.tsx ile render edilir, npm run verify-demo-board ile sözlüğe karşı doğrulanır; ikisi de npm run generate-demo-board-dart ile porta üretilir
│   └── render.tsx      # renderToStaticMarkup sarmalayıcısı — Vite eklentisi (scripts/landing-plugin.js) Node'da çağırır
├── fonts/
│   ├── *.css              # kendi sunucumuzdan servis edilen @font-face tanımları (main.tsx import eder)
│   └── files/             # .woff2 dosyaları — mplus-rounded-1c-800-subset.woff2 ÜRETİLMİŞ
│                          # (yalnızca RankSeal'ın harfi; yeniden üretimi: docs/decisions/league-system.md → "Rütbe Rozeti Fontu")
├── hooks/
│   ├── useAuth.tsx        # Supabase auth context
│   ├── useModalA11y.ts    # modal odak hapsi, Escape, dialog yığını
│   ├── useInviteShare.ts  # "Arkadaşını davet et": link önceden alınır, dokununca sistem paylaşım sayfası
│   ├── usePlayerDirectory.ts  # oyuncu arama + "Tüm oyuncular" sayfalı listesi (Arkadaşlar penceresi ↔ canlı oyun formu ortak)
│   ├── useOnlineStatus.ts # çevrimiçi/çevrimdışı durumu izler
│   ├── useNicknameAvailability.ts # takma isim uygunluğu (debounce'lu RPC kontrolü, AuthModal + AccountSettingsModal ortak)
│   ├── useAppIconBadge.ts # PWA ikonu üzerinde Badge API ile kırmızı yuvarlak/beyaz sayı rozeti
│   ├── useRankScores.tsx  # isimlerin yanındaki rütbe mührü için k-lig puanı (toplu, leaderboard view'ı)
│   ├── useBoardZoom.ts    # tahta zoom'unun React tarafı (durum, tanıtım balonu gösterimi, sürükleme sırasında devre dışı)
│   └── useOnboardingHints.ts # eğitim balonu SIRASI (menü → anlam → zoom → hamleler → torba → mesaj), iki oyun ekranı
└── lib/
    ├── supabase.ts        # Supabase istemcisi
    ├── api.ts             # saveGame, fetchLeaderboard, auth, fetchMeaning
    ├── kelimeAviApi.ts    # Kelime Avı tur sonucu ölçümü (kelime_avi_events; anonim) + hesaba bağlı rekor (kelime_avi_stats RPC'leri, #58)
    ├── harfAgiApi.ts      # Harf Ağı tur sonucu ölçümü (harf_agi_events; anonim) + hesaba bağlı rekor (harf_agi_stats RPC'leri, #58)
    ├── pwa.ts             # PWA/service worker yardımcıları
    └── database.types.ts  # şema tipleri

.claude/                   # oturum başlangıç hook'u: npm install + Flutter SDK +
                           # pub get (Dart testleri yerelde koşabilsin)
docs/decisions/            # karar kayıtları: tarihli "neden böyle" anlatıları, grep'lenir (dizin: CLAUDE.md → "Karar Kayıtları")
├── komutlar.md            # ~50 doğrulayıcı/üretici `npm run` betiğinin tam dökümü (README'deki liste kısaltma)
├── roadmap-acik-ayrintilar.md  # ROADMAP.md'deki açık maddelerin uzun tasarım gövdeleri
└── roadmap-arsiv.md       # kapanmış ROADMAP maddeleri (aktif cilt; -cilt-1/-cilt-2 dondurulmuş) · product-backlog.md: sonraya bırakılan fikirler (Kelime Avı dahil)

marketing/                 # reklam/tanıtım + mağaza çıktıları — üretilmiş görsel/metin;
                           # uygulamaya girmez (node scripts/sponsored-post/build.mjs)
├── meta-reklam/           # ücretli Meta (IG+FB) kampanya planları — kurgu, metin, etiket, karar kuralı
└── store/                 # mağaza listeleme görselleri (npm run generate-store-header)

mobile/                    # Flutter (iOS+Android) portu — ayrıntı: mobile/CLAUDE.md
├── kelimeki_core/         # oyun motorunun saf Dart portu (web motoruna eşitliği
│                          # golden vector testleriyle kanıtlı: dart run test/run_all.dart)
└── app/                   # Flutter uygulaması: Yapay Zeka'ya karşı oyun uçtan uca
    │                      # oynanabilir (kurulum/tahta/raf/sürükle-bırak, kurallar,
    │                      # kelime anlamı, hamle geçmişi), Supabase oturumu
    │                      # (giriş/kayıt/şifre sıfırlama), bulut kayıt senkronu,
    │                      # skor kartı/k-lig (rütbe mührü, ödül banner'ı),
    │                      # oyun geçmişi (tahta önizlemesi, beğeni, sohbet
    │                      # arşivi, hamle dökümü, paylaşma), Son Oynadıklarım,
    │                      # Görüş Bildir, arkadaşlık sistemi (davet linki dahil),
    │                      # Canlı (çok oyunculu) oyun: davet/kabul + gerçek
    │                      # zamanlı tahta + oyun içi mesajlaşma (engelleme/
    │                      # raporlama dahil), ilk açılış tanıtımı (4 sayfalık
    │                      # IntroScreen — web'in karşılama katmanının porta
    │                      # taşınan hikâye kısmı), push bildirimleri (FCM —
    │                      # izin akışı Canlı sekmesindeki gerçek bağlama
    │                      # bağlı) ve kayıt onayı linkinin uygulamaya
    │                      # dönmesi (App Links). Admin paneli BİLİNÇLİ
    │                      # olarak yok.
    ├── assets/dictionary/ # üretilmiş asset'ler: words_tr.txt (kaynak
    │                      # src/data/words.ts — npm run generate-golden-vectors)
    │                      # ve meanings.db (npm run generate-meanings-db)
    ├── lib/src/ui/intro/  # ilk açılış tanıtımı; demo_board_data.dart ÜRETİLMİŞ
    │                      # (kaynak src/landing/demoBoard.ts —
    │                      # npm run generate-demo-board-dart)
    ├── lib/src/ui/tutorial/ # ilk OYUNDA açılan "oynayarak öğren" tanıtımı —
    │                      # web TutorialGame/tutorialScript'in ikizi; senaryo
    │                      # ve metinler web kaynağından test/tutorial_parity_test
    │                      # ile kilitli, senaryo Dart motorunda oynatılıyor
    ├── lib/src/ui/kelime_avi/ # "Kelime Avı" (web KelimeAvi.tsx ikizi) + util/kelime_avi.dart + storage/kelime_avi_store.dart;
    │                      # kurallar/metinler web kaynağına karşı kilitli (test/kelime_avi_parity_test)
    ├── lib/src/ui/harf_agi/ # "Harf Ağı" (web HarfAgi.tsx ikizi) + util/harf_agi.dart + storage/harf_agi_store.dart;
    │                      # sabitler/metinler/örnek tahtalar web kaynağına karşı kilitli (test/harf_agi_parity_test)
    ├── lib/src/ui/hamle_avi/ # "Hamle Avı" (3 dk, en iyi hamleyi bul) — web HamleAvi.tsx ikizi;
    │                      # banka assets/hamle_avi/bank.json web dosyasının BAYT-EŞİT kopyası
    │                      # (test/hamle_avi_parity_test kilitler), çözücü Dart motorunda
    └── assets/fonts/      # Space Grotesk / Space Mono / Nunito (web'le aynı aileler)
                           # + MPLUSRounded1c-ExtraBold-subset.ttf — YALNIZCA k-lig
                           # rütbe rozetinin harfi; ÜRETİLMİŞ (alt kümelenmiş),
                           # web'in src/fonts/files/ kopyasıyla aynı subset
```

## Supabase (opsiyonel)

Çevrimiçi özellikler (kullanıcı hesapları, lider tablosu, istatistikler, kelime anlamları) Supabase ile sağlanır. Anahtarlar ayarlı değilse oyun **çevrimdışı** olarak sorunsuz çalışır.

**Şema** `supabase/migrations/` altındadır (kronolojik, artan sırada — en güncel şema için hepsi sırayla uygulanır). İlk dört migration temel şemayı kurar:

- `20260628090000_init.sql` — `profiles`, `games`, `words` tabloları; `leaderboard` & `player_stats` view'ları; RLS politikaları; auth trigger'ı; `is_valid_word` RPC.
- `20260628090100_seed_words.sql` — başlangıçtaki çekirdek kelime listesi.
- `20260628090200_add_word_meanings.sql` — `pos` ve `meanings` sütunları ile `word_meaning` RPC.
- `20260628090300_seed_dictionary.sql` — TDK Güncel Türkçe Sözlük'ten kelimeleri anlamlarıyla yükler.

Sonraki migration'lar `player_stats`/`leaderboard` view'larını, oyun istatistiklerini (en uzun kelime, en iyi hamle, sıralama/`total_score` lig puanı, teslim olma cezası vb.) ve sözlük düzeltmelerini kademeli olarak ekler — güncel listeyi görmek için klasöre bakın.

**Migration'ları uygulama:**

```bash
supabase link --project-ref xvqlizifakkkoqahaxsg
supabase db push
```

> Bu depoda CI ile otomatik migration akışı yok; production'a uygulama şu an Claude Code oturumları tarafından Supabase MCP (`apply_migration`) ile elle yapılıyor — detay ve senkron kuralları için `CLAUDE.md`'ye bakın.

**İstemci yapılandırması** — `.env.example` dosyasını `.env` olarak kopyalayıp doldurun:

```bash
VITE_SUPABASE_URL=https://xvqlizifakkkoqahaxsg.supabase.co
VITE_SUPABASE_ANON_KEY=sb_publishable_...   # Project Settings → API
```

**Edge Functions** (`supabase/functions/`) — Supabase MCP (`deploy_edge_function`) ile deploy edilir, `supabase functions deploy` CLI akışı kullanılmaz. Şu anki fonksiyonlar:

- `_shared/email.ts` — gerçek bir fonksiyon değil, Brevo'yla e-posta gönderen tüm fonksiyonların paylaştığı ortak kod (Brevo çağrısı, HTML escape, iki gönderen sabiti ve iki alt not metni). Her deploy çağrısında ilgili fonksiyonun `files` listesine ayrıca eklenir (Supabase her fonksiyonu kendi bağımsız paket olarak dağıttığından).
- `_shared/push.ts` — yine gerçek bir fonksiyon değil: FCM HTTP v1 ile mobil uygulamaya push bildirimi gönderen ortak kod (servis hesabı → RS256 JWT → OAuth2 token → gönderim; token önbellekli). `FCM_SERVICE_ACCOUNT` secret'ı tanımlı değilse tüm yüzey sessizce kapalı kalır. Hiçbir genel fonksiyonu FIRLATMAZ — push, e-postanın yanında **ikincil** bir kanal ve onu düşürmesi kabul edilemez. Google `UNREGISTERED`/`INVALID_ARGUMENT` dönerse çağıran, ölü token'ı `push_tokens`tan siler.
- `feedback-reply/` — admin panelinden bir görüş bildirimine yanıt gönderildiğinde çağrılır; Brevo'nun Transactional Email API'siyle (SMTP değil, ayrı bir `BREVO_API_KEY` Edge Function secret'ı ile) yanıtı gönderenin e-postasına iletir ve `feedback.reply`/`replied_at`/`replied_by` alanlarını günceller.
- `admin-send-message/` — admin panelinin Üyeler tablosundan bir üyeye elle yazılan serbest metinli mesajı (konu + gövde) aynı Brevo API'siyle gönderir; bir feedback kaydına bağlı olmadığından DB'ye bir şey yazmaz.
- `play-ai-turn/` — Canlı (online) bir oyunda sırası gelen YZ koltuğunun turunu tamamen sunucuda oynar; YZ'nin gerçek rafı bu sayede hiçbir zaman tarayıcıya gönderilmez (bkz. `docs/decisions/live-game.md`, "Canlı Oyun — Faz 3"). `_game/` altındaki `ai.ts`/`validator.ts`/`board.ts`/`constants.ts`/`types.ts`/`turkish.ts`/`tiles.ts`/`wordSet.ts` kopyalarını kullanır — `src/`'deki kaynaklar değişirse elle senkronize edilmeli.
- `notify-friend-request/` / `notify-game-invite/` — bir arkadaşlık isteği ya da Canlı oyun daveti oluşturulduğunda alıcıya işlemsel (marketing_consent'e bağlı olmayan) bir e-posta bildirimi gönderir; aynı Brevo API'sini kullanır. Best-effort/fire-and-forget çağrılır (`src/lib/api.ts`), bir e-posta hatası isteğin/davetin kendisini etkilemez. Detay için `CLAUDE.md`'deki "İşlemsel e-posta bildirimleri" bölümüne bakın.
- `notify-deadline-warnings/` — Canlı oyunda sırası gelen oyuncuya (48 saatlik `turn_deadline`) ve YZ'ye karşı devam eden oyunlara (7 günlük terk-edilme penceresi) süre 24 saatten az kalınca hatırlatma gönderir. E-postanın YANINDA (yerine değil) mobil uygulamaya push bildirimi de atar — alıcının `profiles.push_notifications_enabled` tercihi ve `push_tokens` satırları varsa. Projenin ilk `pg_cron` + `pg_net` job'u — kullanıcı etkileşimine bağlı diğer "hafif" desenlerin aksine (`check_turn_timeout` gibi) 15 dakikada bir kendiliğinden tetiklenir, `verify_jwt: false`.
- `notify-friend-request-reminders/` — 3 gün cevapsız kalan arkadaşlık isteklerine tek seferlik bir hatırlatma e-postası gönderir. İkinci `pg_cron` job'u, günde bir kez (08:00 UTC) tetiklenir. Detay için `CLAUDE.md`'deki "Arkadaşlık isteği hatırlatma e-postası" bölümüne bakın.
- `notify-turn-timeout-surrender/` — bir Canlı oyunda sırası gelen oyuncu 48 saat içinde hamle yapmayıp otomatik teslim olduğunda (ve bu, oyunun gerçekten bittiği ana denk geldiğinde) ilgili oyunculara -2 k-lig cezasını bildirir. `check_turn_timeout` RPC'sinden `net.http_post` ile SQL içinden tetiklenir, `verify_jwt: false`.
- `notify-local-game-abandoned/` — Yapay Zeka'ya karşı 7 gün boyunca hiç hamle yapılmayıp terk edilmiş sayılan bir yerel oyunun -2 k-lig cezasını hesap sahibine bildirir; `saveGame` gerçek bir `surrendered:true` kaydı eklediğinde tetiklenir.
- `notify-account-banned/` / `notify-account-unbanned/` — admin bir hesabı dondurduğunda/dondurmayı kaldırdığında ilgili kullanıcıya bildirim gönderir.
- `notify-welcome/` — e-posta adresini doğrulayan yeni üyeye hoş geldiniz e-postası gönderir; `verify_jwt: false` (Postgres tarafından tetikleniyor).
- `sweep-unconfirmed-accounts/` — 20. saatte tek seferlik hatırlatma gönderir, 48. saatte hâlâ doğrulanmamış hesabı siler (üçüncü `pg_cron` job'u, saatlik, `verify_jwt: false`). Kural: kimse uyarılmadan silinmez.
- `notify-admin-alerts/` — kritik istemci hatası uyarısı: 15 dakikada bir tarar (çökme ≥3 cihaz/saat · herhangi bir hata ≥10 cihaz/saat · oturum fırtınası), admine push + e-posta; her sabah 09:00'da günlük özet e-postası. Karar SQL'de (`admin_alert_scan`/`admin_alert_daily`), aynı hata 24 saatte bir kez (`admin_alerts`). `pg_cron`, `verify_jwt: false`.
- `delete-my-account/` — kullanıcının KENDİ hesabını uygulama içinden silmesi (Apple 5.1.1(v) + Play'in veri silme şartı). Kimliği çağıranın kendi JWT'siyle doğrular, sonra service-role ile `delete_account_cascade` RPC'sini çağırır, `avatars` kovasındaki dosyaları siler ve `auth.admin.deleteUser` ile hesabı kapatır. `dryRun` bayrağıyla hiçbir şey silmeden sayan bir KURU ÇALIŞTIRMA modu var — onay penceresi bunu gösteriyor. Kaskadın tamamı ve kararları: `docs/decisions/account-deletion.md`.
- `inbound-email/` — `destek@kelimeki.com` kutusuna gelen cevapların HABERİNİ `support_inbox` tablosuna yazar (admin panelindeki "Zoho" rozetinin sayacı). Brevo Inbound Parsing webhook'u tarafından çağrılır, `verify_jwt: false` — tek koruma `?key=` parametresindeki `INBOUND_EMAIL_SECRET`; sır tanımsızsa fonksiyon 503 ile kapalı kalır. **Mail gövdesi saklanmaz**, mailin asıl yeri Zoho kutusudur.

Altı işlemsel bildirim türü (`notify-friend-request`, `notify-friend-request-reminders`, `notify-game-invite`, `notify-deadline-warnings`, `notify-turn-timeout-surrender`, `notify-local-game-abandoned`) alıcının `profiles.email_notifications_enabled` tercihine (varsayılan açık, Hesap Ayarları'ndan kapatılabilir) bağlıdır — kapalıysa gönderim sessizce atlanır. Hesap güvenliği/admin yazışması niteliğindeki diğer fonksiyonlar (`notify-account-banned`/`notify-account-unbanned`, `feedback-reply`, `admin-send-message`) bu tercihe bakmadan her zaman gönderilir.

E-posta gönderen fonksiyonlar **iki gönderenden birini** kullanır (25 Ağustos 2026 kararı, ayrıntı: `docs/decisions/support-email.md`):

- **`noreply@kelimeki.com`** — yukarıdaki tüm `notify-*`/`sweep-*` bildirimleri ve Supabase Auth şablonları. Bu adres gerçekten cevaplanamaz (Zoho'da karşılığı olan bir kutu/grup yok, yazılan mail geri döner), bu yüzden maillerin altında "bu adrese gönderilen yanıtlar okunmaz, bize destek@kelimeki.com adresinden ulaş" notu vardır.
- **`destek@kelimeki.com`** — `feedback-reply` ve `admin-send-message`, yani bir insanın yazdığı mailler. Gerçek bir Zoho posta kutusu: kullanıcı "Yanıtla" derse cevap oraya düşer. `sendBrevoEmail`'in `sender` parametresi verilmezse noreply@ kullanılır, yani destek gönderenini açıkça geçmek gerekir.

Kullanıcının doğrudan yanıtı **admin panelinde okunmaz** — mailin asıl yeri Zoho kutusudur. Panel yalnızca haber verir: Geri Bildirim sekmesinin alt sekme satırındaki küçük "Zoho" düğmesi, üstünde kırmızı sayılı rozet, tıklanınca sayaç sıfırlanıp Zoho gelen kutusu açılır (sayacı `inbound-email` → `support_inbox` besler). İkinci bir yol olarak destek maillerinin altındaki "siteden de yazabilirsin" linki `kelimeki.com/?contact=1&re=<id>`'e gider; `App.tsx`'teki bir effect bu parametreleri okuyup genel "Görüş Bildir" formunu (`FeedbackModal`, `source="general"`) otomatik açar ve yeni mesajı `feedback.related_to` ile önceki mesaja bağlar — bu yol Zoho'ya DEĞİL doğrudan admin paneline düşer. `admin-send-message` kendi gönderdiği mesajı da `feedback`'e (`origin: 'admin'`) yazar, böylece "kime ne yazıldığı" panelde kalıcı olarak görünür.

## Sözlük Verisi

Kelimeler ve anlamları **TDK Güncel Türkçe Sözlük (12. baskı)** kaynaklıdır;
[ogun/guncel-turkce-sozluk](https://github.com/ogun/guncel-turkce-sozluk) (MIT lisansı) üzerinden alınmıştır. Ham dökümdeki çok sözcüklü maddeler birleştirilir ("dulavrat otu" → "dulavratotu"); ardından yalnızca Türk alfabesi harfleri içeren 2–25 harfli tokenlar tutularak süzülür. Çok sözcüklü atasözü/deyim/özel isim gibi oynanamayacak maddeler sonradan ayrıca temizlenmiştir (bkz. `supabase/migrations/2026071913*_remove_*`), bu yüzden güncel liste ilk süzülen haliyle aynı değildir — **~63 bin oynanabilir kelime**. TDK'de eksik olan başlıca dünya ülkesi/başkent/dil adları `scripts/proper-nouns.mjs`, GTS'te hiç geçmeyen diğer oynanabilir sözcükler `scripts/extra-words.mjs`, var olan bir kelimeye eklenen günlük dildeki anlamlar ise `scripts/extra-meanings.mjs` ile tamamlanır — üçü de `npm run augment-dictionary` ile 100 MB'lık GTS kaynağı indirilmeden uygulanabilir.

> ⚠ **Kaynak depo artık erişilemiyor (12 Aralık 2026'da doğrulandı):** `raw.githubusercontent.com/ogun/guncel-turkce-sozluk/...` **404** dönüyor (depo silinmiş ya da gizlenmiş olabilir; bizim repomuzdan hiçbir şey silinmedi). **Üretilmiş çıktılar bu repoda duruyor** (`src/data/words.ts`, `src/data/meanings.json`, `mobile/app/assets/dictionary/*`, `supabase/migrations/20260628090300_seed_dictionary.sql`) ve oyun bunlardan çalışıyor — yani uygulama etkilenmiyor. Etkilenen tek şey sıfırdan yeniden üretim: ham `gts.json` repoda yok (~100 MB, bilerek eklenmedi) ve indirme adresi ölü. Yeni kelime/anlam, `docs/decisions/dictionary.md`'deki elle ekleme prosedürüyle girer. MIT lisans atfı yukarıda korunuyor. Kaynağın başka bir yerde yaşadığı (fork/arşiv) bulunursa aşağıdaki adres güncellenir.

Üretilen dosyaları yeniden oluşturmak için (kaynak erişilebilir olduğunda):

```bash
# 1) Kaynağı indir ve aç
curl -sSL -o gts.json.tar.gz \
  https://raw.githubusercontent.com/ogun/guncel-turkce-sozluk/master/sozluk/v12/v12.gts.json.tar.gz
tar xzf gts.json.tar.gz

# 2) Veri dosyalarını üret
GTS_JSON=./gts.json npm run build:dict
```

## Dağıtım

Depo Vercel'e bağlanıp doğrudan dağıtılabilir; `vercel.json` Vite ön ayarlarını içerir. Main branch'e merge otomatik deploy tetikler.

---

İyi oyunlar!
