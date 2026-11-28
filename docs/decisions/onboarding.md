# Onboarding — "Oynayarak öğren" tanıtımı

> Kök `CLAUDE.md`'nin karar kayıtları indeksinden gelindi. Burada tarihli
> gerekçe ve ölçümler var; her yerde geçerli kurallar kökte kalır.

## Neden değişti (7 Eylül 2026, kullanıcı isteği)

Kullanıcının sözleri: *"Onboarding konusunda çok zayıf durumdayız. Kişiler
ilk oyun açtığında basit ve sıkıcı bir Hızlı başlangıç'la karşılaşıyor ve
çoğu kişi de okumuyor ve direkt oyuna giriyor. Orada ne yapacağını bilmediği
için sıkılıp çıkıyor."*

Teşhis üç maddeydi ve üçü de kayıtlıydı:

1. **İlk oyunda açılan şey bir METİNDİ.** `Setup.doStart` →
   `onStart(list, !hasSeenQuickStart(), level)` → App `HelpModal`'ı açıyordu:
   9 maddelik Hızlı Başlangıç. Kapatmanın bedeli tek dokunuş, kapatınca
   geriye hiçbir şey kalmıyordu.
2. **Aynı ders bir kez daha alınmıştı.** Tahtadaki "Buradan başla" balonu
   (26 Ağustos 2026) tam da kapalı testte insanların KURALI değil İLK
   HAMLEYİ bulamadığı görüldüğü için eklenmişti — yani okunan cümle,
   tahtaya bakarken hatırlanmıyor.
3. **Farkımız hiç yaşanmıyordu.** Köşe, genişleyen bölge, bölge vergisi,
   merkez çarpanı — Kelimeki'yi klasik kelime oyunlarından ayıran her şey
   ilk 60 saniyede hiç deneyimlenmiyordu.

## Senaryo — dört sahne, her birinin ardından rakip oynar

Kullanıcının iki düzeltmesi (aynı gün, planın ilk hâline karşı):
*"Yukarıdan başlayıp önce X2/3 bölgesine gelip onu öğretelim, sonra rakip
bölge temasına geçelim"* ve *"her yaptığı hareket sonrası rakipte hamle
yapsın ki gerçek simülasyon olsun"*.

İkisi de senaryonun geometrisini belirledi:

| # | Oyuncu | Ne öğretiyor | Rakibin cevabı | Skor |
|---|---|---|---|---|
| 1 | **BÜYÜ** `0,0→0,3` +12 | ev karesi zorunlu başlangıç | **KUYU** `9,12↓12,12` +8 | 12–8 |
| 2 | **ÜZENGİ** `0,3↓5,3` +15 | bölge kendi taşlarıyla büyür | **TABAK** `9,8→9,12` +7 | 27–15 |
| 3 | **İNSAN** `5,3→5,7` +12 (6×2) | merkezde puan iki katı | **SAAT** `6,8↑9,8` +10 (5×2) | 39–25 |
| 4 | **FES** `6,6→6,7` +39 (19'u rakibe) | merkez karesi ×3 **ve** sınıra değmenin bedeli | **NAR** `5,4↓7,4` +4 (2'si bize) | 80–48 |

Sıranın "merkez önce, vergi sonra" olmasının teknik sebebi: oyuncunun
zinciri sol üst köşeden aşağı ilerliyor, yani önce ortadaki altın bölgeye
varıyor; rakibin kırmızı sınırına ancak ondan sonra komşu oluyor. Ters
sırada senaryo tahtayı "ileri sarmak" (birkaç hamleyi atlayıp tahtayı
doldurmak) zorunda kalıyordu — kullanıcının düzeltmesi bu ihtiyacı da
ortadan kaldırdı.

**4. sahne iki dersi TEK hamlede veriyor** (kullanıcı kararı, 7 Eylül 2026:
*"4. slaytta hem X3 alsın hem de sınır ihlali yapsın"*). Geometri buna zaten
uygundu: merkez karesi `6,6` ile rakibin `SAAT` sütunu `6,8` arasında tek boş
kare var. İki taş (F ve E) üç kelime birden kuruyor —

- `FES` = F(6,6) + E(6,7) + **rakibin** S(6,8) → X3 karesine yeni taş: **×3**
- `AF` = A(5,6) üstte + F(6,6) → aynı X3 hücresi, o da **×3**
- `NE` = N(5,7) üstte + E(6,7) → altın bölgede: **×2**

vergi öncesi 58 puan, 19'u rakibe. Merkeze konan harf kullanıcı kararıyla
**F** (7 puan, torbadaki tek F): X3'ün gerçek gücü ancak pahalı bir harfle
görünür oluyor. Yani oyuncu tek hamlede hem merkezin
gerçek gücünü hem de bedelini görüyor; üstelik kelimesini rakibin taşına
ekleyerek kuruyor. Balon X3'ü söylüyor, vergiyi gerçek oyundaki
`Sınır İhlali!` penceresi anlatıyor — tek cümle bütçesi böyle korunuyor.

**Rakibin cevapları iki dersi bedavaya tekrar ediyor:** 3. cevabında (SAAT)
rakip de merkeze girip ×2 alıyor, 4. cevabında (NAR) OYUNCUNUN sınırına
değip ona 2 puan ödüyor — verginin iki yönlü olduğu tek cümle harcamadan
görünüyor.

**Kapanış — dersi stratejiye bağlar** (kullanıcı kararı, 7 Eylül 2026):
*"Koyduğun kelime kadar nereye koyduğun da çok önemli. Hem bölgeni büyüterek
daha çok vergi topla, hem de rakibin hareket alanını daraltarak büyümesini
engelle."* Bir ara burada bingo bonusu tanıtılıyordu; ama bingo tanıtımda
HİÇ yaşanmayan bir mekanikti — kapanış, oyuncunun az önce dört sahnede
yaşadıklarını tek cümlede birleştirdiğinde daha çok iş görüyor. İki yarısı
da senaryoda yaşandı: bölge büyümesi 2. sahnede, verginin İKİ YÖNÜ 4.
sahnede (oyuncu ödedi, rakip de ona ödedi). Joker ve bingo bilerek
öğretilmeden kalıyor — tanıtımın işi her şeyi anlatmak değil.

## Kapı — kime gösteriliyor (7 Eylül 2026, kullanıcı isteği)

Kullanıcının sözleri: *"Bu kurguyu web'de başlatıyoruz. Sadece yeni gelenlere
bir kere gösterilecek. Mevcut gelmiş ve oynamış kişilere gösterilmeyecek. Şu
anda çıkan hızlı başlangıcın yerini alacak."*

Karar saf bir fonksiyonda: `shouldShowTutorial` (`utils/onboarding.ts`), dört
sinyal birden okunuyor. **Tek bir cihaz bayrağı YETMİYOR** — eski bayrak
(`kelimeki:seen-quickstart`) yalnızca "bu cihazda eski pencere görüldü" der;
cihaz değiştiren ya da bugüne kadar sadece Canlı oyun oynamış bir kullanıcı
o bayrağı taşımaz ve tanıtıma sokulurdu.

| Sinyal | Nereden | Ne diyor |
|---|---|---|
| `seenTutorial` | `kelimeki:tutorial-seen` | tanıtım bu cihazda gösterildi |
| `seenLegacyQuickStart` | `kelimeki:seen-quickstart` (**salt okunur miras**) | bu cihazda eski pencere görüldü = zaten oynanmış |
| `hasPlayed` | girişlide bulut kaydı, misafirde yerel kayıt | devam eden oyunu var |
| `accountCreatedAt` | `profile.created_at` | hesap tanıtımdan eskiyse mevcut oyuncu |

Herhangi biri "bu kişi yeni değil" derse gösterilmez; **varsayılan bilerek
gösterme tarafında** (depolama kapalıysa, tarih okunamıyorsa da öyle):
mevcut bir oyuncuyu tanıtıma sokmak, yeni bir oyuncunun tanıtımı
kaçırmasından daha kötü. Tablonun tamamı
`npm run verify-tutorial-script`'te yedi vakayla koşuyor, tarayıcıdaki uç
davranış ise duman testinde ("daha önce oynamış cihazda tanıtım açılmaz").

**"Bir kere" ne demek:** işaret tanıtım AÇILIRKEN konuyor, bitince değil —
zoom balonundaki kuralın aynısı. Yarıda kapatılan bir tanıtım böylece
sonsuz döngüye dönüşmüyor.

⚠ **İki bayrak neden ayrıldı:** eskiden "Nasıl oynanır?"ı elle açıp kapatmak
da quickstart'ı "görüldü" sayıyordu (pencere bir daha kendiliğinden
açılmasın diye). Bu davranış KALDIRILDI: kuralları okumak tanıtımı
tüketmez — yoksa oynamadan önce yardıma bakan yeni kullanıcı tanıtımı hiç
göremezdi. `markQuickStartSeen` artık hiç yazılmıyor; eski bayrak yalnızca
"mevcut oyuncu" sinyali olarak okunuyor.

⚠ **Bilinen sınır:** misafirde cihaz dışına bakacak bir şey yok. Tarayıcısını
temizlemiş ya da yeni bir cihazdan gelen eski bir MİSAFİR oyuncu "yeni"
görünür ve tanıtımı bir kez daha görür. Girişli kullanıcıda bu delik hesap
yaşıyla kapalı.

### Balonun yerleşimi — DİKEY, ve hedefleri örtmez

3. sahnenin cümlesi kullanıcı isteğiyle uzayınca (*"burada puan iki katı"*
→ *"Sarı bölge içinde kelime puanının 2 katını alırsın"*) balon genişledi ve
**"şuraya koy" dediği üç kareyi kapattı** — çünkü ilk yerleşim "Buradan
başla"nınkiyle aynıydı: balon karenin YANINDA, tahtanın içine doğru.

Kullanıcı yerleşimi de söyledi: *"Balonu üste koyup oku aşağıda
verebilirsin."* Artık balon işaret ettiği karenin **üstünde** (`yon: 'ust'`),
kuyruk aşağı bakıyor; üstte yer yoksa **altında** (`yon: 'alt'`), kuyruk
yukarı. Balon tahtanın neredeyse tam genişliğini kullanabildiği için uzun
cümle tek satıra sığıyor, yatay hizalama da çapanın sütununa göre seçiliyor
(sol üçte bir → sola yaslı, sağ üçte bir → sağa yaslı, orta → ortalı), yani
kuyruk her zaman balonun altında kalıyor — ölçmeye gerek yok.

| Sahne | Çapa | Yön | Neden |
|---|---|---|---|
| 1 BÜYÜ | `(0,1)` | alt | hedefler en üst satırda, üstte yer yok |
| 2 ÜZENGİ | `(5,3)` | alt | kelime DİKEY; üstteki balon kendi hedeflerinin üstüne otururdu |
| 3 İNSAN | `(5,4)` | üst | kuyruk ilk hedefi gösteriyor, balon boş 3-4. satırların üstünde |
| 4 FES | `(6,6)` | üst | kuyruk doğrudan X3 karesinde |

⚠ Balon komşu **iki** satırı kapatabilir (iki satıra sarabildiği için).
`verify-tutorial-script` hem bu örtüşmeyi hem "0. satırda `ust` olmaz"
kuralını kontrol ediyor; kapının duyarlı olduğu kanıtlandı — eski çapa geri
konunca betik `balon (5,4) hedef kareleri örtüyor — (5,5), (5,6), (5,7)`
diyerek düşmüştü.

## Mimari — motor değişmedi

Tanıtım gerçek `gameReducer` ile oynanır (puanı, geçerliliği, vergiyi,
çarpanı hesaplayan aynı kod), ama:

- **Yeni action YOK, yeni `GameState` alanı YOK.** Bu depoda motorun DÖRT
  kopyası var (`src/`, Dart portu, Edge `_game/`, SQL aynası); motora
  dokunan her değişiklik dördünü birden bakım işine çevirir. Tanıtım bir UI
  işidir. Senaryo `RESUME_SAVED` bile kullanmaz: `createTutorialState`
  doğrudan bir `GameState` kurup `useReducer`'ın başlangıç değeri olur.
- **Ayrı bileşen, ayrı reducer.** `TutorialGame` App'in state'ine hiç
  dokunmaz; App'in otomatik kayıt / bulut kaydı / telemetri / k-lig
  effect'lerinin hiçbiri bu ekranda çalışmaz. Sonuç: tanıtım bir "oyun"
  olarak sayılmaz — `logGameStart` çağrılmaz (huninin "Başlayan" adımı
  kirlenmez), `games` satırı açılmaz, istatistik/k-lig etkilenmez,
  terk-edilme cezası üretmez. Gerçek oyun ancak tanıtım kapanınca
  (`startLocalGame`) başlar.
- **Torba ve raflar senaryolu.** `createTutorialState` torbayı rastgele
  kurmaz: `DRAW_ORDER` çekilme sırasını tam olarak yazar (`drawTiles`
  torbanın SONUNDAN `pop` ettiği için dizi tersine çevrilir). Torbanın
  dibinde hiç çekilmeyen dolgu taşları durur — boş torba + boşalan raf
  `endGame`'i tetiklerdi.

### `Board`'a eklenen iki opsiyonel prop

- `targets` — o sahnenin hedef kareleri; boşken kesikli mavi çerçeve +
  mevcut `animate-tile-pulse`. Sürükleme hedefi vurgusu (`dragOverKey`) bunu
  bilerek EZER: elindeki taşın nereye düşeceği o an daha acil bir soru.
- `coach` — bir kareyi işaret eden tek cümle. Verilirse **"Buradan başla"
  balonu bastırılır**: ekranda aynı anda tek balon olmalı (ilk sahne zaten
  ev karesini işaret ediyor, ikisi üst üste binerdi). Yerleşim "Buradan
  başla"nın aynısı — karenin yanında, tahtanın içine doğru; kenar
  karelerinde taşmayan tek düzen bu.

## Etkileşim — cihaz testi modeli DEĞİŞTİRDİ (7 Eylül 2026)

İlk sürümde işaretli kareye dokunmak doğru harfi raftan KENDİLİĞİNDEN
getiriyordu. Hızlıydı (tek dokunuş ≈ 1 sn) ama kullanıcı cihazda deneyip
şunu bildirdi: *"Ekrana dokunup taşların gelmesi gerçekçi değil. Rafta
taşıması gereken taşları yanyana koy ve highlight et, ayrıca oraya balon
koyup 'şimdi BÜYÜ kelimesini taşı' yaz."* Haklı bir itiraz: oyuncu tanıtımı
bitirdiğinde gerçek oyunun jestini hiç öğrenmemiş oluyordu.

Şimdi taş **elle** alınıyor, iki yoldan da:

- raftaki harfe dokun → seçilir, sonra işaretli kareye dokun, **ya da**
- harfi işaretli kareye **sürükle** (gerçek oyundaki jestin aynısı; parmağın
  altında taşın kopyası gider).

Boş kareye dokunmak tek başına HİÇBİR ŞEY yapmaz. Öteki raylar duruyor:
konan taşa dokunmak geri alır, hedef dışı kareler sessizce reddedilir
(hata mesajı yok — tanıtımda "yanlış yaptım" duygusu olmamalı), pas / taş
değiştirme / joker yok, 4. sahnede gerçek `Sınır İhlali!` penceresi çıkar.

**Dört balon, dört farklı iş:**

| Balon | Nerede | Ne zaman |
|---|---|---|
| Dersin cümlesi ("Ortadaki kare üç katı!") | tahtada, hedef satırın bir üstünde/altında | oyuncunun sırası, hamle **tamamlanana kadar** |
| `Şimdi FES kelimesini taşı` | rafın üstünde | harf kaldığı sürece |
| `Hamleni tamamlamak için OYNA'ya bas` | OYNA butonunun üstünde | hamle tamamlanınca |
| `Rakip hamlesini yaptı` | tahtada, rakibin oynadığı karenin yanında | rakip oynadıktan **sonra**, 2,6 sn |

**İkinci cihaz turunun iki düzeltmesi** (7 Eylül 2026, kullanıcı):

1. *"BÜYÜ tahtaya koyulduktan sonra OYNA balonu çıkınca 'Kendi köşenden
   başla' balonu kaybolmalı."* — iki balon aynı anda duruyordu. Tahta
   balonu artık hamle tamamlanınca susuyor; söz sırası OYNA balonunun.
2. *"Rakip hamlesini yapıyor balonu çok hızlı gidiyor."* — balon taşlar
   dizilirken çıkıyordu (~1 sn) ve okunmuyordu. Artık hamle BİTTİKTEN
   sonra, geçmiş zamanla ve **2 saniye** duruyor; dizilme sırasında
   yalnızca mesaj şeridi "Rakip oynuyor…" diyor (göz zaten inen taşlarda).
   Süre iki turda ayarlandı: 1,8 sn *"çok hızlı"*, 2,6 sn fazla → **2,0 sn**.

### Sürükleme: MANTIK sade, HİS ortak

`App.tsx` ve `OnlineGameScreen.tsx` bu jesti ayrı ayrı taşıyor (~170 satır:
taslak taşı geri sürükleme, ıskalama kurtarma, zoom, joker). Tamamını ortak
bir kancaya çıkarmak iki CANLI ekranın en hassas kodunu elden geçirmek
demekti — o risk alınmadı; `TutorialGame` yalnızca ihtiyacı olanı içeriyor
(raftan tahtaya, tek yön).

Ama kullanıcı ikinci turda *"taşlar gerçek oyundaki gibi çok akıcı değil"*
dedi ve fark ölçülünce ortaya **dört ayar** çıktı — hiçbiri mantıkta,
hepsi HİSTE:

| Ayar | Ne yapıyor |
|---|---|
| `DRAG_LIFT = 30` | taş parmağın 30 px ÜZERİNDE çizilir (parmak taşı örtmesin) — **ve hedef de aynı noktadan hesaplanır**, görsel ile bırakma noktası ayrışmaz |
| `liftedPoint` | kaldırılmış nokta tahtanın üst satırının altında kalacak şekilde kırpılır; yoksa ilk satırdaki ev karesine hiç bırakılamazdı |
| `dragThresholdFor` | hayalet eşiği farede 6, parmakta 10 px |
| `TAP_SLOP_ON_RELEASE = 24` | bırakma anında bu kadar kaymayan jest DOKUNUŞ sayılır (titreyen parmak taşı kaybetmesin) |

Bunlar `App` ile `OnlineGameScreen`te zaten İKİ KOPYAYDI; tanıtım üçüncüsünü
gerektireceği için **`src/utils/dragFeel.ts`e çıkarıldı** ve üç ekran da
oradan besleniyor (hayaletin görseli — `scale(1.1)` + gölge — dahil). Yani
bu tur bir kopyayı çoğaltmak yerine mevcut ikisini de tekilleştirdi. Ölçüm
gerekçeleri (hangi şikâyet, hangi tarih) o dosyada.

⚠ **Hayalet tık:** sürükleme bir tahta hücresinde bittiğinde tarayıcı compat
`click` üretir ve o hücrede ARTIK TAŞ VARDIR — `handleCellClick` onu anında
geri alırdı. `swallowNextClick()` (bkz. `utils/ghostClick.ts`) bu yüzden
bırakmanın hemen ardından çağrılıyor; duman testi 350 ms sonra taşın hâlâ
yerinde olduğunu doğruluyor.

### Vurgu bitişik bloğa bağlı — ölçülmüş bir hata

Rafta işaretlenecek taşları "hedef harfleri tek tek ara" diye bulmak
YETMİYOR. 3. sahnede raf `A T N S A N K`, gereken harfler `N S A N`: harf
harf eşleyen arama üçüncü hedef için raftaki İLK `A`yı (indeks 0, önceki
sahneden kalan artık taş) işaretliyordu. Oyuncu onu "sıradaki" sanıp
seçiyor, kare kabul etmiyor ve tanıtım kilitleniyordu — ilk koşumda tam bu
oldu. Doğrusu senaryonun kendi garantisini kullanmak: gereken harfler rafta
**yan yana ve kelime sırasında** durur (torba sırası elle yazılı), ekran o
bitişik bloğu arar. `verify-tutorial-script` bu bloğun her sahnede var
olduğunu artık ayrıca kilitliyor.

## Doğrulama — `npm run verify-tutorial-script`

Tanıtım ekranda PUAN yazıyor ("6 × 2 = 12", "58 puanın 19'u rakibe gitti").
Bu sayılar elle yazıldığından motordaki bir kural değişikliği onları
sessizce bayatlatabilirdi. Betik senaryoyu gerçek motorda oynatıp şunları
kilitler: hedef kareler boş, gereken harf rafta (torba sırası!), hamle
geçerli, skor deltaları ve verginin YÖNÜ, çarpanın varlığı/yokluğu,
`raw × 2 = points + tax` eşitliği, oyunun ortada bitmemesi, ve bitiş
tahtasındaki her yatay/dikey dizilimin sözlükte olması. CI'da koşuyor.

⚠ **İki kez benim beklentim yanlış çıktı, senaryo değil** (7 Eylül 2026):

1. Çarpanı `calcScore(board, placed, {})` ile karşılaştırarak ölçmek İŞE
   YARAMIYOR — `bonuses` haritası yalnızca tam ortadaki X3 karesini taşır,
   5×5'lik ×2 bölgesi `inBonusZone`'dan gelir; iki çağrı da aynı sayıyı
   döndürür. Çarpanın tek dürüst kaynağı `calcWordRawScores`'un
   `x2`/`x3` bayrakları.
2. Rakibin son hamlesi (NAR) de merkez bölgeye düşüyor, yani o da ×2
   alıyor. Beklenti artık veriden türüyor: `TutorialMove.bonus` hangi
   çarpanın beklendiğini AÇIKÇA beyan eder (yoksa hiçbir kelime çarpan
   almamalı), `raw` ise yalnızca ekranda "6 × 2 = 12" gibi bir cümle yazan
   ve TEK kelime kuran hamlelerde dolu — 4. sahne üç kelime kurup iki farklı
   çarpan aldığından orada "raw × n" diye tek bir cümle kurulamıyor.

## Duman testi ve StrictMode dersi

`tests/smoke.spec.ts` → "Tanıtım: dört sahne oynanır…" dört sahneyi
tarayıcıda oynuyor, ekrandaki puanları (`+12`, `6 × 2 = 12`) ve vergi onay
penceresini iddia ediyor, sonunda gerçek oyuna geçildiğini doğruluyor.

İlk koşumda düştü ve sebebi öğreticiydi: rakip sırası ilk `await`ten sonra
sessizce duruyordu. **`useRef(true)` ile kurulan "ekran hâlâ ayakta" bayrağı
YETMİYOR** — React StrictMode dev'de bağla → çöz → yeniden bağla yapıyor,
yani ilk çözümde `false`a düşen bayrak bir daha hiç açılmıyordu. Bayrak
effect'in İÇİNDE yeniden açılmak zorunda. (Zamanlayıcıyla sürülen her
animasyon dizisi bu tuzağa açık.)

Diğer 15 test artık `tanitimiAtla(page)` ile tanıtımı geçiyor
(`tests/gameOverFixture.ts`) — eski "Hızlı Başlangıç penceresini kapat"
bloklarının yerine geçti. Pencere silinmedi: kendiliğinden açılmıyor, ama
tahtanın alt şeridindeki "Yardım" linkinden ve statik `/nasil-oynanir/`
sayfasından hâlâ erişiliyor.

## Fazlar — hepsi kapandı

Faz 1 (senaryo + doğrulayıcı + ekran) ilk PR'da, Faz 4 (port ikizi) 7 Eylül
2026'da, **Faz 2 · 3 · 5** 8 Eylül 2026'da. Aşağıdaki üç bölüm son turun
kaydı.

## Faz 4 — port ikizi (7 Eylül 2026, Parça 194)

Kullanıcı APK'yı indirip tanıtımı göremedi; hata değildi, port kodu hiç
taşımıyordu. Web TEK doğruluk kaynağı olarak kaldı; port ona karşı
kilitlendi.

**Ne nerede:** `mobile/app/lib/src/ui/tutorial/tutorial_script.dart`
(senaryo — `TUTORIAL_STEPS`/`DRAW_ORDER`/`BAG_FILLER`/`START_RACKS`/
`createTutorialState`in birebir eşi), `tutorial_game.dart` (ekran),
`util/onboarding.dart` (`shouldShowTutorial`, `tutorialLaunchAt`),
`FlagsStore.seenTutorial`/`markTutorialSeen` (eski `seenQuickstart` salt
okunur miras — portta zaten hiç yazılmamıştı), `BoardWidget.targets`/
`coach`, `RackWidget.highlight`, Setup'ta kapı (`_tanitimGosterilsinMi` →
`_runTutorial`).

**Dört kural portta da geçerli ve kanıtlı:**

1. *Motora dokunmaz* — `kelimeki_core`a action/alan eklenmedi; başlangıç
   durumu doğrudan kurulup `GameController.restore` ile yükleniyor,
   `autoPlayAi: false` (rakip zaten `isAI` değil).
2. *Oyun değildir* — `GameSession`/`CloudGameSession` kurulmuyor, `logStart`
   çağrılmıyor, `games` satırı açılmıyor; gerçek oyun ve `game_starts`
   sayacı ancak tanıtım rotası kapanınca kuruluyor.
3. *Senaryo doğrulanır* — `tutorial_script_test.dart` web betiğinin dokuz
   kontrolünü Dart motorunda koşuyor (+ torba yönü + kapı tablosu).
4. *Kapı dört sinyale bakar* — aynı saf fonksiyon; `hasPlayed` girişlide
   bulut listesi, misafirde yerel kayıt (web ile aynı ayrım); depo yoksa
   gösterilmez (web'de localStorage kapalıyken aynı yön).

**Üç yargı çağrısı:**

- **Hesap yaşı `User.createdAt`ten.** Web `profile.created_at` okuyor;
  portta `KProfile` bu alanı taşımıyor, profil önbelleği de yok. Supabase
  oturumunun `createdAt`i hesabın açılış anı — profil satırı kayıtta
  açıldığından ikisi aynı an. Sonradan açılmış bir profil portu daha "eski"
  gösterir → GÖSTERMEZ; kapının varsayılan yönü, kabul edildi.
- **`TUTORIAL_LAUNCH_AT` yeniden tarihlenmedi.** Anlamı "web yayınından
  önce hesap açan = mevcut oyuncu"; ayrı bir tarih iki platformun farklı
  kişilere göstermesi demek olurdu. Parite testi tarihi web'den okuyor.
- **Sürükleme hissi tekilleşti.** `game_screen`/`online_game_screen`deki
  iki kopya + tanıtımın üçüncüsü → `ui/game/drag_feel.dart` (web'in aynı
  gün yaptığı `dragFeel.ts`in ikizi). `layout_parity_test` artık değeri tek
  Dart kaynağından okuyor, üç ekranda pointer türüne bağlı kullanımı arıyor
  ve yerel kopyayı yasaklıyor; `TAP_SLOP_ON_RELEASE`/`DRAG_LIFT` de web ile
  sayı sayı karşılaştırılıyor.

**Balon geometrisi genelleştirildi, üçüncüsü yazılmadı:** `BoardWidget`in
zoom balonu (`_zoomHintBubble`) artık `_coachBubble`ı çağırıyor; tanıtım
balonu aynı fonksiyonu farklı çapa/yön/genişlikle. Web'deki üç kural
korundu: `ust`/`alt` yön, kuyruk çapanın sütununda, yatay hiza sütuna göre
(sol/sağ üçte bir → yaslı, orta → ortalı). Hedefleri örtmeme kontrolü
`tutorial_script_test`te (web'in #9'u).

**Parite testi ne okuyor (`tutorial_parity_test.dart`):** dört sahnenin
id/say/bubble/hamle(kelime, taşlar, puan, vergi, çarpan, raw)/done/rakip
notu · kapanış başlığı+metni · iki ad · DRAW_ORDER/BAG_FILLER/START_RACKS ·
üç süre (260/1400/2000) · beş balon/mesaj metni + vergi penceresi notu +
kapanış butonu · `TUTORIAL_LAUNCH_AT` · `TutorialGateInput` alan sayısı.
Yorumlar ayrıştırmadan önce atılıyor (`points`/`raw` yorumda da geçiyor).
Bulamazsa DÜŞER — `web_source.dart` deseni.

**Testte bulunan ders:** vurgusuz raf taşına dokunmak SEÇİMİ DEĞİŞTİRMEZ
(web'de `onSelect` de yok sayıyor), yani önceki seçim durur ve hedef kareye
o iner. İlk iddia "kare kabul etmez"di, düştü; davranış doğru, iddia
düzeltildi.

**Cihazda ölçülecek:** `mobile/TESTING.md` §1.9 (süre, yazı ölçeği,
gerçek parmakla sürükleme hissi, yalıtım). APK `main`'e merge + `mobile/**`
ile üretilir; "portta canlı mı" sorusunun cevabı Setup'taki `Derleme` sha'sı.

## Tarayıcı turu — karşılama penceresi + balon düzeltmesi (7 Eylül 2026 akşamı)

> ⚠ **1 Ekim 2026: aşağıdaki karşılama penceresi KALKTI** (ROADMAP #41 karar 5). Kayıt tarihçe olarak duruyor.

Kullanıcı Faz 4'ün Pages derlemesini tarayıcıda denedi ve üç şey bildirdi.
İkisi hataydı, biri eksik bir ürün adımı.

### 1. Balon yazısı sola yapışıyordu (PORT HATASI, ölçüldü)

*"Balon yazıları en sola yapışık geliyor. Özellikle 'rakip hamlesini yaptı'
oku kelime üstünde ama yazı board'un soluna yapışık."*

**Kök sebep bir Flutter değişmezi:** `Stack`, konumsuz çocuğuna **gevşek**
kısıt verir. Gevşek kısıtta `Column`un çapraz ekseni "en geniş çocuk" kadar
olur — yani balonun kendi genişliğine büzülür ve `crossAxisAlignment`
görünür hiçbir iş yapmaz; kutu `Stack`in varsayılan `topStart` hizasına,
yani SOLA düşer. Kuyruk kendi `Positioned`ı ile doğru yerde durduğundan
hata tam olarak "ok doğru, yazı solda" diye görünüyordu.

Düzeltme tek satır: `Column`u `SizedBox(width: double.infinity)` ile sar —
sonsuz genişlik `Stack`in maxWidth'ine kırpılır, `Column` tam genişlik olur,
hiza uygulanır. **Web'de bu hata YOKTU** (flex kabı zaten tam genişlik).

⚠ Bu, Faz 4'te zoom balonunun geometrisi genelleştirilirken girmişti: eski
`_zoomHintBubble` `Column`u doğrudan `Positioned(left:0,right:0)` içindeydi
(TIGHT genişlik → hiza çalışıyordu); ortak `_coachBubble` onu bir `Stack`in
içine aldı ve kısıt sessizce gevşedi. **Ders:** bir widget'ı `Stack`e
taşımak, çocuğun kısıtlarını değiştirir — hizalama o taşımada sessizce ölür.

Regresyon kilidi `tutorial_game_test.dart` → "balon hizası": orta banttaki
balonun merkezi tahtanın merkezine 2 px'ten yakın olmalı, kenar sütundaki
balon sağ yarıda kalmalı ve kuyruk balonun yatay aralığının İÇİNDE olmalı.
Duyarlılığı kanıtlandı — düzeltme geri alınınca sapma **156 px** ölçüldü.

### 2. Oyuncu kendini gerçek oyunda sanıyordu (EKSİK ADIM)

*"İnsanlar setup'dan hemen oynaya basınca kendisini oyunda sanıyor. Girer
girmez 'BÜYÜ kelimesini taşı' deyince oyunun öyle olduğunu düşünebilir ve
kafası karışabilir."*

Tanıtım ekranı gerçek oyun ekranına birebir benziyor (aynı tahta, aynı raf,
aynı başlık) — "burası bir tur" bilgisini ekranın kendisi taşımıyordu; sahne
sayacı (`TANITIM · 1/4`) küçük ve üstte. Artık tanıtım AÇILIRKEN tek bir
karşılama penceresi çıkıyor (kullanıcının yazdığı metin):

| | |
|---|---|
| Başlık | **Kelimeki Tanıtım Turu** |
| Metin | *Yaklaşık 1 dk sürecek ve size oyunu gösterecek kısa tanıtım turuna hoş geldiniz.* |
| Buton | **Devam** |

⚠ Metinde tek düzeltme: `hoşgeldiniz` → **`hoş geldiniz`** (TDK ayrı yazar;
3. sahnenin iyelik ekiyle aynı refleks).

**Pencere kapının parçası DEĞİL:** `shouldShowTutorial` değişmedi, pencere
tanıtım zaten gösterilmeye karar verildikten sonra çıkar ve kendi bayrağı
yoktur — tanıtım "bir kere" gösterildiğinden pencere de bir kere görünür.
İki platformda da aynı kabuk (384 px onay kartı) ve aynı metin;
`tutorial_parity_test` üçünü birden kilitler.

### 3. Balon tipografisi

*"Balon fontlarını da biraz büyütelim. Tek satır uzun olanları 2 satıra
bölelim."* Punto ve genişlik kapağı BİRLİKTE ayarlandı — kapak
daraltılmasa büyüyen punto balonu ekran boyunca uzatır, punto büyütülmese
kapak cümleyi gereksiz kırar:

| Balon | Punto | Genişlik kapağı |
|---|---|---|
| tahta (`coach`) | `clamp(9,2.4vw,13)` → **`clamp(11,3.2vw,16)`** | %96 → **%72** |
| raf / OYNA | aynı | 72vw → **58vw** |

Raf balonu ayrıca ORTALANDI (kullanıcı: *"Hepsinin ortalı ve yerinde olması
lazım"*): cümle rafın tamamı hakkında ve satırın ortası rafın üstüne düşüyor.
OYNA balonu sağda KALDI — o gerçekten sağdaki butonu işaret ediyor. Tahta
balonunun üçte-bir kuralı (sol/orta/sağ) korundu: kenar sütunlarda kuyruk
ancak öyle balonun altında kalıyor (çapa 12'de ölçüldü).

⚠ Balon artık iki satıra kırıldığından `verify-tutorial-script`in örtüşme
kontrolü İKİ değil **ÜÇ** komşu satıra bakıyor; dört sahne de geçiyor
(hedefler her sahnede yalnızca çapa satırında).

### 4. İkinci tur — okun hedefi ve kalan iki balon (aynı akşam)

Kullanıcı web önizlemesini denedi: *"Her şey ok, sadece 'Hamleni tamamlamak
için Oyna' balon yazısının oku Oyna butonunu göstermiyor. Bir de gerçek
oyuna geçince çıkan zoom mesaj fontunu da diğer balonlar kadar büyüt.
Buradan başla balon yazısını da aynı şekilde."*

**Ok neden kaymıştı — Tailwind sınıf sırası (WEB'E ÖZGÜ tuzak):** `Balon`
kabı zaten `items-center` taşıyordu, çağıran ise `items-end` ekliyordu.
Tailwind'de hangisinin kazandığını **sınıf dizesindeki sıra değil, üretilen
CSS'teki sıra** belirler — `items-end` sessizce yutuluyor, kuyruk balonun
ORTASINDA kalıp rafın ortasını gösteriyordu. Hiza artık `style` ile
veriliyor (`hiza: 'sol' | 'orta' | 'sag'` prop'u) ve kuyruk kenardan 12 px
içeride (portun `_Balon`ıyla aynı; tam köşedeki üçgen yuvarlatılmış kenarın
dışına taşmış görünüyor).

**Ders:** aynı özelliği hem kap sınıfında hem çağıranın sınıfında vermek,
CSS sırası belirsiz olduğu için "çalışıyor gibi görünüp sessizce ters
dönen" bir yapı kurar. Bir düzen kararı iki yerden geliyorsa satır içi
stile taşı.

Kilit ölçüyor: `smoke.spec.ts` kuyruğun (`[data-balon-kuyruk]`) yatay
merkezinin OYNA butonunun x aralığında kaldığını iddia ediyor; hizayı
bozunca test düşüyor (kanıtlandı).

**Kalan iki balon da aynı puntoya çekildi** — zoom ipucu ve "Buradan
başla" artık `clamp(11,3.2vw,16)`. Yani ekrandaki ÜÇ balon tek ölçüde;
`tutorial_parity_test` bunu değişmez olarak kilitliyor (`Board.tsx`teki
balon clamp'lerinin hepsi aynı olmalı — filigranlar tabanlarına göre
ayrılıyor).

### 5. Metin turu — vergi notu ve 2. sahnenin cümlesi (aynı akşam)

Kullanıcı iki cümle değiştirdi:

| Yer | Önce | Sonra |
|---|---|---|
| Vergi penceresinin alt notu | *Rakibin bölgesine girmen gerekmiyor — sınırına değmek yetiyor.* | **Rakibin bölgesine değen veya giren bir hamle yaparsan vergisini ödersin.** |
| 2. sahnenin balonu | *Kelime kurdukça sınırın büyür.* | **Kelime kurdukça bölgeni büyütürsün.** |
| 2. sahnenin sonuç satırı | *+15 puan — sınırın köşenin dışına taştı.* | **+15 puan — bölgen köşenin dışına taştı.** |

İkisi de terimi `sınır`dan `bölge`ye çekiyor — tanıtımın öğrettiği ad
`bölge` (verginin adı da "bölge vergisi", bkz. kök `CLAUDE.md` →
"Terminoloji"). Yeni not, projenin başka iki yüzeyindeki cümleyle de
aynı kalıba oturdu (`Landing.tsx` ve `intro_screen.dart`: *"rakibin
bölgesine değen/giren hamle yapabilirsin; ama vergisini ödersin"*).

⚠ Kullanıcının yazdığı iyelik biçimi (`bölgeni`) geçişli bir fiil ister:
`büyür` → **`büyütürsün`**. (`bölgeni büyür` dilbilgisi olarak tökezlerdi.)

Sonuç satırı aynı turda çekildi (kullanıcı onayı): balon "bölge" derken
hemen ardından gelen satırın "sınır" demesi TEK sahnede iki terim olurdu —
tam da kök `CLAUDE.md`'nin "Terminoloji" notunun uyardığı şey.

⚠ Parite testinin bu nota bakan iddiası CÜMLENİN İLK KELİMELERİNE
çapalıydı; metin değişince ayrıştırıcı sessizce kırılırdı. Artık port
sabitinin web dosyasında GEÇTİĞİ doğrulanıyor (boşluklar normalize) — yani
metin bundan sonra serbestçe değişebilir, parite yine kilitli kalır.

### 6. Raf balonu mesaj şeridinin üstüne taşındı (aynı akşam)

Kullanıcı: *"zaten orada 'kelimeyi taşı' balonu duruyor ve mesajlar
görünmüyor… kaydırsak iyi olur"*.

Balon rafın hemen üstüne (`bottom-full`) çapalıydı — orası da mesaj
şeridinin durduğu yer. Örtülen metin çoğunlukla balonun kendisiyle aynı
bilgiydi ("Harfi raftan al, işaretli kareye koy."), yani zarar küçüktü; ama
üst üste binmenin kendisi hatalı görünüyor.

**Çözüm yapıda, sayıda değil:** `relative` (portta `Stack`) artık raf
satırında değil, **mesaj şeridini de kapsayan** bir sarmalayıcıda. Balon
yine `bottom-full` ile onun üstüne taşıyor, dolayısıyla şeridin üstüne
değil tahtanın alt kenarına doğru çıkıyor. Sabit bir "36 px yukarı kaydır"
denmedi: şerit `min-h-[30px]` ile büyüyebilir, magic number bir gün
sessizce yanlış olurdu.

Portta dolgular birleşti — eski `(12,4,12,0)` + `(12,6,12,12)` yerine
`(12,4,12,12)` + aradaki 6 px `SizedBox`; boşluklar birebir aynı kaldı.

Kilit ÖLÇÜYOR, iki tarafta da: web `smoke.spec.ts` balon kutusunun alt
kenarının mesaj şeridinin üst kenarını geçmediğini, port
`tutorial_game_test` aynısını `getRect` ile iddia ediyor. Duyarlılık
kanıtlandı (balon eski yerine konunca port testi 565 > 545 ile düştü).


## Faz 2 — bağlamsal ipuçları (8 Eylül 2026)

### 1 Ekim 2026 — tek balon SIRAYA dönüştü (menü · anlam · zoom · hamleler · torba · mesaj)

1.1.2 (826) cihaz turunda kullanıcı: *"Eğitim balonlarına eklemeler var: 1.
Hamleleri gösteren "Buradan tüm hamleleri görebilirsin" yazsın. 2. Mesajlaşma
balonu "Buradan oyunculara mesaj gönderebilirsin" 3. Üstte avatarı gösteren
"Kullanıcı menüsü için tıkla" 4. Torba "Dışarıda Kalan taşlar burada" (Hepsi
1 kere gösterim) Hepsini 5-6 hamle arayla gösterelim. Zoom ve anlam
balonlarını da bu gruba ekleyip akışı düşünmek lazım. Bence 2-3 hamle sonra
Avatar menü ile başlasın. Sonra 4-5 hamle arayla, kelime anlam uyarısı, zoom,
Hamleler, mesaj ve torba. O kadar devam etmezlerse sorun yok. Yeniden
geldiklerinde görürler."* İki soruya cevap: sayım **TUR** (herkes bir kez
oynadı); misafirde menü **ATLANIR**; ve *"Balonlar misafir YZ oyunlarda da
çıkacak değil mi? Öyleyse mesaj gösterilmemeli. Mesajı en sona koyalım.
Onun yerine torba gelsin."*

**Sonuç — `pickOnboardingHint` (`utils/onboarding.ts` ↔
`util/onboarding.dart`, saf):**

| Kural | Değer |
|---|---|
| Sıra | menü → anlam → zoom → hamleler → torba → mesaj |
| İlk balon | ekran açılışından `ONBOARDING_HINT_FIRST_ROUNDS` = 2 tur sonra |
| Aralık | bu ekranda son balondan `ONBOARDING_HINT_GAP_ROUNDS` = 4 tur sonra |
| Tavan | her balon BİR KEZ (cihaz sayacı; zoom eski `zoom-hint-shown`/`zoom-tried` anahtarlarından) |
| Atlanır | bu ekranda çizilemeyen: misafirde menü, Canlı'da anlam, YZ oyununda mesaj, köşe bloğu doluyken zoom |
| Bekler | anlam: kelime oturmayan hamlede ve açılıştan 6 turdan önce (30 Eylül'ün "12-14 toplam hamle" kararı korundu — misafirde menü atlanınca anlam yoksa 2. turda çıkardı) |

2 kişilik YZ oyununda: menü 4. · anlam 12. · zoom 20. · hamleler 28. · torba
36. hamle. İlk oyun ~33 hamlede bittiği için torba ve mesaj sonraki oyunlara
kalır — kullanıcı: *"sorun yok"*.

**Zoom balonu artık AÇILIŞTA çıkmıyor.** 1 Eylül'den beri ekran açılırken
karar veriliyordu (tavan 2, `shouldShowZoomHint`); o yol silindi, balonu
sıra açıyor (`useBoardZoom.showHint` ↔ `_zoomHintGoster`). Zoom'u kendi
denemiş oyuncuya yine hiç gösterilmez.

**Yeni yüzey — öğeye çapalı balon:** `HintBubble.tsx` ↔
`ui/game/hint_bubble.dart` (`HintAnchor`). Görsel dil tahta balonlarıyla aynı
(mavi, beyaz kalın, `clamp(11px,3.2vw,16px)`). Web'de hedefin ÇOCUĞU
(`relative` hedef, `pointer-events-none`); portta `OverlayPortal` +
`CompositedTransformFollower` (kart `ClipRRect`i kırpmasın, `IgnorePointer`).
⚠ `OverlayPortalController.show()` build sırasında ÇAĞRILAMAZ — portal ilk
kareden sonra bir kez açılıyor, görünürlüğü builder'daki `show` taşıyor
(ilk deneme `didUpdateWidget`ta aç/kapa idi, assert verdi).

**Sayaç ortak:** web `hooks/useOnboardingHints.ts` (App.tsx +
OnlineGameScreen.tsx) ↔ port `ui/game/onboarding_hints.dart`
(`OnboardingHintScheduler`, iki oyun ekranı). Açılıştaki geçmiş SAYILMAZ
(kayıttan devam balon uydurmasın), geçmiş kısalırsa (aynı ekranda yeni oyun)
yeniden kurulur. Canlı'da ilk senkron sayacı kurar.

**Kilitler:** `npm run verify-tutorial-script` §10 (15 vaka) ↔
`tutorial_script_test.dart` (aynı vakalar), `tutorial_parity_test.dart`
(sıra · üç eşik · metinler web kaynağından), `zoom_hint_test.dart` (ekranda:
2. turdan sonra zoom, gösterildiyse hamleler, denediyse yok, torba balonu
TORBA'nın üstünde ve kapanıyor, girişliye ilk menü), `tests/smoke.spec.ts`
"tahta zoom" (aynı akış, gerçek paslarla).

#### "Geri" için balon — EKLENMEDİ (1 Ekim 2026, kullanıcı kararı, ölçümle)

Soru (kullanıcı): *"Geri tuşuna da balon çıkartmak gerekir mi? Yeni gelenler
nasıl çıkacağını bulabiliyor mu?"* Karar: **balon eklenmez.** Gerekçe:
"← Geri" logonun altında YAZIYLA duruyor (gizli bir simge değil), sıra zaten
6 balon/~22 tur ve çıkış ihtiyacı balonun çıkabileceği turdan önce doğuyor.

Ölçüm (son 30 gün; "Geri'ye basıldı" olayı YOK, dolaylı iz):
- `game_starts` + `game_finishes`, `anon_id` başına ilk oyun (154 yeni
  oyuncu): Android 60 → 9 bitirdi · 15 bitirmeden YENİ oyun başlattı (8'i
  30 dk içinde) · 36 bir daha başlatmadı; iOS 25 → 4 · 8 (5) · 13; web 69 →
  9 · 9 (4) · 51. Bitirmeden yeni oyun başlatan 32 kişi kurulum ekranına
  dönebilmiş (uygulamayı kapatıp açma da bu sayıya karışabilir).
- `web_sessions` (bitmemiş oyun oturumları): 0 hamlede çıkan 11 oturum
  (medyan 2 dk), 1-2 hamle 6, 3-5 hamle 3, 6-10 hamle 10 (medyan ~9 dk),
  11+ 2. Dokuzu oyun ekranından `login`/`store`/`signup_form` adımına geçmiş
  (menü bulunuyor).

Sonuç: "çıkamadım" izi yok; asıl kayıp **0 hamlede bırakanlar** — bu
"nasıl oynanır"ın sorusu. 1.1.2 sahaya inince aynı sorgularla tekrar
karşılaştırılır. Kesin ölçü gerekirse yol: Geri'ye basışı sayan bir adım
(şimdilik gerek görülmedi).

### 30 Eylül 2026 — üç mekanik ipucu KALDIRILDI, yerine `anlam`

Kullanıcı Instagram bio linkinden gelen bir ziyaretçi gibi uçtan uca oynadı
(karşılama → tanıtım → gerçek oyun) ve kararı verdi: *"gerçek oyunda çıkan
bölgeni büyüttün, x2/x3 hatırlatması, vergi hatırlatması vb bence olmamalı.
Onun yerine bir kere bir kelimeyi gösterip, 'üzerine tıklarsan kelimenin
anlamı gelir'"*. Çift tık balonu için *"zaten varsa kalsın"* — DEĞİŞMEDİ.

| id | Ne zaman | Cümle |
|---|---|---|
| `anlam` | tahtaya kelime oturdu — **YZ'nin hamlesi de sayılır** (eskiden yalnızca insan) | *Kelimenin üzerine tıklarsan anlamı gelir.* |

- **Çapa** hamlenin ilk karesi (`lastMoveCells[0]`): o hücreye dokununca
  geçen kelime(ler)in anlamı açılıyor — web `Board.tsx`, port
  `game_screen.dart` (`meanings` deposu).
- **YZ neden sayılıyor:** eski cümleler oyuncunun KENDİ eylemini anlatıyordu
  ("değdin", "bölgen"); bu cümle bir etkileşimi anlatıyor ve YZ oynadıktan
  sonra sıra oyuncuda — okuyacağı an tam o.
- **Yapı korundu** (kimlik · sıra · ipucu başına tavan 1 · 4 sn · saf
  `pickOnboardingHint`); girdi artık tek alan: `wordPlaced`. Eski sayaç
  anahtarları (`kelimeki:hint-shown:vergi` · portta `hint_shown_vergi`…)
  cihazlarda kalabilir, okunmuyor.
- **Zoom balonuyla arada en az 3 hamle** (`ONBOARDING_HINT_MIN_MOVES` ↔
  `onboardingHintMinMoves`, parite testiyle kilitli). Kullanıcı: *"zoom
  balonu ile aynı anda çıkmasın, aralarında en az 2-3 hamle geçsin"*. Zoom
  balonu yalnızca ekran AÇILIRKEN çıktığı için sayaç açılıştan sayılıyor
  (tetikleyen hamle dahil; pas/değişim sayılır, vergi satırı sayılmaz) —
  balonun o açılışta çıkıp çıkmadığına bakılmıyor, iki karar birbirine
  bağlanmıyor. Bedeli: zoom balonu çıkmamış olsa da ipucu 3. hamleyi bekler.
- **1 Ekim 2026, 1.1.2 cihaz turu (kullanıcı, iPhone): eşik 3 → 12, balon ilk
  3 satırda ALTA.** İki hamleden sonra çıkan balonun çapası tahtanın 1.
  satırındaydı; kural yalnız 0. satırı alta aldığından balon üstte tahtanın
  kenarına taştı ve KESİLDİ. Kullanıcı: *"Bu balonu 6-7. hamlelerde
  çıkartmak lazım bence, o zaman oyun ortaya doğru gelmiş olur."*;
  netleştirme: *"karşılıklı 6-7 hamle … 12-14 toplam hamle sonra"* →
  `ONBOARDING_HINT_MIN_MOVES = 12` (YZ hamleleri dahil: 2 kişilikte iki
  tarafın 6'şar hamlesi) + `ONBOARDING_HINT_ALT_ROWS = 3` /
  `onboardingHintYon(r)` (r < 3 → `alt`; balon dar ekranda iki satır ≈ 1,5
  hücre + kuyruk). Port ikizi `onboardingHintMinMoves` /
  `onboardingHintAltRows` / `onboardingHintYon`, parite testi ikisini de
  web kaynağından okuyor. Tanıtımın KENDİ balonu (sabit senaryo) değişmedi.
- **Canlı oyunda YOK — kullanıcı kararı** (30 Eylül 2026): *"Canlı
  oyunlarda çıkmasın. Zaten canlı oynayacak kadar ilerlediyse biliyordur."*
  Kapsam yalnızca YEREL (YZ/hotseat) oyun.
- **Kapılar:** `verify-tutorial-script` §10 · `tutorial_script_test.dart`
  §10 · `tutorial_parity_test.dart` (metin/sıra/tavan web kaynağından).

Aşağıdaki 8 Eylül anlatısı TARİHÇEDİR — üç ipucunun neden var olduğunu ve
sıra/tavan kurallarını anlatır; bugünkü davranış yukarıdaki tablo.

Tanıtım yalnızca YENİ gelene ve yalnızca BİR KEZ açılıyor, üstelik her
sahnesinde "ATLA →" duruyor. Atlayan — ya da kapının hiç göstermediği mevcut
oyuncu — Kelimeki'yi ayıran mekanikleri hiç öğrenmeden oynuyordu. İpuçları o
boşluğu GERÇEK oyunda, mekanik YAŞANDIĞI anda kapatıyor.

| id | Ne zaman | Cümle |
|---|---|---|
| `vergi` | hamle bir rakip bölgesine vergi ödedi (`lostShares` dolu) | *Rakibin bölgesine değdin — bu yüzden puanının bir kısmı ona gitti.* |
| `carpan` | kurulan kelimelerden biri ×2/×3 aldı (`wordScores`) | *Sarı bölgede kelime puanı 2 katı, tam ortadaki karede 3 katı olur.* |
| `bolge` | hamleden SONRA bölge kendi 4×4 köşe bloğunun dışına taşıyor | *Bölgen büyüdü — kendi taşlarınla ilerledikçe köşenin dışına taşar.* |

**Terim `bölge`, `sınır` değil.** Plandaki adlar (*"sınırın büyüdü"*) 7 Eylül
akşamının metin turunda tanıtımın kendisinde zaten düzeltilmişti (`sınırın
büyür` → `bölgeni büyütürsün`); üç ipucu o dille aynı hizada. Doğrulayıcı
metinlerde `sınır` geçmesini AYRICA yasaklıyor — kural yorumda kalsa bir
sonraki cümle yine "sınır" derdi.

**Karar saf bir fonksiyonda:** `pickOnboardingHint(input, shown)`
(`utils/onboarding.ts` ↔ `util/onboarding.dart`). Sayaçlar çağıranda
(cihaz-yerel, ipucu BAŞINA tavan 1 — 12 Eylül 2026'da 2'den indi, aşağı
bkz.) — böylece tablo `verify-tutorial-script`
ve `tutorial_script_test.dart`ta depolamaya hiç dokunmadan koşuyor. İki kural
kolay kaçırılıyor ve ikisi de kilitli:

1. **Sıra sabit:** `vergi › carpan › bolge`. Aynı hamlede üçü birden hak
   edilebilir (tanıtımın 4. sahnesi tam olarak öyleydi: hem ×3 hem vergi),
   ama ekranda aynı anda TEK balon olur. Sıra "en şaşırtıcı önce": `vergi`
   sorulmadan cevaplanmazsa oyuncu puan kaybını bir HATA sanır; `bolge` ise
   tahtada zaten görünüyor (dış hat çizgisi büyüyor).
2. **Tavana çarpan bir ipucu ötekileri SUSTURMAZ** — üçü farklı mekaniği
   anlatıyor ve oyuncu ikisini bir oyunda, üçüncüsünü haftalar sonra
   yaşayabilir.

### Oyun sonu kutlaması — ilk galibiyet / ilk puan (12 Eylül 2026)

Kullanıcı önce *"mümkünse oyun sonu modalında 'Tebrikler ilk puanını
kazandın' mesajı (eğer kazanmışsa)"* dedi; sorulunca ayrımı kendisi
netleştirdi ve **iki farklı mesaj** çıktı:

| Kim | Ölçüt | Kaynak | Metin |
|---|---|---|---|
| Girişli | ilk **GALİBİYET** (n oyun oynamış olsa da) | HESAP — `player_stats_overall.wins` | *Tebrikler, ilk oyununu kazandın!* |
| Misafir | ilk **PUAN** (`leaguePoints > 0`) | CİHAZ bayrağı | *Tebrikler, ilk puanını kazandın. Bu puanı kaybetmemek için hemen giriş yap.* |

**Neden iki ayrı kaynak.** Girişlide cihaz bayrağı YANLIŞ olurdu: telefon
değiştiren ya da uygulamayı silip kuran kişi yıllar sonra yeniden "ilk
oyununu kazandın" görürdü. Misafirde ise sunucuda sayılacak bir şey YOK —
hesap yok. Mesajın kendisi zaten bunu söylüyor: puan kaydedilmiyor,
kaydolmaya davet var. Yani ikisi "aynı özelliğin iki hâli" değil, iki ayrı
ürün kararı: biri kutlama, öteki dönüşüm çağrısı.

**İki ölçüt de aynı şey DEĞİL.** 2 kişilik oyunda "kazandı" ile "puan aldı"
çakışıyor (2. sıra 0 puan alır), 4 kişilikte ayrışıyor: 2. sıra puan alır
ama kazanmamıştır. Doğrulayıcının son iki vakası tam bu ayrımı kilitliyor.

**`wins` neden kaydın ARDINDAN okunuyor.** Kaydı yazmadan önce okunsaydı
`0` beklenirdi — ama kaydın sunucuya düşüp düşmediği bilinemezdi ve
çevrimdışı biten bir oyunda mesaj YANLIŞ çıkardı. Sonradan okunan `wins == 1`
tek bir şeyi söylüyor: **bu oyun sunucuya düştü VE hesabın ilk galibiyeti.**
Kayıt düşmediyse sayı artmaz, mesaj çıkmaz — güvenli yön. (`totalWins: null`
= istek düştü → yine sessiz; doğrulayıcıda kendi vakası var.)

⚠ **Beraberlik kutlanmıyor** ve bu `wins`in tanımından geliyor:
`count(*) filter (where games.result = 'win')`, beraberlik `'tie'`. Sıralamada
rank 1 olsa da kutlama çıkmaz, bir sonraki gerçek galibiyette çıkar.

**Karar ÇAĞIRANDA, bileşende değil** — `aiLevelForBadge` deseninin aynısı:
`GameOver` "ben kimim" bilmiyor (yalnız `players` alıyor) ve iki çağıranın
kaynağı farklı. Yerel ekran iki dalı da kurabilir, Canlı ekran yalnız üye
dalını (oyun zaten hesap gerektiriyor).

**27 Kasım 2026 — ÜÇÜNCÜ kimlik `misafirOyun` (kayıp misafire kayıt çağrısı).**
ROADMAP "Reklam kesik; yeni üye oyun bitirmiyor" 3. adımı, kullanıcı kararı
*"3. adımı ölçümsüz doğrudan yapalım"*. Gerekçe (16 Kas ölçümü, 8 Kas sonrası
37 yeni cihaz): oyun BİTİREN 5 cihazın hepsi misafirdi ve hiçbiri kaydolmadı;
kaydolan 7 cihazın hiçbiri oyun bitirmemişti. Çağrı yalnızca PUAN alan misafire
çıktığı için (`pickFirstWinCelebration`) kaybeden/puansız misafir oyun sonunda
hiçbir şey görmüyordu.

| Kim | Ölçüt | Metin |
|---|---|---|
| Misafir, puan aldı | `earnedPoints` + bayrak yok | *Tebrikler, ilk puanını kazandın. …* (`misafir`, DEĞİŞMEDİ) |
| **Misafir, puan almadı** | `!earnedPoints` + bayrak yok | *Oyun bitti. Sonraki oyunlarının puanı k-lig sıralamasına girsin, geçmişin saklansın: hemen giriş yap.* (`misafirOyun`) |

**AYNI cihaz bayrağı** (`kelimeki:first-points-celebrated` ↔ `FlagsStore`):
bir cihaza ÖMÜR BOYU en fazla BİR kayıt çağrısı çıkar, hangisi önce gelirse.
Bilinçli takas: önce kaybeden misafir sonra kazanırsa "ilk puanını kazandın"
görmez — ama kaybeden misafiri her oyun sonunda kovalamak daha kötü, ve ikinci
bir bayrak/depolama ayrı bir port işi olurdu. Girişli dal DEĞİŞMEDİ (kaybeden
girişliye hiçbir şey çıkmaz). Metin yalnız üyeye AÇIK olanı söylüyor
(`MEMBERSHIP_PERKS` ile aynı iddia; bitmiş misafir oyunu hesaba TAŞINMADIĞI için
"oyunların kaybolmasın" DENMEDİ). Apostrof YOK: parite testi metni `[^']*` ile
okuyor. Kimlik adı camelCase çünkü Dart enum adıyla (`id.name`) aranıyor.
CTA butonu iki misafir kimliği için de çıkıyor (`FIRST_WIN_GUEST_IDS`).
Aynı turda `MembershipPerksBox` maddeleri somutlaştı: *"Skor takibi ve k-lig
sıralaması"* → *"Puanların k-lig sıralamasına girsin, skorların saklansın"*,
*"Cihazlar arası kesintisiz devam etme"* → *"Bir cihazda başla, öbüründen
kaldığın yerden devam et"* (web `Setup.tsx` ↔ `membership_perks_box.dart`).
**ÖLÇÜM YOK** (kullanıcı kararı): etkisi okunacaksa kayıt/oyun-bitiren oranı
`funnel_events`'ten; yüzey alanı eklenmedi. **Yayın (28 Kas 2026, kullanıcı kararı):**
web ve port AYRI PR. Web yarısı önce `main`'e girdi; eski Dart testleri yeni TS'i
okuyup geçti (`tutorial_parity_test` Dart kimliklerini dolaşır, fazladan web kimliği
onu düşürmez). Port yarısı taslak PR (1.1.8) ve **web `main`'de olduktan SONRA** merge
edilir: yeni parite testi `FIRST_WIN_GUEST_IDS` kümesini web kaynağından okuyor.
Araya giren fark: web misafiri çağrıyı görür, uygulama 1.1.8'e kadar görmez.

**Metin TEK kaynak.** İlk sürümde misafir cümlesi JSX'te butonun iki yanına
İKİNCİ KEZ yazılmıştı — bu depodaki en sık bayatlama biçimi. Düzeltildi:
`FIRST_WIN_GUEST_CTA` ayrı bir sabit ve çizim cümleyi ondan BÖLÜYOR; parça
cümlede geçmezse buton hiç çıkmayacağından doğrulayıcı içermeyi ayrıca
kontrol ediyor.

⚠ **Bir test sözleşmesi ödünç alındı ve CI'ı düşürdü (12 Eylül 2026).**
Banner'a önce `data-metin-kutusu="ilk-kutlama"` işareti kondu. O işaret bu
depoda **skor ızgarasının sabit genişlikli sayı/başlık hücrelerini**
gösteriyor ve `tests/text-scale*.spec.ts` onu taşıyan HER öğe için üç şey
birden iddia ediyor: *sarmayacak · kutusundan taşmayacak · SAĞA yaslı*.
Kutlama banner'ı ortalanmış, doğal olarak SARAN bir cümle — üç iddiadan
ikisini yapısı gereği tutamaz, ve iki Playwright testi birden düştü.
İşaret `data-kutlama="ilk"` oldu; testler dokunulmadı.

**Ders:** bir `data-*` işareti koymadan önce **onu kimin okuduğuna** bak.
Bu depoda bazı işaretler yalnızca "seçici" değil, bir SÖZLEŞME — ve
sözleşme testte yazılı, işaretin adında değil. (Aynı sınıfın başka bir
örneği: `layout_parity_test.dart` `GameOver.tsx`'teki `w-[29px]` sınıfından
sayı çekiyor.)

⚠ **Yan fayda — düşen test özelliğin ÇALIŞTIĞINI kanıtladı:** hata mesajı
banner'ın metnini olduğu gibi bastı (*"Tebrikler, ilk puanını kazandın…"*),
yani Playwright fixture'ındaki misafir oyunu kazanıyor ve misafir dalı
gerçek tarayıcıda uçtan uca doğru çalışıyor.

⚠ **Port farkı — KULLANICI ONAYLADI (12 Eylül 2026: *"Portta butona gerek
yok"*).** Portta oyun ekranından açılabilen bir giriş penceresi YOK (web'de
`showLoginModal` var), bu yüzden misafir metni portta düz kalıyor — cümle
aynı, "hemen giriş yap" tıklanabilir değil. Bu bir eksik değil, kayda
geçmiş bir karar: portta butonu doğru yere bağlamak oyun ekranına yeni bir
giriş yolu açmak demekti ve cümle butonsuz da işini yapıyor.

### Tavan 2 → 1 (12 Eylül 2026, kullanıcı kararı)

Sözleri birebir: *"İlk defa oynayan kişiye oyun sırasında çıkan max 6
gösterim iyi bir deneyim değil. Onu her bir mesaj için 1 kere olacak şekilde
düzelteceğiz."*

**Aritmetik neden burada kaçtı:** tavan "ipucu BAŞINA" diye tasarlandı ve
yukarıdaki 2. kural (biri susunca ötekiler susmaz) tek başına doğru. Ama
üçünün TOPLAMI hiç hesaplanmadı: 3 ipucu × 2 gösterim = **6 balon**, üstelik
hepsi ilk birkaç oyunda, yani tam da oyuncunun oyunu öğrenmeye çalıştığı
anda. Ders: bir tavan "öğe başına" konurken **öğe SAYISIYLA çarpılıp** son
kullanıcının göreceği toplam da yazılmalı.

Değişen tek şey sabitin değeri (`ONBOARDING_HINT_MAX_SHOWS` ↔
`onboardingHintMaxShows`, ikisi de `1`). **Tasarım DEĞİŞMEDİ:** tavan hâlâ
ipucu başına, sıra hâlâ `vergi › carpan › bolge`, karar hâlâ aynı saf
fonksiyonda. Doğrulayıcı ve testler tavanı sabitten okuduğu için (hard-code
edilmiş `2` yok) vaka tablosu olduğu gibi geçerli kaldı —
`npm run verify-tutorial-script` yeşil, `tutorial_parity_test.dart` iki
tarafın değerini karşılaştırmaya devam ediyor.

**Çizim ikinci bir geometri yazmıyor:** balon `Board`un mevcut `coach`
prop'u (tanıtımın çizdiği balonun aynısı). Çapa cümlenin ANLATTIĞI kare —
çarpanda bonus bölgesine düşen taş, bölgede köşe bloğunun dışına taşan
hücre, vergide hamlenin ilk karesi. Yön `ust`, 0. satırda `alt` (tanıtımın
1. sahnesindeki kuralın aynısı).

⚠ **Planın yazılı önceliği UYGULANAMADI — ölçüldü.** Plan *"Sınır İhlali
penceresi › zoom balonu › onboarding ipucu"* diyordu. Ama zoom balonu bir kez
gösterilmeye karar verilince **oyun BOYUNCA duruyor**: `useBoardZoom`'daki
`hint` yalnızca çift dokunuş DENENİRSE kapanıyor, başka hiçbir yerde
(portta `_zoomHint` aynı). Yazılı sıra uygulansaydı ipuçları tam da hedef
kitlesinde — ilk iki oyun açılışında, yani zoom'u henüz denememiş kişide —
HİÇ görünmezdi. Sıra ters çevrildi: **Sınır İhlali penceresi › onboarding
ipucu › zoom balonu**. Bedeli küçük ve geçici: ipucu 4 saniye duruyor, zoom
balonu o pencereden sonra geri geliyor.

**Süre neden 4 sn:** tanıtımın "Rakip hamlesini yaptı" balonu 2 sn duruyor
ama orada söylenen şey bir OLAY; burada bir KURAL anlatılıyor ve cümle iki
satır. YZ 1,1 sn sonra oynamaya başladığından balon rakibin hamlesiyle
çakışıyor — kabul edildi: balon oyuncunun KENDİ karesini işaret ediyor, YZ
başka yere oynuyor.

**Kapsam bugün yalnızca YEREL (YZ) oyun.** Canlı oyun ekranı aynı `Board`u
kullanıyor ve prop hazır, ama hamle akışı sunucudan geliyor (`moveRows`) —
ayrı bir tetikleme yolu demek. Tanıtım da yalnızca ilk YEREL oyunda açıldığı
için ipuçlarının kitlesi zaten orada; Canlı'ya genişletmek ayrı bir iş.

**Tarayıcı testi YOK, bilerek:** ipucu ancak birkaç hamle sonra (bölge köşe
bloğunu aşınca, merkeze varınca) doğabiliyor; bunu duman testinde kurmak
uydurma bir kayıt fixture'ı gerektirirdi. Karar saf fonksiyonda ve iki
platformda yedişer vakayla kilitli; ekrandaki hâli elle koşuluyor
(`TESTING.md` §13.6, `mobile/TESTING.md` §1.9).

### Tanıtımın vergi penceresi: "Rakip kullanıcısına" → "rakibine" (2 Ekim 2026)

Kullanıcı 1.1.2'de (iPhone) gördü: *"Burada 'rakip kullanıcısına' yanlış
'rakibine' yaz."* Tanıtımda rakibin ADI "Rakip" olduğu için gerçek oyunun
kalıbı (`<ad> kullanıcısına`) burada "Rakip kullanıcısına" diye okunuyordu.
Tanıtımın penceresi artık *"… N puanı rakibine vergi olarak gidecek."*
(ad yok). **Gerçek oyunların penceresi DEĞİŞMEDİ** (`App.tsx`,
`OnlineGameScreen.tsx`, `invasion_confirm.dart` — orada gerçek bir isim var:
*"Esiner kullanıcısına"*). Web hemen yayında; port yarısı
(`tutorial_game.dart`) 12 Ekim trenine taslak PR. İki taraf arasında metni
kilitleyen parite testi YOK — bu yüzden web tek başına gidebildi.

### Kapı açığı: üye olarak oynayıp çıkış yapan cihaz tanıtıma düşüyordu (2 Ekim 2026)

**Vaka (ölçüldü):** kullanıcı 1.1.2'ye güncellenen Android telefonda,
çıkış yapmış hâlde YZ oyunu başlatınca tanıtım açıldı. `tutorial_events` →
`anon_id 35a435b1-…` 1 Eki 22:04 UTC `start/auto` (1.1.2); aynı cihazın
`game_starts`ında 26-30 Eylül arası **üye olarak** (`is_guest=false`) 3 oyun.

**Sebep:** `shouldShowTutorial`in dört sinyalinden üyeyi "hesap yaşı"
durduruyordu, ama o dal cihaza "görüldü" BAYRAĞI koymuyordu. Misafirde
kapının baktığı oyun sinyali (`hasPlayed`) yalnızca YARIM kayıt — bitmiş
oyunlar sayılmıyor. Sonuç: aynı cihaz çıkış yapınca "yeni gelen" sayıldı.

**Düzeltme (kullanıcı: *"Yap"*):** cihazda GERÇEK bir oyun başladığı an
`markTutorialSeen()` — web `startLocalGame` + Canlı oyun açılışı
(`onlineGame` dolunca), port `setup_screen.dart`. Kapının saf fonksiyonu
DEĞİŞMEDİ (dört sinyal aynı); değişen, bayrağın konduğu yerlerin sayısı.
Bilinçli sınır: bu düzeltmeden ÖNCE oynamış ve hiç tanıtım görmemiş bir
cihaz, bir sonraki oyununa kadar yine tanıtımı görebilir (geriye dönük
bayrak yok — o cihazın "oynadı" bilgisi yerelde durmuyor). Web hemen
yayında, port 12 Ekim treninde.

### Son-raf joker balonu — sıraya GİRMEYEN, duruma bağlı yedinci balon (25 Kasım 2026)

Kullanıcı isteği, sözleri birebir: *"Oyunda son rafta joker varsa tek seferlik
rafa doğru bir bilgi balonu (hep kullandığımız gibi) çıkartıp 'Tek veya çift
jokerle bit, +25/50 puan bonus kazan. Ama dikkat, elinde kalınsa -10 puan
yazar.'"* ("kalınsa" yazım hatası "kalırsa" yapıldı.) Kural kaynağı: `docs/decisions/game-rules.md` → "Rafta kalan joker −10"
(#983) — **bu balon o PR'a bağımlı**, metin −10 diyor; #983'ten ÖNCE yayınlanırsa
yanlış kural söyler. Bu yüzden PR #983'ün dalının üstüne istiflendi.

**Tetik (`hasJokerEndgame` + "sıra bende"):** torba BOŞ (bu raf son raf) ve
sırası gelen oyuncunun rafında en az bir joker (`letter === '?'`). Rakibin
sırasında çıkmaz — "bitir" demenin anlamı yok. Yerel oyunda "sıra bende" =
sırası gelen insan (hotseat dahil), Canlı'da `state.current === mySlotIndex`.
Karar, `moves` değişince çalışan mevcut effect'te verilir (rakip/YZ oynadıktan
sonra sıra sana geçince yakalar).

**Neden SIRAYA girmedi:** diğer altı balon ARAYÜZÜ anlatır ve tur sayısıyla
açılır (2. tur → 4'er tur arayla); sıraya sokulsaydı önündeki balonlar
bitmeden (ilk oyun ~33 hamlede biter) HİÇ çıkmazdı. Bu yüzden
`ONBOARDING_HINT_ORDER`da YOK (port `onboardingHintOrder` de aynı; parite
testi sırayı satır satır karşılaştırıyor) ve `pickOnboardingHint` onu en başta,
tur eşiklerine bakmadan karara bağlıyor. Yine de her balon gibi cihaz başına
**en fazla bir kez** (`ONBOARDING_HINT_MAX_SHOWS`) ve bu ekranda çizilemiyorsa
(`available.joker` false) atlanır.

**Üç bilinçli sapma (hepsi `verify-tutorial-script` + `tutorial_parity_test`
ile kilitli):**
1. **İki cümle.** Tanıtımın "tek cümle bütçesi" (7 Eylül) bu balon için aşıldı:
   metni kullanıcı verdi, iki fikir taşıyor (bonus + ceza). Kapı bunu
   "joker TAM İKİ cümle olmalı" diye kilitliyor, öteki altısı tek cümle kalıyor.
2. **7 sn, 4 sn değil** (`ONBOARDING_HINT_JOKER_MS`, `RANDOM_HINT_MS` emsali):
   ~95 karakter 4 sn'de okunmaz. Hook süreyi `onboardingHintMs(id)`den okuyor.
3. **Metin DÜZ sabit, kuraldan türetilmiyor** — parite testi
   `  <id>: '...'` kalıbıyla web kaynağını regex'le okuyor, şablon dize olamaz.
   Bayatlama kapısı doğrulayıcıda: metin `+${jokerFinishBonus(1)}/${jokerFinishBonus(2)}`
   ve `-${JOKER_END_PENALTY} puan`ı içermiyorsa `verify-tutorial-script` düşer
   (bonus tablosu ya da ceza sabiti oynarsa).

**Çizim:** `HintBubble` yon `ust`, hiza `orta`, rafın SARMALAYICISINA çapalı
(`App.tsx` + `OnlineGameScreen.tsx`, ikisi aynı desen; portta `HintAnchor` ile
`_rackKey`in DIŞINDA — sürükle-bırak alanı değişmedi). Bonus kuralının
kendisi: yalnız oyunu BİTİREN hamlenin taşlarının TAMAMI joker ise
(`jokerFinishBonus`: 1 joker +25, 2 joker +50); ceza rafta kalan HER jokere işler.

Port ikizi: `util/onboarding.dart` (`OnboardingHintId.joker`, `hasJokerEndgame`,
`onboardingHintMs`), `OnboardingHintScheduler.onMoves(jokerEndgame:)`,
`game_screen.dart` + `online_game_screen.dart`. Cihaz kontrolü:
`mobile/TESTING.md` §37, web: `TESTING.md` §10.

## Faz 3 — tanıtımı tekrar oynama (8 Eylül 2026)

"Nasıl oynanır?" penceresinin **en başında** bir buton:
**Tanıtım turunu oyna (1 dk)** (`TUTORIAL_REPLAY_CTA`). Süre etikette yazılı,
çünkü asıl itiraz "okumaya vaktim yok"tu — bir dakikadan kısa olduğunu
görmeden kimse başlatmaz; karşılama penceresindeki *"Yaklaşık 1 dk"* ile aynı
vaat. Metnin altına gömülü bir link değil, ilk görülen şey: kuralları OKUMAK
yerine oynayarak öğrenmek isteyen için pencerenin tepesi doğru yer.

**Yalnızca "Hızlı Başlangıç" adımında** — "Detaylı Kurallar" bir referans
metni, oraya bakan kişi zaten okumayı seçmiştir.

**Yalnızca SETUP'tan açılan pencerede.** Aynı `HelpModal` beş yerden açılıyor
(Setup, hesap menüsü, iki oyun ekranı, statik `/nasil-oynanir/`) ve tanıtım
tam ekran: süren bir oyunun (hele Canlı bir oyunun) üstüne binmesi oyuncuyu
tahtasından koparırdı. Bu yüzden `onReplayTutorial` OPSİYONEL bir prop
(`HelpModal` ↔ `help_modal.dart`) — verilmezse buton hiç çıkmaz, kararı
çağıran veriyor.

**Kapanışta gerçek oyun BAŞLAMAZ.** Tekrar modunda kadro yok:
`setTutorial({ replay: true })` → `startLocalGame` hiç çağrılmıyor, kullanıcı
Setup'a dönüyor. Kapanış butonunun sözü de değişiyor —
`TUTORIAL_FINISH_BUTTON` (*Gerçek oyuna başla*) ↔
`TUTORIAL_REPLAY_FINISH_BUTTON` (*Kapat*). Duman testi tam bunu kilitliyor
("oyun BAŞLAMAZ": Setup görünür, "Pas Geç" yok).

⚠ **Etiketler JSX'ten `tutorialScript.ts`e taşındı.** Parite testi kapanış
butonunu `TutorialGame.tsx`ten regex'le söküyordu (`>Gerçek oyuna başla<`);
metin koşullu hâle gelince o desen kırılırdı. İkisi de artık senaryo
dosyasında ve parite testi oradan okuyor — port ikizi `tutorial_script.dart`
(etiketler portta BÜYÜK harfli, web `uppercase` sınıfıyla büyüttüğü için
karşılaştırma `trUpper` ile).

**Oynamak tanıtımı TÜKETİR.** Tekrar başlatmak da `markTutorialSeen()`
çağırıyor. Bu, "yardımı okumak tanıtımı tüketmez" kuralıyla çelişmiyor —
oradaki ayrım OKUMAK ↔ OYNAMAK; tanıtımı Help'ten oynayan biri onu görmüştür.

## Faz 5 — ölçüm (8 Eylül 2026)

Tanıtımın varlık gerekçesi ölçülebilir bir iddiaydı (*"çoğu kişi okumuyor,
sıkılıp çıkıyor"*) ve o iddianın doğrulanacağı hiçbir sayı yoktu: tanıtım
bilerek bir "oyun" sayılmadığından (`logGameStart` çağrılmaz, `games` satırı
açılmaz) huninin hiçbir adımında görünmüyordu.

**`tutorial_events`** (migration `20260908062707_tutorial_events_funnel`,
canlıya uygulandı ve doğrulandı): `event` (`start`/`finish`/`skip`) ·
`step` (yalnızca `skip`te, ekrandaki "TANITIM · n/4" ile aynı numara) ·
`source` (`auto`/`replay`) · `platform` · `app_version` · `anon_id`.

⚠ **`user_id` YOK ve tabloda böyle bir kolon da yok** — `game_starts`taki
aynı gizlilik kararı: `PrivacyModal` bölüm 6 anonim cihaz kodu için
"hesabınızla ASLA eşleştirilmez" diyor, ikisini aynı satıra koymak tam
olarak o eşleştirmeyi yapardı. RLS: iki istemci rolüne de INSERT, SELECT
politikası YOK (tabloyu yalnızca security definer admin RPC'si okur).

**Admin kartı:** Büyüme > Kullanıcı → "Tanıtım Turu", Kaynak Hunisi'nin
hemen altında. `auto` ve `replay` AYRI satırlar — kendi isteğiyle izleyen
tanım gereği daha meraklıdır, tek satırda toplansalar `auto` kitlesinin
gerçek terk oranı yukarı çekilirdi. `starts`/`finishes` ADET,
parantezdeki `starters`/`finishers` BENZERSİZ CİHAZ (bir cihaz tanıtımı iki
kez açabilir); oran ADET üzerinden hesaplanıyor — 15 Eylül 2026'da cihazdan
çevrildi, çünkü port `anon_id` yazmadığından cihaz paydası fiilen WEB-ONLY
idi ve kart %85 yerine %50 gösteriyordu (ölçüm ve gerekçe:
`docs/decisions/admin-panel.md` → "Tanıtım Turu kartı"). Satırın altındaki **sahne dökümü**
(`skip_steps`, jsonb) kartın asıl sorusunu cevaplıyor: tanıtım BAŞTA mı
kaybediyor (metin/hız) yoksa SONDA mı (uzun geliyor).

**Portta `anon_id` null gidiyor** — web'in `visitTracking.ts` damgası porta
hiç girmedi (`game_starts`ta da öyle). Yani port satırları ADET'te sayılır,
BENZERSİZ CİHAZ'da sayılmaz; `AdminTutorialFunnelRow` bunu açıkça yazıyor.
⚠ Bunun bedeli 15 Eylül 2026'da ölçüldü: kartın bitirme oranı cihaz
paydasıyla hesaplandığından sahadaki 13 turun 11'ini görmüyordu. Oran ADET'e
çevrildi; kalıcı çözüm portun damgayı yazması (ROADMAP → "Port anonim cihaz
damgası").

**Olay yazımı fire-and-forget ve her olay en çok bir kez** (`telemetriRef` /
`_telemetri`): StrictMode dev'de effect iki kez koştuğundan tek açılış iki
`start` satırı yazardı — `useBoardZoom`'daki `hintDecided` ile aynı sınıf
koruma.


---

## İlk oyun akışı v2 — karşılama → Setup → tanıtım (27 Eylül 2026, TASARIM KARARI)

ROADMAP **#41**. Kod henüz YOK; bu bölüm kodlamanın sözleşmesi.

Kullanıcı isteği: *"İnsanların ilk gelişinde hızlıca ilk oyunlarını
oynamasını sağlamak lazım"*, ardından düzeltme: *"tanıtım sayfalarını daha
sade ve merak uyandıran hale getirip, setup'a gelince hızlıca oyun
başlatacak duruma getirelim, oyuna başlaya tıklayınca demo oyun gelsin
(şu anki gibi)"*. Yani karşılamaya demo KONMAZ; raylı tanıtım
(`TutorialGame`) aynen kalır, önündeki sürtünme kalkar.

**Tasarım (Claude Design tuvali, sahibine özel):**
https://claude.ai/artifact/GVCPCbsQjpw6pCjQcinAUK — 17 ekran: karşılama
(telefon + masaüstü), Setup, dört tanıtım sahnesi, bitiş penceresi, ilk
oyun, oyun sonu, altı "Arkadaşınla" ekranı. Tasarım sistemi:
https://claude.ai/artifact/Nbhsf7B6b63YHeKgYXfe7V.

⚠ **Tuval ne kadar bağlayıcı:** ekranların DÜZENİ, bölüm sırası, metinler
ve akış bağlayıcı. Parçalar YENİDEN ÇİZİLMEZ — uygulamadaki bileşen
kullanılır (`Avatar`, düğmeler, `PLAYER_COLORS`). Tuvaldeki bir detay
mevcut bileşenden farklıysa ve aşağıda "bilinçli değişiklik" diye
yazılmamışsa, uygulamadaki hâli geçerli. (Tuvalin ilk sürümü avatarları
tek harf çizmişti; kullanıcı sordu, uygulamadaki kurala çevrildi:
fotoğraf → yoksa iki harf → YZ'de 🤖.)

### Kararlar

| # | Karar | Bugün | Nerede |
|---|---|---|---|
| 1 | Karşılama sade: tek soru-başlık, bölge dış hatlı küçük tahta kesiti, "HEMEN OYNA", mağaza rozetleri. Uzun SEO içeriği sayfada KALIR, ilk ekranın altına iner | ✅ KODLANDI (27 Eyl) — `landing-page.md` → "İlk ekran sadeleşti" | `src/landing/` |
| 2 | Setup herkes için TEK standart ekran: **Kime karşı** (Yapay Zeka · Arkadaşınla) → **Oyuncu sayısı** → **Zorluk**; süre satırı YOK; **OYUNU BAŞLAT** zorluğun hemen altında, AKIŞTA (⚠ "altta sabit" denendi ve GERİ ALINDI — iOS yüzen çubuğu örtüyor, aşağı bkz.) | ✅ WEB (27 Eyl) · ✅ PORT (1 Eki, 1.1.2 — Parça 219; misafir paragrafı aynı gün #737'de) | `Setup.tsx` ↔ `setup_screen.dart` |
| 3 | Setup'ta "1 dk'lık tanıtımla başlar" satırı YOK | — | — |
| 4 | Girişsiz OYUNU BAŞLAT'taki giriş uyarısı penceresi **KALKAR** (27 Eylül, kullanıcı: *"Kaldıralım"*). Bilgi zaten üç yerde: zorluk açıklamasının "(Puan takibi üyelik gerektirir)" eki, `MembershipPerksBox`, ilk oyun sonundaki kayıt önerisi | ✅ WEB (27 Eyl) · ✅ PORT (1 Eki, kontrol grubu iptal — aşağı bkz.) | `handleStart` (`Setup.tsx`) ↔ `_handleStart` (`setup_screen.dart`) |
| 5 | Tanıtımın açılış penceresi ("Kelimeki Tanıtım Turu / Devam") KALKAR, 1. sahne doğrudan açılır | ✅ WEB + PORT (1 Eki, 1.1.2 — aynı PR, Parça 223) | `TutorialGame` ↔ `ui/tutorial/*` |
| 6 | Ayrı bir "Hazırsın" ekranı YOK; mevcut bitiş penceresi yeni tasarıma geçer (onay mührü, tanıtım skoru, sıradaki oyun, turuncu düğme) | ✅ WEB + PORT (1 Eki, 1.1.2 — Parça 223): "TANITIM TAMAM · 4/4", SEN/RAKİP kutuları, "SIRADAKİ: YAPAY ZEKA · {zorluk} · {n} KİŞİ" (yalnız `auto`), turuncu düğme; metinler `tutorialScript.ts`te, `tutorial_parity_test` kilitler | aynı |
| 7 | İlk oyunun zorluğu **Kolay** (27 Eylül, kullanıcı). Kapsam: hiç oynamamış kullanıcıda varsayılan Kolay (`hasPlayed` sinyali, `shouldShowTutorial`in kullandığı); sonrası bugünkü gibi Normal. Seçimi hatırlamak AYRI bir karar, verilmedi | ✅ WEB (27 Eyl, `defaultAiLevel`) · ✅ PORT (1 Eki, `defaultAiLevel` + `_ilkOyunMu`) | `Setup.tsx:340` ↔ `setup_screen.dart` |
| 8 | Rakibin adı **Yapay Zeka** (27 Eylül, kullanıcı: *"yapay zeka kalsın"*); oyun içi skor kutusundaki "YZ 2" kısaltması DEĞİŞMEZ | Aynı | — |
| 9 | Arkadaşınla, girişsiz: alttan açılan giriş uyarısı (ÜYE OL · GİRİŞ YAP · YAPAY ZEKAYLA DEVAM ET) | ✅ WEB (27 Eyl, `GuestLiveSheet`) · ✅ PORT (1 Eki, 1.1.2 — `ui/live/guest_live_sheet.dart`, Parça 220) | `LiveGamesTab` |
| 10 | Arkadaşınla, girişli: gelen davetler + süren oyunlar formun ÜSTÜNDE; yeni oyun "YENİ OYUN KUR" ile | ✅ WEB KODLANDI (27 Eyl) — mevcut alt sekmeler kaldı, "Yeni Oyun Başlat" (29 Eyl'e kadar "Yeni Oyun Kur") listenin ÜSTÜNDE, akışta · ✅ PORT (1 Eki, 1.1.2 — Parça 220) | `LiveGamesTab` + `LiveGameCreateForm` |
| 11 | Arkadaş seçici: arama kutusunun ALTINDA, listenin üstünde **+ ARKADAŞINI DAVET ET** (davet linki); listenin altındaki "Listede yok mu?" bağlantısı kalkar | ✅ WEB KODLANDI (27 Eyl) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `LiveGameCreateForm` |
| 12 | Seçilen rakipler **koltuk kartı** olarak, oyuncu renginin zemininde (bilinçli değişiklik; avatar aynı kalır). 4 kişide boş 4. koltuk ekranda "Yapay Zeka" olarak görünür → "4. koltuk Yapay Zeka ile doldurulacak, tamam mı?" onay penceresi **KALKAR** | ✅ WEB KODLANDI (27 Eyl) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `LiveGameCreateForm` |
| 13 | "Devam eden oyun" kartı Yapay Zeka tarafında da formun ÜSTÜNDE (arkadaş tarafıyla aynı) | ✅ WEB (27 Eyl) · ✅ PORT (1 Eki, 1.1.2 — Parça 219: "YENİ OYUN BAŞLAT" listenin üstünde, OYUNU BAŞLAT akışta) | `Setup.tsx` ↔ `devam_eden_govde.dart` |
| 14 | Uygulamanın açılış tanıtımı (`IntroScreen`) da sadeleşir — AYRI iş, tanıtım PR'ından SONRA. **Biçim (1 Eki, kullanıcı: *"Web'in yeni ilk ekranı gibi tek ekran"*):** beş slayt KALKAR; logo · "TÜRKÇE KELİME OYUNU" · soru-başlık · kural cümlesi · 7×5 bölge kesiti · HEMEN OYNA · "Ücretsiz · Reklam yok · Üyelik gerekmez" · NASIL OYNANIR? (kural penceresini açar — web'de sayfa altına kaydırıyor, burada alt bölüm yok). Mağaza rozeti YOK | ✅ PORT (1 Eki, 1.1.2 — Parça 224); metinler `Landing.tsx`e, kesit verisi `ilkEkranKesiti.ts`e `intro_screen_test` ile kilitli | `ui/intro/intro_screen.dart` + `bolge_kesiti.dart` ↔ `Landing.tsx` + `BolgeKesiti.tsx` |
| 15 | Koltuk kartında sağda, ✕'e değmeden oyuncu numarası FİLİGRANI (`{i+2}`, tahtadaki 1-4 filigranıyla aynı üslup: mono kalın, oyuncu rengi, opaklık 0.2) | ✅ WEB (#663) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `LiveGameCreateForm` |
| 16 | "Davet Gönder" / "Vazgeç" koltukların HEMEN altında, akışta (ekrana sabit şerit iPad'de yarı örtülüyordu) | ✅ WEB (#663) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `LiveGameCreateForm` |
| 17 | **"Arkadaşını davet et" pencere AÇMAZ, doğrudan paylaşır:** link açılışta önceden alınır (`navigator.share` taze dokunuş ister), destek yoksa WhatsApp + kopyala yedeği | ✅ WEB (#664) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `useInviteShare` + `InviteShareFallback` ↔ port `share_plus` |
| 18 | **Boş koltuğa (+) dokunmak** arkadaş listesine kaydırır; odak VERİLMEZ (klavye açılmasın); YZ koltuğu dokunulmaz | ✅ WEB (#665) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `LiveGameCreateForm` |
| 19 | **Kayan listelerde HER ZAMAN görünen kaydırma çubuğu** (iOS kendi çubuğunu yalnız kaydırırken çiziyor); içerik taşmıyorsa yok | ✅ WEB (#665) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `ScrollArea` ↔ port `Scrollbar(thumbVisibility: true)` |
| 20 | **Formda "Tüm oyuncular →" / "← Arkadaşlar"** (başlığın sağında, dönüşümlü). Tüm oyuncularda arkadaş kutucukla seçilir, ötekine EKLE · İSTEK GİTTİ · KABUL ET (oyuna yalnız arkadaş çağrılır); KABUL ET sonrası hemen seçilebilir; arama bu görünümde sunucuda. Açılış HER ZAMAN arkadaşlar | ✅ WEB (#665) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `LiveGameCreateForm` + `usePlayerDirectory` |
| 21 | **"Sık oynadıkların / Hızlı seç" şeridi** — arama kutusunun üstünde en fazla 5 avatar, kaydırmasız; dokunmak satırla aynı (seçer/bırakır), halka koltuk renginde. Sık oynanan <5 ise boşluklar form başına sabit RASTGELE arkadaşlarla dolar, başlık "Hızlı seç". Arkadaş <2, aramada ve "Tüm oyuncular"da YOK | ✅ WEB (#666) · ✅ PORT (1 Eki, 1.1.2 — Parça 221) | `LiveGameCreateForm` ← RPC `my_frequent_opponents` |
| 22 | **Arkadaşlar penceresi TEK EKRAN** (sekme yok): davet düğmesi → bekleyen istekler (gelen kart + GÖNDERDİĞİN satır/Geri al) → "Arkadaşların · N" başlığı [sağda "Tüm oyuncular →", o görünümde SAYI YOK] → arama → liste. Satır: rütbe, "3 haftadır", OYNA, ⋯ (skor kartı · 2 kişilik · 4 kişilik oyun kur · sessize alma/şikayet ayarları YALNIZ önceden varsa · arkadaşlıktan çıkar). Yalnız "çıkar" onay sorar | ✅ WEB (#665) — ayrıntı `friends.md` → "Tek ekran" · ✅ PORT (1 Eki, 1.1.2 — Parça 222) | `FriendsModal` ↔ port `friends_sheet.dart` ← RPC `list_outgoing_friend_requests` |
| 23 | **OYNA** (arkadaş satırı / ⋯ 2-4 kişilik): pencere kapanır, Canlı sekmesinde form O ARKADAŞ SEÇİLİ açılır; yerel oyun sürüyorsa önce Setup'a dönülür (oyun kayıtlı) | ✅ WEB (#665) · ✅ PORT (1 Eki, 1.1.2 — Parça 222) | `utils/liveGameRequest.ts` (App ↔ LiveGamesTab) ↔ port: navigator/provider |
| 24 | Arkadaşlıktan çıkarılan iki yönde de EKLE'ye döner; engelleme/link yenileme YOK (27 Eylül, kullanıcı: *"O an sinirlenip sonra affedebilir"*). Kalıcı davet linki çıkarılanı onaysız geri ekleyebilir — bilerek | Karar | — |

⚠ **PORT İÇİN İKİ YENİ RPC CANLIDA HAZIR** (27 Eylül 2026, web kullanıyor):
`list_outgoing_friend_requests()` (#22) ve `my_frequent_opponents(p_limit)`
(#21) — ikisi de `authenticated`, `anon` YOK. Port istemcisi bunları
çağırmadan #21/#22 yarım kalır. Port yarısı açılınca 15-24'ün HEPSİ Setup
+ Arkadaşlar port PR'ının kapsamında; `mobile/TESTING.md`'ye cihaz maddesi
olarak girer (web maddeleri `TESTING.md`'de, aynı sırayla).

⚠ **Sunucu kuralları DEĞİŞMEZ** (`create_online_game`): 2 kişide tam 1
arkadaş, YZ yok; 4 kişide 2-3 arkadaş, YZ yalnızca 4. koltukta. Davet 7
günde düşer, ret oyunu kurmaz, hamle başına 48 saat. Tuval bunları aynen
çiziyor; form sunucudan GEVŞEK olamaz.

### Uygulama sırası — dört PR

1. **Karşılama** (yalnız web; `src/landing/` derleme zamanında statik
   HTML, mobil karşılığı yok) → hemen `main`. Kesit tahtanın kelimeleri
   `npm run verify-demo-board`e girer.
2. **Setup** (#2, #3, #4, #7, #9-13) → YALNIZ WEB. Port yarısı web
   verisi görülene kadar AÇILMAZ (27 Eylül, kullanıcı: *"Şimdilik sadece
   web'de yapıp emin olduktan sonra mı porta geçsek"*). Gerekçe: web
   bedava ve geri alınabilir; değişmeyen uygulama da kendiliğinden
   KONTROL GRUBU olur (Huni v2 platform kırılımlı). Ara dönemde misafir
   uyarısı webde yok, uygulamada var — bilerek.
3. **Tanıtım** (#5, #6) → web + port **AYNI PR**, yani trene; Setup'ın
   web verisinden SONRA, Setup'ın port yarısıyla aynı trende (en erken
   19 Ekim). Bölünemez:
   `tutorial_parity_test.dart` web kaynağını okur, yalnız web değişirse
   web CI'ın `parite` işi düşer. `npm run verify-tutorial-script` koşar.
4. **`IntroScreen`** (#14) → port, tren.

Bu bölümün "Dört değişmez"i (motora dokunmaz · oyun değildir ·
doğrulayıcı · port ikizi) aynen geçerli.

### Kontrol grubu İPTAL — dört sadeleştirme porta geldi (1 Ekim 2026)

1.1.2 cihaz turunda kullanıcı girişsiz OYUNU BAŞLAT'ta uyarıyı hâlâ gördü:
*"Ne için test ediyoruz? Biz insanların bir an evvel oyun başlatmasını
istiyoruz, test edecek bir şey yok. Hemen kaldıralım, hatta web'de diğer
kaldırdığımız başka yerler de vardı, onları da yapalım."* → "Uygulama
kontrol grubu kalsın" planı (yukarı, "Uygulama sırası" 2. madde) iptal.
1.1.2'ye binen dört parça (web'de 27 Eylül'den beri var):

- **Karar 4 — misafir giriş uyarısı YOK:** `_handleStart` doğrudan
  `_startNewGame`; `_showGuestWarning` + `_GuestChoice` silindi.
- **Karar 7 — Kolay varsayılanı GENİŞLEDİ: misafire HER ZAMAN, girişliye
  ilk oyunda** (aynı gün, kullanıcı: *"Misafir her zaman kolay olsun bence.
  İlk oyun şart değil."*) — web `defaultAiLevel(ilkOyun, misafir)` ve port
  `defaultAiLevel(ilkOyun, misafir:)` birlikte değişti; web duman testleri
  Normal'i artık AÇIKÇA seçiyor (misafir koşuyorlar). İlk sürüm:
  `defaultAiLevel` (`util/ai_level.dart`),
  "ilk oyun" tanıtım kapısıyla AYNI tanım (`_ilkOyunMu`, senkron; depo
  açılmadıysa `false`). Seçim `_chosenLevel`, varsayılan TÜRETİLİYOR (web
  `chosenLevel ?? …`). ⚠ **Tuzak, testle kilitli:** tanıtım AÇILIRKEN
  "gördü" bayrağını yazıyor; seviye oyun kurulurken okunsaydı ilk oyun
  Normal'e düşerdi → `_startNewGame` seviyeyi OYUNU BAŞLAT anında sabitliyor
  (web `onStart(list, isFirstGame, level)` ile aynı).
- **Karar 2'nin bir parçası — misafirin logo altı tanıtım paragrafı YOK;**
  "Nasıl oynanır? · Tanıtım" satırı duruyor (logo → link 16px, ölçülü).
  Tek standart ekranın geri kalanı (etiketler, "Oyuncular" listesi) AYRI iş.
- **Karar 12'nin bir parçası — 4. koltuk YZ onay penceresi YOK:** 4 kişilik
  + 2 arkadaş gönderimi 4. koltuğu doğrudan Yapay Zeka yapar; "Hayır"dan
  sonra açılan kalıcı YZ satırı da gitti. Web'de bilgiyi koltuk kartları
  taşıyor; portta kart henüz yok, bilgi formun altındaki mevcut notta
  ("3. oyuncuyu seçmeden … 4. oyuncu Yapay Zeka olur") ve gönderim sonrası
  onay ekranında duruyor.

Kalan port kapsamı (karar 2'nin geri kalanı, 9-11, 13, 15-24, Arkadaşlar
penceresi) ROADMAP #41'de AÇIK.

### Setup'ın ilk web parçası — kararlar 4 + 7 (27 Eylül 2026)

Setup üç web PR'ına bölündü, küçük ve ölçülebilir olan ÖNCE: (A) misafir
uyarısı + ilk oyun Kolay, (B) tek standart ekran, (C) Arkadaşınla ekranları.

- **Karar 4:** `handleStart` artık doğrudan `doStart`; pencere, state'i ve
  `useModalA11y` çağrısı silindi. `loading` beklemesi de gitti — eskiden
  auth çözülmeden basılan OYUNU BAŞLAT zaten doğrudan başlatıyordu.
- **Karar 7:** `defaultAiLevel(ilkOyun)` (`utils/aiLevel.ts`); "ilk oyun"
  tanıtım kapısının kararı (`isFirstGame` = `shouldShowTutorial(...)`),
  ikinci bir tanım YOK. Varsayılan TÜRETİLİYOR (`chosenLevel ?? …`): bulut
  kayıtları/profil geç yüklenince kendiliğinden düzelir, kullanıcı bir
  seviyeye dokunduğu an onunki geçerli.
- **Testler:** yeni duman testi (misafir → Kolay işaretli, OYUNU BAŞLAT →
  oyun, "Giriş uyarısı" 0 adet). "Varsayılan Normal"i ölçen iki test artık
  kendini `oynamisKullanici` ile işaretliyor. `.tap-expand` regresyon testi
  bu pencereyi ölçüyordu; misafirin açabildiği başka bir örnek kalmadığından
  aynı sınıf dizesiyle sayfaya eklenen bir kartı ölçüyor (değişmez CSS'te).

### Setup'ın ikinci web parçası — tek standart ekran, kararlar 2 + 3 + 13 (27 Eylül 2026)

- Etiketler: "Oyun Tipi" → **Kime karşı**, "Yapay Zeka ile" → **Yapay
  Zeka**, "N Oyunculu" → **N Kişi**.
- Misafirin logo altı tanıtım paragrafı kalktı ("Nasıl oynanır?" duruyor).
- "Oyuncular" koltuk listesi kalktı, yerine oyuncu sayısının altında tek
  satır ("Sen ve 1 yapay zeka…"). Koltuktaki rütbe mührü de gitti, dolayısıyla
  Setup `useRankScores` isteğini artık HİÇ atmıyor.
- ~~**OYUNU BAŞLAT altta sabit**~~ — **GERİ ALINDI (aynı gün, #664):**
  kullanıcı iPhone Safari'den ekran görüntüsüyle bildirdi, Arkadaşınla'da
  düğme görünmüyordu. Sebep: iOS Safari'nin YÜZEN alt çubuğunda sayfa
  çubuğun arkasına kadar uzanıyor (`body { position: fixed; inset: 0 }`),
  `sticky bottom-0` şerit de oraya — çubuğun arkasına — yapışıyor;
  `env(safe-area-inset-bottom)` bu modda 0 ve çubuğun yüksekliği sayfadan
  güvenilir ölçülemiyor. Liste kısa olduğunda şerit akıştaki yerinde durup
  görünüyordu, uzayınca kayboluyordu; misafir formunda üyelik kutusu formu
  uzattığı için OYUNU BAŞLAT da aynı riskteydi. **Şimdi:** OYUNU BAŞLAT
  zorluğun hemen altında (üyelik kutusu ondan SONRA), "Yeni Oyun Başlat"
  (29 Eylül 2026'ya kadar "Yeni Oyun Kur"; kullanıcı: *"yeni oyun kur yerine
  başlat yap"* — port yarısı da bu metinle gelmeli) listelerin ÜSTÜNDE, turuncu (`actionButton.ts`). `position: fixed;
  bottom: 0` da denendi sayılır: yeni oyun formunun eski "Davet Gönder"
  şeridi zaten böyleydi ve kullanıcının iPad ekran görüntüsünde çubuğun
  arkasına YARI girmişti — o da koltuk kartlarının altına, akışa alındı.
  ⚠ Ders: bu tarayıcılarda alta yapışan (sticky ya da fixed) bir öğe,
  çubuğun arkasını cihazda ÖLÇMEDEN tasarlanmaz.
- `App.tsx`teki `overflow-x-hidden` → `overflow-x-clip` değişikliği yalnızca
  yapışkan şerit içindi; şeritle birlikte GERİ ALINDI (#664).
- Test: duman testindeki "Oyun Tipi" beklentisi "Kime karşı" oldu; 94/94.

### Setup'ın üçüncü web parçası — Arkadaşınla, kararlar 9-12 (27 Eylül 2026)

- **Karar 9:** girişsiz "Arkadaşınla" → alttan `GuestLiveSheet` (Üye Ol ·
  Giriş Yap · Yapay Zekayla devam et). Kapatmak = Yapay Zeka'ya dön
  (`onSwitchToAi` → Setup'ın `onMainViewChange("local")`); misafir boş bir
  sekmede bırakılmıyor. Sekmedeki eski tek satır + GİRİŞ YAP yedek olarak
  duruyor (pencere Üye Ol/Giriş Yap ile kapanınca görünen şey o).
- **Karar 10:** tasarımdaki "gelen davet kartı + süren oyunlar" düzeni
  bugünkü alt sekmelerle (Devam Eden · Davetler · Son Oynananlar) ZATEN
  karşılanıyor ve Davetler, bekleyen davet varsa kendiliğinden açılıyor —
  yeniden yazılmadı. Değişen tek şey "+ Yeni Canlı Oyun Aç"ın turuncu "Yeni
  Oyun Kur" olması (listenin üstünde; Yapay Zeka tarafıyla aynı
  `actionButton.ts`).
- **Karar 11:** "Arkadaşını davet et" arama kutusunun HEMEN altında; açtığı
  pencere eskisi (Arkadaşlar → "Ara & Ekle", davet linki üstte).
- **Karar 12:** seçilenler oyuncu renginde koltuk kartları
  (`PLAYER_COLORS[i + 1]`, avatar uygulamanın `Avatar`ı); 4 kişide 2 seçim =
  kartlarda "🤖 Yapay Zeka", onay penceresi ve kalıcı YZ satırı SİLİNDİ.
  Onay ekranı "Davetin gönderildi" + 7 gün/ret notu + "Oyunlarıma git".
- ⚠ Girişli dal otomatik test EDİLEMİYOR (gerçek oturum + arkadaş listesi);
  `TESTING.md` §1'e dört madde yazıldı. Girişsiz pencere duman testinde.

### Canlı oyun formu: 1. koltuk SEN, 4 kişide 2×2 (2 Ekim 2026)

Kullanıcı isteği: *"2 kişilikte aşağıdan arkadaş seç kutusunun üstüne 1
numaralı koltuk (kişinin kendisi default gelsin), 4 kişilikte de 1. sırada
1 ve 2, alt sırada 3 ve 4."* Önce görsel taslak istendi; dört turda
netleşen kurallar:

- **1. koltuk her zaman sensin** — camgöbeği (1. oyuncu rengi), avatarın ve
  adın, ✕ YOK. "SEN" etiketi YOK (kullanıcı: *"Sen yazmana gerek yok"*).
  Başlık "Rakibin/Rakiplerin" → **"Oyuncular"** (4 kişide `· n/4`, sen dahil).
- **Numaralar her durumda HİZALI** (sen · dolu · boş · Yapay Zeka): numara
  ve ✕ kartın içinde AKIŞTA, sabit genişlikte yuvalar; ✕'i olmayan kartta
  yuva boş durur. Eski filigran mutlak konumluydu ve ✕'li/✕'siz kartta yer
  değiştiriyordu.
- **İsim numaranın üstüne BİNMEZ**, yuvadan önce "…" ile kesilir. Numara ✕'e
  yaklaştırıldı (negatif sağ boşluk) — isme yer kalsın (kullanıcı).
- **4 kişide boş koltuk "Boş"** yazar ("Boş koltuk" 2×2 kartta kesiliyordu);
  ekran okuyucu "Boş koltuk N" duyar. "Boş 4. koltuk yapay zeka olur" notu
  AYNEN kaldı — port'un `live_games_test` parite testi bu metinleri web
  kaynağında arıyor; değişseydi web tek başına gidemezdi.
- Web hemen yayında; port ikizi 12 Ekim treninde (`live_game_create_form.dart`).

### Taban ölçüm (27 Eylül 2026, kodlamadan ÖNCE)

- **Huni v2, web** (`funnel_events`, `mevcut` hariç; yalnızca 25-27 Eylül,
  tablo yeni): 15 `land` → 1 `game_start` → 1 `game_finish` → 0 `signup`.
  Örneklem ÇOK küçük; karşılaştırma için en az iki hafta birikmeli.
- **Tanıtım** (`tutorial_events`, son 30 gün): web 38 kişi başladı → 17
  bitirdi (%45) → 4 atladı; iOS 39 başlama → 27 bitiş (%69) → 7 atlama
  (port `anon_id` yazmıyor, ROADMAP #30 — kişi değil olay sayısı). Web'in
  düşük bitirme oranı açılış penceresinin (#5) kaldırılmasıyla
  karşılaştırılacak ilk sayı.

## İlk Oyun: Tanıtım Ekranı — tam bölüm (CLAUDE.md'den taşındı)

⚠ **Bu bölüm 15 Eylül 2026'da kök `CLAUDE.md`'den BİREBİR taşındı**
(kök CLAUDE.md'nin "İlk Oyun: Tanıtım Ekranı" bölümünün tamamı). Tek satırı değiştirilmedi; `CLAUDE.md`'de yerine kural
çekirdeği + buraya işaret kaldı. Gerekçe: `auto` sınıfı uyarı bandına
girmişti (80/120 KB) ve kuralı "tarihli anlatıyı `docs/decisions/*`'e
taşı, orada yalnızca HER YERDE geçerli kural kalsın" diyor.

## İlk Oyun: Tanıtım Ekranı (7 Eylül 2026)

İlk oyunda artık Hızlı Başlangıç PENCERESİ açılmıyor; onun yerine raylı,
60 saniyelik bir mini oyun geliyor (`TutorialGame` + `utils/tutorialScript.ts`).
Dört sahne: ev karesi → bölgenin büyümesi → merkezde ×2 → merkez karesinde
×3 + sınıra değme vergisi (dördüncüsü iki dersi tek hamlede verir); her
hamleden sonra rakip de oynuyor. Tanıtım AÇILIRKEN çıkan karşılama penceresi
(*"Kelimeki Tanıtım Turu"* + Devam, 7 Eylül 2026) **1 Ekim 2026'da KALKTI**
(ROADMAP #41 karar 5) — 1. sahne doğrudan açılır; kapanış penceresi yeni
düzende (karar 6: onay mührü, tanıtım skoru, SIRADAKİ satırı, turuncu düğme). Pencere SİLİNMEDİ —
kendiliğinden açılmıyor, "Yardım" linkinden ve `/nasil-oynanir/`ten erişilir.

Her yerde geçerli dört kural:

1. **Tanıtım motora dokunmaz.** Yeni reducer action'ı ya da yeni
   `GameState` alanı YOK; senaryo mevcut `PLACE_TILE`/`PLAY` ile sürülür.
   Motorun dört kopyası olduğu için bu bilinçli bir sınır (bkz. etki
   analizi tablosu).
2. **Tanıtım bir "oyun" DEĞİLDİR.** Kendi `useReducer`'ı var; kayıt,
   bulut kaydı, `logGameStart`, `games` satırı, k-lig, istatistik ve
   terk-edilme cezası ÇALIŞMAZ. Gerçek oyun tanıtım kapanınca başlar.
3. **Senaryoyu değiştiren `npm run verify-tutorial-script` koşar.**
   Ekranda puan yazıyor; koordinat/kelime/puan elle doğrulanmaz.
4. **Kapı tek bayrağa bakmaz.** *"Sadece yeni gelenlere bir kere; mevcut
   oynamış kişilere gösterilmeyecek"* (kullanıcı isteği) — karar saf bir
   fonksiyonda (`shouldShowTutorial`, `utils/onboarding.ts`) ve dört
   sinyali birden okur: iki cihaz bayrağı · devam eden oyun · **hesap
   yaşı** (cihaz değiştireni ve yalnızca Canlı oynayanı yakalayan satır).
   Varsayılan GÖSTERME tarafında; "bir kere" = işaret tanıtım AÇILIRKEN
   konur; yardım sayfasını okumak tanıtımı TÜKETMEZ.

**Port ikizi (Faz 4, 7 Eylül 2026 — Parça 194):** `mobile/app/lib/src/ui/
tutorial/` (`tutorial_script.dart` + `tutorial_game.dart`), kapı
`util/onboarding.dart` + `FlagsStore.seenTutorial`, açan yer
`setup_screen.dart`. Web TEK doğruluk kaynağı: `tutorial_parity_test.dart`
`src/utils/tutorialScript.ts` + `TutorialGame.tsx` + `utils/onboarding.ts`i
OKUYUP metin/sayı/koordinat/süre/tarih karşılaştırır (bulamazsa düşer);
`tutorial_script_test.dart` senaryoyu Dart motorunda oynatır. Yani
senaryoyu/metni değiştiren `npm run verify-tutorial-script` + mobil
testleri (web CI'ın `parite` işi) ikisini birden geçirmek zorunda; port
dosyaları AYNI PR'da güncellenir. `TUTORIAL_LAUNCH_AT` iki platformda AYNI
(anlamı "web yayınından önce hesap açan = mevcut oyuncu").

**Tanıtım artık tek başına değil — üç yüzey, tek kural kümesi (8 Eylül
2026, Faz 2·3·5 kapandı):**

- **Bağlamsal ipuçları (Faz 2).** ⚠ **30 Eylül 2026'dan beri tek ipucu:
  `anlam`** — tahtaya ilk kelime oturunca *"Kelimenin üzerine tıklarsan
  anlamı gelir."* (üç mekanik ipucu kaldırıldı, bkz. "Faz 2" bölümünün
  başı). Aşağısı 8 Eylül tarihçesi: atlayanın da öğrenmesi için, GERÇEK oyunda
  mekanik yaşandığı anda çıkan tek cümlelik balon: `vergi` · `carpan` ·
  `bolge`. Karar saf fonksiyonda (`pickOnboardingHint`, `utils/onboarding.ts`
  ↔ `util/onboarding.dart`), sayaç cihaz-yerel ve ipucu BAŞINA tavan **1**
  (12 Eylül 2026'da 2'den indi — üç ipucu × 2 = 6 balon ilk oyunda fazlaydı;
  kullanıcı kararı), çizim
  `Board`un mevcut `coach` prop'u. **Sıra sabittir** (`vergi › carpan ›
  bolge`) — ekranda aynı anda TEK balon; öncelik `Sınır İhlali penceresi ›
  ipucu › zoom balonu` (zoom balonu oyun boyunca durduğundan yazılı plan
  ters çevrildi, gerekçe karar kaydında). Kapsam bugün yalnızca YEREL oyun.
- **Tekrar oynama (Faz 3).** "Nasıl oynanır?" penceresinin başındaki
  `TUTORIAL_REPLAY_CTA` butonu — **yalnızca Setup'tan açılan pencerede**
  (`onReplayTutorial` opsiyonel prop; tam ekran tanıtım süren bir oyunun
  üstüne binmemeli). Tekrar modunda kapanışta oyun BAŞLAMAZ ve buton
  `TUTORIAL_REPLAY_FINISH_BUTTON` der.
- **Ölçüm (Faz 5).** `tutorial_events` (`start`/`finish`/`skip` + sahne +
  `auto`/`replay`) → admin panelinde "Tanıtım Turu" kartı. `user_id` YOK
  (`game_starts` ile aynı gizlilik kararı).
- **Oyun sonu kutlaması (12 Eylül 2026).** `GameOver`/`GameOverModal`'da tek
  seferlik banner; karar saf fonksiyonda (`pickFirstWinCelebration`,
  `utils/onboarding.ts` ↔ `util/onboarding.dart`). **İki dal AYNI şeyi
  ölçmüyor ve bu bilinçli:** GİRİŞLİ → ilk GALİBİYET, kaynağı HESAP
  (`player_stats_overall.wins`, kayıt düştükten SONRA okunur; `null`/offline
  → sessiz). MİSAFİR → ilk PUAN (`leaguePoints > 0`), kaynağı CİHAZ bayrağı
  + "hemen giriş yap" çağrısı. Kapsam yerel **ve** Canlı (Canlı'da misafir
  dalı hiç doğmaz — oyun hesap gerektiriyor). Metin TEK kaynak
  (`FIRST_WIN_TEXTS`); butona dönüşen parça `FIRST_WIN_GUEST_CTA` ile
  cümlenin İÇİNDEN bölünüyor, ikinci kez yazılmıyor.

Ayrıntı, ölçümler ve tuzaklar: `docs/decisions/onboarding.md`.
