# Parça Günlüğü — AKTİF

> **Yeni girişler BURAYA**, en yeni en başta. Bu cilt **Parça 175'ten itibaren**.
>
> **Hangi cilt?** Parça 1-48 → `parca-log-1-48.md` · 49-109 →
> `parca-log-49-109.md` · 110-138 → `parca-log-110-138.md` · 139-174 →
> `parca-log-139-174.md` · **175+ → `parca-log.md` (aktif, bu dosya)**.
> Kod yorumlarındaki "bkz. mobile/CLAUDE.md, Parça N" atıfları bu BEŞ
> dosyadan birine düşer.
>
> **26 Ağustos 2026:** aktif cilt 151 KB'a çıkıp uyarı bandına girdiği için
> 110-138 donduruldu; bu dosya 12 KB'a indi.
>
> **7 Eylül 2026:** aynı şey tekrarlandı (200 KB → `reference` uyarı bandı),
> **139-174 donduruldu**. `reference` sınıfının kuralı bölmek DEĞİL cilt
> dondurmaktır — dosya grep'leniyor, bölmek çoğu zaman baytı yer değiştirir.
>
> ⚠ **Bir cildi BAŞTAN SONA OKUMA — `grep` ile ara.** Ciltler tam da bu
> yüzden var: tek bir atıf için yüz binlerce bayt okumak bağlamı yakar.
>
> **Neden ciltlere ayrıldı (24 Ağustos 2026):** tek dosya 714 KB'a (9.800
> satır) çıkmıştı — 24 Ağustos'taki context split'in ÇÖZDÜĞÜ sorun yer
> değiştirip burada birikmişti. Kesimler bölüm/parça sınırlarından yapıldı,
> hiçbir satır değişmedi. Tekrarını önleyen kontrol:
> `npm run check-doc-size` (bkz. kök `CLAUDE.md` → "Doküman Boyutu
> Bütçesi") — bu cilt de sınıra gelince yenisi açılır.

## Parça 284 — Onay butonları: Vazgeç solda, eylem sağda (31 Aralık 2026, kullanıcı, taslak PR — 1.2.2 treni)

Web #1165'in ikizi; **Parça 25'in "kabul SOLDA" kuralını TERSİNE çevirir.** Tüm onay çiftlerinde Vazgeç / Reddet / Hayır /
"Devam" (çıkış penceresi) SOLDA ve `NeoButtonVariant.outline` (beyaz, 2 px koyu çerçeve; `kDialogButton` varsayılanı artık
bu), eylem SAĞDA. `showKConfirm` ve `KDialogCard.actions` sırası: önce vazgeç, sonra eylem. Arkadaşlık isteğinde "Kabul et"
turuncu → mavi, genişlikler eşit; `KPill` "Kabul et" de mavi. Mobil'e özgü bildirim izni kartları (`showKConfirm`)
kendiliğinden aynı düzende. #1153, #1158 ve #1161'in üzerine kurulu. Cihazda bakılmadı.

Aynı PR'da ilk açılış ekranı (`intro_screen.dart`), web #1167'nin ikizi: logo ortadan SOL ÜSTE, ana sayfayla aynı boyda
(`fluidSize(w, 33.6, -6.4, 10.67, 43.2)`); "HEMEN OYNA" mavi → turuncu.

## Parça 283 — Rastgele oyun kartı: mini tahta (30 Aralık 2026, kullanıcı, taslak PR — 1.2.2 treni)

Web #1157'nin ikizi + adlar. "2/4 kişi" rozeti ve yeşil noktalar kalktı: `_SeatBoard` (36 px; koltuk `i` oyundaki
köşesinde ve renginde, boş = ince halka) + ortalı "N / koltuk / kaldı". Butonlar 26 px (`_CardButton`); İptal/Ayrıl
kırmızı `NeoButton` (yazı bağlantısı kalktı, dokunma hedefi artık 26 px, web ile aynı). "Kabul" → **"Katıl"**,
"Ayrıl" → **"Vazgeç"** (kart + Devam Edenler satırı; web tarafı da bu PR'da). Bildirim metinleri ("Kabul ettin…",
"Ayrıldın…") DEĞİŞMEDİ. Doğrulama: `flutter test` 1466 yeşil; **cihazda/görselde bakılmadı.**
31 Aralık 2026 (kullanıcı): "Vazgeç" geri alındı, etiket yine **"Ayrıl"**, bildirim "Ayrıldın. Koltuk yeniden açıldı."; "Katıl" / "Katıldın." duruyor.

## Parça 280 — Canlı oyun formu: arkadaş şeridi (25 Aralık 2026, taslak PR — 1.2.1 treni)

Web `FriendStrip.tsx` ikizi: `ui/live/friend_strip.dart`. Dikey arkadaş listesi ve 5'lik "Hızlı seç" şeridi kalktı; "?" + "+" kolonu sabit, tüm arkadaşlar iki satırda yana kayar. "Tüm oyuncular" aynı. Cihazda denenmedi.

## Parça 279 — Harf Ağı süresi boya göre: 4×4 4 dk, 5×5 5 dk (24 Aralık 2026, kullanıcı, taslak PR — 1.2.1 treni, #1120'nin üzerine)

`kHarfAgiSeconds` tek sayıydı, boy → saniye haritası oldu (web `HARF_AGI_SECONDS`). Ana ekran alt yazısı
"4-5 dakikada …". Yardım'daki 8+ harf puanı 11 → **10** (#1071 yalnız puanı düzeltmişti, Yardım metni iki
tarafta eski kalmıştı). Eski 4×4 rekorları sıfırlanmadı. Eski sürümler güncellenene kadar 4×4'ü 5 dk
oynatır. **SINIR:** cihazda denenmedi. Aynı turda (kullanıcı): açılış maddesi yalnız seçili boyun en kısa
kelimesini yazıyor; açılış penceresinin iki hâlinde de kutuların altında puan tablosu var ("Uzun kelime çok puan" cümlesi kalktı).

## Parça 278 — Harf Ağı + Kelime Avı rekoru hesaba bağlı: port yarısı + web (19 Aralık 2026, ROADMAP #58, taslak PR — 1.2.1 treni)

**Tetik:** kullanıcı Harf Ağı rekorunun web ve uygulamada FARKLI çıktığını bildirdi (*"her yerde aynı olması gerekmiyor mu?"*). Rekor yalnızca cihazdaydı (web `localStorage` ↔ uygulama `SharedPreferences`); Hamle Avı ise hesaba bağlıydı (`hamle_avi_stats`).

**Ne yapıldı (web + port TEK PR — sebep aşağıda):**
- **Sunucu:** `20261219135917_harf_agi_kelime_avi_rekor.sql` — `harf_agi_stats` (boy başına satır) + `kelime_avi_stats` (kişi başına), RLS açık + istemciye grant YOK, yalnızca `*_get`/`*_report` RPC'leri (`security definer`, yalnız `authenticated`), `on delete cascade`. Rekor sırası cihazdakiyle AYNI ve upsert içinde tek `where`: Harf Ağı `(puan, kelime, en uzun)` satır karşılaştırması; Kelime Avı seri ↑ → ort. tahmin ↓ → süre ↓. `avg_guesses`/`seconds` `double precision` (numeric yuvarlaması iki tarafı sürekli "farklı" gösterirdi). Geçici Postgres'te sınandı (idempotans, sınır kırpma, seri 0 satır yaratmaz, giriş yoksa hata, cascade).
- **Web:** `harfAgiApi.ts`/`kelimeAviApi.ts` (fetch/report), `harfAgiStore.ts`/`kelimeAviStore.ts` (`owner` + `claim*For` + `merge*WithServer`), `HarfAgi.tsx`/`KelimeAvi.tsx` (`userId` prop, effect `userId`ye bağlı), `App.tsx`.
- **Port:** `HarfAgiStore`/`KelimeAviStore` (`owner`, `claimFor`, `mergeWithServer`), gateway'lere `fetchRecords/reportRecords` · `fetchRecord/reportRecord`, iki ekranda `initState` → `claimFor` + `_syncRecord(s)` (Hamle Avı `_load` kalıbı, 2,5 sn zaman aşımı).
- **Gizlilik (web + port İKİZİ):** §2'ye yeni madde, §5 silme listesi, tarih **19 Aralık 2026**; `legal_text_test` yeni cümleleri kilitliyor.
- **Kapı:** `npm run verify-rekor-hesap` (web) + `test/rekor_hesap_test.dart` (port): sahip kuralı, birleştirme sırası, RPC adı/yük anahtarı paritesi, SQL sırası kaynak taraması.

**Neden web + port TEK taslak PR:** Gizlilik metni web (`LegalContent.tsx`) ve port (`legal_modals.dart`) arasında `legal_text_test` ile BİREBİR kilitli ve web CI mobil testleri de koşuyor — web'e tek başına yeni madde/tarih girerse `main` kırmızıya döner. Metin hesaba bağlı rekordan ÖNCE yayınlanamayacağından (Hamle Avı'ndaki "geçici istisna" bu sefer YOK) web istemcisi de kesimde, port ile birlikte gider. **Sunucu ise kesimden önce canlıya uygulanabilir** (eski istemci RPC'leri çağırmaz → hiçbir şey değişmez).

**Dersler:** (1) Cihaz deposu hesaba bağlanırken SAHİP alanı sunucu birleştirmesinden ÖNCE gelir (HA2-W7): A'nın rekoru B'nin satırına yazılırsa sunucu yalnızca ileri gittiği için geri alınamaz. (2) Rekor sırası iki yerde tanımlıysa (cihaz + SQL) ikisi de AYNI olmalı ve test SQL metnini taramalı. (3) Mobil testin okuduğu yeni web dosyaları (`harfAgiApi.ts`, `kelimeAviApi.ts`) `web-ci.yml` `paths` kapsamında (`src/**`).

**Doğrulama sınırı:** `flutter test` (84 test) + `dart analyze` temiz; gerçek iki oturumlu web↔uygulama senkronu cihazda `TESTING` §42.

## Parça 277 — Hata avı 2. tur 5. parça: port yarısı (17 Aralık 2026, taslak PR `[Sonraki sürüm]` — 1.2.1 treni)

**Ne:** 5. parçanın (BULMACA · TANITIM · TAHTA, rapor PR #1100) port bulguları. Web yarısı #1101 (B1 Kelime Avı süre sayımı, B2 tanıtım kapısının hesap yaşı, B3 Harf Ağı).
- **HA2-B3:** `harf_agi_screen.dart` — `_onDown` yalnız `_dragging` ile korunuyordu; `_onMove`/`_onUp` işaretçiyi süzmüyordu. Yani ikinci parmağın hareketi yolu değiştiriyor, kalkması kelimeyi erken gönderiyordu. Artık `_pointer` ilk parmağı tutuyor, ötekiler yok sayılıyor. `Listener`ın `onPointerUp`/`onPointerCancel`'i olayı `_onUp`a iletiyor. Web ikizi `HarfAgi.tsx` `pointerRef`.
- **Nit:** `hamle_avi_screen.dart` `dispose()` `_zoom.dispose()` çağırmıyordu (`game_screen`/`online_game_screen` çağırıyor). Eklendi.

**Kanıt:** `harf_agi_screen_test` → "ikinci parmak yolu bozmaz…" testi. Düzeltme geri alınınca düşüyor ("AB" bulunamadı: yol ikinci parmakla bozuldu), düzeltmeyle geçiyor. `dart analyze lib` 0 hata/uyarı.

**Etki:** Motor, sunucu, ölçüm olayları dokunulmadı. Cihaz listesi `mobile/TESTING.md` §46.

## Parça 276 — Hata avı 2. tur 4. parça düzeltmeleri: HA2-M1 · M2 · M3 (17 Aralık 2026, taslak PR #1094 `[Sonraki sürüm]` — 1.2.1 treni)

**Ne:** Mobil port UI incelemesinin (kayıt: kök `ROADMAP.md` → "Hata avı 2. tur — 4. parça") üç düşük bulgusu. Üçü de YALNIZ port; web ikizi yok (M1'de web zaten doğru, M2 React'te no-op, M3 web push kullanmıyor).

- **M1 — auth bildirimi başına ağ trafiği.** `AuthService._applyUser` aynı hesapta da `notifyListeners` çağırıyor (saatlik `tokenRefreshed`, profil yüklenmesi, `refreshProfile`). (a) `setup_screen.dart` `_onAuthEvent`: `_syncCloud` + `_processInvites` + `_refreshLiveBadge` artık yalnız hesap DEĞİŞİNCE ya da `profileLoading` true → false geçişinde (`_lastProfileLoading`) — web'in `[user?.id, profileLoading]` ikilisi; ikinci geçiş misafir migrasyonunun `accountName`i beklemesi için şart. (b) `app.dart`: auth dinleyicisi `_pushHizala` yerine `_pushAuthDegisti` — `user.id == _sonPushUserId` ise erken döner; öne dönüş çağrısı KOŞULSUZ kaldı (izin uygulamanın dışında değişiyor). Ölçüm (düzeltme öncesi): aynı id'li taze `User` başına +1 bulut liste isteği; düzeltme sonrası 0.
- **M2 — kapanmış pencerede `setState`.** `chat_modal.dart` `_send`, `chat_settings_modal.dart` `_withdraw`/`_submitReport`: her `await`ten sonra `if (!mounted) return;`. `onWithdrawn`/`onReported` geri çağrıları `mounted`tan ÖNCE kaldı — ekranın şikâyet listesi pencere kapansa da güncellenmeli. Release'te unmount sonrası `setState` `_element!` null kontrolüyle FIRLAR (`mobile/CLAUDE.md` → "JS'in bağışladığını Dart AFFETMEZ" sınıfı).
- **M3 — token yenileme aboneliği hesaba bağlı.** `push_repo.dart` `kaydet`: `_refreshSubUserId`; farklı `userId` gelirse eski abonelik iptal edilip yeniden kurulur, `temizle` sıfırlar. Senaryo: A girişliyken B'nin şifre sıfırlama bağlantısı oturumu doğrudan B'ye çevirir (araya `null` girmez, `temizle` çağrılmaz); eski abonelik yenilenen token'ı A adına yazar, B'nin satırını silerdi.

**Kapılar (beşi de DUYARLI — düzeltme tek tek geri alınınca ilgili test düşüyor, ölçüldü):** `setup_cloud_test` → "auth bildirimi → senkron (HA2-M1)" grubu (aynı id → 0 liste · profil yüklenince +1 · hesap değişimi yeniden çeker) · `push_lifecycle_test` → "aynı hesapta auth bildirimi token YAZMAZ, hesap değişimi yazar" · `push_repo_test` → "HA2-M3" · `chat_test` → iki "pencere kapanırsa FIRLATMAZ" testi (`FakeChatGateway.withdrawGate` eklendi). Tam takım + `dart analyze lib test` (hata/uyarı 0).

**Biçim:** `dart format` YALNIZ kendi satırlarıma (dosya tamamına değil; üç fark da benim satırlarımdı).

**Tren notu:** #1092 (Parça 275) ile aynı yerlere yazıyor (bu günlüğün başı, `mobile/TESTING.md` sonu, ROADMAP tren listesi) — kesimde çakışma olursa ikisini de koru, sıra 276 üstte.

**Doğrulama sınırı:** saatlik token yenilemesi ve şifre sıfırlama bağlantısıyla hesap değişimi testte taklit edildi; cihazda `mobile/TESTING.md` §45.

## Parça 275 — Hata avı 2. tur 3. parça: port yarıları (W1 · W2 · W6 · W7) (17 Aralık 2026, taslak PR #1092 — 1.2.1 treni)

**Ne:** Web arayüzü hata avının (kayıt: kök `ROADMAP.md` → "Hata avı 2. tur — 3. parça") web+port bulgularının Dart ikizi. Web yarıları ayrı PR'larda (#1090, #1091).

- **W1 — `_refresh` sırasız dönüş.** `_refreshSeq`/`_appliedSeq`: her çağrı bir başlama numarası alır; `await loadGame` (ve ilk yüklemede taslak okuma) sonrası numarası uygulanmış en büyükten küçükse hiçbir şeye dokunmaz — YZ/zaman aşımı tetiklemesi dahil. Geç dönen eski senkron rakibin hamlesini geri almıyor.
- **W2 — değiştirme sonrası mod.** `_handleConfirmSwap` toggle'ı yalnız `state.swapMode` ise gönderir. Denetleyicinin state'i eşzamanlı olduğu için koşul yarışsız (web aynı kararı ekran sarmalayıcısındaki `EXIT_SWAP_MODE` ile veriyor — orada `stateRef` render sonrası tazelendiği için koşullu dispatch yetmezdi).
- **W6 — açılmamış yeni oyunda mesaj noktası.** `decideChatRead(gameCreatedAt:)` + `kChatReadServerSince = 2026-10-02` (web `CHAT_READ_SERVER_SINCE` ile BİREBİR; port sunucuya #649 ile 1 Eki'de yazmaya başladı). Eşikten sonra kurulmuş oyunda sunucu KESİN boş + cihaz boş → yabancı mesajların hepsi okunmamış, damga yazılmaz; sunucu bilinmiyorsa eski güvenli tohum.
- **W7 — Hamle Avı deposunun sahibi.** `HamleAviLocal.owner` + `HamleAviStore.claimFor` (web `claimHamleAviFor` ile aynı kural), `HamleAviScreen.initState` ilk okumadan önce çağırır. Yazma beklenmez: `SharedPreferences` önbelleği eşzamanlı güncelleniyor.

**Kapılar:** `chat_read_test` vaka 10-13 (web `verify-chat-read` ile aynı) · `online_game_chat_test` yeni ekran testi (yeni oyun → rozet 3, yazma yok); dosyanın `pumpScreen`i artık ESKİ bir oyun tarihiyle kurar (varsayılan `created_at` = şimdi, mevcut "tohum" testlerini yeni kurala sokuyordu) · `hamle_avi_store_test` sahiplik grubu (web `verify-hamle-avi` §4 ile aynı). `flutter test` 1442/1442 (W7 öncesi tam koşum) + ilgili dosyalar W7 sonrası.

**Tuzak (biçimlendirici):** `dart format`ı `pub get` YAPILMAMIŞ bir çalışma ağacında koşmak, dil sürümünü çözemediği için eski stile döndü ve `online_game_screen.dart`'ın 1.281 satırını değiştirdi. `pub get`ten sonra bile ekran dosyası ve depo testi kendi başına biçim-temiz değil (ilgisiz hunk'lar çıkıyor) → yalnız kendi hunk'larını uygula, dosyanın tamamını biçimlendirme.

**Doğrulama sınırı:** iki gerçek oturum + gerçek Realtime gerekir → `mobile/TESTING.md` §44.

## Parça 274 — Harf Ağı sonuç ölçümü: port ikizi (15 Aralık 2026, ROADMAP #57, taslak PR — 1.2.0 treni)

**Ne:** Web'in `harf_agi_events` ölçümünün (PR #1062: sunucu CANLIDA, `harfAgiApi.ts`, admin kartı, Gizlilik §6 (13)) Dart ikizi. `data/harf_agi_api.dart` (`HarfAgiGateway` + `SupabaseHarfAgiGateway` + saf `harfAgiEventRow`), `HarfAgiScreen`e `gateway`/`anonId` (null → ölçüm yok), `setup_screen._openHarfAgi` bağlar. Kelime Avı (`kelime_avi_api.dart`) kalıbı.

**Kurallar (web ile AYNI):** tur başına EN FAZLA BİR satır (`_loggedRound`, her turda sıfırlanır) · süre doldu → `time` (seconds 300) · BİTİR onayı → `finish` · tur sürerken ÇIKIŞ → `left` (kelime varken onay sonrası; yokken onaysız; `new_record` hep false) · tanıtım/sonuç ekranından çıkış satır YAZMAZ · onay penceresi açıkken süre akmadığından `seconds` `_remainingMs`ten hesaplanır. Hesap kimliği, bulunan kelimeler ve harfler YAZILMAZ.

**Kapılar:** `harf_agi_parity_test` web `harfAgiApi.ts`in insert sütunlarını + sunucu tavanlarını (2000/20000/25/5000/300) + sonuç adlarını kilitler; `harf_agi_screen_test` 5 yeni ölçüm testi (finish/time/left ×2/vazgeç). Gizlilik metni ayrı PR'da (#1062, web+port birlikte).

**Bağımlılık / yığın:** Bu PR #1058'e (Harf Ağı portu) dayanır; `src/lib/harfAgiApi.ts` parite testi okuduğu için #1062'den TEK dosya olarak buraya da kopyalandı (aynı içerik, merge'de çakışmaz). ⚠ Sıra: #1062 ve bu PR AYNI sürümde (1.2.0) çıkmalı — web yazıp port yazmazsa ya da tersi, Gizlilik metni yarım doğru olur.

**Doğrulama sınırı:** testler sahte uçla; gerçek `harf_agi_events` satırı cihazda doğrulanır (`mobile/docs/testing-olcum.md` §38).

## Parça 271 — Harf Ağı mobil portu + Hamle Avı "Kelimeki oyna"ya taşındı (15 Aralık 2026, ROADMAP #57, taslak PR — 1.2.0 treni)

**Ne:** Web'in Harf Ağı'nın (#1057, `kelimeki.com`'da) Dart portu ve aynı gün web'de yapılan ana sayfa düzeninin (#1056: Hamle Avı "Arkadaşınla Canlı"nın ALTINA, mini oyun ayırıcısının ÜSTÜNE) ikizi. Yeni dosyalar: `util/harf_agi.dart` (≈ `harfAgi.ts`: puan tablosu, komşuluk/yol, trie çözücü, aralıklı tahta üretici, kaçırılanlar, rekor sırası), `storage/harf_agi_store.dart` (≈ `harfAgiStore.ts`, anahtar `harf_agi_v1`, JSON biçimi web ile aynı), `ui/harf_agi/harf_agi_screen.dart` (≈ `HarfAgi.tsx`), `test/harf_agi_parity_test.dart`, `test/harf_agi_screen_test.dart`. Setup: `setupModeCards(hamleAvi:)` yuvası (Hamle Avı artık kartların içinde), `_HamleAviButonu` → `_MiniOyunlar` (Kelime Avı + Harf Ağı), `_AviGirisi.hamleAvi`. Yardım: "Harf Ağı" bölümü web `HelpModal.tsx` + port `help_modal.dart` AYNI PR'da (`help_text_parity_test` bölüm başlıklarını kilitler); Kelime Avı paragrafındaki *"Hamle Avı'nın altındaki"* bayatladığı için iki tarafta *"mini oyunlar arasındaki"* oldu.

**Yalıtım:** Kelime Avı ile aynı — motor/sunucu/k-lig/`funnel_events` YOK, rekor yalnız cihazda (web de ölçüm göndermiyor).

**Bilinçli yapı farkı — sayfa KAYMAZ:** Kelime Avı'nın gövdesi `SingleChildScrollView`; Harf Ağı'nda değil (web de `h-[100dvh] overflow-hidden`). Tahtadaki sürükleme bir dış kaydırıcıyla jest yarışına girmesin diye sürükleme `Listener` ile (jest arenası yok, ilk dokunuşta yol başlar); kaydırılan tek şey kelime kutusu (oyunda 76 px sabit, sonuçta kalan alanı doldurur). Tahta genişliği web formülü: `min(boardMax, max(200, yükseklik − 330))`, boardMax 4×4 300 / 5×5 330.

**İsabet:** hücre merkezinden hücre genişliğinin %36'sı yarıçaplı daire (web `cellAt` ile aynı) — çapraz geçişte yandaki taş yakalanmaz. Bağlantı çizgisi `CustomPainter` (turuncu %60, kalınlık hücrenin %12'si; PathOps YOK).

**Parite:** örnek tahtalar ve beklenen kelime SAYISI web doğrulayıcısından (`scripts/verify-harf-agi.ts`) okunur — TS trie ↔ Dart trie aynı sözlükte aynı kümeyi bulmak zorunda (4×4 örnekte 62, kaçırılanlar `SİNARA, TİFLİS, TİRFİL`). Üretici web ile aynı RNG dizisini BİREBİR üretmeyi hedeflemiyor (web doğrulayıcısının LCG'si JS çift duyarlıkta 2^53'ü aşıyor, Dart int'te aşmıyor); yalnız "kelime sayısı aralıkta" sınanır.

**`tap_target_test` istisnası:** sonuçtaki kelime linkleri akan paragrafın İÇİNDE (`WidgetSpan`) — `legal_modals.dart` ile aynı gerekçe, `_olcusuzIstisnalar`a eklendi.

**Birleşme notu:** #1052 ve #1055 de `setup_screen.dart` / `setup_mode_cards.dart` / `setup_screen_test.dart`'a dokunuyor; kesim günü sıralı squash'ta çakışma beklenir — yerleşim kuralı: "Kelimeki oyna" → YZ → Arkadaş → Hamle Avı → "Ya da bir mini oyun dene" → Kelime Avı → Harf Ağı.

**Kanıt:** `flutter test` tam takım yeşil (1410); `dart analyze` yeni dosyalarda yalnız deprecation info'su; web `npm run lint` temiz.

**Doğrulama sınırı:** gerçek parmakla sürükleme hissi, iPad yatay, anlam deposu ve gerçek sözlükte tahta üretim süresi cihazda ölçülmedi → `mobile/TESTING.md` §43.

## Parça 270 — Kelime Avı sonuç ölçümü: port ikizi (15 Aralık 2026, ROADMAP #56, taslak PR — 1.2.0 treni)

**Ne:** Web `kelimeAviApi.ts`in portu. `data/kelime_avi_api.dart`: `KelimeAviGateway` (`logEvent`), `SupabaseKelimeAviGateway` (hata yutar), saf `kelimeAviEventRow` (sütunlar web ile AYNI; `guesses` 0..6 · `seconds` 0..300 · `streak_before` 0..5000 kıskaçları sunucu CHECK'iyle eş). `kelime_avi_screen.dart`: tur başına TEK olay (`_loggedRound`, `_loadNext`/başlatmada sıfırlanır) — `found`/`missed` (`_finish`), `left` (seri varken onaylı `_confirmLeave`, serisizken `_handleExit`; intro/sonuç çıkışı ÖLÇÜLMEZ), `pass` (`_confirmPass`). Seri değeri güncellemeden ÖNCE alınır. `setup_screen.dart` gateway + `st.flags.anonId()` geçirir (Hamle Avı deseni). Gizlilik §6 (12) `legal_modals.dart`.
**Kapılar:** `kelime_avi_parity_test` (insert sütunları web kaynağından + kıskaçlar) · `kelime_avi_screen_test` (5 ölçüm testi) · `legal_text_test` ((12) + "on iki"). **Bilinçli:** cevap kelimesi ve hesap kimliği yazılmaz; pas bulma oranına girmez (sunucu RPC'si). **Doğrulama sınırı:** gerçek Supabase'e yazma yalnızca cihazda (`testing-olcum.md` §38).
## Parça 272 — Hamle Avı düğmesinden "YENİ" balonu kaldırıldı (16 Aralık 2026, kullanıcı, taslak PR — sonraki sürüm treni)

**Ne:** Web ikizi #1072 (`HamleAviButton.tsx`). `setup_screen.dart` → `_AviGirisi.badgeKey` artık `String?`; Hamle Avı çağrısı vermiyor, Kelime Avı'nın balonu duruyor. `setup_screen_test` → `hamle-avi-yeni` artık `findsNothing`.
**Ders:** `badgeKey` nullable olunca `ValueKey(badgeKey)` `ValueKey<String?>` üretir ve testteki `ValueKey<String>('kelime-avi-yeni')` ile EŞLEŞMEZ — Kelime Avı balonu da "kayboldu" gibi göründü; `ValueKey(badgeKey!)` ile düzeldi. Anahtar türü dinamikse test bulamaz.
**Doğrulama:** `flutter test` setup_screen/tap_target/layout_parity 70 test geçti; `dart analyze` temiz. Cihaz kontrolü gerekmiyor (yalnız bir öğe kalktı).
## Parça 273 — Ana sayfa ayırıcı başlıkları 10 → 11 (16 Aralık 2026, kullanıcı, taslak PR — sonraki sürüm treni)

**Ne:** Web ikizi #1074 (`SetupModeCards.tsx` `Divider`). `setup_mode_cards.dart` → `SetupDivider` `fontSize: 10 → 11` ("KELİMEKİ OYNA" ve "YA DA BİR MİNİ OYUN DENE"). `setup_mode_cards_parity_test`, `setup_screen_test`, `text_scale_test`, `tap_target_test`, `layout_parity_test`: 81 test geçti.

## Parça 269 — Setup ana sayfa yeniden tasarımı: mobil port + YZ seviye metinleri (12 Aralık 2026, ROADMAP #55, taslak PR — 1.1.9 treni)

**Ne:** Web'in dört kartlı ana sayfası (#1045/#1046, `kelimeki.com`'da) `setup_screen.dart`'a taşındı. `_MainView {home, local, live}` eski `_liveView` bool'unun yerini aldı; ana sayfa HEP açılır (girişte otomatik Arkadaş açılışı + `AwayTracker` Setup'tan çıkarıldı; `decideInitialMainView` ve golden'ı `online_games_api.dart`'ta DURUYOR, Setup artık çağırmıyor). Yeni dosyalar: `ui/setup/setup_mode_cards.dart` (`KIcon`, `SetupDivider`, `SetupSubScreenTitle`, `SetupLogo` + "← Geri", `setupModeCards`), `ui/setup/k_icon_data.dart` (web `KIcon.tsx`'ten ELLE senkron path), `test/setup_mode_cards_parity_test.dart` (başlık/ipucu/ayırıcı/geri/KIcon geometrisi web kaynağından okunur), `test/support/setup_nav.dart` (`acYapayZeka`/`acArkadas`/`anaSayfayaDon`). Misafir "Arkadaşınla Canlı" → `showGuestLiveSheet`, düğme **"Şimdi değil"**, giriş tamamlanırsa Arkadaş ekranı. **YZ seviye hitapları** (web `aiLevel.ts` ile AYNI PR'da): Kolay "Karşımda o kadar zor…", Normal "Ortalama bir oyuncuyum…", Zor "İyi oyuncuyum, genelde kazanırım…".

**Bilinçli ayrışmalar:** web'in Paylaş·Yardım satırındaki `-mt-4` PORT EDİLMEDİ (Dart satırlarında zaten 0 boşluk); footer üstü boşluğu 32 px. Kelime Avı kartı #1040'ta (Hamle Avı altına girecek).

**Etkilenen testler (hepsi ana sayfaya göre güncellendi):** setup_screen/setup_cloud/auth/ipad_layout/game_link_routing/store_frames_preview/widget_smoke/unknown_route/reset_password + `integration_test/store_screenshots_test.dart` (kartı `ValueKey('mod-karti-arkadas')` ile açar).

**Birleşme notu (ÇÖZÜLDÜ, 12 Ara 2026):** #1040 `_HamleAviButonu`'nu `_AviGirisi`ye çevirmişti; çakışma #1047'de elle çözüldü: yeni ana sayfa yerleşimi korundu, #1040'ın sondaki "YA DA BİR OYUN KUR" ayırıcısı ATILDI, Kelime Avı düğmesi Hamle Avı'nın altında. İki kartın emoji kabı `KIcon` kabıyla aynı (28 px + 26 px). Parça numaraları sıraya göre: #1019 = 267, #1040 = 268, bu = 269.

**Doğrulama sınırı:** `flutter test` tam takım yeşil, `dart analyze` yalnızca info/deprecation; ekran görüntüleri Linux'ta üretildi (`build/screenshots/setup_ana_sayfa.png`, `setup_yapay_zeka.png`). Cihazda doğrulanmadı → `mobile/TESTING.md` maddeleri.

## Parça 268 — Kelime Avı mobil portu (12 Aralık 2026, ROADMAP #54, taslak PR — 1.1.9 treni)

**Ne:** Web'in Kelime Avı'nın (#1039) Dart portu. `ui/kelime_avi/kelime_avi_screen.dart` (≈ `KelimeAvi.tsx`), `util/kelime_avi.dart` (≈ `kelimeAvi.ts`), `storage/kelime_avi_store.dart` (≈ `kelimeAviStore.ts`), Setup'ta Hamle Avı'nın altında ikinci giriş (`_AviGirisi`, web `HamleAviButton`ın iki düğmesi), `help_modal.dart`'ta ayrı "Kelime Avı" bölümü (web `HelpModal.tsx` de aynı PR'da ayrı `<Section>`a bölündü).

**Yalıtım:** Hamle Avı ile aynı — motor/sunucu/k-lig/ölçüm YOK, rekor yalnız cihazda (`kelime_avi_v1`). Ölçüm (`funnel_events`) ve sunucu kaydı web'de de ertelendi.

**Bulunan hata (testle):** `kelimeAviMergeKeyStates` ilk yazımda `result.index > cur.index` karşılaştırıyordu; enum sırası `ok, near, no` web `RANK`ının (`no 0 < near 1 < ok 2`) TERSİ → klavye renkleri yükselmek yerine düşüyordu. `_rank` ile düzeltildi; `kelime_avi_parity_test` "klavye renkleri hiçbir zaman zayıflamaz". Ders: web'de sayısal rank gören yerde Dart enum'unun `index`ine güvenme.

**Taşan düzen (testle):** skor kartında PAS+ÇIK eklenince 320 pt @1,3'te 16 px sağa taşma; süre bloğu `Flexible(FittedBox)` oldu (geniş ekranda davranış değişmez).

**Setup yan etkisi (BİLİNÇLİ takas):** ikinci düğme (56 + 20 px) 393 pt @1,3 bileşiminde OYUNU BAŞLAT'ı ilk kareden 19 px aşağı itti (837 > 818); `setup_screen_test` o bileşimi ilk-kare şartından muaf tuttu (3 Kasım'daki 375 pt @1,3 muafiyetinin yanına). Web aynı yerleşimi taşıyor; geri almak/küçültmek ürün kararı.

**Kanıt:** `kelime_avi_parity_test` (20) + `kelime_avi_screen_test` (11) + `setup_screen_test` + `help_text_parity_test` yeşil; `dart analyze` yeni dosyalarda temiz; web `npm run lint` temiz. Web ↔ Dart davranış çapraz kontrolü (`evaluateGuess`/`mergeKeyStates` aynı girdilerde aynı çıktı) tsx ile elle koşuldu.

**Yatay düzen (12 Ara, kullanıcı iPad PR önizlemesinde bildirdi: *"aşağıya uzuyor ve kesiliyor"*):** tahta 300 px'te sabitti, yatayda klavye ekran dışına taştı. Web `landscape:max-w-[clamp(180px,calc((100dvh-440px)/1.2),300px)]` + port `_boardWidth` (yalnız YATAYDA; dikey yerleşim değişmedi). Playwright: 1024×700'de tahta 217 px, klavye alt sınırı 700 = viewport; testi `kelime_avi_screen_test` "YATAY (iPad 1024x768)". 844×390 yatay telefonda 180 px tabanına rağmen sığmaz, kaydırılır (kabul).

**Doğrulama sınırı:** gerçek cihazda klavye/dokunma/anlam deposu/iPad fiziksel klavye → `mobile/TESTING.md` §41. Sürüm adı bu PR'da ARTIRILMADI (#1019 artırıyor).


**Ölçüm (12 Ara 2026, kullanıcı: "funnel_events ile"):** `intro` → BAŞLA'da `funnel.kelimeAvi()` (cihaz başına bir kez; `FunnelRepo.kelimeAvi` + `FlagsStore.funnelKelimeAviSent`, web `funnelKelimeAvi` ikizi) + gizlilik (11) maddesi (`legal_modals.dart`, "on bir durum", 12 Aralık 2026). Doğrulama sınırı: ağ yazımı sahte uçla test edildi; gerçek satır cihaz listesinde (`mobile/TESTING` → `testing-olcum.md` §37).

## Parça 267 — Hamle Avı: doğru hamle SİLİK gösterilir + "Bir daha gösterme" işaretliyken Başla/Vazgeç kutusu (7 Aralık 2026, kullanıcı, taslak PR — 1.1.9 treni)

**Ne (kullanıcı):** *"Hamle avında oyuncu bilemediğinde doğru hamleyi tahtada silik şekilde gösterelim (normal oyunlarda son hamlenin olduğu gibi). Bir de 'bir daha gösterme' işaretlemiş kişi hamle avına tıklayınca oyun hemen başlıyor. Onun yerine başlat/vazgeç kutusu çıksın."* Web + port AYNI değişiklik.

- **"Silik" hamle = normal oyundaki SON HAMLE görünümü (kullanıcı düzeltmesi, 8 Aralık 2026):** ilk sürüm `Opacity 0.45` ile soluk çiziyordu ve kullanıcı reddetti (*"normal oyunlarda son hamlenin tahtada gösterildiği gibi gölgeli… birebir aynısı"*). Şimdi `BoardWidget.hintTiles` (hücre anahtarı → `Tile`, `owner` = oyuncu indeksi): boş hücredeki ipucu taşı `boardTile` gibi işlenir ve `isLastMove` yoluyla koyulaştırılır (`darken` 0.12/0.14) — web `Board.tsx` `hintTile` ile aynı. Süre bitince (`missed`) çözücü 50 ms sonra hamleyi hazırlar; sonuç penceresinin arkasında tahtada görünür, "Kapat" taslakları temizler ve taşlar kalır (`review`). ⚠ Eskiden doğru hamle `PLACE_TILE` ile TASLAK taş yerleştirilirdi; artık yerleştirilmez. "SONRAKİ"de `_hint` temizlenir.
- **Başla/Vazgeç:** `introHidden` artık "tanıtımı atla" DEĞİL "tanıtım METNİNİ atla": giriş fazı `intro` kalır, kutuda yalnızca tek cümle + VAZGEÇ/BAŞLA çıkar (madde listesi ve onay kutusu yok). "SONRAKİ" (sonuç penceresinden) bulmacayı hâlâ doğrudan başlatır — kutu yalnızca Setup'tan girişte. Vazgeç bulmacayı yakmaz (mevcut kural).
- **Sürüm:** `appVersion` + `pubspec` 1.1.9 (1.1.8 Apple'da onaylı).
- **Doğrulama:** `hamle_avi_screen_test` (yeni "Başla/Vazgeç" testi + review'da silik taş kontrolü; öteki `introHidden` testleri BAŞLA'ya basıyor), web `smoke.spec.ts` Hamle Avı testi. Cihaz doğrulaması yok: `mobile/TESTING.md` §35.

## Parça 266 — Başkasının skor kartında oyun geçmişi o kişinin gözünden (27 Kasım 2026, ROADMAP #49 seçenek (a), taslak PR — 1.1.8 treni)

**Ne:** Web'in `GameHistoryModal` düzeltmesinin (aynı gün, `main`'de) port ikizi. `game_history_modal.dart`: yeni `_isOwnerRow(e)` — kendi kartımda `currentUserId` (bilinmiyorsa eski gevşek davranış), başkasının kartında `widget.userId`. Satır vurgusu, "Hamleler" kutuları ve güncel ad ikamesi artık bundan beslenir; önceden `widget.isMe &&` yüzünden başkasının kartında hep −1'di (hamle penceresi yalnızca TOPLAM kutusu). `_fallbackPlayers` web'le aynı: "Sen" yalnızca kendi geçmişimde, başkasının kartında satır hedefin oyunuysa onun adı, değilse nötr "Oyuncu" (eskiden hedefin adı başkasının skoruna yapışıyordu). `_EntryCard`a `selfView` alanı.

**Bilinçli sınır (kullanıcı kararı, 27 Kas):** Favoriler'de sahibi başkası olan oyunda koltuk bulunamaz (`GamePlayerSnapshot`ta kullanıcı kimliği yok) → −1 KALIR. İsimle eşleme ve `players`a `user_id` yazan sunucu değişikliği YAPILMAYACAK.

**Kanıt:** `game_history_test.dart` → "başkasının kartı (ROADMAP #49 a)": hedefin oyununda güncel ad, Favoriler'deki başkasının oyununda dondurulmuş ad; tam `flutter test` 1332/1332.

**Doğrulama sınırı:** gerçek iki hesapla cihazda → `mobile/TESTING.md` §40.

## Parça 265 — Hamle Avı: "Hepsini çözdün" yalnızca hepsi ÇÖZÜLÜNCE; çözülmeyenler geri gelir (3 Aralık 2026, kullanıcı, #1003'ün ÜSTÜNE istifli — 1.1.8 treni)

- **Belirti (kullanıcı ekran görüntüsü, Android, rekor 12):** *"Hepsini çözdün! Şimdilik tüm bulmacaları gördün"*. Bulmaca ekrana geldiği an `seen`e giriyor ve bir daha seçilmiyordu; 1000 bulmaca GÖRÜLÜNCE (çoğu çözülmeden) banka "bitiyordu". Parça 264'ün çökmesi de aynı yoldan tetiklenmişti.
- **Karar (kullanıcı):** *"Bir oyuncunun çözdüğü bulmaca 1000 olunca çıkmalı. Çözemediklerini daha sonra tekrar ona çıkartmalıyız."*
- **Kural (`pickNext` ↔ `hamleAviPickNext`):** (1) hiç görülmemişlerden rastgele; (2) hepsi görüldüyse ÇÖZÜLMEMİŞlerden rastgele, `avoidId` (az önceki bulmaca) başka aday varken seçilmez; (3) hepsi ÇÖZÜLDÜYSE null → 'exhausted'. `solved` mağazadan okunur (yeni durum alanı yok). Mesaj gövdesi "gördün" → "çözdün".
- **Test:** `verify-hamle-avi` (görüldü ≠ çözüldü, çözülen çıkmaz, avoidId, tek aday kilitlenmez, hepsi çözülünce null) · `hamle_avi_parity_test` (aynı senaryo) · `hamle_avi_screen_test` (hepsi çözülü → mesaj + çökmez; görülüp çözülmemiş → bulmaca gelir).
- **Sınır:** `solved` #1003 ile başladı; ÖNCESİNDE görüp çözen oyuncular "çözülmemiş" sayılır ve taze bulmacalar bitince bir tur daha görür (rekor/seri etkilenmez). Bu oyuncunun 1000 görüleni zaten `solved`siz, yani ona da 1.1.8'de bulmacalar yeniden gelir.

## Parça 264 — Hamle Avı ÇÖKMESİ: banka tükenince `clamp(0, -1)` (2 Aralık 2026, admin "Hatalar" sekmesi, taslak PR — 1.1.8 treni)

- **Belirti:** admin → Hatalar, Android 1.1.7, 1 cihaz, 30 Kas 17:16: `ÇÖKME · Invalid argument(s): 0`; yığın `int.clamp ← _HamleAviScreenState._me ← build` (`hamle_avi_screen.dart`).
- **Kök neden:** `_load` sözlük gelince YENİ bir `GameController` kuruyordu; onun state'i `createInitialState()` → `players: []`. `restore` yalnızca `_loadNext` bulmaca seçerse çağrılıyordu; banka tükenmişse (`hamleAviPickNext` → null → `exhausted`) erken `return` ediliyor, kontrolcü oyuncusuz kalıyor, ilk `build`te `_me` = `players[_ownerIdx.clamp(0, 0 - 1)]` → `ArgumentError(0)`. `initState`te aynı kurulum boş pozisyonla `restore` ediliyordu; `_load`daki ikinci kurulum bunu atlamıştı.
- **Düzeltme:** `_load`daki yeni kontrolcü de `hamleAviPositionToState(_emptyPosition, …)` ile doldurulur (dinleyici ondan SONRA bağlanır). Web'de karşılığı yok (React ekranı `players[i]?.` ile `undefined` döndürüyordu; bkz. "JS'in bağışladığını Dart AFFETMEZ").
- **Test:** `hamle_avi_screen_test.dart` → *"banka TÜKENMİŞSE çökmez"* (tek bulmacalık banka + o bulmaca `seen`de). Duyarlılık ölçüldü: düzeltme geri alınınca test aynı `ArgumentError: Invalid argument(s): 0` ile DÜŞÜYOR.
- **Sınır:** "banka tükendi" yolunun sahada gerçekten bu cihazda mı tetiklendiği yığından kanıtlanamıyor (yığın yalnızca `_me`'ye kadar). Aynı çökmeyi üretebilecek BAŞKA bir yol: `_load` ile ilk kare arasında `_loadNext`'in hiç restore etmemesi — hepsi bu düzeltmeyle kapanıyor, çünkü kontrolcü artık hiçbir zaman oyuncusuz kalmıyor.

## Parça 263 — Hamle Avı çözülen bulmaca sayacı: port ikizi (27 Kasım 2026, ROADMAP #51 ön adımı, taslak PR — 1.1.8 treni)

**Ne:** Hesaba bağlı `solved_ids` kümesinin istemci yarısı. `hamle_avi_store.dart`: `HamleAviLocal.solved` (eski kayıtta anahtar yok → boş), `save(solved:)`, `mergeWithServer(best, seen, solved)` küme birleşimi. `hamle_avi_api.dart`: `HamleAviServer.solved` (`solved_ids`), `report(best, seen, solved)` → `p_solved_ids`. `hamle_avi_screen.dart` `_finish`: bulunan bulmaca KİMLİĞİYLE kümeye eklenir (`hamleAviMergeSeen`), rapor üç alanla gider. Web ikizi: `HamleAvi.tsx` `finish` + `hamleAviStore.ts` + `hamleAviApi.ts`. `legal_modals.dart` Gizlilik §2/§5 + "Son güncelleme" 27 Kasım 2026 (web `LegalContent.tsx` ile aynı PR — `legal_text_test` web tarihini okuyor).

**Neden SAYI değil KÜME:** `hamle_avi_report` çevrimdışı kuyruktan tekrar çağrılabilir; "+1" tekrarda şişerdi. Sunucu çözülen ⊆ görülen zorlar (kimlik uzayı sınırı).

**Sunucu CANLIDA:** migration `20261127094405_hamle_avi_solved` (27 Kas, `proacl` ölçüldü: anon yok; eski 2 argümanlı imza çalışıyor, geri alınan işlemde sınandı) — istemci yayınlanana kadar sayaç sunucuda boş kalır, zararsız.

**Kanıt:** yeni `hamle_avi_store_test.dart` (eski kayıt, alan korunumu, küme birleşimi tekrarda aynı, bozuk `solved`); `hamle_avi_screen_test` (bulununca `solved == [id]`, bulunamayınca boş); `legal_text_test` yeni cümleler.

**Doğrulama sınırı:** gerçek hesapla sunucuya yazılıp yazılmadığı yalnızca cihazda → `mobile/TESTING.md` §39. **Bilinçli eksik:** liste/sıralama/sekme YOK (tetik 40-50 rekor sahibi, ROADMAP #51).

## Parça 262 — Kaybeden misafire kayıt çağrısı + üyelik kutusu maddeleri (27 Kasım 2026, kullanıcı kararı, taslak PR — 1.1.8 treni)

- **Neden:** 16 Kas ölçümü — oyun bitiren 5 yeni cihazın hepsi misafir, hiçbiri kaydolmadı; çağrı yalnız PUAN alan misafire çıkıyordu. Kullanıcı: *"3. adımı ölçümsüz doğrudan yapalım"* (ROADMAP "Reklam kesik…").
- **Ne:** `FirstWinCelebrationId.misafirOyun` (`util/onboarding.dart`, web ikizi `onboarding.ts`) — puan almayan misafir cihaza ömür boyu BİR kez çağrı görür (AYNI `guestFirstPointsCelebrated` bayrağı, yeni depolama yok). `firstWinGuestIds` kümesi iki kimlik için CTA butonunu açar (`game_over_modal.dart`). `membership_perks_box.dart` iki madde web ile birlikte yeniden yazıldı.
- **Kanıt:** `tutorial_parity_test` (metin/CTA/kimlik kümesi web'den okunur + karar tablosu), `setup_screen_test`, `flutter analyze` (yeni uyarı yok); web `verify-tutorial-script` + `tsc` yeşil. Cihaz: `TESTING.md` §38.
- **Dikkat (28 Kas 2026 güncellendi):** web yarısı AYRI PR'la `main`'e girdi (#1006, `3ae31f6`; kullanıcı kararı: *"web'i ve portu ayırıp webi merge edelim"*) — web canlıda, uygulama 1.1.8'e kadar görmez. Bu PR artık YALNIZCA port; parite testi web kaynağını okuduğundan web `main`'de olmadan merge edilemezdi, şimdi olduğundan sorun yok. Karar notu: `docs/decisions/onboarding.md`.
- **Aynı PR'a eklendi (28 Kas 2026, kullanıcı isteği): Hamle Avı kartının sağındaki `›` → "SIRA SENDE"nin yeşil oynat üçgeni.** Web: `TurnTriangle`a `inline={false}` (marjinsiz, `block`), `HamleAviButton.tsx` kullanıyor. Port: `TurnTriangleBox` (`live_games_tab.dart`, geometri `_TurnTrianglePainter`la TEK kaynak), `_HamleAviButonu` kullanıyor, anahtar `hamle-avi-ok`. Kapı: `relation_icon_parity_test` (geometri). Gerçek render 390 px (Playwright): üçgen kartın sağ iç kenarına oturuyor (sağ boşluk 17 px = `px-4` + 1 px kenarlık), dikeyde kartın tam ortasında. Cihazda DENENMEDİ → `TESTING.md` §38.

## Parça 261 — Son-raf joker balonu: port ikizi (25 Kasım 2026, kullanıcı isteği, taslak PR — 1.1.7 treni, #983'ün ÜSTÜNE istifli)

**Ne:** Web'in yeni bağlamsal eğitim balonunun (`joker`: torba boş + sırası gelenin rafında joker → rafa çapalı "Tek veya çift jokerle bit, +25/50 puan bonus kazan. Ama dikkat, elinde kalırsa -10 puan yazar.") port ikizi. `util/onboarding.dart`: `OnboardingHintId.joker` (SIRAYA girmez — `onboardingHintOrder` aynı), `hasJokerEndgame`, `onboardingHintMs`/`onboardingHintJokerDuration` (7 sn), `OnboardingHintInput.jokerEndgame` (zorunlu alan), `pickOnboardingHint` en başta tur eşiklerine bakmadan karar verir. `OnboardingHintScheduler.onMoves(jokerEndgame:)`; `game_screen.dart` (sıra İNSANDA) + `online_game_screen.dart` (`s.current == _mySlot`) hesaplayıp geçiriyor; raf `HintAnchor` ile sarıldı, `_rackKey` DIŞINDA (rafa-bırak alanı değişmedi).

**Kanıt:** `tutorial_script_test` web `verify-tutorial-script` vakalarının birebir eşini (altı joker vakası + `hasJokerEndgame` tablosu + metindeki 25/50/10'un `jokerFinishBonus`/`jokerEndPenalty`e bağlanması) koşuyor; `tutorial_parity_test` metni ve `ONBOARDING_HINT_JOKER_MS`i web kaynağından okuyor. `flutter test` 1315/1315, `dart analyze` hata/uyarı yok.

**Doğrulama sınırı:** balonun RAFA doğru çizilip çizilmediği, 7 sn kalıp kalmadığı ve sürükleme alanını bozmadığı yalnızca cihazda görülür → `mobile/TESTING.md` §37. Bağımlılık: metin −10 diyor; #983 (Parça 260) olmadan yayınlanırsa yanlış kural söyler — bu yüzden birleşik dalda #983'ten SONRA.

## Parça 260 — Oyun sonunda rafta kalan joker −10 (24 Kasım 2026, kullanıcı kararı, taslak PR — 1.1.7 treni)

**Ne:** Dart motoru web ile aynı kuralı alıyor: `kelimeki_core` `jokerEndPenalty = 10` + `rackEndValue`/`rackEndTotal` (`constants.dart`), `_endGame` ve `game_over_modal.dart`ın "Kalan" sütunu artık bundan geçiyor; yardım metnine "Oyunun Sonu" paragrafı eklendi (web `HelpModal.tsx` ile birebir aynı cümleler). Web ikizi/gerekçe: `docs/decisions/game-rules.md` → "Rafta kalan joker −10".

**Kanıt:** yeni golden `reducer_crafted_joker_end.json` (`run_all.dart`a kayıtlı) — web motorunun ürettiği değerleri Dart'ın birebir tutturması paritenin kanıtı (6926 kontrol, 0 hata). `reducer_human2.json` bir satır değişti.

**Doğrulama sınırı:** SQL tarafı (`submit_move`/`check_turn_timeout`) canlıda DEĞİL, kesim gününde uygulanır; eski mobil sürümlerde bitiş ekranı joker kalan oyunlarda "Kalan" satırı 0 gösterir (skor sunucudan, −10'lu).


## Parça 259 — Beyin Ligi isimlerinin yanına rütbe mührü (20 Kasım 2026, kullanıcı isteği — web ikizi `BeyinLigiList.tsx`, taslak PR — 1.1.7 treni)

Kullanıcı: *"Beyin ligindeki isimlerin yanına da rütbe rozeti koyalım puan ligi gibi."* 2 Ekim'deki "Beyin Ligi'nde mühür YOK" kararı (`docs/decisions/league-system.md`) değişti. `beyin_ligi_list.dart`: `RankScores` (friends_modal ile aynı desen) satırların id'leri için `ensure` çağırıyor; `BeyinLigiRowTile` yeni `tier` alanıyla ismin yanına `RankSeal(size: 18)` çiziyor. Puan Ligi'nin aynısı: "senin sıran" satırında mühür YOK, puan bilinmiyorken (null) mühür HİÇ çizilmez. Migration/sunucu değişikliği YOK (`leaderboard` view'ından toplu okuma zaten vardı). `beyin_ligi_test.dart` "mühür YOK" iddiasını "satır sayısı kadar mühür + kademe puandan türer"e çevirdi. Doğrulama: `beyin_ligi_test`, `leaderboard_layout_test`, `text_wrap_test` yerelde geçti. **Sınır:** cihazda görünüm (uzun isim + 1,3 yazı ölçeği + dar ekran) ölçülmedi → `mobile/docs/testing-klig.md` §13.x.

## Parça 258 — Uygulama içi puan isteği (20 Kasım 2026, ROADMAP #42, taslak PR — 1.1.7 treni)

**Ne:** oyun sonunda işletim sisteminin kendi puan penceresi (`in_app_review`: iOS `SKStoreReviewController`, Android Play In-App Review). Web'de karşılığı YOK (yalnızca port). Gerekçe: App Store'da hiç yorum yok; kendi uygulamana yorum yazmak yasak (Review Guidelines 5.6), tek temiz yol OS penceresi.

**Kural (`util/review_prompt.dart`, saf fonksiyon):** oyuncu o oyunu KAZANDI + bu cihazda en az 3 oyun bitti (yerel + Canlı) + o oyunda ilk-galibiyet kutlaması gösterilmedi + toplamda en fazla 3 istek + iki istek arası ≥120 gün. Sayaçlar `FlagsStore`ta (`review_games_finished`, `review_ask_count`, `review_last_asked_ms`). Kural seçimi (3 oyun / 120 gün / tavan 3) AJANIN önerisi; ROADMAP #42 yalnızca "3.–5. oyun ya da galibiyet" diyordu. Değişmesi bir ürün kararı.

**Çağrı yeri:** iki oyun ekranı (`game_screen.dart` ve `online_game_screen.dart`) `showGameOverModal` kapandıktan SONRA `_puanIstegi`yi çağırır (iki ekran deseni paylaşıyor — biri değişirse öteki de). `maybeAskStoreReview` (`data/store_review.dart`) sayacı artırır, işareti OS çağrısından ÖNCE koyar, her hatayı yutar.

**Bilinçli yok:** "memnun musun?" ön elemesi (Apple/Google yönergelerine aykırı); pencerenin gösterilip gösterilmediği bilinmez (OS bildirmez); web.

**Doğrulama sınırı:** `test/review_prompt_test.dart` kuralı ve sayaç akışını sahte `StoreReview` ile sınar. OS penceresi ancak GERÇEK cihazda/mağaza kurulumunda görülür: TestFlight'ta pencere çıkar ama yorum gönderilemez; Play'de yalnızca Play'den kurulu pakette (`mobile/TESTING.md` §36).

## Parça 257 — 1.1.6 TestFlight turu bulguları: çevrimdışı metin KIRMIZI, çevrimdışıyken ağa çıkma, "Tüm oyuncular", e-postada klavye titremesi (9 Kasım 2026, kullanıcı)

**Bulgu (1.1.6 TestFlight, cihaz turu — kullanıcı hepsini "acil değil, sonraki sürüme" dedi):** (1) iPad Giriş penceresinde **e-posta** yazarken titreme sürüyor, şifrede yok (Parça 253 pencerenin ÜST kenarını sabitlemişti). (2) Uçak modunda Skor Kartı 7-8 sn "Yükleniyor…" gösterip sonra "İnternet bağlantısı yok" diyor. (3) Arkadaşlar "İnternet bağlantısı yok" derken **Tüm oyuncular** "Başka oyuncu yok." diyor. (4) "İnternet bağlantısı yok" her yerde KIRMIZI olmalı.

**Kök nedenler (koddan + ölçümle):**
1. **Titreme:** iPad'in QuickType öneri şeridi e-posta alanında yazarken açılıp kapanıyor (~35 pt), şifrede sabit. Her değişimde `viewInsets.bottom` oynuyor ve `Dialog`'un içindeki panel kalan alana sığmak için 35 pt kısalıp uzuyor (`modal_keyboard_stabil_test`: panel 386 → 351 pt) — içindeki alanlar kayıyor. Parça 253 üste yasladı ama BOYU sabitlemedi. Bu açıklama cihazda DOĞRULANMADI; ölçüm yalnızca mekanizmayı gösteriyor (e-posta/şifre farkıyla uyumlu).
2. **7-8 sn:** `StatsRepo` okumaları çevrimdışıyken de sunucuya gidip zaman aşımını bekliyordu; ekran ancak sonra `online`a bakıp metni seçiyordu.
3. **Tüm oyuncular:** dizin boş döndüğünde çevrimdışıyı ayırmıyordu (arkadaş sekmesi ayırıyordu). **Web'de de AYNIYDI** (`FriendsModal.tsx`).
4. Çevrimdışı metin her yerde `text-muted`/`_muted` idi.

**Değişiklik:** `ui/game/modal_shell.dart` `_KararliKlavye` (klavye BÜYÜRSE hemen izlenir, küçülme yalnızca ≥150 pt ise; 0'da sıfırlanır — bedel: şerit küçüldükten sonra panel ~35 pt kısa kalır, bir kez uzamak her tuşta oynamaktan iyi). `StatsRepo`: `playerStats`/`myRank`/`myBeyinRank`/`ageGenderLabel` çevrimdışıyken ağa HİÇ çıkmaz. `friends_modal.dart`: Tüm oyuncular çevrimdışı dalı. Kırmızı (`kRed`): `friends_modal` (arkadaş sekmesi + Tüm oyuncular), `live_games_tab`, `live_game_create_form`, `score_stats_section` (`emptyText == kOfflineNoConnection`). **Web ikizi PR #954** (aynı yüzeyler + Tüm oyuncular). `kOfflineAiSuggestion` ("İnternet bağlantısı yok ama sorun değil, yapay zeka ile…") Setup'ta YALNIZCA "İnternet bağlantısı yok" kısmı kırmızı, devamı normal (kullanıcı kararı, aynı gün; `Text.rich`, web `OFFLINE_AI_SUGGESTION_RED/REST`); Canlı oyun kur formundaki hata satırında aynı cümle hata stiliyle tamamen kırmızı kalır.

**Setup footer İKİ satır (aynı gün, kullanıcı: *"Footer'daki Yardım çok aşağıda gözüküyor"*):** dört madde tek `Wrap`teyken büyük yazıda "Yardım" alt satıra tek başına düşüyor, ilk satırın sonunda başıboş bir `·` kalıyordu. Artık BİLİNÇLİ iki satır: Kullanım Koşulları · Gizlilik Politikası / Paylaş · Yardım (`setup_screen.dart` `Column` + iki `Wrap`; web ikizi `Setup.tsx`, PR #958). Ayraç sayısı 3 → 2 (`setup_screen_test` iki yerde). Yeni test: *"footer İKİ satır"* (ölçek 1,0 ve `kMaxTextScale`; Paylaş ile Yardım AYNI satırda; değişiklik geri alınınca düşüyor). ⚠ "Yardım'ı sayfanın üstüne taşıma" (GİRİŞ yanında "?" ikonu) ayrı bir seçenek olarak önerildi, YAPILMADI — kullanıcı yalnızca görünümü kastetti.

**Kapılar:** `modal_keyboard_stabil_test` (3 test: şerit 350↔385 oynamaz, kapanınca sıfırlanır, gerçek küçülme izlenir), `score_card_test` ("ağa HİÇ çıkmaz" + kırmızı), `friends_test` ("Tüm oyuncular" çevrimdışı + kırmızı). Düzeltmeler geri alınınca dördü de düşüyor (ölçüldü).

**Doğrulama SINIRI:** titreme cihazda GÖZLENMEDİ (iPad'de `mobile/docs/testing-ux-turlari.md` §36). Çevrimdışı canlı listeler/davet formu kırmızısı widget testiyle değil kaynak okumayla doğrulandı.

## Parça 256 — Hamle Avı mobil portu + gizlilik/yardım ikizi (3 Kasım 2026, ROADMAP #48, taslak PR — 9 Kasım treni)

**Ne:** Web yarısı (PR #923, `f48712a`) yayında; bu parça port ikizi. `ui/hamle_avi/hamle_avi_screen.dart` (web `HamleAvi.tsx`: faz makinesi loading→intro→play→found/missed→review/exhausted, 3 dk geri sayım, seri/rekor, "daha düşük geçerli hamle → pozisyon başa döner, süre SÜRER", süre bitince doğru hamle tahtada, anlam penceresi), `util/hamle_avi.dart` (saf mantık + `findAIMoves` ile Dart çözücüsü), `storage/hamle_avi_store.dart`, `data/hamle_avi_api.dart`, Setup'ta `_HamleAviButonu` (en üstte, her görünümde, "YENİ" balonu HEP görünür), `assets/hamle_avi/bank.json`. **Aynı PR'da:** Gizlilik metni (§2 rekor maddesi, §5 silme listesi, §6 "sekiz → DOKUZ durum" + (9), "Son güncelleme: 3 Kasım 2026" — web `LegalContent.tsx` + `legal_modals.dart` + `legal_text_test`) ve "Detaylı Kurallar › Hamle Avı" bölümü (web `HelpModal.tsx` + `help_modal.dart`, parite alt sınırı 11 → 12).

**Kapılar (yeni):** `hamle_avi_parity_test` — banka asset'i web dosyasıyla BAYT EŞİT · sabitler (süre/uyarı/tavan/tanıtım maddeleri) web kaynağından · `kHamleAviServerEnabled` ↔ web bayrağı · `hamle_avi_events` sütunları web `insert`iyle aynı küme · **Dart çözücüsü bankadaki anahtarı (`k`) YENİDEN üretir** (8 örnek; gerçek reducer'dan geçince skor farkı = `k`) · seri/rekor/görülenler. `hamle_avi_screen_test` — tanıtım + Vazgeç bulmacayı yakmaz · doğru hamle (dokunarak dizilir) → Tebrikler + rekor + `found` olayı · süre biter → Üzgünüz → Kapat → review (SONRAKİ + "vergi dahil toplam N puan") + `missed` olayı · seri yokken ÇIK uyarısız + `left` olayı.

**Bulunan hata (test yakaladı):** skor kartının soldaki oyuncu rengi çizgisi `Border(left: farklı renk)` + `borderRadius` ile yazılmıştı — Flutter bunu paint() sırasında reddeder ("A borderRadius can only be given on borders with uniform colors"). Çözüm: kırpılmış ayrı 5 px şerit + tek renkli kenarlık. Ders: renkleri FARKLI kenarlık + yarıçap web'de (CSS) serbest, Flutter'da değil.

**Etki analizi / bilinçli sapmalar:** (1) `color_tokens_test` "yalnızca DÖRT yerde" → BEŞ (Hamle Avı dördüncü sürükleme ekranı; `kMoveValid/Invalid` bırakma çerçevesi). (2) `setup_screen_test`: logo/link → ilk öğe artık Hamle Avı düğmesi (16/20 px aynı), düğme → ayırıcı → "KİME KARŞI" 20+20 yeni testle kilitli. (3) ⚠ **375 pt × 1,3 yazı ölçeğinde `OYUNU BAŞLAT` ilk kareden ~35 px aşağı düştü** (813,5 > 778): Hamle Avı satırı (~126 px) kullanıcı kararıyla (*"her yerde en üstte"*) her görünümde var. O tek bileşim ilk-kare şartından MUAF tutuldu (kaybolmadı, kaydırmayla bir hareket uzakta); 375@1,0 ve 393@1,3 sıkı kalır. Düğmeyi yukarı almak istenirse çözüm Hamle Avı satırını küçültmek. (4) Tanıtım balonları/eğitim ipuçları, Sınır İhlali onayı ve sunucu kelime doğrulaması web'deki gibi YOK.

**Asılı hayalet taş (4 Kas 2026) — DÜZELTME: bu hata WEB'deydi, portta GÖZLENMEDİ.** Kullanıcının ekran görüntüsü başta mobil uygulama sanıldı (hangi uygulama olduğu sorulmadı); gerçek hata web `Rack.tsx`'in `draggable` false olunca pointerup/cancel dinleyicilerini sökmesiydi (web düzeltmesi: PR #926, `docs/decisions/product-backlog.md`). Portun dinleyicileri koşula bağlı değil ve bu hatanın portta var olduğu KANITLANMADI. Yine de eklenen savunma kalıyor (`_clearGesture`): oynanabilir evreyi terk edince, yeni bulmacada, uygulama arka plana düşünce (game_screen `didChangeAppLifecycleState` ikizi — bu gerçek bir parite eksiğiydi), yeni dokunuşta ve `!_canAct` iken hareket olayında temizlenir. Regresyon testi (`hayalet taş ASILI KALMAZ`) duyarlı DEĞİL (Navigator yeni rota açarken aktif parmakları zaten iptal ediyor); yalnızca davranışı kilitler.

**Doğrulama sınırı:** `flutter test` (widget + çözücü) yeşil; **cihazda ÖLÇÜLMEDİ:** Dart çözücüsünün telefondaki süresi (web Node'da medyan 111 ms; burada Zor geniş arama ana izolatta SENKRON koşar — "Kapat"a basınca kısa donma olabilir), gerçek parmakla sürükleme, bankanın (692 KB) asset olarak yüklenme süresi, `hamle_avi_events` satırlarının `platform=ios/android` ile düşmesi → `mobile/TESTING.md` §35. **Gizlilik istisnası:** metin 1.1.6 yayınlanana kadar web'de de uygulamada da bu veriyi anlatmıyor (kullanıcı kararı); bu PR merge edildiği an web metni güncellenir, uygulama yarısı mağaza yayınında canlı olur.

**5 Kasım 2026 — web ikizi değişti, port uydu (kullanıcı kozmetik isteği, web `#933`):** Hamle Avı satırı `3 dk · en iyi hamleyi bul` → **`3 dakikada en iyi hamleyi bul!`**; "YA DA BİR OYUN KUR" ayırıcısı ile "KİME KARŞI" başlığı arası **20 → 8 px** (web `HamleAviButton.tsx` ayırıcıda `-mb-3`, Chromium'da ölçüldü; portta `setup_screen.dart` `SizedBox(height: 8)`). `setup_screen_test.dart` 20+20 → 20+8 ölçümüne güncellendi; Setup/layout/yazı ölçeği/dokunma hedefi testleri yeşil.

## Parça 255 — Canlı oyunda TASLAK rakip oynayınca ve çıkıp girince KALIR (5 Kasım 2026, kullanıcı isteği — web ikizi `docs/decisions/online-game-screen.md`)

**İstek:** *"Sıra rakipteyken yaptığım deneme tahtada dururken çıkıp tekrar geldiğimde (ya da rakip oynayınca) bıraktığım hamle geri gelsin. Rakip taslağımı bozan bir hamle yapmışsa rafa dönsün, yoksa kalsın."* Yerel/YZ oyunu bunu zaten yapıyordu (tüm `GameState`, `placed` dahil, kaydediliyor); Canlı'da durum her açılışta sunucudan kuruluyor ve `SYNC_ONLINE_STATE` `turnAdvanced`'te taslağı KOŞULSUZ siliyordu (31 Temmuz'da bilerek konmuş davranış).

**Kural (kullanıcı kararları):** taslak YALNIZCA (1) bir hücresine rakibin taşı oturduysa ya da (2) taşları sunucudaki rafımda bulunamıyorsa atılır. **Geçersiz olsa da kalır** (puan/vergi değişse de) — mesaj satırı canlı türetiliyor, sözlük tembel yüklendiğinden "geçerli mi" kararı ekran açılırken güvenilmez olurdu. Çakışmayla atılınca tek satır bilgi; kendi hamlemden sonra ve raf uyuşmazlığında sessiz. TTL YOK (kullanıcı: *"kişi zaten oynayıp çıkar"* — bayat kayıt gelse de çakışma/raf kuralı doğruluğu korur). Yerel kayıt BU cihaz; başka cihazda sıfırlanır. Sıra bende de çalışır (aynı mekanizma, özel dal yazmamak daha az kod).

**Ne yapıldı:** `kelimeki_core/lib/src/engine/live_draft.dart` (saf karar: `draftConflicts`/`rackCoversDraft`/`shouldKeepDraft`/`discardedByOpponent`) + `reducer.dart` `_syncOnlineState` (web `gameReducer.ts` ikizi, `SyncOnlineStateAction.savedDraft`) + `storage/live_draft_store.dart` (SQLite `live_drafts`, **şema v5**, ekleyici migrasyon; oyun başına dinamik anahtar prefs'e değil tabloya kuralı — `flags_store.dart` başlığı) + `online_game_screen.dart` (ilk senkronda kayıtlı taslağı okuma, değişince yazma — imza karşılaştırmasıyla, çakışmada bilgi satırı, mesaj zincirine `_draftNote`). Web: `src/utils/liveDraft.ts` + `gameReducer.ts` + `OnlineGameScreen.tsx` + `scripts/verify-live-draft.ts` (CI'da).

**Doğrulama ve SINIRI:** core `testLiveDraft` (web betiğiyle AYNI vakalar) 6920/6920; `online_game_screen_test.dart` 5 yeni ekran testi (kalma, atma + bilgi, çıkıp girince geri gelme ×3, atılan kaydın silinmesi) + bozulan eski test düzeltildi (**"tahtadan sürükleme" testi eski kuralı varsayıyordu**: rakibin hamlesi taslak hücresiyle çakışmalı); `storage_test.dart` `LiveDraftStore` ×6. **Duyarlılık kanıtlandı:** kural geçici eski haline çevrilince core'da 4, ekranda 3 test DÜŞTÜ. ⚠ **Golden vector'lar bu davranışı KAPSAMAZ** (`generate-golden-vectors` fixture'ları DEĞİŞTİRMEDİ; `reducer_sync` eski/yeni kuralda aynı) — iki taraf kendi vakalarını koşar. ⚠ **Gerçek 4→5 şema YÜKSELTMESİ test edilmedi** (testler taze veritabanı açıyor); cihazda 1.1.5'in ÜSTÜNE kurulum `mobile/docs/testing-arkadaslar-canli.md` Tahta bölümünde. İki hesapla uçtan uca davranış da cihazda/elle (`TESTING.md` §2).

**Elle test (5 Kasım 2026, kullanıcı, web önizlemesi, iPad T3 + iPhone T2):** çakışmayan hamlede taslak kalma, çakışanda rafa dönüş + bilgi satırı, çıkıp girince geri gelme, kendi hamleden sonra geri gelmeme, başka cihazda sıfırlanma **GEÇTİ**. **Joker DENENEMEDİ** (rafa joker gelmedi: 100 taşta 2 adet, sunucu dağıtıyor, zorlanamaz). Boşluk ekran testiyle kapatıldı: `online_game_screen_test.dart` 3 JOKER testi (joker koy → harf penceresi → çıkıp gir **harf korunur** · rakip çakışmayan hamlede **harfiyle kalır** · rakip jokerin hücresine oynarsa **rafa döner**); mutasyonla duyarlılık kanıtlandı (kayıtta joker harfi silinince ilk test düşüyor). ⚠ **Sınır:** web `OnlineGameScreen.tsx`'in joker PENCERE akışı ekran düzeyinde otomatik sınanmadı (yalnız reducer + kayıt yolu gerçek kodla simüle edildi: harf `Ş`/`Ç` korunuyor); web jokeri ancak raf jokerli geldiğinde elle sınanır.

⚠ **Bilinçli korunan davranış:** sürükleme sırasında rakip oynarsa `_cancelTileDrag` hâlâ tetikleniyor (taslak kalsa bile) — muhafazakâr, zararsız (taş sürüklenmeden önceki yerinde kalır).

## Parça 254 — Çevrimdışıyken boş durumlar yalan söylüyordu: "oyun kaydın yok", "arkadaşın yok", "Bir sorun oluştu" (3 Kasım 2026, 1.1.5 TestFlight turu madde 5)

Kullanıcı uçak modunda: Skor Kartı sıfırlar + *"Henüz hiç oyun kaydın yok."*, Arkadaşlar *"Henüz arkadaşın yok"*, Canlı davet *"Bir sorun oluştu"*. Üçü de okumanın `null`/boş dönmesini "veri yok" diye okuyordu.

- `StatsRepo` + `FriendsRepo`: `bool Function()? isOnline` ALANI (kurucu parametresi DEĞİL — #913 `StatsRepo` kurucusuna dokunuyor, çakışmasın) + `online` getter'ı; `bootstrap.dart` `onlineStatus.online`'a bağlıyor. Testlerde verilmezse `true`.
- Skor kartları (`score_card_modal` · `player_score_card_modal`): çevrimdışıyken `emptyText` = `kOfflineNoConnection`.
- `friends_modal`: liste `null` döndü VE çevrimdışı → `kOfflineNoConnection` (boş liste + çevrimiçi → eski metin).
- `live_game_create_form`: aynı bayrak arkadaş yok metnine; gönderim `catch`i ağ hatası ya da çevrimdışıysa `kOfflineAiSuggestion`.
- Web ikizi (`ScoreCard` · `PlayerScoreCard` · `FriendsModal` · `LiveGameCreateForm`, `useOnlineStatus`) ayrı PR'da hemen yayına girdi.
- ⚠ `dart format` dosyanın TAMAMINA koşulunca `tap_target_test`in 200 karakterlik pencere taraması düştü — yalnızca değişen satırlar elle biçimlendirildi.
- Testler: `score_card_test` + `friends_test`e çevrimdışı senaryoları.

## Parça 253 — iPad: klavye açıkken pencere titriyordu → KModal klavye açıkken ÜSTE yaslanır (3 Kasım 2026, kullanıcı bildirdi)

**Bulgu (uygulama, iPad yatay, takılı klavye):** *"giriş ekranında bilgileri girerken modal aşağı yukarı titreme yapıyor."* Ekran görüntüsünde alt kenarda iPadOS'un kısayol/öneri şeridi ("password for kelimeki.com").

**Kök neden (koddan):** `KModal` Material `Dialog` kullanıyor; `Dialog` `viewInsets`i alt dolgu olarak alıp paneli KALAN alanın ortasına koyuyor. Takılı klavyede ekran klavyesi yok ama kısayol/öneri şeridi var ve yazarken boy değiştiriyor → `viewInsets.bottom` oynuyor → ortalanmış panel her değişimde yarı fark kadar kayıyor. Web ikizi (`Modal.tsx`, `items-center`) yapısal olarak aynı ama bildirim uygulamadan geldi; web'e dokunulmadı.

**Düzeltme:** `KModal` klavye açıkken (`viewInsets.bottom > 0`) `Dialog(alignment: Alignment.topCenter)`; kapalıyken davranış AYNEN (ortada). Üste yaslı panel alt kenardaki değişimden etkilenmez. Klavye ilk açıldığında panel bir kez yukarı geçer (iPhone'da zaten kalan alana sığmak için yukarı kayıyordu).

**Kapı:** `test/modal_keyboard_test.dart` — iPad yatay (1024×768), şerit 55 → 90 pt: panelin üst kenarı değişmez; klavye kapalıyken panel ortada. ⚠ İlk sürüm `Dialog` kutusunu ölçüyordu (ekranı kapladığı için her durumda geçerdi) → panel (Material) ölçülecek şekilde düzeltildi; düzeltme geri alınınca test DÜŞÜYOR. Tam takım 1283/1283. **Sınır:** iPad'de denenmedi — `mobile/docs/testing-ux-turlari.md` §35.

## Parça 252 — İstatistik okumaları 522'de TEK sessiz yeniden deneme (3 Kasım 2026, günlük hata özeti)

**Bulgu:** 2 Kasım günlük özeti — 11 kaydın 10'u tek Android cihaz (1.1.4, `a84978`), hepsi 522; son 3 haftada 522 kayıtlarının 19/30'u aynı cihaz (1.1.3'ten beri), sunucuda 5xx yok → istek ağ yolunda kopuyor (cihazın bağlantısı). `online_games_repo.load` / `random_listings` Parça 251 ile 1.1.5'te kapandı; açık kalan `stats_repo.my_rank` (4) + `stats_repo.age_gender` (1) — Parça 251'in *"tekrar ederse ayrı karar"*ı tekrar etti. **Kullanıcı kararı (3 Kas):** *"Yap, 9 Kasım trenine koy"* — tek yeniden deneme, ikincisi de koparsa yine raporlanır.

**Değişiklik:** `StatsRepo._birKezDaha` — raporlanan üç okuma (`myRank`, `myBeyinRank`, `ageGenderLabel`) ağ hatası ya da geçici ağ geçidi kodunda (`isTransientServerError`: 408/502/503/504/522/524) 800 ms sonra BİR kez daha dener; sunucunun kendi reddi (P0001 vb.) denenmez. `OnlineGamesRepo._retrying`in dar kuralının aynısı, merdiveni kısa (tek basamak: bu okumalar kullanıcıyı bekletmiyor, mühür/satır sonra gelir). Raporlamayan okumalar (`playerStats`, `leaderboard`…) DEĞİŞMEDİ: zaten telemetriye düşmüyorlar. **Web ikizi YOK:** web bu üç okumayı raporlamıyor.

**Kapı:** `test/stats_retry_test.dart` (5 test: bir kez 522 → sonuç; iki kez → null + tek yeniden deneme; P0001 denenmez; üç okumanın hepsi; hatasız tek çağrı). Duyarlılık: yeniden deneme kaldırılınca düşüyor. Tam takım 1286/1286. **Sınır:** cihazda 522 üretilemez; yalnız `client_errors`ta `stats_repo.*` 522 satırlarının 1.1.6'dan sonra azalması izlenir (`mobile/docs/testing-olcum.md` §35).

## Parça 251 — `AuthRetryableFetchException(522)` yeniden denenmiyordu: durum kodu `statusCode`'da (28 Ekim 2026, günlük hata özeti)

Günlük özet (*"5 kayıt · 3 cihaz"*): `online_games_repo.load` → `AuthRetryableFetchException(message: error code: 522, statusCode: 522)` ve `stats_repo.my_rank` → `PostgrestException(code: 522)`; 25-27 Eki'de toplam 8 kayıt, aynı pencerede Supabase `edge_logs`'ta 5xx YOK (istek Cloudflare'de kopuyor). **Bulgu, istenenden farklı çıktı:** `522`/`524` zaten `isTransientServerError` kümesindeydi (web `GECICI_DURUM_KODLARI` ↔ `_geciciDurumKodlari`) — yani `PostgrestException(code: 522)` zaten tekrarlanıyordu. Kaçan şey auth istisnası: durumu `code`'da DEĞİL `statusCode`'da taşıyor, `_durumKodu` yalnızca `code`'a bakıyordu → liste yeniden denenmeden telemetriye düşüyordu. **Düzeltme:** `_durumKodlari` her iki alanı da okur (`util/offline_notice.dart`). Kapsam BİLEREK dar: küme değişmedi (500/429 dışarıda), auth'un kendi reddi (401) tekrarlanmaz — ikisi de testli (`live_games_test.dart`; düzeltme geri alınınca yeni test DÜŞÜYOR). **Web ikizi YOK:** web'in liste yolu PostgREST'ten geçiyor (`code` zaten okunuyor); `supabase-js` auth hatası bu yolda liste çağrısını düşürmüyor. `stats_repo.my_rank` bu parçada DEĞİŞMEDİ (tekrar denemesi yok, tek seferlik okuma; tekrar ederse ayrı karar). Doğrulama sınırı: cihazda 522 üretilemez; yalnız birim testi + `client_errors`ta bu satırın azalması izlenir (`mobile/docs/testing-olcum.md`).

## Parça 250 — Konmuş taşı BİR ÜST hücreye taşımak taşı rafa döndürüyordu (23 Ekim 2026, kullanıcı bildirdi)

**Bulgu:** *"Tahtaya koyduğum taşı alta veya başka bir kareye taşıyabiliyorum ama bir üstündeki kareye olmuyor, taş rafa dönüyor."*

**Kök neden (web'de ÖNCE okundu, port ikizi aynı):** bırakma noktası `DRAG_LIFT` (30 px) kadar KALDIRILMIŞ (hayalet parmağın üstünde). Hücre ~27 px olduğundan taşı bir üst hücreye taşımak parmağın yalnızca ~0-16 px oynaması demek; bırakma kararındaki `TAP_SLOP_ON_RELEASE` (24 px, "bir hücreden az giden jest hedef ifade edemez" varsayımıyla) bunu "titreşimli dokunuş" sayıp taşı GERİ ALIYORDU. Aşağı/yana taşıma ~27 px gerektirdiğinden eşiği geçiyordu — bu yüzden yalnızca yukarı bozuktu. Varsayım yükseltme yokken doğruydu; 27 Ağustos'ta eşik eklenirken yükseltmeyle çarpışması hesaba katılmamıştı (`game_screen.dart`taki eski yorum belirsizliği BİLİYORDU ve "kısa jest = geri al" diye çözmüştü — kullanıcı bunu hata olarak bildirdi).

**Düzeltme (kullanıcı kararı: seçenek A, "hayalet ne gösteriyorsa o olsun"):** konmuş taş, hayaletin GÖSTERDİĞİ boş bir hücreye bırakıldıysa (`tasimaHedefi`) bu TAŞIMA'dır, 24 px kuralı devreye girmez. Web: `App.tsx` + `OnlineGameScreen.tsx`; port: `game_screen.dart` + `online_game_screen.dart`. Tanıtım ekranı etkilenmez (taslak geri sürükleme yok).

**Bilinçli bedel:** konmuş taşa dokunurken parmağı 10-24 px kaydıran biri, üstteki hücre BOŞSA taşı geri almak yerine bir yukarı taşır. Hedef hücre yoksa/doluysa ya da taş en üst satırdaysa eski davranış (geri al) aynen. Mevcut 6/12/20 px titreme testleri (0,0 hücresi) geçiyor.

**Doğrulama:** `game_screen_test.dart` yeni test (düzeltme geri alınınca DÜŞÜYOR — duyarlılık kanıtlandı), tam takım 1272 geçti, `dart analyze` temiz, web `tsc` temiz. **Sınır:** web'de otomatik test YOK (yalnızca kod okuma + lint); cihazda denenmedi — `mobile/TESTING.md` / kök `TESTING.md` kontrol maddesi eklendi.

## Parça 249 — Uçak modunda avatar 45 sn "…", Başlat 45 sn "HAZIRLANIYOR…": profil çekimi de ağa gidiyordu (23 Ekim 2026, kullanıcı ölçtü)

**Bulgu (1.1.4 / 933, iPhone, uçak modu; Parça 246'nın ikinci turu):** bekleyen YZ oyunu hemen geliyor (246 çalışıyor), ama avatar "…" 45 sn sonra "IR"ye dönüyor ve "YENİ OYUN BAŞLAT"ın düğmesi 45 sn "HAZIRLANIYOR…" yazıyor.

**Kök neden (246 yalnızca bulut senkronunu kapsamıştı):** ikisi de aynı bayrağa bağlı — `AuthService._profileLoading`: avatar `identityLoading`, Başlat düğmesi `accountPending` (`user != null && accountName == null`) ile bekliyor. `_fetchProfile` çevrimdışıyken de `profiles`e gidiyor; supabase_flutter süresi dolmuş token'ı yenilemeye çalışıp geri çekilmeli tekrarla ~45 sn bekliyor, ancak sonra düşüp (Parça 29 Ağustos) yerel kopyaya geçiyor. Zaman aşımı da yoktu.

**Düzeltme:**
- `AuthService(isOnline:)`: bağlantı yoksa profil çekimi ağa HİÇ gitmez, doğrudan yerel kopyadan kurulur (246'daki "çevrimdışıyken ağa gitme" kuralı). `bootstrap.dart` `OnlineStatus`u `AuthService`ten ÖNCE kuruyor.
- `kProfileFetchTimeout` (8 sn): iyimser sinyal yanıldığında (captive portal, askıda istek) çekim düşmüş sayılıp aynı yola girer.
- Web ikizi YOK: web'de profil önbelleği yok (port bilerek ekledi, 29 Ağustos) ve bu yol portun kendi kararı.

**Testler:** `profile_cache_test.dart` iki yeni test (çevrimdışıyken fetcher HİÇ çağrılmaz + `identityLoading`/`accountPending` false; askıda çekim 8 sn sonra düşer). Tam takım 1274 geçti, `dart analyze` temiz (yeni test `fake_async` import'u `live_games_test`teki mevcut info ile aynı). **Sınır:** cihazda ölçülmedi — `mobile/TESTING.md` §8 maddesi güncellendi. Çevrimdışı açılışta yerel profil kopyası YOKSA (girişten sonraki ilk açılış uçak modunda) e-posta önekine düşer; bu eski, bilinen davranış.

## Parça 248 — Gölge önbelleği: öne dönüşte boşalt, ön planda değilken üretme (20 Ekim 2026, kullanıcı bildirdi)

**Belirti (1.1.4, `bf550a3`, iPhone):** Setup'ta "Kime karşı" düğmelerinin ve üstündeki alanın üzerinde KOYU/SİYAH dikdörtgenler — gölgeli yüzeylerin gölge alanlarıyla örtüşüyor. Uygulama arkada açıkken bir e-posta linki (Safari → "Open") ile öne getirilmişti; uygulama kapalıyken aynı akış tekrarlanınca görülmedi.

**Tahmin (cihazda KANITLANMADI):** `neo_box.dart`ın raster önbelleği (`Picture.toImageSync`, Parça 144) bir görüntüyü uygulama öne dönerken, GPU henüz kullanılamazken üretti ve bozuk kaldı. Önbellek girdileri hiç atılmadığından bozuk görüntü kalıcıydı.

**Önlem (iki parça):** (1) `obtain` yaşam döngüsü `resumed` değilken (`null` = bilinmiyor, izinli) YENİ görüntü üretmiyor, doğrudan çizime düşüyor; (2) `invalidateNeoBoxRasterCache()` — `app.dart` her `resumed`da çağırıyor: önbelleği boşaltıp render ağacının TAMAMINI boyamaya işaretliyor. Yalnızca `clear()` yetmezdi: ressamların `shouldRepaint`i (alanlar aynı) yeniden boyamayı tetiklemez, ekrandaki katman eski görüntüyü taşımaya devam ederdi. Bedel: öne her dönüşte bir tam boyama + ~10 desenin yeniden rasterleştirilmesi.

**Kapı:** `test/neo_box_lifecycle_test.dart` (2 test). ⚠ Testte `paused` KULLANILAMAZ — Flutter o durumda hiç kare çizmez; ölçülebilir ara durum `inactive`. Duyarlılık: kapı (1) kaldırılınca ilk test düşüyor. Tam takım 1273/1273 yeşil (ilk koşuda `game_session_host_test` bir kez düştü, tek başına ve ikinci tam koşuda geçti — aralıklı, bu değişiklikten bağımsız).

**Sınır:** bozuk görüntünün kendisi Linux'ta üretilemiyor; önlemin işe yaradığı ancak sahada sorunun bir daha görülmemesiyle anlaşılır. Cihaz maddesi: `mobile/docs/testing-ux-turlari.md` §34.

## Parça 247 — Gizlilik metni: anonim kod SEKİZ durumda gider (web oturum kaydı `anon_id`, 18 Ekim 2026, ROADMAP #47)

Web ikizi (`claude/web-sessions-anon-id`): `web_sessions`e cihazın anonim kodu eklendi (admin Huni v2 "Mağaza (cihaz)"); bu, gizlilik metnindeki "yedi durum"u **sekize** çıkarır (madde (8): girişsiz web ziyaretinin adım/mağaza/süre/etiket kaydı) ve "Son güncelleme" tarihini **18 Ekim 2026** yapar. Port `legal_modals.dart` aynı metni BİREBİR taşır (yedi → sekiz, (8) cümlesi, "Bu sekiz kaydın…", Gizlilik tarihi); Koşullar tarihi (12 Ekim) DEĞİŞMEDİ.

**Kapı:** `legal_text_test.dart` tarihi web kaynağından okuyordu; tarih tek başına yetmez, bu yüzden `sozler` listesine dört cümle eklendi (sayı + (8) + "reklamdan gelenlerin kaçının mağazaya gittiği…" + "Bu sekiz kaydın…"). Duyarlılık kanıtlandı: port metni geri alınınca 2 test DÜŞÜYOR.

⚠ **#862 aynı paragrafı değiştiriyor** (Android kurulum kaynağı cümlesi, "Son güncelleme" 13 Ekim): ikisinden sonra gelen metin çakışmasını çözer; tarih TEK ve en geç olan (18 Ekim) kalır, iki yeni cümle de korunur. Web+port AYNI turda merge (web `parite` işi).

**Sınır:** hukuki metnin kendisi (sekizinci durumun kapsamı) kullanıcı onayına bağlı; cihazda görülecek bir şey yok. Parça numarası 247 (#877=246) — başka bir taslak aynı numarayı aldıysa kesimde yeniden numaralanır.

## Parça 246 — Uçak modunda açılış 20-30 sn "Yükleniyor…" kalıyordu: çevrimdışıyken ağa HİÇ gitme (17 Ekim 2026)

Kullanıcı uçakta, uçak modunda gerçek deneyimi ölçtü: uygulama ~30 sn "yükleniyor", sonra "internet yok ama Yapay Zeka ile oynayabilirsin"; ertesi gün çevrimdışı bırakılan oyun "Devam Edenler"e yine 20-30 sn geç düşüyor. **İki şikâyet tek kök neden:** `SetupScreen._syncCloud` çevrimdışı olduğunu (`OnlineStatus`, 14 Ağustos) BİLİYORDU ama misafir taşıma → `flushPending` → `flushMirrored` → `list` zincirini yine de ağa gönderiyordu; her çağrı `getSession` içinde süresi dolmuş token'ı yenilemeye çalışıyor (gotrue `_refreshAccessToken`, 10 sn'lik tick penceresine kadar geri çekilmeli tekrar) ve liste ancak ağ denemesi DÜŞTÜKTEN sonra yerel aynadan kuruluyordu. Mesaj (`_offlineAiNotice`) da `saves != null` koşuluna bağlı olduğundan aynı süre kadar gecikiyordu.

**Düzeltme (web karşılığı: `navigator.onLine` ile anında karar):**
- `_syncCloud`: bağlantı yoksa ağ adımları (misafir taşıma, `games.flushPending`, `flushMirrored`) atlanır, `cloud.list(offline: true)` ağa gitmeden `_offlineList`ten (önbellek + ayna) kurar. 7 günlük ceza yine uygulanmaz (offline dalın değişmezi).
- `CloudSaveRepo.list`: `offline` parametresi + sunucu isteğine `kCloudListTimeout` (8 sn) — iyimser sinyalin yanıldığı durum (captive portal, askıda istek) ağ hatasıyla AYNI yola düşer.
- `_onConnectivity`: bağlantı DÖNÜNCE `_scheduleCloudSync()` — hızlı yol ağı atladığı için bunun olması şart (önceden yalnızca öne dönüşte senkron vardı; "bilinen sınır" notu TESTING §8'de).
- Çevrimdışı + ne önbellek ne ayna varsa (girişten sonraki ilk açılış uçak modunda) `_cloudSaves` boş listeye çekilir — aksi halde `list == null` ekranı sonsuza dek "Yükleniyor…"da bırakırdı (önceden de vardı, 30 sn sonra aynı yere düşüyordu).
- `bootstrap.dart`: açılışta çevrimdışıysa `checkVersionGate` atlanır (kapı zaten fail-open; splash 5 sn zaman aşımı kadar tutuluyordu). `OnlineStatus` artık erken kuruluyor.

**Testler:** `cloud_save_test.dart` (offline:true sunucuya istek atmaz; takılan bağlantı zaman aşımıyla offline yola düşer), `setup_cloud_test.dart` (çevrimdışı açılışta `listCalls == 0`, "Yükleniyor…" yok, bağlantı dönünce liste gelir — düzeltme geri alınınca DÜŞÜYOR). **Doğrulama sınırı:** gerçek uçak modu cihazda ölçülmeli (`mobile/TESTING.md` §8).

## Parça 245 — k-lig: sabit "senin sıran" satırı "yüklü mü" değil "görünür mü" ölçer (16 Ekim 2026, kullanıcı bildirdi)

*"k-lig tablolarında kişi ilk görünen listede yoksa alt kısımda sabit görünür, kaydığında kendi sıralamasına gelince kaybolur şekilde değil miydi? Beyin liginde 10. sıradayım ve altta kalıyor."* Web ikizi (taslak değil, `main`e gider): `claude/klig-benim-siram-gorunur` — `utils/ownRowPin.ts` + `hooks/useRowInView.ts`.

**Kök neden:** kural `meInList` = "satır yüklenen satırlar arasında mı". İlk sayfa 10 satır, iPad'de liste penceresi 8 satır gösteriyor → 9.-10. sıradaki oyuncunun satırı YÜKLÜ ama görünmez, sabit satır da hiç çıkmıyordu. Puan Ligi'nde aynı.

**Düzeltme:** `ui/score/own_row_pin.dart` — saf `shouldPinOwnRow` (web ile birebir) + `rowMostlyInView` (satırın ≥%90'ı) + `OwnRowTracker` (`GlobalKey` ikilisi, `RenderBox.localToGlobal` ile ölçer). İki yüzey: `beyin_ligi_list.dart`, `leaderboard_modal.dart` (kendi satırı `KeyedSubtree`, liste `viewKey`). Kare sonunda ve kaydırmada ölçülür, yalnızca DEĞİŞİNCE `setState`.

**Bulunan hata (testte yakalandı):** `ListView.builder` tembel — satır görünür alan + önbellek payının ötesindeyse HİÇ inşa edilmiyor. İlk sürüm "satır bulunamadı"yı `null` (ölçülemedi) saydı → `null` iken yüklüyse gizli → sabit satır gider → liste uzar → satır inşa edilir → görünmez → satır geri gelir: **sonsuz titreşim** (`pumpAndSettle` zaman aşımı). Düzeltme: görünüm VAR ama satır widget'ı YOKSA bu kesin `false` ("görünmüyor"), `null` yalnızca görünüm/boyut henüz yokken.

**Doğrulama:** `flutter test` yeni `own_row_pin_test.dart` (web parite: oran + 7 karar vakası web `verify-own-row-pin` ile birebir + 6 geometri vakası) + `beyin_ligi_test.dart`te 10. sıra widget senaryosu (sabit satır var → kaydır → kaybolur → başa dön → geri gelir). Duyarlılık: `shouldPinOwnRow` `inView == false` dalı kapatılınca widget testi DÜŞÜYOR. **Sınır:** gerçek iPad'de denenmedi (`mobile/docs/testing-klig.md` §13.x yeni madde).

## Parça 243 — "Tekrar Oyna": engellediğin rakiple oyun kurulmaz (S1) + arkadaş olmayan rakip → rastgele koltuk (S2) (13 Ekim 2026, taslak PR — 19 Ekim treni)

Kullanıcı kararı (#45-A S1): *"sadece engelleyen taraf da tekrar oynaya basabilsin ancak ona xyz kullanıcısını engellediğiniz için önce engeli kaldırmanız lazım mesajı ile engel ayarlarını getirebiliriz."* Web yarısı ayrı PR'da (`rematchSlots.ts` → `rematchBlockedOpponents`/`rematchBlockedMessage`, iki çağıran, `verify-rematch-slots`); karar kaydı `docs/decisions/random-opponent.md` §20.

**Ne yapıldı:** (1) `util/rematch_slots.dart` — saf kural + mesaj (web ikizi; vakalar `rematch_slots_test.dart`ta `verify-rematch-slots` ile BİREBİR). (2) `ChatRepo.rematchBlockedNames` (web `fetchRematchBlockedNames`): engel listesi OKUNAMAZSA boş döner — kolaylık denetimi, güvenlik kapısı değil, sunucu kapısı zaten var. (3) `ui/chat_scope.dart` + `app.dart`ta kök kapsam: oyun geçmişi modalı `ChatRepo` taşımıyordu ve üç çağrı zinciri var (`OnlineGamesScope` ile AYNI karar). (4) İki yüzey (`online_game_screen.dart`, `game_history_modal.dart`) aynı döngüyü uyguluyor: onay → engel kontrolü → *"<ad> kullanıcısını engellediğiniz için önce engeli kaldırmanız gerekiyor."* + **ENGEL AYARLARI** (`showBlockedUsers`) → kapanınca liste YENİDEN okunur: kalktıysa rövanş devam eder, hâlâ engelli biri varsa aynı uyarı döner (web ile aynı). VAZGEÇ hiçbir şey kurmaz.

**Engellenen taraf DEĞİŞMEDİ** (düğme açık, sunucunun "sizi engelledi" mesajı). Sunucu DEĞİŞMEDİ, migration yok.

**S2 (aynı PR, kullanıcı kararı):** *"mevcut 4 kişilik oyunda olduğu gibi 4. koltuk YZ olsun ama rastgele ve arkadaş eklenebilsin."* → arkadaş olmayan rakibin koltuğu AÇIK (rastgele) koltuğa döner, arkadaşlar davetli kalır, YZ yalnızca eski oyunda varsa son koltukta (kendiliğinden eklenmez). Sunucu `create_random_game` bunu ZATEN destekliyor. Web ikizi #858 (`buildRematchPlan`/`rematchConfirmText`/`rematchSentNotice`); port: `util/rematch_slots.dart` (`RematchPlan` + üç fonksiyon, vakalar web `verify-rematch-slots` (8)(9) ile BİREBİR), `FriendsRepo.rematchFriends` (hatada `null` — `friends()` zaten null döner, web'deki "fetchFriends hatada boş liste" tuzağı portta YOKTU), `ui/friends_scope.dart` (geçmiş modalına `FriendsRepo` taşımak yerine kök kapsam, `ChatScope`/`OnlineGamesScope` ile aynı karar), iki yüzeyde plan: kadro + arkadaş listesi onaydan ÖNCE okunur (metin kimin davet edileceğini önceden söyler), liste okunamazsa bugünkü akış, sonuç metni `createdNotice` üzerinden (yeni ilan "İlanın yayında" + "<ad> davet edildi." / katılma "Oyuna katıldın"). Oyun geçmişinde arkadaş planının cümlesi kart isimleriyle kurulur (`RematchPlan.withFriendNames`) — bugünkü metin BİREBİR.

**Web ↔ port farkı (bilinçli, S2):** web onay penceresinde bir "Kadro kontrol ediliyor…" FAZI gösteriyor; portta pencere diyalog zinciri olduğundan okuma sürerken yalnız `_busy` çift dokunuşu engelliyor (oyun ekranı) / hiçbir şey çizilmiyor (geçmiş, kadro okuması onaydan önce). Okuma saniyenin altında; görünür bir ara faz gerekirse sonraya.

**Web ↔ port farkı (bilinçli):** web'de rövanş penceresi tek bileşen, `blocked` bir FAZ; portta pencere diyalog zinciri (`showKConfirm` → `showKConfirm` → `showBlockedUsers`), yani web'deki "rövanş penceresini GİZLE (z-200 ↔ `Modal` z-150)" önlemi portta GEREKMEZ (diyaloglar zaten üst üste biniyor).

**Bulunan/öğrenilen:** (a) `GameHistoryModal`'da `ChatScope.maybeOf(context)` ilk yazımda `await`ten SONRA çağrılmıştı → `use_build_context_synchronously`; fonksiyonun başına, `OnlineGamesScope.maybeOf`un yanına taşındı. (b) Temel `FakeChatGateway.unblockUser` yalnızca çağrıyı kaydediyor, listeyi değiştirmiyor — "engel kalkınca devam" testi için `UnblockingChatGateway` (`test/support/fake_online_gateway.dart`) eklendi (temel sahteyi değiştirmek mevcut engel testlerini etkilerdi). (c) **Duyarlılık İKİ yüzeyde de kanıtlandı (S1 döngüsü ve S2 rastgele dalı için ayrı ayrı):** döngü koşulu devre dışı bırakılınca blokaj testleri DÜŞÜYOR, geri konunca geçiyor. (İlk deneme geçersizdi: `dart format` satırı bölünce metin değişikliği hiç uygulanmamıştı ve "testler hâlâ geçiyor" yanlış güven verirdi — değişikliğin gerçekten uygulandığı `count == 1` ile doğrulanmadan duyarlılık kontrolüne güvenme.)

**Doğrulama:** `dart analyze lib test` yeni uyarı yok (3 eski info) · `flutter test` **1213 test yeşil** (yeni: S1 — 9 saf kural, 3 oyun ekranı, 1 geçmiş; S2 — 17 saf kural/metin, 4 oyun ekranı, 1 geçmiş). **Doğrulama SINIRI:** iki gerçek hesapla cihazda DENENMEDİ (`mobile/TESTING.md` yeni madde); `GameHistoryModal`ın gerçek `ChatScope` bağlantısı (`app.dart`) yalnızca kaynak düzeyinde doğrulandı, kök kapsamla uçtan uca bir widget testi yok.

## Parça 241 — Yarım oyun hatırlatması: "hatırlatıldı" işareti sessizce kilitliyordu (12 Ekim 2026) — `[Sonraki sürüm]`, 1.1.4 treni

**Vaka:** hatırlatma (#731, 1.1.2'den beri) cihazda dört denemede hiç
görülmedi. Kullanıcı dördünü de AYNI yarım oyunla yaptı. Kural "aynı oyun bir
kez hatırlatılır" ve "teslim edildi" = *zamanı geçtikten sonra uygulama
açıldı* idi: ilk denemenin saatinden sonraki ilk açılış oyunu
`yarim_oyun_hatirlatilan`a yazdı, sonraki üç denemede
`yarimOyunHatirlatmasiKurulmali` false döndü ve HİÇBİR ŞEY kurulmadı —
hata yok, iz yok.

**Düzeltme:**
- "Teslim" artık platformdan: yeni kanal metodu `yarimOyunDurum`
  (`{bekliyor, teslim}`). iOS: bekleyen/teslim edilmiş istek listesi +
  `hepsiniTemizle` paneli silmeden önce kanıtı `UserDefaults`a yazar (Dart
  sorusu temizlikten SONRA geliyor). Android: alıcı `notify` anında
  `SharedPreferences`a yazar; `iptal` PendingIntent'i de iptal eder
  (`FLAG_NO_CREATE` sorgusu için). Bilinmiyorsa (web) teslim SAYILMAZ.
- Anahtar `yarim_oyun_hatirlatilan_v2`: eski, yanlış dolmuş işaretler bir
  kereye mahsus düşer.
- Setup teşhis satırı: `hatırlatma 13.10 19:00` (platform bekletiyor) ·
  `hatırlatma KURULAMADI` (Dart kurdu sanıyor, platformda yok) — günlerce
  beklemeden doğrulama.

**Bilinçli bedel:** iOS'ta görülüp Bildirim Merkezi'nden silinen hatırlatma
kanıt bırakmaz → aynı oyun bir kez daha hatırlatılabilir (güvenli yön).

**Doğrulama:** `flutter test` 1186 yeşil; regresyon testi (*"saat GEÇTİ ama
platform göstermedi"*) eski kural geri konunca DÜŞÜYOR. Parite testi yeni
metot adını ve `bekliyor`/`teslim` anahtarlarını Kotlin+Swift'te arıyor.
**Sınır:** Swift/Kotlin bu ortamda derlenmedi (CI); cihazda §34.

## Parça 242 — Rastgele Oyuncu: şerit hep görünür + "N koltuk kaldı" her yerde + tek seferlik tanıtım balonu (12 Ekim 2026, 19 Ekim treni) — `[Sonraki sürüm]`

Web ikizi `RandomGamesStrip.tsx` + `randomGames.ts` + `onboarding.ts` (taslak PR #850; karar: `docs/decisions/random-opponent.md` §22).
Kullanıcı: *"Rastgele oyun yoksa kutu çıkmıyor. Halbuki hep çıksa … 'Bekleyen oyun yok. Hemen aç.'"*, balon metni, *"her yerde x koltuk kaldı yazsın"*.

- **Şerit hep görünür** (`RandomStripMode`: `cards` · `empty` · `hidden`; `util/random_games.dart`): sunucu BAŞARIYLA boş dediyse tek satır (`random-strip-empty`, kare kart DEĞİL — alttaki Devam Eden Oyunlar itilmesin), tamamı düğme = başlıktaki "Rastgele oyun aç" ile AYNI eylem, boşken o bağlantı gizli. İlk çekim sürerken / ağ hatasında `hidden`: `_loaded` yalnızca BAŞARILI çekimde (ya da önbellekte) true — "Bekleyen oyun yok" yalan olmasın.
- **Balon:** `HintAnchor` (mevcut `hint_bubble.dart`) şerit BAŞLIĞINA çapalı, başlığın ÜSTÜNDE (aşağıda açılınca anlattığı satırı/kartları örtüyordu — web önizlemesinde görüldü). BİR kez: `FlagsStore.seenRandomHint` (web `kelimeki:seen-random-hint`), gösterim KARARINDA işaretlenir, 7 sn (`kRandomHintDuration`) sonra kapanır. Karar ile kapanış ayrı (mod değişince sayaç sıfırlanmasın). `flags` verilmezse (depo yok) balon HİÇ çıkmaz — web'de depolama kapalıysa "görüldü" varsayımının karşılığı. `LiveGamesTab` `services.storage?.then((s) => s.flags)` geçirir.
- **"N koltuk kaldı" her yerde:** kart durum satırı (`ilan-kalan`, benimkiler dahil; `ilan-bekliyor` anahtarı ve `kRandomMineWaiting` KALKTI) ve `RandomWaitingRow` etiketi (eskiden "Bekliyor n/N"). Sayı benim ilanımda `unfilledSeatCount` (açık + yanıtı beklenen davetli), başkasınınkinde `openSeats` (`cardSeatsLeft`). Neden: karma kadroda (arkadaş + "?") son açık koltuğu biri kapsa da sunucu oyunu açık 0 **ve** bekleyen davet 0 olunca başlatır (`_random_take_seat`) → açık koltuk 0 ama oyun `pending`; "0 koltuk kaldı" yanlış okunurdu.
- **Testler:** `random_games_test.dart` (saf kurallar: `unfilledSeatCount` · `cardSeatsLeft` · KARMA KADRO · `randomStripMode`; web parite: metinler + süre + `cardSeatsLeft(`/`seatsLeftLabel(game.player_count - dolu)` kalıpları), `random_games_ui_test.dart` (boş satır · dokununca form + "?" seçili · ilk çekim hatasında GİZLİ · balon bir kez/7 sn/ikinci açılışta yok · depo yokken yok · karma kadro kartta+satırda "1 koltuk kaldı"). Tam takım 1192 yeşil, `dart analyze` yeni uyarı yok (3 bilgi `main`'de de var).
- **Doğrulama SINIRI:** gerçek Canlı sekmesi yerleşiminde balon/üstteki sekme çubuğu çakışması ve karma kadro senaryosu cihazda görülmedi → `docs/testing-rastgele.md` → "Boş şerit + tanıtım balonu". Web önizlemesi (Chromium, 390 px) kullanıcıya gösterildi; Flutter widget'ı için ayrıca ekran görüntüsü ALINMADI.
- **Merge:** web #850 ile AYNI GÜN (19 Ekim kesimi); #850 zaten `mobile/app/test/random_games_test.dart`a dokunduğundan tek başına da mobil derlemeyi tetikler.

## Parça 240 — Yarım oyun hatırlatması ölçülmüyordu: `reminder_events` (11 Ekim 2026, taslak PR — 19 Ekim treni)

Kullanıcı: hatırlatma dört denemede de gelmedi; sonra *"ilk giren bildirim ayarlarını açmamış olacak, buna nasıl bildirim çıkartacaksın?"* ve *"Kimse kabul etmez bence. Ama kart gösterildi / kabul edildi / reddedildi olaylarını koymak lazım."* Kodu okuyunca: izin kartı yalnızca logoyla çıkışta (`SetupScreen._yarimOyunCikisi`); telefonu bırakarak ayrılma (`AppLifecycleListener.onHide`) doğrudan `oyundanAyrildi`ye gidiyor ve izin yoksa SESSİZCE hiçbir şey kuruyor — tam hedef kitle (yeni gelen) için. Bu yolda hiç sayı yoktu (3 Ekim'de telemetri *"gerek yok"* denmişti; karar bugün değişti).

**Ne yapıldı:** kimliksiz `reminder_events` (`data/reminder_events.dart`, `signup_events` deseni: global tek örnek + `configure`, fire-and-forget). Olaylar: `card_shown` / `card_accept` / `card_decline` (+ `card`: `izin`|`ayar`), `os_granted` / `os_denied` (HATIRLAT'tan sonra sistem diyaloğu), `set` (kuruldu), `skip_no_permission` (uygun ayrılış ama izin yok). Kancalar: `yarimOyunIzniAkisi` (`olay:` parametresi) ve `YarimOyunHatirlatici.oyundanAyrildi` (`olay:` ctor parametresi; "uygun mu" önce İZİN HARİÇ tüm koşullarla, sonra izinle ölçülür). Bootstrap `reminderEvents.configure` (signup_events'in yanında).

**Kararlar / dersler:**
- **`funnel_events`e DEĞİL, ayrı tablo:** oraya yeni olay gizlilik metnindeki "yedi durum"u değiştirir (`funnel-v2.md` → "Mağaza sütunu").
- **`anon_id` GÖNDERİLMEZ:** kimliksiz sayaç yeni bir durum açmaz → web+port hukuki metin DEĞİŞMEDİ. Bedeli: oranlar okunur, "kaç kişi" okunmaz; aynı cihaz her arka plana gidişte yeni `set`/`skip_no_permission` yazabilir. `anon_id` kolonu ilk sürümde açılmıştı ve KALDIRILDI (`20261011170500`): MCP `apply_migration` üç denemede zaman aşımına uğradı, kullanıcı SQL Editor'da elle çalıştırdı. ⚠ SQL Editor `schema_migrations`a kayıt yazmaz — migration dosyası kaydı kendisi ekliyor (`insert … where not exists`); elle uygulanan her migration için aynısı gerekir. Doğrulandı: kolonlar `id, event, card, platform, app_version, created_at`, üç sürüm kayıtlı.
- **Grant dersi (tekrar):** `grant insert … to anon, authenticated` YETMİYOR — bu projede Supabase `anon`/`authenticated`a varsayılan olarak TÜM yetkileri de veriyor (canlıda ölçüldü: SELECT/UPDATE/DELETE/TRUNCATE dahil). RLS'te yalnız INSERT politikası olduğundan fiilen kapalıydı ama ikinci migration `revoke all` + dar grant yazdı (`beyin_ligi_grant_daralt` ile aynı ders).
- **MCP `apply_migration` zaman aşımı SONUCU BELİRSİZ bırakır:** her denemeden sonra `to_regclass`/`schema_migrations` ile ölç, kör tekrar etme; küçültülmüş sorgu işe yaradı.

**Doğrulama:** `flutter test` 1.202 test yeşil (yeni: `reminder_events_test` 6 · `reminder_events_parity_test` 3 · `unfinished_reminder_test`e 11 ölçüm testi); `dart analyze` yeni uyarı yok. **Doğrulama SINIRI:** gerçek insert'i istemci yoluyla (PostgREST, anon anahtarı) bu ortamdan DENEYEMEDİM — proxy `*.supabase.co`yu reddediyor; RLS/grant SQL'den doğrulandı, uçtan uca cihazda (bkz. `mobile/docs/testing-olcum.md` §34 ölçüm maddeleri).

## Parça 239 — Koltuk numarası alt yarıdan kırpılıyordu: `Text.overflow` varsayılanı `clip` (11 Ekim 2026, 1.1.3 TestFlight)

Kullanıcı iPad'de gördü: *"koltuk numaraları yarınsından kesilmiş"*. Numara rakamı 56/34 px, yuvası 36/28 px; `Baseline` rakamı yuvanın üstüne taşıyordu ama `Text`in varsayılan `overflow: clip`i onu paragrafın KENDİ kutusuna (36 px) kırpıyordu. Bulgu `debugDumpRenderTree`de (`RenderParagraph size 36, overflow: clip`), düzeltme `overflow: TextOverflow.visible` (`live_game_create_form.dart`). Parça 230/231'in geometri testi konumu ölçüyor, KIRPMAYI görmüyordu → yeni test `koltuk numarası kırpılmaz`. Ders: taşırarak konumlanan metinde `overflow: visible` şart; kırpma yalnızca görüntü alınınca görünüyor.

**Aynı PR, ikinci düzeltme — yeni arkadaşlık isteği rozeti çıkmıyordu** (aynı TestFlight turu): `friend_requests` Realtime'da değil, sayı yalnızca açılışta/pencere kapanınca çekiliyordu. `AccountButton` artık sayıyı menü HER açılışta ve uygulama öne dönünce (`WidgetsBindingObserver`) tazeliyor; açık menüdeki "Arkadaşlar" rozeti `ValueNotifier` ile canlı (`_myRank` ile aynı `itemBuilder` tuzağı). Web ikizi `UserMenu.tsx`: `open` ve `visibilitychange` effect'leri. Test: `account_button_test.dart` → "yeni arkadaşlık isteği…".

**Üçüncü düzeltme — avatarın etrafında gri halka kalıyordu** (iPad, menüyü açıp kapatınca, kendiliğinden gitmiyor): `PopupMenuButton`ın `InkWell`i menü kapanınca düğmeye dönen odak ya da iPad imlecinin bayat "üstünde" durumu yüzünden `focusColor`/`hoverColor` halkasını çiziyordu. `_avatarMenu` Theme ile ikisini şeffaflaştırıyor (web: `focus:outline-none`, zemin vurgusu yok); bedel: menü satırlarında imleç-hover tonu yok. ⚠ NEDEN iki adaydan hangisi olduğu cihazda AYRIŞTIRILMADI (testte yeniden üretilemedi; odak testi düzeltme olmadan da geçti → atıldı) — ikisini de kapatan düzeltme seçildi. Cihazda doğrulanacak.

## Parça 228 — "Bildirimler kapalı" kartı: yarım oyun hatırlatması ayarlara yönlendiriyor (2 Ekim 2026) — `[Sonraki sürüm]`, 1.1.3 treni

- **Bildirim (1.1.2, Android, güncellemeden sonra):** *"yarım bıraktım geri
  yaptım ama bildirim uyarısı gelmedi. Sonra ayarlardan baktım, bildirimler
  kapalıymış."* Kart BİLEREK çıkmıyordu: ayarlardan kapatılmış izinde
  Android sistem diyaloğunu bir daha açmıyor (`deniedPermanently`),
  "HATIRLAT" hiçbir şey yapmazdı. Ama kullanıcı da neden hatırlatma
  gelmeyeceğini bilemiyordu. Karar (kullanıcı): *"ayarlar kartını 12 Ekim
  trenine ekle"*.
- **Ne yapıldı:**
  - `util/unfinished_reminder.dart` → `yarimOyunKartiSec` (SAF): izin
    açık → kart yok · sistem sorabilir → "Oyunun yarım kaldı" (HATIRLAT) ·
    sistem soramaz → **"Bildirimler kapalı" (AYARLARI AÇ)**. İkisi de
    Canlı kartıyla ORTAK sayaçtan yer (3 kez, arada 7 gün).
  - "Sistem soramaz" = Android `permanentlyDenied` **veya iOS `denied`** —
    Apple kalıcı reddi ayrı bildirmiyor; eskiden iOS'ta reddeden
    kullanıcıya işe yaramayan HATIRLAT kartı gösteriliyordu (bu da düzeldi).
  - Kanal `kelimeki/hatirlatma`ya üçüncü metot `bildirimAyarlariniAc`:
    Android `ACTION_APP_NOTIFICATION_SETTINGS` (+ API<26 yedeği), iOS 16+
    `openNotificationSettingsURLString` (altı `openSettingsURLString`).
  - **Dönüşte kurulum:** çıkış anında izin yoktu, hatırlatma kurulamadı.
    `YarimOyunHatirlatici.ayarlaraGonder(s)` oyunu bellekte tutar;
    `uygulamaAcildi` (öne dönüş) ÖNCE eski bekleyeni iptal eder, SONRA o oyun
    için `oyundanAyrildi`yi dener — aynı metot içinde sırayla, çünkü iki
    ayrı dinleyici iptal ile kurmayı yarıştırırdı. İzin açılmadıysa sessiz.
- **Doğrulama:** 10 yeni test (`unfinished_reminder_test.dart`: saf karar,
  dönüş akışı, dört kart senaryosu widget testi; parite testine üçüncü
  metot + ayar niyeti), tam takım **1.048 yeşil**, `flutter analyze` temiz
  (main'deki eski `fake_async` info'su hariç). ⚠ Ayarlar sayfasının
  gerçekten açılması ve dönüşte hatırlatmanın kurulması YALNIZ cihazda
  kanıtlanır: `mobile/TESTING.md` §34.
## Parça 236 — Engelle'nin port ikizi: istek/davet kartı, Engellediklerim, ⋯ menüsü, sohbet terimi (5 Ekim 2026, 19 Ekim treni)

- **Ne:** web #810/#811/#812/#813/#814'ün port yarısı. `block_confirm_sheet.dart`
  (ortak onay: önce engel, SONRA ret — engel düşerse pencere AÇIK kalır, davet/
  istek yerinde durur) · `blocked_users_sheet.dart` ("Engellediklerim": arkadaş
  olmayanı geri almanın tek yolu; "Engeli Kaldır" şikayete DOKUNMAZ, şikayetli
  satırda ayrıca "Şikayeti Geri Çek") · `friend_moderation_sheet.dart`
  (`mutedGameId` → `blocked`; kaldırma `unblock_user`, oyun id'si GEREKMİYOR) ·
  `friends_modal.dart` (kaynak `list_blocked_users`; istek kartı "ENGELLE";
  ⋯ menüsü Engelle / Engeli kaldır / Engel-şikayet ayarları; altta
  "ENGELLEDİKLERİM") · `live_games_tab.dart` (davet kartı "ENGELLE") ·
  `chat_settings_modal.dart` (terim; KALDIRMA `unblock_user` — kartlardan
  yapılan oyundan bağımsız engel de temizlensin) · `chat_api.dart`
  (`blockUser`/`unblockUser`/`blockedUsers`; `myModeration` artık kümeler döndürür).
- **Parite-kilitli metinler web'le BİRLİKTE değişti** (web CI `parite` işi
  okuyor): arkadaş menüsü etiketleri, `chatRules.ts`, `LegalContent.tsx`
  ("Son güncelleme: 19 Ekim 2026" — `legal_text_test` web↔port tarih eşliği),
  `Landing.tsx`. ⚠ Hukuki metin YALNIZ terim değiştirmedi: "sessize alınan kişi
  bunu hiçbir zaman göremez" engelle ile YANLIŞ (engellenen, davet/istek
  denerse "sizi engelledi" görür) — cümle yeniden yazıldı.
- **Bilinçli fark:** web'in `max-h-[55vh]` liste sınırı taşınmadı (`KModal`
  gövdesi zaten kayıyor, Flutter iç içe kaydırmayı zincirlemiyor — 27 Ağustos
  vakası). Puan Ligi: portta Beyin Ligi sekmesi/alt notu hiç yoktu;
  `kPuanLigiIntro` + `kPuanLigiNote` eklendi (eşitlik cümlesi alt notta).
- **Ders:** ROADMAP'in "port ikizi" maddesi `kPuanLigiNote`'un VAR olduğunu
  varsayıyordu — yoktu. İkiz yazmadan önce karşılığın portta gerçekten
  bulunduğunu grep'le doğrula.
- **Doğrulama:** `friends_test` · `chat_test` · `live_games_test` · yeni
  `block_parity_test` + tam takım yeşil. **SINIR:** iki gerçek hesapla
  davet/istek/engel akışı otomatik KANITLANAMAZ — cihaz listesi
  `mobile/docs/testing-arkadaslar-canli.md` → "Engelle / Engellediklerim".
## Parça 229 — Tanıtım kapısı: cihazda gerçek oyun başlayınca "görüldü" (2 Ekim 2026) — `[Sonraki sürüm]`, 1.1.3 treni

- **Bildirim (1.1.2, Android):** güncellemeden sonra çıkış yapmış hâlde YZ
  oyunu başlatınca tanıtım açıldı. Ölçüm: aynı `anon_id` 26-30 Eylül'de ÜYE
  olarak 3 oyun oynamıştı. Kapı üyeyi hesap yaşıyla durduruyor ama cihaza
  bayrak koymuyordu; misafir yalnızca yarım kayda bakılarak "yeni" sayıldı.
- **Ne yapıldı:** `setup_screen.dart` `_startNewGame` (gerçek oyun
  dispatch'inden sonra) ve `live/open_online_game.dart` (Canlı tahtanın tek
  kapısı) `markTutorialSeen()` çağırıyor — web #759'un ikizi (`App.tsx`
  `startLocalGame` + `onlineGame` effect'i). Kapının saf fonksiyonu
  (`shouldShowTutorial`) DEĞİŞMEDİ. (Parça 228 = #757, aynı trende.)
- **Test:** `setup_screen_test` → "girişli — hesap tanıtımdan ESKİ" artık
  `seenTutorial == true` bekliyor (eskiden `isFalse`tı ve AÇIĞI kilitliyordu).
  Negatif eş koşuldu: çağrı kaldırılınca test düşüyor. Tam takım **1.037
  yeşil**, `flutter analyze` temiz. Cihaz: `mobile/TESTING.md` §1.9.
## Parça 231 — Canlı oyun formu: 1. koltuk SEN, 4 kişide 2×2, numaralar hizalı (2 Ekim 2026) — `[Sonraki sürüm]`, 1.1.3 treni

- **İstek (kullanıcı, görsel taslak dört turda onaylandı):** 2 kişide arkadaş
  koltuğunun ÜSTÜNE 1 numaralı koltuk (kişinin kendisi); 4 kişide 1-2 üstte,
  3-4 altta. "SEN" etiketi yok · numaralar her durumda hizalı · isim
  numaraya binmez, "…" ile kesilir · numara ✕'e yaklaştırılır.
- **Ne yapıldı (web #764 ikizi):** `live_game_create_form.dart` → `_seat(k)`
  tek iskelet: avatar · isim (`Expanded`, ellipsis) · numara YUVASI · ✕
  YUVASI. Numara artık `Stack`'te mutlak değil, AKIŞTA sabit genişlikte
  (`OverflowBox` ile web'in `-mr-2`/`-mr-1` taşması); ✕'siz kartta yuva boş
  `SizedBox`. Dikey yerleşim Parça 230'un taban çizgisi kuralı (rakamın
  ortası yuvanın ortası). Başlık `OYUNCULAR` (· n/4). `kLiveFormEmptySeat4`
  `'Boş koltuk'` → `'Boş'` (ekran okuyucu "Boş koltuk N"). Kesik çizgili
  kartın dolgusu +1 px (dolu kartın 1 px kenarlığı Flutter'da dolguya
  ekleniyor — iç ölçüler, dolayısıyla numaralar, aynı kalsın).
  Parça 230'un dikey (sağ alt) kuralı ve `_kFiligranAltBosluk` KALKTI.
- **Test:** `live_games_test` → "koltuk numaraları hizalı, isim binmez"
  (ölçek 1,0 + 1,3; dört durum: 2 boş · 2 dolu · 4 boş · 4 dolu+YZ):
  aynı sütun aynı x, uzun isim yuvanın solunda biter, rakam yuvada ortalı.
  Negatif eş: ✕'siz kartın yuvası kaldırılınca "1 ve 2 numarası hizalı"
  düşüyor. "koltuk kartları" testi 2×2 yerleşimini ve SENİN koltuğunu
  (✕ yok, camgöbeği) kilitliyor. Tam takım **1.039 yeşil**.

## Parça 230 — Koltuk filigranı taban çizgisine göre yerleşiyor: iPhone'da alta yapışıktı (2 Ekim 2026) — `[Sonraki sürüm]`, 1.1.3 treni

- **Bildirim (1.1.2, iki telefon yan yana):** *"Kişinin yanındaki sayı
  android'de ortalı, iphone'da alta yapışık."* (Canlı oyun formu, 2 kişi.)
- **Ölçüm:** widget testinde filigran KUTUSU kartta tam ortadaydı (ölçek
  1,0/1,15/1,3 → merkez farkı 0,0); Space Mono Bold'un üç dikey ölçü
  tablosu aynı (hhea = typo = win: 1120/−361, fontTools). Yani fark kutunun
  yerinde değil, RAKAMIN KUTU İÇİNDEKİ yerinde — `height: 1` kutusuna
  ascent/descent'in nasıl dağıtıldığı. Flutter `proportional` taban
  çizgisini 0,76 em'e koyuyor, web `leading-none` 0,88 em'e; iOS cihazdaki
  kesin dağılım bu ortamda ÖLÇÜLEMEDİ (simülatör yok), ama kutuya
  güvenmeyen bir yerleşim her iki durumda da doğru.
- **Düzeltme:** `live_game_create_form.dart` → filigran `Baseline` ile
  yerleşiyor: yatayda taban çizgisi kart ortası + 0,35 em (rakam 0 → 700/1000
  em, yarısı) → rakamın ortası kartın ortasında; dikeyde web'in
  `bottom-0.5` + `leading-none` payı (2 px + 0,12 em). `TextScaler.noScaling`
  (web `px` ile sabit). ⚠ Android'de rakam ~5 px AŞAĞI iner — artık web'le
  ve iPhone'la aynı yerde.
- **Test:** `live_games_test` → "koltuk filigranı taban çizgisinden
  yerleşir" (ölçek 1,0 ve 1,3; yatay + dikey). Negatif eş koşuldu (eski
  yerleşimle düşüyor). Tam takım **1.039 yeşil**. Cihaz: `mobile/TESTING.md`
  → "Canlı oyun formu".
## Parça 232 — Android ikonu küçük ve etrafı beyazdı: adaptive ön katman İKİ KEZ küçülüyordu (2 Ekim 2026)

- **Bildirim (Samsung, ana ekran fotoğrafı):** *"Android'de ikon normal gözükmüyor. Ortada küçülmüş ve etrafı beyaz kalmış."*
- **Kök sebep:** `icon-adaptive-fg.png` üreticide (`mobile/scripts/generate-app-icon-masters.mjs`) ZATEN %66 güvenli bölgeye küçültülüyor; `flutter_launcher_icons` 0.14 ise ön katmana ayrıca varsayılan `android:inset="16%"` ekliyor. Sonuç: içerik katmanın 0,66 × 0,68 ≈ %45'i — görünen 72 dp alanın ancak ~2/3'ü, gerisi beyaz zemin. iOS ve eski Android (LEGACY mipmap, `icon-source.png`) ETKİLENMİYOR.
- **Düzeltme:** `pubspec.yaml` → `adaptive_icon_foreground_inset: 0` + `dart run flutter_launcher_icons` (tek değişen üretilmiş dosya `mipmap-anydpi-v26/ic_launcher.xml`: `16%` → `0%`). Tek küçültme üreticide kaldı; "kelimeki" yazısı görünen alanın ~%90'ı, yani 66 dp güvenli dairenin sınırında — yuvarlak maskede de kırpılmaz, tahta filigranının köşeleri kırpılır (doku, bilgi değil). Splash aynı PNG'yi kullanıyor ama inset yalnızca launcher XML'inde — splash DEĞİŞMEDİ.
- **Doğrulama:** sharp ile önizleme (katman 108 → görünen 72 → squircle maske): eski hâli fotoğraftakiyle birebir. **Sınır:** gerçek launcher'da görmek mağaza paketini ister (12 Ekim treni); ikon önbelleği yüzünden güncellemeden sonra launcher eski ikonu bir süre gösterebilir.
## Parça 233 — k-lig'e Beyin Ligi sekmesi (2 Ekim 2026) — web #794'ün port yarısı

- **İstek (kullanıcı):** k-lig'in altında alt ligler. **Puan Ligi** =
  bugünkü k-lig (değişmedi), **Beyin Ligi** = puan yok, yalnızca OHP'ye göre
  sıralama, en az 5 oyun. Kararlar ve sunucu tarafı:
  `docs/decisions/league-system.md` → "Beyin Ligi". Web + sunucu #794 ile
  2 Ekim'de yayına girdi; bu parça sürüm trenine binen port yarısı.
- **Web kaynağı:** `src/components/Leaderboard.tsx` (`KLIG_TABS`,
  `PUAN_LIGI_INTRO`), `src/components/BeyinLigiList.tsx`,
  `src/utils/beyinLigi.ts`.
- **Port:** `util/beyin_ligi.dart` (eşik + metinler + sekme listesi),
  `ui/score/beyin_ligi_list.dart` (liste + "N oyun daha" kartı),
  `leaderboard_modal.dart` (sekmeler; Beyin Ligi ilk seçimde kurulur ve
  `Offstage` ile yaşar, Puan Ligi `if` ile söküler — verisi State'te
  durduğundan yeniden istek atmaz), `data/stats_api.dart` (`BeyinLigiRow`,
  `MyBeyinLigiRank`, gateway'e iki uç). `StatsGateway`e iki soyut metot
  eklendiğinden altı sahte gateway'e (5 test + `store_frames`) boş gövde
  eklendi.
- **Bulunan hata (test yakaladı):** sekme değişiminde `_syncOhpHint()`
  çağrılıyordu; Puan Ligi'nin `OverlayPortal`ı söküldüğünden kapalı bir
  balonda `hide()` → `'_zOrderIndex != null'` doğrulaması. Artık yalnızca
  `isShowing` iken kapatılıyor.
- **Bilinçli farklar:** "N oyun daha" kartının çerçevesi webde kesikli,
  portta düz (Flutter'da kesikli çerçeve ek çizim ister; anlamı taşımıyor).
- **Kapılar:** `test/beyin_ligi_test.dart` — web metinleri/sekme
  etiketleri/eşik PARİTESİ (web kaynağını okur → web CI'ın `parite` işi
  de koşar; yollar `src/**` altında, `paths` listesinde zaten var) +
  davranış (Puan Ligi ile açılış, Beyin Ligi listesi, mühür yok, eşik
  kartı, gidip gelince tek istek). `npm run verify-beyin-ligi` artık
  Dart sabitini de kilitliyor. Tam takım 1045/1045, `dart analyze` temiz.
- **Doğrulama sınırı:** gerçek uçlar (`beyin_ligi_siralama`,
  `my_beyin_ligi_rank`) yalnızca cihazda — `mobile/docs/testing-klig.md`
  → "13.x Beyin Ligi sekmesi".
- **Ek — "SENİN SIRAN" satırı pencerenin altında kesiliyordu (2 Ekim 2026,
  kullanıcı arkadaşının Android telefonundan ekran görüntüsü; mağazadaki
  1.1.2'de de var).** 31. sıradaki kullanıcı satırının yalnızca üst
  yarısını görüyordu. **Web nasıl yapıyor:** liste `max-h-[50vh]`, kısayol
  listenin ALTINDA ve kullanıcının satırı listeye YÜKLENENE kadar duruyor.
  Port bunu aynen taşıyordu. Fark yapısaldı: Flutter iç içe kaydırmayı
  zincirlemez (bkz. `CLAUDE.md` → "`KModal`'ın gövdesi ZATEN
  kaydırılabilir"). Liste ekranın SABİT %50'sini aldığından, pencere %85'e
  dayanınca satır kaydırılan gövdenin dışına itiliyordu. Parmak listenin
  üzerindeyken oraya ulaşmanın yolu da yoktu. **Düzeltme:** `KModal.fillBody`
  (gövde kaydırılmaz, `child` kalan yüksekliği sınır olarak alır). Pencere
  `Flexible(Stack(passthrough))` kullanıyor: Offstage'deki Beyin Ligi gizliyken
  sıfır boy bildirdiğinden pencere görünen sekmenin boyunu alıyor. İki
  listede de `Flexible(ConstrainedBox(50%))` var: kısa listede pencere
  büyümüyor, uzun listede kalan alana iniyor. **Kapı:**
  `test/leaderboard_layout_test.dart`, iki sekme × üç bileşim
  (390×844 · 360×740 · 360×640 @1,3) + "satır yüklenince kısayol kalkar".
  Duyarlılık kanıtlandı: düzeltme geri alınınca 360×640 @1,3'te iki sekme de
  DÜŞÜYOR.
## Parça 235 — Oyun geçmişi: beraberlikte "ben" satırı yanlıştı (11 Ekim 2026) — web ikizi #828

Kullanıcı (web) kendi geçmişinde 218-218 bir Canlı oyunda iki satırda da kendi adını gördü; hamle geçmişi rakibin puanına bağlıydı. Kayıt sunucuda doğruydu, hata `findMeIndex`te: "ben"i `rank - 1` ile buluyordu, beraberlikte iki oyuncunun da rank'ı 1 ve satırlar koltuk sırasıyla yazıldığından herkes için 0. satır çıkıyordu. Port AYNI hatayı taşıyordu (`_findMeIndex`) ve ek olarak "Tekrar Oyna" (`_handleRematch`) davet listesini `meIndex` dışındakilerden kurduğu için beraberlikte rakip yerine kendini alırdı.

**Düzeltme:** aynı puanda birden çok insan satırı varsa güncel takma adla (`trLower`) eşleşen satır seçilir (web ile aynı); tek eşleşme yoksa eski davranış. **Test:** `game_history_find_me_test.dart` (4 senaryo: 2 kişi beraberlik iki taraf, ad değişmiş, beraberlik yok, 4 kişide ilk ikisi berabere). **Sınır:** takma ad oyundan sonra değiştiyse beraberlikte eski davranışa düşer (kayıtta koltuk indeksi yok). ⚠ Numara: 228-232 açık taslak PR'larda; kesimde çakışırsa yeniden numaralandır.
## Parça 234 — Oyun sonu modalı yeni oyunda "BERABERE" diye açılıyordu (11 Ekim 2026)

Kullanıcı (Asnmzr, Android, girişli): TEKRAR OYNA ile yeni oyun açtı, ilk eli uygun olmadığı için Değiştir'e bastı, **YZ oynamadan** 0-0 "BERABERE" modalı çıktı; kapatınca oyun devam etti. İki gün boyunca motor yolunda (TS/Dart 300'er oyun, widget testi) yeniden üretilemedi; ekran görüntüsü ipucuydu: "Toplam hamle 0", KALAN -20/-19 (= yeni oyunun dolu rafları), takas modu açık.

**Kök neden:** `game_screen.dart` oyun bitince modalı post-frame callback'te açıyor ve önce `_ilkKutlama`yı bekliyor — girişli kullanıcıda bu bir AĞ isteği (`stats.playerStats`). Beklerken kullanıcı tahtadaki TEKRAR OYNA'ya basabiliyor (modal henüz açılmadığı için tahta tıklanabilir). İstek dönünce modal CANLI `state` getter'ıyla açılıyordu → YENİ oyunun (0-0, dolu raflar) durumu "bitmiş oyun" gibi gösteriliyordu. Yavaş ağ + hızlı rövanş.

**Düzeltme:** biten durum callback'in başında `final ended = state` ile DONDURULUR; `await` sonrası canlı `state.isGameOver` false ise (yeni oyun başlamış) modal hiç açılmaz; açılırsa `ended` ile açılır (hamle geçmişi ve YZ rozeti dahil). **Test:** `game_over_stale_modal_test.dart` — yavaş `StatsGateway` ile oyunu bitir → TEKRAR OYNA → ağ cevabı gelir → modal ÇIKMAMALI. Düzeltmesiz kodda test DÜŞÜYOR (doğrulandı), düzeltmeyle geçiyor; `game_screen_test` (46) yeşil.

**Kapsam notu:** `online_game_screen.dart` aynı kalıbı taşıyor (`await _ilkKutlama()` sonrası canlı `state`) ama orada rövanş yeni bir ekranla açıldığı ve oyun bittikten sonra durum geri dönmediği için aynı yarış oluşmuyor; dokunulmadı. Web etkilenmez (modal durum-güdümlü, async bekleme yok).
## Parça 238 — Rastgele şerit KARE kart + rastgele kökenli aktif oyun işareti (4 Ekim 2026) — #805

> Numara 232'nin devamı (taslak PR'lar birleşirken çakışırsa yeniden numaralanır).

- **Ne:** web kullanıcı kararlarının (c306e7e, ee1631c, ba2af3b, da7001a, def0f12) port ikizi: şerit kartları KARE
  (en `clamp((şerit−24)/3.25, 84, 112)` → 3 tam + 4.'nün ~1/4'ü), kart gölgesi (`kRaisedShadows`), "Rastgele oyun aç"
  başlık stilinde (`RASTGELE OYUN AÇ`), durum mesajları ortalı; "Devam Edenler"de rastgele ilandan doğan AKTİF oyun
  kartı açık mavi `#EEF4FF` + 3 px accent çizgi + alt satırda "RASTGELE" etiketi (solda) / kalan süre (sağda).
- **Dosyalar:** `ui/live/random_games_strip.dart` · `ui/live/live_games_tab.dart` (`_GameRow`, `_RandomOriginTag`,
  `kRandomOriginBg`) · `ui/devam_eden_govde.dart` (`etiket` parametresi) · `util/random_games.dart`
  (`isRandomOriginGame`) · testler `random_games_test.dart` + `random_games_ui_test.dart` · `support/fake_online_gateway.dart`
  (`slotHuman(via:)`).
- **Bulunan tuzaklar:** (1) Flutter yatay `ListView` sonlu yükseklik ister, web `aspect-square` içerikle uzar → yükseklik
  `max(en, 108 × ölçek)`; (2) etiketin satır yüksekliği 13/8 verilince kart 4 px uzadı (kalan-süre yazısından uzun) →
  1,0; test "kart yüksekliği ARTMAZ"ı kilitler; (3) `ShapeDecorationWithCssShadows` tek tip kenarlık → sol çizgi `Stack`;
  (4) gölge liste kırpmasına girer → 8 px dikey dolgu; (5) `#EEF4FF` Tailwind arbitrary değer, `tokens.dart`a eklenmedi.
- **Doğrulama sınırı:** widget testleri (320/375/390/420 px + yazı ölçeği 2,0); gerçek cihazda görünüm ÖLÇÜLMEDİ.

## Parça 237 — Rastgele Oyuncu (açık ilan) port ikizi (4 Ekim 2026) — web yarısı #804

> Numara: taslak PR'lardaki 228-231'den SONRA (ROADMAP "1.1.3 treni");
> birleşirken çakışırsa yeniden numaralanır.

- **Ne:** web `random-opponent.md` §12'nin Flutter ikizi — kurulum formunda "?"
  avatarlı **Rastgele Oyuncu** satırı + esnek kadro, Devam Edenler'in üstünde
  yatay **ilan şeridi** (Kabul, 40 sn yoklama), benim ilanım için **"Bekliyor
  n/N"** satırı (İlanı iptal et / Ayrıl), dört kova kuralı, açık koltuk her
  yerde "?" (ASLA "Yapay Zeka"), Gizlilik/Koşullar'a ilan görünürlüğü.
- **Dosyalar:** `data/online_games_api.dart` (`OnlineSlot` açık koltuk + `isHuman`,
  ilan modelleri, altı RPC, `_retrying`/`_reportListError` ortaklaştırma) ·
  `util/random_games.dart` (saf kurallar) · `ui/live/random_games_strip.dart` ·
  `ui/open_seat_avatar.dart` · `live_games_tab.dart` · `live_game_create_form.dart`
  (`_filledSeat` arkadaş + "?" için ortak) · `player_avatar_row.dart` (`isOpen`) ·
  `auth/legal_modals.dart` + web `LegalContent.tsx` (yalnız TARİH).
- **Bulunan tuzak:** `OnlineSlot.fromJson` `ai` DIŞINDAKİ her türü insan sayıyordu;
  açık koltuk `userId == null` bir "insan" olurdu. `isAi`yi "insan değil" diye
  okuyan 9 yer vardı → `isHuman` getter'ı (açık koltuk ne YZ ne insan). Derleyici
  görmez; kilit `random_games_test.dart` + `random_games_ui_test.dart`.
- **Bilinçli:** rozet zinciri (`pendingCounts`/`decideInitialMainView`/ikon rozeti)
  DOKUNULMADI — ilan haberdir (testle kilitli: sayaç yolu `list_my_random_games`'i
  ÇAĞIRMAZ). Realtime YOK (RLS). Rütbe mührü (§9.2) web'de de yok → portta da yok.
- **Doğrulama sınırı:** gerçek Supabase'e karşı hiçbir akış denenmedi (sahte uç +
  widget testi); cihaz listesi `testing-arkadaslar-canli.md` → "Rastgele Oyuncu".

## Parça 227 — Yatay iPad'de alt düğmeler taşıyordu: oyun başlığı WEB GEOMETRİSİNE indi (1 Ekim 2026)

- **Bildirim (1.1.2 cihaz turu, Canlı oyun, sıra kendisinde):** *"ipad'de
  yatay modda alttaki butonlar çok az ekran dışına taşıyor. Scroll
  edilebiliyor."* (~10 pt). İlk düzeltme tahtayı 16 px küçültmekti (YAMA,
  web'e bakılmadan yapıldı); kullanıcı web'in ekran görüntüsünü gönderdi:
  *"Web'e baktın mı? Orada düzgün"*.
- **Web ÖLÇÜLDÜ (Playwright, 1180×820):** başlık 57, logo 10,5–46,5,
  "← Geri" 49,5–60,5 (logonun altına TAŞAN, yer kaplamayan `absolute`
  etiket), kart 63'te, 488 geniş, PAS GEÇ'in altı 795. Port: kart 88'de —
  tahtanın altındaki kısım iki tarafta aynı (194 ↔ 193), fark YALNIZ
  başlıktaydı: 48'lik `TapTarget`ler satırı 48'e çekiyor + "← Geri" ayrı
  bir 24'lük satır.
- **Düzeltme (yapısal):** `GameHeader` web'in geometrisiyle yeniden kuruldu
  — `px-3 py-2.5` + öğelerin doğal boyu, "← Geri" logo öğesinin İÇİNDE
  taşan etiket (`kBackGap` = web `BACK_GAP` 3). Dokunma alanı 48'lik
  kutulardan değil SATIRDAN: `IntrinsicHeight` + `stretch` her öğeyi
  başlığın tam boyuna (~56) geriyor; YENİ `TapTargetScope` (tap_target.dart)
  başlık içindeki `TapTarget`lerin 48'lik asgari YÜKSEKLİĞİNİ kaldırıyor.
  Sonuç 1180×820: logo 10–46, Geri 49–60, kart 62/488, PAS GEÇ 791 — web'le
  aynı tahta, alt şeritte 29 px pay. 16 px'lik tahta küçültmesi GERİ
  alındı (`board_fit.dart` sabitleri yine web'den birebir).
- **Bilinçli bedel:** 24 Ağustos'un "Geri yazısının biraz ALTINA basınca
  çalışmıyor" şikayetinin alanı artık yok — etiketin altında web'deki gibi
  doğrudan tahta başlıyor (~2,5 px). Logo+etiket öğesi başlığın tam boyunda
  dokunulabilir. Cihazda yeniden denenmeli (TESTING).
- **Kapılar:** `board_fit_test` alt şeridin altında ≥16 px boşluk istiyor;
  `online_game_screen_test`teki "sıra rakipte 9 px taşma kabul" kalktı;
  `layout_parity_test` artık `BACK_GAP`ı web'le karşılaştırıyor;
  `game_header_test` etiketi logonun 3 px altında bekliyor.

## Parça 226 — Eğitim balonu SIRASI: menü · anlam · zoom · hamleler · torba · mesaj (1 Ekim 2026) — web + port aynı PR

- **Kullanıcı isteği (1.1.2 cihaz turu):** dört yeni balon (avatar menüsü,
  Hamleler, Torba, Mesajlaşma) + mevcut anlam/zoom balonları TEK sırada,
  birer kez, 2. turdan sonra başlayıp 4'er tur arayla; misafirde menü
  atlanır, mesaj en sonda (yalnız Canlı oyunda çizilebilir). Kurallar ve
  sözler: `docs/decisions/onboarding.md` → "1 Ekim 2026 — tek balon SIRAYA
  dönüştü".
- **Port:** `util/onboarding.dart` (enum 6 id, sıra, üç tur eşiği, metinler,
  yeni `pickOnboardingHint`), `FlagsStore` (zoom sayacı sıraya bağlandı,
  `shouldShowZoomHint` SİLİNDİ), YENİ `ui/game/onboarding_hints.dart`
  (`OnboardingHintScheduler`, iki ekranın ortak sayacı) ve
  `ui/game/hint_bubble.dart` (`HintAnchor`: `OverlayPortal` +
  `CompositedTransformFollower`, `IgnorePointer`). `GameHeader.menuHint`,
  `BoardWidget.stripHint`, iki ekranda TORBA düğmesi sarıldı. Zoom balonu
  artık AÇILIŞTA çıkmıyor (`_zoomHintKarariVer` → `_zoomHintGoster`).
- **Bulunan tuzak:** `OverlayPortalController.show()` build sırasında
  çağrılınca assert veriyor (`didUpdateWidget`). Portal ilk kareden sonra bir
  kez açılıyor; balonun görünürlüğü builder'da `show`a bakıyor.
- **Canlı:** sayaç ilk senkronla KURULUYOR (geçmişin tamamı "az önce
  oynanmış" sayılmaz); `anlam` çizilmez, `mesaj` yalnız burada.

**Doğrulama:** `tutorial_script_test` (web `verify-tutorial-script` §10'un
15 vakası birebir), `tutorial_parity_test` (sıra · 3 eşik · metinler web
kaynağından), `zoom_hint_test` 11/11 (2. turdan sonra zoom, gösterildiyse
hamleler, denediyse yok, torba balonu TORBA'nın üstünde + 4 sn'de kapanıyor,
girişliye ilk menü). Web: `verify-tutorial-script` + Playwright "tahta zoom"
18/18 (gerçek paslarla). **Sınır:** Canlı ekrandaki mesaj/torba balonu
yalnızca birim düzeyinde (scheduler) sınandı, ekran testi yok — cihazda
bakılmalı (TESTING §13.6 / mobil §1.9.1).

## Parça 225 — 1.1.2 cihaz turu bulguları: "Tanıtım" linki · "Kişi" etiketi · k-lig başlığı (1 Ekim 2026)

Kullanıcı 1.1.2 (826) TestFlight turunda üç bulgu bildirdi:

1. **Setup'ın "Tanıtım" linki kalktı** — *"Tek sayfa tanıtım çıktı.
   Setup'daki tanıtım linkine gerek yok."* Misafir logo altı satırında
   yalnız "Nasıl oynanır?" kaldı (web de yalnız onu taşıyor). `_openIntro`
   silindi; `IntroScreen`e dönüş yolu YOK.
2. **Skor kartı "2 OYUNCULU / 4 OYUNCULU" → "2 KİŞİ / 4 KİŞİ"** — web
   27 Eylül'den beri "Kişi" diyordu (`ScoreStatsSection.tsx` `SCORE_TABS`),
   port ayrışmıştı. Aynı turda iki boş liste metni ("… kişilik oyun
   kaydın/kaydı yok") ve Tüm Oyunlar başlığı ("Tüm Oyunlar · N Kişi",
   web `GameHistoryModal`) eşlendi. **Kök sebep kapısızlık:** yeni
   `score_labels_parity_test.dart` etiketleri web kaynağından okuyor.
3. **k-lig başlığı "SIRAOYUNCU"** — "SIRA" 28'lik kutuyu ~26 px
   dolduruyordu, "OYUNCU" hemen ardından başlıyordu. Web'deki `gap-1`
   (4px) eklendi. Kullanıcının *"1000'li rakamlar"* sorusu ölçüldü:
   375 pt'de 4 haneli puan ölçek 1,0 VE 1,3'te tam boy sığıyor; 5 hane ve
   OHP tavanda %10 kadar küçülüyor (hücreler bilerek en fazla ×1,15
   büyüyor — `scaledWidth`). `score_card_test` iki ölçekte kilitliyor.

Kapanan bir "bulgu" daha: yazılar web'den büyük görünüyordu — sebebi iPad
Safari'nin masaüstü kipi (web küçültülerek çiziliyor); "Mobil Web Sitesi
İste" ile aynı göründü, uygulamada değişiklik YOK.

**Doğrulama:** `flutter analyze` temiz (bilinen tek info), `flutter test`
tam takım yeşil. **Sınır:** cihazda bakılmadı (sonraki TestFlight).

## Parça 224 — `IntroScreen` TEK EKRAN: web'in yeni ilk ekranı (1 Ekim 2026, ROADMAP #41 karar 14)

- **Kullanıcı kararı** (seçenekli soru, 1 Eki): *"Web'in yeni ilk ekranı
  gibi tek ekran"*. 19 Ağustos'tan beri duran beş slayt (kahraman + 2
  kişilik tahta, rakamlar + 4 kişilik tahta, nasıl oynanır, neler var,
  k-lig) kalktı; oyunu öğretmek 60 sn'lik `TutorialGame`in işi.
- **Web kaynağı:** `Landing.tsx` ilk ekran bloğu (27 Eyl, karar 1) +
  `BolgeKesiti.tsx` + `ilkEkranKesiti.ts`. Yeni `ui/intro/bolge_kesiti.dart`
  web kesitinin birebir portu: 7×5, `kRaisedShadows`, iki bölge dış hattı
  `buildRoundedOutlinePath` (yarıçap 0.16, kalınlık 2.5), yeşil hamle
  çerçevesi + "+7" rozeti (puan `tileData`dan HESAPLANIR — `kesitHamlePuani`),
  koyu vergi etiketi.
- **Bilinçli farklar:** mağaza rozeti YOK; web'in "Nasıl oynanır ↓"ı sayfa
  altına kaydırıyor, burada alt bölüm olmadığından "NASIL OYNANIR?" kural
  penceresini (`showHelpModal`) açıyor. GA4 `intro_slide_viewed` korundu
  (`index: 0`) — huni kesintisiz.
- **Düzen:** `LayoutBuilder` → `SingleChildScrollView` → `minHeight =
  min(ekran, 760)` (web `min-h-[min(calc(100dvh-72px),760px)]`) → üst grup
  ile CTA grubu `spaceBetween` (web'in `flex-1` boşluğu). ⚠ `Spacer` +
  `SliverFillRemaining(hasScrollBody:false)` ya da `IntrinsicHeight`
  DENENDİ ve FIRLATTI: kesit kendi içinde `LayoutBuilder` kullanıyor, o da
  içsel boyut sorgusunu desteklemiyor.
- `demo_board_data.dart` + `ozellik_ikonlari.dart` artık tanıtımda
  kullanılmıyor; üreticileri ve parite testleri ayakta (silinmesi ayrı
  karar).

**Doğrulama:** `intro_screen_test` 11/11 — tek ekran içeriği, 390×844 /
375×812 / 412×915'te güvenli alan paylarıyla kaydırmasız sığma (düğme 54 pt,
güvenli alanın içinde), 320×568'de kayma, NASIL OYNANIR → Dialog, metinlerin
`Landing.tsx`/`BolgeKesiti.tsx`te birebir bulunması, kesit verisinin
`ilkEkranKesiti.ts`le eşitliği, +7. Ekran görüntüsü 390×844 + 375×667'de
gözle kontrol edildi; flutter test 1.032 yeşil (silinen slayt testleri düştü). **Sınır:** gerçek cihazda bakılmadı (TESTING §0.4).

## Parça 223 — Tanıtım: açılış penceresi YOK + yeni kapanış penceresi (1 Ekim 2026, ROADMAP #41 karar 5 + 6) — web + port aynı PR

- **Açılış penceresi kalktı** ("Kelimeki Tanıtım Turu / Devam", 7 Eylül
  2026 — Parça 195): 1. sahne doğrudan açılır. `tutorialIntro*` sabitleri ve
  web `TUTORIAL_INTRO_*` silindi; parite testi ikisinin de YOKLUĞUNU
  kilitliyor.
- **Kapanış penceresi tasarım tuvaline göre** (`_BitisKarti`, web
  `TutorialGame.tsx` `mode === 'bitti'` bloğu): beyaz kart, yeşil onay
  mührü + "TANITIM TAMAM · 4/4", "Hazırsın!" 28 pt, strateji cümlesi, SEN /
  RAKİP skor kutuları (`playerColors[0/1]`, sende 2 px çerçeve), gri şeritte
  "SIRADAKİ: YAPAY ZEKA · {zorluk} · {n} KİŞİ" ve turuncu 54 px düğme.
- **SIRADAKİ satırı** Setup'ın seçiminden: `TutorialGame.next` (web
  `next` prop'u) — `_startNewGame` zorluğu OYUNU BAŞLAT anında sabitliyor
  (Parça #737'nin kuralı), aynı değer buraya da gidiyor. Tekrar turunda
  (`source: replay`) satır yok, düğme "KAPAT".
- Metinler `tutorialScript.ts`te tek kaynak (`TUTORIAL_FINISH_LABEL/_ME/
  _OPPONENT`, `tutorialNextLine`); port `trUpper` ile.

**Doğrulama:** web `npm run lint` + `verify-tutorial-script` + Playwright
tanıtım testleri (5/5; bitiş penceresinin yeni metinleri dahil); port
`tutorial_parity_test` (açılışın yokluğu + kapanış etiketleri + şablon),
`tutorial_game_test` (kart içeriği 80/48 + SIRADAKİ + ekran görüntüsü
`build/screenshots/tutorial_finish.png`), `setup_screen_test` (Setup →
tanıtım: pencere yok, `next` = Kolay/2). Playwright 95/95, flutter test 1.035 yeşil.

## Parça 222 — Arkadaşlar penceresi TEK EKRAN + OYNA: port yarısı (1 Ekim 2026, ROADMAP #41 karar 22-24)

`ui/friends/friends_modal.dart` web #665'e göre yeniden yazıldı (dosya adı ve
`showFriendsModal` imzası çağıranlar için korundu; `FriendsTab` yalnızca
`search` → arama kutusuna odak anlamında yaşıyor):

- **Sekme yok, tek sütun:** turuncu "+ ARKADAŞINI DAVET ET" (doğrudan
  paylaşım) → "İSTEKLER · N" kartları (REDDET / KABUL ET) → "GÖNDERDİĞİN
  İSTEKLER · N" (GERİ AL; RPC `list_outgoing_friend_requests` —
  `FriendsRepo.outgoingRequests`, YENİ) → "ARKADAŞLARIN · N" / "TÜM
  OYUNCULAR" + dönüşümlü bağlantı → arama → liste.
- **Onaylar kalktı:** ekle/kabul/reddet/iptal tek dokunuş, sonuç diyaloğu
  da yok; yalnızca "Arkadaşlıktan çıkar" onay sorar.
- **Satır:** avatar 40, ad 15 + rütbe 16 + 🚫/🚩, alt satır "3 haftadır"
  (`util/friend_since.dart`, YENİ — `list_friends.since`, `FriendRow.since`
  YENİ), `KPill` (OYNA · EKLE · İSTEK GİTTİ · KABUL ET · GERİ AL), ⋯.
- **⋯ menüsü** alttan: skor kartı · 2/4 kişilik oyun kur · sessize alma /
  şikayet ayarları (YALNIZ durum varsa — eski satır ikonunun yerini aldı) ·
  arkadaşlıktan çıkar.
- **OYNA (karar 23):** `util/live_game_request.dart` (YENİ). Pencere kapanır;
  `SetupScreen` `seq` değişimine bakıp üstteki ekranları kapatır (oyun
  kayıtlı) ve "Arkadaşınla"ya geçer; `LiveGamesTab` isteği TÜKETİR ve formu
  o arkadaş seçili, istenen kişi sayısıyla açar (Parça 221'in
  `initialFriendId`/`initialPlayerCount`ı).
- **Bilinçli fark:** web "Tüm oyuncular"ı `max-h-[55vh]` iç kaydırmada
  tutuyor; portta tek kaydırılabilir (KModal gövdesi) kuralı korundu,
  sayfalama gövdeden besleniyor.

⚠ Bu parçada `dart format lib test` bir kez TÜM pakete koşuldu ve 125
ilgisiz dosyayı yeniden biçimlendirdi (paket format-temiz değil). Commit'ten
ÖNCE geri alındı; ders: formatı yalnızca DOKUNDUĞUN dosyalara koş.

**Doğrulama:** `friends_test` "FriendsModal" grubu yeniden yazıldı (16 test:
istek kartı konumu + onaysız kabul/ret, gönderilenler + GERİ AL, sayı +
"3 haftadır" + OYNA → kuyruk, ⋯ menüsü (4 kişilik + onaylı çıkar), boş hâl,
Tüm oyuncular EKLE/KABUL ET, arama sayısı/boş metni, skor kartı, rütbe,
paylaşım + ekran görüntüsü, moderasyon ×3, tek kaydırılabilir, web metin
paritesi) + `friendSinceLabel` eşikleri; `live_games_test` "OYNA isteği"
(takılıyken ve takılmadan önce); `setup_screen_test` "OYNA isteği: üstteki
ekran kapanır". Tam takım **1.035 yeşil**.

## Parça 221 — Canlı oyun formu: port yarısı (1 Ekim 2026, ROADMAP #41 karar 11, 12, 15-21)

`ui/live/live_game_create_form.dart` web #663-#666'ya göre yeniden yazıldı:

- **Koltuk kartları (12, 15, 18):** seçilen rakip oyunda oturacağı köşenin
  renginde (`playerColors[i + 1]`, tint zemin + base çerçeve), oyuncu
  numarası filigranı (`i + 2`, mono kalın, %20). 2 kişide tek yatay kart, 4
  kişide üç dikey kart; 2 arkadaşla 3. koltuk "Yapay Zeka" (🤖). Boş koltuğa
  dokunmak listeye kaydırır (`Scrollable.ensureVisible`), odak VERMEZ. ✕
  gömülü fontlarda olmadığından `Icons.close`.
- **DAVET GÖNDER / VAZGEÇ (16)** koltukların hemen altında, 3:2 (web
  `flex-[1.5]`/`flex-1`), turuncu 52; altında "Arkadaşın(ların) kabul edince
  oyun başlar · her hamle için 48 saat". Eski 4 kişilik açıklama notu kalktı.
- **"+ ARKADAŞINI DAVET ET" (11, 17)** arama kutusunun altında, kesikli
  çerçeve; Arkadaşlar penceresini AÇMAZ, doğrudan paylaşım sayfası (ankraj
  düğmenin kendi kutusu, `shareOriginFrom`). Eski "Arkadaş Ekle" satırı ve
  arkadaşsız hâldeki "ARKADAŞ EKLE / DAVET ET" → "ARKADAŞINI DAVET ET" +
  "Tüm oyunculara göz at →".
- **Kaydırma çubuğu (19):** liste 280 px içinde, `Scrollbar(thumbVisibility:
  true)`.
- **"Tüm oyuncular →" / "← Arkadaşlar" (20):** `ui/friends/player_directory.dart`
  (YENİ, web `usePlayerDirectory`: 350 ms gecikmeli sunucu araması, 20'lik
  sayfalar, her sayfada TÜM liste `trCompare`). Arkadaş satırı kutucukla
  seçilir; ötekine `KPill` (YENİ `ui/friends/k_pill.dart`, web `Pill`):
  EKLE → İSTEK GİTTİ (dokununca geri alır), KABUL ET → arkadaş satırına döner
  ve seçilebilir. Arkadaş olmayana dokunmak skor kartını açar; kart kapanınca
  ilişki yeniden okunur. Açılış her zaman arkadaşlar.
- **"Sık oynadıkların / Hızlı seç" (21):** RPC `my_frequent_opponents`
  (`FriendsGateway.frequentOpponents`, YENİ). En fazla 5 avatar, kaydırmasız;
  eksikler form başına sabit tohumla rastgele arkadaşlarla dolar (başlık
  "HIZLI SEÇ"); halka koltuk renginde. Arkadaş <2, arama ve "Tüm oyuncular"da
  YOK.
- **"Davetin gönderildi"** onay ekranı + "OYUNLARIMA GİT".
- `initialFriendId` / `initialPlayerCount` parametreleri (karar 23 —
  Arkadaşlar penceresinin OYNA'sı Port 4'te bağlanacak).

**Doğrulama:** `live_games_test` → "LiveGameCreateForm" grubu 4 → 10 test
(koltuk kartları + filigran + ✕ + Yapay Zeka koltuğu; Hızlı seç sırası/
seçimi/aramada gizlenmesi; "SIK OYNADIKLARIN" ve arkadaş <2; doğrudan
paylaşım; Tüm oyuncular EKLE/KABUL ET; metinlerin + hap etiketlerinin web
kaynağıyla birebir eşliği). Sahte `FakeFriendsGateway` "Tüm oyuncular",
arama ve davet linki verebiliyor. Tam takım **1.031 yeşil**.

## Parça 220 — Arkadaşınla ekranları: port yarısı (1 Ekim 2026, ROADMAP #41 karar 9 + 10)

Web #664'ün (27 Eylül) `LiveGamesTab` yarısı:

- **Girişsiz alt pencere** (`ui/live/guest_live_sheet.dart`, YENİ — web
  `GuestLiveSheet`): misafir "ARKADAŞINLA"yı seçince alttan *"Arkadaşınla
  oynamak için giriş yap"* + gövde metni + ÜYE OL · GİRİŞ YAP + "YAPAY
  ZEKAYLA DEVAM ET". Kapatmak (zemin, aşağı sürükleme, geri) "Yapay Zekayla
  devam et" ile AYNI: `LiveGamesTab.onSwitchToAi` → Setup "Kime karşı"yı
  Yapay Zeka'ya çevirir. Giriş penceresinden vazgeçilirse alt pencere geri
  gelir (web `guestSheetOpen && !showAuthModal`) — `showGuestLiveSheet`
  bir döngü. ÜYE OL giriş penceresini KAYIT modunda açar
  (`showLoginModal(startInSignup:)` yeni parametre). Sekme ömründe bir kez
  (web `useState(true)`). Auth yapılandırılmamışsa (offline derleme)
  pencere YOK, eski düz metin kalır.
- **"+ YENİ CANLI OYUN AÇ" → "YENİ OYUN BAŞLAT"** (karar 10, web #682),
  listenin üstünde; Yapay Zeka tarafıyla aynı düğme (52/16/1).

⚠ İlk sürümde pencere `isScrollControlled` + tam ekran `Align` ile
çiziliyordu: panelin üstündeki saydam alan sayfanın kendisiydi, zemine
dokunuş KAPATMIYORDU. Test yakaladı; panel artık içeriği kadar
(`constraints: maxWidth 460`).

**Doğrulama:** `setup_screen_test` → "girişsiz Arkadaşınla penceresi" (5
test: AI'ya dönüş ×2, giriş/vazgeç döngüsü, kayıt modu, metinlerin web
kaynağıyla birebir eşliği), `live_games_test` → "YENİ OYUN BAŞLAT"
(52, sekmelerin üstünde, formu açar). Tam takım **1.025 yeşil**.

## Parça 219 — Tek standart Setup ekranı: port yarısı (1 Ekim 2026, ROADMAP #41 karar 2 + 13)

Web #663/#664/#682'nin (27 Eylül) Setup yarısı `ui/setup/setup_screen.dart`a:

- "OYUN TİPİ" → **"KİME KARŞI"**, "YAPAY ZEKA İLE" → **"YAPAY ZEKA"**,
  "N OYUNCULU" → **"N KİŞİ"** (yalnızca Setup; canlı oyun formu Port 3'te).
- **"OYUNCULAR" koltuk listesi KALKTI** (`_PlayerRow` sınıfı ve onu besleyen
  `RankScores` silindi) → web'le BİREBİR tek satır: *"Sen ve 1 yapay zeka. 4
  kişide 3 yapay zekaya karşı oynarsın."* / *"Sen ve 3 yapay zeka; herkes
  kendi köşesinden başlar."*
- **OYUNU BAŞLAT akışa döndü**, zorluğun hemen altında; turuncu, 52 yüksek,
  16 punto (web `btn-raised-orange min-h-[52px] text-base tracking-[1px]`).
  Üyelik kutusu ondan SONRA (`gap-5` = 20, testli). 10 Eylül'den beri
  ekranın altına yapışık bir çubuktaydı (`_baslatCubugu`, `Key('baslat-cubugu')`)
  — sebebi koltuk listesinin 375 pt'de formu uzatmasıydı; liste gidince
  sebep de gitti. **Ölçüldü:** akıştaki düğme 375×812 @1,0 · 375×812 @1,3 ·
  393×852 @1,3'te (güvenli alan payı 59/34 ile) ilk karede görünüyor — eski
  kapı testi değiştirilmeden geçti.
- Web'in `disabled={!wordsReady || accountPending}` yarısı da geldi: port
  yalnızca sözlüğe bakıyordu.
- Girişli YZ listesindeki "+ YENİ YAPAY ZEKA OYUNU AÇ" → **"YENİ OYUN
  BAŞLAT"**, web `PRIMARY_ACTION_BTN` ölçüsünde (52/16/1). Liste zaten
  formun üstündeydi (karar 13 portta önceden sağlanmıştı).

**Bilinçli fark:** misafir link satırındaki "Tanıtım" duruyor (web'de yok —
web'de karşılama ayrı bir sayfa); karar 14 (`IntroScreen`) ile birlikte ele
alınacak.

**Doğrulama:** `flutter analyze lib test` temiz; **1.019 test yeşil**. Testler
güncellendi: `setup_screen_test` (kadro özeti, sıra SAYI → ZORLUK → BAŞLAT →
üyelik, kutu–düğme arası 20), `auth_test` (profil beklenirken düğme kapalı), `setup_cloud_test` (52/20/8/20, form koltuk
göstermiyor) + etiket değişen beş test dosyası.

## Parça 216 — Canlı sohbetin okundu damgası SUNUCUDA: port yarısı (26 Eylül 2026, ROADMAP #34)

- **Neden:** kullanıcı bildirdi (23 Eylül): *"Android app'i açıp Danyal ile
  devam eden oyuna girince mesajlaşma üstünde numara yoktu ama tıkladığımda
  yeni yazdığı 2 mesaj olduğunu gördüm."* Web yarısı + sunucu (#610,
  `online_game_chat_reads` + `mark_online_game_chat_read`) o gün girdi;
  uygulama dondurma yüzünden hâlâ yalnızca cihazdaki `chat_read_store`'u
  kullanıyordu.
- **Ne:** `util/chat_read.dart` (YENİ) — web `decideChatRead`in ikizi; web'in
  `null`/`undefined` ayrımı Dart'ta `ServerChatRead?` (`null` = bilinmiyor,
  `(at: null)` = satır yok). `ChatGateway`/`ChatRepo`'ya `chatLastReadAt`
  (hata → bilinmiyor) + `markChatRead` (hata yutulur). Ekran:
  `_seedInitialUnread` → `_applyChatRead`; `_markChatReadTo` cihaza ve
  sunucuya yazıyor.
- **Porta özgü üç karar:** (1) cihaz damgası int milisaniye, sunucununki
  mikro saniye → eşitlik milisaniyeyle (yoksa her yüklemede boşuna bir
  yazma); sunucuya mesajın KENDİ `created_at`i gider. (2) Mesaj listesi
  okunamazsa (`null`) karar verilmez — eski kod boş listeyle "şimdi"
  tohumu atıyordu, sunucuya taşınsaydı geri alınamazdı; üstelik ekrandaki
  sohbeti de SİLİYORDU (`ChatRepo.messages`in "eski liste korunur"
  sözleşmesi ekranda tutulmuyordu) — artık liste korunuyor ve
  `decideChatRead` `rows: null`da hiçbir şey yazmıyor. Web ikizi ayrı PR
  (#650, web'de de aynı iki hata vardı). (3) Boş sohbet
  açılınca saatten gelen damga yalnızca cihaza.
- ⚠ **Kesimde çakışma beklenir:** #640 de `chat_api.dart`e ve bu dosyanın
  başına (Parça 215) ekleme yapıyor; yöntemler bilerek FARKLI yere
  (`myActiveReports`in altına) kondu, günlük girişi ise el ile birleşir.
- **Doğrulama:** `chat_read_test.dart` (web'in 9 vakası + 2 porta özgü),
  `online_game_chat_test.dart` 9 yeni test — eski ekranla 5'i düşüyor
  (kullanıcının vakası dahil); "tazeleme düşerse sohbet silinmez" testi
  `rows == null` dalı bozulunca düşüyor. App **921 test yeşil**, `flutter analyze`
  yeni bulgu yok. Cihaz maddesi: `mobile/docs/testing-arkadaslar-canli.md`
  → "Okundu bilgisi cihazlar arasında".

## Parça 215 — Tahtanın yükseklik bütçesi: port ikizi (ROADMAP #38)

**27 Eylül 2026 · taslak PR `[Sonraki sürüm]`, 5 Ekim kesimi.** Web yarısı
(`src/utils/boardFit.ts` · `Board.tsx` · `index.css` · `tests/board-fit.spec.ts`)
22-26 Eylül'de `main`'e girmişti; bu parça üç kalemin port ikizi.

**Önce ölçüldü** (gerçek `GameScreen`, dolu tahta; web aynı görünümlerde
Playwright'la ölçüldü):

| | web | port (önce) |
|---|---|---|
| kartın üstü (başlık) | 63 | 88 |
| kart (tahta 656 + alt şerit 48) | 704 | 704 |
| kartın altı → PAS GEÇ'in altı | 196 | 193 |
| PAS GEÇ'in altı, 1104×768 | 743 (bütçeyle) | **985** (217 px taşma) |

1. **Bütçe — `ui/game/board_fit.dart`:** `min(680, max(324, boy − 308))`,
   üç sabit web'den BİREBİR (`board_fit_test.dart` `boardFit.ts`i okuyor).
   Uygulandığı yer web'le aynı: tahta sarmalayıcısı (`Padding(12,6,12,12)`)
   üç ekranda — yerel, Canlı, tanıtım. Karşılama/intro tahtası dışarıda
   (web'de de `fitHeight={false}`). "Boy" = ekran − güvenli alan
   (`boardViewportHeight`, `SafeArea`nın DIŞINDAKİ context'le).
   ⚠ **Porta özel terim eklenmedi ve bu ölçülerek karar verildi:** portun
   başlığı 25 px uzun, ama web formülü kendi içinde ~25 px pay taşıyor
   (bütçe sarmalayıcının GENİŞLİĞİNE uygulanıyor: kart + 24; krom dikeyde
   18 dolguyla ölçülmüş). Sonuç: aynı ekranda AYNI tahta boyu, PAS GEÇ
   web'de `boy − 25`, portta `boy − 3` (765 · 817 · 797).
   ⚠ **Canlı ekranda sıra rakipteyken 9 px taşma — bilerek kabul.**
   `_TurnBanner` mesaj satırının (30) yerine ~42 px geliyor; o anda
   butonlar pasif, raf görünür. Kapatmak için tahtayı yalnızca portta
   küçültmek gerekirdi — işin "iki platform aynı tahta" şartına aykırı.
   `online_game_screen_test.dart` taşmanın 9 px'i AŞMADIĞINI kilitliyor.
2. **Taş puntosu tavanı:** `TileWidget.boardGridWidth` (yalnız
   `BoardWidget` geçirir) → harf `min(vw-clamp, ızgara × 5,08 %)`, puan
   `× 2,18 %`, X3 etiketi `× 3,33 %` — oranlar `index.css`ten kilitli.
   Izgara genişliği `BoardWidget`ın kökündeki `LayoutBuilder`dan (kart −
   2 × `kBoardPad`, web `cqw` = ızgaranın İÇ genişliği). Parça 23'ün
   "sürüklemede yeniden inşa yok" kuralı korunuyor (LayoutBuilder yalnız
   kısıt değişince kurar; build sayacı testi yeşil).
3. **`LandscapeHint` ikizi — BİLEREK YOK.** Web bloğu yükseklik + TELEFON
   şartı arıyor; portta telefon portre kilitli. Kilidin tutmadığı iPad
   (çoklu görev) ve açık katlanabilir web'de de bloklanmayan sınıf. Karar
   `main.dart`in kilit yorumunda.

**Doğrulama:** `dart analyze` temiz (tek `info` önceden vardı), **917 test
yeşil**. Kapının duyarlılığı: `boardMaxWidth` 680'e sabitlenince
`board_fit_test` 5 test düşürüyor. Telefon dikey (390×844) ve iPad portre
(1376×1032 manzara dahil) tahta boyu değişmedi (366 · 656, testli).

**Doğrulama SINIRI:** gerçek cihaz yok — Android 16'nın büyük ekranda
yönelim kilidini gerçekten yok sayıp saymadığı (hedef SDK'ya bağlı) ve
katlanma anındaki geçiş ölçülmedi → `mobile/docs/testing-ux-turlari.md` §33. Canlı ekranın
kromu sahte uçla ölçüldü; gerçek sunucuyla bant/başlık farkı çıkarsa §33'ün
iPad maddesi yakalar.

## Parça 215 — Kendi skor kartında "arkadaş ekle" simgesi

28 Eylül 2026, kullanıcı ekran görüntüsüyle bildirdi: *"bakan kişinin skor
kartında arkadaş ekle çıkmamalı. Üstelik basınca 'kendine arkadaşlık daveti
göndereyim mi' dememeli."*

**Web'de nasıl:** `PlayerScoreCard.tsx` → `showFriendButton = !!user &&
user.id !== member.id && relation !== undefined`. Web'de hata yok.

**Kök sebep (port):** `FriendsRepo.relationWith` kendi id'si (ve oturumsuz)
için `null` döner — "ilişki yok" ile aynı değer. Kart `_relationLoaded`
kurulduktan sonra `null`ı `person_add` olarak çiziyordu; dokunuş "Arkadaş
Ekle" onayını açıyordu. Web'in `user.id !== member.id` yarısı portta hiç
yoktu.

**Düzeltme:** `_loadRelation` gateway'in `currentUserId`si null ya da kartın
sahibiyse ilişkiyi hiç yüklemiyor → `_relationLoaded` false kalır, simge
çizilmez. Kimlik bilerek `auth`tan değil gateway'den: `auth` bir dönem her
çağrı yerinde geçmiyordu (bkz. `initState`teki kafa kafaya notu).

**Doğrulama:** `friends_test.dart` → *"ilişki simgesi YOK — kendi kartı /
misafir"*; düzeltme geri alınınca ikisi de DÜŞÜYOR. Tam takım 903 yeşil.
**Sınır:** cihazda bakılmadı (sonraki tren).

## Parça 216 — "Arkadaşınla" rozeti listeyle çelişiyordu (davet kabulü)

28 Eylül 2026, kullanıcı bildirdi: *"Arkadaşınla tabında 1 görünüyordu oyun
olmamasına rağmen. Yapay zeka tabına basıp geri geldim ama değişmedi.
Uygulamayı kapatıp açtım düzeldi."*

**Canlıda ölçüldü (UTC):** 20:39:24'te önceki Canlı oyun bitti, 14 sn
sonra rakip rövanş daveti yolladı, 20:44:23'te bitiş "görüldü" işaretlendi,
20:45:53'te davet KABUL edildi; yeni oyunda sıra rakipte. Doğru rozet 0,
ekranda 1 → rozette kalan şey kabul edilmiş davetti.

**Web'de nasıl:** aynı açık orada da var — `LiveGamesTab.handleRespond`
yalnızca listeyi yeniden yüklüyor, `Setup`in rozeti Realtime/öne dönüş
bekliyor, sekme değişimi rozeti tazelemiyor. Web yarısı ayrı PR (hemen).

**Kök sebep:** rozetin "bekleyen iş" yarısının tek dayanağı Realtime olayı
(+ öne dönüş, bağlantı dönüşü, `didPopNext`). Kullanıcının KENDİ eylemi
(kabul/ret) ve sekmeye dönüş listeyi yüklüyor ama rozete ulaşmıyordu. Olay
kaçınca (27 Ağustos'un aynı sınıfı) liste ile rozet çelişti.

**Düzeltme:** `LiveGamesTab.onActionCount` — liste her BAŞARILI yüklemede
`inviteBucket(games).length + myTurnCount(games, turns)` bildiriyor
(`pendingCounts()`un aynı fonksiyonları, ek istek YOK); Setup
`_liveActionCount`u buna hizalıyor. `_liveCounts` (giriş varsayılanının
girdisi) ve bitiş haberleri bilerek dokunulmadı.

**Doğrulama:** `setup_screen_test.dart` → *"LİSTEYLE hizalanır"* (kabul +
sekme dönüşü, Realtime olayı YOK); düzeltme geri alınınca kabul adımında
DÜŞÜYOR. **Sınır:** cihazda bakılmadı (5 Ekim treni).

## Parça 215 — Sohbet Kuralları onayı + Kullanım Koşulları §3/§5 (25 Eylül 2026)

Kullanıcı isteği: mesajlaşmadan önce sorumluluğun gönderende olduğunu ve
cinsel/rencide edici içeriğin yasak olduğunu söyleyen bir onay + bunun
Kullanım Koşulları'na yazılması.

- **Web ikizi AYRI PR ve önce gitti** (onay penceresi + `accept_chat_rules`
  migration'ı, canlıda). Bu PR: port penceresi (`ui/chat/chat_rules_modal.dart`
  + `util/chat_rules.dart`), `ChatModal`'da kapı, `ChatRepo`'ya iki uç, ve
  Kullanım Koşulları §3/§5 + Gizlilik'teki yeni veri satırı — **web
  `LegalContent.tsx` ile AYNI PR'da**, çünkü `legal_text_test.dart` web
  tarihini okuyor (web CI'ın `parite` işi).
- **Kapı `ChatModal`'da, iki opsiyonel geri çağrıyla** (`loadChatRulesVersion`
  / `acceptChatRules`); verilmezse kapı yok — mevcut bileşen testleri olduğu
  gibi kaldı. `OnlineGameScreen` gerçek `ChatRepo`'ya bağlıyor; entegrasyon
  testi (`online_game_chat_test` → "storage null") bunu kanıtlıyor.
- **Okuma başarısızsa pencere GÖSTERİLİR** (`ChatRepo.chatRulesVersion` →
  `null`) — web `undefined` ile aynı.
- ⚠ **`toUpperCase()` tuzağı yakalandı:** buton etiketi ilk yazımda
  `'Kabul ediyorum'.toUpperCase()` idi → "EDIYORUM". `trUpper` kullanılıyor.
- Kapılar: `chat_rules_parity_test.dart` (metin + sürüm web'den okunur;
  duyarlılık web'de sürüm ve bir madde bozularak kanıtlandı, iki test
  düştü) · `chat_test.dart` beş yeni vaka (göster/Vazgeç metni korur/kabul
  → hemen gönder + ikinci mesajda sormaz/sunucuda kabul varsa hiç sormaz/
  kayıt yazılamazsa açık kalır). Tam takım yeşil.
- **Aynı PR, ikinci iş — küfür süzgecinin port/metin yarısı (ROADMAP #37):**
  süzgeç SUNUCUDA canlı (#641), yani mesaj maskesi eski pakette de çalışıyor.
  Buraya düşen: `AuthService.nicknameStatus` (`nickname_status` RPC'si,
  `NicknameStatus { ok, taken, blocked }`) — `checkNicknameAvailable`
  kaldırıldı; süzgece takılan ad artık "Bu takma isim kullanılamaz."
  (eski paket "kullanımda" der). `nicknameChecker` enjeksiyon tipi bool'dan
  enum'a döndü, üç test dosyası buna uyarlandı. Koşullar §5'teki
  "denetlenmez" cümlesi süzgeç cümlesiyle değişti, Gizlilik'e orijinalin
  saklanması eklendi (web + port birlikte, `legal_text_test`).
- **Doğrulama sınırı:** gerçek RPC ve web↔mobil hesap paylaşımı ancak
  cihazda → `mobile/docs/testing-arkadaslar-canli.md` → Mesajlaşma.

## Parça 217 — Kayıt Hunisi uygulamayı da sayıyor + `tutorial_events.anon_id` (26 Eylül 2026, ROADMAP #35 + #30)

- **#35:** admin "Kayıt Hunisi" kartı (#600) yalnızca web'i sayıyordu; port
  `signup_started`/`signup_completed`'ı yalnızca Firebase'e yazıyordu.
  `data/signup_events.dart` (YENİ): global `signupEvents` + `configure`
  (`analytics` deseni — `AuthModal`ı açan üç çağrı yerine parametre
  açılmadı), `bootstrap.dart` Supabase'e bağlıyor. `auth_modal.dart`taki
  üç `analytics.log` noktasının yanına birer satır; Firebase KALDI.
  ⚠ Kimlik YOK (ne `anon_id` ne `user_id`) — tablo bilerek kimliksiz,
  gizlilik metnine beşinci bir durum eklememek için. Sunucu kümesi dışındaki
  kanal `null` gider (satır check'e takılıp düşmesin).
- **#30'un son halkası:** `tutorial_events` `'anon_id': null` yazıyordu;
  artık `_damga()` (web de oturumdan bağımsız yazıyor, gizlilik metni
  tanıtım turunu sayıyor). Satır saf bir `tutorialEventRow`a çıkarıldı ki
  istemcisiz sınansın. Tanıtım Turu kartının cihaz paydasına dönüşü
  BİLEREK ertelendi (1.1.1 sahada durdukça yine kısmi olur).
- **Web yarısı yalnızca metin, aynı PR'da:** kartın `?`'i ("Yalnızca web" →
  "web + 1.1.2") uygulama yazmaya başlamadan canlıya çıkarsa yanlış
  olurdu, bu yüzden trenle gidiyor.
- ⚠ `auth_modal.dart`e #640 ve #642 de dokunuyor — kesimde metin çakışması
  olabilir (farklı satırlar).
- **Doğrulama:** `signup_events_test.dart` 7 test (satır şekli, kimliksizlik,
  kanal süzgeci, no-op, hata yutma, iki giriş yolu, tanıtım satırı).

## Parça 218 — Huni v2: Play Install Referrer → `land` kanalı (30 Eylül 2026)

Kullanıcı: *"Referrer'ı 5 Ekim trenine ekle"* — paralı kanallar (Meta)
uygulama içinde de görünsün. 27 Eylül'deki *"önce kanalsız"* kararını
kaldırıyor. Parça 216'nın (#659) ÜSTÜNE kurulu; o PR önce merge edilmeli.

- **`play_install_referrer` paketi** + `data/install_referrer.dart`
  (5 sn zaman aşımı). Yalnızca Android; `FunnelRepo.create` öteki
  platformlarda okuyucuyu hiç tutmuyor (MethodChannel iOS'ta fırlatırdı).
- **`channelFromInstallReferrer`** (saf): `utm_source`, web
  `taggedStoreUrl`in kalıbına (`^[a-z0-9][a-z0-9._-]{0,39}$`) uymalı;
  `google-play` / `utm_medium=organic` / bozuk dize → `null` → kanal `app`.
  ⚠ Bozuk yüzde kodlaması `Uri.splitQueryString`te `ArgumentError`
  fırlatıyor, `FormatException` DEĞİL — ilk sürüm onu yakalamıyordu, test
  buldu.
- **Sıra:** eski cihaz → `mevcut` (referrer okunmaz bile) · referrer
  etiketi · `DeviceStamp.source` (deep link `?ref=`) · `app`. Kanal ilk
  kararda donduğu için referrer TEK kez okunur (land düşse de).
- Etiket yalnızca `funnel_events`e; `DeviceStamp` (öteki üç tablo)
  bilerek dokunulmadı.
- Kapı: `funnel_events_parity_test.dart` → kalıbı ve Play'e yazılan biçimi
  web kaynağından OKUR + ayrıştırma + beş davranış testi. Cihaz:
  `testing-olcum.md` §33 (mağazadan kurulum şart).
- Beyan formları değişmez: `docs/decisions/funnel-v2.md` → "PR 2".

## Parça 216 — Huni v2 mobil yarısı + cihaz kartları (27 Eylül 2026)

**Kullanıcı:** *"Huni v2 5 Ekim'de var mı? Yoksa dahil edelim"* ve *"Cihaz
kartlarını 2 haftalık sürüme alalım"* (ROADMAP #40). Aynı gün admin
panelindeki beş karta "Web" etiketi kondu (web PR #658); bu parça ikisinin
uygulama yarısı. **Kanal kararı:** *"önce kanalsız"* — Play Install Referrer
YOK.

**Ne yapıldı:**
- `data/funnel_api.dart` — web `src/utils/funnelEvents.ts`in ikizi: aynı
  `log_funnel_event` RPC'si, `land` (bir kez, kanal ilk kararda donar) +
  İstanbul günü başına `visit` (açılış VE öne geliş) + `signup` / YZ
  `game_start` / `game_finish`. Kanal `DeviceStamp.source` (`app`); plandaki
  `app-store`/`play-organik` bilerek kullanılmadı — panelin
  `sourceChannel`'ı onları "Diğer"e atardı, platform zaten ayrı sütunda.
- `data/device_info.dart` + `device_info_plus` — `device_visits`e
  (girişli dahil, günde bir) ve `guest_visits`in iki null alanına OS
  sürümü + model. iOS modeli `iPhone`/`iPad` GENEL kategorisi: Safari
  gerçek modeli vermediğinden web satırları hep böyle, makine kodu
  (`iPhone15,2`) yazılsaydı aynı cihaz "Cihaz Markası"nda iki satıra
  düşerdi.

**Bulunan tuzak — "önceden iz" okumasının SIRASI:** `bootstrap.dart`taki
`errorReporter.configure(anonId: storage.then((s) => s.flags.anonId()))`
anonim kodu açılışta ÜRETİYOR. Huni "bu cihaz ölçüm v2'den önce iz
bırakmış mı" sorusunu ondan SONRA sorsaydı her yeni kurulum `mevcut`
sayılır ve kohort sıfır görünürdü — hiçbir hata basmadan. Çözüm: huninin
`storage.then`i ondan ÖNCE kaydediliyor (aynı future'ın dinleyicileri kayıt
sırasıyla koşar) ve iz `FunnelRepo.create`te donuyor. Kapı:
`funnel_events_parity_test` → *"iz OLUŞTURMA ANINDA donar"*.

**Doğrulama:** `funnel_events_parity_test.dart` (olay/platform adları web
kaynağı + migration SQL'inden OKUNUR; İstanbul günü sınırı; land/visit/
olay davranışı), `source_stamp_test.dart`e cihaz pingi + söz dağarcığı.
`dart analyze` temiz (tek `info` önceden vardı), **917 test yeşil** (yeni 16 dahil).
**Doğrulama sınırı:** gerçek satırlar ancak cihazda — `mobile/docs/testing-olcum.md`
§33 (aynı PR'da `mobile/TESTING.md`ten taşındı, doküman bütçesi). Beyan formları değişmedi: Play "Diagnostics" ve App Store "Other
Diagnostic Data" satırları cihaz modeli + OS sürümünü zaten sayıyor.

## Parça 214 — Kaynak Hunisi'nde app GÖRÜNMÜYORDU: dört adımın damgası

   > ⚠ **25 Eylül 2026, merge anında:** aşağıda anlatılan WEB yarısı
   > (`adminGroups.ts` → `app` kanalı "Uygulama", `channelHasVisitorBase`)
   > merge'e girmedi — #625 (24 Eylül) huniyi "Kanal → Üye Kalitesi"
   > kohortuna indirdi ve `app`i kendi "Mobil Uygulama" kanalına zaten
   > eşliyor. Port damgası ve iki migration olduğu gibi duruyor.

**Kullanıcı bildirdi** (22 Eylül 2026): *"Admin kaynak hunisinde bilinmeyen
1, üye 20 gözüküyor. (%2000 conversion not possible) Bir hata var galiba."*

İlk teşhis yüzeyseldi (oranı susturmak) ve kullanıcı amacı hatırlattı:
*"kim nereden gelmiş, kaç üye getirmiş, kaçı oyun başlatmış, kaçı bitirmiş
görmek. Bu kadar komplike olmamalı. Kaynak belliyse onun altına girecek,
değilse 'bilinmiyor'da yazacak (ki bilinmemesi mümkün olmamalı çünkü ya
web'den direkt gelmiştir ya da app'den)."*

**Ölçüm haklı çıkardı — "Bilinmiyor" portun damgasızlığının adıydı:**

| | Gelen | Üye | Başlayan | Bitiren |
|---|---|---|---|---|
| Web | ✅ | ✅ | ✅ | ✅ |
| App (önce) | ❌ hiç yazmıyor | ❌ | ❌ | ❌ |

Yani app'in tabloya kattığı TEK şey `signup_utm_source is null` olan 20
kayıttı; "Gelen"i 1 yapan da 23 Ağustos'ta `?ref=--sanitized--` ile gelmiş
tek bir çöp web ziyaretiydi. 20/1 → %2000.

**⚠ ALTYAPI ZATEN VARDI AMA ÖLÜYDÜ.** `flags_store.dart` `anonId()`,
`captureUtmSource`, `anonVisitDate` taşıyor ve **hiçbir yer çağırmıyordu**
(grep ile ölçüldü). `games_api.dart` `anon_id`/`utm_source`'u bilerek `null`
yazıyordu — o "bilerek" bir dönem doğruydu ('direkt' yazmak web'i şişirirdi)
ama üçüncü seçenek (`'app'`) hiç değerlendirilmemişti.

**Yapılan — damga TEK yerde (`data/device_stamp.dart`), dört tüketici:**
`guest_visits` pingi (YENİ, `data/visits_api.dart`) · `game_starts` ·
`game_finishes` · kayıt metadata'sı (`utmSource`). Gateway'lere ENJEKTE
ediliyor, çağıranlardan parametre olarak İSTENMİYOR — `is_guest`in aynı
gerekçesi: çağrı yeri çok, biri atlarsa sayım SESSİZCE eksilir.

**⚠ `anon_id` yalnızca `user_id == null` iken.** Sunucu bunu zaten zorluyor
(trigger + CHECK), ama istemci de göndermiyor: sunucunun sessiz
düzeltmesine güvenmek, kısıt bir gün kalkarsa gizlilik taahhüdünü kırar.

**⚠ Gizlilik metni DEĞİŞMEDİ ve bu ölçülerek söylendi.** `LegalContent.tsx`in
listesi platform-nötr: *"HER ziyarette — oturum açık olsun olmasın — işletim
sistemi tipiyle (iOS/Android/masaüstü)… varsa kaynak etiketi"*. Portun aynı
üç kaydı yazması yeni bir durum açmıyor. (`signup_events` migration'ındaki
uyarı BEŞİNCİ bir durum — kayıt olayına `anon_id` — içindi; burada kayda
yalnızca KAYNAK gidiyor, anonim kod GİTMİYOR.)

**⚠ ZİNCİRİN ÜÇÜNCÜ HALKASI — `guest_visits`i huniden başka İKİ döküm daha
okuyor.** App satırları eklenince `admin_guest_standalone_breakdown` her app
açılışını "ana ekrana eklememiş" sayıp PWA oranını seyreltecekti
(`coalesce(is_standalone,false)`). Migration `20260922070950` ikisinden de
app satırlarını eliyor; **canlıya uygulandı ve bugün NO-OP** (`utm_source =
'app'` satırı: 0). Bilerek önce uygulandı — sonra uygulansa port sahadayken
iki tablo yanlış sayardı.

**Kapılar:** `test/source_stamp_test.dart` (9 vaka: damga yoksa `app`, deep
link kaynağı EZİLMEZ, girişliyken yazmaz, günde bir kez, ertesi gün yazar,
insert düşerse gün damgası yanmaz, `device_type` web söz dağarcığı) +
`npm run verify-admin-groups` (web kanalı). **855 test yeşil**, `dart
analyze` temiz.

**Doğrulama sınırı:** sahte uçlarla koşuldu — "sunucuya gerçekten doğru
satır düştü mü" CEVAPLANMADI. Cihaz maddesi `mobile/TESTING.md`'de.

## Parça 205 — Ham hata metni kullanıcıya gösteriliyordu

   - ✅ **Parça 205 — Ham hata metni kullanıcıya gösteriliyordu
     (13 Eylül 2026):** Kullanıcı App Store için ekran kaydı çekerken giriş
     penceresinde `{"message":"Gateway Timeout"}` gördü ve fotoğrafladı —
     ham bir HTTP 504 gövdesi, Türkçe bir uygulamada, giriş formunun
     altında. İkinci denemede giriş çalıştı, yani arıza geçiciydi ama
     ekrandaki metin bunu SÖYLEMİYORDU. Kullanıcı isteği: *"kullanıcıya
     gösterilen tüm mesajları kontrol et."*

     **Tek bir unutulmuş satır DEĞİL, bir POLİTİKANIN sonucu.**
     `friendlyAuthMessage` (4 Ağustos 2026) ve `isNetworkError` ikisi de
     bilerek *"eşleşmeyen hata HAM hâliyle geçsin"* diyordu; gerekçe de
     sağlamdı: *"bilinmeyen bir hatayı uydurma bir Türkçe cümleyle
     gizlemek, hata ayıklamayı imkânsız kılardı."* O gerekçe artık geçerli
     değil — arada `client_errors` telemetrisi var (30 Ağustos 2026). Ham
     metni kullanıcıya BASMAK ile onu KAYBETMEK aynı şey değil.

     **Yeni kapı:** `util/error_message.dart` ↔ `src/utils/errorMessage.ts`.
     Dört dal, SIRASI davranışın parçası: (1) `P0001` → sunucunun Türkçe
     reddi, olduğu gibi · (2) geçici arıza → *"birkaç saniye sonra tekrar
     dene"* · (3) makine metni → jenerik · (4) kalan → olduğu gibi.
     ⚠ **2 mutlaka 3'ten ÖNCE:** `Gateway Timeout` düz metin olarak da
     geliyor ve o hâliyle hiçbir makine kalıbına takılmaz; sıra ters olsaydı
     4. dala düşüp yine ham görünürdü. Desen yeni değil —
     `inviteAcceptErrorText` (25 Ağustos) tam bunu yapıyordu ama TEK uçta.

     **En büyük regresyon riski 1. daldı ve kapatıldı:** web `api.ts` 45
     yerde `throw new Error(error.message)` diyordu, yani SQLSTATE yolda
     DÜŞÜYORDU — o hâliyle "sunucunun Türkçe reddi" ile "makine hatası"
     ayırt edilemezdi ve `submit_move`un *"Sıra sende değil."* mesajı
     jenerikleşirdi. Hepsi `rethrowSupabase()`e çevrildi (portta
     `ServerRejection` zaten `code` taşıyordu).

     **Telemetri ENJEKTE ediliyor, import EDİLMİYOR** (ilk deneme geri
     alındı): `errorReporting` Supabase istemcisini çekiyor, istemci de
     `import.meta.env` okuyor — doğrulama betiği daha ilk satırda düşmüştü.
     Bağlama yeri `main.dart` / `boot.tsx`.

     **Bilinçli kapsam dışı:** admin paneli (`AdminDashboard`,
     `MemberMessageModal`) ham metni göstermeye devam ediyor — oranın tek
     kullanıcısı geliştiricinin kendisi ve ham hata orada bir ARAÇ.
     `trDateToIso`nun `FormatException`ı da doğrudan geçiyor (yerel
     doğrulama, sunucu yok).

     **Dokunulan port dosyaları:** yeni `util/error_message.dart` +
     `auth_modal` · `reset_password_modal` · `account_settings_modal` ·
     `delete_account_modal` · `chat_modal` · `feedback_modal` ·
     `online_game_screen` · `friends_api` · `main.dart`.

     **Kapılar:** `npm run verify-error-messages` (66 kontrol, yeni) ·
     `error_message_parity_test.dart` (22 test, web dosyasını OKUR:
     metinler birebir + kalıp sayıları). **868 Flutter testi · 72 Playwright
     · `flutter analyze` temiz · `npm run lint` temiz.**

     **Doğrulama sınırı:** gerçek bir 504 üretilemedi — kalıplar ölçülmüş
     metinlerden (kullanıcının ekran görüntüsü + PostgREST/GoTrue biçimleri)
     türetildi. Kara listenin yanılması GÜVENLİ tarafta: tanımadığı metin
     geçer, sessizce jenerikleşmez. Cihaz maddesi: `mobile/TESTING.md`.

## Parça 210 — YZ robot avatarı iPhone/iPad'de ortalı değildi: Apple Color Emoji'nin mürekkebi kutusunda ortalı DEĞİL

   - ✅ **Parça 210 — YZ robot avatarı iPhone/iPad'de ortalı değildi: Apple
     Color Emoji'nin mürekkebi kutusunda ortalı DEĞİL (15 Eylül 2026):**
     Kullanıcı bildirdi: *"YZ robot avatarı iPhone ve iPad'de ortalı
     değil."* Eksen söylenmemişti; ikisi de sapmış çıktı.

     **ÖLÇÜM — kullanıcının 1170×2532 ekran görüntüsünden** (PNG elle
     çözüldü; bu ortamda PIL yok, `zlib` + unfilter yeterli). İlk pencereler
     komşu öğeleri (turuncu "Normal" rozeti, bitişik avatarın halkası, puan
     satırı) kaptı ve sayılar tutarsız çıktı; **daire maskesine** geçilince
     (mühür testinin yöntemi, `league_rewards_test.dart`) dört yalıtık
     robotun dördü de BİREBİR aynı dedi:
     mürekkep **42×43 px** (font 42 px = 14 pt), merkezi daireye göre
     **yatay −0,131 em · dikey +0,083 em**.

     ⚠ **Ders (ölçüm yönteminin kendisi):** bir ekran görüntüsünden ölçüm
     yaparken dikdörtgen pencere YETMEZ — bitişik öğeler mürekkep sanılır.
     Yuvarlak bir kaptaki mürekkebi ölçerken maske de yuvarlak olmalı.

     **Kök sebep:** `Container(alignment: center)` metnin KUTUSUNU ortalar;
     kutu = glif'in advance genişliği + satır kutusu. Apple Color Emoji'de
     ikisi de mürekkebe göre asimetrik (advance ≈ 1,26 em, mürekkep 1,0 em
     ve SOLA yaslı). **Linux/Noto Color Emoji'de aynı ölçüm 0,00 em** (300
     px kutuda 1 px) — yani Android'de sapma YOK, hata Apple fontuna özgü ve
     `flutter test` bunu ASLA göremezdi (test ortamında Apple fontu yok).

     **Düzeltme:** `player_avatar_row.dart`ta ölçülen değerin tersi kadar
     `Transform.translate` — `kAppleEmojiNudgeXEm = 0.131`,
     `kAppleEmojiNudgeYEm = -0.083`, **yalnızca Apple platformlarında**
     (`defaultTargetPlatform`). Transform yalnızca BOYAR, yani daire/satır
     adımı/puan sütunu bitine kadar aynı kalıyor (test bunu da ölçüyor).

     ⚠ **Bu "boşluk ayarı" değil, ölçülmüş bir font metriği telafisi** —
     `RankSeal`in `sealBaselineEm`i ile aynı sınıf (orada da harfin
     mürekkebi font metriğiyle ortalanmıyordu, 12 Ağustos 2026). Kural
     "yapısal farkı değer ayarıyla kapatma" hâlâ geçerli; buradaki fark
     yapısal DEĞİL, üçüncü tarafın font metriği.

     **Kapı:** `test/avatar_emoji_nudge_test.dart` (3 test) — doğru
     platformda doğru büyüklük (em tabanlı, daire büyüyünce kaydırma da
     büyür), Android'de SIFIR, ve layout'un iki platformda birebir aynı
     kalması. ⚠ **Testin sınırı açıkça yazılı:** pikselleri ölçemez (Apple
     fontu yok), yalnızca sabitlerin sessizce silinmesini/sürüklenmesini
     engeller; mürekkebin gerçekten ortalandığı **cihazda** doğrulanır
     (`mobile/TESTING.md` §29). **858 test yeşil**, `flutter analyze` temiz.

     ⚠ **`debugDefaultTargetPlatformOverride`u `addTearDown`la geri alma** —
     foundation'ın "debug değişkeni sıfırlandı mı" kontrolü test GÖVDESİ
     biter bitmez koşuyor, tearDown'dan ÖNCE (bekleyen-timer dersinin
     aynısı, `support/real_io.dart`). Gövdenin sonunda elle `null`la.

     **Web ikizi BİLEREK dokunulmadı:** aynı emoji `PlayerAvatarRow.tsx`te
     de dairede duruyor ve iOS Safari'de büyük ihtimalle aynı sapma var, ama
     ÖLÇÜLMEDİ — ve tarayıcıda telafi CSS'e girer, portun `Transform`una
     değil. Ölçülürse ayrı bir iş.

## Parça 209 — Flutter'ın KENDİ metinleri de Türkçe (`flutter_localizations`)

   - ✅ **Parça 209 — Flutter'ın KENDİ metinleri de Türkçe
     (`flutter_localizations`, 15 Eylül 2026):** Parça 208 mağaza
     etiketini düzeltti ve orada *"uygulama içi yerelleştirme ayrı bir iş,
     kapsam dışı"* denmişti; kullanıcı aynı sürüme yetişmesini istedi.
     Öncesinde `MaterialApp`in `localizationsDelegates`ı YOKTU, yani
     Flutter `DefaultMaterialLocalizations`a (İngilizce) düşüyordu: metin
     seçme menüsü *Cut/Copy/Paste*, semantik etiketler, tarih/saat seçici.
     Uygulamanın kendi metinlerinin tamamı Türkçe olduğundan ekranda
     KARIŞIK dil çıkıyordu.
     **Yapılan:** `flutter_localizations` (SDK bağımlılığı, ağ gerektirmez)
     + `MaterialApp`e üç delege ve `supportedLocales: [Locale('tr')]`.
     ⚠ **`GlobalCupertinoLocalizations` DA gerekli:** iOS'ta metin seçme
     araç çubuğunu Cupertino çiziyor; yalnız Material delegesi konsaydı
     menü **yalnızca iPhone'da** İngilizce kalırdı — yani hata Linux
     testlerinde de Android'de de görünmezdi. Test bunu ayrıca sınıyor.
     ⚠ **`locale` BİLEREK sabitlenmedi:** desteklenen tek dil `tr` olduğu
     için çözümleyici cihaz dili ne olursa olsun ona düşüyor
     (`supportedLocales.first`); sabitlemek ilerde ikinci bir dil
     eklenirse cihaz seçimini sessizce yok sayardı. Kullanıcının iPad'i
     İngilizce olduğundan "cihaz Türkçe değil" yanlış teşhisi mümkündü —
     ikinci test tam o dalı (cihaz `en-US`/`de`) oynatıyor.
     **Kapı:** `test/localization_test.dart` (3 test) — Material +
     Cupertino metinleri, desteklenmeyen cihaz dili dalı, ve **Parça
     208'in plist/pbxproj iddiası** (mağaza etiketi ile uygulama içi
     yerelleştirme aynı dosyada kilitli ki biri düzeltilip öteki
     unutulmasın). Duyarlılık: delegeler çıkarılınca ilk iki test düşüyor.
     **855 test yeşil**, `flutter analyze` temiz, mevcut testlerin hiçbiri
     etkilenmedi.

## Parça 208 — App Store ürün sayfası "EN English" diyordu; dil PAKETTEN okunuyor

   - ✅ **Parça 208 — App Store ürün sayfası "EN English" diyordu; dil
     paketten okunuyor (15 Eylül 2026):** Kullanıcı yayınlanan sayfanın
     ekran görüntüsüyle sordu: **LANGUAGE → EN English**, oysa uygulama
     tamamen Türkçe. Apple bu satırı **Connect'ten değil yüklenen
     paketten** okuyor: önce `CFBundleLocalizations`, yoksa
     `CFBundleDevelopmentRegion`. Depoda ölçüldü — `CFBundleLocalizations`
     anahtarı HİÇ yoktu, region ise `$(DEVELOPMENT_LANGUAGE)` →
     pbxproj'deki `developmentRegion = en`. Yani `flutter create`in
     varsayılanı sahaya çıkmıştı.
     **Düzeltme:** `ios/Runner/Info.plist` → `CFBundleDevelopmentRegion` =
     `tr` + `CFBundleLocalizations` = `[tr]`; `project.pbxproj` →
     `developmentRegion = tr`, `knownRegions`a `tr`.
     ⚠ **Yeni derleme gerektirir** — yayındaki sürümün sayfası değişmez.
     ⚠ **Flutter'ın KENDİ metinleri hâlâ İngilizce** (metin seçme menüsü,
     semantik etiketler, tarih seçici): `MaterialApp`te
     `localizationsDelegates`/`supportedLocales` yok ve
     `flutter_localizations` bağımlılığı eklenmedi. Mağaza etiketi ile
     uygulama içi yerelleştirme AYRI işler; ikincisi bu parçanın dışında
     bırakılmıştı ve **AYNI GÜN Parça 209'da yapıldı** (kullanıcı isteği:
     aynı sürüme yetişsin).
     **Doğrulama sınırı:** iOS derlemesi bu ortamda koşturulamıyor;
     `Info.plist` `plistlib` ile ayrıştırılıp iki anahtar okundu, gerçek
     kanıt CI'ın "iOS (imzasız)" işi ve sonrasında mağaza sayfası.
     Kayıt: `marketing/app-store/console-formlari.md` §17.

## Parça 207 — Oyun ORTASINDA giriş: ad "Misafir" kalıyordu ve bulutta HAYALET bir "Devam Eden Oyun" doğuyordu

   - ✅ **Parça 207 — Oyun ORTASINDA giriş: ad "Misafir" kalıyordu ve
     bulutta HAYALET bir "Devam Eden Oyun" doğuyordu (15 Eylül 2026):**
     Kullanıcı cihazda bildirdi (TestFlight 1.1.0/665, `Derleme 9c62289`):
     *"Misafir olarak 4 kişilik oyun başlattım. Oyunun ortasında giriş
     yaptım. Oyunu bitirdim ama oyun sonu ekranı Misafir olarak gösterdi.
     Sonra geri yaptım ve bekleyen oyunlar arasında gördüm. Oyunun girişten
     sonraki kısmı hiç oynanmamış gibi duruyordu. Tekrar oyunu bitirdim. Bu
     sefer Ironman olarak gözüktü ve bekleyen oyunlar arasından çıktı."*
     Ekran görüntüleri tarifle birebir: bitiş ekranı `Misafir 97 · YZ2 122`,
     listedeki kart ise `74 95 66 71` — yani girişin yapıldığı ANIN skoru.

     **İKİ ayrı kusur, tek tetikleyici; ikisi de web'de VAR olan bir
     effect'in portta hiç yazılmamış olması** (kural: "sorun bildirildiğinde
     İLK ADIM web'de bu nasıl yapılmış"):

     1. **Ad.** Web'in `App.tsx`'inde *"Oyun devam ederken giriş yapılırsa
        1. oyuncunun adını güncelle"* effect'i var (`RENAME_PLAYER`).
        Portta `RenamePlayerAction` MOTORDA duruyordu ama `mobile/app`
        içinde onu dispatch eden tek bir satır yoktu — `grep -rn
        "RenamePlayer" mobile/` yalnızca motoru ve action codec'ini
        buluyordu. Oyun `Setup`ta `players[0].name: 'Misafir'` literal'iyle
        kuruluyor ve state'e gömülüyor, yani giriş sonrası ekranda görünen
        her yer (oyun sonu modalı dahil) "Misafir" diyordu.
     2. **Kayıt hedefi.** Web'in autosave effect'i `[state, savedGame,
        user]`e bağlı: `user` dolduğu an hedef localStorage'dan
        `local_game_saves`e GEÇİYOR. Port hedefi oyun AÇILIRKEN bir kez
        seçiyordu (`SetupScreen._openGame` → `GameSession` ya da
        `CloudGameSession`). Giriş sonrası oyun misafir slotuna yazmaya
        devam ediyor, bu arada **Setup'ın auth dinleyicisi hâlâ ayakta**
        (oyun rotası onun ÜSTÜNDE açılıyor, Setup dispose olmuyor) ve
        `_syncCloud` → `migrateGuestSave` o slotun O ANKİ kopyasını buluta
        taşıyordu. Bulut satırı bir daha GÜNCELLENMİYOR; oyun bitince
        misafir slotu siliniyor ama satır kalıyor. Hayalet tam olarak bu.

     **Düzeltme — hedefi oturuma CANLI bağlamak:** yeni
     `game/game_session_host.dart` (`GameSessionHost`) auth'u dinler,
     misafir ↔ bulut oturumunu devreder ve 1. oyuncunun adını hesap adıyla
     eşitler; web'de de ikisi tek dosyada (App.tsx) yaşıyor. Devir SIRALI:
     önce bulut oturumu kurulur (yapıcısı mevcut state'i hemen kuyruğa
     alır), sonra misafir slotu silinir — tersi, giriş ile ilk yazma
     arasındaki pencerede uygulama öldürülürse oyunun TEK kopyasını
     silerdi. Çıkış (logout) simetrik: bulut satırına DOKUNULMAZ (web'de de
     autosave yalnızca yazmayı bırakır), oyun misafir slotundan devam eder.

     ⚠ **Devir tek başına YETMEZ — ikinci bir kural gerekti:** iki dinleyici
     (Setup'ınki ve host'unki) aynı bildirimde aynı slota koşuyor ve sıra
     garanti edilemiyor. `SetupScreen`'e `_gameRouteOpen` bayrağı kondu:
     **oyun ekranı açıkken `migrateGuestSave` KOŞMAZ** — o slot çalışan
     oyunun kendi defteridir, devri host yapar. Ölçüldü: kapı olmadan sıra
     deterministik biçimde migrasyon LEHİNE çıkıyor (Setup'ın dinleyicisi
     `initState`'te, yani ÖNCE kayıtlı) ve widget testi iki satır görüyor.

     **Kapılar (6 yeni test):** `test/game_session_host_test.dart` (5) —
     devir + isim + hamlelerin AYNI satırı güncellemesi + oyun bitince
     satırın silinmesi; aynı hesabın tekrar bildirimi (token tazelenmesi)
     yeni satır AÇMAZ; çıkış yolu; `turnCount<2` iken önceki misafir kaydı
     silinmez; buluttan devam edilen BAYAT "Misafir" kaydının adı ilk karede
     düzelir (sahadaki kalıntıyı da onarır). Artı `setup_screen_test.dart`
     → *"oyun ekranı AÇIKKEN giriş yapılırsa TEK bulut satırı doğar"*:
     vakanın uçtan uca hâli, gerçek ekran + gerçek SQLite ile.
     **Duyarlılık kanıtlandı:** host'un dinleyicisi susturulunca 5 testin
     4'ü düşüyor, migrasyon kapısı kaldırılınca widget testi iki satır
     görüp düşüyor. **852 test yeşil**, `flutter analyze` temiz.

     ⚠ **Testte İKİ saat var:** bulut yazmasının 600 ms debounce'u testin
     SAHTE saatinde (`pump(süre)` ilerletir, süresiz `pump()` İLERLETMEZ),
     depolama/ağ I/O'su GERÇEK async (`runAsync`). İlk yazımda satır bu
     yüzden hiç doğmadı ve test yanlışlıkla "yazma yok" diyordu.

     **Web'de değişiklik YOK** — iki effect de orada zaten doğru; bu bir
     port eksiğiydi. Sahadaki kalıntı: bu sürümden önce doğmuş hayalet
     satırlar 7 günlük süpürmeye takılır; süpürme `turnCount>=2` satıra -2
     ceza yazdığından **kullanıcı bunları elle bitirip listeden düşürmeli**
     (vakadaki gibi "tekrar bitirmek" satırı siliyor).

## Parça 206 — Taş değiştirme sınırı: torbada kalandan fazlası değiştirilemez

   - ✅ **Parça 206 — Taş değiştirme sınırı: torbada kalandan fazlası
     değiştirilemez (14 Eylül 2026):** Kullanıcı raporu (Asnmzr): *"torbada
     4 harf kalmışken 7 harf değiştirdim"*. Doğruydu; web'in ÜRETİM
     reducer'ıyla birebir yeniden üretildi (torba 4 → seçim 7 → *"7 taş
     değiştirdi"*, torba yine 4, raf yine 7, ne hata ne uyarı).

     **Neden golden vector'lar görmedi — ve bu bu projede İKİNCİ kez:**
     fixture'lar web ile Dart'ı KARŞILAŞTIRIR, yani ikisinde BİRDEN var olan
     bir kuralsızlığa kördür. Üstelik `verify-swap-invariants`in taş korunumu
     kontrolü de göremezdi, çünkü dört motor da *önce seçilenleri torbaya koy,
     SONRA en fazla o kadar çek* sırasını uyguluyor — toplam taş sayısı hep
     doğru kalıyordu. Arıza tamamen sessizdi. (Aynı körlük Parça 112'de
     `remainingTiles` için yaşanmıştı; ders tekrarlandı.)

     **Port tarafında yapılan:** `constants.dart`a `maxSwapCount` +
     `swapLimitMessage`; `reducer.dart`ta üç nokta — `ToggleSwapTileAction`
     sınırı SEÇİM anında uyguluyor, `_confirmSwap` TEKRAR kontrol ediyor
     (kuralın sahibi UI değil reducer; `swapSelection` kayıttan devam ya da
     araya giren senkronla da dolabiliyor), `_aiPlay` rafı dilimliyor.

     ⚠ **Mesaj temizlemesi DAR tutuldu.** İlk yazımda `ToggleSwapTile`
     koşulsuz `message: ''` yazıyordu; web tarafında golden'lar bunu anında
     gösterdi — swap modunun kendi ipucu (*"Değiştireceğin taşları seç…"*)
     ilk dokunuşta siliniyordu. Artık yalnızca KENDİ sınır uyarısı düşüyor.
     Port ikizi aynı daraltmayı taşıyor.

     **İki ayrı kapı, ikisi de gerekli:**
     `kelimeki_core/test/run_all.dart` → `testSwapLimit` DAVRANIŞI Dart
     motorunda oynatıyor (6883 → **6890** kontrol); `app/test/
     swap_limit_parity_test.dart` web KAYNAĞINI okuyup metni, `maxSwapCount`i,
     iki kapıyı ve **YZ dilimini üç kopyada birden** karşılaştırıyor.

     **Duyarlılık kanıtlandı:** sınır geçici olarak kaldırıldığında
     `testSwapLimit` 5 hatayla düştü, geri alınınca yeşile döndü — "yeşil ama
     hiçbir şey kanıtlamayan test" değil.

     **Doğrulama:** Dart core 6890 kontrol · `flutter test` tam takım ·
     `flutter analyze` temiz. Golden vector'lar DEĞİŞMEDİ (web yarısında da
     bayt-eş kaldı) — mevcut senaryoların hiçbiri bu yola girmiyordu.

     ⚠ **Web + sunucu yarısı AYRI PR'da ve zaten CANLIDA** (#553): migration
     `20260914152808` uygulandı, `play-ai-turn` v10 deploy edildi. Sıra
     önemliydi — **önce Edge, sonra migration**: tersi olsaydı YZ'nin tam
     rafı sunucuda reddedilir ve `play-ai-turn`ün `catch`i sessizce pas
     geçmeye düşerdi (`verify-edge-engine-parity`nin doğuş sebebiyle aynı
     sınıf). Dilimlenmiş istek eski SQL'de de geçerli olduğundan kırık
     pencere sıfır.

     ⚠ **Bu PR merge edilene kadar mobilin YEREL oyunu eski kuralla
     oynuyor** — sunucu kapısı yalnızca Canlı oyunu kapsıyor, yerel oyun
     tamamen istemcide. Mağaza incelemesi (1.1.0/665) bitene kadar bekliyor.

## Parça 212 — Zoom tanıtım balonu kendi kendine kapanıyor

   - ✅ **Parça 212 — Zoom balonu 4 sn sonra kapanır (16 Eylül 2026):** Bir
     oyuncu bildirdi: *"tanıtımdan sonra zoom özelliği için sürekli kalan
     uyarı mesajının oyun oynamayı zorlaştırdığından bahsetmiş. Onu sürekli
     değil. 3-5 saniye sonra gidecek şekle getirelim. İnsanlar okumuyor."*
     Öncesinde balonu kapatan TEK şey zoom'u DENEMEKTİ — yani denemeyen
     oyuncuda balon oyun boyunca merkez karenin üstünde duruyordu ve tam da
     taş konacak bölgeyi örtüyordu. Süre `kZoomHintAutoHide`
     (`ui/game/board_zoom.dart`) ↔ web `ZOOM_HINT_AUTO_HIDE_MS`.
     ⚠ **Kendi kendine kapanma "denedi" SAYILMAZ:** `markZoomTried`
     çağrılmıyor ve gösterim sayacı ayrıca artmıyor (karar anında arttı).
     Yani Parça 1 Eylül'ün kuralı DEĞİŞMEDİ: hiç denemeyen oyuncu balonu
     ikinci oyun açılışında bir kez daha görür (tavan 2). Kapanmayı "deneme"
     saymak kuralı sessizce tek gösterime indirirdi.
     ⚠ Zamanlayıcı İKİ yerde iptal ediliyor: `dispose` (sökülmüş State'te
     `setState` olmasın) ve `_zoomDenendiIsaretle` (denenince zaten kapandı).
     Alan adı `_zoomHintTimer` — `game_screen.dart`ta ZATEN bir `_hintTimer`
     var (bağlamsal ipuçları), ikisi karıştırılmamalı.
     ⚠ **İki ekran da:** `game_screen.dart` + `online_game_screen.dart`
     (aynı deseni paylaşıyorlar, bu projenin kayıtlı ayrışma sınıfı).
     Kapı: `zoom_hint_test.dart` → "balon KENDİ KENDİNE kapanır — ve bu
     'denedi' SAYILMAZ"; test erken kapanmayı DA ölçüyor (süre − 500 ms'de
     hâlâ ekranda). Web ikizi `tests/smoke.spec.ts` → "balon kendi kendine
     kapanır", web yarısı aynı gün `main`'e girdi; bu PR inceleme
     dondurması yüzünden ayrı bırakıldı.

## Parça 213 — 504 "sunucunun reddi" sayılıyordu + oturum kapısı

   - ✅ **Parça 213 — Geçici sunucu hatası yeniden denenir (17 Eylül 2026):**
     Kullanıcı admin panelinde yığılma fark etti (*"android online games repo
     load hatası çok sık çıkmış"*); tüm `client_errors` tablosu okundu (62
     kayıt / 34 cihaz). En büyük küme `online_games_repo.load` →
     `PostgrestException(code: 504)`: **11 kayıt** (android 9 · ios 2, 8
     cihaz), 12-14 Eylül'de yoğunlaşmış.
     ⚠ **Önce sunucu ELENDİ:** `list_my_online_games` en ağır kullanıcıda
     (97 oyun) `EXPLAIN ANALYZE` ile **12,7 ms**, planı indeksli, veri küçük
     (130 oyun / 136 davet) — yani 504 yavaş sorgudan DEĞİL, ağ geçidinden.
     **Kusur sınıflandırmadaydı:** `_fetchWithRetry` yalnızca `isNetworkError`
     doğruysa tekrarlıyordu, o da TAŞIMA istisnalarının metnine bakıyor. 504
     hiçbirine uymuyor → "sunucunun kendi reddi" sayılıyor, yani ne
     tekrarlanıyor ne de kullanıcıdan gizleniyordu. Yeni yüklem
     `isTransientServerError` (`util/offline_notice.dart` ↔ web
     `utils/offlineNotice.ts`): **408/502/503/504/522/524** ya da ağ
     geçidinin İngilizce metni. ⚠ `500` ve `429` BİLEREK dışarıda — biri
     gerçek sunucu kusurunu maskeler, öteki hız sınırını zorlar.
     **İKİNCİ iş — oturum kapısı (web paritesi):** `load()`in catch'i
     `isNetworkError` dışındaki HER şeyi raporluyordu; web'in
     `reportLiveListError`inde olan "oturum düşmüşse yetki hatası BUG değil"
     kapısı portta YOKTU (panelde bu sınıftan 6 kayıt: Invalid Refresh
     Token). Arayüze `hasValidSession` eklendi — **varsayılanı `true`**,
     böylece geçersiz kılmayan sahte uçlar kırılmıyor;
     `SupabaseOnlineGamesGateway` onu `client.auth.currentSession` ile
     dolduruyor (ağa GİTMEZ). ⚠ Oturum VARKEN gelen aynı "permission denied"
     YİNE raporlanır — o gerçek bir grant hatasının yüzü olabilir.
     Kapılar: `live_games_test.dart` dört yeni vaka (504 kurtarması · mesajı
     boş 504 · 500 tekrarlanmıyor · yetki hatasının iki dalı); duyarlılık
     kanıtlandı (yüklem `false` → iki vaka düşüyor). Web yarısı AYNI GÜN
     `main`'e girdi (#578); bu dal port ikizi ve inceleme dondurması
     yüzünden ayrı bırakıldı.

## Parça 211 — Kayıt onayı: kırmızı uyarı BÜYÜK+kalın · onay linki pencereyi kapatıyor

   - ✅ **Parça 211 — Kayıt onayı: kırmızı uyarı BÜYÜK+kalın · onay linki
     pencereyi kapatıyor (16 Eylül 2026):** Kullanıcı iki şey bildirdi.
     (1) Kayıt sonrası çıkan kırmızı satırın eylem cümlesi büyük harf ve
     kalın olsun. (2) *"Onay verdikten sonra app açılıyor ve kişi login
     oluyor ama Onay verin popup açık kalıyor. X ile kapatmak gerekiyor."*

     **Kök sebep (ikisinde de aynı):** onay bağlantısı uygulamanın AÇIK
     örneğini açıyor, Supabase oturumu kuruluyor — ama `AuthModal`ı hiçbir
     şey kapatmıyor. Web'de pencereyi açan ALTI yer kendi state'ini tutuyor
     ve hiçbiri oturumu dinlemiyor; portta da pencere `showDialog` rotası
     olarak duruyor.

     **Port tarafında yapılan:** `auth_modal.dart` → `AuthService`
     (ChangeNotifier) dinleniyor, oturum AÇILDIĞI anda `Navigator.pop`.
     Mesaj `Text.rich`e çevrildi: `_info` normal, yeni `_infoStrong` kalın
     (`'E-POSTANIZI KONTROL EDİP ONAY VERİN.'`).

     ⚠ **Port farkı BİLİNÇLİ:** web'de düzeltme bir efekt ("oturum varsa
     kapat"), portta yalnızca GEÇİŞ ("oturum yokken açıldı" →
     `_oturumVardi`). Sebep: pencere portta bir ROTA ve widget testleri onu
     doğrudan bir `Scaffold` gövdesine gömüyor — mount anında koşulsuz bir
     `pop` orada pencereyi değil SAYFAYI kapatırdı. `canPop()` ikinci kemer.
     Kullanıcıya görünen davranış aynı: web'de de hiçbir çağıran pencereyi
     giriş YAPMIŞ kullanıcıya açmıyor.

     ⚠ **Metin ELDE büyük harfle yazıldı**, `toUpperCase()` ile DEĞİL:
     Dart'ın varsayılanı Türkçe'de i→I yapıyor ("EDİP" → "EDIP"). Aynı tuzak
     web'de CSS `uppercase` sınıfında — `trUpper` refleksinin iki platformdaki
     karşılığı.

     **Kapılar:** `signup_test.dart`a İKİ widget testi — oturum açılınca
     pencerenin kapanması, ve duyarlılık için oturumSUZ bir bildirimin
     pencereyi KAPATMAMASI. Dinleyici susturularak birincinin gerçekten
     düştüğü ölçüldü. `flutter analyze` temiz (tek `info` önceden vardı:
     `live_games_test.dart`, bu dal o dosyaya dokunmuyor).

     ⚠ **Web yarısı AYRI PR (#561) ve MERGE EDİLDİ** — yani hata web'de
     düzeldi, mobilde ancak bu PR merge edilip sürüm çıkınca düzelir. Play
     production incelemesi (665) sürerken mobil derlemeyi tetiklememek için
     bekliyor.

## Parça 204 — Oyun sonu kutlaması: ilk galibiyet / ilk puan

   - ✅ **Parça 204 — Oyun sonu kutlaması: ilk galibiyet / ilk puan
     (12 Eylül 2026):** Kullanıcı isteği, önce *"mümkünse oyun sonu
     modalında 'Tebrikler ilk puanını kazandın' mesajı (eğer kazanmışsa)"*;
     sorulunca ayrımı kendisi netleştirdi ve **iki farklı mesaj** çıktı —
     GİRİŞLİ: *"Tebrikler, ilk oyununu kazandın!"* (ölçüt ilk GALİBİYET,
     kaynak hesabın `wins`i), MİSAFİR: *"Tebrikler, ilk puanını kazandın.
     Bu puanı kaybetmemek için hemen giriş yap."* (ölçüt ilk PUAN, kaynak
     cihaz bayrağı + dönüşüm çağrısı).
     ⚠ **İki kaynak bilinçli:** girişlide cihaz bayrağı yanlış olurdu
     (telefon değiştiren yıllar sonra yeniden "ilk galibiyet" görürdü);
     misafirde sunucuda sayılacak bir şey yok (hesap yok). ⚠ İki ÖLÇÜT de
     aynı şey değil: 2 kişilikte çakışıyor, 4 kişilikte 2. sıra puan alır
     ama kazanmamıştır — doğrulayıcının son iki vakası bunu kilitliyor.
     ⚠ `wins` kaydın ARDINDAN okunuyor: `1` tek bir şeyi söyler — "bu oyun
     sunucuya düştü VE hesabın ilk galibiyeti"; çevrimdışı bitirilen oyunda
     sayı artmaz, mesaj çıkmaz (güvenli yön).
     **Port dosyaları:** `util/onboarding.dart` (enum + metinler + saf
     karar), `storage/flags_store.dart` (misafir bayrağı),
     `data/stats_api.dart` (`PlayerStats.wins` EKLENDİ — portta yoktu),
     `ui/game/game_over_modal.dart` (banner + `Text.rich` ile CTA bölmesi),
     `game_screen.dart` (iki dal) ve `live/online_game_screen.dart` (yalnız
     üye dalı — Canlı hesap gerektiriyor).
     ⚠ **Kabul edilen port farkı:** portta oyun ekranından açılabilen bir
     giriş penceresi YOK (web'de `showLoginModal`), misafir metni düz
     kalıyor — cümle aynı, parça tıklanabilir değil. Web'de buton.
     ⚠ İlk sürümde misafir cümlesi çizim tarafında İKİNCİ KEZ yazılmıştı
     (butonun iki yanına); bu depodaki en sık bayatlama biçimi. Düzeltildi:
     `firstWinGuestCta` ayrı sabit, çizim cümleyi ONDAN bölüyor ve
     doğrulayıcı "parça cümlede geçiyor mu" diye ayrıca bakıyor (geçmezse
     buton hiç çıkmaz, hiçbir test görmez).
     **Doğrulama:** `npm run verify-tutorial-script` (dokuz kutlama vakası +
     CTA içermesi) · `tutorial_parity_test.dart` (metin paritesi) ·
     `flutter analyze` temiz · **846 test yeşil** · `npm run lint` temiz.
     **Doğrulama sınırı:** gerçek `wins` sayısı ve misafir↔üye ayrımı
     cihazda DENENMEDİ — kontrol listesi `TESTING.md` §13.7.

## Parça 203 — Canlı oyunun mesaj satırı yazı ölçeğinde KESİLİYORDU; ikizi 10 gün önce düzeltilmişti

   - ✅ **Parça 203 — Canlı oyunun mesaj satırı yazı ölçeğinde KESİLİYORDU;
     ikizi 10 gün önce düzeltilmişti (12 Eylül 2026):** Kullanıcı iPhone'da
     ekran görüntüsüyle bildirdi — büyük puntoda mesajın 2. satırı
     (*"Kelimeler: ÇATAK"*) yarım görünüyor.
     **Kök sebep:** `online_game_screen.dart` mesaj satırını
     `SizedBox(height: 30)` + `maxLines: 2` + `ellipsis` ile SABİT kutuya
     koyuyordu. Ölçek 1,3'te iki satır 40 px istiyor, kutu 30 px'te
     kalıyor → kırpma. Web ikizi (`OnlineGameScreen.tsx` ve `App.tsx`)
     ikisi de `min-h-[30px]`, yani ASGARİ — orada sorun YOK ve hiç olmadı.
     ⚠ **Bu hata 2 Eylül 2026'da BİR KEZ düzeltilmişti** — aynı kutu, aynı
     30 px, aynı kullanıcı şikâyeti, ama YEREL oyun ekranında
     (`game_screen.dart` → `ConstrainedBox(minHeight: 30)`, kapı
     `message_line_test.dart`). O turda Canlı ikizi güncellenmedi. Kök
     `CLAUDE.md` bu çifti açıkça sayıyor (*"`App.tsx`'teki joker/mesaj/raf
     desenleri → `OnlineGameScreen.tsx` (ikisi deseni paylaşıyor)"*) ve
     kural bir kez daha atlandı; ders **"ikizi ara"nın düzeltmenin PARÇASI
     olduğu**, sonradan hatırlanacak bir nezaket olmadığı.
     ⚠ **Android'de de vardı** — dosya tek, `MediaQuery.textScaler` iki
     platformda da sistem ayarından geliyor (Android: Ayarlar → Ekran →
     Yazı tipi boyutu). Yalnız iOS'ta bildirilmiş olması onu iOS hatası
     yapmıyor.
     **Düzeltme:** `ConstrainedBox(minHeight: 30)`; `maxLines`/`ellipsis`
     kaldırıldı (web'de sınır yok, uzun mesaj satır sayısı kadar yer
     kaplar). Gövde zaten `SingleChildScrollView` içinde, yani büyüyen
     kutu rafı ekran dışına itmiyor.
     **Kapı:** `online_game_screen_test.dart` → *"mesaj satırı ölçekte
     kesilmez"*, ölçek 1,0 ve `kMaxTextScale`. ⚠ İki ölçüm tuzağı yaşandı:
     (1) `getRect(find.text(...))` KESİLMEYİ GÖRMEZ — sabit kutuda metnin
     rect'i de 30'a sıkışıyor (ölçüldü: kutu 30, metin 30, gerçek ihtiyaç
     40), bu yüzden ihtiyaç `TextPainter` ile ayrıca hesaplanıyor;
     (2) `TextPainter`ın stili ELLE yazılınca tema `DefaultTextStyle`inin
     satır yüksekliği kaçıyor ve ölçüm 42 ↔ 40 diye tutarsızlaşıyor —
     stil artık widget'ın kendisinden okunup `merge` ediliyor.
     Duyarlılık kanıtlandı: düzeltme geri alınınca fark +10 px ile DÜŞÜYOR.
     **Doğrulama:** `flutter analyze` temiz (tek info `main`'de de olan
     `fake_async` satırı), **845 test yeşil** (844 → 845).
     **Doğrulama sınırı:** cihazda büyük puntoyla GÖRÜLMEDİ — kontrol
     maddesi `mobile/docs/testing-ux-turlari.md` §25'te iki ekranı da
     kapsayacak şekilde güncellendi.

## Parça 202 — Sonsuz "Yükleniyor…": `catch` yetmez, TAVAN gerekiyor

   - ✅ **Parça 202 — Sonsuz "Yükleniyor…": `catch` yetmez, TAVAN gerekiyor
     (11 Eylül 2026):** Kullanıcı iPhone'da bildirdi — *"bekleyen oyuna
     tıklayınca bu ekran uzun süre asılı kalıyor. Sanıyorum internet yavaş
     veya çekmiyor."* Teşhis tarifini doğruladı ama sebebi tamamlıyor.
     **Bu semptom 14 Ağustos 2026'da bir kez düzeltilmişti** — o tur sorun
     "hata YAKALANMIYORDU" idi (rack çağrısı fırlıyor, `Promise.all`
     reddediyor, `setLoadFailed` satırına ulaşılmıyordu). Bu turun sebebi
     FARKLI: **hata hiç DOĞMUYOR.** Yavaş/asılı bağlantıda istek ne
     çözülür ne reddedilir; `try/catch` yalnızca REDDEDİLEN isteği yakalar,
     hiç bitmeyeni yakalayacak tek şey bir zaman aşımıdır.
     ⚠ **En can sıkıcı yanı: tavan İKİ TARAFTA DA ZATEN VARDI** — portta
     `_callTimeout` (20 sn), web'de `withTimeout` (20 sn). Ama yalnızca
     ARKA PLAN çağrılarına uygulanmıştı (`triggerAiTurn`,
     `checkTurnTimeout`, `setPlatform`); kullanıcının arkasında BEKLEDİĞİ
     ilk yüklemeye uygulanmamıştı. Port bu boşluğu web'den sadakatle
     kopyalamış.
     **Düzeltme:** ilk yükleme iki tarafta da tavanın altına alındı
     (`loadGame`in `Future.wait`i `.timeout(_callTimeout)`, web'in
     `Promise.all`i `withTimeout(..., 20000)`). Zaman aşımı MEVCUT catch'e
     düşüyor → `null` → "Tekrar Dene" paneli + zaten kurulu otomatik
     yeniden deneme; yani yeni bir hata yolu açılmadı, var olana kapı
     eklendi.
     **Kapı:** `live_games_test.dart` → *"20 sn sonra null döner"*.
     ⚠ `fakeAsync` ŞART — gerçek zamanla test 20 saniye sürerdi ve kimse
     20 saniyelik bir testi takıma koymaz, yani kapı ya yavaş ya hiç
     olmazdı. Test İKİ yönü de ölçüyor: 19. sn'de HENÜZ dönmemeli (erken
     dönmek yavaş ama çalışan bir bağlantıyı boşuna kesmek olurdu), 21.
     sn'de `null`. Duyarlılık kanıtlandı: `.timeout` kaldırılınca DÜŞTÜ.
     ⚠ **Kalan denetim kapatılmadı, ÖLÇÜLDÜ:** `OnlineGamesRepo`'nun 16
     gateway çağrısından yalnızca 3'ünde tavan vardı. Bu tur yalnızca ilk
     yükleme kapatıldı (bildirilen yüzey oydu ve web ikizi de aynı yerde
     değişti, parite korundu); tavansız kalanların listesi
     `docs/decisions/live-game.md` → "Sonsuz 'Yükleniyor…'".
     **Doğrulama:** `dart analyze` temiz · **844 test yeşil** ·
     `npm run lint` temiz. **Doğrulama sınırı:** gerçek yavaş ağ cihazda
     denenmedi — `TESTING.md`'ye elle madde eklendi.

## Parça 201 — Sahte "Sıra sende değil.": hamle işlenmişti, ekranda hata vardı

   - ✅ **Parça 201 — Sahte "Sıra sende değil.": hamle işlenmişti, ekranda
     hata vardı (11 Eylül 2026):** Kullanıcı iPhone'da bildirdi — taşları
     koydu, OYNA'ya bastı, ekranda ham
     `PostgrestException(message: Sıra sende değil., code: P0001, details:
     Bad Request…)` gördü; geri dönünce **hamlenin oynanmış olduğunu**
     gördü.
     **İlk adım kural gereği CANLIYDI, kod değil.** `online_game_moves`
     sorgulandı: hamlenin **TEK** satırı vardı (oyun `5ad3bc04…`, tur 28,
     +12 puan, 14:20:48Z) — yani ilk gönderim ulaşmıştı, çifte hamle yoktu.
     Semptom "sunucu reddetti" değil, "istemci başarıyı hata sandı".
     Sonra `submit_move`'un CANLI tanımı (`pg_proc.prosrc`) okundu:
     idempotency kontrolü `p_move_id` ile ve *"Sıra sende değil."*'den ÖNCE
     duruyor (satır 80 ↔ 107). **Sunucu suçsuz** — demek ki ikinci çağrı
     FARKLI bir id taşımış.
     **İki kusur.** (1) *Anahtar çağırana açık değildi:*
     `OnlineApi.submitMove` id'yi kendi içinde üretiyordu ve `moveId`
     zincirin üst halkalarında (`OnlineGamesGateway` · impl ·
     `OnlineGamesRepo`) HİÇ yoktu. Sarmalayıcının kendi taşıma-hatası
     tekrarları id'yi koruyordu; **kullanıcının elle tekrar denemesi**
     korumuyordu — yani koruma tam da gereken anda devre dışıydı.
     (2) *Ham exception dökümü ekrandaydı:* `_errorText` → `e.toString()`.
     Web ikizi bunu ZATEN soyuyordu (`api.ts` → `new Error(error.message)`),
     yani sessiz bir parite ayrışmasıydı; karar kaydı "sunucunun MESAJI
     olduğu gibi kalsın" diyor, "exception dökümü basılsın" demiyor.
     **Düzeltme.** `moveId` zincirin üç halkasına eklendi; ekran onu
     **hamleye bağlı** tutuyor (`_moveIdFor('play|<turnCount>|<placements>')`)
     ve **başarıda temizliyor** — `pass`/`exchange` de aynı kusuru
     taşıyordu, üçü birden düzeltildi. `PostgrestException` →
     `ServerRejection(message, code)` dönüşümü **veri katmanında**, UI'da
     DEĞİL: `PostgrestException` bir Supabase tipi ve bu depoda Supabase
     veri katmanında kalıyor.
     ⚠ **Temizleme kuralın İKİNCİ yarısı:** anahtar başarıdan sonra
     sıfırlanmazsa bir sonraki tur aynı id'yi taşır ve sunucu hamleyi
     "zaten işledim" deyip SESSİZCE yutar. Düzeltmenin ters yöndeki hatası
     bu olurdu; ikinci test tam bunu ölçüyor.
     **Üç kapı, üçü de duyarlılığı KANITLANARAK:** tekrar aynı id ile gider
     (`_moveIdFor` → `uuidV4()` yapıldı, test DÜŞTÜ, geri alındı) ·
     başarıdan sonra id yenilenir (ters yön) · `ServerRejection.toString()`
     yalnız mesaj (`contains('P0001')` negatif iddiası).
     ⚠ **Sahte gateway BAŞARISIZ denemeyi de kaydetmek zorunda kaldı**
     (`submitAttempts`): yalnızca başarılı çağrıları kaydeden bir sahte, iki
     denemenin id'sinin aynı olduğunu yapısal olarak gösteremez — Parça
     86'nın dersinin tekrarı.
     **Web AYNI PR'da:** `p_move_id`'yi hiç göndermiyordu (ROADMAP'te açık
     borç); artık gönderiyor ve anahtarı port ile AYNI kuralla tutuyor
     (`moveIdRef` + `moveIdFor`; `useState` DEĞİL `useRef` — değer hiçbir
     şey çizmiyor).
     **Doğrulama:** `dart analyze` temiz · **843 test yeşil** ·
     `npm run lint` temiz. **Doğrulama sınırı:** gerçek ağ koşullarında
     (yanıtı kaybolan istek) uçtan uca denenmedi; cihaz maddesi
     `mobile/docs/testing-arkadaslar-canli.md`'de hâlâ işaretsiz.
     Kayıt: `docs/decisions/live-game.md` → "Sahte 'Sıra sende değil.'".

## Parça 200 — Mağaza kareleri: pencereler artık OYUN EKRANININ ÜSTÜNDE + kareler CI'dan ÖNCE yerelde görülebiliyor

   - ✅ **Parça 200 — Mağaza kareleri: pencereler artık OYUN EKRANININ
     ÜSTÜNDE + kareler CI'dan ÖNCE yerelde görülebiliyor (11 Eylül 2026,
     App Store FAZ C 24.5):** Kullanıcı Parça 199'un taze setine gözle
     baktı ve reddetti: *"Tüm modal ekranları (skor kart, k-lig tablosu,
     vb) normal ekran görüntüsünde olmalı. Yani arka planda oyun açıkken
     mesela."* 04 (skor kartı), 06 (nasıl oynanır) ve 07 (k-lig) pencereyi
     **boş bir `Scaffold` üstünde** çiziyordu — mağaza karesi bağlamsız bir
     pencere gösteriyordu. Üçü de artık oyun ekranını kurup pencereyi
     ÜRETİMİN kendi yardımcısıyla (`showScoreCard` · `showHelpModal` ·
     `showLeaderboard`) onun üstünde açıyor; 05 baştan beri böyleydi.
     ⚠ Yan kazanç ölçüldü: karartma tüm ekranı kapladığından bu üç karede
     Parça 199'un *"%9,6 beyaz kalıyor"* ölçümü konu dışı kaldı — ölü alan
     yalnızca pencere açılmayan karelerde (01 · 02 · 03) duruyor ve orada
     uygulamanın gerçek hâli.
     **İkinci ve asıl iş — geri besleme turu kısaldı.** Kullanıcı isteği
     birebir: *"Bu görselleri önce resim olarak yap bana göster ondan sonra
     ok ise üretime gönderelim. Böyle kaç defa git gel oldu. Canım sıkıldı
     artık."* Gerekçe ölçülü: DEBUG bandı, alfa kanalı ve "pencere boşlukta"
     arızalarının ÜÇÜ de ancak bir macOS koşusu (~14 dk) + artefakt indirme
     + insan gözü turuyla bulunmuştu, üstelik ajan artefaktı indiremiyor.
     Ortak sahne kurulumu `integration_test/store_frames.dart`'a çıkarıldı
     (⚠ `_test.dart` DEĞİL — koşucu toplamasın diye) ve
     `test/store_frames_preview_test.dart` onu import ederek AYNI yedi
     kareyi **Linux'ta `flutter test` içinde ~7 saniyede** çiziyor
     (`npm run preview-store-frames` → `build/frame-preview/*.png`, repoya
     girmez). İki dosya aynı kurulumu paylaştığı için ayrışamazlar.
     ⚠ **Önizleme mağaza karesi DEĞİL, iki bilinen fark var:** Material
     Icons yüklenmiyor (✕ ve madde imleri boş kutu □ çıkar) ve `sqflite`
     yok (05'in anlam metni elle verilmiş bir `MeaningEntry`'den gelir).
     Bu yüzden kapı DEĞİŞMEDİ — mağazaya giden set hâlâ CI'ınki ve hâlâ bir
     insan gözüyle açılmak zorunda (Parça 199'un DEBUG bandı dersi).
     Önizlemenin işi yalnızca **kompozisyonu** CI'dan önce karara bağlamak.
     Kapı: `KARE_ONIZLEME=1` ortam değişkeni — normal `flutter test`
     koşusunda test atlanıyor (CI'da PNG üretmenin anlamı yok, ölçüldü).
     Kayıt: `marketing/app-store/console-formlari.md` §13.

## Parça 199 — Mağaza kareleri: başlık şeridi, 7. kare ve ALFA ARIZASI

   - ✅ **Parça 199 — Mağaza kareleri: başlık şeridi, 7. kare ve ALFA
     ARIZASI (11 Eylül 2026, App Store FAZ C 24.5):** Kompozisyon kararı
     verildi (kullanıcı): kareler **başlıklı** çıkıyor ve **7. kare**
     (k-lig sıralaması) eklendi. Şerit `MaterialApp.builder` ile Flutter
     ağacının İÇİNDE çiziliyor — uygulama `Expanded` altında biraz daha
     kısa bir görünüm alanında gerçekten render ediliyor, hiçbir içerik
     örtülmüyor ve hiçbir arayüz öğesi taklit edilmiyor. Böylece son işlem
     (ImageMagick/`sharp`) gerekmiyor, kare yine cihazın fiziksel
     pikselinde çıkıyor ve iş akışının ölçüm adımı değişmeden geçiyor.
     `builder` Navigator'ın üstünü sardığı için dialog kareleri (05'in
     anlam penceresi) da kendiliğinden şeridin üstünde kalıyor.
     **Ölçüm:** yalnızca genişliğe oranlanan punto iPad'de şeridi
     yüksekliğin %11,6'sına çıkarıyordu (iPad iPhone'a göre çok daha geniş
     ama aynı oranda uzun değil); yükseklik tavanıyla iPhone %7,1 / iPad
     %9,0 ve yedi başlığın yedisi tek satıra sığıyor (gerçek
     `SpaceGrotesk-Bold` metrikleriyle ölçüldü).
     **ASIL BULGU — alfa.** İş akışına eklenen `sips -g hasAlpha` ölçümü
     yedi karenin yedisinde de `yes` dedi: Flutter'ın ekran görüntüsü yolu
     RGBA üretiyor, App Store Connect ise ekran görüntüsünde saydamlık
     kabul etmiyor. Yani kareler ölçü olarak doğru olmalarına rağmen
     YÜKLENEMEZDİ ve arıza ancak Console'da, zincirin en sonunda
     görünecekti. Düzeltme sürücüde: `test_driver/png_flatten.dart` kareyi
     opak beyaz zemine kompozit edip RGB olarak yazıyor (`sips` alfa
     kanalını kaldıramıyor; JPEG'e gidip dönmek metni bozardı). Kapı İKİ
     katmanlı: `test/png_flatten_test.dart` dönüşümü Linux'ta saniyeler
     içinde, iş akışındaki `hasAlpha != no` ise gerçek çıktıyı macOS'ta
     doğruluyor.
     **İki içerik düzeltmesi (ikisi de kullanıcı yakaladı):** 4. karenin
     "en uzun kelime"si `KELİMELİK`ti — rakip bir Türkçe kelime oyununun
     adı, vitrinde *"en uzun kelimem"* diye duruyordu (→ `ÇALIŞKAN`); ve
     karelerdeki oyuncu adı `Ironman`dı — hem başkasının tescilli markası
     hem bu projede gerçek bir hesabın takma adı (→ `Ege`). Ders kayda
     geçti: sahte veri uydururken elenecekler listesi ÜÇ başlıklı —
     gerçek kişi/e-posta · gerçek arkadaş adı · **başka bir marka**.
     Sözcüğü "kelime oyunu" çağrışımından seçmek tam da bu tuzağa
     götürüyor.
     **Üçüncü boşluk:** ölçüm adımı `build/screenshots/*.png` üzerinde
     dönüyordu, yani üretilmeyen bir kare hiç bakılmadan geçiyordu — bir
     `testWidgets` düşse koşu YEŞİL kalırdı (adımın kendi yorumu bunun
     kapsandığını iddia ediyordu). `KARE_SAYISI` ile önce sayım yapılıyor.
     **Doğrulama:** `flutter analyze` temiz, **838 test** yeşil,
     `ios-screenshots.yml` koşusu yeşil. **Doğrulama sınırı:** karelerin
     KOMPOZİSYONU gözle görülmedi — ajan artefaktı indiremiyor (MCP'de araç
     yok; API'nin indirme ucu `blob.core.windows.net`e yönlendiriyor ve
     oturumun çıkış vekili onu reddediyor). Şerit oranları sayıyla
     doğrulandı, göze nasıl göründüğü kullanıcının onayında.

## Parça 198 — DAR EKRAN (375 pt) GERÇEK BİR HEDEF: tanıtım rozetleri ve Setup'ın birincil butonu

   - ✅ **Parça 198 — DAR EKRAN (375 pt) GERÇEK BİR HEDEF: tanıtım
     rozetleri ve Setup'ın birincil butonu (10 Eylül 2026, iPhone/TestFlight):**
     Kullanıcı iki şey bildirdi — *"tanıtım ilk slaytta X2/X3 legend'lar 2
     satıra çıktığı için yazı alta kaymış"* ve *"setup tarafında oyna butonu
     ekran dışında kalıyor"*. İlk hipotez ("sistem yazı boyutu büyütülmüş")
     ekran görüntüleriyle ÇÜRÜDÜ: hem iPhone hem iPad varsayılan Dynamic
     Type'taydı.

     **Ölçüm teşhisi verdi** (gerçek fontlarla widget testi): rozetler
     375 pt'de ×1,0'da bile alt alta düşüyor, 390/393 pt'de düşmüyor;
     393 pt'de ×1,15'te düşüyor. Setup'ta gerçek güvenli alan paylarıyla
     (üst 59 · alt 34) `OYUNU BAŞLAT` 375 pt ×1,0'da 769–786 → görünür alt
     sınır 778, yani **varsayılan ayarlarla kesik**. Yani kırılmanın kaynağı
     yazı ölçeği değil GENİŞLİK; 375 pt de egzotik değil: iPhone SE/mini ve
     **Display Zoom açık her iPhone** oraya düşüyor.

     **İki düzeltme:** (1) rozetlerin `Wrap`ı `FittedBox(scaleDown)` içine
     alındı — sarmak yerine satırı küçültüyor, küçültme ×1,3'te ~0,76 olup
     çarpım bugünkü ×1,0 render'ına eşit çıkıyor, yani okunaklılık
     düşmüyor. (2) `OYUNU BAŞLAT`/`VAZGEÇ` satırı kaydırılan gövdeden
     çıkarılıp `Scaffold.bottomNavigationBar`a yapıştırıldı (kullanıcı
     kararı: *"A yap"*). Elenen alternatif: dar ekranda ZORLUK açıklamasını
     gizlemek — bir eşik oyunu, bir sonraki uzayan içerikte hata geri gelir.

     ⚠ **İki tuzak yaşandı:** (a) `Center` gevşek kısıt altında TÜM
     yüksekliği kaplıyor — çubuk bütün ekranı yiyip gövdeyi ezdi, testler
     dokunuşların çubuğa düşmesiyle yakaladı; çözüm `heightFactor: 1`.
     (b) Buton taşınınca "kutu butona yapışmasın" iddiası anlamını
     yitirdi (kutu artık butonun ÜSTÜNDE) — iddia SİLİNMEDİ, yapışık
     çubuğun kendi değişmezine çevrildi: *çubuk kaydırılan içeriğin sonunu
     kalıcı olarak gizlememeli*.

     **Görmeyen testlerin sebebi tek bir sayıydı:** ikisi de tek bir boyda
     koşuyordu (420×900/950) ve güvenli alan payı hiç modellenmemişti.
     Artık `intro_screen_test` 375@1,0 · 375@1,3'ü, `setup_screen_test`
     375@1,0 · 375@1,3 · 393@1,3'ü gerçek çentik/gösterge paylarıyla
     ölçüyor. Doğrulama: `dart analyze` temiz, **835 test yeşil**.

## Parça 197 — HİÇ OYNANMAMIŞ OYUN ARTIK PORTTA DA HİÇ YAZILMIYOR

   - ✅ **Parça 197 — HİÇ OYNANMAMIŞ OYUN ARTIK PORTTA DA HİÇ
     YAZILMIYOR (10 Eylül 2026; ilk TestFlight turunda kullanıcı gördü):**
     Cihaz turu (1.0.9/620, `Derleme 46664f6`) temiz geçti; tek gözlem şuydu:
     *"Login olup YZ'ye döndüğümde tanıtım turundan sonra hamle yapılmamış
     oyun bekleyen oyunlarda duruyordu. Sonra pat diye ekrandan silindi."*

     **Teşhis — web'de 31 Ağustos 2026'da DEĞİŞEN bir kural porta hiç
     işlenmemişti.** Web o gün autosave'in ÖNÜNE tek bir kapı koydu
     (`App.tsx`: `if (state.turnCount < 2) return;`) ve gerekçesini yazdı:
     eşiği yalnızca çıkışta uygulamak *telafi edicidir*, yani TEK bir çıkış
     yolunu kapatır. Port ise o günden önceki tasarımı taşıyordu —
     `CloudGameSession._onChange` / `GameSession._onChange` koşulsuz
     yazıyor, `end()` telafi ediyordu. Kod yorumu bunu açıkça yanlış
     biliyordu: *"turnCount eşiği YOK — web'de de autosave koşulsuz yazar"*.

     **Görünen şey buydu:** oyun 600 ms debounce dolunca
     `local_game_saves`e yazıldı (satır listede belirdi), Setup'a dönerken
     `end()` sildi (satır kayboldu). **Asıl risk temiz çıkışta değil:**
     iOS uygulamayı arka planda öldürürse `end()` hiç çalışmaz ve satır
     bulutta kalır — `local_game_saves` cihazlar arası olduğundan web dahil
     her yüzeyde hayalet bir "Devam Eden Oyun" olarak 7 gün. Haksız -2 YOK
     (süpürme yalnızca `turnCount>=2`'yi cezalandırıyor).

     **Düzeltme:** iki `_onChange`e de `if (s.turnCount < 2) return;`
     (satır id'si de artık ancak ilk gerçek değişimde üretilir);
     `end()`teki silme dalı DURUYOR — düzeltmeden önce yazılmış satırlar
     için hâlâ gerekli.

     **Testler eski davranışı kodluyordu, sekizi birden düştü** — yani kapı
     duyarlı: `cloud_save_test` (helper `newPlayState` artık GERÇEKTEN
     başlamış oyun üretiyor), `local_game_repo_test`, `setup_cloud_test`.
     Yeni iddialar eskisinin tersi: kill yolunda (`detach()`, `end()` YOK)
     ne satır ne terk olayı kalıyor; Setup'ta satır bir an bile görünmüyor.
     Doğrulama: `dart analyze` temiz + tam takım yeşil.

## Parça 196 — iPad MANZARA: ölçüldü, karar verildi, kapı Linux'a indi (9-10 Eylül 2026; arşiv §25)

   - ✅ **Parça 196 — iPad MANZARA: ölçüldü, karar verildi, kapı Linux'a
     indi (9-10 Eylül 2026; arşiv §25):** Apple bundle'ı 90474 ile
     reddedince `Info.plist` iPad için DÖRT yönelimi bildirmek zorunda kaldı
     (#501), yani uygulama iPad'de artık döndürülebilir ve `main.dart`in
     portre kilidi orada FİİLEN ÖLÜ. Manzara hiç bakılmamış bir yüzeydi.
     - **DENENDİ ve ELENDİ — gerçek simülatörde ölçüm.** 24.5'in kare boru
       hattı zaten gerçek bir `iPad Pro 13"` simülatörü koşturduğu için
       ölçüm oraya bindirildi (`ios-screenshots.yml`e ikinci iş +
       `integration_test/ipad_landscape_test.dart`). **Simülatör DÖNMEDİ**
       ve sebebini iOS'un kendisi söyledi:
       `UISceneErrorDomain Code=101 "The current windowing mode does not
       allow for programmatic changes to interface orientation."`
       Yani çoklu göreve açık bir iPad uygulamasında
       `setPreferredOrientations` **İKİ YÖNDE DE** geçersiz — §25 bunun
       yalnızca portre yönünü yazıyordu, artık iki yönü de kanıtlı ve
       ALINTILANABİLİR bir hata koduyla.
     - **Sonucu: iş SİLİNDİ.** Manzara metriklerini kurabilen tek şey
       `tester.view.physicalSize` override'ı, o da platformdan bağımsız —
       yani 14 dakikalık bir macOS işi hiçbir şey eklemiyordu. Kapı
       `mobile/app/test/ipad_layout_test.dart`e indi: 9 test, **4 saniye**,
       her push'ta koşuyor. Çekim sahnesinin ortak dosyaya çıkarılması da
       geri alındı — ikinci tüketici kalmayınca soyutlama gereksizdi;
       `store_screenshots_test.dart` bayt bayt eski (yeşil) hâline döndü.
     - ⚠ **İKİ TURLUK DERS — bir ölçü aleti kendi bulgusuyla düşmemeli.**
       İlk sürüm dönüşü bir `expect` ile zorunlu kılmıştı: koşu #6'da altı
       testin altısı da o satırda düştü ve bulgunun GERİ KALANINI (kareler,
       taşma raporu, kutu ölçüleri) beraberinde götürdü. Dönüş raporlamaya
       çevrilince (koşu #7) ölçüm baştan sona koştu ve iOS'un hata satırı
       ancak o zaman görüldü.
     - **KARAR (kullanıcı, arşiv §25): manzaraya özgü düzen YAPILMAYACAK.**
       Sözleri birebir: *"Eğer Apple açısından sıkıntı yoksa bazı ekran
       tiplerinde alt kısımda boşluk kalması ok. Sonuçta her ekran tipine
       göre ekran design etmek çok maliyetli bir iş olur ve riskli olur."*
       Koşulu varsayılmadı, Apple'ın yazılı kuralı okundu: 2.4.1 bugün
       yalnızca *"iPhone apps should run on iPad whenever possible"* diyor,
       letterboxing/"ekranı tam kullan" yasağı YOK; 2.3.3 ekran
       görüntüsünden yalnızca "kullanımda göstersin" istiyor.
     - **Kapının ne SORDUĞU karardan türüyor:** *"iyi mi?"* değil
       *"kırılmıyor mu?"*. Boşluk ölçülmez (bilinçli kabul); ölçülen üç şey
       taşma · tahta/raf ekranın içinde · `OYNA`/`PAS GEÇ`/`OYUNU BAŞLAT`
       erişilebilir. Üç ölçü: portre 1032×1376 · manzara 1376×1032 · Split
       View 458×1032. **Duyarlılığı kanıtlandı** (dar pencere geçici olarak
       200×320'ye çekildi: hem tahta hem `OYUNU BAŞLAT` yakalandı).
     - ⚠ **Yan gözlem — kare boru hattında İLK takılma:** koşu #7'de
       `iphone-6.9` işi "Kareleri üret" adımında ~6 saat asılı kalıp
       GitHub'ın iş tavanına takıldı (koşu "cancelled" göründü). Aynı dosya
       koşu #6'da geçmişti ve `ipad-13` bu koşuda da geçti — yani altyapı
       takılması, kod değil. Tekrarlarsa bir zaman aşımı (`timeout-minutes`)
       eklenmeli; tek vakada eklenmedi.

## Parça 195 — tanıtımın tarayıcı turu: karşılama penceresi + balon hizası/tipografisi

   - ✅ **Parça 195 — tanıtımın tarayıcı turu: karşılama penceresi + balon
     hizası/tipografisi (7 Eylül 2026 akşamı; web + port AYNI PR):**
     kullanıcı Pages derlemesini denedi, üç madde bildirdi.
     - **HATA (port): balon yazısı sola yapışıyordu.** Kök sebep bir Flutter
       değişmezi: `Stack` konumsuz çocuğuna GEVŞEK kısıt verir → `Column`un
       çapraz ekseni "en geniş çocuk" kadar kalır → `crossAxisAlignment`
       görünür iş yapmaz → kutu `topStart`a, yani SOLA düşer. Kuyruk kendi
       `Positioned`ıyla doğru yerdeydi, hata bu yüzden "ok doğru, yazı
       solda" görünüyordu. Düzeltme: `Column`u
       `SizedBox(width: double.infinity)` ile sarmak. **Web'de yoktu.**
       ⚠ Hata Parça 194'te zoom balonunun geometrisi genelleştirilirken
       girdi: eski `_zoomHintBubble`ın `Column`u doğrudan
       `Positioned(left:0,right:0)` içindeydi (TIGHT genişlik → hiza
       çalışıyordu), ortak `_coachBubble` onu bir `Stack`e aldı ve kısıt
       sessizce gevşedi. **Ders: bir widget'ı `Stack`e taşımak çocuğun
       kısıtlarını değiştirir; hizalama o taşımada sessizce ölür.**
     - **Regresyon kilidi ÖLÇÜYOR, bakmıyor:** `tutorial_game_test` →
       "balon hizası" orta banttaki balonun merkezini tahtanın merkeziyle
       (<2 px), kenar sütundakini sağ yarıyla ve kuyruğun balonun yatay
       aralığında kaldığını sınıyor. Duyarlılık kanıtlandı: düzeltme geri
       alınınca sapma **156 px**.
     - **ÜRÜN: karşılama penceresi.** *"Setup'dan hemen oynaya basınca
       kendini oyunda sanıyor"* — tanıtım ekranı gerçek oyuna birebir
       benziyor. Tanıtım açılırken tek pencere: "Kelimeki Tanıtım Turu" +
       "Yaklaşık 1 dk sürecek…" + "Devam". Kapının parçası DEĞİL, kendi
       bayrağı YOK (tanıtım zaten bir kere gösteriliyor). Metinde tek
       düzeltme `hoşgeldiniz` → `hoş geldiniz`.
     - **Tipografi:** punto `clamp(9,2.4vw,13)` → `clamp(11,3.2vw,16)`;
       genişlik kapağı tahta balonunda %96 → %72, raf balonunda 72vw → 58vw
       (uzun cümleler iki satıra kırılsın diye — ikisi BİRLİKTE ayarlanır).
       Raf balonu ortalandı; OYNA balonu sağda kaldı (butonu işaret ediyor).
       Tahta balonunun üçte-bir kuralı korundu: kenar sütunda kuyruk ancak
       öyle balonun altında kalıyor.
     - **`verify-tutorial-script` genişletildi:** balon iki satıra
       kırıldığından örtüşme kontrolü İKİ değil ÜÇ komşu satıra bakıyor;
       dört sahne de geçiyor.
     - **Testler:** `tutorial_parity_test` +2 (karşılama metinleri; punto ve
       genişlik kapağı iki tarafta aynı sayı), `tutorial_game_test` +1 hiza
       + tüm testler pencereyi geçiyor, `setup_screen_test` kapı testi de.
       Web: `smoke.spec.ts` + `gameOverFixture.tanitimiAtla` pencereyi
       kapatıyor (71/71 yeşil).
     - **İKİNCİ TUR (aynı akşam, kullanıcı web önizlemesini denedi):**
       *"Oyna balonunun oku Oyna butonunu göstermiyor"* — WEB'E ÖZGÜ tuzak:
       `Balon` kabı `items-center`, çağıran `items-end` veriyordu; Tailwind'de
       kazananı sınıf dizesi DEĞİL üretilen CSS sırası belirler, yani
       `items-end` sessizce yutulup kuyruk balonun ortasında kalıyordu. Hiza
       artık `style` (prop: `hiza`), kuyruk kenardan 12 px içeride (portun
       `_Balon`ıyla aynı). **Ders: bir düzen kararı hem kabın sınıfından hem
       çağıranın sınıfından geliyorsa satır içi stile taşı.** Kilit ölçüyor:
       `smoke.spec.ts` kuyruğun merkezinin OYNA butonunun x aralığında
       kaldığını iddia ediyor; hiza bozulunca düşüyor (kanıtlandı).
       Ayrıca zoom ipucu ve "Buradan başla" balonları da aynı puntoya
       (`clamp(11,3.2vw,16)`) çekildi — ekrandaki ÜÇ balon tek ölçüde,
       `tutorial_parity_test` bunu değişmez olarak kilitliyor.
     - **ÜÇÜNCÜ TUR — metin (aynı akşam):** vergi penceresinin notu
       *"Rakibin bölgesine değen veya giren bir hamle yaparsan vergisini
       ödersin."*, 2. sahnenin balonu *"Kelime kurdukça bölgeni
       büyütürsün."* — ikisi de terimi `sınır`dan `bölge`ye çekiyor
       (`Landing.tsx`/`intro_screen.dart`teki cümleyle aynı kalıp).
       Kullanıcının `bölgeni` biçimi geçişli fiil istediğinden `büyür` →
       `büyütürsün`. Parite testinin nota bakan iddiası cümlenin İLK
       KELİMELERİNE çapalıydı (metin değişince sessizce kırılırdı); artık
       port sabitinin web dosyasında geçtiğini doğruluyor. Aynı sahnenin
       SONUÇ satırı da çekildi (`+15 puan — bölgen köşenin dışına taştı.`):
       balon "bölge" derken bir sonraki satırın "sınır" demesi tek sahnede
       iki terim olurdu.
     - **DÖRDÜNCÜ TUR (aynı akşam):** raf balonu mesaj şeridinin üstüne
       biniyordu (*"mesajlar görünmüyor… kaydırsak iyi olur"*). Çözüm
       yapıda: `Stack`/`relative` artık raf satırında değil, MESAJ ŞERİDİNİ
       DE kapsayan sarmalayıcıda — balon `bottom-full` ile ikisinin birden
       üstüne taşıyor. Sabit bir "şu kadar yukarı kaydır" YAZILMADI (şerit
       `min-h` ile büyüyebilir; magic number bir gün sessizce yanlış olur).
       Portta dolgular birleşti: (12,4,12,0) + (12,6,12,12) → (12,4,12,12)
       + 6 px `SizedBox`, boşluklar birebir aynı. Kilit iki tarafta da
       ÖLÇÜYOR (kutular çakışmamalı); port testi balon eski yerine konunca
       565 > 545 ile düştü.
     - **Doğrulama sınırı:** cihazda koşulmadı; punto/satır kırılması ve
       balonun hedefi örtmemesi gözle `mobile/TESTING.md` §1.9'da.

## Parça 194 — "Oynayarak öğren" tanıtımının port ikizi (Onboarding Faz 4, 7 Eylül 2026; web `TutorialGame.tsx` +

   - ✅ **Parça 194 — "Oynayarak öğren" tanıtımının port ikizi (Onboarding
     Faz 4, 7 Eylül 2026; web `TutorialGame.tsx` + `tutorialScript.ts` +
     `utils/onboarding.ts`in portu):** kullanıcı APK'yı indirip tanıtımı
     göremedi — hata değildi, port kodu hiç taşımıyordu (web Faz 1 aynı gün
     canlıya çıkmıştı, PR #483).
     - **Ne yapıldı:** `ui/tutorial/tutorial_script.dart` (dört sahne, torba
       sırası, başlangıç durumu — `StartAction`sız, DOĞRUDAN kurulup
       `GameController.restore` ile yüklenir; motora action/alan EKLENMEDİ),
       `ui/tutorial/tutorial_game.dart` (ekran: raylar, senaryolu rakip,
       vergi onayı, kapanış kartı; kendi controller'ı — `GameSession`/
       `CloudGameSession`/`logStart`/k-lig ÇALIŞMAZ), `util/onboarding.dart`
       (`shouldShowTutorial`, dört sinyal, `tutorialLaunchAt` web ile AYNI
       tarih — port için yeniden tarihlenmedi, bilinçli), `FlagsStore.
       seenTutorial`/`markTutorialSeen` (eski `seenQuickstart` salt okunur
       miras; yazıcısı kaldırıldı — portta zaten hiç yazılmıyordu),
       `BoardWidget.targets`/`coach` + `RackWidget.highlight`, Setup'ta kapı
       (`_tanitimGosterilsinMi` → `_runTutorial`; işaret AÇILIRKEN konur).
     - **Zoom balonu geometrisi GENELLEŞTİRİLDİ, üçüncü geometri yazılmadı:**
       `_zoomHintBubble` artık `_coachBubble`ı çağırıyor (çapa 6,6 · `ust`
       · %78 · 10/7 dolgu); tanıtım balonu aynı fonksiyonu %96 ve 9/6 ile.
       Kuyruk çapanın sütununda, yatay hiza sütuna göre (sol/sağ üçte bir →
       yaslı, orta → ortalı) — web `Board.tsx`in `coach` bloğu.
     - **Sürükleme hissi tekilleşti (devir notu tuzak 5):** sabitler
       `game_screen`+`online_game_screen`de İKİ kopyaydı; tanıtım üçüncüyü
       gerektirince `ui/game/drag_feel.dart`a çıkarıldı (web `dragFeel.ts`
       ile aynı gün, aynı gerekçe). Hayalet ölçüsü/ölçeği de oradan.
       `layout_parity_test` değeri tek Dart kaynağından okuyor, üç ekranda
       `dragThresholdFor(e.kind)` kullanımını arıyor, yerel kopyayı
       yasaklıyor; `kTapSlopOnRelease`/`kDragLift` web ile sayı sayı eşit.
     - **Torba yönü DOĞRULANDI (tuzak 2):** `bag.dart` `removeLast` ile
       çeker (web `pop`) — torba `[dolgu…, çekilme sırası TERS]` kuruluyor;
       `tutorial_script_test` ilk dört çekilişi `tutorialDrawOrder` ile
       karşılaştırıyor.
     - **Hesap yaşı sinyali:** web `profile.created_at` okuyor; portta
       `KProfile` bu alanı taşımıyor ve profil önbelleği de yok — Supabase
       oturumunun `User.createdAt`i kullanıldı (aynı an: profil satırı
       kayıtta açılıyor). Profil sonradan açılmışsa port daha "eski" görür
       → GÖSTERMEZ; kapının varsayılan yönü, kabul edildi.
     - **Testler:** `tutorial_script_test` (senaryo GERÇEK motorda — web
       `verify-tutorial-script`in dokuz kontrolü + kapı tablosunun yedi
       vakası + torba yönü), `tutorial_parity_test` (web KAYNAĞINI okur:
       dört sahnenin id/say/bubble/hamle/done/not'u, kapanış, adlar,
       DRAW_ORDER/BAG_FILLER/START_RACKS, üç süre, beş balon/mesaj metni,
       vergi notu, kapı tarihi, TutorialGateInput alan sayısı — bulamazsa
       DÜŞER), `tutorial_game_test` (dört sahne dokunarak: puan metinleri,
       vergi penceresinde 58/19, kapanış → `onFinish`; sürükleme: taş
       parmağın 30 px üstünden iner, yanlış kare rafa döner, vurgusuz taş
       sürüklenemez, konan taşa dokunuş geri alır; raylar sessiz; ATLA),
       `setup_screen_test` (+4: tertemiz depoda misafir → tanıtım + bayrak
       açılırken; görmüş depo → doğrudan oyun; eski hesap → açılmaz; yeni
       hesap → hesap adıyla açılır). Depo YOKSA kapı kapalı — öteki Setup
       testleri değişmedi.
     - **Bulunan ders (testte):** vurgusuz raf taşına dokunmak SEÇİMİ
       DEĞİŞTİRMEZ (pointerDown erken döner) — yani önceki seçim durur ve
       hedef kareye o iner. Web'de de böyle (`onSelect` vurgusuzu yok
       sayar); ilk test iddiası bunu "kare kabul etmez" sanıp düştü, iddia
       davranışa çekildi (davranış doğru: ray "yanlış taşı seçtirmez",
       "seçimi silmez").
     - **Doğrulama sınırı:** cihazda koşulmadı — süre (60-90 sn hedefi),
       balonun %200 yazı ölçeğinde kırpılmaması ve gerçek parmakla
       sürükleme hissi `mobile/TESTING.md` §1.9'da. Web'in duman testi
       hayalet tık için 350 ms bekliyor; Flutter'da compat click YOK,
       tanıtımda `swallowNextClick` eşi de yok (gerekmiyor).
     - **`mobile/` DIŞINDA da dosya değişti:** kök `CLAUDE.md` ("İlk Oyun"
       + etki tablosu), `README.md`, `ROADMAP.md` §24 (Faz 4 kapandı),
       `docs/decisions/onboarding.md` (Faz 4 kaydı). Web kaynak kodu
       DEĞİŞMEDİ; parite testi `src/**` okuduğu için `web-ci.yml`in mevcut
       `paths` listesi zaten kapsıyor.

## Parça 193 — puan satırı AVATAR HİZASINA oturdu + yardım metninin zorluk cümlesi

   - ✅ **Parça 193 — puan satırı AVATAR HİZASINA oturdu + yardım metninin
     zorluk cümlesi (6 Eylül 2026, kullanıcı iki bildirim; web + port aynı
     PR):** *"Puanlar avatarların tam altına gelmiyor. Özellikle 4 kişilik
     oyunda. Tire olmasa acaba nasıl olurdu?"*
     - **Teşhis (ölçüm, yama değil):** Parça 192'nin satırı tek bir DİZEYDİ
       (`238 - 179 - 103 - 87`). Avatarlar 6 px BİNİYOR (26 px çap → adım
       20 px), akan metin ise kendi harf genişliğiyle ilerler — iki ritim 4
       koltukta tamamen ayrışıyor. Yani sorun punto/boşluk ayarı değil,
       yapısaldı; kullanıcıya üç seçenek (mevcut · tiresiz · hizalı) gerçek
       kart stilleriyle çizilip ekran görüntüsüyle sunuldu, kullanıcı
       **"C hizalı"** dedi.
     - **Çözüm:** `AvatarScoreRow` (web `PlayerAvatarRow.tsx` · port
       `ui/game/player_avatar_row.dart`) — her puan `adım` eninde kendi
       hücresinde, satır `binişme/2` kadar kaydırılmış; cebiri
       `util/score_line.dart` ↔ `utils/scoreLine.ts` (`scoreCellWidth`,
       `scoreRowOffset`). Hiza gelince AYIRICI TİRE düştü. Binişme artık iki
       tarafta da adı olan bir sabit (`kAvatarRowOverlap` /
       `AVATAR_ROW_OVERLAP`); web'de `-space-x-1.5` sınıfının içinde gizli
       kalsaydı biri değişince hiza sessizce kayardı.
     - ⚠ **`ScaledCell` DEĞİL, sabit en + `FittedBox` — kuralın bilinçli
       istisnası:** `ScaledCell` kutuyu yazı ölçeğiyle büyütür, oysa
       AVATARLAR ölçekle büyümüyor; hücre büyüseydi hiza tam da tavanda
       kayardı. Kuralın amacı (sarma/taşma yok) `FittedBox(scaleDown)` ile
       karşılanıyor. `score_line_test` iddiayı ölçek 1,0 VE `kMaxTextScale`
       için ayrı ayrı koşuyor.
     - **Testler:** `score_line_test.dart` yeniden yazıldı — geometri cebiri
       + 4 kişilik/üç haneli en kötü hâlde her puanın merkezi kendi
       avatarının merkezinde (<0,5 px) ve komşusuna değmiyor. ⚠
       `share_recent_test`in DÖRT testi düştü ve bu GERÇEK bir uyarıydı:
       aynı sayı artık satırda iki kez var (sağdaki "kendi skorun" +
       hizalı puan). Bulucular gevşetilmedi, `ScaledCell`e daraltıldı
       (`sagSutunMetni`) — sağ sütun hizasını ölçen test yanlış widget'ı
       ölçmeye devam etseydi sessizce anlamsızlaşırdı.
     - **Yardım metni:** zorluk paragrafının son cümlesi kullanıcının
       yazdığı biçime çekildi ("4 kişilik oyunda; Kolay'da birinci +1 k-lig
       puanı alır, ikinci puan almaz; Zor'da birinci +4, ikinci +2 k-lig
       puanı kazanır."), web + port BİREBİR (`ai_level_parity_test` zaten
       paragrafı karşılaştırıyor — ikisinden biri unutulsaydı düşerdi).
     - **Doğrulama:** `flutter test` tam takım **795 yeşil**, `dart analyze`
       temiz; web `tsc` + `vite build` temiz, Playwright **67 yeşil**.
       Ayrıca GERÇEK uygulamada uçtan uca doğrulandı (Chromium, 4 kişilik
       YZ oyunu oynanıp Setup'a dönüldü): kart `0 36 43 45` puanlarını dört
       avatarın altında hizalı çizdi.

## Parça 192 — kart altı PUAN SATIRI + "X açtı" kalktı + Son Oynananlar'da tarih üste

   - ✅ **Parça 192 — kart altı PUAN SATIRI + "X açtı" kalktı + Son
     Oynananlar'da tarih üste (6 Eylül 2026, kullanıcı isteği; web + port
     aynı PR):** *"Canlı ve YZ bekleyen oyunlarda avatarların altına
     kişilerin o anki puanlarını yazalım. Sayılar çok yakınsa araya tire
     koyalım. Ironman açtı kalksın … Font kalan süre ile aynı olsun. Son
     oynananlarda da aynı şekilde bitiş puanlarını koy. Oradaki tarihi
     avatarların üstüne koy."*
     - **Tek kaynak metin:** `util/score_line.dart` ↔ web `scoreLine.ts`
       — koltuk/snapshot sırasıyla `join(' - ')`. Sıra AVATAR sırası (rank
       değil): N'inci sayı N'inci yüzün altında. Ayırıcı her zaman tire
       (boşluk "45 38"i tek sayı gibi okutuyor).
     - **Veri:** Canlı puanları `online_game_states.players[].score`tan;
       `gateway.deadlines` seçimine `players` eklendi (üçüncü bir istek
       açılmadı), `OnlineGamesSnapshot.scores` (4. pozisyonel, varsayılan
       boş — fake gateway'ler değişmedi), `scoresFromPlayersJson` bozuk
       elemanı 0 sayar (web `typeof p.score === 'number'` ikizi). YZ kartı
       `state.players`, Son Oynananlar `entry.players` snapshot'ından.
     - **Düzen:** `_SavedGameRow._solBlok` Row → Column (üst satır avatar +
       rozet, altında puan); `_GameRow` "X açtı" Text'i puan satırıyla yer
       değiştirdi (kurucu zaten `slots[0]`, ilk avatar); `_RecentRow` sol
       sütun tarih(+rozet) → avatar → puan. Stil üçünde de
       `devamEdenSureStil(_muted)` (kullanıcı: "font kalan süre ile aynı").
     - **Testler:** `score_line_test.dart` (metin sözleşmesi + JSON ayrıştırma
       + Son Oynananlar dikey sırası), `live_games_test` "Devam Edenler kartı"
       (puan avatar altında, süre puanın altında, `açtı` yok),
       `setup_screen_test` "DEVAM EDEN OYUN" (`^0 - \d+$` sol alanın içinde,
       aynı dikey sıra) — kartı açan test artık `ValueKey('game-g1')` ile
       dokunuyor. Tam takım yeşil (`flutter test`).
     - **Doğrulama sınırı:** gerçek `online_game_states` satırının `players`
       jsonb'si sahte uçla temsil edildi; cihazda `mobile/TESTING.md`
       "Kart altı PUAN SATIRI" maddesi (Realtime tazelenmesi dahil).

## Parça 191 — zorluk rozeti üç renk + tahta şeridinde + seçici alt-sekme stilinde

   - ✅ **Parça 191 — zorluk rozeti üç renk + tahta şeridinde + seçici
     alt-sekme stilinde (6 Eylül 2026 gece, kullanıcı isteği; web + port
     aynı PR):** *"kolay rozeti yeşil, normal turuncu, zor kırmızı olsun;
     rozetleri boardun altındaki mesajlaşmanın olduğu yere de koyalım;
     zorluk butonlarını Arkadaşınla alt-sekme buton stiliyle aynı yapalım."*
     - **Kural değişti:** rozet artık YZ oyununda HER seviyede (Normal
       turuncu da çizilir), yalnızca Canlı oyunda yok. "YZ oyunu mu" kararı
       çağıranda: `aiLevelForBadge(raw, isAiGame:)` (web aynı ad) —
       kartlarda `onlineGameId == null`, GameOver'da YZ ekranı geçirir /
       Canlı ekran geçirmez (`showGameOverModal(aiLevel:)`), tahta şeridinde
       `BoardWidget.aiLevel` yalnız `game_screen` verir. Renk
       `aiLevelBadgeColor` (kGreen/kOrange/kRed) ↔ web `AI_LEVEL_BADGE_CLASS`.
     - **Şerit:** rozet "Hamleler"in sağında, Canlı'daki "· Mesajlaşma"nın
       yerinde, ayraç aynı; `TapTarget` DEĞİL — `layout_parity_test`in "üç
       TapTarget / beş `min-h-[48px]`" sayımı bilerek korundu (web'de ayraç
       ve rozet 48px sınıfı taşımıyor).
     - **Seçici:** `_zorlukBtn` = `_localSubTabBtn`in rozetsiz ikizi (11px,
       dikey 10 dolgu, aynı gölgeler); web `Setup.tsx` `LiveGamesTab`
       alt-sekme sınıf dizesine geçti. `_SavedGameRow._solBlok` avatarların
       SAĞINA rozet koyan bir `Row` (önce alt satırdaydı; Preview'da rozet
       `flex-col` çocuğu olarak tam genişliğe uzadı, kullanıcı gördü).
     - **Doğrulama:** `flutter analyze` temiz; `ai_level_test` (Kolay
       yeşil/+1, Normal turuncu/+2, Canlı rozetsiz — GameOver · Tüm Oyunlarım
       · Son Oynadıklarım), `ai_level_parity_test` (`aiLevelForBadge` dört
       dalı), setup/layout/text_scale/tap_target/game_screen takımları
       yeşil; web `tsc` + smoke Kolay/Normal yeşil. **Sınır:** cihazda
       renklerin ve şeridin tek satırda kaldığı görülmedi — §13 maddesi.

## Parça 190 — Zorluk seçicisinin açıklama metni: her seviyede, kullanıcıya hitapla, puanı `leaguePoints`ten

   - ✅ **Parça 190 — Zorluk seçicisinin açıklama metni: her seviyede,
     kullanıcıya hitapla, puanı `leaguePoints`ten (6 Eylül 2026 akşamı, web +
     port AYNI PR):** kullanıcı Kolay'ın altındaki *"en iyi birkaç hamleden
     birini oynar"* cümlesini gördü: *"bilimsel iş yapmıyoruz, kullanıcıya
     bunu söylemeye gerek yok"* — üç seviyenin metnini kendisi verdi ve 4
     kişilikte puan bilgisinin genişlemesini istedi. Kaynak web
     `src/utils/aiLevel.ts` (`AI_LEVEL_PITCH` + `aiLevelDescription`) →
     port `util/ai_level.dart` (`aiLevelPitch` + `aiLevelDescription`);
     `setup_screen.dart`te açıklama artık `_level == kolay` koşulsuz, seçili
     seviye + `_count` ile her zaman çizilir (web `Setup.tsx` aynı).
     - **Yorum:** kullanıcının "beraberlik puanları" dediği şey puan
       tablosunda 4 kişiliğe özgü tek satır olan **ikincilik** puanı olarak
       okundu (Kolay 0 → "ikincilik puan kazandırmaz", Normal 1, Zor 2);
       beraberlik zaten aynı sırayı paylaşarak birincilik puanını verir.
     - **Neden metin değil fonksiyon:** sayılar `leaguePoints` tablosundan
       türetiliyor (web `leaguePoints.ts`, port core `league_points.dart`) —
       tablo değişirse metin kendiliğinden değişir, dördüncü bir kopya
       açılmadı (ROADMAP 23.4 "dokuz kopya" dersi). Zor'un metni bugünden
       hazır; Faz 5 `selectableAiLevels`e `zor`u ekleyince kendiliğinden
       görünür.
     - **Kapı:** `ai_level_parity_test` artık hitap cümlelerini web
       kaynağından okuyup karşılaştırıyor + altı bileşimi (3 seviye × 2/4
       kişi) TAM metinle kilitliyor; web `tests/smoke.spec.ts` aynı metinleri
       Setup'ta görüyor (iki taraf ayrışırsa biri orada, öteki burada
       düşer). `setup_screen_test` ZORLUK testi üç seviye/iki sayı geçişini
       sınıyor.
     - **Yan etki (test):** açıklama her seviyede görününce misafir formu
       900 px'lik test ekranında uzadı ve "Neden Ücretsiz Üye Olmalıyım?"
       testinin `GİRİŞ YAP / KAYIT OL` dokunuşu ekran dışına düştü —
       `ensureVisible` eklendi. Cihazda karşılığı yok (form zaten
       kaydırılabilir).
     - **Doğrulama:** `flutter analyze` temiz; `flutter test` tam takım
       yeşil; web `npm run lint` + Playwright Zorluk testleri (2) yeşil.
       **Sınır:** metin cihazda okunmadı — `mobile/TESTING.md` §13 maddesi
       yeni metinlere göre güncellendi, 1.0.8 turunda okunur. ⚠ 1.0.8 Play'e
       yüklenmediyse bu değişiklik o pakete biner (`mobile-latest` yeniden
       derlenir, kütükteki koşu no/SHA-256 bayatlar).

## Parça 189 — YZ zorluğu portta: ZORLUK seçici + seviyeli k-lig puanı/rozet üç kartta

   - ✅ **Parça 189 — YZ zorluğu portta: ZORLUK seçici + seviyeli k-lig
     puanı/rozet üç kartta (6 Eylül 2026, ROADMAP #23 Faz 4 — web Faz 3'ün
     ikizi):** kaynak `Setup.tsx` / `AiLevelBadge.tsx` / `aiLevel.ts` /
     `gameRecord.ts` / `HelpModal.tsx` (Faz 3 PR'ı). Ne yapıldı ve neden:
     `docs/decisions/roadmap-arsiv-cilt-1.md` → "23 · Faz 4" (tek kopya orada).
     - **Bilinçli eksik YOK; dokunulmayanlar:** `kelimeki_core` (motor Faz
       2'de bitti — golden'lar aynen), Canlı ekranlar/kartlar (seviye yok),
       `devam_eden_govde.dart` (rozet sol sütuna girdi, ortak gövde aynen),
       `surumler.md` (paket yüklenmedi).
     - **Ders:** rozet gibi "yokken hiç çizilmeyen" bir öğeyi porta
       taşırken web'in `null` dönüşünün flex `gap`i de kapattığını hesaba
       kat — `SizedBox.shrink()` tek başına yetmez, ÖNÜNDEKİ boşluk da
       koşullu olmalı; aksi hâlde Normal kart 6 px kayar ve hiçbir test
       (piksel testleri Normal veriyle koşuyor) bunu görmez.
     - **Doğrulama:** `flutter analyze` temiz; `flutter test` tam takım
       yeşil (yeni: `ai_level_parity_test` 5 · `ai_level_test` 4 ·
       `setup_screen_test` +3 · `game_record_test` +1). **Sınır:** cihaz
       kanıtı (web ↔ port aynı puan, aynı hesap iki cihaz) sürüm turunda —
       `mobile/TESTING.md` §13'e madde yazıldı.

## Parça 124 — arka plandan dönüş artık "ekrana giriş" sayılıyor

   - ✅ **Parça 124 — arka plandan dönüş artık "ekrana giriş" sayılıyor
     (21 Ağustos 2026 yazıldı, **4 Eylül 2026'da kurtarıldı**; web + port
     AYNI PR):** kullanıcı webde bildirdi — arka planda açık kalan uygulama
     öne getirildiğinde, sırası kendisinde olmasına rağmen "Arkadaşınla"
     sekmesi açık gelmiyordu. Sebep bir hata değil, **"bir kez" kuralının
     KAPSAMI**: `_appliedLoginDefault` (web `appliedLoginDefaultRef`) hesap
     başına bir kez uygulanıyor ve ekran hiç dispose OLMUYOR (`SetupScreen`
     `MaterialApp.home`, oyunlar `Navigator.push` — Parça 38'in "Setup'a her
     geliş" dersinin aynısı), yani o bir kez ilk girişte tükeniyordu.
     **Portta bu web'den DAHA sık görülür**: mobil uygulama gün boyunca
     defalarca arka plana alınıyor.
     - ⚠ **Neden bu ciltte:** Parça 124 numarası donmuş `parca-log-110-138.md`
       cildine düşüyor; kök `CLAUDE.md`'nin "Doküman Boyutu Bütçesi" kuralı
       dondurulmuş bir cilde yeni girdi yazmayı YASAKLIYOR ("girişi AKTİF
       cilde taşı"), o yüzden burada. Commit `f5f81ad`, dal
       `claude/friend-tab-not-opening-04aa9o` — PR açılmadığı için `main`'e
       hiç girmemişti, dal temizliğinde fark edildi.
     - **Yeni `lib/src/util/away_return.dart`** (web `src/utils/awayReturn.ts`
       portu): uzaklaşma/dönüş anlarını sayıyor, eşik **5 dakika**
       (`kLongAway`). Sinyal `AppLifecycleState` — `resumed` DIŞINDAKİ her
       durum "uzaklaştı" sayılıyor; iOS'ta bildirim bandı/Kontrol Merkezi
       `inactive` üretiyor ama süre kısa kaldığından eşiği geçemiyor.
     - **İKİ ekran birden bağlandı** (`setup_screen.dart` ana sekme,
       `live_games_tab.dart` alt sekme) — yalnız birini bağlamak, sekmede
       oturan kullanıcıyı yarı yolda bırakırdı.
     - **Yeniden silahlanmak tek başına sekmeyi DEĞİŞTİRMEZ:**
       `_refreshLiveBadge` hâlâ yalnızca bekleyen iş varsa Canlı'ya geçiyor,
       alt sekme kararı da yalnızca bekleyen DAVET varsa "Oyun Davetleri"ne.
       Alt sekmeyi zorla "Devam Edenler"e çekmek BİLEREK yapılmadı — bekleyen
       hiçbir iş yokken bile kullanıcıyı yerinden ederdi.
     - **Eşik web dosyası OKUNARAK kilitli** (`test/away_return_test.dart`,
       `offline_notice_test`in deseni) — biri değişip öteki kalırsa mobil
       test paketi düşer. Kararın kendisi de 6 testle sınanıyor (kısa
       kesinti → false, ilk `markAway` kazanır, karar bir kez tüketilir).
     - **Flutter SDK bu ortamda YOK** — Dart yarısının kanıtı CI.

## Parça 188 — kafa kafaya çubuğunun avatarları 18 → 26 px

   - ✅ **Parça 188 — kafa kafaya çubuğunun avatarları 18 → 26 px
     (3 Eylül 2026, kullanıcı cihazda gördü; değişen
     `ui/score/player_score_card_modal.dart` + web ikizi
     `PlayerScoreCard.tsx`):**
     - **Kullanıcı:** *"Web yayında ve düzelmiş gözüküyor. Ama skor kart %
       çubuğu avatarlar çok küçük duruyor, biraz büyütmek lazım."* Yani
       Parça 187'nin iki düzeltmesi sahada doğrulandı, kalan tek şey
       ölçüydü.
     - **26 keyfi bir sayı DEĞİL** — bu projede avatarın standart boyutu
       (kullanıcının kendi kararı: *"hepsi 26 olsun"*). Yeni bir ölçü
       uydurmak yerine var olana çekildi. Çubuk 8 → 10 px, çünkü 26'lık
       avatarın yanında 8 px cılız kalıyordu.
     - **Çakışma ÖLÇÜLDÜ, tahmin edilmedi:** blok 144 → 160 px; kartın
       336 px'lik iç genişliğinde `justify-between` şeridin öteki ucundaki
       `Tüm Oyunlar` butonuyla arası hâlâ 70 px (buton sağ kenarı 126,9 ↔
       blok sol kenarı 197).
     - **Kod değişikliği tek satırlık ama testler kendiliğinden korudu:**
       Parça 187'de eklenen `RenderBox.size` ölçümü hâlâ dilimlerin
       boyandığını zorluyor; üç şeritli yapının simetrisi avatar boyutundan
       BAĞIMSIZ olduğundan hiçbir hiza testi dokunulmadan geçti (757 test +
       `dart analyze` temiz, web tarafında 65 Playwright testi).

## Parça 187 — cihazda çıkan İKİ hata: boş çubuk ve bozuk hiza

   - ✅ **Parça 187 — cihazda çıkan İKİ hata: boş çubuk ve bozuk hiza
     (3 Eylül 2026, kullanıcı APK testi; değişen
     `ui/score/player_score_card_modal.dart`,
     `ui/setup/recent_games_section.dart` + web ikizi):**
     - ⚠⚠ **Kafa kafaya çubuğu İÇİ BOŞ geliyordu** ve testler yeşildi.
       Sebep saran `Row`un `crossAxisAlignment` VARSAYILANI (`center`):
       gevşek dikey kısıtta çocuğu ve ölçüsü olmayan `ColoredBox` **en küçük
       boyutu (0)** alıyor. Dilimler ağaçta duruyor, sıfır yükseklikte.
       Çare `CrossAxisAlignment.stretch`.
       **Testin hatası:** `ColoredBox`ların VARLIĞINI ölçüyordu, boyanan
       ALANINI değil. Artık `RenderBox.size` ölçülüyor; düzeltme öncesi
       `Actual: <0.0>` ölçüldü. **Genel kural: "widget ağaçta var" bir
       GÖRÜNÜRLÜK iddiası DEĞİLDİR.**
     - ⚠ **Puan/k-lig sağda hizalı değildi — İKİ sebep:** (a) sütunlar düz
       `Text`ti, genişlik içeriğe göre değişiyordu; (b) sol sütun Canlı'da
       `Flexible`di (loose fit), avatar SAYISI genişliği değiştiriyordu ve
       artan boşluk `MainAxisAlignment.start` gereği en sağda kalıyordu.
       ÖLÇÜLDÜ (412 px): k-lig sağ kenarı dört farklı yerde, 4 kişilik satır
       **30,9 px** sağda. Çözüm: sayısal sütunlar `ScaledCell` + sol sütun
       `Expanded`.
     - ⚠ **İkinci parça ortadaki etiketten genişlik ALDI:** 1:1 bölüşüm
       320 px/ölçek 1,3'te etiketi 0,4 px kırpıyordu (111,0 ↔ 110,6). Flex
       **2:3** ikisini birden karşılıyor. İki test birden kilitliyor —
       flex'i değiştiren bir sonraki tur birinden düşer.
     - **Regresyon: 1 yeni test + 1 sıkılaştırma.** Hiza testi üç satırı
       (2 kişilik · 4 kişilik · tek basamaklı) ölçüp sağ kenarların 0,5 px
       içinde eşit olmasını istiyor (skor 375,0 · k-lig 401,0).
       ⚠ Testin kendi hatası da bir ders: `find.text('+2')` iki satırda
       eşleşip belirsiz kaldı — aynı metin birden fazla satırdaysa
       `evaluate()` ile HEPSİNİ topla.
     - Kullanıcı ayrıca *"en büyük fontla denedim sorun yok"* dedi — Parça
       186'nın `Wrap` düzeltmesi sahada doğrulandı.

## Parça 186 — "Oyun Bitti (Yeni)": biten oyunun haberi

   - ✅ **Parça 186 — "Oyun Bitti (Yeni)": biten oyunun haberi (3 Eylül
     2026, kullanıcı isteği; yeni tablo `game_finish_seen` + 2 RPC, değişen
     `data/online_games_api.dart`, `ui/live/live_games_tab.dart`,
     `ui/setup/setup_screen.dart`, `ui/setup/recent_games_section.dart`,
     `ui/live/online_game_screen.dart` + web ikizleri):**
     - **Kullanıcı:** *"Kişi başkasıyla oynadığı oyunun bittiğinden haberi
       olmuyor… ancak son oynadıklarıma girersen görüyorsun."* Push BİLEREK
       elendi (*"oyun bitti mesajı atmak işin dozunu kaçırabilir"*) — sistemde
       zaten sıra ve son-tarih bildirimleri var, üçüncü tür yorgunluk üretirdi.
     - ⚠ **`games`'e kolon EKLENMEDİ.** O tablonun SELECT politikası
       `auth.uid() is not null` — girişli HERKES herkesin satırını okuyor;
       "gördü" kolonu kimin ne zaman listesine baktığını herkese açardı. Aynı
       sınıf bu repoda bir kez yaşandı (`games.messages`, 10 Ağustos 2026).
     - **İşaretlemenin İKİ yolu şart:** toplu (sekme ziyareti) ve tek oyunluk
       (bitiş modalı). Yalnız toplu olsaydı oyunu bitiren — modalı GÖREN —
       kişi kendi oyunu için de rozet alırdı; yalnız tek olsaydı sekme
       ziyareti sayacı sıfırlamazdı. Bitiş modalında toplu işaretlemek de
       yanlış olurdu: görülmemiş BAŞKA oyunlar sessizce yutulurdu.
     - ⚠ **ROZET ZİNCİRİ bir karar, tesadüf değil:** alt sekme → üst sekme
       EVET; giriş varsayılanı (`decideInitialMainView`) HAYIR (kullanıcı
       kararı — o "yapacak işin var" demek, biten oyun ise HABER). Kazara
       bozulmamasını sağlayan şey, o kararın alanları TEK TEK toplaması
       (`inviteCount + myTurnCount`), nesneyi kör toplamaması.
       `PendingLiveGameCounts`'a alan eklerken bu deseni koru.
     - ⚠ **Kullanıcının tarifinde İKİ AN var ve aynı anda olmuyorlar:**
       *"girip gördüğünde tab numarası sıfırlanır"* (giriş anında) ama
       *"yeni kalkar, sadece Oyun bitti kalır"* (ÇIKIŞTA). Bu yüzden satır
       rozetleri anlık listeye değil, sekmeye girerken alınan bir
       ENSTANTANEye bağlı (`_freshFinished`) — anlık listeyi bağlasaydık
       rozetler kullanıcı tam bakarken gözünün önünde kaybolurdu.
     - **Sayaç yalnızca sunucu ONAYLARSA sıfırlanıyor.** Çevrimdışıyken
       yerelde sıfırlamak rozeti kaybettirir ama sunucuda görülmemiş bırakır;
       bir sonraki tazelemede geri gelip "kayboldu sonra döndü" diye tuhaf
       görünürdü. Bu kod tabanında tek seferlik kararların BAŞARISIZ veriyle
       tüketilmesi üç kez hata olarak kayıtlı.
     - **Alt sekme değişimi TEK kapıdan** (`_setSubTab`) geçiyor: elle
       dokunuş da varsayılan-sekme kararı da. Ayrıca `didUpdateWidget` —
       kullanıcı ZATEN sekmedeyken bir oyun biterse (Realtime tazeledi)
       rozet yine görünsün diye; yoksa haber sekme açıkken sessizce birikir.
     - **`_RecentRow` yine parametre aldı** (`yeni`): ayrı bir
       `StatelessWidget`, `widget.` yok — Parça 184'ün dersi tekrar geçerli.
     - **Regresyon: 7 test** (`live_games_test.dart`) — rozet çıkar/çıkmaz ·
       sekme ziyareti TOPLU işaretler ve sayacı sıfırlatır · **işaretleme
       düşerse sayaç sıfırlanmaz** (negatif eş) · `pendingCounts` listeyi
       taşır ama "bekleyen iş"e katmaz · haber çekimi düşse de sayılar gelir ·
       `markFinishesSeen` ağ hatasında `false`.
     - ⚠ **KAPSAM aynı gün daraltıldı (kullanıcı):** *"YZ'de oyun bitti
       yazmasına gerek yok. Bu sadece canlı oyunlar için geçerli."* İlk tur
       `OYUN BİTTİ` etiketini HER İKİ listeye de koymuştu; haklı olarak
       kaldırıldı — YZ oyunu SENİN cihazında bitiyor, bitişini zaten gözünle
       görüyorsun, orada etiket bilgi taşımaz. Üçü de (etiket · `YENİ` ·
       sayı) artık yalnızca Canlı'da. Koşul `_RecentRow`a **parametre**
       olarak geçiyor (`onlineOnly`) — Parça 184'ün dersi üçüncü kez.
       Regresyon: 3 test daha (`share_recent_test.dart`) — YZ'de ÇİZİLMEZ ·
       Canlı'da çizilir · görülmemişte `YENİ` çıkar. İlk test satırın
       gerçekten çizildiğini ayrıca doğruluyor, yoksa hiçbir şey kanıtlamaz.
     - **TESLİM OLDUN etiketi (aynı gün, kullanıcı sorusu):** *"teslim
       rozeti koymak iyi olurdu ama yer sınırlı sanırım. Küçük ekranlarda
       kayabilir."* Endişe haklıydı ama çözüm ayrı bir sütun DEĞİL: aynı
       kutunun metni teslimde `TESLİM OLDUN` oluyor.
     - **Son düzen turu (kullanıcı):** *"Oyun bitti yazısını büyük harf ve
       ortadaki boşluğa koy, yeni rozeti hemen yanına gelsin ve fontu büyüt
       biraz. Teslimi de Teslim Oldun yap."* Etiket ortadaki boşluğa geçti
       (sol sütun `Expanded` → `Flexible`, boşluğu etiket alıyor), `YENİ`
       alttan YANA taşındı, punto 9 → 10 / rozet 8 → 9.
       ⚠ `Expanded`↔`Flexible` koşulu ŞART: YZ'de etiket hiç olmadığından
       boşluğu sol sütun almalı, yoksa skor bloğu sağ kenardan kopup ortaya
       kayardı. Koşul için `_SolSutun` sarmalayıcısı yazıldı — alternatif
       aynı `Column`u iki kez kopyalamaktı.
       ⚠ Metin KAYNAKTA büyük harf, `toUpperCase()` ile DEĞİL: Türkçe'de
       "Bitti"nin i'si noktasız I'ya dönebilir; repo native dönüşümü zaten
       yasaklıyor. Dönüşüme gerek yoktu.
       **Ölçüldü (tarayıcıda, 320/360 px × 4 vaka):** orta bloğun içeriği
       en kötü durumda 113,9 px, blok 164 px → 50 px pay; 16 bileşimde
       taşma/sarma/kırpılma sıfır. Portta ayrıca `Flexible` + `maxLines: 1`
       + `ellipsis` var (yazı ölçeği riski YALNIZCA portta — web'de
       `text-[10px]` mutlak px, sistem yazı boyutuyla ölçeklenmiyor).
       ⚠ Bayrak SATIR SAHİBİNE ait (`games.surrendered` kişi başına):
       rakibin süresi dolduysa benim satırım `OYUN BİTTİ` kalır.
       `GameHistoryModal`'ın "Teslim Oldu" kuralıyla aynı. Renk nötr —
       teslimin kırmızısı zaten sağdaki -2'de.
       Regresyon: 2 test daha — teslimde `TESLİM` + `-2` görünür ·
       RAKİBİN teslimi benim satırımı değiştirmez.
     - ⚠ **`YENİ` "YENI" diye okunuyordu — sebep KOD DEĞİL GLİF** (kullanıcı
       bildirdi). Karakter ölçüldü: `Y E N` + **U+0130**, yani kod her zaman
       doğruydu. Space Mono'da `İ`nin noktası 8-9 px'te harfin gövdesine
       YAPIŞIYOR (6× büyütmeyle ölçüldü; 10 px'ten sonra ayrılıyor) ve rozet
       9 px'ti. Çare punto: etiket ve rozet ikisi de **11 px**. Bu bir
       tercih değil okunabilirlik zorunluluğu — iki dosyada da yorumla
       işaretli, düşüren bir sonraki tur hatayı geri getirir.
       Yan bulgu: aynı probe'da CSS `uppercase` `lang="en"` bağlamında
       "Yeni"yi U+0049 (noktasız I) yapıyor. Metni kaynağa büyük harf yazmak
       bu locale bağımlılığını tamamen kaldırdı.
     - ⚠⚠ **EN BÜYÜK YAZI BOYUTU: kullanıcı sordu, ÖLÇÜLDÜ ve GERÇEK BİR
       KIRPILMA BULUNDU.** *"Ekran büyütenler için en büyük font nasıl
       davranıyor?"* Web'de bu sorunun konusu yok (px metin ölçeklenmez,
       sayfa zoom'lanır). Portta ölçek tavanında (1,3) 320 px'te etiket
       **111 px istiyor, 74,9 px alıyordu** → `TESLİ…`. **Kırpılma HATA
       BASMAZ**, yani "taşma yok" iddiası bunu göremezdi.
       Çare `Row` → **`Wrap`**: sığdığı sürece rozet yanda, sığmadığında
       alta iner (satır uzar, harf kaybolmaz) — kök CLAUDE.md'nin "sıkışan
       satırı BÖL" önerisi. `Flexible` kaldırıldı (Wrap çocuğuna esneklik
       verilemez).
       **32 bileşim ölçüldü** (320/360/390/430 px × 2-4 kişi × iki etiket ×
       iki ölçek): oyuncu SAYISI hiç fark etmiyor; ölçek 1,0'da 360 px ve
       üstünde hepsi yanda (320'de yalnız teslim alta), ölçek 1,3'te 430'da
       hepsi yanda, 390'da yalnız `OYUN BİTTİ` yanda.
       ⚠ `Wrap` TAŞMAZ SARAR — repo kuralı gereği aynı turda "tek satırda
       mı" iddiası da yazıldı: 360 px/normal ölçekte rozet YANDA olmak
       ZORUNDA. `Row`a dönülürse tavan testi GERÇEKTEN düşüyor.
     - **Süre aşımı teslimi kendiliğinden kapsandı:** o senaryo normal bir
       bitiş gibi `games` satırı yazıyor (canlıda doğrulandı, iki tarafa da),
       yani haber rozeti orada da çalışıyor — ve en çok işe yaradığı yer
       burası: oyunu bitiren hamleyi yapmadın, bitiş modalını görmen mümkün
       değildi.
     - **Doğrulama sınırı:** gerçek akış İKİ hesap ister (rakip senin yokken
       oynayıp oyunu bitirmeli). Cihaz kontrolü `mobile/TESTING.md`'de.

## Parça 185 — kafa kafaya istatistik: skor kartının alt şeridi

   - ✅ **Parça 185 — kafa kafaya istatistik: skor kartının alt şeridi (3
     Eylül 2026, kullanıcı isteği; yeni `util/head_to_head.dart` +
     `test/head_to_head_test.dart`, değişen `data/stats_api.dart`,
     `ui/score/player_score_card_modal.dart` + web ikizleri; yeni RPC
     `head_to_head_stats`):**
     - **Kullanıcı:** *"Skor kartın altında tüm geçmiş oyunlar tüm oyunlar
       olsun ve sola dayansın. Sağ tarafa dayalı bir % çubuğu, üstünde oyun
       sayısı, barın sol tarafına bakılan kişi avatar, sağ tarafına bakan
       kişi avatar. İsim yazmayacak."* Alt satır tek ortalanmış butondan
       `spaceBetween` bir şeride döndü; etiket `TÜM OYUNLARI GÖR` → **`TÜM
       OYUNLAR`** (web'de de `Tüm Oyunlar`).
     - **Aynı gün ikinci istek:** *"Hepsinde Tüm oyunlar olsun / Ve sola
       yapışsın."* İlk tur yalnızca BAŞKASININ kartını değiştirmişti; kendi
       kartı (`score_card_modal.dart`) hâlâ ortalanmış `TÜM GEÇMİŞ OYUNLAR`
       diyordu — aynı işin iki adı, iki hizası. Artık dört yüzeyde de tek
       ad + sola yaslı. Geçmiş modalının BAŞLIĞI da (`Tüm Geçmiş Oyunlar`)
       `Tüm Oyunlar` oldu ve bu ESKİ bir parite açığını kapattı: web o
       başlığı zaten öyle yazıyordu. ⚠ Kalan fark — web başlığa oyuncu
       sayısını ekliyor (`Tüm Oyunlar · 2 Oyunculu`), port eklemiyor;
       bilinçli borç.
     - **Sayım SUNUCUDA, çünkü istemcide DOĞRU yapılamıyordu:** `games`in
       donmuş `players` anlık görüntüsü `user_id` TAŞIMIYOR — istemcide
       eşleme ancak İSİMLE olurdu ve takma ad değiştirilebildiği için
       sessizce yanlış sayardı. `online_games.slots` gerçek `user_id`
       taşıyor. (İkincil sebep: geçmiş sayfalı, tamamını saymak tüm
       geçmişi sayfalamak demekti.)
     - **Güvenlik sınırı TEK koşul:** `g.user_id = auth.uid()` — fonksiyon
       yalnızca çağıranın KENDİ `games` satırlarını okuyor. ⚠ Ve
       `revoke ... from public` `anon`u KALDIRMADI (Supabase'in
       `alter default privileges`i ayrı bir grant veriyor); ikinci bir
       migration gerekti. Yeni bir `security definer` fonksiyonda grant'leri
       `execute_sql` ile GERÇEKTEN oku.
     - **Yalnızca 2 KİŞİLİK oyunlar (kullanıcı kararı):** 4 kişilikte
       ikinizin arasındaki sonucu öteki iki oyuncu belirlemiş olabilir.
       Aynı filtre `ai_score`u da doğrudan rakibin skoru yapıyor.
     - ⚠ **Yuvarlama KÜMÜLATİF olmak zorunda:** üç oranı bağımsız
       yuvarlamak 1/3-1/3-1/3'te 33+33+33=**99** verir ve çubukta bir
       piksellik boşluk açar. Kural saf ve iki tarafta birebir:
       `head_to_head.dart` ↔ `src/utils/headToHead.ts`, aynı vakalar
       `test/head_to_head_test.dart` + `npm run verify-head-to-head` (14
       kontrol).
     - ⚠ **`Expanded(flex: 0)` KULLANILMADI** — Flutter'da sıfır flex
       güvenilir davranmıyor; sıfır genişlikli dilim `if (bar.left > 0)`
       ile satırdan tamamen çıkarılıyor. Web'de karşılığı yüzde genişlik,
       o dal gerekmiyor.
     - `StatsGateway`'e metot eklemek `implements` eden **BEŞ** test
       sahtesini birden bozdu (Parça 152'nin `profileAgeGender` notuyla
       aynı refleks) — hepsi aynı PR'da tamamlandı.
     - ⚠⚠ **"Ben kimim" PARAMETREYLE taşındığı için bir yerde SESSİZCE
       kayboldu.** Modal `auth`u zaten alıyor ve beş çağrı yerinin DÖRDÜ
       geçiyordu; "Beğenenler" listesinden açılan kart
       (`game_history_modal.dart`) geçmiyordu — çubuk yalnızca o yoldan
       açılan kartta çizilmiyor, hiçbir derleyici/test bunu söylemiyordu.
       `showGameHistory` artık `auth`u taşıyor. **Web'de bu tuzak YOK:**
       orada `useAuth()` bir BAĞLAM, parametre değil — port karşılığı
       `OnlineScope` deseni olurdu (bkz. `mobile/CLAUDE.md`, `KAvatar`ın
       19 çağrı yeri gerekçesi). Bugün eklenmedi çünkü çağrı yeri beş;
       altıncıda kapsam yazmak parametre taşımaktan ucuz.
     - ⚠ **`_LikersModal` ayrı bir `StatelessWidget`, orada `widget.` YOK**
       — `auth` alan olarak eklendi. Aynı hata 2 Eylül'de `_RecentRow`da da
       yapılmıştı; "web'de derledi" Dart tarafı için kanıt değil,
       `dart analyze` şart.
     - **Regresyon (`test/score_card_test.dart`, 3 test):** başkasının
       kartında oyun sayısı + TAM İKİ dilim (0 beraberlikte orta dilim
       ÇİZİLMEZ) ve isim yazılmaz · KENDİ kartında hiç çizilmez · games=0'da
       hiç çizilmez. Negatif eş koşuldu: sıfır dilim koruması kaldırılınca
       ilk test GERÇEKTEN düşüyor.
     - İsim yazılmadığı için çubuk web'de `role="img"` + açıklayıcı
       `aria-label` taşıyor: ekran okuyucuda iki avatar arasındaki renk
       şeridi hiçbir şey ifade etmezdi.
     - **Üçüncü tur (aynı gün):** *"Toplam oyun barın hemen altına ortalı
       gelsin. Barın üstüne de yeşil kırmızı alanlara %'ler gelsin.
       Beraberlik hep ortada kalsın ama % gösterme."* Blok üç satır oldu:
       üstte yüzdeler, ortada avatar+çubuk, altta oyun sayısı.
       ⚠ **Yüzdeler dilimin ORTASINA değil kendi UCUNA yaslı**
       (`spaceBetween`, çubuk genişliğinde bir `SizedBox`): kırmızı hep sol
       uçtan başlar, yeşil hep sağ uçta biter, yani dilim daralsa bile
       etiket kendi alanının üzerinde kalır ve ikisi çakışmaz. Ortalasaydık
       `%5 – %95` gibi bir dağılımda dar dilimin etiketi taşardı.
       ⚠ **Sıfır etiketi `SizedBox.shrink` ile GİZLENMEZ, `Opacity(0)` ile
       gizlenir** — kaldırılsaydı `spaceBetween` altında tek kalan etiket
       ortaya kayardı.
       **Üç şeridin hizası hesapla değil YAPIDAN geliyor:** avatar satırı
       18+6+96+6+18 = 144, yani çubuk satırın tam ortasında; üst/alt
       şeritler 96 genişlikte ve `center` olduğundan kendiliğinden hizalı.
       Regresyon: yeni bir test — beraberlik dilimi çiziliyor ama `%34`
       hiçbir yerde YOK; yüzdelerin renkleri de kilitlendi.
     - **Doğrulama sınırı:** iki GERÇEK hesap gerektiriyor — `flutter test`
       sahte uçla çiziyor. Cihaz kontrolü `mobile/TESTING.md`'de.

## Parça 184 — liste sıralaması: "bitmeye en yakın üstte"

   - ✅ **Parça 184 — liste sıralaması: "bitmeye en yakın üstte" (3 Eylül
     2026, kullanıcı isteği; yeni `util/game_list_order.dart`, değişen
     `data/online_games_api.dart`, `ui/setup/setup_screen.dart` + web
     ikizleri; `test/game_list_order_test.dart`):**
     - **Kullanıcı:** *"YZ ve canlı sıra sende bekleyen oyunlarda sıralama
       bitmeye en yakın üstte şeklinde olmalı. Oyun davetlerinde de süresi
       bitmeye en yakın üstte olacak."*
     - ⚠ **KÖR TERS ÇEVİRME YANLIŞ OLURDU.** Aktif liste zaten "son oynanan
       üstte" (AZALAN) diye sıralıydı ve bu 31 Ağustos'ta BAŞKA bir
       kullanıcı şikayetiyle konmuştu. Tamamını artana çevirmek iki gün
       önceki düzeltmeyi geri getirirdi. Çözüm asimetrik:
       **sıra BENDE artan** (yapacak iş var, en acil üstte),
       **sıra RAKİPTE azalan** (yapabileceğim şey yok, anlamlı sıra "son
       hareket eden"). Kullanıcının isteği zaten yalnızca ilk gruba aitti.
     - ⚠ **NULL TUZAĞI — sessizdi ve yön değişince patlıyordu.** İki tarafta
       da deadline yoksa `0` kullanılıyordu; AZALAN sıralamada zararsızdı
       (dibe düşerdi), ARTANDA ise `0` "en yakın bitiş" sayılıp EN ÜSTE
       çıkardı. Kural artık null'ı her iki grupta da SONA koyuyor.
     - **Kural İKİ AYRI YERDE elle yazılıydı** (web'de inline sort, portta
       `activeBucket`); yorumları "birebir aynı ölçütler" diyordu ama
       hiçbir şey zorlamıyordu. Ortak dosyaya çıkarıldı, iki taraf aynı
       vakalarla testli: `npm run verify-game-list-order` +
       `game_list_order_test.dart` (10 vaka, yön iddiaları negatif eş).
     - ✅ **CİHAZDA DOĞRULANDI (3 Eylül 2026, kullanıcı — Appetize/Android):**
       *"Sıralama doğru geliyor."*
       ⚠ Yol üstünde ölçülen işletim ayrıntısı: **Appetize'ın Android ve iOS
       uygulamaları AYRI işlerde, AYRI zamanlarda yükleniyor** (Android işi
       ~8 dk, iOS macOS runner'ında ~15 dk). Yani merge'den hemen sonra
       Android app'i tazeyken iOS app'i hâlâ bir önceki derlemedir —
       panelde "updated N hours ago" görülmesinin sebebi budur, arıza değil.
       Tazeliğin kesin ölçüsü panel metni değil, Setup'taki
       `Derleme <sha>` satırı.
     - Davetler/bekleyenler `created_at`e (davet süresi ondan işliyor),
       yerel YZ kayıtları `updated_at`e (7 günlük silinme ondan işliyor)
       göre ARTAN. İkisinin de depo sorgusu `desc` döndüğü için sıra
       gösterim katmanında çevriliyor.

## Parça 183 — avatarlar 26 px, bindirme 4 → 6

   - ✅ **Parça 183 — avatarlar 26 px, bindirme 4 → 6 (2 Eylül 2026,
     kullanıcı isteği; değişen `ui/game/player_avatar_row.dart`,
     `ui/live/live_games_tab.dart` + web ikizleri):**
     - Kullanıcı sordu: *"kutuyu genişletmeden, yazıları bozmadan
       avatarları biraz daha büyütecek yerimiz var mı?"* — ölçüldü, VAR:
       davet kartında ada kalan 218 px'e karşılık 10 karakterlik takma ad
       (`maxLength: 10`) tavanda bile ~117 px. Genişlik hiç darboğaz
       değildi; gerçek bedel satır YÜKSEKLİĞİ.
     - Kullanıcı *"hepsi 26 olsun"* dedi; `PlayerAvatarRow` varsayılanı
       20 → 26 (üç kartı birden besliyor) ve davet kartının insan+robot
       avatarları 22 → 26 (robot ikonu 13 → 15, kutuyla orantılı).
     - ⚠ **BİNDİRME 4 → 6 ve bu kozmetik DEĞİL, ölçümden geliyor.** Şerit
       `Expanded` bir alanın içinde; yazı ölçeği tavanında o alan 320 px
       ekranda 92,5 px'e iniyor (`setup_screen_test`in CI ölçümü). 4
       oyunculu oyunda şeridin eni `size + 3*(size − overlap)`:
       26/4 → **92 px** (0,5 px marj, pratikte taşma), 26/6 → **86 px**
       (6,5 px marj). Kullanıcının istediği BOYUT korundu, taşmayı önleyen
       bindirme ayarlandı. Web'de `-space-x-1` → `-space-x-1.5`.
     - Yol üstünde `PlayerAvatarRow`un doküman yorumu BAYAT çıktı: "İki
       çağrı yeri var" diyordu, ÜÇ tane (Canlı kartı sonradan eklenmiş).
       Boyut değiştirmeye gelen biri kapsamı eksik ölçerdi.
     - ✅ **CİHAZDA DOĞRULANDI (3 Eylül 2026, kullanıcı — Appetize).**

## Parça 182 — "Son Oynananlar"da avatarlar

   - ✅ **Parça 182 — "Son Oynananlar"da avatarlar (2 Eylül 2026, kullanıcı
     isteği; yeni `util/recent_game_avatars.dart`, değişen
     `ui/setup/recent_games_section.dart`, `ui/live/live_games_tab.dart`,
     `ui/setup/setup_screen.dart`, `ui/game/player_avatar_row.dart` +
     web ikizleri + `test/recent_game_avatars_test.dart`):**
     - **Kullanıcı:** *"Son oynananlara da avatar koyalım. Bu saçma kararı
       geri al. Leaderboard'da zaten avatarlar herkese görünüyor, ayrıca bu
       gizlilik ihlali değil, isteyen fotoğrafını kaldırabilir."* HAKLI ve
       koddan doğrulandı: `leaderboard` view'ı `security_invoker = false`
       ile RLS'i bypass edip herkesin takma adını VE avatarını açıyor
       (`20260722114853_lock_down_profiles_games_select.sql`). Fotoğrafı
       burada gizlemek kendi içinde tutarsızdı.
     - ⚠ **İLK ANALİZİM YANLIŞTI ve kullanıcının ikinci sorusu düzeltti.**
       "Snapshot'ta `user_id` de `avatar_url` de yok → migration + RLS
       kararı şart" demiştim. Kullanıcı sordu: *"bekleyen oyunlardan farkı
       ne, niye bu kadar zor?"* — ve fark VERİDEYDİ, bileşende değil:
       canlı kartlar `list_my_online_games`in koltuklarını okuyor (orada
       `avatar_url` profillerden join'leniyor), "Son Oynananlar" ise
       donmuş jsonb'yi. Kapalı kapıda durup YANINDAKİ açık kapıyı
       aramamışım: `games.online_game_id` DURUYOR ve bitmiş çevrimiçi
       oyunların `online_games` satırı SİLİNMİYOR. **Migration da RLS
       kararı da gerekmedi.** Deponun kendi dersi (Parça 54): bir kapı
       kapalıysa aynı mekanizmanın öteki örneklerini ara.
     - **Çözüm:** çevrimiçi kayıtta `online_game_id` → oyunun canlı
       koltukları → isim eşlemesi; yerel kayıtta ada BAKMADAN hesabın kendi
       avatarı (tek insan koltuk her zaman satırın sahibi).
     - ⚠ **Eşleme OYUNLA SINIRLI, global DEĞİL** — takma adlar
       değiştirilebiliyor (`AccountSettingsModal`), global arama adı
       sonradan devralan BAŞKASININ yüzünü gösterirdi. En kötü ihtimal
       artık "eşleşme yok → baş harf", yanlış yüz değil. Bu sınırın negatif
       eşi iki tarafta da testli ("başka oyundaki aynı isim sızmaz").
     - Kural saf bir dosyada ve İKİ tarafta aynı vakalarla koşuyor:
       `npm run verify-recent-game-avatars` + `recent_game_avatars_test.dart`.
     - ✅ **CİHAZDA DOĞRULANDI (3 Eylül 2026, kullanıcı — Appetize):**
       *"Avatar maddeleri de ok."* Fotoğraflar listede görünüyor.

## Parça 181 — iPad'de paylaşım İKİ yolda ASILI KALIYORDU: ankrajın kendisi geçersizdi

   - ✅ **Parça 181 — iPad'de paylaşım İKİ yolda ASILI KALIYORDU: ankrajın
     kendisi geçersizdi (2 Eylül 2026; değişen: `util/share_board.dart`,
     `ui/setup/setup_screen.dart`, `ui/friends/friends_modal.dart`,
     `test/share_recent_test.dart`):**
     - **Kullanıcı Appetize'da ölçtü — iPad Air / iOS 16.2, ekran
       görüntüleriyle.** Üç paylaşım yolundan İKİSİ kırık: Setup footer
       "Paylaş" *"hiç tepki vermiyor"*, Arkadaşlar "Davet et" butonu `…`
       (meşgul) durumunda KİLİTLİ. Oyun geçmişindeki tahta paylaşımı
       ÇALIŞTI.
     - **Aradaki tek fark ankrajın NEREDEN geldiğiydi:**

       | Yol | Ankraj kaynağı | Sonuç |
       |---|---|---|
       | Oyun geçmişi | `_captureKey.currentContext` — tahtanın `RepaintBoundary`si, küçük gerçek kutu | ✅ |
       | Setup | `_SetupScreenState.context` — ekranın TAMAMI | ❌ |
       | Arkadaşlar | `_FriendsModalState.context` — ekranın TAMAMI | ❌ |

     - **Parça 86 işin YARISINI çözmüştü:** ankraj VERMEMEYİ düzeltti,
       ankrajın KENDİSİNİN geçerli olması gerektiğini kontrol etmedi.
       Ekranı kaplayan bir dikdörtgen hem "boş değil" hem "kök view'ın
       içinde"dir — eski iki kontrolden de geçer.
     - **FIRLATMA DEĞİL, ASILMA — ve kanıt ekran görüntüsünde:**
       `_handleInvite`in `finally`si `_inviteBusy`i sıfırlıyor; buton yine
       de `…`ta kaldı, yani future DÖNMEDİ. Setup'ta meşgul göstergesi
       olmadığından aynı asılma "hiçbir şey olmuyor" diye görünüyor —
       tek hata, iki ayrı belirti.
     - **TESTLER NEDEN YEŞİLDİ:** ankraj iddiası yalnızca "boş değil" +
       "ekranın içinde" diyordu. Üstelik test yalnızca ÇALIŞAN yolu
       kapsıyordu. Sözleşmeyi ölçen test, sözleşmenin YETERSİZ tarifini
       ölçüyorsa yeşil olması hiçbir şey garanti etmiyor.
     - **Düzeltme:** `shareOriginFrom` ekranı İKİ EKSENDE birden (≥%95)
       kaplayan kutuyu ankraj saymıyor, 1×1 merkez yedeğine düşüyor; iki
       kırık çağrı yeri kendi düğmesinin kutusuna bağlandı
       (`_shareLinkKey`, `_inviteButtonKey`) — oyun geçmişindeki desenin
       aynısı.
     - ⚠ **İLK YAZDIĞIM EŞİK ÇALIŞAN YOLU KIRARDI:** %50 ALAN oranıydı ve
       tahtanın ankrajı telefonda alanın ~%46'sı — teğet. Ölçüt "büyük"
       değil **"ekranın tamamı"** olmalı: popover büyük bir kutuya sorunsuz
       bağlanıyor, kıran şey ankrajın kök view'la ÖRTÜŞMESİ. Geniş ama kısa
       bir kutu geçerli ankraj olarak kaldı.
     - ✅ **CİHAZDA DOĞRULANDI (3 Eylül 2026):** kullanıcı Appetize'da iPad'de
       üç yolu da denedi — *"üçü de açtı"*. Kanıtı güçlü kılan tek yeşil
       değil DAVRANIŞIN DEĞİŞMESİ: aynı ortamda düzeltmeden önce ikisi
       kırıktı. ROADMAP madde 8 bu doğrulamayla kapandı.

## Parça 180 — "devam eden oyun" kartları İKİ SEKMEDE AYRIŞMIŞTI

   - ✅ **Parça 180 — "devam eden oyun" kartları İKİ SEKMEDE AYRIŞMIŞTI
     (2 Eylül 2026; değişen: yeni `ui/devam_eden_govde.dart`,
     `ui/setup/setup_screen.dart`, `ui/live/live_games_tab.dart`,
     `test/live_games_test.dart`, `test/setup_screen_test.dart`,
     `test/setup_cloud_test.dart` + web ikizleri):**
     - **Kullanıcı 1.0.5'te (`Derleme 4a0a29b`) iki ekran görüntüsüyle
       bildirdi:** YZ sekmesinde kalan süre kendi alt satırındayken,
       Arkadaşınla sekmesinde durum etiketiyle aynı sağ sütunda ve
       "X açtı" yazısına biniyor.
     - **Kök sebep düzenin yanlış olması DEĞİL, doğrusunun ULAŞILAMAZ
       olması:** doğru şekil aynı günün erken turunda (#408) YZ kartında
       kurulmuştu ama `_DevamEdenGovde` olarak `setup_screen.dart`ın
       İÇİNDE, yani PRIVATE doğdu; Canlı kartı dokunulmadan kaldı. Web'de
       de aynı ayrışma vardı (`flex-col` ↔ `flex items-center`) — tek bir
       yapı hatasının iki platformdaki tekrarı.
     - **Ölçüm (320 px):** durum ve süre tek sağ sütunda toplanınca sütunun
       enini SÜRE belirliyor — "SIRA SENDE" 89,6 px, süre satırı **194,3
       px**. Daraltan etiket değil süre, ölçek 1,0'da bile.
     - **Çözüm:** gövde + tipografi ortak kaynağa (`devam_eden_govde.dart`).
       Aynı turda YZ kartındaki "Sıra: X" alt satırı kaldırıldı (kullanıcı
       isteği — yanındaki `SIRA SENDE` ile aynı şeyi söylüyordu; Canlı
       karttaki "X açtı" BENZEMEZ ve kalır) ve durum puntosu 13 → **15**
       (üçgen/nokta ölçüsü ona çapalı: 8×9/9×9 → 9×10/10×10, web SVG'si ve
       Dart path'i birlikte).
     - **CI DÜŞTÜ ve düzeltildi (aynı gün):** `setup_screen_test` →
       *"isim alanı sıkışmaz"* iddiası **0,710 < 0,75** verdi (ölçülen:
       130,2 → 92,5 px; öncesi 143,4 → 109,7 = 0,765). Eşik **0,70**'e
       çekildi. Bu bir susturma DEĞİL — üç ölçüm gerekçesi:
       (1) 0,75 tasarlanmış sınır değil CIRCIR'dı, o günkü değerin hemen
       altına konmuştu ve **herhangi bir** punto artışını bloke ediyordu
       (15 px → 0,710 gerçek, 14 px → 0,739 türetildi);
       (2) sol sütunda artık METİN YOK — daralmanın kurbanı "Sıra: X"
       satırıydı, bu turda kaldırıldı; geriye kalan `PlayerAvatarRow`
       SABİT genişlikte ve ölçekle büyümüyor;
       (3) daralmanın kaynağı meşru (durum etiketi ölçekle büyüyor,
       durdurmanın tek yolu ekran başına ölçek kısıtı olurdu — kural 1
       yasaklıyor).
       **Oranın kaybettiği koruma somut bir iddiayla YERİNE KONDU:** avatar
       şeridi iki ölçekte de sol alana SIĞMALI. Vekil bir sayı gevşerken
       koruduğu şeyin kendisi kilitlendi.
     - ⚠ **SESSİZ TEST ARIZASI YAKALANDI:** sıkışmayı ölçen iddia sol
       sütunu `find.ancestor(of: PlayerAvatarRow, matching: Column)` ile
       buluyordu. "Sıra: X" kalkınca sol taraf tek bir `PlayerAvatarRow`a
       indi — eni SABİT 36 px — ve bulucu DIŞ sütuna sıçrayıp kartın
       tamamını ölçerdi: test düşmez, **anlamsızlaşırdı**. Sol alan artık
       ortak gövdede anahtarlı (`kDevamEdenSolKey`). **Bir düzeni ölçen
       test, o düzenin İÇERİĞİ değişince yeniden okunmalı.**
     - ✅ **CİHAZDA DOĞRULANDI (3 Eylül 2026, kullanıcı — Appetize):**
       *"Sonuncu madde de ok."* Bu turun dört işi de (iPad paylaşımı,
       avatar 26, Son Oynananlar avatarları, kart düzeni) onaylandı.

## Parça 179 — zoom'da kalıcı 10 px çerçeve + filigranların yazı ölçeğiyle bölgeyi taşırması

   - ✅ **Parça 179 — zoom'da kalıcı 10 px çerçeve + filigranların yazı
     ölçeğiyle bölgeyi taşırması (2 Eylül 2026; değişen:
     `ui/game/board_widget.dart`, `ui/game/game_screen.dart`,
     `ui/live/online_game_screen.dart`, `test/board_zoom_test.dart`,
     `test/text_scale_test.dart`):**
     - **Kullanıcı APK'da bildirdi (ekran görüntüsüyle):** *"App'de
       zoomdayken kenarlarda çerçeve duruyor. Web'deki gibi yuvarlak
       kenarlı alanın tamamına kadar gitmeli. Web'e bak, aynısını uygula.
       Bir de en büyük fontta bölge watermarklar da büyüyüp bölgenin
       dışına taşıyor."*
     - **A) ÇERÇEVE — fark YAPISALDI, değer değil.** Kural gereği önce web
       okundu:

       | | Web | Port (önce) |
       |---|---|---|
       | Kırpan kutu | kartın TAMAMI (`inset-0`) | kart − 10 px |
       | 10 px dolgu | transform'un İÇİNDE | transform'un DIŞINDA |

       ÖLÇÜLDÜ: kart 390×390 iken portun kırpan kutusu **10..380** —
       dört kenarda ölçeklenmeyen, kaydırmayla da kaybolmayan bir çerçeve.
       Web'de dolgu `data-board-grid`in içinde (`p-[10px]`) ve transform
       onun üzerinde, yani çerçeve zoom'la ölçeklenip kaydırmayla ekrandan
       çıkıyor.
     - **Düzeltme = web'in katman sırasının birebir portu:**
       `Listener → ClipPath(kart) → Transform → Padding(10) → ızgara`.
       Kırpma artık kartın kendisi (üst iki köşe yuvarlak, web
       `inset(0 round 18px 18px 0 0)`).
     - **Matematiksel yan etkisi VAR ve atlanmadı:** ölçeklenen kutu artık
       ızgara değil KART, yani `toggleAt`/`panBy`e verilen boyut görünür
       kare olmalı ve odak `kBoardPad` eklenerek ızgara uzayından tahta
       uzayına çevrilmeli. Verilmeseydi izinli öteleme 20 px kısa kalırdı —
       1 Eylül'de web'de tam bu sınıftan bir hata yaşanmıştı.
     - **Parite ÖLÇÜLDÜ, varsayılmadı:** web'de (görünür kare 366 px) en uç
       ötelemede ızgara elemanının sağ kenarı görünür kareninkine tam
       oturuyor (378 = 378), yani öteleme −366 = −(kare genişliği). Portta
       düzeltmeden sonra −390 = −(kare genişliği 390). Aynı kural.
     - **`_zoomClipSlack` (≈3.5 px) KALDIRILDI.** Var olma sebebi "dolgu
       kırpmanın dışında"ydı; artık dış hattın ≤2.5 px'lik taşması kırpma
       sınırından ≥10 px (zoom'da ≥20 px) içeride. Web de tam bu gerekçeyle
       pay taşımıyor. Onu iddia eden test SİLİNMEDİ, aynı değişmezi
       MESAFEYLE ölçen bir testle değiştirildi.
     - ⚠ **Yanındaki test SESSİZCE BOŞA DÜŞMÜŞ.** Rozetin kırpılmadığını
       iddia eden test `ClipRect && clipper != null` arıyordu; görünür kare
       `ClipPath`e dönünce predicate hiçbir şeye uymaz oldu ve test yeşil
       kalarak bir şey kanıtlamamaya başladı. Ayırt edici ızgaranın kendi
       transform anahtarına çevrildi. **Ders: bir widget TİPİNİ değiştiren
       her düzeltmede, o tipi arayan testleri de ara** — yeşil kalmaları
       düzeltmenin doğru olduğunu değil, testin körleştiğini gösterebilir.
     - **B) FİLİGRANLAR.** Köşe numarası / "X2" / merkez "X3" puntoları
       `fluidSize(screenWidth, …)` ile GEOMETRİDEN türüyor ama sistem yazı
       ölçeği onları ayrıca çarpıyordu; `OverflowBox` içinde oldukları için
       de kırpılmadan bölgeden taşıyorlardı. ÖLÇÜLDÜ (tavan 1,3; köşe
       rakamı ↔ 4×4 blok kenarı): **320 px %115 · 360 px %101 (ikisi de
       taşıyor)** · 390 %93 · 412 %88 · 430 %84. "X2" (≤%69) ve "X3"
       (≤%84) taşmıyordu ama %30 büyüyorlardı.
     - **Çözüm `textScaler: TextScaler.noScaling`** — üçüne birden.
       ⚠ Bu, `mobile/CLAUDE.md` kural 1'in ("ekran başına ölçek kısıtı
       YAZMA") ihlali DEĞİL: o kural OKUNAN metni korur, bunlar puntosu
       geometriden türeyen dekoratif zemin şekilleri (ikon gibi).
       Büyütmek okunurluğa bir şey katmıyor, yalnızca bölge sınırını
       bozuyor. Ve ölçüt web: orada `clamp()` px tabanlı, tarayıcı tüm
       SAYFAYI zoom'lar — yani sabitlemek pariteyi KURUYOR. Yalnızca
       taşanı düzeltmek ikisini web'den ayrık bırakırdı, o yüzden üçü de.
     - **İki negatif eş de koşuldu:** filigran sabitlemesi kaldırılınca
       yeni test *"X2 filigranı ölçekle büyümüş (73,4 → 95,5)"* ile,
       dolgu tekrar dışa alınınca zoom testi *"görünür karenin içinde tam
       dolgu kadar durmalı"* ile düşüyor.
     - ⚠ **Testin kendisi ilk yazılışta yanlış kuruldu ve ölçüm düzeltti:**
       köşeye çift dokunmak odak ötelemesi yarattığından mesafe 20 yerine
       −3,1 çıktı. Kurulum "ötelemeyi 0'a daya, sonra ölç" hâline geldi.
     - **Doğrulama:** `dart analyze` temiz · `flutter test` 701 → **702**.

## Parça 178 — şerit ÇEVRİMDIŞIYKEN iki satıra düşüyordu; "taşma yok" testi bunu göremez

   - ✅ **Parça 178 — şerit ÇEVRİMDIŞIYKEN iki satıra düşüyordu; "taşma
     yok" testi bunu göremez (2 Eylül 2026; değişen:
     `ui/game/board_widget.dart`, `test/text_scale_test.dart`):**
     - **Kullanıcı sordu** (punto turundan hemen sonra): *"Bizim senaryoda
       çevrimdışı konuşmadık. O da gelince ne oluyor? 2 satıra gelip o
       alanı büyütüyor mu?"* — cevap EVET'ti. Bütün punto ölçümleri
       çevrimiçi hâl için yapılmıştı; "Çevrimdışı" beşinci öğe olarak
       girince şerit **48 → 96 px**'e çıkıyordu.
     - **KÖR NOKTA, dersin kendisi:** `Wrap` TAŞMAZ, **sarar**. Mevcut test
       ("tahta alt şeridi 1,3 ölçeğinde TAŞMIYOR") `online: false` ile
       koşuyordu ve YEŞİLDİ — çünkü iddiaları "taşma hatası yok" ve "üç
       metin görünür"dü; ikisi de şerit iki satıra düşmüş hâlde DE doğru.
       Sessiz bozulmayı ancak **konum** ölçen bir iddia yakalar (aynı ders
       30 Ağustos'ta `tap_target_test` için de alınmıştı: kutu BOYUTU ölçen
       test, kümelenmeyi göremedi).
     - **ÖLÇÜLDÜ — tek satır için gereken en az genişlik** (ikili arama):

       | Senaryo | Gereken |
       |---|---|
       | yerel oyun, çevrimiçi, 1,0 ve 1,3 | 240 px |
       | yerel oyun, ÇEVRİMDIŞI, 1,3 | 282 px |
       | Canlı oyun, çevrimiçi, 1,3 | 305 px |
       | Canlı oyun, ÇEVRİMDIŞI, 1,0 | 336 px |
       | Canlı oyun, ÇEVRİMDIŞI, 1,3 | **405 px** |

       Yani asıl offline hâl (yerel/YZ oyunu — offline oynamak bir ÖZELLİK)
       her telefonda güvendeydi; patlayan tek bileşim **Canlı oyun +
       bağlantı kaybı**: 320/360/390 px'te iki satır.
     - **Ayrım ölçmeden görünmüyordu:** "Mesajlaşma" yalnızca Canlı oyunda
       çizilir. İlk ölçüm onu her durumda geçirdiği için sorun olduğundan
       GENİŞ görünüyordu; kırılım yapılınca kapsam daraldı.
     - **Çözüm (kullanıcı seçti):** çevrimdışıyken "Mesajlaşma" ETİKETİ
       düşer, ikon ve okunmamış sayacı kalır. Gerekçe: o anda mesaj zaten
       gönderilemiyor, ikon okumak için duruyor, asıl bilgi olan sayaç hiç
       kaybolmuyor. Eşik 405 → ~348 px.
     - **Sonuç ölçüldü:** 320@1,0 · 360@1,3 · 390@1,3 → hepsi 48 px.
       320@1,0 vakası düzeltmeden ÖNCE de iki satırdı (normal fontta!) ve
       yan fayda olarak kapandı.
     - ⚠ **BİLİNEN SINIR: 320 px + tavan HÂLÂ iki satır.** Gizlenmedi —
       test bunu AÇIKÇA iddia ediyor (`isFalse`), yani bir gün düzelirse
       test düşer ve notlar güncellenir. "Sessizce düzeldi sanmak" bu
       projede iki kez yanlış çıktı.
     - ⚠ **WEB İKİZİ BİLEREK DEĞİŞMEDİ** — parite "aynı kod" değil "aynı
       sonuç": ölçüldü ki `Board.tsx` şeridi 320 px'te bile çevrimdışıyken
       tek satır (48 px), çünkü web'de sistem yazı ölçeği diye bir şey yok
       (tarayıcı tüm SAYFAYI zoom'lar). Web'de çözülecek bir sorun yokken
       etiket kaldırmak yalnızca bilgi kaybı olurdu. Bu, "ikiz dosyalar
       birlikte değişir" kuralının bilinçli istisnası ve gerekçesi hem
       burada hem kodda yazılı.
     - **Negatif eş koşuldu:** düzeltme kaldırılınca yeni test tam beklenen
       mesajla düşüyor (*"360.0 px, ölçek 1.3, ÇEVRİMDIŞI: şerit iki satıra
       düştü"*). Mevcut 2. test de düzeltmeyle birlikte DÜŞTÜ ve doğru
       düştü — çevrimdışıyken metin yerine artık İKONU arıyor
       (`ValueKey('chat-icon')`; sınıf private olduğundan tip olarak
       aranamıyor).
     - **Doğrulama:** `dart analyze` temiz · `flutter test` 700 → **701**.

## Parça 177 — sistem yazı boyutunun ÜÇÜNCÜ hata sınıfı: sabit genişlikli kutuda SARMA

   - ✅ **Parça 177 — sistem yazı boyutunun ÜÇÜNCÜ hata sınıfı: sabit
     genişlikli kutuda SARMA (1 Eylül 2026; YENİ dosya
     `test/text_wrap_test.dart`; değişen: `ui/text_scale.dart`,
     `game_over_modal.dart`, `leaderboard_modal.dart`,
     `game_history_modal.dart`, `meaning_modal.dart`, `help_modal.dart`):**
     - **Kullanıcı bildirdi (ekran görüntüsüyle):** *"fontlarını büyüten
       kişilerde bitirme modalı puanları bölüyor."* Skor `241` ekranda
       `24`/`1`; başlıklar `KAL`/`AN`, `TOPLA`/`M`, `k-`/`lig`.
     - **Bu, tanımlı iki sınıfın HİÇBİRİ değil.** Taşma üretmiyor (ölçüldü:
       takımın tamamı ölçek 1,3'te koşturuldu → taşma **sıfır**, yani
       tavan+Wrap turu tutmuş) ve sıkışma da değil (bilgi kaybolmuyor,
       okunamaz hâle geliyor). Tavan ÇÖZMÜYOR.
     - **Envanter ÖLÇÜLDÜ** (gerçek fontlarla, 15 sabit genişlikli sütun):
       tavanda 10 nokta sarıyor; **dördü ölçek 1,0'da bile sarıyordu**.
     - **Test verisi de ölçüldü, uydurulmadı** — ilk taslakta "+12" ve
       "1000" gibi imkânsız değerler vardı: `leaguePoints` yalnızca
       -2/0/1/2 döndürüyor (yani k-lig katkısı en fazla iki karakter) ve
       100 taşlık torbayla skor üç hane. Buna karşılık `meanings.json`
       taranınca en çok anlamlı kelimenin **`çıkmak`, 54 anlam** olduğu
       çıktı — yani anlam modalindeki `54.` GERÇEK bir en kötü durum.
     - **Çözüm `ScaledCell`** (`ui/text_scale.dart`): kutu `scaledWidth` ile
       ölçekle büyür + `maxLines:1`/`softWrap:false` + `FittedBox` güvenlik
       ağı. `game_history_modal`'da zaten `softWrap:false` vardı — o sarmayı
       değil KIRPMAYI seçiyordu (bilgi kaybı); ScaledCell ikisini de çözer.
     - **⚠ TESTİN KENDİSİNDE ölçülmüş bir ders:** ilk negatif eş SESSİZCE
       GEÇTİ, çünkü test yanlış katmanı ölçüyordu — `FittedBox` tek başına
       bölünmeyi engelliyor, `scaledWidth`in işi ise metnin KÜÇÜLMEMESİ.
       İki mekanizma, iki ayrı iddia: kapı artık ikisini AYRI ölçüyor
       (bölünme + küçültme) ve negatif eşi gerçekten düşürüyor. Ders: bir
       düzeltme iki mekanizmadan oluşuyorsa negatif eş her ikisini de
       tek tek kaldırarak koşulmalı.
     - **Doğrulama:** 3 yeni test (envanter + negatif eş + GameOver'ın
       GERÇEK render'ı tavan ölçeğinde) + tam takım **696 test yeşil**,
       `dart analyze` temiz. Cihaz listesi: `mobile/TESTING.md` § 25.
       **Doğrulama SINIRI:** sınıf 2 (sessiz sıkışma) bu turda ÖLÇÜLMEDİ;
       web tarafındaki aynı desen (`w-[29px]` vb.) de ölçülmedi — orada
       sistem ölçeği metni büyütmüyor ama tarayıcının "en küçük yazı
       boyutu" ayarı aynı sınıfı doğurabilir.

## Parça 176 — zoom tanıtım balonu

   - ✅ **Parça 176 — zoom tanıtım balonu (1 Eylül 2026; YENİ dosya
     `test/zoom_hint_test.dart`; değişen: `flags_store.dart`,
     `board_widget.dart`, `game_screen.dart`, `online_game_screen.dart`,
     `setup_screen.dart`):**
     - **Kullanıcı isteği (birebir):** *"Sadece İlk oyun açılışında, açan
       kişide ve karşıdaki kişilerde 1 kereye mahsus bir balon çıksın.
       Tahtanın ortasında bir yerde boş kareye işaret eden bir balon…
       Deneyip büyütenlere bir daha gösterme. Hiç denememişse bir daha
       sefer tekrar göster. Deneme gösterimi bitirir."*
     - **Kural İKİ değere birden bakıyor**, tek bayrak yetmez:
       `zoomHintShown` (kaç açılışta gösterildi, tavan 2) + `zoomTried`
       (bir kez bile zoom yapıldı mı → sayaç ne olursa olsun bir daha
       çıkmaz). Karar tek noktada: `FlagsStore.shouldShowZoomHint`.
       "Gösterim", balonun EKRANA GELMESİDİR — nasıl kapandığı sayacı
       etkilemez; sayaç karar anında artıyor.
     - **Cihaz-yerel bayrak = "açan kişide ve karşıdaki kişilerde"**
       kendiliğinden sağlanıyor: sunucuya bir şey yazılmıyor, her cihaz
       kendi ilk açılışında görüyor.
     - **Balon "Buradan başla"nın kardeşi ama üç farkla:** metin uzun →
       kutu genişliği tahtanın %78'i ve metin sarılıyor; oyuncuya özgü
       değil → renk `kAccent`; hedef ev karesi değil MERKEZ (ipucu
       "herhangi bir boş kare" hakkında). Kuyruk aşağı bakıyor
       (`_HintTailDownPainter` — yataydaki ikiliyi üçe çıkarmak yerine
       ayrı sınıf). Konum yine hücre geometrisiyle (yüzdeyle DEĞİL).
     - **`GameScreen`e `storage` prop'u eklendi** (Canlı ekranda zaten
       vardı) — verilmezse balon hiç çıkmaz, yani testlerin/önizlemelerin
       yolu değişmedi ve `setup_screen.dart`'taki tek satır özelliğin açma
       anahtarı.
     - **Ölçülen tuzak:** `testWidgets` İÇİNDE `AppStorage.open`u beklemek
       testi ASTI (sahte zonda gerçek I/O tamamlanmıyor) — `tester.runAsync`
       ile açıldı. Bu, `mobile/CLAUDE.md`'nin tarama listesindeki
       "await newRepo(" kuralının aynısı; yeni dosya o kurala uyuyor.
     - **Doğrulama:** 6 yeni test (ilk açılış, ikinci açılış, tavan,
       denenmişse hiç, denenince anında kapanma + kalıcı bayrak, storage
       yokken sessizlik) + tam takım **693 test yeşil**, `dart analyze`
       temiz. Cihaz listesi: `mobile/TESTING.md` § 24 → "Tanıtım balonu".
       **Doğrulama SINIRI:** balonun dar telefonda taşıp taşmadığı widget
       testiyle KANITLANMADI — cihaz listesinde ayrı madde.

## Parça 175 — tahta zoom'u: çift dokunuşla 2× büyüt/küçült + parmakla pan

   - ✅ **Parça 175 — tahta zoom'u: çift dokunuşla 2× büyüt/küçült +
     parmakla pan (1 Eylül 2026; YENİ dosyalar
     `ui/game/board_zoom.dart`, `test/board_zoom_test.dart`; değişen:
     `board_widget.dart`, `game_screen.dart`, `online_game_screen.dart`,
     `pubspec.yaml` → `clock`):**
     - **Kullanıcı isteği (spec, birebir):** *"Sadece board'un içi çift tık
       yapılınca büyüyecek ve board'u elinle sürükleyebiliceksin. Diğer
       bütün alanlar sabit kalacak. Çift tıkla eski haline dönecek. Zoom
       halindeyken taş sürükleme bırakma, tek tıkla taş koyma/geri alma,
       vb mükemmel çalışmalı."* + iterasyonla kilitlenen kararlar:
       (a) *"mevcut tek dokunuşlar aynen kalmalı"* — tek dokunuş
       GECİKTİRİLMEZ (Flutter'ın `onDoubleTap`'i her tek dokunuşa ~300 ms
       ekler → reddedildi, elle algılayıcı yazıldı); (b) çiftin İKİNCİ
       dokunuşu yutulur, İLKİNİN yaptığı iş — koyulan taş dahil —
       OLDUĞU GİBİ KALIR: *"taşı geri almadan, koyduğu yerde bırakarak
       zoomlamak lazım."* Çift yalnızca BOŞ kareye dokunuşla başlar; taşa
       dokunuş (taslak geri alma / onaylı anlam penceresi) çift
       BAŞLATAMAZ ama İKİNCİ dokunuş olarak yutulabilir — ilk dokunuş
       taşı koyduysa parmağın altındaki hücre artık boş değildir, ikinci
       vuruş o taşı geri almasın.
     - **DÜZELTME DERSİ (aynı gün, kullanıcı reddetti):** ilk sürüm
       "dokunuş-1'in etkisini GERİ SAR" (`ZoomTapEffect` kayıtları +
       `applyZoomTapUndo`) ve "joker penceresini ~330 ms ERTELE"
       (`deferModal`) mekanizmalarını taşıyordu — kullanıcı ikisini de
       gereksiz buldu: *"taşı geri almadan, koyduğu yerde bırakarak"* ve
       *"joker tablosu... Bunun zoom olayıyla ne ilgisi var."* İkisi de
       SİLİNDİ; joker penceresi eskisi gibi ANINDA açılır (pencere
       açıkken ikinci dokunuş zaten tahtaya değil pencereye düşer) ve
       `game_screen_test.dart` origin/main ile BAYT BAYT aynıya döndü —
       "tek dokunuşlar aynen kaldı" iddiasının kanıtı. Tek kabul edilen
       davranış farkı: koyduktan sonra 300 ms İÇİNDE aynı noktaya ikinci
       dokunuş artık tanım gereği çift dokunuştur (geri alma değil zoom);
       koy→geri-al dizen dört test bu yüzden araya gerçekçi bir 350 ms
       koydu. Ders: bir jest özelliği eklerken "durumu bozmamak" için
       kurulan telafi mekanizması, kullanıcının zihinsel modelinden daha
       karmaşıksa muhtemelen yanlış katmandadır — önce sor.
     - **Mimari: layout değil PAINT matrisi** — `Transform` +
       `ClipRect` (görünür kare). `RenderBox.globalToLocal` ata
       transform'ları kendisi tersine çevirdiğinden mevcut stride
       matematiği (`_cellAtGlobal`, `_nearbyDraftCell`) DEĞİŞMEDEN doğru
       kaldı — backlog'un "koordinat çevrimi bozulur" endişesi bu yolla
       kökten çözüldü; widget testi bunu kanıtlıyor ("zoom altında
       sürükle-bırak nişan alınan hücreye iner").
     - **Ölçülen tuzak — görünmez hücre:** zoom'luyken rafın üstündeki bir
       nokta ters transform'da SANAL ızgara sınırları içine düşüyor; kapı
       (`_cellAtGlobal`'ın ClipRect kutusu kontrolü) olmasa rafa bırakılan
       taslak "görünmez bir hücreye" iner, rafa dönemezdi. Kapı + testi
       (`board_zoom_test` "RAFA sürüklemek") birlikte girdi.
     - **Ölçülen tuzak — `DateTime.now()` sahte saatte İLERLEMEZ:** çift
       dokunuş penceresi önce `DateTime.now()` ile yazıldı; `flutter test`
       ortamında `tester.pump` sahte saati ilerlettiği hâlde gerçek saat
       milisaniyeler içinde kaldığından üçüncü dokunuş ikinciyle
       "çift" sayılıp joker penceresini yuttu (GERÇEK test düşüşü).
       Çözüm `package:clock` → `clock.now()` (fake_async'e uyar);
       pubspec'e `clock: ^1.1.1` bu gerekçeyle girdi.
     - **Ölçülen tuzak — test tarafında iki düşüş:** (1)
       `TweenAnimationBuilder` hedefi pump edilen KAREDE değişir ve
       animasyon o karede t=0'dan başlar — tek `pump(100ms)` 180 ms'lik
       kapanışın ortasında (scale 1.0924) assert ediyordu; `doubleTapAt`
       artık pencereyi VE animasyon süresini ayrı ayrı ilerletiyor. (2)
       odak (3,3)'te offset −96 px ve hücre (1,1)'in MERKEZİ görünür
       karenin soluna taşıyor (ölçüldü: LTRB(-13.6, 62.4, …)) — dokunuş
       kırpılmış alana düşüp taşı hiç tutamıyordu; test odağı (0,0)'a
       alındı. Ders: zoom'lu bir testte `getCenter` transform SONRASI
       konumu verir ama o noktanın ClipRect İÇİNDE olduğunu ayrıca
       düşünmek gerekir.
     - **Jest ayrımı:** pan ham `Listener`'la (ev deseni, jest arenası
       yok); hit-test sırası çocuk→ata olduğundan taş sürüklemesi
       `_dragRef`i pan'den ÖNCE doldurur, doluysa pan hiç başlamaz. Pan
       bitince 120 ms'lik dokunuş-yutma penceresi (bayrak değil süre —
       ghost-click dersi: 10-18 px'lik pan'ler compat dokunuşu hâlâ
       üretir). ONAYLI taş zoom'a hiç karışmaz (anlam penceresi anında).
     - **Perf:** `AnimatedBuilder` prebuilt `child` ile — 169 hücre pan
       sırasında YENİDEN İNŞA EDİLMEZ (Parça 23 kuralı);
       `RepaintBoundary` bilinçli YOK (2×'te metin vektör-keskin
       kalmalı; blur'lar zaten NeoBox raster önbelleğinde).
     - **İki ekran birden** (`game_screen` ↔ `online_game_screen`) aynı
       PR'da, paylaşılan desen kuralı gereği. **Web'de karşılığı YOK ve bu
       BİLİNÇLİ bir port farkı** (backlog'daki "karar verilmeli" sorusunun
       cevabı): masaüstünde tarayıcı zoom'u var, dokunmatik web kitlesi
       küçük; istek mobil testçiden geldi.
     - **İKİNCİ APK TURU (aynı gün) — cihazda bulunan iki bulgu:**
       (1) *"Bölge çizgisi kenarlarda inceliyor"* — dış hat stroke'u (2.5)
       yolun merkezinde çizildiğinden ızgara kutusunun dışına yarım
       kalınlık taşıyor; zoom'dan önce kırpma OLMADIĞI için taşma 10 px'lik
       dolguya çiziliyordu, ClipRect tam kutudan kırpınca kenar çizgisi
       yarıya indi. Düzeltme: `_ZoomClipSlackClipper` — görünür kare
       zoom'lu taşmayı (2.5·2/2 + AA = 3.5 px) kapsayacak kadar payla
       kırpar; bedeli zoom'da kenarın 3.5 px geç kesilmesi (seçilemiyor).
       (2) *"Zoom sadece karelerde çalışıyor, kenarlar da dahil olmalı"* —
       dokunma yüzeyi yalnızca hücre GestureDetector'larıydı; Listener
       10 px'lik dolgunun DIŞINA taşındı (Padding artık `_zoomWrap`ın
       içinde) ve ekranlar hücre kutusuna DÜŞMEYEN dokunuşları
       (`_pointHitsCellBox` — boşluk/çerçeve) tahta dokunuşu sayıyor.
       ⚠ Ölçülen tuzak: karar İNİŞ noktasına göre verilmeli — parmak
       hücrede inip boşlukta kalkarsa hücre tanıyıcısı YİNE ateşler;
       kalkışa bakan ilk taslak aynı jesti İKİ kez sayıp tek dokunuşu
       "çift" yapardı (testi: "hücreye inen dokunuş tahta dinleyicisinde
       SAYILMAZ").
     - **ÜÇÜNCÜ APK TURU (aynı gün) — kırpmanın ikinci kurbanı:** kullanıcı
       *"kenarda kalan deneme sayıları kesiliyor"* dedi (iki telefonun yan
       yana fotoğrafı: yayındaki 1.0.4'te `+6` rozeti tam, test
       derlemesinde `+7`nin sol kenarı düz kesik). Sebep bir önceki turun
       payı DEĞİL, kırpmanın KAPSAMI: hamle rozeti `FractionalTranslation
       (-0.35,-0.35)` ile ızgara kutusunun ~10 px dışına taşıyor (zoom'da
       ~22 px) ve ClipRect'in İÇİNDEYDİ. Pay büyütmek yanlış çözüm olurdu —
       aynı pay kadar zoom'lu ızgara da taşıp kartın gövdesine sızardı.
       **Düzeltme:** `_zoomWrap` artık bir `unclipped` katmanı alıyor;
       rozet ızgarayla AYNI matrisi (tek tween — ikiye bölmek animasyon
       boyunca ayrıştırırdı) ama kırpmayı ALMIYOR. Ders: bir ağaca kırpma
       eklerken "kutunun dışına bilerek taşan" her katmanı say — bu tahtada
       ikisi vardı (dış hat çizgisi ve rozet), ilk turda yalnız biri
       görüldü. Testi YAPISAL (piksel değil): rozetin üstünde kırpıcılı
       ClipRect bulunmamalı + rozet gerçekten ızgaranın dışına taşmalı;
       negatif eşi koşuldu (rozet kırpmanın içine alınınca test düşüyor).
     - **Doğrulama:** 20 yeni test (`board_zoom_test.dart`: 3 birim +
       17 widget) + tam takım **687 test yeşil**, `dart analyze` temiz
       (tek info main'de de olan eski `tap_target_test` satırı).
       **Doğrulama SINIRI:** widget testleri cihaz hissini (çift dokunuş
       ritmi, pan akıcılığı, gerçek parmakla ıskalama) KANITLAMAZ —
       kullanıcı kararı: *"Bunu apk ile test edip sorunsuz olduğundan emin
       olmadan aab yapılmayacak."* Cihaz listesi: `mobile/TESTING.md`
       § 24.

   - ✅ **Parça 244 — kurulum kaynağı `DeviceStamp`e yazılıyor (#46-1, 13 Ekim
     2026; 19 Ekim / 1.1.4 treni, taslak PR).** Play Install Referrer'daki
     `utm_source` artık yalnız `funnel_events.land`a değil `FlagsStore.
     captureUtmSource`a (first-touch) da yazılıyor → `game_starts`,
     `game_finishes`, `guest_visits` ve `signup_utm_source` aynı kanalı
     taşır; admin Kaynak Hunisi'ndeki `app` satırı kanallara dağılır.
     Kararlar (kullanıcı, 13 Ekim): yarış → açılışta başlat, BEKLEME (bitmeden
     başlayan ilk oyun `app` kalır); eski cihaz → damga için bir kez oku, ayrı
     bayrak (`install_source_stamped`), `land` kanalına dokunma.
     `install_source_stamp.dart` + `bootstrap.dart` (`unawaited`).
     **Doğrulama:** `install_source_stamp_test.dart` (8 test: geçerli etiket,
     organik, bozuk dize, eski cihaz, first-touch, tek sefer, okuma düşerse
     bayrak yazılmaz, iOS okumaz). **SINIR:** gerçek Play referrer'ı cihazda
     denenmedi (yalnız mağaza kurulumunda çalışır) → `testing-olcum.md` §33.
     Gizlilik metni: aynı anonim kodla zaten giden tablolara yazılıyor, yeni
     veri türü yok; `LegalContent.tsx` "kaynak etiketi" cümlesi ayrıca
     okunacak (açık). iOS satırları `app` kalır.

**12 Aralık 2026 (ikinci tur):** Kart başlıkları "Yapay Zekaya Karşı" / "Arkadaşınla Canlı" oldu (web #1048 ile birlikte; `setup_mode_cards_parity_test` web kaynağını okur, bu yüzden web yarısı bu PR'a da girdi). Hamle Avı ikonu `KIcon` kabıyla aynı (28 px kap + 26 px); **#1040'taki Kelime Avı düğmesi de AYNI kabı kullanmalı** (merge sırasında çakışma çözülürken kontrol et).

**12 Aralık 2026 (üçüncü tur, kullanıcı):** altı çizgili k ikonu (`KIcon`, `k_icon_data.dart`) KALDIRILDI — "çok beğenmedim"; kartlarda sistem emojisi 🤖 / 👫 (önce 🧑‍🤝‍🧑 idi; iPhone'da aynı cinsiyetten iki kişi çizdiği için 👫, kullanıcı ekran görüntüsü) (`kModeCardLocalIcon`/`kModeCardLiveIcon`, web `SetupModeCards.tsx` ile `setup_mode_cards_parity_test` kilitler). Çizgi (2D) robot/kişi/balon/dalga önerileri elendi ("standart sistem emojisi daha iyi ve renkli"). Web yarısı #1049 (ve bu PR'a da girdi: parite testi web kaynağını okur).
