# Mobil Portun Klasör Yapısı — açıklamalı ağaç

**4 Eylül 2026'da `mobile/CLAUDE.md`'den BURAYA taşındı.** Gerekçe doküman
boyutu bütçesi (kök `CLAUDE.md` → "Doküman Boyutu Bütçesi"): o dosya `auto`
sınıfında, yani HER TURDA bağlama yükleniyor ve 80 KB'lık uyarı bandına
girmişti. Bu ağaç tek başına **24,5 KB** — dosyanın %30'u — ve içeriğinin
büyük kısmı dosya başına tarihli "neden böyle" notu, yani her turda değil
**o dosyaya dokunurken** gereken bilgi. Kesme noktası yine boyut değil
içeriğin türü: `mobile/CLAUDE.md`'de her yerde geçerli KURAL kalır, burada
dosya başına AYRINTI yaşar.

⚠ **Ağacın hiçbir satırı değiştirilmeden taşındı** — atıflar kırılmasın
diye (repodaki önceki bölmelerin kuralı).

**Nasıl okunur:** baştan sona DEĞİL, `grep` ile. Bir dosyanın nerede
durduğunu ya da yanındaki uyarıyı ararken:
`grep -n "push_repo" mobile/docs/klasor-yapisi.md`

**Nasıl güncellenir:** port işine yeni bir dosya/klasör girdiğinde bu ağaca
da bir satır ekle — `mobile/CLAUDE.md`'nin "Parça Bitirme Kontrol Listesi"
2. maddesi bunu buraya yönlendiriyor. Özet ağaç (klasör düzeyinde) orada
duruyor; bir KLASÖR eklenirse ikisi de güncellenir.

---

```
mobile/
  CLAUDE.md                  # bu dosya
  app/                       # Flutter uygulaması (iskelet — aşağıdaki bölüm)
    pubspec.yaml             # kelimeki_core (path) + supabase_flutter +
                             # sqflite/shared_preferences + share_plus/
                             # path_provider (paylaşım, 5c — DİKKAT: 13
                             # Ağustos 2026'dan beri `lib/` altında
                             # path_provider importu YOK, ama SİLME:
                             # native'de geçici paylaşım dosyasını
                             # share_plus onunla yazıyor, bkz. Parça 84)
                             # + app_links
                             # (davet deep link'i, parça 8) +
                             # sqflite_common_ffi_web (YALNIZCA web test
                             # ortamı — koşullu import'un arkasında, mobil
                             # derleme onu hiç görmez; bkz. "Web Derlemesi")
    web/                     # Flutter web iskeleti (TEST ORTAMI, ürün değil).
                             # sqflite_sw.js + sqlite3.wasm ÜRETİLMİŞ
                             # (`dart run sqflite_common_ffi_web:setup`) ama
                             # derlemede ağa çıkılmasın diye repoda tutulur.
    assets/icon/             # ÜRETİLMİŞ (elle düzenlenmez) — kaynak
                             # public/icon.svg (web), `node
                             # mobile/scripts/generate-app-icon-masters.mjs`
                             # yeniden üretir. iOS AppIcon/Android mipmap-*/
                             # splash'in ARA kaynağı — bkz. "Uygulama İkonu
                             # / Splash".
    assets/dictionary/words_tr.txt
                             # ÜRETİLMİŞ (elle düzenlenmez) — kaynak
                             # src/data/words.ts; `npm run generate-golden-vectors`
                             # yeniden üretir. SIRA words.ts'teki WORD_LIST
                             # sırasıdır ve DEĞİŞMEZ SÖZLEŞMEDİR (aşağı bkz.).
                             # Uygulama paketinin İÇİNDE, çünkü Flutter paket
                             # kökü dışından asset kabul etmez — kelimeki_core
                             # testleri de TEK kopya kalsın diye buradan okur.
    assets/fonts/            # Space Grotesk / Space Mono / Nunito (web'le aynı
                             # aileler) + MPLUSRounded1c-ExtraBold-subset.ttf:
                             # ÜRETİLMİŞ alt küme, YALNIZCA rütbe rozetinin
                             # harfi; web'in src/fonts/files/ kopyasıyla aynı
                             # subset (yeni bir kademe harfi eklenirse ikisi de
                             # yeniden üretilmeli — bkz. Parça 114)
    lib/main.dart            # portre kilidi + bootstrap + runApp
    lib/src/
      bootstrap.dart         # AppServices: sözlük Future'ı + supabase + sürüm kapısı
      config/env.dart        # --dart-define SUPABASE_URL/ANON_KEY; appVersion sabiti
      config/version_gate.dart # app_config.mobile_min_supported_version kontrolü (fail-open)
      data/dictionary_loader.dart # rootBundle + Isolate.run → SetWordSource
      data/supabase_client.dart   # anahtar yoksa null → tam offline mod (web'deki configured)
      data/online_api.dart   # submit_move sarmalayıcısı: p_move_id UUID + retry
      data/online_games_api.dart # Canlı oyun davet/kabul: list_my_online_games/
                             # create/respond RPC'leri + sıra/son-tarih +
                             # "hafif süpürme" + Realtime aboneliği + kova
                             # filtreleri/süre etiketleri (saf fonksiyonlar)
                             # + Rastgele Oyuncu: `OnlineSlot` açık koltuk
                             # (`isOpen`/`isHuman`), `RandomListing`/
                             # `MyRandomGame`/`RandomGameResult` + altı RPC
      data/cloud_save_repo.dart   # local_game_saves senkronu (girişli YZ oyunları)
      data/game_record.dart  # buildGameRecord portu (`games` satırı) — `ai_level`
                             # YALNIZCA doluysa yazılır (Normal = alan yok; fikstür
                             # `web_game_record.json` bayt-bayt buna dayanır)
      data/games_api.dart    # games/game_finishes + dayanıklı kuyruk/flush +
                             # beğeni (toggle/stats/likers/list_liked_games) +
                             # dondurulmuş sohbet (messages/chat_flags)
      data/device_stamp.dart # anon_id + kaynak etiketi ('app', ya da deep
                             # link'ten gelen gerçek ?ref=) — huninin DÖRT
                             # adımı da BU TEK damgadan besleniyor, yani bir
                             # ekranın unutması mümkün değil (22 Eyl 2026)
      data/visits_api.dart   # guest_visits pingi — huninin "Gelen" adımı.
                             # ⚠ Üç değişmez REPO'nun içinde (yalnız oturum
                             # KAPALIYKEN + günde bir kez + fire-and-forget);
                             # çağıran (ui/app.dart) koşul YAZMAZ
                             # + device_visits pingi (girişli DAHİL, ayrı
                             # günlük damga — admin "Cihaz" kartları, #40)
      data/device_info.dart  # OS sürümü + model (device_info_plus) — web'in
                             # söz dağarcığıyla: iOS `iPhone`/`iPad` GENEL
                             # kategori (makine kodu DEĞİL), Android model kodu
      data/funnel_api.dart   # Huni v2 mobil yarısı (funnel_events): land ·
                             # visit · signup · game_start · game_finish.
                             # ⚠ "önceden iz" bootstrap'ta errorReporter'dan
                             # ÖNCE donar; parite: funnel_events_parity_test
      data/install_referrer.dart # Play Install Referrer okuması (Android) →
                             # land kanalı (`channelFromInstallReferrer`,
                             # funnel_api.dart; Parça 218)
      data/install_source_stamp.dart # referrer → DeviceStamp.source (first-touch,
                             # eski cihazda da bir kez; `land`a dokunmaz; #46-1)
      data/stats_api.dart    # player_stats / leaderboard / my_leaderboard_rank
      data/league_rewards_api.dart # k-lig ödül/rütbe kayıtları (league_rewards
                             # + mark_league_rewards_seen) — kutlama banner'ı
      data/feedback_api.dart # Görüş Bildir: submit + kuyruk + flush + rate limit
      data/friends_api.dart  # arkadaşlık RPC'leri + davet linki üretimi/çözümü
      data/friend_invite_inbox.dart # gelen davet linkleri → pending_events
      data/chat_api.dart     # Canlı oyun sohbeti + sessize alma/raporlama
                             # (ChatRepo/ChatGateway) — yalnız Canlı oyunlar
      data/push_repo.dart    # push token yaşam döngüsü (kayıt/yenileme/
                             # temizlik) — İKİ dikiş: PushMessaging (FCM) ve
                             # PushTokenStore (push_tokens tablosu). DEĞİŞMEZ:
                             # tabloda satır varsa o cihaz bildirim GÖSTEREBİLİR.
                             # ⚠ Onarımı TETİKLEYEN yer app.dart'taki _HomeGate:
                             # açılış + `resumed` + oturum değişimi. Burada
                             # 28 Ağustos 2026'ya kadar "her açılışta kendini
                             # onarır" yazıyordu ve YANLIŞTI — çağrı yalnızca
                             # Canlı sekmesinin _reload()'undaydı (Parça 159)
      data/push_gateways.dart # yukarıdaki iki dikişin GERÇEK uçları
                             # (firebase_messaging ↔ Supabase upsert) +
                             # izinDurumu(AuthorizationStatus) eşlemesi +
                             # FirebasePushTapSource (bildirime dokunma —
                             # onMessageOpenedApp + getInitialMessage)
      # ⚠ Linkleri YALNIZCA app_links yakalar; Flutter'ın kendi rota yolu
      #   KAPALI (manifest + onUnknownRoute — 11 cihazda çöküyordu, ROADMAP
      #   Faz 7). İkinci bir yönlendirme kaynağı EKLEME.
      data/unfinished_game_reminder.dart # yarım kalan oyun hatırlatması:
                             # telefona kurulan TEK yerel bildirim (misafir dahil);
                             # native uç `kelimeki/hatirlatma` (Kotlin+Swift),
                             # adlar unfinished_reminder_parity_test'te kilitli.
      util/unfinished_reminder.dart # ↑ saf kararları (saat, "bir kez", izin)
      data/notification_shade.dart # panelde DURAN bildirimleri temizler
                             # (ROADMAP #15) — MethodChannel
                             # `kelimeki/bildirimler`, Kotlin ucu
                             # MainActivity'de. ⚠ Kanal/metot adı iki dilde
                             # ELLE yazılı: uyuşmazlık SESSİZ arıza (Dart
                             # MissingPluginException'ı yutuyor) →
                             # notification_shade_parity_test bunu zorluyor.
                             # iOS BİLEREK yok: rozet orada aps.badge'den
                             # gelir, sunucu onu hiç göndermiyor.
      data/push_taps.dart    # bildirime DOKUNMA dikişi (Faz 3):
                             # PushTapSource arayüzü + pushMessageLink
                             # (data.link → Uri, saf). PushMessaging'e
                             # BİLEREK eklenmedi — o dikiş token yaşam
                             # döngüsünün sözleşmesi, sahteleri kırardı
      data/game_link_inbox.dart # kelimeki://oyun/<id> gelen kutusu —
                             # FriendInviteInbox'un kardeşi ama KALICI
                             # DEĞİL (bildirime dokunmak anlık niyet;
                             # bayat tahta açılmaz). İki kaynak: app_links
                             # akışı + push dokunuşları. Tüketen _HomeGate
      data/signup_events.dart # Kayıt Hunisi sayacı (`signup_events`, ROADMAP
                             # #35) — web `logSignupEvent` ikizi, analytics
                             # deseni (global + configure); KİMLİKSİZ
      data/reminder_events.dart # yarım oyun hatırlatmasının sayacı (`reminder_events`,
                             # 11 Ekim 2026) — signup_events deseni; KİMLİKSİZ
                             # (anon_id GÖNDERİLMEZ → gizlilik metni değişmez);
                             # olay/kart adları migration check'iyle parite testli
      data/analytics.dart    # GA4 olay kanalı — errorReporter deseni
                             # (global tek örnek, fire-and-forget,
                             # yapılandırılmamışken no-op). Olay adları
                             # SÖZLEŞME, dosya başlığında liste
      data/analytics_gateway.dart # gerçek uç (FirebaseAnalytics.logEvent)
      data/store_update.dart # Play In-App Update — "açılışta yeni sürüm
      data/store_review.dart # uygulama içi puan isteği (in_app_review) + `maybeAskStoreReview` — kural util/review_prompt.dart (ROADMAP #42, Parça 258)
                             # varsa uyar ve yaptır". Sunucuda sürüm satırı
                             # TUTMAZ (Play'in kendisi bilir). YALNIZCA
                             # Android VE yalnızca Play'den kurulmuş pakette
                             # çalışır — yan yüklenmiş .apk'da sessizce
                             # `bilinmiyor` döner (bkz. "Güncelleme" bölümü)
      data/push_init.dart    # Firebase.initializeApp sarmalayıcısı — web ve
                             # Android/iOS DIŞI platformlarda `false` döner
                             # (GitHub Pages web derlemesi açılışta ölmesin)
      game/game_controller.dart # ChangeNotifier motor kabuğu + otomatik YZ turu
      game/game_session_host.dart # çalışan yerel oyunun OTURUMA tepki veren
                             # kabuğu: kayıt hedefini (misafir slotu ↔ bulut
                             # satırı) giriş/çıkışta DEVREDER ve 1. oyuncunun
                             # adını hesap adıyla eşitler — web App.tsx'teki
                             # iki effect'in ikizi (Parça 207).
                             # ⚠ İkizi `SetupScreen._gameRouteOpen`: oyun
                             # ekranı açıkken `migrateGuestSave` KOŞMAZ,
                             # yoksa aynı oyun iki satıra bölünür
      storage/               # SQLite + prefs katmanı (bkz. "Depolama Katmanı"):
                             # app_database (şema), app_storage (giriş kapısı),
                             # local_save_store (karantinalı kayıt), pending_queue_store,
                             # pending_event_store, chat_read_store, flags_store,
                             # live_draft_store (Canlı oyun taslağı, şema v5)
      ui/                    # app.dart, update_required_screen.dart,
                             # theme.dart (ÜRÜNÜN TEK teması — testler de
                             # `kelimekiTheme()` kullanır; M3'ün varsayılan
                             # harf aralığını sıfırlar, bkz. Parça 78),
                             # form_input.dart (TÜM giriş alanlarının tek
                             # dekorasyonu/metin stili, bkz. Parça 79),
                             # tap_target.dart (48 dp dokunma hedefi
                             # asgarisi — kMinTapTarget + TapTarget, bkz.
                             # Parça 134), text_scale.dart (sistem yazı
                             # boyutu: kMaxTextScale tavanı + buyukOlcek
                             # eşiği — bkz. "Sistem Yazı Boyutu"),
                             # loading_note.dart (ortak
                             # "Yükleniyor…" göstergesi; web
                             # LoadingNote.tsx ile birebir),
                             # devam_eden_govde.dart ("devam eden oyun"
                             # kartının ORTAK gövdesi + tipografisi —
                             # Setup'ın YZ kartı ile Canlı oyun kartı
                             # buradan beslenir; 2 Eylül 2026'da düzen
                             # private kaldığı için iki kart AYRIŞMIŞTI),
                             # ve:
      ui/auth/               # giriş-kayıt-şifremi-unuttum modalı, hesap
                             # butonu, avatar, Terms/Privacy,
                             # reset_password_modal (recovery kapısı),
                             # delete_account_modal.dart (uygulama içinden
                             # hesap silme — ROADMAP madde 2, mağaza
                             # blokeri; bkz. docs/decisions/account-deletion.md)
      ui/intro/              # intro_screen.dart — İLK AÇILIŞ ekranı:
                             # 1 Ekim 2026'dan beri TEK ekran, web'in
                             # karşılama İLK EKRANININ portu (ROADMAP #41
                             # karar 14, Parça 224; öncesi 5 slayt, Parça
                             # 116-119). Setup'ın ÖNÜNDE; ATLAMA YOK, tek
                             # çıkış "HEMEN OYNA". Tekrar açma yolu YOK
                             # (Setup'taki "Tanıtım" linki 1 Eki'de kalktı);
                             # kapısı app.dart'taki _HomeGate, bayrağı
                             # FlagsStore.seenIntro. Metinler Landing.tsx'e
                             # intro_screen_test ile KİLİTLİ.
                             #   bolge_kesiti.dart — ilk ekrandaki 7×5 tahta
                             #     kesiti (web BolgeKesiti.tsx); verisi
                             #     ilkEkranKesiti.ts'e testle kilitli, dış
                             #     hat buildRoundedOutlinePath.
                             #   demo_board_data.dart — ÜRETİLMİŞ (kaynak
                             #     src/landing/demoBoard.ts;
                             #     npm run generate-demo-board-dart). ⚠ 1 Eki
                             #     2026'dan beri tanıtım ekranı KULLANMIYOR;
                             #     üretici + parite testi ayakta.
                             #   ozellik_ikonlari.dart — "Neler var"
                             #     özellik ikonları; web OzellikIkonlari.tsx
                             #     ile ELLE senkron (icon_parity_test). ⚠ 1
                             #     Eki 2026'dan beri tanıtım ekranı
                             #     KULLANMIYOR.
      ui/game/               # tahta/raf/header/modaller (oyun ekranının
                             # tamamı) + board_zoom.dart (çift dokunuşla 2×
                             # zoom + pan; algılayıcı `clock.now()` kullanır
                             # — DateTime.now() sahte saatte ilerlemez,
                             # bkz. Parça 175) + board_fit.dart (tahtanın
                             # YÜKSEKLİK bütçesi + taş puntosu tavanı; web
                             # `boardFit.ts`/`index.css` ile birebir, kapı
                             # board_fit_test.dart — Parça 215) + PAYLAŞILAN küçük parçalar:
                             # hint_bubble.dart — öğeye çapalı eğitim
                             #   balonu (`HintAnchor`, OverlayPortal; web
                             #   HintBubble.tsx) + onboarding_hints.dart —
                             #   iki oyun ekranının balon SIRASI sayacı
                             #   (`OnboardingHintScheduler`; web
                             #   useOnboardingHints) — 1 Ekim 2026.
                             # modal_shell (KModal — başlıklı 360px pencere),
                             # dialog_shell (KDialogCard — 384px onay/uyarı
                             # kartı; İKİSİ AYRI, web'de de öyle),
                             # neo_box/neo_button, player_badge,
                             # player_avatar_row, action_sheet, count_badge,
                             # drag_feel (sürükleme HİSSİ — üç ekranın ortak
                             # sabitleri, web dragFeel.ts ikizi), pulse_ring
                             # (Tailwind tile-pulse eşleniği — tanıtımın
                             # hedef kareleri/vurgulu raf taşları)
      ui/hamle_avi/          # "Hamle Avı" (ROADMAP #48, 3 Kasım 2026): hamle_avi_screen
                             # — web HamleAvi.tsx portu; tanıtımla AYNI yalıtım
                             # (kendi GameController'ı, kayıt/k-lig ÇALIŞMAZ, motora
                             # action eklenmedi). Sürükleme/joker/zoom game_screen
                             # ile aynı jest (drag_feel ortak). Açan yer setup_screen
                             # (`_HamleAviButonu`, en üstte).
      util/hamle_avi.dart    # saf mantık + Dart çözücüsü (web hamleAvi.ts +
                             # hamleAviSolve.ts ikizi); banka `assets/hamle_avi/
                             # bank.json` web dosyasının BAYT-EŞİT kopyası
      storage/hamle_avi_store.dart # cihaz deposu (rekor/görülenler/ÇÖZÜLENLER/tanıtım tercihi)
      data/hamle_avi_api.dart # RPC (hamle_avi_get/report) + hamle_avi_events
                             # ölçümü; `kHamleAviServerEnabled` web bayrağıyla AYNI
      data/kelime_avi_api.dart # kelime_avi_events ölçümü (ROADMAP #56): KelimeAviGateway +
                             # kelimeAviEventRow (sütunlar web kelimeAviApi.ts ile AYNI)
      ui/kelime_avi/         # "Kelime Avı" (ROADMAP #54, 12 Aralık 2026): kelime_avi_screen
                             # — web KelimeAvi.tsx portu; Hamle Avı ile AYNI yalıtım
                             # (motor/sunucu yok, rekor yalnız cihazda). Sanal 29 harfli
                             # klavye (sistem klavyesi açılmaz) + iPad fiziksel klavyesi.
                             # Açan yer setup_screen (`_MiniOyunlar`; 15 Ara 2026'ya
                             # kadar `_HamleAviButonu` içindeki ikinci `_AviGirisi`).
      util/kelime_avi.dart   # saf mantık (web kelimeAvi.ts ikizi: boyama, klavye
                             # renkleri, rekor sırası, seri/pas). ⚠ enum SIRASI ok/near/no
                             # rank'in TERSİ — `_rank` kullan, `index` değil
      storage/kelime_avi_store.dart # cihaz deposu (rekor/son cevaplar/tanıtım tercihi)
      ui/harf_agi/           # "Harf Ağı" (ROADMAP #57, 15 Aralık 2026): harf_agi_screen —
                             # web HarfAgi.tsx portu; Kelime Avı ile AYNI yalıtım. Sayfa
                             # KAYMAZ (sürükleme `Listener`la, dış kaydırıcıyla jest yarışı
                             # olmasın); kaydırılan tek şey kelime kutusu. Açan yer
                             # setup_screen (`_MiniOyunlar`).
      util/harf_agi.dart     # saf mantık (web harfAgi.ts ikizi: puan tablosu, yol, trie
                             # çözücü, aralıklı tahta üretici, rekor sırası)
      storage/harf_agi_store.dart # cihaz deposu (boy başına rekor/son boy/tanıtım tercihi) + hesaba bağlı rekor: `owner`/`claimFor`/`mergeWithServer` (#58)
      data/harf_agi_api.dart # tur sonucu ölçümü (`harf_agi_events`, #57): gateway + saf satır
                             # üretici; web harfAgiApi.ts ikizi (`harf_agi_parity_test` kilitler)
      ui/tutorial/           # ilk OYUNDA açılan "oynayarak öğren" tanıtımı
                             # (Onboarding Faz 4, 7 Eylül 2026): tutorial_script
                             # (senaryo — web tutorialScript.ts ikizi, parite
                             # testi web kaynağını okur) + tutorial_game (ekran —
                             # kendi GameController'ı; kayıt/bulut/telemetri/
                             # k-lig ÇALIŞMAZ, motora action eklenmedi). Kapı
                             # util/onboarding.dart, açan yer setup_screen.
      ui/score/              # skor kartı, k-lig, oyuncu kartı, oyun geçmişi,
                             # score_box_row (paylaşılan görselin üst şeridi),
                             # beyin_ligi_list (k-lig'in OHP alt ligi — web
                             # BeyinLigiList.tsx ikizi; leaderboard_modal'ın
                             # "Beyin Ligi" sekmesi, 2 Ekim 2026),
                             # own_row_pin (sabit "senin sıran" satırının
                             # kararı + görünürlük ölçümü — web ownRowPin.ts
                             # ikizi, parite testi oranı okur; 16 Ekim 2026)
      ui/rank/               # k-lig rütbe/ödül katmanı (Parça 61-62):
                             # rank_scores (isim yanındaki mührün puan
                             # kaynağı — leaderboard view'ı, toplu),
                             # league_rank (9 kademelik eşik/ödül tablosu —
                             # SQL ve leagueRank.ts ile ELLE senkron, ÜÇ
                             # kopya!), rank_seal (roset CustomPainter),
                             # rank_header_seal (skor kartlarının başlık
                             # mührü), rank_progress_bar (PAYLAŞILAN çubuk +
                             # RewardBadge), reward_banner (kutlama/düşüş),
                             # rank_info_modal, league_rewards_host (yığın:
                             # yalnızca EN ÜSTTEKİ ekranın host'u çalışır)
      ui/chat/               # chat_thread (paylaşılan baloncuk listesi —
                             # arşiv VE canlı sohbet ikisi de kullanır) +
                             # game_chat_history_modal (bitmiş oyunun arşivi) +
                             # chat_modal (Canlı sohbet penceresi) +
                             # chat_settings_modal (sessize alma/raporlama) +
                             # chat_rules_modal (Sohbet Kuralları onayı —
                             # ilk mesajdan önce BİR KEZ, hesaba bağlı; metin
                             # util/chat_rules.dart, web ile kilitli:
                             # chat_rules_parity_test)
      ui/setup/              # kurulum ekranı (yeni oyun / devam edenler) +
                             # setup_mode_cards (ana sayfa kartları, KIcon,
                             # SetupLogo "← Geri"; web ile setup_mode_cards_
                             # parity_test'le kilitli) + k_icon_data (web
                             # KIcon.tsx'ten ELLE senkron path),
                             # recent_games_section ("Son Oynadıklarım") +
                             # membership_perks_box (misafir "Neden Üye
                             # Olmalıyım?" kutusu, 7 Ağustos 2026)
      ui/feedback/           # feedback_modal ("Görüş Bildir" formu)
      ui/push/               # push_permission_flow — İKİ ayrı iş, karıştırma:
                             # (a) pushTokenlariHizala — token'ı sistem izniyle
                             #     hizalar, SORMAZ. Çağıranı _HomeGate (açılış +
                             #     `resumed` + oturum değişimi) ve Canlı sekmesi.
                             # (b) pushIzniAkisi — KENDİ onay penceremiz; sistem
                             #     diyaloğu ancak kullanıcı "Aç" derse açılır.
                             #     Tetikleyici "Canlı sekmesi açıldı VE aktif
                             #     oyun/davet var" (AndroidManifest'teki not +
                             #     Parça 158). Hizalama buna BAĞLI DEĞİL — (a) ve
                             #     (b) 28 Ağustos'a kadar aynı yola bağlıydı ve
                             #     hata tam oradan çıktı (Parça 159)
      ui/online_games_scope.dart # OnlineGamesScope — Canlı oyun DEPOSUNUN ağaç
                             # genelinde erişilebilir hâli (InheritedWidget,
                             # kökte bir kez). Tüketicisi bugün oyun
                             # geçmişindeki "Tekrar Oyna" (rövanş): depo o
                             # modala kadar hiç taşınmıyordu ve elden geçirmek
                             # İKİ zinciri birden değiştirmeyi gerektiriyordu
                             # (setup→RecentGamesSection, account_button→
                             # ScoreCardModal). Aynı gerekçe online_scope.dart'ta
                             # yazılı; ayrıca showGameHistory'nin beş çağrı
                             # yerinden birinin auth geçmemesi yüzünden kafa
                             # kafaya çubuğu bir kez sessizce kaybolmuştu
                             # (Parça 185)
      ui/chat_scope.dart     # ChatScope — sohbet/engel deposu (ChatRepo) AĞAÇ
                             # GENELİNDE (InheritedWidget, kökte bir kez; app.dart,
                             # OnlineGamesScope'un içinde). Tüketicisi oyun
                             # geçmişindeki "Tekrar Oyna"nın engel denetimi
                             # (13 Ekim 2026, Parça 243): modala ChatRepo
                             # taşınmıyordu ve üç çağrı zinciri var —
                             # OnlineGamesScope ile AYNI karar, gerekçe orada.
                             # `maybeOf`: kapsam yoksa denetim ATLANIR
      ui/friends_scope.dart  # FriendsScope — arkadaş deposu (FriendsRepo) AĞAÇ
                             # GENELİNDE (kökte bir kez, ChatScope'un içinde).
                             # Tüketicisi geçmişteki "Tekrar Oyna"nın planı
                             # (arkadaş olmayan rakip → açık koltuk, S2,
                             # Parça 243). `maybeOf`: kapsam yoksa liste
                             # OKUNAMADI sayılır → bugünkü akış
      ui/online_scope.dart   # OnlineScope — bağlantı durumunun AĞAÇ GENELİNDE
                             # erişilebilir hâli (InheritedNotifier, kökte bir
                             # kez kurulur). Tüketicisi bugün KAvatar: çevrimiçine
                             # dönünce yüklenememiş görseli yeniden dener.
                             # ⚠ Parametre geçirmek yerine kapsam seçildi çünkü
                             # KAvatar'ın 19 çağrı yeri var — yeni bir çağrı
                             # yerinde unutmak hatayı sessizce geri getirirdi
      ui/route_observer.dart # kRouteObserver — RouteAware `didPopNext`.
                             # Web'in "route değişince remount" davranışının
                             # port karşılığı; SetupScreen oyundan DÖNÜŞTE
                             # rozetini bununla tazeliyor (Parça 153)
      ui/friends/            # k_pill (EKLE · İSTEK GİTTİ · KABUL ET… hapı,
                             # web `Pill` — etiketler testle web'den) +
                             # player_directory (sunucuda arama + sayfalı
                             # "Tüm oyuncular", web `usePlayerDirectory`) —
                             # ikisi de #41 (Parça 221); canlı form
                             # kullanıyor, Arkadaşlar penceresi de geçecek +
                             # friends_modal (TEK EKRAN, #41 karar 22 —
                             # Parça 222; eskiden 3 sekme) + davet paylaşımı +
                             # paylaşılan onay/sonuç diyalogları) +
                             # friend_moderation_sheet (satırdaki 🚫/🚩
                             # ikonundan açılan GERİ ALMA paneli) +
                             # block_confirm_sheet (ortak "Engelle" onayı:
                             # istek/davet kartı + ⋯ menüsü) +
                             # blocked_users_sheet ("Engellediklerim",
                             # arkadaş olmayanı geri almanın yolu) +
                             # relation_icons.dart — ilişki ikonlarının
                             # dördünden ÜÇÜ gerçek Material glyph'i
                             # (Icons.* ile çizilir, senkron sorunu yok);
                             # bu dosyada YALNIZCA "bekliyor" var: kişi +
                             # küçük kum saati, Material'da karşılığı
                             # olmadığından ELLE çizildi. Web
                             # RelationIcons.tsx ile elle senkron ama
                             # senkronu ZORLAYAN bir test var
                             # (relation_icon_parity_test.dart)
      ui/live/               # Canlı oyun: live_games_tab (3 alt sekme +
                             # kartlar), live_game_create_form,
                             # friend_suggest_modal (kabul sonrası öneri),
                             # live_game_create_form: koltuk kartları,
                             # Tüm oyuncular (#41, Parça 221), friend_strip
                             # (iki satırlık arkadaş şeridi, Parça 280),
                             # guest_live_sheet (girişsiz "Arkadaşınla"
                             # alt penceresi, #41 karar 9 — metinleri web
                             # `GuestLiveSheet`ten testle okunur),
                             # random_games_strip (Rastgele Oyuncu: yatay
                             # ilan şeridi + "Bekliyor n/N" satırı, web
                             # `RandomGamesStrip.tsx` ikizi, 4 Ekim 2026),
                             # online_game_screen (TAHTA — game_screen.dart
                             # ile sürükleme/joker/mesaj desenini PAYLAŞIR,
                             # biri değişirse öteki de güncellenmeli),
                             # open_online_game (tahtayı açan TEK kapı —
                             # listeden dokunuş da bildirim yönlendirmesi
                             # de bunu çağırır; 14 parametrelik kurulum
                             # İKİNCİ kez yazılmasın diye Faz 3'te çıkarıldı)
      util/random_games.dart # Rastgele Oyuncu SAF kuralları (kova süzgeci, açık
                             # koltuk ≠ YZ, esnek kadro, metinler) — web
                             # `utils/randomGames.ts` ikizi, `random_games_test`
                             # web dosyasını OKUR
      ui/open_seat_avatar.dart # açık koltuğun kesik çerçeveli "?" avatarı
                             # (şerit, kartlar, avatar şeridi, form koltuğu)
      util/rematch_slots.dart # "Tekrar Oyna" ENGELLEDİĞİM rakip kuralı
                             # (`rematchBlockedOpponents` + `rematchBlockedMessage`;
                             # web `src/utils/rematchSlots.ts`in ikizi, vakalar
                             # `verify-rematch-slots` ile BİREBİR). ⚠ Kadro kurma
                             # kuralı `rematchSlots` bilerek data/online_games_api
                             # .dart'ta KALDI (4 Eylül kararı) — burada yalnızca
                             # engel kuralı (Parça 243)
      util/deep_link.dart    # gelen URI'lerin TEK ayrıştırma noktası
                             # (davet · auth dönüşü · Canlı oyun push linki)
      util/push_rules.dart   # "izin sorulsun mu?" saf kararı (en çok 3 kez,
                             # 7 gün arayla) + platform adı doğrulaması
      util/chat_rules.dart   # Sohbet Kuralları metni + sürüm — web src/utils/chatRules.ts ikizi
      util/friend_since.dart # "3 haftadır arkadaşsınız" (web friendSinceLabel)
      util/live_game_request.dart # Arkadaşlar → OYNA isteği kuyruğu (web
                             # liveGameRequest.ts; Setup sekmeyi açar,
                             # LiveGamesTab TÜKETİR — #41 karar 23)
      util/beyin_ligi.dart   # Beyin Ligi eşiği (kBeyinLigiMinGames) + metinler +
                             # sekme listesi — web beyinLigi.ts/BeyinLigiList.tsx/
                             # Leaderboard.tsx ile beyin_ligi_test kilitler,
                             # SQL eşiğini verify-beyin-ligi
      util/semver.dart, util/uuid.dart, util/share_board.dart,
      util/game_list_order.dart # devam eden oyun/davet listelerinin sıralaması
                             # (web `gameListOrder.ts` ikizi) — ⚠ Dart `List.sort`
                             # KARARLI DEĞİL, eşitlikte indeks tie-break'i şart
      util/recent_game_avatars.dart # "Son Oynadıklarım" satırındaki rakip
                             # avatarı: eşleme OYUNLA sınırlı (donmuş `players`
                             # anlık görüntüsü `user_id` taşımaz, isimle eşleme
                             # yanlış yüz gösterirdi) — web `recentGameAvatars.ts`
      util/score_line.dart   # kart altı puan satırının HİZASI (devam eden +
                             # son oynanan): her puan kendi avatarının TAM
                             # altında — hücre eni avatar ADIMI, kaydırma
                             # binişmenin yarısı; web `scoreLine.ts` ikizi
                             # (Parça 192-193). Satırı çizen widget
                             # `ui/game/player_avatar_row.dart`ta
                             # (`AvatarScoreRow`), geometri tek kaynak
      util/head_to_head.dart # skor kartındaki kafa kafaya oran çubuğunun
                             # dilimleri — KÜMÜLATİF yuvarlama (üç bağımsız
                             # yuvarlama 33+33+33=99 verir), web `headToHead.ts`
                             # ikizi; `test/head_to_head_test.dart` ↔
                             # `npm run verify-head-to-head` aynı vakalar
      util/error_message.dart # kullanıcıya gösterilecek hata metninin SON
                             # KAPISI (web `src/utils/errorMessage.ts` ikizi).
                             # 13 Eylül 2026: ham `{"message":"Gateway
                             # Timeout"}` giriş penceresinde göründü — üstelik
                             # App Store ekran kaydı çekilirken. Dört dal,
                             # SIRASI davranışın parçası: P0001 (sunucunun
                             # Türkçe reddi) → olduğu gibi · geçici arıza →
                             # "birkaç saniye sonra" · makine metni → jenerik ·
                             # kalan → olduğu gibi. ⚠ Ham metin KAYBOLMAZ,
                             # telemetriye yazılır (raporlayıcı ENJEKTE edilir,
                             # `main.dart` bağlar — dosya saf kalsın diye).
                             # Kapı: `error_message_parity_test.dart`
      util/away_return.dart  # "uzun aradan sonra öne dönüş = ekrana yeniden
                             # giriş" eşiği (5 dk); web `src/utils/awayReturn.ts`
                             # ile ELLE senkron — `away_return_test.dart` eşiği
                             # WEB DOSYASINI OKUYARAK kilitliyor, biri değişip
                             # öteki kalırsa test paketi düşer
      util/ai_level.dart     # YZ zorluğunun ÜRÜN yüzü (web `aiLevel.ts` ikizi):
                             # etiketler, Setup'ta seçilebilir liste (üçü de;
                             # Zor Faz 5'le girdi), seviye açıklamaları (`aiLevelPitch` +
                             # `aiLevelDescription`; puan cümlesi `leaguePoints`ten
                             # türetilir, 4 kişilikte ikincilik dahil), rozet metni
                             # (Normal → null) — `ai_level_parity_test` web
                             # kaynağıyla kilitler
      util/chat_read.dart    # Canlı sohbetin okundu kararı (web `chatRead.ts`
                             # ikizi, ROADMAP #34): sunucu (`online_game_chat_reads`)
                             # ↔ cihaz (`chat_read_store`) damgasının büyüğü;
                             # `chat_read_test.dart` web'in `verify-chat-read`
                             # vakalarını birebir koşar
      util/platform.dart      # bu istemcinin platformu (ios/android/app-web) —
                             # telemetri; web `src/utils/platform.ts` karşılığı,
                             # değer kümesi sunucu kısıtıyla ELLE senkron
    util/avatar_picker.dart # profil fotoğrafı seçimi (image_picker sarmalayıcısı,
                             # yalnızca galeri) — enjekte edilebilir PickAvatarFn
    android/ ios/            # flutter create çıktısı + elle değişiklikler (aşağı bkz.)
    test/                    # util, controller (golden replay!), widget duman testleri
      ipad_layout_test.dart  # iPad DÜZEN KAPISI (arşiv §25): portre ·
                             # manzara · Split View 1/3 ölçülerinde taşma
                             # yok + tahta/raf/butonlar ekranın içinde.
                             # ⚠ Boşluk ÖLÇMEZ — kenar/alt boşluğu bilinçli
                             # kabul (kullanıcı kararı); soru "iyi mi" değil
                             # "kırılmıyor mu"
      swap_limit_parity_test.dart # taş değiştirme SINIRI web ↔ port:
                             # uyarı metni (TS `${bagCount}` ↔ Dart
                             # `$bagCount` normalize edilir), `maxSwapCount`,
                             # İKİ kapı (seçim anı + onay) ve YZ dilimi ÜÇ
                             # kopyada (web · port · play-ai-turn). ⚠ Son
                             # iddia kritik: Edge dilimi düşerse sunucu
                             # kapısı YZ'nin hamlesini reddeder ve
                             # play-ai-turn SESSİZCE pas geçer (Parça 206).
                             # DAVRANIŞ kapısı ayrı: kelimeki_core'un
                             # run_all.dart → testSwapLimit
      support/vector_parity.dart # web SVG path'i ↔ portun Path()..lineTo
                             # zinciri: ikisini kanonik çizim listesine
                             # indiren ORTAK ayrıştırıcı. İki parite testi
                             # kullanıyor (icon_parity, relation_icon_parity)
                             # — üçüncü bir elle-senkron vektör çifti
                             # eklenirse kopyalama, buradan tüket
      avatar_emoji_nudge_test.dart # YZ robotunun Apple Color Emoji
                             # telafisi: doğru platform + em tabanlı büyüklük
                             # + layout'a dokunmama. ⚠ Piksel ÖLÇMEZ (Apple
                             # fontu bu ortamda yok) — Parça 210
      localization_test.dart # İKİ yerelleştirme birden: Flutter'ın kendi
                             # metinleri (Material + CUPERTINO — ikincisi
                             # olmadan hata yalnız iPhone'da görünür) ve
                             # iOS paketinin App Store'a bildirdiği dil
                             # (Info.plist + pbxproj). Parça 208-209
      game_session_host_test.dart # oyun ORTASINDA giriş/çıkış: devir, isim,
                             # oyun bitince satırın silinmesi (hayalet "Devam
                             # Eden Oyun" regresyonu, Parça 207)
      support/fake_cloud_save_gateway.dart # sahte local_game_saves ucu —
                             # `cloud_save_test.dart`inkinden ayrı, sade:
                             # "kaç satır ve içinde ne var" sorusu için
      support/fake_analytics.dart # sahte GA4 ucu — configure eden test
                             # tearDown'da analytics.reset() çağırmak
                             # ZORUNDA (global tek örnek, sızıntı)
      support/real_io.dart   # `drainRealIo` — GERÇEK sqflite/prefs I/O'suna
                             # gerçek zaman payı tanır. Gerçek depoyla çizen
                             # HER ekran testi bunu kullanmak ZORUNDA, yoksa
                             # sqflite'ın kilit-uyarı Timer'ı sökülmede
                             # "A Timer is still pending" ile düşer. Kendi
                             # kopyanı yazma — üç kopya tam bu yüzden tek
                             # kaynağa indi (Parça 168)
    integration_test/        # ⚠ `flutter test` BUNU TOPLAMAZ ve `flutter test
                             # <dosya>` da koşturamaz ("No supported devices")
                             # — yalnızca `flutter drive` ile, GERÇEK bir iOS
                             # simülatöründe koşar
      store_frames.dart      # ORTAK sahne kurulumu: sahte servisler,
                             # midGameState (2 ve 4 kişilik tohumlar),
                             # oyun/kurulum ekranı, başlık tablosu
                             # (kBasliklar) ve bindirmeli şerit (bantli).
                             # ⚠ `_test.dart` DEĞİL — koşucu onu toplamaz;
                             # hem CI testi hem test/store_frames_preview_test
                             # bunu import eder, yani ikisi AYNI kareyi çizer
      store_screenshots_test.dart # mağaza kareleri (App Store 24.5): 7 kare,
                             # iki cihaz ölçüsünde. Kare Apple'ın istediği
                             # TAM pikselde çıkmalı, KIRPILMAZ.
                             # 04/06/07 pencereyi ÜRETİMİN showScoreCard/
                             # showHelpModal/showLeaderboard'uyla oyun
                             # ekranının ÜSTÜNDE açar (kullanıcı isteği,
                             # 11 Eylül 2026) — boş Scaffold üstünde DEĞİL.
                             # ⚠ Buraya YÖNELİM/manzara ölçümü EKLEME —
                             # simülatör döndürülemiyor (iOS:
                             # UISceneErrorDomain 101), denendi ve elendi
                             # (Parça 196); kapı test/ipad_layout_test.dart
    test_driver/integration_test.dart # `flutter drive` sürücüsü — PNG'yi
                             # DİSKE o yazıyor (`onScreenshot`)
    test_driver/png_flatten.dart # kareden ALFA kanalını kaldırır (App Store
                             # Connect saydamlık kabul etmiyor; Flutter'ın
                             # ekran görüntüsü yolu RGBA üretiyor — ölçüldü,
                             # 11 Eylül 2026). ⚠ Sürücüden AYRI dosya:
                             # sürücü `flutter_driver` çekiyor ve
                             # `flutter test` altında import edilemiyor —
                             # ayrı durunca test/png_flatten_test.dart
                             # Linux'ta ücretsiz doğruluyor
    test/store_frames_preview_test.dart # aynı yedi karenin YEREL önizlemesi
                             # (`npm run preview-store-frames`, ~14 sn, Linux)
                             # — İKİ cihaz ölçüsünde de, tıpkı CI matrisi
                             # gibi: KARE_CIHAZ=ipad ikinci seti yazar.
                             # Kapı: KARE_ONIZLEME=1 — normal `flutter test`
                             # koşusunda atlanır. Çıktı build/frame-preview/
                             # (iPad alt klasörde),
                             # repoya girmez. ⚠ MAĞAZA KARESİ DEĞİL: Material
                             # Icons yüklenmiyor (✕ → □) ve sqflite yok (05'in
                             # anlamı elle verilir). İşi kompozisyonu CI'dan
                             # ÖNCE karara bağlamak
  kelimeki_core/             # saf Dart motor paketi (Flutter bağımlılığı YOK)
    pubspec.yaml             # SIFIR bağımlılık (bilinçli — offline pub get)
    lib/kelimeki_core.dart   # tek barrel export = genel API
    lib/src/
      constants.dart         # SIZE/CORNER/köşe geometrisi (constants.ts)
      model/                 # Tile/Player/GameState/HistoryEntry + enum'lar
      actions.dart           # sealed GameAction sınıfları (Action union'ı)
      engine/reducer.dart    # GameEngine.reduce (gameReducer.ts) + createInitialState
      engine/bag.dart        # buildBag/drawTiles/remainingTiles (bag.ts)
      engine/live_draft.dart # Canlı oyunda TASLAK kararı: shouldKeepDraft/discardedByOpponent (web utils/liveDraft.ts; 5 Kas 2026)
      rules/board.dart       # kelime çıkarımı (board.ts)
      rules/validator.dart   # doğrulama+bölge+vergi+puanlama (validator.ts)
      rules/ranking.dart     # rankPlayers (ranking.ts)
      rules/league_points.dart # leaguePoints/computeRanks (leaguePoints.ts)
      ai/find_move.dart      # findAIMove (ai.ts)
      data/tiles.dart        # 100 taşlık dağılım (tiles.ts)
      text/turkish.dart      # trLower/trUpper/trCompare (turkish.ts)
      dictionary/word_source.dart # WordSource arayüzü + SetWordSource
      online/online_state.dart    # OnlineGameStatePublic (snake_case fromJson)
      serialize/codec.dart   # GameState JSON codec'i (kanonik biçim)
      serialize/board_snapshot.dart # games.board_snapshot (boardSnapshot.ts)
      rng.dart               # Rng arayüzü, SystemRng, Mulberry32, shuffleList
    test/
      run_all.dart           # TÜM testler: `dart run test/run_all.dart`
      support/               # mini test çatısı, action decoder, json diff
      goldens/*.json         # ÜRETİLMİŞ fixture'lar (elle düzenlenmez)
```

Henüz OLMAYANLAR (sıradaki fazlar): Setup'taki "Arkadaşınla (N)" rozeti +
girişte Canlı sekmesi varsayılanı, "Arkadaşınla paylaş" butonu, Hesap
Ayarları ekranı (ayrıntı: "Sıradaki parçalar" satırı, auth+Canlı fazının
sonunda).
