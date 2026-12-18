# Elle Test — Karşılama katmanı ve tanıtım (web)

> `TESTING.md`'den 18 Aralık 2026'da BİREBİR taşındı (boyut bütçesi). Başlıklar ve numaralar korundu; `TESTING.md`'de her birinin yerinde işaretçi satır var.

## 11. Karşılama katmanı (18 Ağustos 2026)

Otomatik testler (`npm run test`, `tests/smoke.spec.ts`, **18 test**) katmanın
tüm yollarını kapsıyor (kapı dalları + geçiş + öznitelikle bağlama + logo
park efekti + `<` düğmesiyle geri dönüş + hukuki pencereler + tahta
şeridi + `FAQPage` JSON-LD/`h1` tekilliği + oturum anahtarı varken katmanın
HİÇ görünmemesi) ve `.github/workflows/web-ci.yml`
ile her PR'da/`main`e push'ta otomatik koşuyor — burada YALNIZCA bu ortamdan
doğrulanamayan ya da gözle bakılması gereken maddeler var (bkz. `CLAUDE.md`
→ "Karşılama Katmanı").

- [ ] **Kurulu PWA doğrudan uygulamaya açılıyor — üç adım, sırayla.**
      Kapının bu dalı (`display-mode: standalone` / iOS
      `navigator.standalone`) yalnızca GERÇEK kurulu bir PWA'da tetiklenir;
      masaüstü Chromium'da CDP ile emüle edilemedi (kapı, `matchMedia`/
      `navigator.standalone`i sahteleyen bir init script'iyle doğrulandı —
      bkz. `CLAUDE.md`, "Doğrulama sınırı" — ama gerçek cihaz teyidi hiç
      yapılmadı).
      1. Ana ekrandaki kurulu PWA'yı aç → karşılama katmanı HİÇ
         görünmemeli, doğrudan Setup gelmeli.
      2. **Negatif eş — aynı cihazda:** tarayıcı sekmesinden (ana ekran
         ikonundan DEĞİL, temiz bir `localStorage`la) `kelimeki.com`a git →
         katman GÖRÜNMELİ. (1) ile aynı cihazda art arda denenirse
         `display-mode` sinyalinin gerçekten ayrımı yaptığı, tesadüf
         olmadığı kanıtlanmış olur.
      3. Setup'taki `<` düğmesine dokun → katman geri gelmeli;
         oradan "Hemen Oyna"ya bas → tekrar Setup'a dönmeli.

- [ ] **Başlık kilitli kalıyor + logo park efekti gerçek parmakla akıcı.**
      Katmanı gördüğün bir cihazda sayfayı yavaşça aşağı kaydır: GİRİŞ
      düğmesini taşıyan şerit ekranın EN ÜSTÜNDE sabit kalmalı (sayfa
      geri kalanı onun altından akmalı, `position: sticky`) — kaydırma
      boyunca hiç kaybolmamalı ya da titrememeli. Aynı kaydırmada kelimeki
      logosu şeridin altına girdiği anda şeridin ORTASINDA küçülmüş hâli
      belirmeli, yukarı dönünce kaybolmalı. Düğmeler bu sırada YERİNDEN
      OYNAMAMALI. Otomatik test sınıfın eklendiğini/kalktığını ve
      `opacity`yi ölçüyor ama gerçek dokunmatik kaydırmanın akıcılığını
      ölçemez.

- [ ] **Şeritte YALNIZCA GİRİŞ var, logo TAM ORTADA.** Başlıktaki OYNA
      düğmesi 18 Ağustos 2026'da kaldırıldı (kahramandaki "HEMEN OYNA"
      dururken ikincisi gereksizdi) — şeridin sağında GİRİŞ, ortasında
      (park ettiğinde) logo olmalı. Logonun yatay merkezi sayfanın gerçek
      ortasında durmalı, GİRİŞ'ten arta kalan alanın ortasında DEĞİL; park
      hâlindeki logo GİRİŞ ile aynı yükseklikte görünmeli.

- [ ] **Tanıtım tahtası GERÇEK oyunla birebir aynı görünüyor.** "Oyun tam
      olarak böyle görünüyor" bölümündeki tahtada KELİME/IRMAK/ZAMAN/
      BALKON/NEDEN/KOLAY gibi kelimeler okunabilmeli; iki bölgenin dış
      hattı, ortadaki altın X2 alanı ve tam merkezdeki turuncu X3 karesi
      görünmeli. Kelimelerin sözlükte olduğu `npm run verify-demo-board`
      ile ölçülüyor, ama tahtanın dar ekranda KIRPILMADIĞI gözle
      bakılmalı. İki tahtada da BAŞKA renkte, tek başına duran taşlar
      olmalı (izole hamleler) — o taşın ALTINDAKİ kare hâlâ bölge
      sahibinin tonunda görünmeli; taşın rengi bölgeyi ele geçirmiş gibi
      GÖRÜNMEMELİ.

- [ ] **Filigranlar VE harf puanları görünüyor, harfler oyundakiyle aynı
      boyda (18 Ağustos 2026'da üç turda düzeltildi — en sık tekrarlayan
      hata burası).** Gerçek bir oyun ekranıyla yan yana koy: (a) köşelerde
      büyük "1/2/3/4" oyuncu numarası filigranı, (b) merkezde büyük "X2"
      ve tam ortadaki hücrede "X3" etiketi, (c) HER taşın sağ üstünde
      küçük puan rakamı, (d) harf puntosu oyundakiyle AYNI — ne büyük ne
      küçük. Dördü de aynı `compact={false}` bayrağına bağlı ama (d) ayrıca
      tahtanın KABINA bağlı: kap gerçek oyunla aynı `max-w-[680px] px-3`
      olmazsa harf `vw` tabanlı `clamp()` yüzünden orantısız çıkar (bkz.
      `CLAUDE.md`, "AYNI GÜN İKİ KEZ YANLIŞ FONT"). Ekran görüntüsü alıp
      karşılaştırmak en hızlı yol.

- [ ] **Tahta GENİŞ ama METİN öteki bölümlerle hizalı (yatay tablet /
      geniş tarayıcı — mobilde görünmez).** Sayfayı 834px ve üstü bir
      genişlikte aç: tahta bilerek öteki bölümlerden GENİŞ (gerçek oyunla
      aynı kutu = aynı harf oranı, daraltma yasak), ama "TAHTAYA BİR BAK /
      Oyun tam olarak böyle görünüyor" başlığı ile tahta altı açıklamalar
      "Nasıl oynanır?" ve "Merak edilenler" başlıklarıyla AYNI sol kenardan
      başlamalı. 18 Ağustos 2026'da başlık 114px sola taşıyordu; ölçülen
      düzeltilmiş değerler 834'te 203, 1194'te 383 (üç bölüm de aynı).

- [ ] **Tahta altı açıklamalar ve renk legend'ı ORTALI.** İki tahtanın
      altındaki paragraflar sola yapışık DEĞİL ortalı olmalı; renk
      legend'ı geniş ekranda da ortalanmalı (sabit iki sütun değil, akan
      satır) ve dar ekranda kırılmadan sarmalı.

- [ ] **Sayfadaki tüm çağrı düğmeleri çalışıyor.** Kahraman "HEMEN OYNA"
      ve sayfa sonundaki "OYUNA BAŞLA" uygulamaya geçirmeli; şeritteki
      "GİRİŞ" giriş penceresini açmalı. **Sayfa sonunda ARTIK ikinci bir
      GİRİŞ düğmesi YOK** (18 Ağustos 2026, kullanıcı isteği) — orada
      yalnızca "OYUNA BAŞLA" olmalı. Yeni bir düğme eklendiyse
      `data-kelimeki-oyna` / `data-kelimeki-giris` özniteliğini
      taşıdığından emin ol — id ile eklenen bir düğme SESSİZCE ölü kalır.

- [ ] **SSS kutuları açılıp kapanıyor.** Native `<details>` kullanılıyor,
      JS yok; soruya dokununca cevap açılmalı.

- [ ] **Tahta şeridi PARMAKLA kayıyor.** "Oyun tam olarak böyle görünüyor"
      bölümündeki tahtayı sola çek → 4 kişilik tahta gelmeli, alttaki iki
      noktadan ikincisi maviye dönmeli; geri çekince ilki. Kaydırma CSS
      `scroll-snap` ile yapılıyor, yani her görsel TAM ortalanmış durmalı
      (yarım kalmamalı). Otomatik test `scrollLeft`i JS ile ayarlıyor —
      gerçek dokunmatik jestin akıcılığını ve snap'i ölçemez.

- [ ] **Kurulum ekranında sol üstte `<` dönüş oku YOK (2 Ekim 2026'da
      kaldırıldı).** Misafir ve girişli hesapta sol üst boş, sağda yalnızca
      GİRİŞ/avatar. `kelimeki.com/?tanitim=1` adresine elle gidilince
      karşılama katmanı yine açılmalı; oradan "Hemen Oyna"ya basıp SAYFAYI
      YENİLE → uygulamada kalmalısın (`?tanitim=1` URL'den temizleniyor).
      Eski düğmenin tarihçesi: `docs/decisions/landing-page.md`.

- [ ] **Katmanın alt satırındaki hukuki bağlantılar.** "Kullanım Koşulları"
      ve "Gizlilik Politikası" → uygulamaya geçip DOĞRU pencereyi açmalı,
      pencere kapanınca URL'de `?kosullar=1`/`?gizlilik=1` KALMAMALI.

- [ ] **Setup footer'ında üçüncü madde: ikonlu "Paylaş" (18 Ağustos 2026).**
      Footer'ın hukuki linkler satırı artık "Kullanım Koşulları · Gizlilik
      Politikası · 🔗 Paylaş" — üçü de AYNI küçük metin-linki görünümünde
      (BÜYÜK/tam genişlikte bir buton DEĞİL — bir önceki denemede öyle
      yapılmıştı, kullanıcı "buton istemedim, tanıtım footerındakinin
      aynısını istedim" diyerek düzeltti), yalnızca "Paylaş"ın önünde küçük
      bir paylaşım ikonu var (kullanıcı: "İki tarafa da ikonlu şekilde koy").
      Hem GİRİŞSİZ hem GİRİŞLİ hesapta görünmeli (öncekinin aksine artık iki
      ayrı küçük metin linki YOK: misafirde logonun altındaki "Nasıl
      oynanır? · Arkadaşınla paylaş" satırından "Arkadaşınla paylaş" kalktı
      — yalnızca "Nasıl oynanır?" kaldı; girişlide footer'da AYRICA duran
      eski koşullu "· Paylaş" de tek, koşulsuz maddeye indirgendi). Dokununca
      native paylaşım sayfası açılmalı (mobil) ya da link panoya kopyalanıp
      buton metni 2 saniyeliğine "Link kopyalandı!" olmalı (masaüstü) —
      kopyalanan linkte `?ref=arkadas` OLMALI.
- [ ] **Karşılama katmanının (tanıtım/Landing) footer'ında AYNI ikonlu
      "Paylaş" (18 Ağustos 2026).** Katman görünürken (girişsiz, temiz
      `localStorage`) sayfayı en alta kaydır → footer "Kullanım Koşulları ·
      Gizlilik Politikası · 🔗 Paylaş" göstermeli, Setup'takiyle BİREBİR AYNI
      ikon/stil. Landing.tsx React state/olay handler'ı barındırmadığından
      (statik HTML) bu düğme `main.tsx`'teki `paylasiKur()` ile bağlanıyor —
      dokununca uygulamaya HİÇ GEÇMEMELİ (`?giris=1`/`?kosullar=1` gibi bir
      geçiş YOK), doğrudan katman modundayken native paylaşım/panoya
      kopyalama açılmalı; kopyalamada buton metni 2 saniyeliğine "Link
      kopyalandı!" olmalı ve ikon KAYBOLMAMALI (yalnızca metin span'i
      değişiyor).

## 13.5 Tanıtım — ilk oyun ("Oynayarak öğren", 7 Eylül 2026)

Senaryonun kendisi (koordinat/kelime/puan) `npm run verify-tutorial-script`
ile, tarayıcıda uçtan uca koşumu `tests/smoke.spec.ts` ile kapalı. Buradaki
maddeler otomatik testin göremediği şeyler: SÜRE, okunabilirlik ve gerçek
parmakla kullanım. **Temiz bir profille** (localStorage boş) koş.

- [ ] **Kendiliğinden açılıyor:** Hiç oyun oynamamış bir cihazda "OYUNU
      BAŞLAT" → doğrudan tanıtım EKRANI ("TANITIM · 1/4"). Açılış penceresi
      ("Kelimeki Tanıtım Turu / Devam") 1 Ekim 2026'dan beri YOK (ROADMAP
      #41 karar 5).
- [ ] **Kapanış penceresi (1 Ekim 2026, ROADMAP #41 karar 6):** yeşil onay
      mührü + "TANITIM TAMAM · 4/4", "Hazırsın!", strateji cümlesi, SEN 80 /
      RAKİP 48 kutuları (oyuncu renklerinde), gri şeritte "SIRADAKİ: YAPAY
      ZEKA · KOLAY · 2 KİŞİ" (Setup'ta ne seçildiyse) ve turuncu "GERÇEK
      OYUNA BAŞLA". "Nasıl oynanır?"dan açılan tekrar turunda SIRADAKİ
      satırı YOK, düğme "KAPAT".
- [ ] **Süre:** Kronometreyle ölç — dört sahne + kapanış **60-90 sn**
      içinde bitmeli. Uzunsa: sahne 2'nin kelimesi (ÜZENGİ, 5 taş) bir
      taş kısaltılabilir, ya da rakip animasyonu (260 ms) düşürülebilir.
- [ ] **Taş raftan geliyor:** Boş kareye dokunmak TEK BAŞINA taş getirmiyor.
      Harfi raftan seçip kareye dokunmak koyuyor; harfi kareye **sürüklemek**
      de koyuyor (parmağın altında taşın kopyası gidiyor).
- [ ] **Raf vurgusu doğru taşta:** O sahnenin harfleri rafta yan yana ve
      mavi halkayla işaretli; ilk vurgulu taş her zaman SIRADAKİ harf
      (özellikle 3. sahnede rafta iki "A" varken).
- [ ] **Dört balon, aynı anda TEK balon:** dersin cümlesi (tahtada) →
      hamle tamamlanınca KAYBOLUYOR ve yerini "Hamleni tamamlamak için
      OYNA'ya bas" alıyor · "Şimdi … kelimesini taşı" (rafın üstünde) ·
      rakip oynadıktan sonra "Rakip hamlesini yaptı" ~2 sn duruyor
      (okumaya yetiyor mu?).
- [ ] **Sürükleme sonrası taş YERİNDE kalıyor** (hayalet tık): bıraktıktan
      hemen sonra taş kendiliğinden rafa dönmüyor.
- [ ] **Sürükleme hissi gerçek oyunla AYNI:** taş parmağın biraz üstünde
      duruyor (parmak taşı örtmüyor), hafif büyük ve gölgeli; titreyen bir
      dokunuş taşı kaybettirmiyor. Aynı jesti gerçek bir oyunda tekrarla,
      fark hissediliyor mu?
- [ ] **Ray gerçekten yönlendiriyor:** İşaretsiz kareye dokunmak SESSİZ
      (hata mesajı çıkmıyor, taş konmuyor).
- [ ] **Geri alma:** Konan taşa dokunmak onu rafa geri gönderiyor, kare
      yeniden işaretli hâle geliyor.
- [ ] **Balonlar ortalı, punto büyük, uzunlar iki satır (7 Eylül 2026
      akşamı):** hiçbir balon sol kenara yapışık değil; "Rakip hamlesini
      yaptı" 1. sahnede SAĞ yarıda (rakip sütun 12'de oynuyor); raf balonu
      rafın ortasında, OYNA balonu sağda.
- [ ] **Üç balon TEK ölçüde + OYNA okunun hedefi:** tanıtım balonu, zoom
      ipucu ve "Buradan başla" aynı büyüklükte; ⚠ **zoom ipucu artık
      yalnızca 4 saniye duruyor** (16 Eylül 2026) ve 1 Ekim 2026'dan beri
      açılışta değil, eğitim balonu sırasında (anlamdan sonra) BİR KEZ
      çıkıyor; kaçırdıysan `kelimeki:zoom-hint-shown`i silip yeni oyunda
      sıranın ona gelmesini bekle (§13.6). "Hamleni tamamlamak için
      OYNA'ya bas" balonunun kuyruğu OYNA butonunun üstünde (7 Eylül 2026
      akşamı, ikinci tur — önce rafın ortasını gösteriyordu).
- [ ] **Balon okunabiliyor VE hedefi örtmüyor:** Dört sahnenin de balonu
      tahtanın İÇİNDE kalıyor, yazı %200 ölçekte kırpılmıyor (iOS: Ayarlar →
      Ekran → Metin Boyutu en büyük) ve "şuraya koy" denen kesikli kareler
      balonun altında KALMIYOR.
- [ ] **Rakip oynuyor:** Her hamlenden sonra kırmızı taşlar tek tek
      diziliyor ve skoru artıyor; tahta o sırada dokunuşa cevap vermiyor.
- [ ] **Sayılar doğru okunuyor:** 3. sahnede "6 × 2 = 12 puan!",
      4. sahnede onay penceresinde 58 ve 19 yazıyor (X3 + vergi aynı hamlede).
- [ ] **Atla:** Herhangi bir sahnede "ATLA →" gerçek oyunu başlatıyor ve
      tanıtım bir daha KENDİLİĞİNDEN açılmıyor (uygulamayı kapatıp aç).
- [ ] **Mevcut oyuncuya ÇIKMIYOR (kapının asıl işi):** Daha önce oynamış
      gerçek bir hesapla gir ve yeni bir YZ oyunu başlat — tanıtım
      AÇILMAMALI. Aynısını cihazını hiç kullanmadığın bir tarayıcıda da
      dene (gizli sekme + giriş): hesap tanıtımdan eski olduğu için yine
      açılmamalı.
- [ ] **Yardım tanıtımı yemiyor:** Tertemiz bir profilde önce Setup'taki
      "Nasıl oynanır?"ı aç-kapat, SONRA oyunu başlat — tanıtım yine de
      açılmalı.
- [ ] **Yarıda kapatma:** Tanıtımın ortasında sayfayı yenile ve yeni bir
      oyun başlat — tanıtım TEKRAR açılmamalı ("bir kere" kuralı).
- [ ] **Yalıtım — en önemlisi:** Tanıtımı bitir, sonra gerçek oyunu
      OYNAMADAN Setup'a dön. Hesap menüsünde/istatistiklerde tanıtım bir
      oyun olarak GÖRÜNMEMELİ; "Devam Eden Oyun" kartı çıkmamalı; k-lig
      puanı değişmemeli. (Girişli bir hesapla da tekrarla.)
- [ ] **Yarıda çıkış:** Tanıtımın ortasında uygulamayı kapat, yeniden aç —
      hiçbir kayıt/ceza izi olmamalı, Setup normal açılmalı.

## 13.6 Tanıtımın devamı — ipuçları, tekrar oynama, ölçüm (8 Eylül 2026)

Faz 2·3·5. Karar tabloları `npm run verify-tutorial-script`te (ipucu sırası
ve tavanı) ve `tests/smoke.spec.ts`te (tekrar oynama gerçek oyun BAŞLATMIYOR)
kapalı; buradaki maddeler otomatik testin göremediği şeyler — balonun
gerçek bir oyunda doğru anda/yerde çıkması ve sunucu satırlarının gerçekten
yazılması. **Temiz bir profille** koş.

⚠ **1 Ekim 2026'dan beri balonlar bir SIRA** (`bolge`/`carpan`/`vergi`
30 Eylül'de kalktı): **menü → anlam → zoom → hamleler → torba → mesaj**,
her biri BİR KEZ, ilki 2. TURDAN sonra, sonrakiler 4'er tur arayla (2
kişide: 4., 12., 20., 28., 36. hamle). Temiz profilde uzun bir YZ oyunu
oyna (ya da birkaç oyuna böl — sıra kaldığı yerden sürer).

- [ ] **Menü (yalnız girişli):** 2. turdan sonra sağ üstteki avatarın
      ALTINDA *"Kullanıcı menüsü için tıkla."* ~4 sn. **Misafirde HİÇ
      çıkmaz** (orada avatar değil "Giriş" var), sıra anlama geçer.
- [ ] **Anlam:** 6. turdan sonra (girişliyse menüden 4 tur sonra), YZ ya da
      sen bir KELİME oturttuğunda o kelimenin üstünde *"Kelimenin üzerine
      tıklarsan anlamı gelir."* — pas/değişimden sonra çıkmaz, bekler.
- [ ] **Zoom:** Sonraki aralıkta sol-alt köşe bloğunun boş karesinin
      üstünde *"Boş kareye çift tık…"*. ⚠ Artık ekran AÇILIRKEN çıkmıyor.
      Daha önce zoom'u denemişsen hiç çıkmaz, sıra hamlelere geçer.
- [ ] **Hamleler:** Tahtanın alt şeridindeki "Hamleler"in ÜSTÜNDE *"Buradan
      tüm hamleleri görebilirsin."*
- [ ] **Torba:** Raf düğmelerinin sağındaki TORBA'nın ÜSTÜNDE *"Dışarıda
      kalan taşlar burada."*
- [ ] **Mesaj (yalnız Canlı oyun):** YZ oyununda HİÇ çıkmaz; bir Canlı
      oyunda "Mesajlaşma"nın üstünde *"Buradan oyunculara mesaj
      gönderebilirsin."* Canlı oyunda anlam balonu çıkmaz (sırası atlanır).
- [ ] **Her balon BİR KEZ:** Çıkmış bir balon yeni oyunda/yeniden açılışta
      bir daha gelmez; oyun erken biterse kalanlar sonraki oyunda, yine 2.
      turdan sonra başlar.
- [ ] **Aynı anda tek balon:** Vergi ödeyen hamlede önce **Sınır İhlali!**
      penceresi; balonlar birbirinin üstüne binmez.
- [ ] **Balon dokunuşu yutmaz:** Balon dururken altındaki düğmeye (Torba,
      Hamleler, avatar) basmak o düğmeyi açar.
- [ ] **Tekrar oynama (Faz 3):** Setup → alttaki **"Yardım"** (footer'ın en sonu; 5 Kasım'dan beri, eski "Nasıl oynanır?" linki) → penceresinin EN
      BAŞINDA **"Tanıtım turunu oyna (1 dk)"**. Bas → tanıtım açılıyor;
      bitir → kapanış butonu **"Kapat"** diyor ve **gerçek oyun BAŞLAMIYOR**,
      Setup'a dönülüyor.
- [ ] **Buton yalnızca Setup'ta:** Aynı pencereyi bir oyun İÇİNDEYKEN
      ("Yardım" linki) ve hesap menüsünden aç — orada bu buton OLMAMALI.
- [ ] **Ölçüm (Faz 5, admin):** Yukarıdaki turdan sonra admin panelinde
      Büyüme > Kullanıcı → **"Tanıtım Turu"** kartına bak: `Otomatik` ve
      `Tekrar` satırları ayrı; başlatan/bitiren sayıları arttı; "ATLA" ile
      çıktıysan satırın altındaki **bırakılan sahne** dökümünde o sahne
      görünüyor. Kartın kendi kontrol listesi (oran/adet ayrımı, boş aralık,
      yalıtım, yetki) admin dosyasında: `docs/testing-admin.md` §9.16.

## 13.7 Oyun sonu kutlaması — ilk galibiyet / ilk puan (12 Eylül 2026)

Karar tablosu `npm run verify-tutorial-script`te kapalı (dokuz vaka); metin
paritesi `tutorial_parity_test.dart`ta. Buradaki maddeler otomatik testin
göremediği şey: **gerçek `wins` sayısı** ve **misafir ↔ üye ayrımı**.

⚠ Girişli dal hesabın GERÇEK geçmişine bakıyor, yani "test için bir kez
daha göster" diye bir yol YOK — denemek için ya hiç kazanmamış bir hesap ya
da yeni bir hesap gerekiyor. Misafir dalını tekrar denemek için:
DevTools → Application → Local Storage → `kelimeki:first-points-celebrated`
anahtarını sil (portta uygulama verisini temizle).

- [ ] **Misafir, ilk puan.** Çıkış yap (ya da gizli sekme) → Yapay Zeka'ya
      karşı bir oyun KAZAN → oyun sonu modalında *"Tebrikler, ilk puanını
      kazandın. Bu puanı kaybetmemek için **hemen giriş yap**"* çıkmalı ve
      koyu/altı çizili parça BUTON olmalı → bas → giriş penceresi açılmalı.
- [ ] **Misafir, ikinci oyun.** Bir oyun daha kazan → kutlama ÇIKMAMALI
      (cihaz bayrağı tüketildi).
- [ ] **Misafir, kaybedilen oyun.** Bayrağı silip bir oyunu KAYBET →
      kutlama çıkmamalı (ölçüt puan, oyun sonu değil).
- [ ] **Girişli, hiç kazanmamış hesap.** Giriş yap → ilk galibiyetinde
      *"Tebrikler, ilk oyununu kazandın!"* çıkmalı; misafir metni (giriş
      çağrısı) ÇIKMAMALI.
- [ ] **Girişli, ikinci galibiyet.** Bir kez daha kazan → kutlama YOK.
- [ ] **Girişli, çevrimdışı.** Uçak modunda bir oyunu kazanıp bitir →
      kutlama ÇIKMAMALI (istatistik okunamıyor; yanlış kutlamaktansa
      susmak). Bağlantı gelince kayıt düşer; bir SONRAKİ galibiyette de
      çıkmaz, çünkü artık ilk galibiyet değil.
- [ ] **Canlı oyun (Arkadaşınla).** Hiç kazanmamış bir hesapla bir Canlı
      oyun kazan → *"Tebrikler, ilk oyununu kazandın!"* çıkmalı. ⚠ Canlı'da
      misafir dalı HİÇ doğmaz (oyun hesap gerektiriyor).
- [ ] **Beraberlik kutlamaz.** İlk oyunu berabere bitiren hesapta kutlama
      çıkmamalı (`wins` beraberliği saymıyor) — sonraki gerçek galibiyette
      çıkmalı.
