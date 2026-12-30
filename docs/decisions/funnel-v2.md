# Ölçüm v2 — tek olay tablosu, tüm platformlar (PLAN, 24 Eylül 2026)

> Durum: **PR 1 (sunucu + web) YAPILDI; gizlilik metni yarısı PR #626'da
> (dondurmayı bekliyor), mobil (PR 2) BEKLİYOR** (24 Eylül 2026). Kullanıcı kararı: *"Kendi tablomuz ve (a),
> planı yaz. Ayrıca tabloda revisit de görmek istiyorum. 2+ kaç kişi?"* Bu
> dosya uygulanırken güncellenir; bittiğinde "PLAN" başlığı kalkar ve dosya
> bir karar kaydına döner. Uygulamanın kaydı: aşağıda "PR 1 — ne yapıldı".

## Neden

Kaynak Hunisi (`admin_source_funnel`) dört ayrı kaynaktan besleniyor
(`guest_visits`, `game_starts`, `game_finishes`, `profiles`). Bu kaynaklar
farklı tarihlerde başlamış (21 Ağu · 22 Ağu `is_guest` · 31 Ağu `anon_id`),
her biri "kişi"yi farklı tanımlıyor ve mobil uygulamayı yarım görüyor
(ziyaret yok, cihaz kodu yok, her şey `app` → "Diğer"). 24 Eylül'de aynı gün
üç tur yama yapıldı (#621 Kişi/Oyun, #622 Oynayan Üye) ve kullanıcı yine
*"bu rakamlara hâlâ güvenemiyorum"* dedi. Ölçülen hatalar:

- 90 günlük "Bitiren 5" gerçekte **321 misafir bitişi**ydi; 167'sinde cihaz
  kodu yoktu (kampanya kodun eklenmesinden önceydi).
- "Başlatan 121" gerçekte **en az 214**'tü (21–26 Ağu'da 108 başlangıç
  `is_guest` bayraksızdı, 20 Ağu hiç kaydedilmemişti).
- TOPLAM satırı web ile uygulamayı farklı ölçülerle topluyordu (üye oranı
  %2,8 göründü, web için gerçekte %2,0).

Karar: yamaya DEVAM ETME, ölçümü baştan kur. Pazarlama Play yayını ile
başlayacak (*"Gerçek resmi göremezsek başarılı olamayız"*).

## Kullanıcının istediği tablo

Kanal × platform (web · iOS · Android) satırları, sütunlar:

| # | Sütun | Tanım |
|---|---|---|
| 1 | **Land** | Pencerede İLK KEZ gelen cihaz (web: ilk sayfa, uygulama: ilk açılış) |
| 2 | **Geri gelen (2+ gün)** | Bu cihazlardan land gününden SONRA en az bir başka gün açan |
| 3 | **Üye** | Bu cihazlardan hesap açan |
| 4 | **Oyun başlatan** | Bu cihazlardan en az bir oyun başlatan (misafir ya da üye fark etmez) |
| 5 | **Oyun bitiren** | Bu cihazlardan en az bir oyun bitiren; yüzdesi **Oyun başlatan**'a göre |

2–4'ün yüzdesi Land'e göre, 5'inki Oyun başlatan'a göre. **KOHORT**: bütün
sütunlar AYNI cihaz kümesini sayar (pencerede land edenler), yani oran
tanım gereği ≤ %100 ve iki birim (kişi ↔ oyun) yan yana gelmez. Oyun
adetleri ikincil bir görünümde (Oyun / Kişi) kalabilir.

## Kararlar

1. **Kendi tablomuz, üçüncü taraf YOK.** Firebase Analytics uygulamada kurulu
   ama web'e GA4 eklemek cookie + onay penceresi ister ve veri Google'da
   durur. Firebase uygulamada kendi işini yapmaya devam eder, huni ona
   bağlanmaz.
2. **Cookie YOK.** Kimlik = cihazda duran rastgele anonim kod. Web:
   `localStorage['kelimeki:anon-id']` (`utils/visitTracking.ts`, bugün de
   var). Uygulama: `FlagsStore.anonId()` (bugün hata telemetrisi için var).
3. **Mobil ölçüm (a) seçeneğiyle:** incelemedeki Play #19'a GİRMEZ; #19
   onaylandıktan sonraki İLK güncellemeye girer. **Pazarlama bütçesi o
   güncelleme yayına girince açılır** (kullanıcı kararı). Kapı: yeni admin
   tablosunda Android satırlarının gerçek veriyle görünmesi.

## Veri modeli (tek tablo)

```
funnel_events
  anon_id    uuid        -- cihaz kodu; HESAP KİMLİĞİ YOK (user_id kolonu YOK)
  platform   text        -- 'web' | 'ios' | 'android'
  event      text        -- 'land' | 'visit' | 'signup' | 'game_start' | 'game_finish'
  channel    text null   -- YALNIZCA 'land' satırında dolu (tek kaynak)
  day        date        -- Europe/Istanbul günü; SAAT TUTULMAZ (aşağı bkz.)
  app_version text null
```

- `land`: cihaz başına TEK satır (unique `anon_id` where `event='land'`).
  Kanal yalnızca burada durur; öteki olaylar kanala `anon_id` üzerinden
  land satırından bağlanır → "hangi kanal" sorusunun tek cevabı olur.
- `visit`: cihaz × gün başına TEK satır (unique `anon_id, day`). "2+ gün"
  sütunu bundan: land gününden farklı ≥1 `visit` günü.
- `signup`, `game_start`, `game_finish`: her olay bir satır (oyun adetleri
  ikincil görünüm için gerekli).
- **Neden saat değil gün:** `signup` satırının saati `profiles.created_at`
  ile eşleştirilirse cihaz kodu hesaba bağlanabilirdi — Gizlilik 6. bölümün
  "anonim kod hesabınızla ASLA eşleştirilmez" taahhüdü. Gün çözünürlüğü
  kohort için yeter, eşleştirmeyi pratikte imkânsız kılar.
- Yazma yolu: `log_funnel_event(...)` RPC'si (`security definer`, `anon` +
  `authenticated` execute). Tabloya doğrudan grant YOK (istemci okumuyor).
  RPC `land`ı idempotent yazar, `visit`i günde bir, bilinmeyen `event`/
  `platform`u reddeder, `land`ı olmayan cihazın öteki olaylarını da kabul
  eder (sıra garantisi yok) ama raporda o cihaz land kümesinde olmadığı
  için sayılmaz.
- Okuma: `admin_funnel(p_days, p_platform default null)` — `is_admin()`
  kapısı, kanal × platform satırları, yukarıdaki beş sütun + oyun adetleri.

## Kanal — platform platform

| Platform | Kaynak | Değer |
|---|---|---|
| Web | `?ref=` ilk temas (`captureUtmSource`, bugünkü mekanizma) | etiket ya da `direkt` |
| Android | **Play Install Referrer** — reklam linki `...&referrer=utm_source%3Dinstagram`; ilk açılışta okunur | etiket ya da `play-organik` |
| iOS | Apple kişi bazında vermiyor (MMP + ATT izni gerekir — yapılmayacak) | `app-store` |

iOS'ta kanal kırılımı App Store Connect → Analytics → **Kampanyalar**'dan
(`ct=` parametreli App Store linkleri) toplu okunur. Admin tablosunda iOS
tek satırdır ama sütunları (land → bitiren) TAM ölçülür.

⚠ **Aynı insan web + uygulama = iki cihaz.** Hesaba bağlamadığımız için
birleştirilemez; bilinçli kabul.

## Mevcut kullanıcı tuzağı

Yayından sonraki ilk açılışta HER cihaz `land` yazar — eski kullanıcılar
"yeni gelen" gibi görünür ve ilk haftaların kohortunu şişirir. Çözüm:
cihazda ölçüm v2'den ÖNCE iz varsa (web: `kelimeki:anon-id` zaten var;
uygulama: `anonId` ya da onboarding bayrağı zaten var) `land` satırı
`channel = 'mevcut'` ile yazılır ve rapor bu kanalı kohorttan çıkarır.

## İş sırası

1. **PR 1 — sunucu + web (hemen, dondurmadan bağımsız):**
   migration (`funnel_events` + iki RPC, grant'ler) · `utils/funnelEvents.ts`
   (saf: olay adı/platform/kanal türetme) + `main.tsx`'te land/visit
   (kapı kararından ÖNCE — karşılama katmanı ve SPA ikisi de sayılsın) +
   signup/game_start/game_finish çağrı yerleri · yeni admin tablosu
   ("Huni v2", Kaynak Hunisi'nin YANINDA; eskisi yerinde kalır — sonra
   "Kanal → Üye Kalitesi"ne dönüştü, 4. adım) ·
   `npm run verify-funnel-events` · `PrivacyModal` + `/gizlilik/` metni.
2. **PR 2 — mobil (Play #19 onayından SONRA, ilk güncelleme):** aynı RPC,
   `FlagsStore.anonId()`, ilk açılış = land, uygulama öne gelişi = visit,
   `play_install_referrer` paketi (Android), iOS sabit kanal. Olay/platform
   adları web kaynağından okunarak parite testi (`funnel_events_parity_test.dart`
   → `web-ci.yml` `paths`'e `src/utils/funnelEvents.ts`). ROADMAP "Sıradaki
   sürüme binecekler" satırı. **Beyan formları büyük ihtimalle DEĞİŞMEZ**
   (24 Eyl 2026'da okundu): Play Data safety zaten "Device or other IDs →
   `anon_id`" ve "App interactions → ziyaret ve oyun başlangıç olayları"
   (Analytics) diyor; App Store gizlilik etiketi zaten "Device ID" ve
   "Product Interaction — Not Linked, Analytics" diyor. `funnel_events` aynı
   türler, aynı amaç, hesaba bağlı değil. Uygularken doğrulanacak TEK şey:
   Play Install Referrer'ın ayrı bir beyan gerektirip gerektirmediği →
   `marketing/play-store/console-formlari.md`.
3. **Pazarlama kapısı:** PR 2'nin sürümü Play'de yayında + admin tablosunda
   Android land satırı görünüyor → bütçe açılır.
4. **Emeklilik:** ~~Huni v2 30 gün veri topladıktan sonra Kaynak Hunisi
   kaldırılır (`admin_source_funnel` + tablo bileşeni).~~ **Değişti (24 Eylül
   2026, kullanıcı: *"V1'i de farklı bir bakış açısı için modifiye edip
   tutmak mümkün mü?"*):** Kaynak Hunisi AYNI GÜN "Kanal → Üye Kalitesi"ne
   dönüştü (`admin_member_quality`) — güvenilmez misafir sütunları atıldı,
   sağlam olan üye yarısı kohort olarak kaldı (kayıt etiketi hesaba tek
   seferlik yazılıyor, oyunlar hesaba bağlı; geçmişi de tutarlı). İki tablo
   iki ayrı soruya bakıyor: Huni v2 "yeni gelen cihaz ne yaptı", Üye Kalitesi
   "hangi kanal değerli üye getirdi". `admin_source_funnel` veritabanında
   çağrılmadan duruyor. `guest_visits`
   KALIR (cihaz/OS tabloları onu kullanıyor), `game_starts`/`game_finishes`
   kendi admin kullanımları taranıp karar verilir.

## PR 1 — ne yapıldı (24 Eylül 2026)

**Gizlilik metni PR 1'e GİREMEDİ — plan ikiye bölündü** (kullanıcı kararı:
*"ikiye böl"*). Metni değiştirmek "Son güncelleme" tarihini değiştirmek
demek; `mobile/app/test/legal_text_test.dart` port kopyasının tarihini web
kaynağından okuyup karşılaştırıyor, yani `legal_modals.dart` da AYNI PR'da
değişmeli → `mobile/app/` → mobil derleme → dondurma (ROADMAP #33 aynı
duvara çarpmıştı). Çözüm: web YALNIZCA metnin bugün zaten saydığı olayları
yazar — (1) her ziyaret → `land`/`visit`, (2) YZ oyunu başlangıcı (girişli
dahil) → `game_start`, (4) misafir bitişi → `game_finish`. `signup` ve üye
bitişi `FUNNEL_MEMBER_EVENTS_ENABLED` bayrağının arkasında; çağrı yerleri
(`AuthModal`, `App.tsx`) hazır. Kalan iş: ROADMAP **#36** → **PR #626**
(24 Eylül 2026): Gizlilik 6. bölüme (6) hesap açılışı + (7) girişli YZ
bitişi eklendi (olay türü, platform, sürüm, GÜN; hesap kimliği ve saat YOK),
(4)'ün "anonim kod ORAYA yazılmaz" cümlesi "o kayda" diye daraltıldı ki (7)
ile çelişmesin, bayrak `true`. Merge'ü Play #19'u bekliyor (`legal_modals.dart`).
⚠ Bu arada admin tablosunun **Üye** sütunu "—" gösterir ve **Bitiren**
yalnızca misafir bitişini sayar (tablonun altındaki not ve `?` metni söylüyor).

**Uygulanan kararlar (plandan ayrılan ya da planın açık bıraktığı):**

- **Gün sunucuda hesaplanır** (`now() at time zone 'Europe/Istanbul'`),
  istemci gün göndermez. İstemcinin günde-bir damgası da İstanbul günüyle
  (sabit UTC+3) tutulur — UTC tarihiyle tutulsaydı 00:00-03:00 arası açılış
  bir önceki günün damgasına takılıp kaybolurdu.
- **Birincil anahtar uuid, sıralı DEĞİL** ve `created_at` YOK: artan bir
  sayı gün içindeki sırayı, dolayısıyla `profiles.created_at` ile
  eşleştirmeyi geri getirirdi (planın "saat değil gün" gerekçesinin aynısı).
- **"Önceden iz var mı"** = `kelimeki` önekli herhangi bir `localStorage`
  anahtarı ya da Supabase oturumu, bu sayfa HİÇBİR ŞEY yazmadan okunur
  (`?ref=` yakalaması da bir `kelimeki:` anahtarı yazdığı için ondan ÖNCE).
  Huni v2'nin kendi anahtarları (`funnel-v2:*`) bilerek öneksiz: iz
  sayılsalardı yarıda kalan bir `land` ikinci yüklemede "mevcut"a dönerdi.
- **Land kanalı ilk kararda DONAR**, gönderim düşerse aynı kanalla tekrar
  denenir (`planLand`).
- **Bot:** planın "ilk sürümde filtre yok"u Instagram ön-yüklemesi gibi
  TAHMİNE dayalı süzgeç içindi. Kendini bot olarak TANITAN istemci
  (`isBotUserAgent`) ve `navigator.webdriver` yazılmaz: bir kohort hunisinde
  hiçbiri "gelen kişi" değil. `guest_visits` botları damgalı saklamaya devam
  ediyor, kıyas oradan yapılabilir.
- **7 günlük terk yolu `game_finish` DEĞİL** — süre dolması "bitirdi" demek
  değil. Canlı oyun başlangıcı da yazılmıyor (metnin (2)'si yalnızca YZ
  oyununu sayıyor; Canlı zaten üyelik ister).
- **Taşma freni:** cihaz başına günde 200 satır (uç `anon`a açık).
- `mevcut` satırları RPC'den döner, istemci kohort toplamına katmaz; tablonun
  altında "Eski cihaz (kohort dışı)" olarak görünür (yayın sonrası ilk
  günlerde `guest_visits` ile kıyaslamak için).
- Kapı: `npm run verify-funnel-events` (CI'da) — saf kararlar, olay/platform
  listelerinin SQL ↔ TS birebirliği, bayrağın metin güncellenmeden açılamaması,
  `main.tsx`'te çağrının kapı kararından önce durması.

## "Üye" sütunu 0 — okuma (30 Eylül 2026)

Kullanıcı: *"Bu tablodaki üye satırı çalışıyor mu? 0 olması normal mi?"*
Canlıdan: 24 Eyl'den beri açılan 11 hesabın 10'u `signup_utm_source='app'`
(uygulamadan; oyunları iOS/Android), 1'i yalnızca iOS izli. Web'de
`signup_events` 4 `started`, 0 `completed` — yani web'den TAMAMLANAN kayıt
yok, 0 DOĞRU. Uygulamanın kayıtları #659 (5 Ekim treni) gelene kadar bu
tabloda görünmez. ⚠ Web `signup` satırının yazıldığı canlıda HENÜZ
GÖRÜLMEDİ (hiç web kaydı olmadı); kod yolu (`AuthModal` → `funnelEvent`)
ve sunucu kabulü okundu. Kullanıcı kararı: *"Gerek yok çalışıyordur. Daha
sonra bakarım tekrar"* — ilk web kaydında satırın düştüğüne bakılacak.

## PR 2 — mobil (27 Eylül 2026, 5 Ekim treni)

Kullanıcı: *"Huni v2 5 Ekim'de var mı? Yoksa dahil edelim"* — planda "Play
#19'dan sonraki ilk güncelleme" diye bekliyordu, trene alındı. Kod:
`mobile/app/lib/src/data/funnel_api.dart`; kayıt `mobile/docs/parca-log.md`
→ Parça 216.

**Plandan ayrılanlar:**

- ~~**Play Install Referrer YOK** (kullanıcı: *"önce kanalsız"*).~~
  **DEĞİŞTİ (30 Eylül 2026, kullanıcı: *"Referrer'ı 5 Ekim trenine
  ekle"*):** Android'de yeni cihazın `land` kanalı Play Install
  Referrer'daki `utm_source` (`data/install_referrer.dart` +
  `channelFromInstallReferrer`, Parça 218). Zincir: kullanıcı reklamdan
  `kelimeki.com/?ref=meta-reel`e gelir → mağaza rozeti etiketi Play linkine
  `referrer=utm_source%3Dmeta-reel%26utm_medium%3Dweb` olarak ekler
  (`taggedStoreUrl`) → kurulum sonrası ilk açılışta uygulama okur. Organik
  (`google-play`/`organic`), bozuk ya da web kalıbına uymayan etiket → `app`.
  Okuma düşerse (Play Hizmetleri yok, 5 sn zaman aşımı) → `app`, açılış
  bozulmaz. Eski cihaz referrer'a BAKILMADAN `mevcut`. ⚠ Etiket YALNIZCA
  `funnel_events`e yazılır, `DeviceStamp`e DEĞİL (öteki üç tablo — kayıt/
  oyun satırları — `app` kalır; kapsamı bilerek dar tutuldu). ⚠ Yalnızca
  YAYINDAN SONRAKİ kurulumlar ölçülür, geriye dönük veri yok.
- **Kanal `app`, `app-store`/`play-organik` DEĞİL.** Panelin
  `sourceChannel`ı (`adminGroups.ts`) yalnızca `app`i tanıyor ("Mobil
  Uygulama"); plandaki iki etiket "Diğer"e düşerdi. Platform zaten ayrı
  sütunda, bilgi kaybı yok. Deep link'ten bir `?ref=` yakalanırsa
  (`DeviceStamp.source`) o kazanır — web `decideLandChannel` ile aynı.
- **"Önceden iz" = oturum VAR ya da tanıtım görülmüş ya da anonim kod
  ÜRETİLMİŞ** (`hasPriorAppTrace`). ⚠ Bootstrap'ta `errorReporter` anonim
  kodu açılışta üretiyor; iz ondan ÖNCE okunmazsa her yeni kurulum
  `mevcut` sayılırdı. Sıra `bootstrap.dart`ta yazılı ve testli.
- **`visit` = açılış VE öne geliş** (İstanbul günü başına bir). Web'de her
  sayfa yüklemesi; uygulamada arka planda günlerce açık kalan süreç de
  ertesi gün "döndü" sayılabilsin diye.
- `game_finish` yalnızca `GamesRepo.recordFinished` — 7 günlük terk
  (`recordAbandoned`) web'deki gibi DIŞARIDA. Canlı oyun da dışarıda.

**Beyan formları:** değişmedi (yukarıdaki "Beyan formları büyük ihtimalle
DEĞİŞMEZ" okuması geçerli). **Install Referrer (30 Eyl) için okuma:**
yazılan tek şey kurulumun KAMPANYA ETİKETİ (`meta-reel` gibi), aynı
`land` satırında, hesaba bağlı değil, amaç Analytics — zaten beyan edilmiş
"App interactions (Analytics, not linked)" türünün içinde; ham referrer
dizesi, tıklama/kurulum zamanları SAKLANMIYOR. Yeni bir veri türü YOK →
Play Data safety değişmez. (Kütüphane `BIND_GET_INSTALL_REFERRER_SERVICE`
iznini manifest'e kendisi ekliyor — "tehlikeli" izin değil, kullanıcıya
sorulmaz.)

## Açık sorular (uygulamaya başlarken)

- "Land" web'de karşılama katmanı mı yoksa uygulama mı sayılır? Plan:
  ikisi de (ilk sayfa ne olursa). Yolculuk tablosu hangisi olduğunu zaten
  ayırıyor.
- Bot/tarayıcı ön-yüklemesi (Instagram uygulama içi tarayıcı): ilk sürümde
  filtre YOK; `land` sayısı `guest_visits`'le kıyaslanarak izlenir.

## "Mağaza" sütunu (29 Eylül 2026, `20260929084732_admin_funnel_store.sql`)

Kullanıcı: *"bizdeki rakamlara göre kare en fazla insan getiren gözüküyor.
Biz onu kapattık. Bu rakamlar doğru mu?"* Rakamlar doğruydu ama tablo yanlış
soruyu cevaplıyordu: Meta reklamının telefon ziyaretçisi sitede oynamıyor,
mağazaya gidiyor; Land dışındaki bütün sütunlar bu trafik için 0'dı.
`meta-kare` Land'de açık ara birinciydi (54) ama telefon ziyaretlerinin
yalnızca %2'si mağazaya gitmişti (`meta-karusel` %32).

**Karar:** `admin_funnel`e `store` sütunu; kaynağı `web_sessions`
(Ziyaretçi Yolculuğu'nun `store` adımı), `funnel_events` DEĞİL.
- `funnel_events`e yeni olay eklemek gizlilik metnindeki "yedi durum"
  listesini (+ portun hukuki metin paritesini) değiştirirdi; `web_sessions`
  kimliksiz ve zaten yazılıyor.
- Kampanyanın geçmişi de görünür (yeni olay ancak yayından SONRA dolardı).

⚠ **Birim farkı:** sütun kohort CİHAZI değil web misafir OTURUMU sayar,
kanala `utm_source` üzerinden bağlanır (etiketsiz → `direkt`), yalnızca web
satırlarında dolu. Yüzdesi Land'e göre; reklam ziyaretçisinde oturum ≈ kişi.
Kart metni (`?`) bunu söylüyor. Dönüş tipi değişti → DROP + CREATE,
`proacl` öncesiyle aynı (authenticated + service_role).

## "Mağaza (cihaz)" — `web_sessions`e anonim cihaz kodu (18 Ekim 2026, ROADMAP #47)

Kullanıcı: Admin Huni v2'de Instagram satırı 18 land / 41 mağaza göstermişti
(`ig-bio` 16 + `instagram` 2 land; `instagram` 38 + `ig-bio` 3 mağaza OTURUMU).
**Sebep birim farkı:** land = ilk dokunuşta kanalı donan CİHAZ, mağaza = etiketli
OTURUM (tekrarlı, herhangi bir gün) ve `web_sessions`te cihaz kodu yoktu → oturum
kohorta bağlanamıyor, mağaza ÷ land oran olarak okunamıyordu.

**Karar (kullanıcı, 18 Ekim 2026: *"Başla"*):** `web_sessions.anon_id` (nullable,
`funnel_events.anon_id` ile AYNI kod) + `admin_funnel`e `store_devices` (kohort
CİHAZI, her zaman ≤ land). Eski `store` (oturum) AYNEN kalır; `anon_id`siz geçmiş
oturumlar yalnızca onda görünür. Admin kartında iki sütun: **Mağaza (cihaz)**
(yüzdeli) ve **Mağaza (oturum)** (düz sayı, YÜZDESİZ).
- **Sunucu:** `supabase/migrations/20261018190000_web_sessions_anon_id.sql`.
  `record_web_session`e 9. parametre (`p_anon_id uuid default null`): eski 8
  parametreli imza DROP (iki imza yan yana kalmasın), kod yalnızca İLK yazımda
  atanır (`coalesce`), eski istemci varsayılan null ile çalışır. `admin_funnel`
  dönüş tipi değişti → DROP + CREATE; `proacl` canlıdaki ile aynı (record: anon +
  authenticated + service_role; admin: authenticated + service_role). **Yerel
  PostgreSQL 16'da denendi** (canlı şemanın imzalarıyla): eski çağrı çalışıyor,
  ilk kod korunuyor, null iken sonraki ping atıyor, tek imza, `proacl` aynı,
  `admin_funnel` land 2 / store 2 (oturum) / `store_devices` 1. **Canlıya UYGULANMADI.**
- **İstemci:** `webJourney.ts` her ping'e `p_anon_id` ekler — YALNIZCA geçerli bir
  UUID ise (bozuk değer RPC'yi 400'le düşürüp ping'in TAMAMINI kaybettirirdi),
  yoksa null. Kapı: `npm run verify-web-journey`.
- **⚠ GİZLİLİK — ÖNCEKİ ÇIKARIMIM YANLIŞTI.** Sohbette "gizlilik metni muhtemelen
  değişmez" demiştim; `web_sessions` 23 Eylül 2026'dan beri BİLEREK kimliksizdi
  (*"Gizlilik metnine dokunmadan başla"*) ve metin anonim kodun sunucuya gittiği
  durumları sayıyor (yedi madde). Oturum tablosuna kod eklemek **sekizinci durum**:
  web `LegalContent.tsx` (yedi → sekiz, madde (8), "Son güncelleme" 18 Ekim 2026) ve
  portun `legal_modals.dart`ı AYNI turda; `legal_text_test.dart` tarihi web
  kaynağından okur → web tek başına merge edilirse web CI'ın `parite` işi düşer.
  Bu yüzden web PR'ı port PR'ıyla AYNI GÜN (1.1.4 treni) gider. #862 de aynı
  paragrafı değiştiriyor (kurulum kaynağı cümlesi) → ikisinden sonra gelen
  çakışmayı çözer; "Son güncelleme" TEK tarih ve en geç olan (18 Ekim) kalır.
- **Sıra:** önce sunucu migration'ı canlıya (kullanıcı onayıyla, zararsız: sütun/
  parametre isteğe bağlı), sonra web+port+gizlilik metni AYNI turda. İstemci
  metin yayında değilken `anon_id` GÖNDERMEMELİ.
- **Sınır:** gerçek bir kampanya trafiğiyle uçtan uca denenmedi; kontrol maddesi
  `docs/testing-admin.md` §9.23.

## Okuma: yeni üyeler oyunu bitirmiyor (10 Ekim 2026)

Kullanıcı: *"Çok yeni üye var ama neredeyse hiçbiri bir oyun bitirmedi."*
Canlı `funnel_events` / `game_starts` / `game_finishes` / `web_sessions`
okundu (yalnızca toplamlar, kimlik yok). **Örneklem küçük; teşhis değil,
başlangıç noktası.**

- **5-10 Eki yeni cihaz (`land`):** Android 48 → 35 oyun başlattı (%73) → 8
  bitirdi (%17); iOS 32 → 22 (%69) → 5 (%16); web 560 → 8 başlattı. Web
  beklenen sonuç: Meta trafiği web'de oynamıyor, mağazaya gidiyor.
- **Takip süresi tanınınca (ilk başlatması 5-8 Eki, bitiş sonradan da
  sayılır):** Android 29 cihazın 7'si (%24), iOS 25'in 6'sı (%24) bitirmiş.
  Yani ilk gün oranı alt sınır; gerçek tavan ~%24.
- **Başlatıp bırakıyorlar, çok başlatıyorlar:** 2 kişilik oyunda Android'de
  41 cihaz 158 oyun başlattı (cihaz başı ~3,9), bitiren yalnız 11 cihaz.
  iOS 27 cihaz / 74 oyun, 7 bitiren. Kayıp başlatma ile bitirme ARASINDA.
- **Biten oyunlar kısa:** Android medyan 8,5 dk (p90 51 dk); iOS medyan 14,7
  dk (p90 ~19 sa — yarım kalıp sonra bitenler). Bitenlerin bir kısmı teslim:
  Android 6/96, iOS 5/56, web 11/37. 4 kişilik bitirmeler tek tük cihazdan
  (Android 3, iOS 0 cihaz) — yorumlanmaz.
- **Nedeni bu veriden ÇIKMAZ.** Adaylar (hiçbiri kanıtlanmadı): oyun uzun,
  ilk gerçek oyun zor, iOS'ta yarım oyun hatırlatması yok/geç (4. deneme 10
  Eki 19:00'da bekleniyor). Hamle sayısı bırakma noktası misafir cihaz için
  tutulmuyor (`local_game_saves` yalnız üye) → bir sonraki ölçüm adayı:
  başlatan-bitirmeyen için "kaçıncı hamlede bıraktı".
- **Meta mağaza geçişi (9 Eki 13:00 sonrası, `web_sessions`, `store` adımı
  görülen / oturum):** h3 8/54 (%15), h2 4/36 (%11), h1 5/36 (%14); eşik
  (kol başına 40 mağaza oturumu) dolmadı, karar YOK. h3 ort. oturum 31 sn
  (h2 302, h1 192) — erken, yalnızca not.

## #46-1 tasarım notu — kurulum kaynağı `game_starts` / `game_finishes` / kayıt damgasına da yazılsın (11 Ekim 2026, 19 Ekim / 1.1.4 treni)

**Durum: TASARIM, kod yok.** Amaç (ROADMAP #46, MAU hedefi): reklamdan mağazaya gidip kuranlar bugün `app` olarak görünüyor, yani hangi kanalın gerçekten oyuncu getirdiği OKUNAMIYOR.

**Bugünkü boşluk (kodda doğrulandı):**
- Android'de Play Install Referrer zaten okunuyor (`install_referrer.dart`, `channelFromInstallReferrer`) ve etiket **yalnızca `funnel_events.land`a** yazılıyor (`funnel_api.dart`: *"Referrer YALNIZCA bu tabloya yazılır, `DeviceStamp`e bilerek dokunulmadı"*).
- `game_starts.utm_source`, `game_finishes.utm_source`, `guest_visits.utm_source` ve kayıt damgası (`signup_utm_source`) ise `DeviceStamp.source`tan geliyor = `flags.utmSource ?? 'app'`, ve `captureUtmSource`ı çağıran bir yol YOK → hepsi sabit `app`.
- 27 Eylül'deki *"önce kanalsız"* kararı `funnel_events` için 30 Eylül'de kalktı; aynı karar öteki üç tabloya HİÇ uygulanmadı. Bu not o boşluğu kapatır.

**Öneri (mobil, küçük):** Referrer okunduğunda geçerli bir etiket varsa `FlagsStore.captureUtmSource(etiket)` çağrılır (first-touch, bir kez yazılır — mevcut ilke). `DeviceStamp.source` değişmez, yalnızca değer dolar. Sonuç: `game_starts`/`game_finishes`/kayıt satırları da aynı kanalı taşır; Admin Kaynak Hunisi'ndeki `app` satırı kanallara dağılır.

**Dikkat edilecek noktalar (kararı etkiler):**
1. **Yarış:** `DeviceStamp.source` senkron okunuyor, referrer okuması ise 5 sn'ye kadar sürebilen asenkron bir iş. İlk oyun ilk açılıştan hemen sonra başlarsa damga henüz yazılmamış olabilir → ya referrer açılışta beklenip yazılır ya da `source` getter'ı asenkron olur. Cihazda ölçülmeden karar verme.
2. **Eski cihazlar:** `funnel_events` eski cihazı `mevcut` sayıp referrer'ı hiç okumuyor (kohortu şişirmemek için). Ama damga için okumak FAYDALI: Play referrer bilgisinin yaklaşık 90 gün okunabildiği varsayımıyla (Play dokümanından hatırlanan süre, burada DOĞRULANMADI)  1.1.4'e güncelleyen son ~3 ayın kurulumları geriye dönük etiketlenir. Öneri: damga için eski cihazlarda da bir kez oku, `land` kanalına DOKUNMA (ayrı bayrak). Bedel: bu kararı kullanıcı onaylamalı.
3. **Kalite tablosu kayar:** ROADMAP #46'daki "kaynağa göre kalite" (`app` 220 oyuncu %15 geri dönen…) bu değişiklikten sonra yeni satırlar için `app`ten `meta-karusel`, `instagram`… satırlarına DAĞILIR. 11 Ekim başlangıç ölçümü (317) sabit kalır (tanım kaynaktan bağımsız), ama kaynak kırılımı için de yeni bir başlangıç tarihi yazılmalı.
4. **iOS:** Apple kişi bazında kanal vermiyor (MMP+ATT yapılmayacak, yukarıdaki tablo). iOS satırları `app` kalır; kırılım yalnız ASC → Kampanyalar'dan toplu okunur. ⚠ Bu, MAU'nun iOS yarısı için atıfı çözmez.
5. **Gizlilik / beyan:** etiket aynı anonim kodla (`anon_id`) zaten giden tablolara yazılıyor, hesaba bağlı değil, yeni veri türü yok → Play Data safety / App Store beyanı büyük olasılıkla DEĞİŞMEZ, ama `LegalContent.tsx` "kaynak etiketi" cümlesi (oyun başlatma/bitirme için) `game_starts`te etiketin artık kurulum kaynağı olduğunu kapsıyor mu bak; kapsamıyorsa metin + `legal_text_test` tarih eşliği birlikte güncellenir.
6. **Kayıt damgası:** `profiles.signup_utm_source` kayıtta `DeviceStamp.source`tan okunuyor → kurulum kanalı kullanıcı profiline de geçer (Admin Üyeler "kaynak" sütunu). Yeni bir kolon/migration GEREKMİYOR.

**Etki analizi:** `data/install_referrer.dart` + `funnel_api.dart` (okuma yeri) + `storage/flags_store.dart` + `device_stamp.dart` · testler: `funnel_events_parity_test.dart` (kalıp), yeni bir `device_stamp_referrer_test.dart` (sıra: eski cihaz / geçerli etiket / organik / bozuk dize / yarış) · `mobile/docs/testing-olcum.md` §33 (mağazadan kurulum şart, sideload'da çalışmaz) · web DEĞİŞMEZ · sunucu DEĞİŞMEZ.

**Boyut:** orta (1 gün; yarış ve eski-cihaz kararı belirleyici). Mobil dosya → taslak PR olarak 19 Ekim kesimine biner.

**KARARLAR (13 Ekim 2026, kullanıcı — iki açık soru KAPANDI, kod HENÜZ YOK):**
- **Madde 1 (yarış) → açılışta başlat, BEKLEMEDEN damgala.** Referrer uygulama açılır açılmaz okunur, sonuç gelince `captureUtmSource` ile damga yazılır; oyun başlatma/kayıt okuma bitmeden olursa o satır `app` kalır. Gerekçe: yeni kurulumda ilk oyundan önce 60 sn'lik tanıtım ekranı var (`docs/decisions/onboarding.md`), yani yarış ancak tanıtımı ATLAYANLARDA yaşanır ve `app` kalan satırlar küçük bir kayıp; kullanıcıya hiçbir gecikme eklenmez. Elenen: damga yazılmadan okumayı BEKLEMEK (5 sn'ye kadar donma hissi), sonradan düzeltmek (yeni sunucu yolu + anonim kodla eşleştirme + gizlilik kontrolü, 19 Ekim'e sığmaz). ⚠ Yine de cihazda ölçülmeli: tanıtımı atlayan kullanıcıda `app` kalan satır oranı (`mobile/docs/testing-olcum.md` §33'e eklenecek).
- **Madde 2 (eski cihazlar) → EVET, damga için bir kez oku.** Eski cihazlarda referrer bir kez okunur, YALNIZCA damga için (ayrı bayrak; Huni v2 `land` kanalına DOKUNULMAZ, kohort şişmez). Play bilgiyi yaklaşık 90 gün tutuyor varsayımıyla (Play dokümanından hatırlanan süre, burada DOĞRULANMADI) 1.1.4'e güncelleyen son ~3 ayın kurulumları geriye dönük etiketlenir. Yeni veri türü yok, aynı anonim kod; beyan büyük ihtimalle değişmez (madde 5'teki `legal_text_test` kontrolü yine yapılacak).
- **Platform kırılımı → AYRI İŞ AÇILMAYACAK (13 Ekim 2026, kullanıcı: *"Huni v2 yeterli, ayrı iş açmayalım"*).** Şema ölçüldü: `funnel_events`, `game_starts`, `game_finishes` `platform`, `guest_visits` `device_type` taşıyor; `profiles` taşımıyor. `utm_source='app'` satırları platforma göre: `game_starts` android 1.554 / ios 384 / app-web 15, `game_finishes` android 1.052 / ios 209 / boş 220, `guest_visits` android 286 / ios 151 → `app` ≠ iOS, hepsini iOS saymak yanlış. Admin'de Huni v2 tablosu (`FunnelV2Table`) zaten platform → kanal gruplu, 1.1.4 sonrası Android kanallara dağılır, iOS `Mobil Uygulama` kalır. **Bilinen sınır:** "Kanal → Üye Kalitesi" (`admin_member_quality`) platform boyutu taşımıyor; #46-1 sonrası `app` satırı iOS üyeleri + Android'in etiketsiz üyelerini karışık gösterir. Kullanıcı bunu bilerek kabul etti; `funnel_events` ile anonim kod eşleştirmesi denenmedi.
- **CİHAZDA DOĞRULANDI (30 Ekim 2026, kullanıcı: *"play referrer da ok"*):** gerçek Play referrer'ı mağaza kurulumunda denendi, #46-1 ölçüm maddesi kapandı (`testing-olcum.md` §33). Play Data safety eşlemesi bu onaya DAHİL DEĞİL — ayrıca bakılmadı (yukarıdaki madde 5: "büyük olasılıkla değişmez").
- **KOD YAZILDI (13 Ekim 2026, taslak PR):** `data/install_source_stamp.dart` (`stampInstallSource`) + `FlagsStore.installSourceStamped` + `bootstrap.dart` (`unawaited`) + `install_source_stamp_test.dart`. Tek deneme; okuma BAŞARIYLA bitince bayrak yazılır (etiket çıksa da çıkmasa da), düşerse bayrak yazılmaz ve sonraki açılış yeniden dener. **Gizlilik metni (13 Ekim 2026, kullanıcı onayı):** `LegalContent.tsx` + `legal_modals.dart` etiket maddesine Install Referrer cümlesi eklendi, Gizlilik "Son güncelleme" 13 Ekim 2026 (Koşullar 12 Ekim kaldı); cümle `legal_text_test.dart` `sozler` listesinde web↔port kilitli. **Play Data safety: DEĞİŞİKLİK YOK (13 Ekim 2026, kullanıcı: *"bulamadıysan yoktur… mevcut hali koruyoruz"*).** Gerekçe: form veri türüne göre dolduruyor; etiket zaten beyanlı `App interactions` (Analytics) ve `Device or other IDs` (`anon_id`) türlerine giriyor, reklam kimliği içermiyor. ⚠ Google'ın Install Referrer için resmi bir Data safety görüşü ARANDI ama BULUNAMADI (developer.android.com belgesi Data safety'den söz etmiyor); karar bir çıkarım, Google teyidi değil. Play Console'dan bir uyarı/ret gelirse buraya dön. Kalan: cihaz kontrolü (`testing-olcum.md` §33), kaynak kırılımı için yeni başlangıç tarihi (madde 3).
- **15 Ekim 2026 (kullanıcı):** kodlama başlatılsın mı sorusuna *"19 Ekim'de kalsın"* — yani iş kesim haftasında (bugünden sonra) başlar; bu hafta başlatılmadı. Yetişmezse kayma kuralı değişmedi. ⚠ Not (1.1.4 treni hazırlığı): bu satır yazıldığında kod hâlâ yazılmamış sanılıyordu, oysa kod 13 Ekim'de taslak PR #862'de YAZILMIŞTI (yukarıdaki "KOD YAZILDI" satırı); "Sıradaki: kodlama" satırı bu yüzden düşürüldü. #862 kesimde diğer PR'larla birlikte merge edilir.

## Okuma: "Instagram" satırı 18 land / 41 mağaza — neden mağaza > land? (18 Ekim 2026, kullanıcı sordu)

Canlı veri okundu (yalnızca toplamlar). **Rakamlar tutarlı, iki sütun FARKLI birim ve FARKLI bakış sayıyor:**
- **Land 18** = web `funnel_events` land: `ig-bio` **16** + `instagram` **2** (Android'in Play referrer'lı 11 `instagram` land'i ayrı satır/platform). **Mağaza 41** = `web_sessions` `store` adımı: `instagram` **38** + `ig-bio` **3** (grup satırı ikisini toplar).
- **Birim:** land = pencerede İLK KEZ gelen CİHAZ, kanalı İLK DOKUNUŞTA donar; mağaza = o kanala etiketli OTURUM, herhangi bir günde, tekrarlı. Aynı kişi 3 oturumda 3 kez mağazaya gidebilir ve land'i bir kez sayılır. `web_sessions`te `anon_id` YOK → oturum cihaza bağlanamıyor.
- **İlk dokunuş etkisi:** `utm_source=instagram` oturumu 180 (24 Eyl–18 Eki) ama `instagram` land'i yalnızca 2: bu oturumların çoğu, ilk kez başka kanaldan (ör. `meta-*` reklam) gelip sonra Instagram bağlantısıyla DÖNEN kişiler olabilir — land `meta-*`e yazılmıştı. (Doğrulanamadı: cihaz bağı yok.)
- **`entry='app'` oturumları:** `instagram` etiketli 180 oturumun 83'ü `entry=app` (23'ü mağaza), 92'si `landing` (14'ü mağaza); ikisi de ağırlıkla Android. `entry=app`ın tam anlamı bu okumada doğrulanmadı.
- **Sonuç:** "mağaza / land" bir DÖNÜŞÜM ORANI DEĞİL (>%100 çıkabilir). Kart metni zaten birim farkını söylüyor; oran gibi okunmamalı. Cihaz bazlı gerçek oran için `web_sessions`e `anon_id` gerekir (gizlilik metni etkisi: aynı kimliksiz kod, yeni bir durum değil — ama karar kullanıcıda; YAPILMADI).


## `move_5` (5. hamle) — ROADMAP #52 (11 Aralık 2026)

**Neden:** uygulamada `game_start` ile `game_finish` arası kördü; bitirme kötü ölçüt (oyun uzun). `move_5` web'de yalnızca Ziyaretçi Yolculuğu'nda (`web_sessions`, misafir) vardı.

**Sözleşme:** bir yerel oyunda insan oyuncunun 5. hamlesi; **cihaz başına BİR kez** (`funnel_events_move5_uq`, `(anon_id) where event = 'move_5'`). Sayılmayanlar web yolculuğuyla aynı: sınır ihlali pay satırı, teslim, YZ hamleleri. **Yolculuktan FARKI:** kayıttan devam ettirilen oyun da sayılır (mobilde oyun çoğu zaman birkaç açılışa yayılıyor; yolculuğun "yalnızca bu oturumda başlatılan" kuralı uygulamada oyuna gerçekten girenlerin bir kısmını kaçırırdı) — ama yalnızca o açılışta YENİ bir insan hamlesi yapılınca; devam ettirmek tek başına sayılmaz. Karar saf fonksiyonda: `move5HumanMovesIfNew` (web `funnelEvents.ts` ↔ port `funnel_api.dart`, ikisi aynı fikstürle testli). Admin → Huni v2'de **5. Hamle** sütunu (`moved5`, kohort cihazı, yüzde tabanı **Başlatan**).

**Yayın sırası — iki PR:**
1. **Sunucu (canlıda, 11 Ara 2026, `20261211091100_funnel_move_5.sql`):** event CHECK + kısmi unique index + `log_funnel_event`in `v_events`i + `admin_funnel`a `moved5` (drop+create; `proacl` öncesiyle aynı: authenticated + service_role, anon YOK). Canlıda doğrulandı: aynı koda iki `move_5` → tek satır, bilinmeyen olay → satır yok (rollback'li DO bloğu). Eski istemci bu adı göndermediği için davranış değişmedi.
2. **İstemci + gizlilik metni (1.1.9 treni, taslak PR):** web `funnelEvents.ts` + port `funnel_api.dart` + gizlilik 6. bölüme **(10)** maddesi ("dokuz durum" → "on durum") hem `LegalContent.tsx`te hem `legal_modals.dart`ta. ⚠ **Web istemcisi de trene biner:** `legal_text_test.dart` web↔port gizlilik metnini ve "Son güncelleme" tarihini birebir kilitliyor, yani metin iki tarafta AYNI PR'da değişmek zorunda; metin olmadan web `move_5` gönderemez. Sütun bu yüzden 1.1.9'a kadar 0.

**Kapı değişikliği (`verify-funnel-events`):** olay listesi artık `log_funnel_event`i tanımlayan **en yeni** migration'dan okunuyor (önceden ilk dosyaya sabitti → bayat listeyi doğrulamaya devam edecekti). Kural eşitlikten **"istemci listesi sunucunun ÖNEKİ"**ne gevşedi: sunucu önce yayına girdiği için öndeyken geçer, GERİDE kalırsa düşer (geride kalmak = sunucu istemcinin olayını sessizce yok sayar). Tablo CHECK'i ile `v_events` ise BİREBİR. `funnel_events_parity_test.dart` hâlâ ilk migration'ı okuyor — mobil dosya olduğu için 2. PR'da yeni migration'a çevrilecek.

**İstemci yarısı (11 Ara 2026, taslak PR, 1.1.9 treni):** web `funnelMove5` + `move5HumanMovesIfNew` (`App.tsx`'te `move5Ref` effect'i, yolculuk effect'inden AYRI) · port `FunnelRepo.move5` + `FlagsStore.funnelMove5Sent` + `game_screen.dart` `_move5Kontrol` dinleyicisi · gizlilik (10) web+port, "Son güncelleme" **11 Aralık 2026** (iki tarafta) · kapılar: `verify-funnel-events` 5b (sayım) + 5c (`move_5` listedeyse metin "on durum" + (10) taşımalı), `funnel_events_parity_test` en yeni migration'ı okur ve aynı fikstürü Dart'ta koşar, `legal_text_test` (10) cümlesini web↔port kilitler. **Mağaza beyanları:** yeni veri TÜRÜ yok (aynı anonim kod, aynı `App interactions`/`Device or other IDs`), #46-1'in gerekçesiyle Play Data safety / App Store gizlilik etiketi DEĞİŞMEZ — Google/Apple teyidi değil, çıkarım.

## `kelime_avi` (Kelime Avı başlatıldı) — ROADMAP #54 (12 Aralık 2026)

**Karar (kullanıcı: "Ölçümü ekle, funnel_events ile"):** Kelime Avı'nın ilk ölçümü Huni v2'ye bir olay olarak girer; `hamle_avi_events` gibi ayrı bir tablo AÇILMAZ.

**Sözleşme:** `kelime_avi` = bu CİHAZDA Kelime Avı'nın ilk turunun başlatılması (intro'daki "Başla"). **Cihaz başına BİR kez** (`funnel_events_kelime_avi_uq`, `(anon_id) where event = 'kelime_avi'`). Admin → Huni v2'de **Kelime Avı** sütunu (`kelime_avi`, kohort cihazı, yüzde tabanı **Land** — oyundan bağımsız bir yüzey olduğu için `Başlatan` değil).

**Ne ÖLÇMEZ (bilinçli):** bulundu/kaçtı, tur sayısı, süre, seri. `funnel_events` günlük cihaz olaylarını tutar; bunlar gerekirse `hamle_avi_events` kalıbında AYRI bir tablo + ayrı karar (sunucu rekoru/sıralama kararıyla birlikte, ilk ölçümden sonra).

**Yayın (move_5 ile AYNI iki adım):**
1. **Sunucu (canlıda, 12 Ara 2026, `20261212104835_funnel_kelime_avi.sql`):** event CHECK + kısmi unique index + `log_funnel_event`in `v_events`i + `admin_funnel`a `kelime_avi` (drop+create; `proacl` öncesiyle aynı: authenticated + service_role, anon YOK). Canlıda doğrulandı: aynı koda iki `kelime_avi` → tek satır, bilinmeyen olay → satır yok (rollback'li DO bloğu). Sunucu sırası `..., 'move_5', 'kelime_avi'`: istemci listesi bunun ÖN EKİ olmalı, yani istemci `kelime_avi`yi eklerken `move_5`i de içermeli (#1034 ile aynı trende).
2. **İstemci + gizlilik metni (1.1.9 treni, taslak PR, 12 Ara 2026 YAZILDI — #1034'ün üstüne yığılı):** web `funnelEvents.ts` + Kelime Avı ekranı çağrısı, port `funnel_api.dart` + `kelime_avi_screen.dart`, gizlilik 6. bölüme yeni madde (`LegalContent.tsx` + `legal_modals.dart`, `legal_text_test.dart` kilitler). ⚠ #1034'ün (10) maddesiyle aynı bölümü değiştirdiğinden #1034'ten SONRA/üstüne yazılır.

**Doğrulayıcı:** `verify-funnel-events`in unique-index kontrolü artık TÜM migration'ları tarar (index, olayı ekleyen dosyada durur; en yeni dosyada olmayabilir).

**İstemci yarısı (12 Ara 2026):** web `funnelKelimeAvi` (`KelimeAvi.tsx` `startPlaying` içinde; cihaz başına bir kez, bayrak `funnel-v2:kelime-avi` yalnızca başarıda) · port `FunnelRepo.kelimeAvi` + `FlagsStore.funnelKelimeAviSent` (ekrandan çağrı `kelime_avi_screen.dart`ta, #1040 ile gelir) · gizlilik 6. bölüme **(11)** maddesi ("on durum" → "on bir durum", "Son güncelleme: 12 Aralık 2026") `LegalContent.tsx` + `legal_modals.dart`; `legal_text_test` + `verify-funnel-events` kilitler. Kullanıcı gizlilik maddesini onayladı (12 Ara 2026). ⚠ Bu PR #1034'ün ve #1041'in üstünde: sırayla merge (#1041 → #1034 → bu).

## Hamle Avı + Harf Ağı sütunları (30 Aralık 2026)

Kullanıcı: *"Hamle Avı ve Harf Ağı kolonlarını ekle"*. **Sunucu (canlıda, `20261230100243_funnel_hamle_avi_harf_agi.sql`):**
`admin_funnel` iki sütun döndürür (`hamle_avi`, `harf_agi`). Yeni olay, istemci yazımı ve gizlilik değişikliği YOK:
kaynak zaten yazılan anonim tur tabloları (`hamle_avi_events`, `harf_agi_events`), kohorta `anon_id` ile bağlanır,
hesap kimliği karışmaz; geçmişe dönük dolar (3 Kas · 16 Ara'dan beri). Sayım: sonucu kaydedilen ≥1 turu olan
cihaz, `source='prod'`, taban Land. ⚠ `kelime_avi` FARKLI ölçer (`funnel_events`, ilk başlatma). Web admin tek
tüketici (port ikizi yok). Ölçüm (30 Gün): land 183 · Hamle 14 · Kelime 14 · Harf 9.

**Oyun görünümüne mini oyunların biten turları — ERTELENDİ (30 Aralık 2026, kullanıcı: *"Şimdilik kalsın. sayılar
arttığı zaman bakarız"*).** Öneri, dönülürse: üç sütun, hücrede `tur · kişi`; biten = Hamle/Kelime Avı'nda
buldu/bulamadı, Harf Ağı'nda süre doldu/Bitir (pas ve yarıda çıkma sayılmaz); başlatma kaydı yok. O gün 30 günlük
kohort: Hamle 174 tur (~2 cihaz) · Kelime 382 · Harf 42.
