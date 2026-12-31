# Komutlar — doğrulayıcı / üretici betik dökümü (12 Ara 2026'da kök `CLAUDE.md`'den taşındı)

> **Sınıfı `reference`:** grep'lenir. Kök `CLAUDE.md` yalnızca günlük komutları tutar; her `npm run verify-*` /
> `generate-*` betiğinin ne kilitlediği AŞAĞIDA. Tam liste ayrıca `package.json` → `scripts`.
> Birebir taşındı, satır değiştirilmedi.

```bash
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
npm run verify-harf-agi         # Harf Ağı (ROADMAP #57): sabitler (4×4 4 dk · 5×5 5 dk, en kısa 3/4, puan tablosu, kelime aralığı 40–80 / 50–100 — yayından sonra DEĞİŞMEZ), jokersiz 98 taş, komşuluk/yol, örnek tahtada çözücü (62 kelime), kısa/bilinmeyen/tekrar, üretici aralıkta + deneme sayısı, rekor sırası (CI'da)
npm run verify-kelime-avi       # Kelime Avı: havuz (5.745 = sözlükteki 5 harflilerin TAMAMI, hepsi klavyeyle yazılabilir), boyama (tekrarlayan harf), klavye rengi, seri/rekor/pas, Türkçe i/İ-ı/I (CI'da)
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
npm run verify-rekor-hesap     # Harf Ağı + Kelime Avı rekoru HESABA bağlı (ROADMAP #58): cihaz deposu SAHİP kuralı (A'nın rekoru B'ye geçmez) + birleştirme sırası + çağrı yerleri + migration'daki rekor sırası (kaynak taraması)
npm run verify-sw-update-loop    # service worker güncellemesi: yeniden yükleme DÖNGÜSÜ kapısı (derleme değişmediyse ikinci kez yükleme YOK) + çağrı yerinin kaynak taraması
npm run verify-cancel-buttons   # onay çiftleri: Vazgeç/Reddet SOLDA + `btn-cancel`, eylem SAĞDA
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
