# App Store Connect — ekran görüntüsü hattı, sürüm↔derleme eşleşmesi, ürün sayfası dili

> `marketing/app-store/console-formlari.md`'den 18 Aralık 2026'da BİREBİR taşındı (boyut bütçesi; kesme noktası içeriğin türü: orası "Console'a ne yazılacak" cevap kağıdı, burası operasyon kütüğü). Bölüm numaraları (`§13`, `§15`, `§17`) DEĞİŞMEDİ — koddaki ve öteki dokümanlardaki `console-formlari.md §13` atıfları orada işaretçiye, oradan buraya çıkar.

## 13. Ekran görüntüleri — ✅ **YÜKLENDİ** (kaynak: iOS SİMÜLATÖRÜ, CI)

⚠ Başlık 12 Eylül 2026'da düzeltildi: *"simülatöre GEREK YOK (8 Eylül
2026, ölçüldü)"* diyordu — o iddia **aynı gün çürütülmüştü** ve düzeltme
bu bölümün içindeydi. Bölme sırasında düzeltme arşive gidince başlık
yalnız kaldı; yani bölmenin kendisi bir an için yanlış bilgi üretti.
Ders: bir bölümü bölerken **başlığının hangi cümleyle düzeltildiğine**
bak — düzeltme taşınıyorsa başlık da düzeltilmeli. Numara değişmedi.

**Gereksinim (Apple, 2026):** iPhone için **tek bir set** (6.5" ya da 6.9")
ve iPad için **13"** yeterli. Verilmeyen boyutlar için Apple mevcut setten
ölçekliyor.

| Cihaz sınıfı | Piksel | dpr | Mantıksal |
|---|---|---|---|
| iPhone 6.9" | **1320×2868** | 3.0 | 440×956 |
| iPad 13" | **2064×2752** | 2.0 | 1032×1376 |

⚠ **Kaynak GERÇEK iOS SİMÜLATÖRÜ** — `ios-screenshots.yml` +
`integration_test/`. 8 Eylül'de önce "widget testiyle çizeriz" denmişti;
aynı gün çürütüldü. O yanılgı, ilk piksel ölçümü ve o günün dürüst
sınırları arşivde:
`docs/decisions/app-store-gecmis.md` → "§13 — kare boru hattının kuruluşu".


### Çekim listesi: Android'in AYNISI (kullanıcı kararı, 8 Eylül 2026)

**Liste `marketing/play-store/metin.md` → "Çekim listesi — tek tek"de.**
Buraya KOPYALANMIYOR; tek kaynak orası. Altı zorunlu + bir isteğe bağlı:

1. Oyun ekranı, oyunun ortası — **2 kişilik** *(en önemli kare)*
2. ~~Geçerli bir hamle kurulmuşken~~ → **4 KİŞİLİK oyun** + kurulmuş hamle
   (11 Eylül 2026'da değişti, aşağı bkz.)
3. Kurulum ekranı, "Arkadaşınla" sekmesi
4. Skor kartı
5. Kelime anlamı (TDK penceresi)
6. Nasıl Oynanır
7. *(isteğe bağlı)* k-lig sıralaması

**Gizlilik kuralları da aynen geçerli** (o dosyada yazılı): test hesabıyla
çek (`T1`/`T2`), e-posta geçen ekran yok, gerçek yazışma yok, gerçek
arkadaş adı/avatarı yok.

⚠ **Dördüncü kural, aynı ailenin üyesi: BAŞKA BİR ÜRÜNÜN ADI da geçemez.**
4. karenin sahte verisinde "en uzun kelime" bir dönem **`KELİMELİK`**
yazıyordu — Kelimelik rakip bir Türkçe kelime oyununun adı, yani vitrin
karesi rakibin markasını *"en uzun kelimem"* diye gösteriyordu (kullanıcı
yakaladı, 11 Eylül 2026; kareler Console'a henüz yüklenmemişti, `ÇALIŞKAN`
ile değiştirildi). Sahte veri uydururken elenecekler listesi artık üç
başlıklı: **gerçek kişi/e-posta · gerçek arkadaş adı · başka bir marka.**
⚠ Sözcük havuzunu "kelime oyunu" çağrışımından seçmek tam da bu tuzağa
götürüyor — nötr bir sıfat/isim seç.

⚠ **Aynı tarama karelerdeki oyuncu adını da eledi.** Ad `Ironman`'di ve İKİ
kuralı birden çiğniyordu: *"Iron Man"* başkasının tescilli markası **ve**
`Ironman` bu projede gerçek bir hesabın takma adı (`ROADMAP.md`: *"hiçbir
koşulda silinmez"*). Kullanıcı kararı: **`Ege`** (11 Eylül 2026). Ad
karelerde üç yerde görünüyordu — başlıktaki avatar, 04'ün skor kartı,
07'nin vurgulu k-lig satırı. ⚠ `test/` altındaki birim testleri hâlâ
`Ironman` kullanıyor ve BİLEREK dokunulmadı: onlar mağazaya gitmiyor.

### ⚠ İKİ FARK — Android setini olduğu gibi kullanmak MÜMKÜN DEĞİL

**1. Dosyalar yeniden çekilecek.** Play'e giden 7 kare `1080×2072` ve
**Android arayüzü**. App Store `1320×2868` (iPhone 6.9") istiyor ve
görüntünün iOS uygulaması olması gerekiyor. "Aynı set" = aynı EKRANLAR,
aynı dosyalar değil.

**2. Kırpma kuralı TERS DÖNÜYOR.** Play'de kırpma **zorunluydu** (ham
`1080×2400` = 1:2.22, Play'in 2:1 tavanını aşıyordu). App Store ise **tam
piksel ölçüsü** istiyor — simülatörün ham karesi zaten doğru ölçüde, ve
**kırpmak onu GEÇERSİZ yapar.** Play refleksiyle durum çubuğunu kırpma.

**3. iPad seti Android'de YOKTU.** App Store, uygulama iPad'i desteklediği
için **13" (2064×2752)** seti de istiyor. Aynı ekranların iPad simülatöründe
ikinci kez çekilmesi gerekiyor — Play turunda karşılığı olmayan yeni bir iş.

⚠ **Boru hattının gün gün kütüğü arşivde** (9-11 Eylül 2026): kuruluş,
ilk koşu, kompozisyon bulguları, 2. karenin konu değiştirmesi, kalan dört
karenin eklenmesi, DEBUG bandı yüzünden o güne kadarki bütün setlerin
çöpe gitmesi ve bayat `9c91adb` seti —
`docs/decisions/app-store-gecmis.md` → "§13 — kare boru hattının kuruluşu".
Aşağıdaki blok o turun ÇIKTISI: mağazaya giden kompozisyon kararı.


### ✅ KOMPOZİSYON KARARI — başlıklı set + 7. kare (11 Eylül 2026)

Kullanıcı kararı: **kareler BAŞLIKLI çıkacak** ve **7. kare (k-lig
sıralaması) eklenecek.** Böylece §13'ün açık kalan tek maddesi kapandı.

**Neden başlıklı** (üç ölçüme dayanıyor, tercihe değil):

1. App Store kareleri önce **küçük küçük, yan yana** gösteriyor; o boyutta
   başlıksız bir tahta karesi *"bir oyun tahtası"*ndan fazlasını anlatmıyor.
2. 01/02'nin **alt ~%20'si zaten boş** (9 Eylül'de gözle ölçüldü) — şerit
   için hazır yer var, kare kaybı yok.
   ⚠ **Bu gerekçe ilk uygulamada BOŞA ÇIKTI ve düzeltildi (11 Eylül 2026).**
   Şerit önce `Column` ile uygulamanın ALTINA konuyordu: oyun ekranının boş
   alt alanı yerinde kalıyor, şerit onun altına biniyordu — yani ölü alan
   değerlenmiyordu, kare uzuyordu. Kullanıcı kareye GÖZLE bakınca görüldü.
   Şerit artık `Stack` ile uygulamanın ÜSTÜNE biniyor (kullanıcı kararı).

   ⚠ **AMA "boşluğu doldurur" da DOĞRU DEĞİL — ölçüldü (11 Eylül 2026,
   gerçek karelerden):** modal dikey olarak ORTALANMIŞ, yani kartın altında
   kalan pay şeritten büyük olabiliyor. Şerit 203px (%7,1); 04'te kartın alt
   payı 479px, dolayısıyla **276px (%9,6) beyaz kalıyor**; 06'da 147px
   (%5,1); 05'te hiç kalmıyor çünkü karartma tüm ekranı kaplıyor. Bindirme
   yine de kazanç: `Column`da şerit boşluğun ALTINA ekleniyordu, şimdi
   İÇİNDE.

   **Kullanıcı kararı: kalan boşluk KABUL EDİLDİ** (11 Eylül 2026). Gerekçe:
   şerit bir başlıktır, dolgu değil; yedi karede AYNI kalınlıkta olması seti
   "set" yapan şey. Elenen iki alternatif: şeridi kalınlaştırmak (01/02'de
   oyun ekranının butonlarını örtmeye başlıyor) ve modalı yukarı kaydırmak
   (uygulamada pencere ortalı — kare birebir görüntü olmaktan çıkardı).

   ⚠ **Bindirmenin asıl riski ÖLÇÜLDÜ ve GERÇEKLEŞMEDİ:** 04/05/06'da şerit
   pencerenin alt kenarına değmiyor (en yakını 06, 147px açık). Yine de her
   yeni sette modal kareleri gözle kontrol edilmeli — modal düzeni
   değişirse bu pay kapanabilir.
3. Kareler **sürüme kilitli**: onaylandıktan sonra değiştirmek yeni bir
   gönderim ister (promotional text gibi serbest DEĞİL), yani ilk turda
   doğru olmak zorunda.

**Başlıklar** (kaynak: `store_screenshots_test.dart` → `_kBasliklar`; bu
tablo oradan KOPYA, ikisi ayrışırsa kaynak odur):

| Kare | Başlık |
|---|---|
| `01-oyun-ekrani` | Köşenden başla, bölgeni büyüt |
| `02-dort-kisilik` | Dört oyuncu, dört bölge |
| `03-arkadasinla` | Arkadaşınla sırayla oyna |
| `04-skor-karti` | İstatistiklerini takip et |
| `05-kelime-anlami` | Kelimenin anlamı bir dokunuş |
| `06-nasil-oynanir` | Kuralları üç dakikada öğren |
| `07-klig-siralamasi` | k-lig'de sıranı yükselt |

⚠ **Son işlem (ImageMagick/`sharp`) YOK.** Şerit Flutter ağacının İÇİNDE,
`MaterialApp.builder` ile çiziliyor: uygulama `Expanded` içinde biraz daha
kısa bir görünüm alanında GERÇEKTEN çiziliyor, hiçbir içerik örtülmüyor.
Sonuç kare yine cihazın fiziksel pikselinde (`1320×2868` / `2064×2752`),
yani ölçüm adımı değişmeden geçiyor ve CI'a yeni bir araç/bağımlılık
girmiyor. `builder` Navigator'ın ÜSTÜNÜ sardığından 05'in anlam penceresi
gibi dialog kareleri de kendiliğinden şeridin üstünde kalıyor.

**Ölçüm — şerit oranları (11 Eylül 2026, gerçek `SpaceGrotesk-Bold` ile):**

| | punto | şerit | en uzun başlık |
|---|---|---|---|
| iPhone 6.9" (440×956 mantıksal) | 24,2 | 67,8 = yüksekliğin **%7,1**'i | %90 (tek satır) |
| iPad 13" (1032×1376) | 44,0 | 123,3 = **%9,0** | %71 (tek satır) |

⚠ **Yalnızca genişliğe oranlamak YETMİYOR.** İlk kural `punto = genişlik ×
%5,5`ti; iPad karesi iPhone'a göre çok daha geniş ama aynı oranda uzun
DEĞİL, yani şerit iPad'de yüksekliğin **%11,6**'sına çıkıyordu. Bir yükseklik
tavanı eklendi (`punto ≤ yükseklik × %3,2`) ve ikisi de %7-9 bandına indi.
Yedi başlığın yedisi de bu puntoda tek satıra sığıyor — `FittedBox`
`scaleDown` yine de duruyor, ama devreye girmiyor.

**7. kare** (`07-klig-siralamasi`): `LeaderboardModal`, sahte ama tutarlı bir
k-lig listesiyle. Oyuncunun satırı **4.** sırada — birinci olsaydı kare
*"yükselinecek bir yer"* anlatmazdı, listenin dışında olsaydı vurgulu satır
hiç görünmez, yerine alttaki kesikli *"senin sıran"* kısayolu çıkardı.
Sayılar öteki uçlarla tutarlı (sıra 4, puan 57, OHP 21,40 — aynı üçlü
`myLeaderboardRank` ve `playerStats`ta da var, 04. kare onları gösteriyor).
⚠ `avatar_url` her satırda **null**: dolu olsa `KAvatar` ağa çıkardı, bu iş
akışının tüm önermesi ise *"ağa hiç çıkma"*.

### ⚠ EKSİK KARE ARTIK KOŞUYU DÜŞÜRÜYOR (11 Eylül 2026)

7. kare eklenirken bir boşluk bulundu: ölçüm adımı `build/screenshots/*.png`
üzerinde dönüyordu, yani **üretilmeyen bir kare hiç bakılmadan geçiyordu** —
bir `testWidgets` düşerse `flutter drive` o kareyi yazmaz ve koşu YEŞİL
kalırdı. (Adımın kendi yorumu *"eksik kare zaten bu adımın işi"* diyordu;
değildi.) `ios-screenshots.yml`e `KARE_SAYISI` eklendi ve ölçümden ÖNCE
sayım yapılıyor. ⚠ Kare eklenir/çıkarılırsa o sayı da değişmeli.

### Slot doğrulaması — 6.9" var (11 Eylül 2026, kullanıcı Console'dan ölçtü)

Sürüm sayfasında ilk görünen kutu `iPhone 6.5" Display` olduğu için bir an
boru hattının ölçüsü (6.9" = `1320×2868`) yanlış sanıldı. **Media Manager'da
6.9" slotu var ve kareler oraya giriyor** — ölçü değişikliği GEREKMİYOR.
Sayfanın kendi açıklaması da bunu söylüyor: verilen kareler öteki ekran
boyutları için ölçekleniyor.

### ⚠ ARAMA SONUCUNDA KARE ÇIKMAMASI ≠ KARE EKSİKLİĞİ (15 Eylül 2026)

Kullanıcı sordu: iPhone'da App Store'da "Kelimeki" aratınca sonuç satırında
ekran görüntüleri ÇIKMIYOR, iPad'de çıkıyor.

**Ölçüldü ve elendi:** satıra basılınca ürün sayfasında kareler **geliyor**.
Yani 6.9" seti yüklü ve sağlam; fark yalnızca Apple'ın **arama sonucu
düzeninde**. iPhone'da zengin kart (kare şeridi) her sonuca verilmiyor —
o turda üstteki zengin kartı bir **reklam** kapmıştı ve bizim organik
sonucumuz kompakt satıra düşmüştü. iPad'de sonuçlar iki sütunlu kart
ızgarası olduğundan her sonuç kartla çiziliyor.

**Kural:** "aramada kare yok" bildirimi geldiğinde ÖNCE ürün sayfasını
açtır. Sayfada varsa Connect'te yapılacak bir şey YOKTUR; yoksa iki yere
bakılır — yayındaki SÜRÜMÜN lokalizasyonu ve 6.9" slotunun o sürüm için
dolu olup olmadığı (yukarıdaki slot doğrulaması 1.1.0 kaydı içindi).

⚠ Aynı ekran görüntüsünden çıkan, kare sorunuyla İLGİSİZ ama daha önemli
bulgu: **rakip bir uygulama (Kelimo, Codivion LLC) "Kelimeki" marka
kelimesine Apple Search Ads veriyor** ve iPhone'da bizim sonucumuzun
ÜSTÜNDE tam kartla duruyor (iPad'de Words With Friends aynısını yapıyor).
Apple bunu engellemiyor; tek karşılığı kendi marka kelimene reklam vermek.
Karar verilmedi, kayda geçiriliyor.

### 🔴 ALFA KANALI — kareler yüklenemeyecekti (11 Eylül 2026, ölçüldü)

**App Store Connect ekran görüntüsünde saydamlık kabul etmiyor** ("flattened"
istiyor). İş akışına eklenen `sips -g hasAlpha` ölçümü koşu **34578979721**'de
şunu dedi: **yedi karenin yedisi de `hasAlpha: yes`.** Yani kareler ölçü
olarak doğru olmalarına rağmen yüklenemezdi ve arıza ancak **Console'da,
yükleme anında** — zincirin en sonunda — görünecekti.

Sebep: Flutter'ın ekran görüntüsü yolu RGBA üretiyor. Uygulamanın hatası
değil, boru hattının.

**Düzeltme sürücüde:** `mobile/app/test_driver/png_flatten.dart` kareyi opak
beyaz bir zemine kompozit edip RGB olarak yazıyor. ⚠ `sips` bu işi
YAPAMIYOR — alfa kanalını kaldıran bir seçeneği yok, JPEG'e gidip dönmek de
metni bozardı; sürücü zaten PNG baytlarını elinde tuttuğu için en ucuz yer
orası ve CI'a yeni bir araç girmiyor. Alfa "siliniyor" değil
**birleştiriliyor**: kanalı düpedüz atmak yarı saydam bir pikselin ham
RGB'sini ortaya çıkarırdı.

**Kapı İKİ katmanlı, bilerek:**

| Katman | Nerede | Ne kanıtlıyor | Maliyet |
|---|---|---|---|
| `test/png_flatten_test.dart` | Linux, `flutter test` | dönüşümün kendisi (RGBA→RGB, yarı saydam→zemin, alfasız kare yeniden kodlanmaz) | saniyeler |
| `hasAlpha != no` → `::error` | macOS, iş akışı | GERÇEK çıktının alfasızlığı | bir koşu (~14 dk) |

İlki olmasaydı her denemede bir macOS koşusu beklenirdi; ikincisi olmasaydı
dönüşümün gerçekten uygulandığına dair kanıt olmazdı.

⚠ Modal karelerinin oyun ekranının ÜSTÜNDE açılmasını sağlayan değişiklik
(ve `SetupScreen.showDiagnostics` bayrağının doğuşu) arşivde:
`docs/decisions/app-store-gecmis.md` → "§13 — kare boru hattının kuruluşu".


### 🔍 YEREL ÖNİZLEME — CI turu artık zorunlu değil (11 Eylül 2026)

Kullanıcı isteği, birebir: *"Bu görselleri önce resim olarak yap bana
göster ondan sonra ok ise üretime gönderelim. Böyle kaç defa git gel oldu.
Canım sıkıldı artık."*

Gerekçe ölçülü: her kompozisyon düzeltmesi bir macOS koşusu (~14 dk) +
artefakt indirme + gözle bakma turu istiyordu; DEBUG bandı, alfa ve
"pencere boşlukta" arızalarının üçü de bu turlarla bulundu.

**`npm run preview-store-frames`** (kök dizinden) aynı yedi kareyi
**Linux'ta, `flutter test` içinde, ~14 saniyede** üretir →
`mobile/app/build/frame-preview/*.png` (repoya girmez, `build/`
gitignore'da).

⚠ **İKİ cihaz ölçüsünde de çizer** — CI matrisinin birebir karşılığı
(iPhone 6.9" `1320×2868` · iPad Pro 13" `2064×2752`, ikincisi `ipad/` alt
klasörüne). Tek ölçü YETMEZDİ: iPad düzeni gerçekten farklı akıyor (daha
geniş, daha kısa) ve şerit oranı bile iPad'de ayrı bir yükseklik tavanı
gerektirmişti. Alt komutlar: `preview-store-frames:iphone` /
`:ipad` (`KARE_CIHAZ` ortam değişkeni).

| | CI (`ios-screenshots.yml`) | Yerel önizleme |
|---|---|---|
| Nerede | macOS + gerçek iOS simülatörü | Linux, `flutter test` |
| Süre | ~14 dk | ~14 sn (iki cihaz) |
| Çıktı | **mağazaya giden set** | yalnızca GÖZ İÇİN |
| Kurulum | `store_frames.dart` | **AYNI** `store_frames.dart` |

⚠ **Önizleme mağaza karesi DEĞİL** — iki bilinen fark var ve ikisi de
önizlemeye özgü:

1. **Material Icons yüklenmiyor** → ✕ kapatma tuşu ve madde imleri boş
   kutu (□) çıkar. Gerçek simülatörde düzgün.
2. **`sqflite` yok** → 05'in anlam metni önizlemede elle verilmiş bir
   `MeaningEntry`'den gelir (CI'da gerçek `meanings.db`'den).

Bu yüzden kapı DEĞİŞMEDİ: mağazaya giden set hâlâ CI'ın ürettiğidir ve
hâlâ bir insan gözüyle açılmak zorundadır (DEBUG bandı dersi). Önizlemenin
işi **kompozisyonu** (hangi ekran, ne görünüyor, şerit nereye biniyor)
CI'dan ÖNCE karara bağlamak.

**Ortak kurulum tek dosyada:** `integration_test/store_frames.dart` — sahne
kurma (`midGameState`, `oyunKontrolcusu`, `oyunEkrani`, `kurulumEkrani`),
başlık tablosu (`kBasliklar`), şerit (`bantli`) ve sahte servisler orada.
CI testi (`store_screenshots_test.dart`) ve önizleme
(`test/store_frames_preview_test.dart`) ikisi de onu `import` eder — yani
**ikisi aynı kareyi çizer**, ayrışamazlar. Önizleme `KARE_ONIZLEME=1`
kapısının arkasında: normal `flutter test` koşusunda atlanır (CI'da PNG
üretmenin anlamı yok).

### Kalan iş

Kod tarafında kalan iş YOK. Kareler bir sonraki `ios-screenshots.yml`
koşusunda başlıklı, yedi kare ve **alfasız** üretilir; **artefaktı indirip
Console'a yüklemek elle** (ajan indiremiyor — yukarıdaki uyarı).

⚠ **`9c91adb` seti de artık bayat** (11 Eylül 2026): 04/06/07 pencereyi
boşlukta gösteriyordu ve 02 iki kişilikti. Mağazaya gidecek set, modal
düzeltmesinden SONRAKİ koşunun çıktısıdır — kompozisyon yerel önizlemeyle
onaylandı, ama yüklenecek dosyalar CI'ınkiler.

---

## 15. Sürüm kaydı ↔ derleme eşleşmesi (11 Eylül 2026)

**Belirti:** Apps listesinde uygulama **jenerik ızgara ikonuyla** görünüyordu.

**Yanlış ilk hipotez elendi:** ekran görüntüleriyle (24.5) ilgisi YOK —
Connect o küçük resmi vitrin karelerinden değil, **derlemenin içindeki
1024×1024 pazarlama ikonundan** okuyor. İkili de sağlamdı; depodan üç ölçüm:

| Kontrol | Sonuç |
|---|---|
| `Icon-App-1024x1024@1x.png` | tam `1024×1024`, **colortype 2 (RGB, alfa YOK)** — Apple'ın alfa yasağına uygun |
| `Contents.json` | `idiom: ios-marketing` girdisi var, dosya adı eşleşiyor (25 görsel tam) |
| `project.pbxproj` | üç yapılandırmada da `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` |

**Gerçek sebep — sürüm numaraları tutmuyordu.** Connect'teki App Store
sürüm kaydı **`1.0`**'dı; yüklenen paketler ise `1.0.9` ve bundan sonrası
`1.1.0` (iş akışı `--build-name` geçirmiyor, ad `pubspec.yaml`'dan geliyor
ve o bugün `1.1.0+1`). Yani **kısa sürüm dizesi `1.0` olan bir derleme hiç
yoktu ve olmayacaktı**; sürüme derleme iliştirilemediği için Connect'in
gösterecek bir ikonu da yoktu.

✅ **ÇÖZÜLDÜ VE DOĞRULANDI (11 Eylül 2026, 12:08 — ekran görüntüsü).**
Sürüm kaydı `1.1.0` yapıldı, derleme iliştirildi; Apps listesinde **ikon
göründü** (jenerik ızgara gitti, yerine uygulamanın kendi ikonu) ve satır
artık `iOS 1.1.0 Prepare for Submission` diyor. Yani teşhis doğruydu: ikon
derlemeden geliyor, sürüm kaydı eşleşmeden derleme iliştirilemiyor.

⚠ **İkonun GÖRÜNMESİ bu teşhisin kanıtı, ama tek başına bir ölçüt olarak da
değerli:** "sürüme derleme bağlı mı" sorusunun Apps listesinden okunabilen
görsel karşılığı bu. Bir sonraki sürüm turunda ızgara geri gelirse ilk
bakılacak yer yine buradaki eşleşmedir.

⚠ **Sürüm turunda bunu hatırla:** `pubspec.yaml`'ın sürüm adı ile
Console'daki App Store sürüm kaydı AYNI olmak zorunda. Play tarafında böyle
bir eşleşme yok (`versionCode` yeterli), yani bu Android refleksiyle
kaçırılacak bir adım — ve belirtisi "ikon çıkmıyor" gibi tamamen alakasız
görünüyor.

⚠ **Yeni arayüzde "App Store" sekmesinin adı `Distribution`.** Sürüm
numarası sayfanın en altındaki **General App Information** bölümünde
düzenlenir (başlıktaki "Version 1.0" yazısı o alandan beslenir,
düzenlenebilir değil); derleme aynı sayfadaki **Build** bölümünden `+` ile
iliştirilir.

### 📦 MAĞAZAYA GİDEN SET — `017e2de`, 11 Eylül 2026 (koşu #21)

Koşu https://github.com/alpcapa/kelimeki/actions/runs/34600529235 — iki iş
de yeşil (`iphone-6.9`, `ipad-13`). PR #523 merge edildi (`8708896`).

**Dört kapı da geçti, ölçümler işin kendi logundan:**

| Kapı | iPhone 6.9" | iPad Pro 13" |
|---|---|---|
| Kare sayısı (`KARE_SAYISI: 7`) | 7 ✅ | 7 ✅ |
| Piksel ölçüsü | 7/7 `1320×2868` ✅ | 7/7 `2064×2752` ✅ |
| Alfa kanalı | 7/7 `alfa: no` ✅ | 7/7 `alfa: no` ✅ |
| Debug bandı (`CheckedModeBanner` iddiası) | yok ✅ | yok ✅ |

| Artefakt | Boyut |
|---|---|
| `kelimeki-store-screenshots-iphone-6.9` | 2.753.871 bayt |
| `kelimeki-store-screenshots-ipad-13` | 2.808.574 bayt |

Geçerlilik **10 Aralık 2026**.

**Bu setin öncekinden farkı** (hepsi kullanıcının önizlemeye bakıp verdiği
kararlar): 04 · 06 · 07 pencereyi oyun ekranının üstünde açıyor · şerit
zemini `kAccent` (uygulamanın mavisi, beyaz yazı) · 02 dört kişilik oyun ·
03'te 4 "SIRA SENDE" + 3 "SIRA RAKİPTE" · 03'te teşhis satırı yok
(`showDiagnostics: false`, üründe DURUYOR).

⚠ **Kompozisyon bu kez CI'dan ÖNCE onaylandı** — yedi kare iki cihaz
ölçüsünde yerelde çizilip kullanıcıya gösterildi, onay alındıktan sonra
pushlandı. §13'ün "bir mağaza görseli insan gözü olmadan onaylanamaz"
kuralı değişmedi; değişen, o gözün CI'ı beklememesi.

⚠ **Yükleme öncesi son adım hâlâ insan:** artefaktı aç, yedi kareye de bak.
Şekil kapıları (sayı · ölçü · alfa · bant) içeriği GÖREMEZ — DEBUG bandı
dersi tam olarak buydu.

### 🔴 iPAD'DE 06. KARE PENCERESİZ ÇIKTI — beşinci "kapılar içeriği göremez" vakası (11 Eylül 2026)

Kullanıcı artefaktı indirip baktı: **iPad setinde `06-nasil-oynanir.png`,
`01-oyun-ekrani.png` ile aynıydı.** Şerit doğruydu ("Kuralları üç dakikada
öğren"), ama yardım penceresi hiç açılmamıştı — altta çıplak oyun ekranı.
**iPhone setinde aynı kare sorunsuzdu.**

**Dört kapı da yeşil kaldı** (7 kare · `2064×2752` · alfa yok · debug bandı
yok), çünkü üçü de dosyanın ŞEKLİNE bakıyor. Bu, aynı dersin BEŞİNCİ tekrarı
(öncekiler: DEBUG bandı · alfa kanalı · pencerelerin boşlukta durması ·
01-02'nin aynı olması). Ortak kök: **bir mağaza görselini yalnızca insan gözü
ya da İÇERİĞE bakan bir iddia doğrulayabilir.**

**Kök sebep:** kare `settle()`nin SABİT üç `pump`ından sonra çekiliyordu.
Pencere açılış animasyonu o üç karede bitmezse kare arka planı yakalıyor ve
bu cihazdan cihaza değişiyor — iPhone'da yetti, iPad'de yetmedi.

**Düzeltme — kapı, çözümün kendisi:** `pencereyiBekle()`
(`integration_test/store_frames.dart`) pencere BULUNANA kadar pump ediyor
(tavan 10 sn), sonra oturması için `settle()`. Bulamazsa `expect` düşer, yani
**koşu kırmızıya döner**; kare artık sessizce yanlış çıkamaz. Dördü de
(04 · 05 · 06 · 07) bu kapıdan geçiyor, önizleme testi de aynısını kullanıyor.

⚠ **Kapının duyarlılığı KANITLANDI:** `showHelpModal` çağrısı geçici olarak
silinip koşuldu → test düştü (*"pencere 10 sn içinde ekrana gelmedi"*),
sonra geri alındı. Bir kapıyı "eklendi" diye yazmadan önce onu düşürmeyi
dene — yoksa yalnızca yeşil bir satır eklenmiş olur.

⚠ **Ders, bir sonraki kare eklenirken:** bir karede EKRANDA OLMASI GEREKEN
bir şey varsa (pencere, sekme, rozet), onu `find` ile İDDİA ET. Sabit sayıda
`pump` bir zamanlama VARSAYIMIDIR ve bu boru hattında iki kez yanlış çıktı.

### ✂️ 05 (kelime anlamı) SETTEN ÇIKTI — altı kare (11 Eylül 2026)

Kullanıcı iPhone setini Console'a yükledi ve **kelime anlamı karesini
almadı**: *"çok anlamlı değil"*. Doğru karar — o pencere tek bir TDK
tanımını gösteriyor, yani vitrinde oyunun ayırt edici tarafını değil
sıradan bir sözlük kutusunu anlatıyordu.

**Boru hattı da 6'ya indirildi** (yalnız Console'da atlanmadı): testten,
önizlemeden, başlık tablosundan ve `KARE_SAYISI` kapısından çıkarıldı.
Gerekçe: üretilmeye devam etse her koşu kimsenin kullanmadığı bir kareyi
çizip ölçerdi ve **"7 kare" kapısı mağazadaki 6 ile çelişirdi** — bir kapı
yanlış sayıyı bekliyorsa artık kapı değildir.

⚠ **Numaralar DEĞİŞMEDİ — set `01 · 02 · 03 · 04 · 06 · 07`, arada boşluk
var.** Bilinçli: bu dosyadaki onlarca not kareleri numarasıyla anıyor
(*"06 iPad'de penceresiz çıktı"*, *"02 konu değiştirdi"*), yeniden
numaralamak o atıfların hepsini sessizce yanlışlardı — `ROADMAP.md`'nin
"başlığı/numarayı değiştirme, atıflar kırılır" kuralının aynısı. Mağazadaki
sıra dosya adından değil YÜKLEME sırasından geldiği için boşluğun işlevsel
bir maliyeti yok.

**Geri almak tek commit:** `store_screenshots_test.dart` + önizlemedeki
`05` testi, `kBasliklar`daki satır, `kMeaningWord` ve `KARE_SAYISI: 7`.
Anlam penceresinin KENDİSİ üründe duruyor — çıkan yalnızca mağaza karesi.

#### ✅ KAPANDI: 7. kare **rütbeler** oldu (11 Eylül 2026, aynı gün)

Kullanıcı aday listesine baktı ve seçti: *"Evet rütbelerden hiç
bahsetmiyoruz. Bence o olabilir."* → **`08-rutbeler`** (numara `05` değil;
gerekçe aşağıda). Önizleme iki cihazda çizilip gösterildi, onaylandı
(*"Ok'dir"*), sonra pushlandı — süreç kuralı bu turda baştan sona işledi.

**Kare ne gösteriyor:** `RankInfoModal`, oyun ekranının üstünde. 57 puan →
**Meraklı** (eşik 50), sıradaki **Oyuncu** 100'de; ilerleme çubuğu yarı
dolu, altında ödül rakamları (`+5` / `+10`). Sayılar 04 ve 07 ile TUTARLI
seçildi — daha gösterişli bir mühür için yüksek bir rütbe konabilirdi ama
aynı sahte oyuncu 07'de 57 puanla 4. sırada görünüyor; uydurma dünyanın
tutarlılığı gösterişten önce gelir.

⚠ **Karenin sınırı:** pencere merdivenin TAMAMINI göstermiyor (üründe de
göstermiyor) — mevcut rütbe + sıradaki + ödül var, dokuz kademenin listesi
yok. Yani kare *"rütbe sistemi var ve ilerliyor"* diyor, *"şu dokuz rütbe
var"* demiyor.

**ZOOM elendi** (kullanıcı: *"bir de zoom var ama onu görsel olarak
anlatmak zor"*). Doğru: zoom bir JEST, tek kare hareketi gösteremez;
yakınlaştırılmış tahtanın görüntüsü 01 ile karışır. Anlatılabilir tek yolu
"önce/sonra" bölünmüş bir kare olurdu, o da mağaza karesini infografiğe
çevirirdi.

**Aday listesi AŞAĞIDA DURUYOR** — bir sonraki boş slot için (Apple 6.9"da
10 kareye izin veriyor) hâlâ geçerli; seçilen satır rütbelerdi.

#### (arşiv) Slot açıkken yazılan aday listesi

*"Düşünüp başka hangi özelliği 7. kare olarak ekleyebiliriz diye bakacağım
daha sonra."* Yani altı kare bir son durum DEĞİL, geçici bir durak — slot
boş duruyor. (Apple 6.9" için 10 kareye kadar izin veriyor, yani tavan
sorun değil.)

**Bugünkü altı karenin ANLATMADIĞI şeyler** — aday ararken buradan bakılsın:

| Anlatılmayan | Neden aday |
|---|---|
| **Oyun sonu / kazanma** (`GameOver` + k-lig puanı) | Vitrinde hiç "kazandım" anı yok; oyunun ödül döngüsü görünmüyor |
| **Oynayarak öğren tanıtımı** (`TutorialGame`) | *"60 saniyede öğren"* vaadi — indirme kararına doğrudan konuşur |
| **Oyun içi mesajlaşma** | Canlı oyunun sosyal tarafı; 03 yalnızca listeyi gösteriyor |
| **YZ zorluk seçimi** (Kolay · Normal · Zor) | Tek kelimelik farklılaşma, kurulum ekranında zaten var |
| **Rütbe mührü / k-lig ödülleri** (`RankInfoModal`) | 07 sıralamayı gösteriyor ama ÖDÜLÜ göstermiyor |

⚠ **Yeni kare eklerken:** numara olarak **`05`i KULLANMA** — o ad kelime
anlamı karesinin geçmişine bağlı ve bu dosyadaki notlarda öyle geçiyor.
Sıradaki boş numara **`08`**. Eklenince `KARE_SAYISI` da 7'ye çıkar
(kapı sayıyı sabit bekliyor) ve kare `pencereyiBekle` kapısından geçmek
zorunda.

#### 🔍 9. kare: ZOOM — elenmişti, geri alındı (11 Eylül 2026)

Kullanıcı: *"10 kare hakkımız varsa zoom'u da koysaydık keşke"*. İlk turda
şu gerekçeyle elenmişti: zoom bir JEST, tek kare hareketi gösteremez.
Gerekçe hâlâ doğru ama **eksikti** — jesti anlatmak gerekmiyor, SONUCUNU
göstermek yetiyor. Kare gerçek bir çift dokunuşla 2× büyümüş tahtayı
gösteriyor; harfler iri olduğundan 01 ile karışmıyor.

**Jest GERÇEK, sahnelenmiş değil:** `tester.tapAt` ×2, üretim yolundan
(`board_zoom.dart`in 300 ms / 40 px çift penceresi). Sahte bir "zoom'lu
görünüm" çizilmedi.

⚠ **Nişan noktası bir hücrenin İÇİ DEĞİL, iki hücre ARASINDAKİ ızgara
sınırı** (`kBoardPad + k*adım`). Ölçüldü: hücre kutusuna inen dokunuş, harf
seçili olmadığından ekrana *"Önce bir harf seç."* yazdırıyor ve mağaza
karesinde gerçek oyun mesajının ("Yapay Zeka …oynadı. +22 puan.") yerini
alıyordu. Boşluğa inen dokunuş `_pointHitsCellBox` false döndüğü için hücre
işleyicisine hiç gitmiyor, çift yine sayılıyor.

⚠ **Kapısı `pencereyiBekle` DEĞİL** — aranacak bir pencere yok. `zoomKapisi`
zoom matrisinin ölçeğini okuyor (`kBoardZoomScale` = 2.0): jest tutmazsa
kare sessizce **01'in kopyası** olurdu, yani iPad'de 06'nın başına gelen
şeyin aynısı. Duyarlılık kanıtlandı: ikinci dokunuş silinip koşuldu → test
düştü (*"tahta yakınlaşmamış (bulunan ölçekler: [1.0, 1.0])"*).

**Varyant seçimi kullanıcıda:** üç odak noktası ayrı ayrı çizilip
gönderildi (boş alan · harf kümesi · kart çerçevesi), kullanıcı **harf
kümesini** seçti. Sonra uyarı metni sorunu yukarıdaki ızgara-sınırı
nişanıyla ayrıca giderildi — yani seçilen çerçeveleme + temiz mesaj satırı.

**Set artık SEKİZ kare:** `01 · 02 · 03 · 04 · 06 · 07 · 08 · 09`
(`KARE_SAYISI: 8`). Apple 6.9" için tavan 10.

### 📦 MAĞAZAYA GİDEN SET — `7b0d158`, koşu #26 (11 Eylül 2026, SEKİZ kare)

Koşu https://github.com/alpcapa/kelimeki/actions/runs/34608610658 — iki iş de
yeşil. PR #524 merge edildi (`9b4a793`). **Bir önceki kayıt (#21, yedi kare)
artık bayat** — o set 05'i içeriyordu ve 08/09 yoktu.

**Set:** `01 · 02 · 03 · 04 · 06 · 07 · 08 · 09` (05 bilerek yok, numara
boşluğunun gerekçesi yukarıda).

| Kapı | iPhone 6.9" | iPad Pro 13" |
|---|---|---|
| Kare sayısı (`KARE_SAYISI: 8`) | 8 ✅ | 8 ✅ |
| Piksel ölçüsü | 8/8 `1320×2868` ✅ | 8/8 `2064×2752` ✅ |
| Alfa kanalı | 8/8 `alfa: no` ✅ | 8/8 `alfa: no` ✅ |
| Debug bandı | yok ✅ | yok ✅ |
| **Pencere açıldı mı** (`pencereyiBekle`) | ✅ | ✅ |
| **Tahta yakınlaştı mı** (`zoomKapisi`) | ✅ | ✅ |

| Artefakt | Boyut |
|---|---|
| `kelimeki-store-screenshots-iphone-6.9` | 3.568.965 bayt |
| `kelimeki-store-screenshots-ipad-13` | 3.434.972 bayt |

Geçerlilik **10 Aralık 2026**.

⚠ **Son iki kapı bu turda ilk kez koştu ve ikisi de İÇERİĞE bakıyor** —
önceki dört kapı yalnızca dosyanın ŞEKLİNE bakıyordu ve beş ayrı
kompozisyon arızasını görememişti. iPad'de 06'nın penceresiz çıkması bu
sayede bir daha sessizce geçemez.

**✅ YÜKLEME TAMAM (11 Eylül 2026, 19:04):** **sekiz karenin sekizi de İKİ
tarafa yüklendi** — iPhone 6.9" **8/10** ve iPad 13" **8/10** (Console'dan
ölçüldü). Set: `01 · 02 · 03 · 04 · 06 · 07 · 08 · 09`. Rütbe mührü son
koşuda (#29, `c22b757`) doğru çıktı ve kullanıcı gözle doğruladı — yani
`animasyonBitsin` kapısı işe yaradı.

⚠ 6.5" iPhone ve 11" iPad kendi setlerini İSTEMİYOR: ikisi de büyük
kardeşinin setini kullanıyor ("Using 6.9\" Display" / iPad 13").

**Kaynak artefakt:** koşu #29 →
`kelimeki-store-screenshots-iphone-6.9` (3.801.314 bayt) ·
`kelimeki-store-screenshots-ipad-13` (3.552.186 bayt).

⚠ **Sıradaki turda bu kareler YENİDEN üretilirse tekrar yüklenmeleri
gerekir** — Console'daki dosyalar artefaktın kopyası, bağlantılı değil.

### 🔴 RÜTBE MÜHRÜ ÇIKMADI — altıncı "kapılar içeriği göremez" vakası (11 Eylül 2026)

Kullanıcı 08 ve 09'u Console'a yükledi ve **08'de mührün hiç olmadığını**
gördü: pencerenin üst kısmı bomboş beyaz, oysa orada büyük mavi kurdele
olmalı. (Ekran görüntüsündeki küçük önizleme büyütülerek doğrulandı.)

**Kök sebep:** `RankInfoModal`ın **1000 ms'lik giriş animasyonu** var ve
rütbe mührü SON fazda. `pencereyiBekle` pencerenin VAR OLDUĞUNU doğruluyordu,
**çizilmiş olduğunu değil**; ardından gelen `settle()` yalnızca 800 ms
ilerletiyordu. Kare animasyonun ortasında çekiliyordu.

⚠⚠ **ÖNİZLEME BU SINIFI YAPISAL OLARAK GÖREMEZDİ.** `flutter test` altında
`MediaQuery.disableAnimations` **TRUE** geliyor: modal anında son karesine
atlıyor ve mühür her zaman tam çizilmiş görünüyor. Gerçek simülatörde
(`integration_test`) animasyon gerçekten koşuyor. Yani "önce yerelde bak"
süreci — ki bu turun en değerli kazanımıydı — **animasyon zamanlamasına
kör**. Ölçüldü: mühür bölgesinde beyaz olmayan piksel sayısı beklemeli
23.370, beklemesiz 23.639 — yani yerelde iki hâl AYNI.

**İki düzeltme birden:**

1. **`animasyonBitsin`** — pencere bulunduktan sonra *zamanlanmış kare
   kalmayana* kadar ilerletiliyor (tavan 5 sn). Sabit bir süre yazmak aynı
   hatayı bir sonraki pencerede tekrarlardı. ⚠ `pumpAndSettle` BİLEREK
   kullanılmadı: sonsuz bir animasyon varsa o fırlatır. **Tavana çarpmak
   artık koşuyu DÜŞÜRÜYOR** — kare animasyonun ortasında sessizce
   çekilemesin diye.
2. **Önizlemede animasyonlar AÇIK** — `bantli` artık
   `disableAnimations: false` veriyor, böylece iki yol aynı zemine oturuyor.

⚠ **Bu düzeltme YERELDE KANITLANAMAZ** (yukarıdaki ölçüm): kanıt bir
sonraki CI koşusundaki 08. karedir. Bu, önizlemenin dürüst sınırı —
kompozisyonu kanıtlar, ZAMANLAMAYI kanıtlamaz.

**Altı vakanın ortak dersi:** şekil kapıları (sayı · ölçü · alfa · bant)
içeriği göremez; içerik kapıları (`pencereyiBekle` · `zoomKapisi` ·
`animasyonBitsin`) tek tek, hep bir arıza YAŞANDIKTAN sonra eklendi. Yeni
bir kare eklerken sıra şu: *ekranda olması gereken neyse onu `find` ile
iddia et, sonra animasyonun bittiğini bekle.*


---

## 17. Ürün sayfasındaki "LANGUAGE" — Connect'te DEĞİL, `Info.plist`'te (15 Eylül 2026)

Kullanıcı ekran görüntüsüyle sordu: yayınlanan sayfada **LANGUAGE → "EN
English"** yazıyordu, oysa uygulama tamamen Türkçe (adı, altyazısı, ekran
görüntüsü başlıkları, arayüzün tamamı).

**Bu satır App Store Connect'teki hiçbir alandan gelmiyor** — ne "Primary
Language" ne metadata yerelleştirmeleri. Apple onu YÜKLENEN PAKETTEN okur:
önce `CFBundleLocalizations`, o yoksa `CFBundleDevelopmentRegion`.

**Bizdeki durum (depodan ölçüldü):** `CFBundleLocalizations` anahtarı HİÇ
YOKTU ve `CFBundleDevelopmentRegion` `$(DEVELOPMENT_LANGUAGE)` idi; o değişken
`Runner.xcodeproj/project.pbxproj` → `developmentRegion = en`e çözülüyor.
Yani paket kendini İngilizce ilan ediyordu. Bu, `flutter create`in
varsayılanı — kimsenin bilinçli bir kararı değildi.

**Düzeltme:** `Info.plist`'te `CFBundleDevelopmentRegion` = `tr` + yeni
`CFBundleLocalizations` = `[tr]`; pbxproj'de `developmentRegion = tr`,
`knownRegions`a `tr` eklendi.

⚠ **YENİ BİR DERLEME gerektirir.** Yayındaki sürümün sayfası değişmez;
satır ancak yeni derleme işlenip o sürüm yayınlandığında "TR Turkish"e
döner. Connect'te tıklanacak bir düğme YOK — bunu arayan zaman kaybeder.

⚠ **Uygulama İÇİNDEKİ Flutter metinleri AYRI bir iş — ikisi birbirinin
yerine geçmez.** Bu anahtarlar yalnızca mağaza etiketini düzeltir.
Flutter'ın kendi widget metinleri (metin seçme menüsü "Paste", semantik
etiketler, tarih seçici) İngilizceydi; **aynı gün o da yapıldı**
(`flutter_localizations` + `MaterialApp` delegeleri +
`supportedLocales: [tr]`, Parça 209). Kapı `mobile/app/test/
localization_test.dart` ikisini birlikte kilitliyor — biri düzeltilip
öteki unutulmasın diye plist iddiası da o dosyada.

**Play tarafında karşılığı yok:** Play'de dil listesi mağaza listelemesinin
yerelleştirmelerinden geliyor (Console'da girilen), paketten değil.


---
