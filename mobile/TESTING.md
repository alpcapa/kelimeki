# Kelimeki Mobil — Cihaz Test Kontrol Listesi

Bu dosya, `flutter test`'in **yapısı gereği** kapsayamadığı her şey içindir:
gerçek Supabase (auth/RLS/RPC), gerçek platform kanalları (paylaş sayfası,
dosya sistemi), gerçek derleme ve gerçek cihaz davranışı. Otomatik testler
(409 test) veri katmanını **sahte uçlarla** sınıyor — yani "testler yeşil"
demek "sunucuyla gerçekten konuşuyor" demek DEĞİL. Bir sütun adı ya da RPC
parametresi yanlışsa liste sessizce boş döner ve bunu yalnızca burada
görürsün.

Kök dizindeki `TESTING.md` (web) ile aynı disipline tabidir: **bir ilerleme
kaydı değildir**, her sürüm öncesi baştan koşulabilir.

**"Bu turda nereye kadar geldik?" sorusunun cevabı burada DEĞİL** — o,
tura özgü bir anlık görüntü olduğundan `mobile/CLAUDE.md`'nin **"FAZ A1 —
Cihaz Testi Tur Durumu"** bölümünde duruyor: hangi bölümler koşuldu,
hangileri yarım kaldı, hangi maddeler son düzeltmelerden sonra hiç
koşulmadı. Yeni bir tura başlamadan önce oraya bak.

**Buradan bir bulgu çıktığında düzeltmeye başlamadan önce:** o davranışın
web'deki karşılığını (`src/`) OKU — bu port web'in birebir kopyası, bulgu
neredeyse her zaman "web'de nasıl yapıldığına bakılmadan yazılmış bir
parça" demek. Ayrıntı ve bu kuralın atlanmasının bedeli: `mobile/CLAUDE.md`,
"Sorun Bildirildiğinde İLK ADIM".

**Ön koşullar:**
- Uygulama gerçek anahtarlarla derlenmiş olmalı:
  `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
  Anahtar verilmezse uygulama tamamen offline moda düşer (hesap özellikleri
  gizlenir) — bu listenin çoğu koşulamaz. CI bunları depo sırlarından
  (`SUPABASE_URL`/`SUPABASE_ANON_KEY`) okuyor; sırlar boşken üretilen APK
  yalnızca 0. ve 1. bölümler için kullanılabilir.
- **Anahtarın gerçekten gömüldüğünü ilk açılışta doğrula:** kurulum
  ekranında hesap/giriş girişi görünüyorsa gömülmüştür; görünmüyorsa APK
  offline modda derlenmiş demektir (sırlar eksik ya da yanlış adla
  girilmiş).
- ⚠ **T2 = Google Play'e verilen test hesabı (4 Eylül 2026).** Play
  incelemesi bu hesapla giriş yapıyor, yani **şifresi DEĞİŞTİRİLEMEZ** ve
  şifre sıfırlama gibi maddelerde kullanılamaz. Bu tür testler için T3 seç.
  **Canlıdan okundu (8 Aralık 2026, `profiles`):** test hesapları `kelimekitest2`
  (T2) · `kelimekitest3` (T3) · `kelimekitest4` (T4) · `kelimekitest5` (T5) —
  hepsi VAR (eski not "T5 silindi" diyordu, yanlıştı). T1 ve AlpTEST YOK
  (silinmiş ya da başka adla). Hesap silme/şifre testi için T3/T4/T5; T2 ve
  `Ironman` (admin) HARİÇ.
  ⚠ **`erkantest26` test hesabı DEĞİL, GERÇEK bir kullanıcı** (8 Aralık 2026,
  kullanıcı düzeltmesi: *"Erkantest26 gerçek kullanıcı, ben değilim"*) — şifre,
  silme ya da başka hiçbir testte KULLANMA; 4 Eylül'deki "elde kaldı" listesi
  onu yanlışlıkla test hesabı saymıştı.
- İki test hesabı (ör. T1/T2) ve **aynı hesapla açılmış bir web oturumu**:
  bu listenin en değerli maddeleri web ↔ mobil aynı veriyi görüyor mu diye
  soruyor.
- Web'de zaten oynanmış birkaç biten oyun (geçmiş/istatistik ekranlarının
  boş kalmaması için).

**Neden bu kadar çok "web'den kontrol et" var:** mobil ve web AYNI tabloları
paylaşıyor (`games`, `local_game_saves`, `profiles`, `player_stats`).
Mobilin yazdığını web'in doğru okuması (ve tersi) bu portun temel
sözleşmesi — tek taraflı bakmak bir hatayı gizleyebilir.

---

## 0. Derleme ve ilk açılış

- [ ] **Derleme geçiyor.** GitHub Actions → "Mobil derleme" → en son
      çalıştırma yeşil olmalı (analiz+testler, Android APK, iOS imzasız).
      Port dalına `mobile/**` altında her push otomatik tetikliyor; elle
      çalıştırma (Run workflow) yalnızca dosya main'e girdikten sonra
      Actions sekmesinde belirir.
      Bu, bu ortamda HİÇ koşulmamış olan `pod install`/gradle adımlarının
      ilk gerçek kanıtı — özellikle beş platform eklentisi
      (sqflite, shared_preferences, supabase_flutter, share_plus,
      path_provider) için.
- [ ] **Uygulama ikonu.** Ana ekranda/Appetize'ın uygulama listesinde
      "kelimeki" el yazısı ikonu görünmeli — Flutter'ın varsayılan mavi kuş
      DEĞİL (7 Ağustos 2026'ya kadar bu hiç üretilmemişti, ilk Appetize
      denemesinde fark edildi).
      **Android (8+):** yazı ikonun kutusunu YATAYDA neredeyse doldurmalı,
      etrafında kalın beyaz çerçeve OLMAMALI (2 Ekim 2026'ya kadar ikon
      ortada küçük kalıyordu — Parça 232). Launcher ikon önbelleğini geç
      tazeleyebilir; gerekirse ikonu ana ekrandan kaldırıp yeniden ekle.
- [ ] **Splash ekranı.** Uygulama açılırken kısa bir an beyaz zemin
      üzerinde "kelimeki" logosu görünmeli — siyah ekran ya da mavi kuş
      GÖRÜNMEMELİ. Android'de sistem karanlık modda olsa bile splash beyaz
      kalmalı (uygulamanın kendisi karanlık tema desteklemiyor, bkz.
      mobile/CLAUDE.md "Uygulama İkonu / Splash").
- [ ] **İlk açılış.** Uygulama açılıyor, portre kilitli (yatay tutulan bir
      cihazda bile splash ANINDA dikey kalmalı — `screenOrientation="portrait"`
      native kilidi, bkz. CLAUDE.md), splash sonrası kurulum ekranı geliyor.
      Logo ve yazı tipleri (Space Grotesk/Mono, taşlarda Nunito) doğru —
      sistem yazı tipine düşmüş görünmemeli.
- [ ] **Sözlük yükleniyor.** "Oyunu Başlat" başlangıçta "HAZIRLANIYOR…"
      gösterip birkaç saniye içinde etkinleşmeli (63.905 kelime asset'ten
      bir isolate'te okunuyor).
- [ ] **Sürüm kapısı.** Uygulama açılıyorsa `app_config
      .mobile_min_supported_version` kontrolü geçmiş demektir. (Kapıyı
      test etmek istersen o satırı geçici olarak `99.0.0` yapıp uygulamayı
      yeniden aç: "güncelleme gerekli" ekranı çıkmalı — sonra geri al.)

## 0.4 İlk açılış ekranı — `IntroScreen` (Parça 224; 1 Ekim 2026'dan beri TEK ekran)

Web'in karşılama katmanının İLK EKRANININ porttaki karşılığı (ROADMAP #41
karar 14 — beş slayt kalktı). **Temiz bir kurulum gerekiyor:** uygulamayı
silip yeniden kur — bayrak (`seen_intro`) bir kez yazıldıktan sonra ekran
bir daha ÇIKMAZ.

- [ ] **İlk açılışta Setup'tan ÖNCE tek bir ekran çıkıyor:** logo ·
      `TÜRKÇE KELİME OYUNU` · "Kelimeyi bilmek yetmez. Nereye koyduğun
      kazandırır." · kural cümlesi · 7×5 tahta kesiti · **HEMEN OYNA** ·
      "Ücretsiz · Reklam yok · Üyelik gerekmez" · **NASIL OYNANIR?**.
      Slayt, nokta, DEVAM YOK. kelimeki.com'un telefondaki ilk ekranıyla
      yan yana koy — metinler ve kesit aynı olmalı (mağaza rozetleri
      uygulamada bilerek YOK).
- [ ] **Kesit:** mavi bölge (FA + SAAT) ve kırmızı bölge (AKUSLE) dış
      hatlı, yeşil çerçeve SAAT+A hamlesini sarıyor, sol üstünde yeşil
      **+7** rozeti, sağ üstte koyu "Vergi: puanın 1/3'ü rakibe" etiketi;
      harflerin puanları köşede okunuyor.
- [ ] **Telefonda KAYDIRMADAN sığıyor** ve HEMEN OYNA alt güvenli alanın
      (ev çubuğu) üstünde tam görünüyor — küçük telefonda (SE / Display
      Zoom) da dene; orada sığmazsa ekran kayar ve düğmeye kaydırarak
      ulaşılır (doğru davranış). Uzun telefonda düğme kesitin altında,
      arada boşlukla duruyor (web'deki gibi; ekran 760 pt'den uzunsa alt
      kısım boş kalır).
- [ ] **NASIL OYNANIR? kural penceresini açıyor**, kapatınca aynı ekrana
      dönülüyor.
- [ ] **Üst başlık TÜRKÇE büyük harfle:** `KELİME` — noktasız `I`
      görürsen `trUpper` yerine `toUpperCase()` sızmış demektir.
- [ ] **ATLAMA YOK** — ekranın tek çıkışı HEMEN OYNA.
- [ ] **"HEMEN OYNA" Setup'a düşürüyor** ve ekran **bir daha ASLA
      çıkmıyor** — uygulamayı tamamen kapatıp yeniden aç, doğrudan Setup
      gelmeli. (Bayrak yazılmıyorsa ekran her açılışta çıkar; bu
      maddenin asıl ölçtüğü şey o.)
- [ ] **Setup'ta "Tanıtım" linki YOK** (1 Ekim 2026, 1.1.2 cihaz turu —
      açılış tek sayfa, dönüş yolu bilerek kalktı). Misafirde logo altında
      yalnız "Nasıl oynanır?" var, ortalı.
- [ ] **Setup başlığında ok/geri düğmesi YOK** — bilinçli ayrışma
      (web'de `<` var). Bkz. mobile/CLAUDE.md "Karşılama Katmanı".
- [ ] **Yatay taşma / sarı-siyah şerit yok**, 320-375 pt dar ekranda da.

## 0.5 Web ile yan yana görsel karşılaştırma → `mobile/docs/testing-gorsel-karsilastirma.md`

Görsel parite denetimi (Parça 56 kökenli; çoğu maddesi bir kez ya da görsel
bir değişiklik sonrası koşulur) 1 Eylül 2026'da kendi dosyasına taşındı —
bu dosya uyarı bandına girmişti, kesme noktası içeriğin türü.

## 1. Oyun (offline çekirdek)

Bu bölüm anahtarsız da koşulabilir; sunucuyla ilgisi yok.

- [ ] **2 kişilik oyun.** Kurulum → Oyunu Başlat → köşeden kelime kur →
      OYNA. Puan artmalı, YZ kendi turunu oynamalı. **Kendi hamlenin mesaj
      satırı ("Misafir: +N puan Kelimeler: …") YZ oynamadan ÖNCE en az ~1
      saniye görünür kalmalı** — YZ'nin kendi mesajıyla ANINDA üstüne
      yazması bir regresyon (8 Ağustos 2026'da bulundu: web'in `AI_THINK_MS`
      gecikmesi ilk portta hiç taşınmamıştı, YZ bir sonraki event-loop
      turunda [≈0 ms] oynuyordu — kullanıcı kendi hamlesinin mesajını hiç
      göremiyordu; düzeltme + enjekte edilebilir `aiThinkDelay`, bkz.
      mobile/CLAUDE.md Parça 21).
- [ ] **"Kalan Taşlar" (TORBA) bekleyen taşları rakibe yazmamalı
      (18 Ağustos 2026, Parça 112).** TORBA'ya dokun ve "toplam N taş
      dışarıda" sayısını not al; sonra tahtaya birkaç taş koy ama OYNA'ya
      **basma**, TORBA'yı tekrar aç — sayı **DEĞİŞMEMELİ** (her bekleyen taş
      için 1 artıyorsa hata geri gelmiş). Joker eşi: jokeri bir harfe çevirip
      masaya koy → o harfin sayısı artmamalı. **Asıl değişmez oyun sonunda:**
      torba boşken son hamleni onaylamadan dökümün toplam PUANINI hesapla,
      OYNA'ya bas → bitiş kartında rakibin negatif sayısı birebir aynı olmalı.
      Web'de de aynı oyunu koş — iki taraf aynı sayıyı vermeli.
- [ ] **Bingo bonusu mesajda yazıyor (17 Ağustos 2026).** Rafın 7 taşını
      birden koyup OYNA → mesaj satırında `(Bingo bonusu +25)`. **YZ'nin
      bingo'sunda da yazmalı** (`Yapay Zeka 2 "…" oynadı. +N puan.
      (Bingo bonusu +25)`) — ayrı bir şablon. Canlı oyundaki karşılığı
      bölüm 11'de, orası ÜÇÜNCÜ bir kod yolu (mesaj `online_game_moves`
      satırlarından yeniden üretiliyor). Negatif eş: sıradan bir hamlede
      bu parantez görünmemeli. Web'de AYNI hamleyi yap — metin birebir
      aynı olmalı.
- [ ] **Sağ-alttaki YZ artık ilk hamlede kısıtlı değil (17 Ağustos 2026,
      Parça 109).** 2 kişilik bir oyun aç (YZ her zaman sağ-alt köşededir)
      ve YZ'nin İLK hamlesine bak: kelime, ev karesinden (12,12) SOLA
      ve/veya YUKARI, yani merkeze doğru uzayabilmeli. Eskiden YZ orada
      en fazla 4 taş koyabiliyordu ve neredeyse hep sonuncu bitiriyordu.
      **Bu tek bir oyunda kanıtlanmaz** (rafa bağlı) — birkaç oyun oyna ve
      YZ'nin açılış puanlarının 2 kişilikte (köşe 3) ile 4 kişilikte
      (köşe 0/1/2 de var) belirgin şekilde ayrışMADIĞINA bak. Negatif eş:
      YZ'nin ilk kelimesi HER ZAMAN evden sağa/aşağı gidiyorsa düzeltme
      deploy olmamış demektir (derleme sha'sını kontrol et).
- [ ] **Girişsiz başlatınca uyarı YOK (1 Ekim 2026 — 14 Ağustos'taki uyarı
      KALKTI, ROADMAP #41 karar 4).** ÇIKIŞ yapmış hâlde "OYUNU BAŞLAT" →
      oyun (ya da ilk oyunsa tanıtım) DOĞRUDAN açılır; *"…lütfen giriş
      yapın"* penceresi görünüyorsa derleme bayat (sha'yı kontrol et).
      Aynı turda: misafirin logo altındaki tanıtım paragrafı YOK ("Nasıl
      oynanır? · Tanıtım" satırı duruyor) · zorluk MİSAFİRDE her zaman,
      girişlide yalnız ilk oyunda **Kolay** seçili açılır (girişli + oynamış
      → Normal) ve oyun da öyle kurulur · 4 kişilik Canlı
      oyunu 2 arkadaşla kurarken "4. koltuk Yapay Zeka…, tamam mı?" sorusu
      ÇIKMAZ, davet doğrudan gider ve onay ekranında "4. koltuk Yapay Zeka."
      yazar.
- [ ] **Tahta alt şeridi — "Nasıl Oynanır?" (aynı parça).** Tahtanın
      altında SAĞDA "Nasıl Oynanır?" olmalı; eski `- kelime X2 · -
      kelime X3` açıklaması HİÇBİR yerde görünmemeli. Dokununca kurallar
      açılmalı — hem yerel/YZ hem Canlı oyun ekranında ayrı ayrı dene.
      Yazı stili solundaki "Hamleler" ile birebir aynı olmalı (punto/
      renk/kalınlık) ve soru-işareti ikonu boş kare DEĞİL gerçek bir
      daire+soru işareti olarak çizilmeli.
- [ ] **Güncelleme kendiliğinden geliyor mu (Parça 171)?** → maddeler
      `mobile/docs/testing-bildirimler.md` → bölüm 7'de: Play In-App
      Update YALNIZCA Play'den kurulmuş pakette çalışır, yani buradaki
      (her derlemede koşulan) listeye ait değil.
- [ ] **Şerit KENARLARA yaslı mı (Parça 170)?** "Hamleler · Mesajlaşma"
      şeridin SOL ucunda, "Nasıl Oynanır?" SAĞ ucunda durmalı — ikisi
      ortada kümelenmiş görünüyorsa `Wrap` genişliği doldurmuyor demektir.
      **Web ile yan yana koyarak bak** (aynı oyunu tarayıcıda aç): hata tam
      da böyle bulundu, 30 Ağustos 2026'da bir kullanıcı Android paketiyle
      iPhone'daki web'i karşılaştırıp bildirdi. Widget testi bunu artık
      koruyor, ama gerçek cihazın genişliği testinkinden farklı olabilir.
- [ ] **Sürükle-bırak.** Raftan tahtaya, tahtada taşıma, tahtadan rafa geri
      alma. Hayalet taş parmağın ÜSTÜNDE görünmeli (30px kaldırma).
      **Sürükleme AKICI olmalı — hafif titreme/takılma bir REGRESYONDUR**
      (8 Ağustos 2026'da kullanıcı iPad Safari'de bunu bizzat bildirdi; kök
      sebep `BoardWidget`'ın (169 hücre + territory hesabı) HER pointer
      hareketinde sıfırdan yeniden inşa edilmesiydi — ölçüm: 30 pointer-move
      → 30/30 rebuild, adım başı ~38-40ms; düzeltme sonrası (bu ortamda
      native VM/Skia'da doğrulandı) 0 rebuild — bkz. mobile/CLAUDE.md
      Parça 23). Bu ortamda gerçek cihaz/CanvasKit performansı ÖLÇÜLEMEDİ,
      yalnızca burada cihazda teyit edilebilir — sürüklerken parmağı yavaşça
      tahtanın bir ucundan diğerine gezdir, hayalet taş + kesikli hedef
      çerçevesi pürüzsüz takip etmeli.
- [ ] **Tahtadan rafa sürüklerken hayalet taş board sınırını geçerken
      KAYBOLMAMALI.** Bir taşı tahtaya koy, sonra sürükleyerek rafa geri al
      — parmağını board'un alt kenarından mesaj satırı/rafa doğru
      GEZDİRİRKEN hayalet taş yolun HİÇBİR noktasında görünmez olmamalı,
      rafa varana kadar sürekli görünür kalmalı (8 Ağustos 2026'da
      kullanıcı bunu bizzat bildirdi: "board sınırını geçerken kayboluyor,
      taş rafa dönüyor ama görünmüyor" — kök sebep `_hoverHighlight`'ın
      board dışında çıplak `SizedBox.shrink()` döndürmesiydi, bu da onu
      saran overlay Stack'i 0×0'a küçültüp hayalet taşı kırpıyordu; hem
      native Skia hem gerçek CanvasKit'te (Playwright/Chromium web
      harness) ölçülerek doğrulandı, düzeltildi — bkz. mobile/CLAUDE.md
      Parça 27). Aynı kontrol Canlı oyun ekranında da geçerli
      (`OnlineGameScreen`, birebir aynı düzeltme).
- [ ] **Joker.** Jokeri tahtaya koy → harf seçici açılmalı; konmuş jokere
      tekrar dokun → seçici "Geri Al" seçenekli açılmalı, taş geri
      ALINMAMALI (dokunma ile sürükleme farklı davranır). **Seçici hiçbir
      zaman ekranın altından taşmamalı/kesilmemeli** — tüm harfler (A'dan
      Z'ye) görünür ya da kaydırılarak erişilebilir olmalı; özellikle
      YATAY modda ya da kısa yüksekliğe sahip ekranlarda kontrol et (8
      Ağustos 2026'da bir kullanıcı bunu iPad yatay modda kesik gördü —
      `showModalBottomSheet`'in eksik `isScrollControlled` parametresi
      yüzünden, bkz. mobile/CLAUDE.md Parça 20).
- [ ] **Tahta taşı harf/puan puntosu ekran genişliğine göre değişmeli.**
      Web'deki gibi geniş bir ekranda (tablet/iPad — dikey ya da yatay
      fark etmez, viewport genişliği >631px olduğu sürece) harfler daha
      BÜYÜK, dar bir telefon ekranında daha KÜÇÜK görünmeli — sabit bir
      boyutta KALMAMALI. Aynı cihazı döndürüp (dikey↔yatay) harflerin
      boyutunun da değiştiğini gözle doğrula (8 Ağustos 2026'da kullanıcı
      web/app ekran görüntüsü karşılaştırmasıyla bulundu — iPad'de web
      24px'e kilitlenirken port sabit 20px kullanıyordu; düzeltme + kaynak
      kodun `vw`-tabanlı `clamp()` formülüne bağlanması, bkz.
      mobile/CLAUDE.md Parça 24). Raf taşlarının harfi bundan ETKİLENMEMELİ
      — orada web'de de sabit boyut var.
- [ ] **Taş değiştirme / pas.** İkisi de sırayı ilerletmeli; pas onay
      sorusu çıkmalı — başlık "Pas Geçiyorsun!", gövde "Pas geçmek
      istediğinden emin misin? Sıran diğer oyuncuya geçer." (web ile
      birebir), kabul butonu (PAS GEÇ/OYNA) SOLDA, VAZGEÇ SAĞDA — 8 Ağustos
      2026'da `game_screen.dart`'ta bu metin bayat, buton sırası da (bu
      ekranla Canlı oyun ekranının İKİSİNDE) ters çıkmıştı, bkz.
      mobile/CLAUDE.md Parça 25.
- [ ] **Bölge vergisi.** Rakip bölgesine değen bir hamlede "Sınır İhlali!"
      onayı çıkmalı (kabul butonu solda, VAZGEÇ sağda), kabul edilince
      puan bölünmeli. **Metin VURGULU olmalı (Parça 55):** kazanacağın
      puan yeşil+kalın, her rakibe giden pay kırmızı+kalın, rakibin adı
      yalnızca kalın (renksiz) — düz tek renk metinse regresyon.
- [ ] **Kelime anlamı.** Tahtadaki ONAYLANMIŞ (Oyna ile kesinleşmiş) bir
      taşa dokun → o hücreden geçen yatay/dikey kelimelerin anlam modalı
      (yerel SQLite asset'ten) açılmalı — tetikleyici Hamle Geçmişi
      DEĞİL, doğrudan tahta (`game_screen.dart` `_handleCellTap`'in ilk
      dalı; web'de de aynı — `MoveHistoryModal.tsx`'te hiçbir anlam
      tetikleyicisi yok, tetikleyici `App.tsx`'in `handleCellClick`'i).
- [ ] **Oyun bitince "TEKRAR OYNA" (Parça 60).** Bir YZ oyununu sonuna
      kadar bitir: buton "TEKRAR OYNA" olmalı ("YENİ OYUN AÇ" DEĞİL). Dokun →
      onay ("… kişilik, Yapay Zeka'ya karşı yeni bir oyun başlatılacak. Emin
      misin?"). VAZGEÇ hiçbir şey yapmamalı; onayla → Setup'a UĞRAMADAN aynı
      kadroyla taze bir oyun açılmalı (skorlar 0, buton yine OYNA).
- [ ] **İki oyun ART ARDA — kayıt kaybı regresyonu (Parça 60).** Yukarıdaki
      akışla aynı ekranda İKİ oyunu üst üste bitir (aradan Setup'a çıkma).
      Skor Kartı → "Tüm Oyunlarım"da **İKİSİ de** görünmeli ve k-lig puanı
      ikisini de saymalı. Yalnızca ilki görünüyorsa kayıt bayrağı yeni
      oyunda sıfırlanmıyor demektir.
- [ ] **Oyun sonu.** Torba+raf bitince sonuç ekranı; sıralama ve kalan taş
      düşümü doğru. **GameOver modalı web'deki gibi küçük/kare bir kart
      olmalı** — sabit ~360px genişlik, hiçbir bottom "KAPAT" düğmesi
      YOK, tek kapatma yolu sağ üstteki ✕ (8 Ağustos 2026'da bir kullanıcı
      cihazda bunun geniş bir Dialog olarak ve altta metin bir "KAPAT"
      düğmesiyle render olduğunu bildirdi — modal ortak `KModal` kabuğuna
      taşınmadan kendi ham `Dialog`'unu kuruyordu, bkz. mobile/CLAUDE.md
      Parça 26).
- [ ] **Oyun sonu kartında k-lig sütunu + kırpılan ad (Parça 120).**
      Başlıklar soldan sağa **KALAN · TOPLAM · k-lig**; kazananın k-lig
      hücresi **+2**, 2 kişilikte ikinci **-**. Teslim olan satırda **-2**
      k-lig sütununda olmalı (KALAN'da DEĞİL). 4 kişilik bir oyunda
      "Yapay Zeka 1" gibi uzun adlar satırı sarmadan `…` ile kırpılmalı,
      kart hiçbir genişlikte taşmamalı; alttaki hamle sayısı etiketin
      yanında/ortalı olmalı. Ayrıca **üç sütunun sayısı da kolonun SAĞINA
      yapışık** olmalı: k-lig'in `-` gösterdiği ve skorun 2 haneli olduğu bir
      satırda skor ORTALI durmamalı (21 Ağustos düzeltmesi). **Web ile yan
      yana bak** — sayılar iki tarafta ELLE senkron; başlıkların harf aralığı
      da (0.225) aynı olmalı, port eskiden 0.5 kullanıp daha genişti.
- [ ] **Oyun sonu butonu BÜYÜR (Parça 50).** Oyun bitince raf satırındaki
      mavi buton "YENİ OYUN AÇ" olmalı: **tek satır** ve OYNA'dan belirgin
      **daha büyük punto** (web `text-[15px]` ↔ OYNA `text-[12px]`); raf
      buna göre daralır, özellikle rafta 1-2 taş kalınca buton dikkat
      çekici olur. İki satıra bölünmüş küçük bir "YENİ / OYUN" görüyorsan
      parite bozulmuş demektir. Canlı oyunda karşılığı "CANLI LİSTESİ",
      aynı kural.
- [ ] **Kalan Taşlar dökümü küçük kalmalı (Parça 50).** TORBA'ya dokun →
      açılan kart web'deki gibi **~360px** olmalı, taşlar küçük ve 5
      sütun; iPad'de kart ekrana yayılıp taşlar devleşiyorsa parite
      bozulmuş demektir. Başlık **"KALAN TAŞLAR"** (büyük harf).
- [ ] **TORBA sayacı ayrı stilli.** Alt buton satırındaki "TORBA N"
      etiketinde YALNIZCA sayı (N) daha büyük punto + mavi (`#2563EB`)
      olmalı, "TORBA" kelimesi düğmenin normal (siyah/beyaz, duruma göre)
      rengini korumalı — ikisi aynı renk/puntoda görünüyorsa web
      paritesi bozulmuş demektir (8 Ağustos 2026'da kullanıcı bildirdi,
      bkz. mobile/CLAUDE.md Parça 26). Hem yerel/YZ oyun ekranında hem
      Canlı oyun ekranında kontrol et — ikisi de aynı düğmeyi kullanıyor.
- [ ] **Kalıcılık.** Oyun ortasında uygulamayı TAMAMEN kapat, yeniden aç →
      "Devam Eden Oyun" satırı görünmeli, dokununca aynı tahta/raf/tur ile
      devam etmeli. **Avatar şeridi web ile aynı görünmeli** — misafirin
      "?" avatarı ve YZ koltuklarının robot avatarı ikisi de MAVİ zeminde
      olmalı (gri/nötr DEĞİL), YZ robotu gerçek 🤖 emoji olmalı (kutu/farklı
      bir ikon DEĞİL) — kelimeki.com'daki aynı satırla yan yana karşılaştır
      (8 Ağustos 2026'da bir kullanıcı iki ekran görüntüsünü kıyaslayınca
      bulundu, bkz. mobile/CLAUDE.md Parça 22). **GitHub Pages web test
      derlemesinde robot emoji BOŞ/soluk bir daire olarak görünürse bu
      muhtemelen bir kod hatası DEĞİL** — Flutter Web/CanvasKit renkli
      emoji'yi çalışma anında `fonts.gstatic.com`'dan çekiyor, bu istek
      yavaş/kesintili olursa emoji hiç çizilmiyor (9 Ağustos 2026'da
      ölçülerek doğrulandı, bkz. mobile/CLAUDE.md Parça 29) — gerçek
      native build (TestFlight/Appetize) bu ağ bağımlılığını hiç
      taşımaz, kesin doğrulama orada yapılmalı.

## 1.8 Setup ana sayfası — dört kart (Parça 269, 12 Aralık 2026, 1.1.9)

- [ ] **Ana sayfa HEP açılır** (girişliyken de; eskisi gibi Arkadaş
      sekmesine atlamaz). Sırayla: logo · "KELİMEKİ OYNA" çizgili başlık ·
      YAPAY ZEKAYA KARŞI (🤖) · ARKADAŞINLA CANLI (👫; yeşil ▶) ·
      "YA DA BİR MİNİ OYUN DENE" · Hamle Avı · Kelime Avı. Dört kartın
      BAŞLIKLARI aynı x'te (emoji kapları eşit). iPhone'da 👫 kadın + erkek
      çiziyor mu (🧑‍🤝‍🧑 aynı cinsiyetten iki kişiydi, bu yüzden değişti).
- [ ] Yapay Zeka kartı → form/devam eden oyunlar ekranı, başlık ortalı ve
      çizgili, logonun altında "← Geri"; Geri ana sayfaya döner. Alt akışlar
      (OYUNU BAŞLAT, devam eden oyun, "Neden Ücretsiz Üye Olmalıyım?")
      eskisi gibi.
- [ ] Rozetler: devam eden YZ oyunu sayısı YZ kartında, bekleyen
      davet/sıra/bitmiş-görülmemiş Arkadaş kartında (kartın sağ üst köşesi).
- [ ] **Misafir** Arkadaş kartı → alt pencere, düğme **"Şimdi değil"** (ana
      sayfada bırakır); GİRİŞ YAP/ÜYE OL → giriş bitince Arkadaş ekranı açılır.
- [ ] Footer: üstünde boşluk, Paylaş · Yardım web ile aynı görünüm.
- [ ] YZ seviye hitapları: Kolay "Karşımda o kadar zor bir rakip…", Normal
      "Ortalama bir oyuncuyum…", Zor "İyi oyuncuyum, genelde kazanırım…".
- [ ] Küçük ekran (375 pt) + büyük yazı: kartlar sarmıyor/taşmıyor.

## 1.9 Tanıtım — ilk oyun ("Oynayarak öğren", Onboarding Faz 4, 7 Eylül 2026)

Web'in `TESTING.md` §13.5'inin port eşi. Senaryo (koordinat/kelime/puan)
`tutorial_script_test.dart` ile, web ↔ port metin/sayı paritesi
`tutorial_parity_test.dart` ile, ekranın uçtan uca koşumu
`tutorial_game_test.dart` ile kapalı. Buradaki maddeler otomatik testin
göremediği şeyler: SÜRE, okunabilirlik ve gerçek parmak. **Uygulama verisi
silinmiş** (tertemiz kurulum) bir cihazla koş.

- [ ] **Kendiliğinden açılıyor:** Hiç oyun oynanmamış cihazda misafir olarak
      "OYUNU BAŞLAT" → (1 Eki 2026'dan beri giriş uyarısı da açılış
      penceresi de yok) doğrudan tanıtım EKRANI ("TANITIM · 1/4"). Setup
      teşhis satırındaki `Derleme` sha'sı bu PR'ın merge commit'iyle
      eşleşmeli — eşleşmiyorsa paket bayat.
- [ ] **Üyeden misafire geçen cihaz tanıtıma DÜŞMEZ (2 Ekim 2026, 1.1.3):**
      eski bir hesapla giriş yap, bir YZ oyunu başlat (tanıtım açılmaz) →
      çıkış yap → misafir olarak "OYUNU BAŞLAT" → tanıtım AÇILMAMALI,
      doğrudan oyun. 1.1.2'de açılıyordu (vaka: `docs/decisions/onboarding.md`).
      Aynısı yalnızca bir Canlı oyun açıp çıkan üye için de.
- [ ] **Kapanış penceresi (1 Ekim 2026, ROADMAP #41 karar 6):** yeşil onay
      mührü + "TANITIM TAMAM · 4/4", "Hazırsın!", SEN 80 / RAKİP 48 kutuları,
      gri şeritte "SIRADAKİ: YAPAY ZEKA · KOLAY · 2 KİŞİ" (Setup'taki seçim —
      4 KİŞİ / ZOR seçip dene) ve turuncu "GERÇEK OYUNA BAŞLA". Tekrar turunda
      ("Nasıl oynanır?" → "Tanıtım turunu oyna") SIRADAKİ satırı yok, düğme
      "KAPAT". Dar ekranda (Display Zoom) kart kesilmemeli.
- [ ] **Süre:** Kronometreyle — dört sahne + kapanış **60-90 sn**.
- [ ] **Taş raftan geliyor:** Boş kareye dokunmak TEK BAŞINA taş getirmiyor.
      Vurgulu harfe dokunup kareye dokunmak koyuyor; harfi kareye
      **sürüklemek** de koyuyor (parmağın 30 px üstünde, hafif büyük).
- [ ] **Raf vurgusu doğru taşta:** Sahnenin harfleri rafta yan yana, mavi
      nabızlı halkayla; ilk vurgulu taş her zaman SIRADAKİ harf (özellikle
      3. sahnede rafta iki "A" varken). Halka taşları kaydırmıyor.
- [ ] **Balonlar ORTALI ve yerinde (7 Eylül 2026 akşamı düzeltildi):** hiçbir
      balonun yazısı tahtanın sol kenarına YAPIŞIK değil. Özellikle rakip
      oynadıktan sonra çıkan "Rakip hamlesini yaptı" balonu — 1. sahnede
      rakip sağ kenarda (sütun 12) oynuyor, balon SAĞ yarıda ve ok balonun
      altında olmalı. 3. ve 4. sahnenin balonları ortada.
- [ ] **Üç balon TEK ölçüde:** tanıtım balonu, gerçek oyundaki zoom ipucu
      ("Boş kareye… çift tıklama") ve "Buradan başla" aynı büyüklükte
      okunuyor (7 Eylül 2026 akşamı, ikinci tur). ⚠ **Zoom ipucu artık yalnızca
      4 saniye duruyor** (16 Eylül 2026) ve 1 Ekim 2026'dan beri açılışta
      değil, eğitim balonu sırasında (anlamdan sonra) BİR KEZ çıkıyor —
      kaçırırsan uygulamayı silip yeniden kur.
- [ ] **OYNA balonunun oku BUTONU gösteriyor:** hamle tamamlanınca çıkan
      "Hamleni tamamlamak için OYNA'ya bas" balonunun kuyruğu rafın
      ortasını değil OYNA butonunu işaret ediyor.
- [ ] **Balon mesaj şeridini örtmüyor:** taşları dizerken hem "Şimdi …
      kelimesini taşı" balonu hem altındaki mesaj şeridi ("Harfi raftan al,
      işaretli kareye koy.") AYNI ANDA okunabiliyor; balon şeridin üstünde
      duruyor (7 Eylül 2026 akşamı, dördüncü tur).
- [ ] **Punto ve satır kırılması:** balon yazısı eskisinden belirgin BÜYÜK;
      uzun cümleler ("Sarı bölge içinde…", "Hamleni tamamlamak için…") tek
      satırda ekranı baştan başa kesmiyor, İKİ satıra kırılıyor. Balon yine
      de hedef kesikli kareleri ÖRTMÜYOR.
- [ ] **Aynı anda TEK balon:** dersin cümlesi (tahtada) → hamle tamamlanınca
      KAYBOLUYOR, yerini "Hamleni tamamlamak için OYNA'ya bas" alıyor ·
      "Şimdi … kelimesini taşı" (rafın üstünde) · rakip oynadıktan sonra
      "Rakip hamlesini yaptı" ~2 sn · "Buradan başla" balonu HİÇ çıkmıyor ·
      zoom balonu da çıkmıyor (tanıtımda zoom yok).
- [ ] **Balon okunabiliyor VE hedefi örtmüyor:** dört sahnenin balonu
      tahtanın içinde, sistem yazı ölçeği en büyükken kırpılmıyor, "şuraya
      koy" denen kesikli kareler balonun altında KALMIYOR (2. sahnede balon
      ÜZENGİ'nin altında, kuyruk yukarı).
- [ ] **Ray gerçekten yönlendiriyor:** işaretsiz kareye dokunmak SESSİZ;
      vurgusuz taşa dokunmak seçmiyor; konan taşa dokunmak geri alıyor ve
      kare yeniden işaretleniyor; yanlış kareye sürüklenen taş rafa dönüyor.
- [ ] **Rakip oynuyor:** her hamleden sonra kırmızı taşlar tek tek
      diziliyor (260 ms), skor artıyor, tahta o sırada dokunuşa kapalı.
- [ ] **Sayılar doğru:** 3. sahnede "6 × 2 = 12 puan!", 4. sahnede OYNA →
      "Sınır İhlali!" penceresinde 58 ve 19 + tek satırlık açıklama;
      "VAZGEÇ" tahtayı bozmuyor, tekrar OYNA çalışıyor.
- [ ] **Sürükleme hissi gerçek oyunla AYNI:** aynı jesti ardından açılan
      gerçek oyunda tekrarla — eşik/kaldırma/ölçek farkı hissedilmemeli
      (üçü de `drag_feel.dart`tan).
- [ ] **Atla:** herhangi bir sahnede "ATLA →" (ya da başlıktaki logo)
      gerçek oyunu açıyor; uygulamayı kapatıp aç, yeni oyun → tanıtım
      TEKRAR açılmıyor ("bir kere", işaret açılırken konuyor).
- [ ] **Mevcut oyuncuya ÇIKMIYOR (kapının asıl işi):** daha önce oynamış
      gerçek bir hesapla gir (hesap 7 Eylül 2026'dan eski) ve yeni YZ
      oyunu başlat — tanıtım AÇILMAMALI, tertemiz cihazda bile. Devam eden
      yerel/bulut oyunu olan misafir/hesap için de aynı.
- [ ] **Yardım tanıtımı yemiyor:** tertemiz kurulumda önce Setup'taki
      "Nasıl oynanır?"ı aç-kapat, SONRA oyunu başlat — tanıtım yine açılmalı.
- [ ] **Yalıtım — en önemlisi:** tanıtımı bitir, gerçek oyunu OYNAMADAN
      Setup'a dön (logo). "Devam Eden Oyun" kartı ÇIKMAMALI; hesap
      menüsünde/istatistiklerde tanıtım bir oyun olarak GÖRÜNMEMELİ; k-lig
      puanı değişmemeli; admin hunisinde "Başlayan" sayısı tanıtımla
      artmamalı (`game_starts` ancak gerçek oyun açılınca). Girişli hesapla
      da tekrarla — `local_game_saves`e tanıtımdan satır düşmemeli.
- [ ] **Yarıda çıkış:** tanıtımın ortasında uygulamayı kapat, yeniden aç —
      kayıt/ceza izi yok, Setup normal açılıyor, tanıtım tekrar çıkmıyor.

## 1.9.1 Tanıtımın devamı — ipuçları ve tekrar oynama (Onboarding Faz 2·3, 8 Eylül 2026)

Web'in `TESTING.md` §13.6'sının port eşi. Karar tabloları
`tutorial_script_test.dart` (ipucu sırası/tavanı) ve
`tutorial_parity_test.dart` (metin/sıra web ile birebir) ile kapalı;
buradakiler ekranın gerçek bir oyundaki hâli.

- [ ] **Eğitim balonu SIRASI (1 Ekim 2026, 1.1.2 cihaz turu):** web
      `TESTING.md` §13.6'daki maddelerin AYNISI — menü (yalnız girişli,
      avatarın altında) → anlam (kelimenin üstünde, 6. turdan önce değil) →
      zoom (sol-alt boş kare; artık açılışta ÇIKMAZ) → hamleler (alt şerit) →
      torba (TORBA düğmesinin üstünde) → mesaj (yalnız Canlı oyunda). Her biri
      bir kez, ilki 2. turdan sonra, sonrakiler 4'er tur arayla; metinler
      webdekiyle BİREBİR.
- [ ] **Balon kırpılmıyor ve dokunuşu yutmuyor:** Hamleler balonu tahta
      kartının üstüne, menü balonu başlığın altına taşabiliyor (overlay'de
      çiziliyor); balon dururken altındaki düğme çalışıyor.
- [ ] **iPad / dar telefon:** torba ve menü balonları ekranın kenarından
      taşmıyor (sağa yaslı açılıyorlar).
- [ ] **Tekrar oynama:** Setup → alttaki **"Yardım"** (footer'ın en sonu; eski "Nasıl oynanır?" linki 5 Kasım'da buraya taşındı) → pencerenin EN BAŞINDA
      **"Tanıtım turunu oyna (1 dk)"**. Bas → tanıtım açılıyor; bitir →
      kapanış butonu **"KAPAT"** ve gerçek oyun BAŞLAMIYOR, Setup'a dönüyor.
- [ ] **Buton yalnızca Setup'ta:** Oyun içindeki "Yardım" ve hesap
      menüsünden açılan aynı pencerede bu buton OLMAMALI.
- [ ] **Ölçüm (Faz 5):** Turdan sonra admin panelinde "Tanıtım Turu"
      kartında `platform` ayrımı olmadan da olsa sayılar artmalı (portun
      satırları `anon_id` taşımaz, yani ADET'te sayılır, BENZERSİZ
      CİHAZ'da sayılmaz — bu beklenen).

## 2. Hesap (auth)

- [ ] **Hesap menüsünün görünümü web'le birebir (9 Ağustos 2026, Parça 30).**
      Girişliyken avatara dokun: isim/k-lig başlığının HEMEN ALTINDA (yani
      "Arkadaşlar"ın ÜSTÜNDE) ince bir yatay çizgi olmalı — web'in
      `border-b`si. Satırlar (Arkadaşlar/Skor Kartı/Nasıl Oynanır?/Hesap
      Ayarları) web kadar sık/kompakt görünmeli, hiçbiri iki satıra
      sarmamalı ("Nasıl Oynanır?"/"Hesap Ayarları" özellikle kontrol et —
      emoji glyph'i satırı taşırıp ikiye bölebiliyordu). Çıkış Yap'ın
      üstündeki çizgi de ince bir kenar çizgisi olmalı, 16px'lik AYRI bir
      boş satır DEĞİL. Menünün en üstünde (başlığın üstünde)/en altında
      (Çıkış Yap'ın altında) görünmez bir boşluk OLMAMALI — kelimeki.com'da
      aynı hesabın menüsüyle yan yana karşılaştır. **Avatara UZUN BASINCA
      hiçbir ipucu balonu çıkmamalı (9 Ağustos 2026, Parça 41 — kullanıcı
      isteğiyle kaldırıldı):** ne Türkçe "Hesap menüsü" ne İngilizce
      "Show menu"; İngilizcesi çıkıyorsa `tooltip: ''` yerine parametre
      tamamen silinmiş demektir (Flutter o durumda kendi varsayılanına
      düşüyor).
- [ ] **Avatarın vurgusu YUVARLAK (13 Ağustos 2026, Parça 81).** Avatarın
      üzerine trackpad/fare ile gel ve ayrıca bas: beliren gri vurgu
      avatarın dairesini izlemeli — yuvarlak avatarın DIŞINDA kare köşeler
      GÖRÜNMEMELİ. (Kök sebep: `PopupMenuButton`'ın `borderRadius`
      varsayılanı yok, null bırakılınca ink dikdörtgen boyanıyordu;
      ölçülen fark basılıyken daire dışında 120 → 0 piksel.) Web'de bu
      butonun hiç zemin vurgusu yok, yalnızca basınca hafif küçülüyor —
      portta dairesel bir vurgu OLMASI bilinçli bir fark, kare köşe ise
      hata.
- [ ] **Tek standart Setup (1 Ekim 2026, ROADMAP #41).** Başlık "KİME
      KARŞI", sekmeler "YAPAY ZEKA · ARKADAŞINLA", sayı butonları "2 KİŞİ ·
      4 KİŞİ"; altında koltuk listesi YOK, tek satır özet ("Sen ve 1 yapay
      zeka…" / "Sen ve 3 yapay zeka…"). Turuncu `OYUNU BAŞLAT` zorluğun
      HEMEN altında, sayfayla birlikte kayar (artık altta yapışık çubuk
      YOK); misafirde üyelik kutusu düğmenin ALTINDA. ⚠ iPhone'da **Display
      Zoom açıkken** de düğme kaydırmadan görünmeli (otomatik kapı 375/393 pt
      × 1,0/1,3'ü ölçüyor). Girişli kullanıcıda liste görünümünün üstünde
      turuncu "YENİ OYUN BAŞLAT"; formda `OYUNU BAŞLAT` yanında `VAZGEÇ`.
- [ ] **Girişsiz "Arkadaşınla" penceresi (1 Ekim 2026, ROADMAP #41).**
      Çıkış yapmış hâlde Setup → "ARKADAŞINLA": alttan *"Arkadaşınla oynamak
      için giriş yap"* penceresi açılmalı. "YAPAY ZEKAYLA DEVAM ET" de, zemine
      dokunmak da, aşağı sürüklemek de pencereyi kapatıp **Yapay Zeka**
      sekmesine döndürmeli. "ÜYE OL" kayıt formunu, "GİRİŞ YAP" giriş formunu
      açmalı; o formu kapatınca alt pencere geri gelmeli; giriş yapınca canlı
      liste görünmeli. Girişliyken listenin üstünde turuncu "YENİ OYUN
      BAŞLAT".
- [ ] **Canlı oyun formu (1 Ekim 2026, ROADMAP #41).** Arkadaşınla → "YENİ
      OYUN BAŞLAT":
      - **1. koltuk SENSİN (2 Ekim 2026, 1.1.3):** camgöbeği kart, avatarın,
        adın, soluk "1", ✕ YOK. Başlık "OYUNCULAR" (4 kişide "· n/4").
        2 kişide altında tek koltuk *"Aşağıdan bir arkadaşını seç"*; arkadaş
        seçince KIRMIZI zemin, adı, soluk "2"; ✕ boşaltır. 4 kişide 2×2:
        üstte 1-2, altta 3-4 (kırmızı/yeşil/mor); boşlar "Boş", 2 arkadaşla
        4. koltuk "Yapay Zeka". Boş koltuğa dokunmak listeye kaydırmalı,
        klavye AÇILMAMALI.
      - **Numaralar her durumda HİZALI, isim numaraya BİNMEZ:** uzun isimli
        bir arkadaş seç → isim numaradan önce "…" ile kesilmeli; aynı
        sütundaki numaralar (sen · arkadaş · boş · Yapay Zeka) aynı hizada.
      - **Koltuk numarası iki platformda AYNI yerde (2 Eki 2026, 1.1.3):**
        numaralar kartın DİKEY ORTASINDA (iPhone ile Android yan yana;
        1.1.2'de iPhone'da alta yapışıktı). En büyük yazı boyutunda da
        büyümemeli.
      - "HIZLI SEÇ" / "SIK OYNADIKLARIN" şeridi (en az 2 arkadaşın varsa):
        en çok oynadığın kişi solda; dokununca seçilmeli, halkası koltuğun
        renginde. Arama kutusuna yazınca şerit kaybolmalı.
      - "+ ARKADAŞINI DAVET ET" doğrudan paylaşım sayfasını açmalı (WhatsApp
        orada); iPad'de sayfa düğmenin yanından açılmalı ve asılı kalmamalı.
      - Liste kaydırılabiliyorsa sağda kaydırma çubuğu HEP görünmeli.
      - "Tüm oyuncular →": arkadaş olmayanlarda EKLE → İSTEK GİTTİ; sana
        istek atmış birinde KABUL ET → satır kutucuklu olmalı ve seçilebilmeli.
        Arkadaş olmayanın adına dokununca skor kartı açılmalı.
      - Gönderince "Davetin gönderildi" + "OYUNLARIMA GİT".
- [ ] **Misafir üyelik kutusu.** Setup ekranını misafir (girişsiz) olarak
      aç — hem boş kurulum formunun altında hem (bir oyun yarıda bırakılıp
      "Devam Eden Oyun" görünümüne düşünce) o görünümün altında "Neden
      Ücretsiz Üye Olmalıyım?" kutusu görünmeli: 6 madde (yeşil ✓ ikonlu,
      web'le birebir aynı sıra/metin) + "GİRİŞ YAP / KAYIT OL" butonu.
      Butona dokununca giriş/kayıt modalı açılmalı. Giriş yapılmışken bu
      kutu hiçbir yerde görünmemeli.
- [ ] **Kayıt.** Yeni bir e-postayla kayıt ol. Takma isim alanı boşluk
      kabul etmemeli; kullanılan bir takma isim yazınca "Bu takma isim
      kullanımda." uyarısı çıkmalı ("✓ Kullanılabilir" satırının yanında
      onay ikonu görünmeli — ✓ karakteri gömülü yazı tiplerinde yok, ikon
      kullanılıyor).
- [ ] **Profil gerçekten kuruldu.** Kayıt sonrası web'e AYNI hesapla gir:
      Hesap Ayarları'nda ad/soyad/takma isim/cinsiyet/doğum tarihi dolu
      olmalı. (Bunları `handle_new_user` trigger'ı yazıyor — mobilin
      metadata'yı doğru gönderdiğinin tek kanıtı bu.)
- [ ] **Pazarlama onayı.** Kayıtta işaretlediysen web'de Hesap
      Ayarları'ndaki kutu işaretli ve altında kabul tarihi görünmeli.
- [ ] **Giriş/çıkış.** Çıkış yapınca hesap özellikleri gizlenmeli; tekrar
      giriş yapınca geri gelmeli.
- [ ] **Oturum kalıcılığı.** Uygulamayı tamamen kapatıp aç — hâlâ girişli
      olmalı (token yenileme `supabase_flutter`'ın kendi deposunda).
- [ ] **Yanlış şifre.** Türkçe hata mesajı gelmeli, ham İngilizce
      ("Invalid login credentials") DEĞİL.
- [ ] **Kullanım Koşulları / Gizlilik.** Kayıt formundaki linkler açılmalı,
      metin web'dekiyle aynı olmalı.
- [ ] **Şifre sıfırlama — ÖN KOŞUL (tek seferlik el işi):** Supabase
      Dashboard → Authentication → URL Configuration → Redirect URLs
      listesine `kelimeki://reset` eklenmiş olmalı. Eklenmeden test etme:
      GoTrue izinsiz redirect'i sessizce Site URL'e (web'e) düşürür,
      bağlantı uygulamayı hiç açmaz — bu bir uygulama hatası DEĞİLDİR.
      **Aşağıdaki üç madde (sıcak/soğuk başlangıç, süresi geçmiş bağlantı)
      GitHub Pages web test ortamından (`alpcapa.github.io`) TEST
      EDİLEMEZ** (9 Ağustos 2026'da denenip doğrulandı) — `kelimeki://`
      özel URL şeması yalnızca GERÇEK kurulu bir native uygulama varken
      (TestFlight ya da Appetize.io'ya yüklenmiş bir `.ipa`/`.apk`)
      işletim sistemi tarafından yakalanabilir; düz bir web sayfası bunu
      hiçbir zaman intercept edemez. Web test ortamında bağlantıya
      dokununca "Safari cannot open the page because the address is
      invalid" görülür (sıcak/soğuk başlangıç için beklenen, bir hata
      DEĞİL) — süresi geçmiş bağlantıda ise Supabase sessizce web'in
      kendi (kelimeki.com) fallback'ine düşer, bu da web'in KENDİ
      davranışıdır, mobil uygulamanın değil. Bu üçü FAZ B'de (TestFlight/
      Appetize) gerçek bir kurulu uygulamayla koşulmalı — bkz.
      mobile/CLAUDE.md Parça 28.
- [ ] **Şifre sıfırlama — sıcak başlangıç.** Giriş penceresi → "Şifremi
      unuttum" → e-posta gir → "BAĞLANTI GÖNDER" → altın renkli "Şifre
      sıfırlama bağlantısı e-postana gönderildi." çıkmalı. Uygulama AÇIKKEN
      e-postadaki bağlantıya dokun: uygulama öne gelmeli ve her şeyin
      önünde "Yeni Şifre Belirle" penceresi açılmalı. Yeni şifreyi belirle
      → "Şifren başarıyla değiştirildi." → KAPAT → girişli olarak devam
      (recovery oturumu zaten açık). Eski şifreyle giriş artık reddedilmeli,
      yenisiyle çalışmalı.
- [ ] **Şifre sıfırlama — soğuk başlangıç.** Uygulamayı tamamen kapat,
      bağlantıya e-postadan dokun: uygulama açılıp aynı pencere gelmeli
      (PKCE code takası ilk URI'de de çalışıyor olmalı). ÖNEMLİ: bağlantıya
      sıfırlamayı İSTEYEN CİHAZDA dokunulmalı — PKCE verifier o cihazda
      saklı; başka cihazda açılırsa takas başarısız olur, bu beklenen
      davranıştır.
- [ ] **Süresi geçmiş bağlantı.** Eski bir sıfırlama e-postasındaki
      bağlantıya dokun: uygulama normal açılmalı ve KİLİTLENMEMELİ —
      sıfırlama penceresi ÇIKMAZ, görünür bir hata da yok (dönüş linki
      `error` parametresi taşır, supabase_flutter bunu akışa hata olarak
      verir, dinleyici yalnızca loglar; web de aynı durumda sessizce ana
      sayfaya düşüyor — bilinçli parite, ayrı bir hata ekranı eklenmedi).
      Kullanıcı yeni bir bağlantı isteyerek devam eder.
- [ ] **Web etkilenmedi.** Web'deki "Şifremi unuttum" akışı aynen çalışmalı
      (web `redirectTo` olarak kendi origin'ini göndermeye devam ediyor —
      mobil değişikliği yalnızca mobilin kendi isteğini etkiler).

## 3. Bulut kayıtları (web ↔ mobil aynı oyun)

Bu bölüm portun en kritik sözleşmesi: **aynı `local_game_saves` tablosu**.

- [ ] **Mobilde başla → webde sürdür.** Girişliyken mobilde bir YZ oyunu
      başlat, birkaç hamle yap, logoya basıp Setup'a dön. Web'de "Yapay
      Zeka ile" sekmesinde AYNI oyun "Devam Eden Oyunlar"da görünmeli ve
      aynı tahtayla açılmalı.
- [ ] **Webde başla → mobilde sürdür.** Tersi de çalışmalı.
- [ ] **Çoklu oyun.** Girişli kullanıcı aynı anda birden fazla YZ oyunu
      açabilmeli; liste hepsini göstermeli.
- [ ] **Hiç oynanmamış oyun iz bırakmamalı.** Yeni oyun aç, HİÇ hamle
      yapmadan logoya bas → listede kalmamalı (web'in `turnCount<2`
      kuralı). Sekme değiştirip geri dönünce de görünmemeli.
- [ ] **Misafir kaydının taşınması.** Çıkış yap, misafirken bir oyun
      başlat, birkaç hamle yap, Setup'a dön. Sonra giriş yap → oyun
      "Devam Eden Oyunlar"a taşınmalı ve **1. oyuncunun adı hesap adın**
      olmalı ("Misafir" DEĞİL).
- [ ] **Avatar şeridi.** Devam eden oyun satırında insan koltuğu senin
      avatarın/baş harflerin (fotoğraf yoksa MAVİ zeminde), YZ koltukları
      gerçek 🤖 emoji olmalı (Material ikonu/kutu DEĞİL); misafirken insan
      koltuğu MAVİ zeminde "?" olmalı (bkz. Bölüm 1'deki aynı kontrol).
- [ ] **Fotoğraflı avatarın çerçevesi HER YÖNDE eşit (9 Ağustos 2026,
      Parça 34).** Profil fotoğrafı olan bir avatara (hesap menüsü, Skor
      Kartı, oyun geçmişi…) yakından bak: ince gri çerçeve çepeçevre
      KESİNTİSİZ olmalı. Çerçevenin yalnızca üst/alt/sağ/sol'da görünüp
      köşegenlerde kaybolması (avatarın "dört kenarı düz" görünmesine yol
      açan eski hata) TEKRARLAMAMALI.
- [ ] **"Yükleniyor…" hiçbir koşulda TAKILI KALMAMALI (13 Ağustos 2026,
      Parça 75).** Girişliyken "Yapay Zeka ile" sekmesine geç: liste ya
      oyunlarını ya da "Devam eden bir Yapay Zeka oyunun yok." göstermeli.
      Kalıcı spinner bir yükleme yavaşlığı DEĞİL, senkronun bir adımının
      sessizce patladığı anlamına gelir — o durumda Setup'ın en altındaki
      teşhis satırını (`depo ok` / `DEPO YOK` / `bekleyen N`) not et.
      **`bekleyen ?` ile `bekleyen 0` AYNI ŞEY DEĞİL:** ilki "sayacı
      okuyamadım" (depo erişilemedi), ikincisi "gerçekten bekleyen yok" —
      hiç yazmaması da 0 demektir (16 Ağustos 2026'ya kadar ikisi de 0
      görünüyordu ve bir teşhis turu bu yüzden sonuçsuz kaldı).
      Hesabın hiç kaydı olmaması da geçerli bir test durumu (boş liste
      metni çıkmalı).

## 4. Biten oyun kayıtları ve istatistikler

- [ ] **"Oyun başladı" sayacı (Parça 121, 21 Ağustos 2026).** Mobilde bir
      YZ oyunu BAŞLAT, bitirmeden çık. Web'de admin panelinde Büyüme →
      Kullanıcı → Kaynak Hunisi'nde **`bilinmiyor`** satırının "Başlayan"
      değeri 1 artmalı — `direkt` DEĞİL. Port `?ref=`/anon kod damgası
      taşımadığından bu doğru davranış; `direkt`e düşüyorsa web'in gerçek
      doğrudan trafiği şişiyor demektir. "Oyun" sütunu (bitmiş oyun)
      DEĞİŞMEMELİ. Oyun sonu "Tekrar Oyna" da aynı şekilde 1 artırmalı.
- [ ] **Yabancıyla biten oyunda "Tekrar Oyna" (S2, 13 Ekim 2026, Parça 243).** Rastgele
      ilandan eşleşip biten bir oyun (rakip ARKADAŞ DEĞİL) → "Tekrar Oyna": onay metni
      *"Arkadaşınız olmayan oyuncunun yerine rastgele bir oyuncu aranacak."* demeli; onayla →
      "İlanın yayında" (uygun ilan varsa "Oyuna katıldın"); sunucu "Yalnızca arkadaşlarını
      davet edebilirsin" DEMEMELİ. 4 kişilikte arkadaş + yabancı: arkadaşa davet gitmeli
      ("<ad> davet edildi."), yabancı koltukları açık kalmalı, **YZ kendiliğinden
      eklenmemeli**. Tüm rakipler arkadaşsa eski akış AYNEN. Aynısını Skor Kartı → Tüm
      Oyunlar → tahta → "Tekrar Oyna"dan da dene. Uçak modunda arkadaş listesi okunamayınca
      eski akışa düşmeli (herkes yabancı sayılıp ilan açılmamalı).
- [ ] **Engellediğin biriyle "Tekrar Oyna" (13 Ekim 2026, Parça 243).** İki hesap,
      aynı oyun. A, B'yi oyunun sohbet ayarlarından engellesin, oyun bitsin.
      **A'da:** "Tekrar Oyna" AÇIK; onaydan sonra oyun KURULMAMALI, diyalog
      "B kullanıcısını engellediğiniz için önce engeli kaldırmanız gerekiyor."
      demeli + **ENGEL AYARLARI**. Engellediklerim açılsın; B'yi kaldırıp kapat →
      rövanş KENDİLİĞİNDEN gönderilmeli. Aynısını Skor Kartı → Tüm Oyunlar →
      tahtaya dokun → "Tekrar Oyna"dan da dene (ikinci yüzey). **B'de:** düğme
      açık, basınca "A kullanıcısı sizi engelledi." (eskisi gibi). 4 kişilikte iki
      rakibi engelle → ikisi de adıyla ("A ve B kullanıcılarını …"). Uçak
      modunda: liste okunamayınca akış ENGELLENMEZ (sunucu zaten reddeder).
- [ ] **Oyun bitir → webde gör.** Mobilde bir oyunu sonuna kadar oyna.
      Web'deki Skor Kartı'nda oyun sayısı artmalı, k-lig puanı doğru
      değişmeli (2 kişilikte 1.=+2, 2.=0).
- [ ] **Skor Kartı (mobil).** Üç sekme (Genel / 2 Oyunculu / 4 Oyunculu),
      "Oyuncu İstatistikleri" ve "Oyun İstatistikleri" blokları dolu
      gelmeli. Etiketler Türkçe büyük harfle doğru ("BİRİNCİLİK",
      "BIRINCILIK" değil).
- [ ] **Yüzdeler PARANTEZ içinde (9 Ağustos 2026, Parça 33).** Kutulardaki
      oran satırı web'deki gibi **"(%83)"** olmalı — parantezsiz "%83"
      DEĞİL.
- [ ] **Sekme çubuğu web ile aynı boyda (aynı parça).** "GENEL /
      2 OYUNCULU / 4 OYUNCULU" butonları web'dekiyle aynı yükseklikte
      (44px) ve aynı punto (14px) olmalı; mobilde daha uzun/şişkin
      DURMAMALI. **Not:** kartın tamamının sığmayıp kaydırma gerektirmesi
      web TEST DERLEMESİNDE normaldir (tarayıcı kromu Flutter canvas'ını
      kısaltıyor, CSS `vh` ise kromu saymıyor) — bu kontrol yalnızca
      native (TestFlight/Appetize) derlemede anlamlı: orada kart
      kaydırmadan tam açılmalı.
- [ ] **Genel = 2 + 4.** Genel sekmesindeki Toplam Oyun/Birincilik/
      İkincilik, iki sekmenin toplamına eşit olmalı.
- [ ] **k-lig sıralaması (9 Ağustos 2026, Parça 31).** Liste açılmalı,
      kaydırınca sayfa sayfa yüklenmeli; kendi satırın listede değilse
      altta kısayol çıkmalı. **Liste az sayıda kullanıcıdan oluşuyorsa
      (ilk 10'un altına sığacak kadar kısaysa) sonraki sayfa hiç kaydırma
      gerekmeden KENDİLİĞİNDEN yüklenip kendi satırın GERÇEK adınla listede
      görünmeli — "SENİN SIRAN" kısayolu/"Sen" yer tutucusu bu durumda hiç
      çıkmamalı** (web/mobil ekran görüntüsü karşılaştırmasıyla bulundu —
      önceden mobil kısa listede takılı kalıyordu). Bir isme dokununca o
      oyuncunun kartı açılmalı. Skor Kartı ve bir başkasının kartında,
      mavi "k-lig" yazısının yanında küçük dairesel bir "?" rozeti
      olmalı; dokununca (ya da rozetin kendisine dokununca) k-lig
      sıralaması açılmalı.
- [ ] **Kafa kafaya oran çubuğu (3 Eylül 2026, Parça 185) — İKİ HESAP
      GEREKİR.** A hesabıyla gir, k-lig'den B'nin kartını aç. Alt satırda
      solda `TÜM OYUNLAR` butonu (SOLA yaslı; kendi Skor Kartı'ndaki buton
      da aynı adı taşımalı ve sola yaslı olmalı — geçmiş penceresinin başlığı
      da `Tüm Oyunlar`), sağda ÜÇ satır: en üstte yüzdeler, ortada **B'nin
      avatarı · üç renkli çubuk · A'nın (senin) avatarı**, en altta oyun
      sayısı ORTALI. İsim YAZMAMALI.
      - **Yüzdeler kendi renklerinde ve kendi alanlarının üzerinde:** sol
        kırmızı, sağ yeşil. Çok tek taraflı bir skorda (ör. 1–19) dar
        dilimin etiketi çubuğun dışına TAŞMAMALI, ikisi ÇAKIŞMAMALI.
      - **Beraberliğin yüzdesi HİÇ yazmamalı** — gri bant görünür, sayı yok.
      - Bir uç %0 ise etiket yazılmamalı ama kalan etiket ortaya KAYMAMALI.
      - **Sistem yazı boyutunu büyüterek de bak** (Ayarlar → Yazı tipi
        boyutu, en büyük): yüzdeler ve "N oyun" satırı BÖLÜNMEMELİ.
      - Renkler soldan sağa: **B'nin kazandıkları (kırmızı) · beraberlik
        (gri) · senin kazandıkların (yeşil)** — her avatar kendi
        tarafındaki dilime bakıyor.
      - **AYNA KONTROLÜ (asıl kontrol bu):** B hesabıyla gir, A'nın kartını
        aç. Oyun sayısı AYNI, kazanma/kaybetme rakamları TERSİNE dönmeli.
      - **Kendi kartında ÇUBUK HİÇ ÇIKMAMALI**; hiç oynamadığın birinin
        kartında da çıkmamalı (yalnız `TÜM OYUNLAR` butonu görünür).
      - **YALNIZCA 2 kişilik Canlı oyunlar sayılır** — 4 kişilik ortak
        oyununuz ve YZ oyunları sayıya girmemeli.
      - **Web ile çapraz kontrol:** aynı iki hesap için web'deki kartta
        görünen rakamlar birebir aynı olmalı (aynı RPC).
      - Çevrimdışıyken kart açılabilmeli, çubuk yalnızca çizilmemeli —
        hata/uyarı ÇIKMAMALI.
- [ ] **"Oyun Bitti (Yeni)" — biten oyunun haberi (3 Eylül 2026) — İKİ HESAP
      GEREKİR.**
      - **Kurulum:** A ile bir Canlı oyunda hamleni yap ve uygulamayı KAPAT.
        B ile oyunu bitir (rafını bitir ya da teslim ol). A'ya dön.
      - **Beklenen:** "Arkadaşınla" ÜST sekmesinde kırmızı sayı ARTMIŞ olmalı
        (bekleyen davet/sıra sayısının ÜSTÜNE eklenir), "Son Oynananlar" ALT
        sekmesinde de aynı sayı. İçeri girince o oyunun satırında ortada
        `OYUN BİTTİ` ve altında kırmızı `YENİ`.
      - **Sayı GİRİNCE sıfırlanır, rozet ÇIKINCA kalkar:** sekmedeyken
        `YENİ` durmaya devam etmeli (gözünün önünde kaybolMAMALI); başka bir
        sekmeye geçip geri geldiğinde `YENİ` gitmiş, `OYUN BİTTİ` kalmış
        olmalı.
      - **Oyuna TIKLAMADAN çıkmak da sıfırlar:** sekmeye gir, hiçbir oyuna
        dokunma, başka sekmeye geç → sayı sıfır, dönünce `YENİ` yok.
      - **Oyunu BİTİREN kişide rozet ÇIKMAMALI:** B tarafında (bitiş modalını
        gören) o oyun için `YENİ` görünmemeli — sayı da artmamalı.
      - **`OYUN BİTTİ` etiketi YALNIZCA Canlı tarafta** — Canlı'da her
        satırda (eski oyunlarda da), **YZ tarafındaki "Son Oynananlar"da HİÇ
        çıkmamalı** (kullanıcı kararı: YZ oyunu senin cihazında bitiyor,
        orada etiket bilgi taşımaz). YZ sekmesinde kırmızı sayı da olmamalı.
      - **Süre aşımı teslimi:** bir oyunun 48 saatlik süresi dolup teslim
        sayıldığında da rozet ÇIKMALI (o senaryoda bitiş modalını görmen
        mümkün değil — asıl işe yaradığı yer burası). O satırın etiketi
        `OYUN BİTTİ` değil **`TESLİM OLDUN`** olmalı ve sağda kırmızı `-2`
        durmalı. **Rakip tarafında** ise aynı oyun `OYUN BİTTİ` görünmeli
        (o kazandı) — `TESLİM OLDUN` yalnızca teslim EDENİN satırında.
      - **Etiket ORTADA, rozet YANINDA:** etiket sol sütun ile skorun
        arasındaki boşlukta ortalanmış olmalı (sağa yaslı DEĞİL), `YENİ`
        rozeti etiketin hemen SAĞINDA (altında değil).
      - **`YENİ` rozetinde İ'nin NOKTASI görünmeli** — "YENI" gibi
        okunuyorsa punto küçülmüş demektir (Space Mono'da nokta 9 px'te
        gövdeye yapışıyor; etiket ve rozet 11 px olmalı).
      - **Küçük ekran + en büyük yazı boyutu:** 320 px genişlikte, sistem
        yazı boyutu en büyükte, 4 kişilik + `YENİ` rozetli bir `TESLİM
        OLDUN` satırında etiket `…` ile KIRPILMAMALI. Rozetin bu durumda
        etiketin ALTINA inmesi NORMAL (kabul edilen davranış) — 360 px ve
        normal yazı boyutunda ise YANINDA olmak zorunda.
      - ⚠ **Uygulama ikonundaki rozete KARIŞMAMALI** (kullanıcı kararı):
        biten oyun ikon rozetini artırMAMALI ve girişte hangi sekmenin
        açıldığını DEĞİŞTİRMEMELİ.
      - **Çevrimdışı:** uçak modunda sekmeye gir → sayı sıfırlanMAMALI
        (sunucu onaylamadı). Ağ gelince tazelenince hâlâ orada olmalı.
- [ ] **Yaş/cinsiyet BAŞKASININ kartında (29 Ağustos 2026).** k-lig'de,
      profilinde doğum tarihi ve/veya cinsiyet GİRMİŞ bir başkasının
      satırına dokun: kartta ismin hemen ALTINDA `Y:59/C:E` biçiminde bir
      satır olmalı (mono, gri, küçük) — kendi Skor Kartı'ndaki satırın
      birebir aynısı. **Çapraz kontrol:** aynı kişi için web'de görünen
      yaş ile buradaki yaş AYNI olmalı (biri istemcide, öteki sunucuda
      hesaplanıyor). Arkadaşlık simgesi (✓ / +) yaş satırıyla AYNI
      hizaya kayMAmalı, isim satırında kalmalı. Doğum tarihi de cinsiyeti
      de girmemiş bir oyuncunun kartında satır HİÇ çıkmamalı (boş bir
      satır yer kaplamamalı). Çevrimdışıyken de kart açılabilmeli, satır
      yalnızca çizilmemeli — hata/uyarı ÇIKMAMALI.
- [ ] **OHP kolonu (12 Ağustos 2026, Parça 63).** k-lig tablosunda PUAN'ın
      SOLUNDA bir **OHP** kolonu olmalı: iki basamaklı (`12.78`), **düz
      gri ve kalın DEĞİL** (Puan mavi/kalın kalır), hiç hamle verisi
      olmayan eski kayıtlarda `—`; rakamlar satırın kendi puntosundan
      (14px) küçük görünmeli. **Açıklama balonu:** başlığa dokununca balon
      başlığın TAM ÜSTÜNDE, aşağı bakan bir kuyrukla açılmalı ("Ortalama
      Hamle Puanı tüm oyunlarda yapılan tüm hamlelerin ortalamasıdır.");
      tekrar dokununca VE ekranda başka bir yere dokununca kapanmalı.
      Metin BÜYÜK HARFE dönmemeli ve modalın üst kenarında kırpılmamalı.
      (Masaüstü/web derlemesinde fareyle üzerine gelince de açılıp
      çekilince kapanmalı; bu sırada ikinci bir Flutter `Tooltip` balonu
      ÇIKMAMALI.) **Çapraz
      kontrol — asıl mesele bu:** bir oyuncunun k-lig satırındaki OHP ile
      o oyuncunun kartını açıp "Ortalama Hamle Puanı" kutusunda yazan sayı
      BİREBİR AYNI olmalı; ikisi sunucuda aynı ifadeden geliyor, ayrışırsa
      view'lardan biri bozulmuş demektir. Aynı sayı web'de de aynı
      görünmeli (`kelimeki.com` ile yan yana).
      **Hiza (14 Ağustos 2026, Parça 92):** OHP Puan'a yakın durmalı,
      aralarında geniş bir boşluk kalmamalı; başlık satırı, liste
      satırları ve "senin sıran" kısayolu ÜÇÜ DE aynı hizada olmalı.
      Web ile yan yana koy — iki platformda da aynı (sağ kenarlar arası
      44px) görünmeli. **"OHP" başlığı, altındaki rakamların TAM ÜSTÜNDE
      (ortalı) durmalı** — sağa kaymış görünmemeli; 1 basamaklı bir
      ortalama (`9.50`) 2 basamaklılarla ondalık noktasında hizalı kalmalı
      (değerler sağa yaslı, yalnızca başlık ortalı). Açıklama balonunun
      kuyruğu da başlığın merkezini göstermeli.
- [ ] **Misafir kuyruğu.** Çıkış yap, misafirken bir oyunu BİTİR, sonra
      giriş yap → o oyun hesabına işlenmeli (web'deki Skor Kartı'ndan
      doğrula).
- [ ] **Terk cezası.** (Uzun test — 7 gün.) Bir oyunu yarıda bırak ve 7 gün
      dokunma; sonra Setup'ı aç → oyun silinmeli, k-lig puanından -2
      düşmeli ve "-2 puan" bildirim e-postası gelmeli. Sabırsızsan
      `local_game_saves.updated_at`'i SQL ile 8 gün geriye çekip test et.

## 5. Oyun geçmişi

- [ ] **Çevrimdışı boş durumlar (3 Kasım 2026, Parça 254).** Uçak modunda
      Skor Kartı → istatistik alanı **"İnternet bağlantısı yok"** demeli
      ("Henüz hiç oyun kaydın yok." DEĞİL); Arkadaşlar → aynı metin
      ("Henüz arkadaşın yok" DEĞİL); Canlı oyun aç → arkadaş yok metni
      aynı, davet gönderilirse "…yapay zeka ile çevrimdışı da
      oynayabilirsin." ("Bir sorun oluştu" DEĞİL). Bağlantı dönünce
      modalı yeniden aç → gerçek veriler.
- [ ] **Liste.** Skor Kartı → "Tüm Oyunları Gör". Kartlarda tarih,
      Canlı/Yapay Zeka rozeti, sıralama, Puan ve **k-lig** sütunları.
      Kaydırınca sayfa sayfa yüklenmeli.
- [ ] **Tahta önizlemesi.** Bir karta dokun → o oyunun bitişteki tahtası
      açılmalı (bölge tonları, köşe filigranları, X2/X3 dahil). Tekrar
      dokunmak kapatmalı.
- [ ] **Web'de oynanan oyunlar da görünmeli** — geçmiş ortak tablodan
      geliyor, mobilde oynanmış olmasına gerek yok.
- [ ] **Beğeni.** Kalbe dokun → dolmalı, **KIRMIZI olmalı** (gri/siyah değil
      — 9 Ağustos 2026'da gri kaldığı bulundu, bkz. Parça 35) ve sayı
      artmalı. Web'de AYNI oyunu aç: kalp orada da dolu olmalı.
- [ ] **Beğenenler.** Sayıya dokun → liste açılmalı; bir isme dokununca o
      kişinin skor kartı açılmalı.
- [ ] **Favoriler sekmesi.** Yalnızca beğendiğin oyunları göstermeli —
      başkasının oyununu beğendiysen o da listede olmalı ve satırda
      **senin adın hiçbir yere yapışmamalı** (o satır onun).
- [ ] **Hamle geçmişi ikonu (12 Ağustos 2026, Parça 65).** Dökümü OLAN
      kartlarda küçük bir döküman ikonu olmalı; dokununca "OYUN GEÇMİŞİ"
      dökümü tüm detayıyla açılmalı (kelime + ham puan + ×2/×3,
      Bingo/Sınır İhlali rozetleri, toplam). Web'de AYNI oyunu aç — iki
      istemci aynı `games.moves` kolonunu okuyor, döküm birebir aynı
      olmalı. **Uçak modunda** dokununca "kaydedilmemiş" DEĞİL "Bağlantını
      kontrol edip tekrar dene." demeli (ikisi bilinçli olarak ayrı).
- [ ] **İkon YALNIZCA dökümü olan kartta (Parça 67).** Kolon 12 Ağustos
      2026 15:27 UTC'de açıldı; ondan ÖNCE biten YEREL oyunların dökümü
      kurtarılamıyor. Yani **eski YZ kartlarında ikon HİÇ çıkmamalı** (ilk
      sürüm çıkarıyor ve boş bir diyalog açıyordu — kullanıcı bunu
      bildirdi), Canlı kartlarda çıkmalı. **EN KRİTİK KONTROL — kural tür
      bazlı DEĞİL:** uygulamada yeni bir YZ oyunu sonuna kadar bitir; O
      kartta ikon ÇIKMALI ve döküm dolu gelmeli. Web'de de aynı kart aynı
      şekilde davranmalı (tek kaynak: `game_like_stats.has_moves`).
- [ ] **Hamle ikonuna dokunmak KOLAY olmalı (12 Ağustos 2026, Parça 68).**
      İkona parmakla bir kerede dokunulabilmeli — "tam basamazsan kart
      açılıp kapanıyor" olmamalı. Ölçüt: **yanındaki sohbet rozetiyle aynı
      kolaylıkta** (dokunma kutuları artık eşit: 19×13 vs 18.8×13; ölçülen
      ve testle korunan bir eşitlik). İkonun GÖRSEL konumu ve sohbet
      rozetiyle arasındaki 6px boşluk değişMEmeli — kayma varsa dolgunun
      karşılığında kısılan boşluk yanlış hesaplanmış demektir. Web'de aynı
      karta bak: iki platform aynı hissi vermeli.
- [ ] **Sohbet arşivi.** Web'de oynanmış, mesajlaşılmış bir Canlı oyunun
      kartında konuşma balonu rozeti + mesaj sayısı olmalı; dokununca
      dondurulmuş sohbet açılmalı. Engellediğin biri varsa isminin
      yanında 🚫 görünmeli.
      **Sıralama: en yeni mesaj EN ÜSTTE** (9 Ağustos 2026 — arşiv o güne
      kadar ters duruyordu, bkz. Parça 36). Kural her yerde aynı: canlı
      sohbet penceresi, bu arşiv ve web'in admin dökümü — üçü de en
      yeniden eskiye.
- [ ] **Sohbet gizliliği (10 Ağustos 2026, Parça 51).** k-lig → sana ait
      OLMAYAN bir oyuncuya dokun → skor kartı → "Tüm Oyunlar". Onun
      **katılmadığın** bir Canlı oyununun kartında konuşma balonu rozeti
      **HİÇ ÇIKMAMALI** (sayaç da içerik de yalnızca katılımcıya/admin'e
      açık). Kendi katıldığın Canlı oyunlarda rozet + sayı normal
      görünmeli. Aynı hesapla web'de de kontrol et — iki istemci aynı
      RPC'yi (`game_like_stats`) çağırıyor, ayrışmamalı.
- [ ] **Ağ hatası "oyunun yok" DEMEMELİ (14 Ağustos 2026, Parça 90).**
      Uçak modunda "Tüm Oyunlarım"ı aç → **"Oyun geçmişi yüklenemedi.
      Bağlantını kontrol edip tekrar dene."** görünmeli, "Henüz kayıtlı bir
      oyunun yok." DEĞİL. Aynısını Setup'taki "Son Oynananlar" sekmesinde
      de kontrol et (aynı bayrağı ayrı okuyan ikinci tüketici).
      **Negatif eşi ŞART:** çevrimiçiyken gerçekten hiç oyunu olmayan bir
      hesapla aç — orada normal "hiç oyunun yok" metni çıkmalı, aksi halde
      bu madde hiçbir şey kanıtlamaz.
- [ ] **Hukuki metin tazeliği (Parça 90).** Hesap Ayarları/kayıt formundan
      **Gizlilik Politikası**'nı aç → "Veri Paylaşımı" bölümü sohbet
      arşivinin **yalnızca o oyunun katılımcılarına ve yönetici ekibine**
      açık olduğunu söylemeli ("tüm kayıtlı kullanıcılara açıktır" DEĞİL —
      o cümle 10 Ağustos'tan beri gerçek dışıydı). Alttaki "Son güncelleme"
      tarihi web'deki `PrivacyModal` ile AYNI olmalı; `flutter test` bunu
      artık otomatik zorluyor (`test/legal_text_test.dart`), bu madde
      yalnızca metnin ekranda gerçekten doğru göründüğünün teyidi.

- [ ] **Platform telemetrisi (14 Ağustos 2026).** Uygulamada bir YZ oyunu
      SONUNA kadar bitir (yarıda bırakma — satır ancak bitince yazılıyor).
      Sonra kelimeki.com'da admin hesabıyla Admin Paneli → Büyüme →
      Kullanıcı → **Platform** tablosuna bak: native derlemede `iOS`/
      `Android`, GitHub Pages web derlemesinde `App (Tarayıcı)` satırının
      "Oyun" sayısı 1 artmalı — `Web` satırı DEĞİL (o, kelimeki.com'dan
      oynananlar). Bu, portun kendi platformunu gerçekten yazdığının tek
      uçtan uca kanıtı; kolon geriye dönük doldurulamıyor.
- [ ] **Canlı oyunda da yazılıyor.** Bir Canlı oyunu aç (bitirmeye gerek
      YOK — satır oyun açılırken yazılıyor) ve bitiminde aynı tabloda kendi
      istemcinin satırında görün. Rakip web'den oynadıysa iki AYRI satır
      artmalı.

## 6. Paylaşma

- [ ] **Paylaş menüsü.** Açık tahta önizlemesine dokun → alttan
      **"Paylaş / Kapat"** menüsü, arka plan kararmış olmalı. Ayrı bir
      "Vazgeç" paneli OLMAMALI (13 Ağustos 2026'da iki platformdan da
      kaldırıldı, bkz. Parça 85) — web ile yan yana koyunca ikisi de iki
      butonlu görünmeli.
- [ ] **Sistem paylaş sayfası.** "Paylaş" → iOS/Android paylaş sayfası
      açılmalı; görsel önizlemesi **skor kutuları + tahta** olmalı.
      **Hiçbir tepki vermemesi bir hatadır** (9 Ağustos 2026'da web
      derlemesinde tam bu yaşandı — dosyalı paylaşım patlayınca tek
      `catch` her şeyi yutuyordu, bkz. Parça 35). Görselli paylaşım o
      platformda mümkün değilse en azından **metin + link** paylaşım
      sayfası açılmalı.
- [ ] **GÖRSEL GERÇEKTEN GİDİYOR MU? (Parça 84 — 13 Ağustos 2026'da
      kırıktı).** Paylaşımı WhatsApp/Notlar ile kendine gönder ve GELEN
      mesaja bak: **tahtanın kendisi** görünmeli. Yalnızca metin+link
      gelip altında Kelimeki'nin jenerik önizleme kartı çıkıyorsa görselli
      dal sessizce patlıyor demektir — belirti "yanlış görsel" gibi
      görünür, gerçekte görsel HİÇ gitmemiştir. (Kök sebep: dosya yazımı
      `path_provider`/`dart:io` ile yapılıyordu, ikisi de web'de çalışmıyor;
      artık `XFile.fromData` + `fileNameOverrides` ile share_plus'ın
      kendisi yazıyor.) Web ile yan yana koy — ikisi AYNI görseli
      göndermeli.
- [ ] ⚠ **iPad'DE ÜÇ YOLU DA DENE — 2 Eylül 2026'da İKİSİ KIRIKTI
      (Parça 181).** Ankraj geçersizken `SharePlus.share` FIRLATMIYOR,
      ASILI KALIYOR; belirti çağrı yerine göre değişiyor:
      (a) oyun geçmişinde tahta paylaşımı — o gün çalışan tek yol,
      (b) Setup footer "Paylaş" — bozukken *"hiç tepki vermiyor"*,
      (c) Arkadaşlar "+ ARKADAŞINI DAVET ET" — bozukken buton **`…`
      durumunda KİLİTLİ kalıyor** (meşgul göstergesi hiç sıfırlanmıyor).
      Üçünde de paylaş kutusu AÇILMALI ve buton `…`ta kalmamalı.
      ⚠ **Simülatörde hedef uygulama (WhatsApp vb.) OLMAMASI normaldir** —
      ölçülen şey kutunun AÇILIP açılmadığı, içinin dolu olması değil.
      ⚠ **Web derlemesi bu maddeyi KANITLAMAZ** (`kelimeki.com`/Pages):
      orada `navigator.share` çalışıyor, iOS kanalına hiç uğranmıyor.
      Cihazın iPad olması yetmez, DERLEMENİN native olması gerekir —
      Appetize → iOS simülatörü → iPad cihaz tipi.
- [ ] **İptal ikinci sayfa açmamalı.** Paylaş sayfasını kapat/iptal et →
      arkasından ikinci bir paylaş sayfası AÇILMAMALI (`share_plus`
      iptalde fırlatmaz, yedek zincire düşmemeli).
- [ ] **FAZ B (gerçek cihaz) — paylaş sayfasını kapatınca NEREYE dönüyor?**
      Paylaş sayfasını dışarı dokunarak kapat: **oyun listesinde kalmalı**,
      Skor Kartı'na geri DÜŞMEMELİ. (9 Ağustos 2026, web derlemesinde iPad
      Safari'de: Escape ile kapatınca listede kalıyor ama dışarı dokununca
      Skor Kartı'na dönüyordu. Mekanizma koddan doğrulandı — Safari,
      paylaş sayfasını kapatan dokunuşu altındaki sayfaya da iletiyor,
      dokunuş `showDialog`'un barrier'ına düşüp `GameHistoryModal`'ı
      kapatıyor; `barrierDismissible` varsayılan `true` ve web'in
      `Modal.tsx`'i de aynı kuralı uyguluyor, yani bir port sapması DEĞİL.
      Native'de paylaş sayfası işletim sistemi katmanında olduğundan bu
      dokunuşun uygulamaya iletilMEmesi bekleniyor — **bu, doğrulanmamış
      bir çıkarım**, cihazda tekrarlarsa düzeltilmeli.)
- [ ] **Link çalışıyor.** Paylaşımı kendine gönder (Notlar/WhatsApp),
      linke tıkla: `kelimeki.com/game/<id>` sayfası **girişsiz** açılmalı
      ve aynı tahtayı göstermeli. (Bu, `set_game_shared` RPC'sinin
      gerçekten çalıştığının kanıtı — bayrak yazılmazsa sayfa boş gelir.)
- [ ] **Setup footer'ındaki "Paylaş" (18 Ağustos 2026, Parça 110) —
      YALNIZCA GİRİŞLİ hesapta.** Girişli aç: kurulum ekranının en
      altındaki satır "Kullanım Koşulları · Gizlilik Politikası · Paylaş"
      olmalı — **ayraçlar dahil üç madde** (ilk sürümde `·` unutulmuştu,
      "web ile birebir" isteğinin ihlaliydi). Dokun → native paylaş
      sayfası açılmalı; paylaşılan link `https://kelimeki.com/?ref=arkadas`
      OLMALI (kendine gönderip metni oku). **Negatif eş:** çıkış yap →
      aynı satırda "Paylaş" ve ondan önceki `·` HİÇ olmamalı, yalnızca iki
      hukuki link kalmalı. **Web'deki ikon porta BİLEREK taşınmadı** — app
      footer'ında "Paylaş"ın önünde paylaşım ikonu YOK, bu bir eksik
      değil kayıtlı bir ayrışma (bkz. kök `CLAUDE.md`, Setup footer notu).

- [ ] **Kapat.** Menüden "Kapat" tahta önizlemesini kapatmalı.
      (13 Ağustos 2026'da kullanıcı bunun çalışmadığını bildirdi; native
      testte ÖLÇÜLDÜ — "Kapat" tahtayı gerçekten kapatıyor (ScoreBoxRow
      1 → 0) ve ilgili test geçiyor. Cihazda hâlâ kapanmıyorsa tarayıcıya
      özgü bir dokunuş yayılımı olabilir, ayrı bir tur gerekir.)
- [ ] **Menüden aksiyonsuz çıkış (eski "Vazgeç"in yerine).** Menü açıkken
      DIŞINA dokun (ya da aşağı sürükle): menü kapanmalı, tahta önizlemesi
      AÇIK kalmalı, paylaşım tetiklenMEmeli. Bu, "Vazgeç" butonunun
      kaldırılmasının kullanıcıyı kapana kıstırmadığının kontrolü.
- [ ] **Ekranda başka yere dokunmak tüm oyunlar penceresini kapatır** ve
      Skor Kartı'na döner — bu bir port sapması DEĞİL, web `Modal.tsx`'in
      zemin dokunuşu da `onClose` çağırıyor (bkz. bu bölümün 4. maddesi).

## 7. Son Oynadıklarım

- [ ] **Liste.** Setup → "Yapay Zeka ile" → **"Son Oynananlar"** alt
      sekmesi (Parça 28'den beri ayrı bir sekme, artık devam eden
      oyunların ALTINDA değil): son 5 biten YZ oyunu — avatar şeridi,
      tarih, puan, k-lig. Başlık satırı "SON OYNADIKLARIM" + sağda
      "TÜM OYUNLARIM" linki.
- [ ] **Canlı tarafı aynı bileşen.** "Arkadaşınla" → "Son Oynananlar":
      yalnızca biten CANLI oyunlar (YZ oyunları burada görünmemeli).
- [ ] **Hedefe gitme.** Bir satıra dokun → Tüm Oyunlarım açılmalı ve **o
      oyunun tahtası zaten açık** olmalı, kart ekranın ortasında. (Hedef
      listenin gerisindeyse sayfalama otomatik ilerler — bunu test etmek
      için epeyce bitmiş oyunun olması gerekir.)
- [ ] **Tüm Oyunlarım linki.** Sağ üstteki link listeyi odaklanmadan
      açmalı.
- [ ] **Hiç bitmiş oyun yoksa BOŞ MESAJ gösterilmeli** — "Henüz bitmiş
      bir Yapay Zeka oyunun yok." (Canlı sekmesinde "…bir Canlı oyunun
      yok."). Parça 28'e kadar bölüm sessizce gizleniyordu; kendi başına
      bir sekme içeriği olunca bu, bomboş bir sekme demek olurdu.

## 8. Dayanıklılık (uçak modu)

- [ ] **Offline oyun.** Uçak moduna al, YZ oyunu oynanmaya devam etmeli
      (motor ve sözlük tamamen yerel).
- [ ] **CANLI oyunda bağlantı giderken tahtanın ALT ŞERİDİ tek satır
      kalmalı (Parça 178, 2 Eylül 2026).** Sistem yazı boyutunu EN BÜYÜĞE
      al, bir Canlı oyun aç, uçak moduna geç. Şeritte "Çevrimdışı" belirir
      ve **"Mesajlaşma" yazısı düşer, konuşma balonu ikonu (varsa
      okunmamış sayacıyla) kalır** — şerit 48 px'lik TEK satır olmalı,
      tahtanın altı kalınlaşmamalı. İkona dokunmak sohbeti hâlâ açmalı.
      Ağı geri açınca yazı geri gelmeli.
      ⚠ **320 px genişliğindeki bir cihazda (çok eski/küçük Android) en
      büyük fontta şeridin İKİ satır olması BİLİNEN ve kabul edilen
      sınırdır** — hata olarak bildirme.
      ⚠ Neden elle: `flutter test` bunu ölçüyor (`text_scale_test.dart`)
      ama GERÇEK cihazın yazı ölçeği, font metrikleri ve genişliği
      testtekiyle birebir aynı olmayabilir.
- [ ] **Zoom'da tahta kartın YUVARLAK KENARINA kadar gitmeli (Parça 179).**
      Tahtada boş bir kareye çift dokun (2× zoom), sonra parmakla sağa/aşağı
      sona kadar kaydır. Kenarlarda **sabit duran ince bir çerçeve
      OLMAMALI** — kareler kartın yuvarlatılmış kenarına kadar gitmeli.
      ⚠ Kaydırdığın YÖNÜN ters ucunda tahtanın kendi iç boşluğunun
      ölçeklenmiş hâli (≈20 px) görünür; bu NORMAL ve web'de de öyle —
      çerçeve o değil, dört kenarda birden duran sabit şerittir.
- [x] **En büyük fontta bölge filigranları BÜYÜMEMELİ (Parça 179).**
      ✅ 2 Eylül 2026, `1.0.5 (501) — 4a0a29b` ile cihazda doğrulandı
      (kullanıcı: *"Filigranlar düzgün (en büyük fontta)"*).
      Madde DURUYOR — sonraki sürümlerde yeniden koşulacak.
      Sistem yazı boyutunu en büyüğe al, oyunu aç: köşelerdeki büyük
      oyuncu numarası, ortadaki "X2" ve merkez karedeki "X3" **normal
      fonttakiyle aynı boyutta** kalmalı ve numara 4×4 köşe bloğunun
      dışına taşmamalı. (Küçük ekranlarda — 320/360 px — düzeltmeden önce
      taşıyordu.)
- [ ] **GİRİŞLİYKEN offline oynanan hamleler KAYBOLMAMALI (Parça 38).**
      Girişli ol, bir YZ oyunu aç, birkaç hamle yap. Uçak moduna al ve
      **birkaç hamle daha yap**. Ağı geri aç, uygulamayı yeniden başlat →
      "Devam Eden Oyunlar"daki oyun **offline yaptığın hamlelerle**
      açılmalı, eski hâline geri düşMEmeli. (9 Ağustos 2026'ya kadar
      girişli kullanıcı yalnızca sunucuya yazıyordu, offline hamleler
      sessizce düşüyordu.)
- [ ] **Offline'da liste BOŞ görünmemeli (10 Ağustos 2026, Parça 43).**
      Yukarıdaki adımın ortasında, **hâlâ uçak modundayken** logoya basıp
      Setup'a dön: oyun "Devam Eden Oyunlar"da GÖRÜNMELİ (offline hamleleriyle
      birlikte), ve daha önce açtığın diğer YZ oyunları da listede kalmalı —
      yalnızca offline oynadığın oyun görünüyorsa önbellek devreye girmemiş
      demektir. Süresi dolmuş bir kayıt bu ekranda listelenMEmeli ve
      offline'dayken **-2 cezası uygulanMAmalı** (ceza ancak ağ dönünce
      yazılır).
- [ ] **Uçak modunda ÇIK–GİR: hamle kaybolmamalı (16 Ağustos 2026, Parça
      105).** Bu, hatanın bulunduğu senaryonun birebir kendisi — **hızlı**
      koş, bekleme: uçak modundayken "Devam Edenler"den var olan bir oyunu
      aç (4 kişilik olması şart değil), **bir hamle yap**, hemen logoya
      basıp Setup'a dön ve **listeyi beklemeden AYNI satıra tekrar dokun**.
      Oyun az önceki hamlenle açılmalı, "ilk hâline" dönMEmeli. Sonra ağı
      aç → web'de aynı oyunda o hamle görünmeli. (Liste bir anlık
      görüntüdür; uçak modunda tazelenmesi ağ zaman aşımını bekler ve o
      pencerede bayat satırla açılan oyun, aynadaki taze state'i geri
      yazarak SİLİYORDU.)
- [ ] **Tamamen offline açılan oyun da kaybolmamalı.** Uçak modundayken
      YENİ bir YZ oyunu aç, birkaç hamle yap. Ağı aç + yeniden başlat →
      oyun listede olmalı (sunucu onu hiç görmemişti).
- [ ] **Ama uzun süre DÖNÜLMEZSE ceza yine işlemeli.** Oyunu aç, interneti
      kapat, uygulamayı kapat; 7 günden sonra internetle geri dön → oyun
      teslim sayılıp **-2** uygulanmalı ve listede kalmamalı. Bekleyen bir
      yerel ayna bu cezayı ATLATMAMALI (9 Ağustos 2026'da tam bu açık
      bulundu). Sonraki açılışta oyun geri DİRİLMEMELİ ve ceza ikinci kez
      uygulanmamalı.
- [ ] **Offline oynanan oyun HAKSIZ yere teslim sayılmamalı.** Uzun süre
      (7 gün+) sunucuya yazılamamış ama offline oynanmaya devam eden bir
      oyunda -2 cezası UYGULANMAMALI; oyun listede normal görünmeli.
- [ ] **Offline bitiş kuyruğa girmeli.** Uçak modundayken bir oyunu bitir,
      sonra ağı aç ve uygulamayı yeniden başlat → kayıt sunucuya işlenmeli
      (web'deki Skor Kartı'ndan doğrula). Kayıt kaybolmamalı.
- [ ] **Biten oyun listeye GERİ GELMEMELİ (10 Ağustos 2026, Parça 46).**
      Yukarıdaki adımdan sonra "Devam Edenler"e bak: offline bitirdiğin
      oyun orada OLMAMALI. Ağ döndüğü an kısa bir süre (≈1 sn) görünüp
      kaybolması normal — eşzamanlı iki senkrondan biri listeyi silme
      tamamlanmadan çekmiş olabilir; kalıcı olarak duruyorsa hata.
- [ ] **Mükerrer kayıt olmamalı.** Yukarıdaki kayıt Skor Kartı'nda **bir
      kez** görünmeli (aynı id ile ikinci gönderim 23505 alır ve başarı
      sayılır).
- [ ] **Offline listeler çökmemeli.** Uçak modunda geçmiş/k-lig ekranlarını
      aç: boş liste ya da "Yükleniyor…" ile kalmalı, hata ekranı/çökme
      OLMAMALI.
- [ ] **Ağ dönünce senkron beklememeli (10 Ağustos 2026, Parça 44).**
      Offline oynadıktan sonra ağı aç ve uygulamayı arka plana alıp öne
      getir (uygulamayı kapatmadan, oyuna girip çıkmadan). Birkaç saniye
      içinde kayıt sunucuya gitmeli — web'de (kelimeki.com) aynı hesapla
      bakınca oyun görünmeli. **Bilinen sınır:** uygulama hiç arka plana
      alınmadan, ÖNDEYKEN ağ geri gelirse senkron yine beklemez (web'in
      `online` olayının Flutter'da paketsiz karşılığı yok); veri kaybı
      yok, yalnızca gecikme.
- [ ] **Uçak modunda avatar ve "OYUNU BAŞLAT" da ANINDA hazır olmalı (Parça 249,
      23 Ekim 2026).** Girişliyken uygulamayı kapat, uçak modunu aç, aç.
      Sağ üstteki avatar "…"da KALMAMALI (isim/baş harfler hemen gelmeli) ve
      Yeni Oyun → "OYUNU BAŞLAT" düğmesi "HAZIRLANIYOR…" yazmamalı. Önceki
      ölçüm: ikisi de ~45 sn. Bağlantı gelince bir şey bozulmamalı.
- [ ] **Uçak modunda AÇILIŞ hızlı olmalı (Parça 246, 17 Ekim 2026).**
      Girişli hesapla, en az bir devam eden YZ oyunu varken uygulamayı
      TAMAMEN kapat, uçak moduna geç, uygulamayı aç. Beklenen: splash birkaç
      saniyeyi geçmez, "Devam Edenler" listesi ve "Devam eden oyunlar" ANINDA
      gelir (≤ ~2 sn), "Yükleniyor…" kalmaz. Hesapta hiç devam eden oyun yoksa
      "internet yok ama Yapay Zeka ile oynayabilirsin" mesajı yine anında
      çıkar. Sonra uçak modunu kapat: liste kendiliğinden tazelenmeli
      (uygulamayı arka plana alıp döndürmeye GEREK yok). Önceki ölçüm: 20-30 sn.
      Ek: uçak modundayken oyun oyna, uçak modunu kapat — oyun sunucuya
      itilmeli (web'den aynı hesapla aç, hamleler orada görünmeli).
- [ ] **Uçak modunda kelime anlamı — bu bir HATA DEĞİL (web derlemesinde).**
      Tahtadaki bir kelimeye dokununca "Bu kelimenin anlamı bulunamadı."
      çıkması `alpcapa.github.io` derlemesinde BEKLENEN: asset'ler
      uygulamaya gömülü değil HTTP ile iniyor, 5.26 MB'lık `meanings.db`
      uçak modunda çekilemiyor. Online'ken aynı kelimenin anlamı GELMELİ.
      Native (TestFlight/Appetize) derlemede asset pakette olduğundan
      offline de çalışmalı — FAZ B'de ayrıca doğrula.

## 9. Görüş Bildir

- [ ] **Misafir gönderim.** Girişsizken bir oyun bitir → GameOver'daki
      "GÖRÜŞ BİLDİR" → mesaj + e-posta yaz → GÖNDER → "Teşekkürler" +
      "{e-posta} ile üyeliğine devam etmek ister misin?" teklifi çıkmalı.
      Web admin panelinde (Geri Bildirim sekmesi) mesaj o e-postayla,
      kaynağı oyun-sonu olarak görünmeli.
- [ ] **Kapatmak formu AÇMAZ** (26 Eylül 2026, kullanıcı kararı — eski
      "kapatmak da formu açar" maddesi, Parça 48, kaldırıldı). GameOver'ı
      "GÖRÜŞ BİLDİR"e dokunmadan ✕ / geri tuşu / dışarı dokunarak kapat →
      form ÇIKMAMALI, tahta ve TEKRAR OYNA görünmeli. Yerel/YZ ve Canlı
      oyunda AYRI AYRI dene.
- [ ] **Üyelik teklifi → kayıt.** Teklifte EVET → kayıt formu doğrudan
      açılmalı, e-posta önceden dolu; kayıt tamamlanınca admin panelinde
      Üyeler tablosunda kanal "Form" görünmeli (`signup_channel='form'`).
- [ ] **Girişli gönderim.** Girişliyken formda e-posta alanı OLMAMALI
      ("Yanıt e-postan: …" satırı var); gönderilen mesaj admin panelinde
      hesabına bağlı görünmeli.
- [ ] **Terms/Privacy içi link.** Kayıt formundaki Kullanım Koşulları →
      "Görüş Bildir formu" linki formu açmalı (kaynak: genel).
- [ ] **Offline kuyruk.** Uçak modunda mesaj gönder → "Teşekkürler"
      görünmeli (mesaj kuyruğa girdi); ağı açıp Setup'a dönünce mesaj
      sunucuya işlenmeli (admin panelinden doğrula). Kuyruk girişsiz de
      boşalır — oyun kayıtlarının aksine oturum beklemez.
- [ ] **Rate limit.** 10 dakika içinde 4. mesajda "Çok fazla mesaj
      gönderdin…" hatası çıkmalı, mesaj gönderilmemeli.

## 10-11. Arkadaşlar + Canlı oyun → `mobile/docs/testing-arkadaslar-canli.md`

Bu iki bölüm (Arkadaşlar; Canlı oyun — davet/kabul + tahta) **ayrı bir
dosyaya taşındı** (26 Ağustos 2026, doküman bütçesi: bu dosya 141 KB ile
uyarı bandındaydı ve kural *"bir sonraki dokunuşta böl"* diyor). Kesme
noktası içeriğin TÜRÜ: ikisi de İKİ GERÇEK OTURUM gerektiren, en uzun ve
en seyrek koşulan turlar; buradaki geri kalan liste tek cihazda koşulabiliyor.
Hiçbir madde değişmedi, numaralar korundu.



## 12. Hesap Ayarları

- [ ] **Açılış + hidrasyon.** Hesap menüsü → "⚙️ Hesap Ayarları": Ad/
      Soyad/Takma İsim/E-posta/Cinsiyet/Doğum Tarihi alanları profildeki
      GERÇEK değerlerle dolu gelmeli — boş/varsayılan DEĞİL. Pazarlama
      onayı işaretliyse altında "Kabul tarihi: GG.AA.YYYY SS:DD" satırı
      görünmeli.
- [ ] **Ad/Soyad/Takma isim değiştir → Kaydet.** "Profil güncellendi."
      notu çıkmalı; uygulamayı kapatıp aç (ya da webde aynı hesaba gir) —
      yeni değerler kalıcı olmalı, Setup'taki hesap satırı/avatar menüsü
      de yeni ismi göstermeli.
- [ ] **Takma isim benzersizliği.** Başka bir hesabın kullandığı bir isim
      yaz: "Bu takma isim kullanımda." çıkmalı, KAYDET devre dışı kalmalı.
      Kendi mevcut ismini AYNEN yeniden yazarsan kontrol hiç tetiklenmemeli
      ("Kontrol ediliyor…" görünmemeli).
- [ ] **E-posta değişikliği.** Yeni bir e-posta yaz → Kaydet: "E-posta
      değişikliği için onay bağlantısı gönderildi." notu çıkmalı, hesap
      e-postası HENÜZ değişmemiş olmalı (GoTrue onay linkine kadar).
      Yeni adrese gelen onay linkine tıklayınca değişiklik tamamlanmalı.
- [ ] **Profil + e-posta aynı anda değiştirilirse.** İkisini birden
      değiştirip Kaydet'e bas: PROFİL kısmı e-posta adımından önce zaten
      başarıyla tamamlanmışsa, e-posta adımı bir hata verse bile "Profil
      güncellendi." notu KAYBOLMAMALI (ikisi birden görünmeli).
- [ ] **Pazarlama onayı aç/kapa.** Checkbox'ı işaretle → Kaydet → tekrar
      aç (Setup'a dönüp geri gel): işaretli kalmalı, "Kabul tarihi" o anki
      zamanla dolmalı. Kapat → Kaydet → tekrar aç: kabul tarihi satırı
      kaybolmalı (web'in sunucu-taraflı `marketing_consent_at` trigger'ı
      ile aynı davranış — istemci bu alanı hiç göndermiyor).
- [ ] **E-posta bildirimi tercihi.** Kapat → Kaydet → başka bir hesaptan
      kendine bir arkadaşlık isteği/Canlı davet gönder: bildirim maili
      GİTMEMELİ. Şifre sıfırlama gibi zorunlu maillerin hâlâ geldiğini
      doğrula (bu tercihten etkilenmemeli).
- [ ] **Doğum tarihi doğrulaması.** Geçersiz bir tarih (ör. 31/13/1990)
      yaz → Kaydet: Türkçe hata mesajı ("Doğum ayı geçersiz." vb.) çıkmalı,
      hiçbir şey kaydedilmemeli.
- [ ] **Profil fotoğrafı — seçim + izin.** "FOTOĞRAF DEĞİŞTİR"e bas:
      iOS'ta ilk kez galeri izni istenmeli (`NSPhotoLibraryUsageDescription`
      metni Türkçe görünmeli), Android'de doğrudan galeri açılmalı. Galeriyi
      İPTAL edersen hiçbir şey olmamalı (hata/not/YÜKLENİYOR çıkmamalı).
- [ ] **Profil fotoğrafı — başarılı yükleme.** Bir görsel seç: buton kısa
      süreliğine "YÜKLENİYOR…" gösterip devre dışı kalmalı, ardından
      "Profil fotoğrafı güncellendi." notu + YENİ fotoğraf hem bu modalde
      hem Setup/hesap menüsündeki avatarda görünmeli. Uygulamayı kapatıp
      aç (ya da webde aynı hesaba gir) — fotoğraf kalıcı olmalı.
- [ ] **Profil fotoğrafı — DEĞİŞTİRME (13 Ağustos 2026, Parça 82).**
      Zaten avatarı olan bir hesapta fotoğrafı DEĞİŞTİR: 403 /
      "new row violates row-level security policy" ÇIKMAMALI. (20 Temmuz
      2026'da `security_hardening` SELECT politikasını düşürünce bu iki
      platformda da kırılmıştı; `avatars_owner_read` ile düzeltildi —
      `upsert` var olan satırı görmeyi gerektiriyor.)
- [ ] **Profil fotoğrafı — RLS.** Yüklenen dosyanın gerçekten `avatars`
      kovasında `<kendi-uid>/avatar.<ext>` yoluna gittiğini (Supabase
      Dashboard → Storage) doğrula; başka bir kullanıcının klasörüne
      yazma denemesi (varsa bir test aracıyla) RLS tarafından reddedilmeli.
- [ ] **Profil fotoğrafı — önbellek kırma.** Yeni bir fotoğrafla üzerine
      yaz (aynı hesap, ikinci kez "FOTOĞRAF DEĞİŞTİR"): eski fotoğraf
      önbellekte takılı kalmadan YENİ görsel hemen görünmeli (URL'deki
      `?v=` zaman damgası sayesinde).
- [ ] **Profil fotoğrafı — sınır ve küçültme (13 Ağustos 2026, Parça 83).**
      Galeriden GERÇEK bir telefon fotoğrafı seç (2-10 MB — eskiden bunlar
      reddediliyordu): yükleme BAŞARILI olmalı. Ardından Supabase Dashboard
      → Storage → `avatars` → `<uid>/avatar.*` boyutuna bak: **saklanan
      dosya ~50-150 KB olmalı**, seçtiğin megabaytlar DEĞİL (10 MB yalnızca
      giriş sınırı, yükleme küçültmeden sonra yapılıyor). Avatar ekranda
      bulanık/bozuk görünmemeli. 10 MB'ı aşan bir görselde ise "Görsel
      10 MB'den küçük olmalı." hatası çıkmalı, hiçbir şey yüklenmemeli. Bir resim-DIŞI dosya (galeri buna izin veriyorsa)
      seçilirse "Lütfen bir görsel dosyası seç." hatası çıkmalı.
- [ ] **Profil fotoğrafı — HEIC (Android'de KRİTİK, 13 Ağustos 2026,
      Parça 87).** Android'de galeriden bir **HEIC/HEIF** fotoğraf seç
      (iPhone'dan aktarılmış bir görsel ya da kamerası HEIC'e ayarlı bir
      cihazın kendi çekimi): yükleme BAŞARILI olmalı. Öncesinde
      "Lütfen bir görsel dosyası seç." hatası veriyordu — `image_picker`
      görseli JPEG'e yeniden kodlarken uzantıyı `.heic` bırakıyor, eski kod
      uzantıya bakıp dosyayı resim SAYMIYORDU. iOS'ta bu sorun hiç yoktu
      (çıktı her zaman `.jpg`), yine de bir HEIC seçimiyle regresyon
      kontrolü yap. Kovadaki dosyanın `image/jpeg` olduğunu da doğrula.
- [ ] **Profil fotoğrafı — izin REDDİ (13 Ağustos 2026, Parça 87).**
      Ayarlardan uygulamanın galeri/fotoğraf iznini KAPAT, sonra
      "FOTOĞRAF DEĞİŞTİR"e bas: ekranda **"Fotoğraf seçilemedi. Galeri
      izni verildiğinden emin ol."** hatası çıkmalı. Öncesinde HİÇBİR ŞEY
      olmuyordu (ne hata ne yükleniyor göstergesi) — kullanıcı için
      uygulamanın donduğundan ayırt edilemezdi. İzni geri açıp tekrar
      dene: normal akış çalışmalı.

## 13. k-lig ödül & rütbe sistemi → `mobile/docs/testing-klig.md`

Taşındı (27 Eylül 2026, doküman bütçesi) — bkz. `mobile/docs/testing-klig.md`.

## 14. Hata telemetrisi → `mobile/docs/testing-olcum.md`

Taşındı (27 Eylül 2026, doküman bütçesi) — bkz. `mobile/docs/testing-olcum.md`.

## 15. Canlı liste — düşen istek (21 Ağustos 2026)

> Gerçek vaka: sırası KENDİSİNDE olan bir oyuncu "Devam eden bir Canlı
> oyunun yok." gördü. Ölçüt: **kullanıcı hiçbir zaman gerçek olmayan bir
> şey görmemeli ve iyileşmek için hiçbir şey yapmak zorunda kalmamalı.**

- [ ] **Ağ değişimi listeyi BOZMAMALI:** Canlı sekmesi açıkken WiFi'yi
      kapat (hücresel devrede kalsın). Liste ekranda KALMALI; "Devam eden
      bir Canlı oyunun yok." **ASLA** çıkmamalı.
- [ ] **Kısa kesinti uyarı ÜRETMEZ:** aynı geçiş sırasında "İnternet
      bağlantısı yok" çıkıp kaybolmamalı (1.5 sn'lik doğrulama penceresi).
- [ ] **Gerçek çevrimdışı HÂLÂ çıkar:** uçak modunu aç, birkaç saniye
      bekle → "İnternet bağlantısı yok". Kapat → uyarı kendiliğinden
      kalkmalı ve liste TAZELENMELİ (elle bir şey yapmadan).
- [ ] **"Yüklenemedi" ≠ "internet yok":** sunucu erişilemezken (ör. uçak
      modu değil, bağlantı var ama istek düşüyor) elde hiç liste yoksa
      *"Oyunların şu an yüklenemedi."* + **Tekrar Dene** çıkmalı — "internet
      yok" da "hiç oyunun yok" da ÇIKMAMALI.
- [ ] **Bayat liste notu:** liste bir kez yüklendikten sonra tazeleme
      düşerse liste EKRANDA KALIR ve üstünde küçük **GÜNCELLENEMEDİ** notu
      belirir; bağlantı dönünce not kendiliğinden kalkar.
- [ ] **Kendi kendine iyileşme:** kesinti sırasında ekranı AÇIK bırak,
      hiçbir şeye dokunma; bağlantı dönünce liste **kendiliğinden** gelmeli
      (en geç ~30 sn). Sekme değiştirmek/uygulamayı kapatıp açmak GEREKMEZ.
- [ ] **Girişte doğru sekme:** sırası kendisinde olan bir oyunu varken,
      açılışta ağ bir an kesilse bile "Arkadaşınla" sekmesi açılmalı (düşen
      yükleme bu kararı bir daha TÜKETMEMELİ).

## 16. Oyundan Setup'a dönüş — "← Geri" (21 Ağustos 2026)

- [ ] **Görünür:** Oyun ekranında logonun hemen altında ince, koyu bir
      "← Geri" yazıyor ve tahtanın sol kenarıyla hizalı duruyor.
- [ ] **Dokunuş:** Logoya, logonun hemen üstüne ve "← Geri" yazısına
      dokunmak Setup'a döndürüyor (1 Ekim 2026'dan beri başlık web
      geometrisinde; dokunma alanı başlığın tam boyu — Parça 227).
- [ ] **Başlık dokunuşları (1 Ekim 2026, YENİ GEOMETRİ):** skor kutusuna
      (Canlı oyunda rakibin skor kartı) ve avatara kutunun hafif üstüne/
      altına basınca da açılıyor; "← Geri" yazısının hemen altında artık
      tahta başlıyor (web'deki gibi).
- [ ] **Yatay iPad (1180×820):** raf ve alt düğmeler (PAS GEÇ … TORBA)
      KAYDIRMADAN tam görünüyor — Canlı oyunda sıra sendeyken de, rakipteyken
      de. Tahta web'deki boyunda.
- [ ] **Header bozulmadı:** Skor kutuları logoyla aynı hizada; tahta
      eskisine göre gözle görülür şekilde aşağı kaymadı.
- [ ] **4 kişilik + girişli hesap:** Avatar/GİRİŞ ile etiket çakışmıyor,
      skor kutuları kırpılmıyor (dar telefonda da).
- [ ] **Canlı oyunda da var:** Aynı etiket Canlı oyun ekranında da
      görünüyor ve oradan Canlı listesine döndürüyor.

## 17. Giriş varsayılanı — hangi sekme açılıyor (21 Ağustos 2026)

- [ ] **YZ boş + Canlı oyun var:** Devam eden YZ oyunu OLMAYAN, ama devam
      eden Canlı oyunu OLAN bir hesapla gir → "Arkadaşınla" açık gelmeli,
      sıra kendisinde olmasa bile.
- [ ] **YZ oyunu varsa kaçırılmaz:** Devam eden bir YZ oyunu VARKEN ve
      Canlı'da bekleyen iş YOKKEN gir → "Yapay Zeka ile" açık gelmeli.
- [ ] **Bekleyen iş her şeyin önünde:** Sırası kendisinde bir Canlı oyun ya
      da bekleyen davet varsa, YZ oyunu olsa bile "Arkadaşınla" açılmalı.
- [ ] **Elle seçim ezilmiyor:** Açılıştan sonra elle "Yapay Zeka ile"ye geç,
      birkaç dakika bekle (Realtime/öne dönüş tazelemeleri) → sekme
      kendiliğinden Canlı'ya ATLAMAMALI.
- [ ] **Ağ kesintisi kararı yakmıyor:** Uçak modunda aç, sonra bağlantıyı
      geri ver → doğru sekme yine de açılmalı (karar düşen istekte
      tüketilmez).

**Arka plandan dönüş de bir "giriş" (Parça 124 — 21 Ağustos 2026'da
yazıldı, 4 Eylül 2026'da kurtarıldı).** Varsayılan artık hesap başına DEĞİL,
**ekrana giriş başına** bir kez uygulanıyor; uzun bir aradan sonra öne dönmek
de giriş sayılıyor (eşik 5 dakika). Risk dengede: eşik yanlış tarafa düşerse
kullanıcı bilerek oturduğu sekmeden koparılır, o yüzden negatif eşleri de koş.

- [ ] **Uzun dönüş sekmeyi açar.** Girişli hesapla Setup'ta **"Yapay Zeka
      ile"** sekmesinde dur, uygulamayı arka plana al. Bu arada karşı taraf
      (T2) hamle yapsın ya da davet göndersin. **5 dakikadan uzun** bekleyip
      uygulamaya dön: **"Arkadaşınla" sekmesi kendiliğinden açılmalı**
      (bekleyen davet varsa "Oyun Davetleri" alt sekmesiyle).
- [ ] **Negatif eş — kısa kesinti sekmeyi DEĞİŞTİRMEZ.** Bildirim bandını
      aşağı çekip kapat, ya da uygulamadan çıkıp birkaç saniye sonra dön:
      sekme aynı kalmalı (yalnızca rozet güncellenebilir). iOS'ta bu
      `inactive` üretiyor — süre kısa olduğu için eşiği geçmemeli.
- [ ] **Negatif eş — bekleyen iş yokken dönüş de yerinden etmez.** Canlı'da
      hiçbir davet/hamle beklemiyorken 5+ dakika uzaklaşıp dön: "Yapay Zeka
      ile" sekmesinde kalmalısın.
- [ ] **Alt sekme de aynı kuralı izliyor.** "Arkadaşınla → Son Oynananlar"da
      dururken uygulamayı 5+ dakika arka plana al, bu arada T2 sana DAVET
      göndersin, dön: "Oyun Davetleri" alt sekmesi açılmalı. Davet yokken
      (yalnızca sıra sende) alt sekme DEĞİŞMEMELİ — bu bilinçli.
- [ ] **Oyun ekranı etkilenmiyor.** Açık bir Canlı oyunda uzun süre arka
      planda kalıp dön: tahta/sıra normal tazelenmeli, hiçbir sekme/ekran
      değişimi olmamalı (bu kural yalnızca Setup ve Canlı sekmesinde).

## 18. Telemetri → `mobile/docs/testing-olcum.md`

Taşındı (27 Eylül 2026, doküman bütçesi) — bkz. `mobile/docs/testing-olcum.md`.

## 29. YZ robot avatarı — daire içinde ortalı mı (15 Eylül 2026, Parça 210)

Kullanıcı bildirdi: *"YZ robot avatarı iPhone ve iPad'de ortalı değil."*
Ekran görüntüsünden ölçüldü (daire maskesi): mürekkep **yatayda 0,131 em
sola, dikeyde 0,083 em aşağı** kaçıyordu — Apple Color Emoji'nin glif
kutusu mürekkebe göre asimetrik. Telafi ölçülen değerin tersi ve YALNIZCA
Apple platformlarında uygulanıyor.

⚠ **Otomatik test bunu KANITLAYAMAZ** — Apple Color Emoji `flutter test`
ortamında yok; `avatar_emoji_nudge_test.dart` yalnızca telafinin doğru
platformda, doğru büyüklükte ve layout'a dokunmadan uygulandığını kilitler.
**Gözle doğrulama tek yol.**

⬜ **29.1** Setup → "SON OYNANANLAR": robot avatarları dairenin içinde
**yatayda ve dikeyde ortalı** görünmeli (kart listesini yakınlaştırarak bak).
⬜ **29.2** Aynı kontrol **oyun ekranının üst şeridinde** ve **oyun sonu
modalında** (aynı `PlayerAvatarRow`, farklı boyut — telafi em tabanlı,
yani boyutla ölçeklenmeli).
⬜ **29.3** iPad'de tekrarla (aynı font, farklı yoğunluk).
⬜ **29.4** ⚠ **Android'de de bak** — orada telafi UYGULANMAZ (Noto Color
Emoji zaten ortalı). Android'de robot kaymış görünüyorsa telafi yanlışlıkla
her platforma açılmış demektir.
⬜ **29.5** Avatarın yanındaki **puan sütunu** (`122 97 93 87`) her avatarın
tam altında kalmalı — telafi yalnızca boyama; hizayı bozarsa `Transform`
yerine layout'a sızmış bir değişiklik var demektir.

## 28. Oyun ORTASINDA giriş — ad + "Devam Eden Oyunlar" (15 Eylül 2026, Parça 207)

Kullanıcı cihazda buldu (1.1.0/665): misafir olarak başlanan oyunun
ortasında giriş yapılınca (a) oyun sonu ekranı hâlâ **"Misafir"** diyordu,
(b) Setup'ta AYNI oyun, girişin yapıldığı ANIN skorlarıyla, bir daha
güncellenmeyen bir "Devam Eden Oyun" olarak kalıyordu.

⚠ **Otomatik testler bu akışın İSKELETİNİ kapatıyor**
(`game_session_host_test.dart` + `setup_screen_test.dart`), ama gerçek giriş
penceresi, gerçek Supabase oturumu ve gerçek `local_game_saves` satırı
yalnızca cihazda görülür — özellikle **bulut satırının BAŞKA bir yüzeyde
(web) de kaybolduğu** kısmı.

⬜ **28.1** Misafir olarak (girişsiz) 2 kişilik bir YZ oyunu başlat, en az
iki tam hamle oyna.
⬜ **28.2** Oyun ekranındaki **GİRİŞ** düğmesinden giriş yap. Oyun ekranı
kapanmamalı, tahta/raf/skorlar aynı kalmalı.
⬜ **28.3** Üstteki skor kutusunda adın **"Misafir" değil hesap adın**
olmalı (anında, profil yüklenir yüklenmez).
⬜ **28.4** Oyunu bitir. Oyun sonu ekranında sıralama satırında **hesap
adın** görünmeli.
⬜ **28.5** "← Geri" ile Setup'a dön: **"Devam Eden Oyunlar" listesinde bu
oyundan HİÇBİR iz olmamalı** (asıl regresyon buydu — oyun listede "sıra
sende" olarak duruyordu).
⬜ **28.6** Aynısını yarıda bırakarak: giriş yaptıktan sonra birkaç hamle
daha oyna, sonra "← Geri" ile çık. Listede **TEK** satır olmalı ve skorlar
**son** hamleyi göstermeli (girişin anını değil).
⬜ **28.7** Aynı hesapla **web'de** (kelimeki.com) Setup'a bak: 28.6'daki
oyun orada da tek satır ve aynı skorlarla görünmeli — `local_game_saves`
cihazlar arası.
⬜ **28.8** Ters yön: girişliyken oyuna gir, oyunun ortasında **çıkış** yap.
Oyun devam etmeli; Setup'a dönünce misafir "Devam Eden Oyun" satırı
görünmeli. (Web ile aynı bilinçli davranış: hesabın bulut satırına
dokunulmaz, 7 günlük süpürmeye kalır.)
⬜ **28.9** Sahadaki kalıntı: bu sürümden ÖNCE doğmuş hayalet satır varsa
listede duruyor olabilir — açıp bitirmek onu düşürür.
## 31. Hata metinleri — ham makine çıktısı ekrana düşmüyor (13 Eylül 2026, Parça 205)

Vaka: kullanıcı App Store ekran kaydı çekerken giriş penceresinde ham
`{"message":"Gateway Timeout"}` gördü. `friendlyErrorMessage`
(`util/error_message.dart`) bunu kapatıyor, ama asıl risk TERS yönde —
sunucunun Türkçe redlerini de yutmuş olmak. **Aşağıdaki iki madde bir arada
koşulmalı; ikincisi olmadan birincisi yanlış güven verir.**

- [ ] **Ham metin YOK:** uygulamayı uçak moduna alıp giriş yapmayı dene,
      sonra bir Canlı oyunda mesaj göndermeyi dene. Görülen metin her zaman
      Türkçe bir cümle olmalı — `{`, `Exception`, `PGRST`, `details:`,
      İngilizce bir cümle GÖRÜNMEMELİ.
- [ ] **Sunucunun Türkçe reddi HÂLÂ görünüyor** (regresyon kontrolü): Canlı
      bir oyunda sıra RAKİPTEYKEN hamle göndermeyi dene → ekranda
      **"Sıra sende değil."** yazmalı. "Bir sorun oluştu" yazıyorsa P0001
      dalı kırılmış demektir (SQLSTATE yolda düşüyor) — kapı
      `error_message_parity_test.dart`.
- [ ] **Telemetriye düşüyor:** yukarıdaki ilk maddeden sonra admin panelinin
      "Hatalar" sekmesinde `hata-metni:giris` / `hata-metni:mesaj` bağlamlı
      bir satır olmalı. **Yoksa ham metin gerçekten KAYBOLUYOR demektir** —
      düzeltmenin tüm gerekçesi ham metnin telemetriye yazılmasıydı.

## 26. iPad'de MANZARA (9 Eylül 2026 — App Store'un dayattığı yeni yüzey)

🔴 **ÖNCELİK: iPad birinci sınıf yüzey.** Kullanıcı kararı, sözleri
birebir: *"Ipad olmazsa olmaz. Bu oyunun en iyi oynandığı yer orası."*

✅ **DÜZEN KARARI VERİLDİ (9 Eylül 2026) — mevcut düzen kalıyor**
(`docs/decisions/roadmap-arsiv.md` → §25). Kullanıcı, sözleri birebir: *"Eğer Apple açısından
sıkıntı yoksa bazı ekran tiplerinde alt kısımda boşluk kalması ok. Sonuçta
her ekran tipine göre ekran design etmek çok maliyetli bir iş olur ve riskli
olur."* Apple tarafı ölçüldü: 2.4.1'de letterboxing/"ekranı tam kullan"
yasağı YOK, tek sert kapı olan 90474 kapandı.

⚠ **Bu, aşağıdaki listenin OKUNUŞUNU değiştiriyor:** soru artık *"iyi mi?"*
değil, **"kırılmıyor mu?"**. Kenar/alt boşluğu bir BULGU DEĞİL — bilinçli
kabul. Bulgu sayılacak olanlar: taşma (sarı-siyah şerit), erişilemeyen
buton/raf, kesilen modal, dönüşte bozulan durum.

⚠ **Bu madde bir özellik isteğinden değil, Apple'ın REDDİNDEN doğdu.**
İmzalı `.ipa` üretildi ve yüklemede reddedildi (90474): iPad'i destekleyen
bir uygulama `UISupportedInterfaceOrientations~ipad` altında DÖRT yönelimi
birden bildirmek zorunda. `Info.plist` buna göre güncellendi.

**Sonucu:** uygulama iPad'de artık **döndürülebilir**. `main.dart`in
`setPreferredOrientations([portraitUp])` kilidi iPhone'da tutuyor, ama
çoklu göreve açık bir iPad uygulamasında iOS o kilidi yok sayıyor
(`UIRequiresFullScreen` ile kapatmak modern SDK'larda güvenilir değil).
**Portta manzara için ayrı bir düzen YOK** — web'deki `LandscapeHint`in
karşılığı hiç port edilmedi.

Yani bu, hiç bakılmamış bir yüzey.

⚠ **Taşma/erişilebilirlik yarısı ARTIK OTOMATİK** (10 Eylül 2026):
`mobile/app/test/ipad_layout_test.dart` üç ölçüde (portre 1032×1376 ·
manzara 1376×1032 · Split View 458×1032) taşmayı, tahta/rafın ekranın
içinde kalmasını ve `OYNA`/`PAS GEÇ`/`OYUNU BAŞLAT` erişilebilirliğini
kilitliyor — her push'ta, saniyeler içinde. **Aşağıdaki "otomatik" işaretli
maddeler için cihaz turu bir DOĞRULAMA, keşif değil.**

⚠ **Gerçek simülatörde ölçüm DENENDİ ve ELENDİ:** iPad simülatörü
döndürülemiyor, sebebi iOS'un kendi hatası — `UISceneErrorDomain Code=101
"The current windowing mode does not allow for programmatic changes to
interface orientation."` Yani çoklu göreve açık bir iPad uygulamasında
`setPreferredOrientations` iki yönde de geçersiz. **Cihazda gerçek dönüşü
görebilecek tek yer SENSİN** (kayıt: `docs/decisions/roadmap-arsiv.md` → §25).

⬜ **KAPI (10 Eylül 2026): derleme henüz hiçbir cihazda YOK.** `1.0.9 (616)`
App Store Connect'te *"Ready to Submit"* duruyor ama `INTERNAL TESTING`
altında grup olmadığından kurulamıyor. Bu tur o grup açılınca koşulur —
adımlar `mobile/docs/test-ortamlari.md` → TestFlight kurulumu, adım 6.

iPad'de TestFlight derlemesiyle:

- [ ] Uygulamayı **yan çevir** — açılıyor mu, çöküyor mu?
      *(otomatik DEĞİL — programatik dönüş imkânsız, bu madde tamamen
      cihazda: açılıyor mu, dönüşün hissi nasıl.)*
- [ ] **Oyun ekranı:** tahta sığıyor mu, raf ve butonlar erişilebilir mi,
      taşma (sarı-siyah şerit) var mı? *(otomatik: üç ölçüde de
      kilitli.)*
- [ ] **Setup ekranı:** liste ve formlar okunabilir mi? *(otomatik:
      taşma + `OYUNU BAŞLAT` erişilebilirliği.)*
- [ ] **Modallar** (Skor Kartı, Nasıl Oynanır, kelime anlamı): dikey alan
      daralınca kesiliyor mu? (`KModal`ın gövdesi kaydırılabilir, ama
      klavye açıkken daralma vakası kayıtlı — bkz. `mobile/CLAUDE.md`)
      *(otomatik: yalnızca "Nasıl Oynanır" ve yalnızca taşma. **Klavye
      açık hâli YOK** — o yalnızca cihazda görülür ve kayıtlı vaka tam
      orada.)*
- [ ] **Split View / Slide Over:** üçte bir genişlikte düzen ne oluyor?
      *(otomatik: yalnızca onun ÜRETTİĞİ ölçü (458×1032) — gerçek Split
      View jesti, ikinci uygulama ve sürüklenebilir ayraç cihazda.)*
- [ ] Portreye geri dönünce her şey eski hâline dönüyor mu? *(otomatik
      DEĞİL — dönüşün kendisi programatik olarak tetiklenemiyor.)*

⚠ **Bulgular kötüyse üç seçenek var ve üçü de kararlıdır:** (a) manzara
için düzen eklemek, (b) `TARGETED_DEVICE_FAMILY`yi `"1"`e çekip iPad
desteğini bırakmak (ama mağaza vitrininde iPad seti var, o da düşer),
(c) manzarada bilgilendirici bir ekran göstermek (web'in `LandscapeHint`
deseninin portu). Karar ölçümden SONRA verilir.

## 30. Kayıt onayı — kırmızı uyarı + onay linkinin pencereyi kapatması (16 Eylül 2026, Parça 211)

⚠ **Numara geçici:** §27'yi #547 ve #554 ayrı ayrı, §28-§29'u #557
kullanıyor; dördü de merge bekliyor. Bu bölüm merge SIRASINA göre yeniden
numaralandırılmalı — çakışma `main`'de değil, bekleyen PR'lar arasında.

Web yarısı (#561) `main`'de ve CANLIDA; buradaki kontroller **portun**
aynı davranışı kazandığını doğrular. Gerçek bir e-posta kutusu gerekiyor.

- [ ] **Kırmızı uyarının metni.** Kayıt formunu doldur → "KAYIT OL".
      Pencere giriş moduna döner ve kırmızı satır çıkar, tamamı **KALIN ve
      BÜYÜK HARF**: *"**LÜTFEN E-POSTANIZI KONTROL EDİP DOĞRULAMA YAPIN.**"*
      ("Hesap oluşturuldu." 26 Eylül 2026'da kaldırıldı).
- [ ] ⚠ **Türkçe harflere bak:** `EDİP` noktalı **İ**, `LÜTFEN`/`DOĞRULAMA`
      Türkçe harfleriyle. `EDIP` görüyorsan biri metni `toUpperCase()`e
      bağlamış demektir (Dart'ın varsayılanı Türkçe'de i→I yapar).
- [ ] **Onay linki pencereyi KAPATIR (asıl madde).** Yukarıdaki kırmızı
      uyarı EKRANDAYKEN uygulamayı kapatma; telefonun mail uygulamasından
      onay bağlantısına bas. Uygulama öne gelip oturum kurulduğunda
      *"onay verin"* penceresi **kendiliğinden kapanmalı** — elle
      kapatmak GEREKMEMELİ ve arkada Setup görünmeli, adın üst şeritte
      belirmeli.
- [ ] **Ters yön (kapanma fazla hevesli olmasın):** pencere açıkken
      uygulamayı arka plana al, geri dön — oturum AÇILMADIĞI için pencere
      YERİNDE durmalı. Aynı şekilde "Şifremi Unuttum" → "Bağlantı Gönder"
      sonrası altın renkli bilgi satırı çıkar ve pencere kapanmaz.
## 27. Taş değiştirme sınırı — torbada kalan kadar (14 Eylül 2026, Parça 206)

Kullanıcı raporuyla (Asnmzr) bulundu. ⚠ **Sunucu yarısı 14 Eylül'den beri
CANLIDA, port yarısı bu PR'da** — yani Canlı oyun eski pakette bile doğru
davranır, YEREL oyun ancak bu sürümle düzelir. İkisini ayrı ayrı sına.

Kurulum: torbanın 7'nin altına inmesi için oyunu sona doğru götür (Torba
penceresi kalan sayıyı yazıyor).

- [ ] **Yerel/YZ oyunu (bu sürümün asıl kanıtı):** torbada 4 taş varken
      "Değiştir" → 5. taşa dokunulduğunda taş SEÇİLMİYOR ve *"Torbada 4 taş
      var — en fazla 4 taş değiştirebilirsin."* çıkıyor.
- [ ] Seçimi 4'ten 3'e düşür → uyarı kayboluyor, "Değiştir (3)" çalışıyor.
      ⚠ Ters yön: swap modunun kendi ipucu (*"Değiştireceğin taşları seç…"*)
      ilk dokunuşta SİLİNMEMELİ — dar temizleme tam bunun için.
- [ ] Değişim sonrası Torba sayısı DEĞİŞMİYOR (4 kalmalı), raf 7 taş.
- [ ] **Canlı oyun:** aynı senaryo, aynı metin. ⚠ Sınırın ALTINDAKİ bir
      değişim (torba 4, seçim 2) sunucuda REDDEDİLMEMELİ.
- [ ] **YZ (Canlı):** torba 7'nin altındayken YZ'nin tıkandığı bir tur
      yakalanırsa YZ **pas geçmiyor**, taş değiştiriyor (hamle geçmişinde
      `Değiştirme`). ⚠ Bu, `play-ai-turn`ün dilimleyen sürümünün sahadaki
      tek kanıtı — eksik olsaydı YZ sessizce pas geçerdi, hata görünmezdi.

## 24. Push bildirimleri + derin bağlantılar → `mobile/docs/testing-bildirimler.md`

Bildirim izni akışı, `push_tokens` yaşam döngüsü, bildirimin düşmesi/dokunma
ve kayıt onayı linkinin uygulamaya dönüşü AYRI bir dosyada (Parça 158):
maddelerin çoğu **Play kanalından kurulmuş imzalı bir derleme** istiyor, yani
CI'nın debug-imzalı `.apk`'sıyla koşulamaz. Hangi maddenin hangi derlemede
test edilebildiği o dosyanın başındaki tabloda.

## 32. Kaynak Hunisi → `mobile/docs/testing-olcum.md`

Taşındı (27 Eylül 2026, doküman bütçesi) — bkz. `mobile/docs/testing-olcum.md`.

## 33. Huni v2 + Cihaz kartları → `mobile/docs/testing-olcum.md`

Taşındı (27 Eylül 2026, doküman bütçesi) — bkz. `mobile/docs/testing-olcum.md`.

## 34. Yarım kalan oyun hatırlatması (1 Ekim 2026, `[Sonraki sürüm]` taslak PR)

Telefonun KENDİSİNE kurulan tek yerel bildirim (sunucu yok) — misafire de
çalışır. Kurallar `util/unfinished_reminder.dart`, akış
`data/unfinished_game_reminder.dart`, native uç `YarimOyunHatirlatmasi.kt` +
`AppDelegate.swift` (`kelimeki/hatirlatma`). Zaman: ayrılıştan en az 12 saat
sonraki ilk 19:00. ⚠ Bu turu beklemeden koşmak için 19:00'u test sırasında
geçici olarak öne çekme; aşağıdaki maddeler ayrılış saatini seçerek koşulur
(ör. 07:00'de ayrıl → aynı gün 19:00).

- [ ] **İzin kartı — MİSAFİR:** bildirim izni hiç verilmemiş cihazda misafir
      olarak YZ oyununda en az 2 tur oyna, logoyla çık → *"Oyunun yarım
      kaldı — Yarın akşam bir kez hatırlatalım mı?"* kartı. **ŞİMDİ DEĞİL**
      sistem diyaloğunu AÇMAZ; **HATIRLAT** açar.
- [ ] **Hiç oynanmamış oyun (turnCount < 2)** çıkışında kart ÇIKMAZ.
- [ ] **"Bildirimler kapalı" kartı (2 Ekim 2026, 1.1.3):** telefon
      ayarlarından Kelimeki bildirimlerini KAPAT → yarım oyundan logoyla çık →
      *"Bildirimler kapalı"* kartı (AYARLARI AÇ / ŞİMDİ DEĞİL). AYARLARI AÇ
      doğrudan uygulamanın BİLDİRİM sayfasını açar (Android 8+ / iOS 16+;
      daha eskide genel uygulama ayarı). Bildirimi aç, uygulamaya dön →
      hatırlatma KURULUR (saatini bekle, düşmeli). Açmadan dönersen hiçbir
      şey olmaz. iOS'ta izin bir kez REDDEDİLDİYSE de bu kart çıkar (Apple
      bir daha sormuyor).
- [ ] **Kart sayacı Canlı kartıyla ORTAK:** iki kart toplamda en fazla üç kez,
      aralarında yedi gün.
- [ ] **Bildirim düşüyor:** izin verilmiş cihazda yarım oyundan çık, uygulamayı
      KAPATMADAN arka plana al ve saati bekle → panelde *"Oyunun yarım kaldı"*.
      Dokununca uygulama açılır, Setup'ta "Devam Eden Oyun" kartı görünür.
- [ ] **GERÇEK KULLANICI YOLU — uygulamayı KAYDIRIP KAPAT (6 Ekim 2026, kullanıcı):** oyun
      ekranındayken (en az 2 tur) uygulama değiştiriciden uygulamayı yukarı at,
      uygulamayı bir daha AÇMA → ayrılıştan en az 12 saat sonraki ilk 19:00'da
      bildirim düşmeli. Reklamdan gelen kullanıcı oyunu bırakınca tam böyle yapıyor;
      "arka planda açık tut" maddeleri bu yolu SINAMAZ. ⚠ Android'de üretici
      katmanı (Xiaomi/Huawei/Oppo…) kaydırınca alarmı silebilir — en az bir iOS ve
      bir Android (farklı marka) cihazda koş, sonucu cihaz modeliyle yaz.
- [ ] **Telefonu bırakarak ayrılmak da kurar:** oyun ekranındayken (logoya
      basmadan) ana ekrana dön → bildirim yine düşer.
- [ ] **Erken dönüş iptal eder:** kurulduktan sonra saatinden ÖNCE uygulamayı
      aç → bildirim GELMEZ.
- [ ] **İzin diyaloğu kendi hatırlatmasını iptal ETMEZ:** ilk izin verişte
      (sistem diyaloğundan dönüşte) kurulan hatırlatma yine düşmeli
      (`_HomeGate._gizlendi` koşulu).
- [ ] **Aynı oyun bir kez:** bildirim düştükten sonra uygulamayı açıp aynı
      oyundan tekrar çık → ikinci bildirim YOK. Yeni bir oyunda yine var.
      ⚠ 1.1.4'ten beri "düştü" = platform GÖSTERDİ (12 Ekim 2026, Parça 241);
      bildirim görünmeden saat geçtiyse aynı oyun YİNE hatırlatılır.
- [ ] **Teşhis satırı (1.1.4):** yarım oyundan logoyla çık → Setup'ın en
      altındaki satırda `hatırlatma GG.AA 19:00` görünür (platform isteği
      gerçekten bekletiyor). `hatırlatma KURULAMADI` görünürse kurma
      platformda BAŞARISIZ — ekran görüntüsünü yolla. Günlerce beklemeden
      kurulup kurulmadığını anlamanın yolu bu.
- [ ] **Oyun bitince iptal:** hatırlatma kuruluyken oyuna dön ve bitir → GELMEZ.
- [ ] **Bilinen sınır (Android):** cihaz yeniden başlatılırsa bekleyen
      hatırlatma silinir — hata DEĞİL, bilinçli (BOOT_COMPLETED alıcısı yok).
- [ ] **iOS:** aynı maddeler; uygulama ÖNDEYKEN zamanı gelirse iOS bildirimi
      göstermez (beklenen — kullanıcı zaten oyunda).
- [ ] **Ölçüm satırları (11 Ekim 2026):** kart/izin/kurma/izinsiz-düşme olayları
      `reminder_events`e düşer — maddeler `mobile/docs/testing-olcum.md` §34.

## 35. Hamle Avı (3 Kasım 2026, ROADMAP #48 — `[Sonraki sürüm]` taslak PR, Parça 256)

Otomatik kapsam: `hamle_avi_parity_test` + `hamle_avi_screen_test`. Cihazda elle (web ikizi: kök `TESTING.md` §9):

- [ ] Setup'ta (misafir formu, girişli liste, Arkadaşınla sekmesi) en üstte "🎯 HAMLE AVI · 3 dk · en iyi hamleyi bul" satırı + kırmızı "YENİ" balonu + altında "YA DA BİR OYUN KUR" ayırıcısı. **375 pt iPhone (SE / Display Zoom):** `OYUNU BAŞLAT` kaydırmayla ulaşılıyor mu? (bilinçli takas, Parça 256)
- [ ] **"Bir daha gösterme" işaretliyken** girişte oyun KENDİLİĞİNDEN başlamaz: kısa kutu (tek cümle + VAZGEÇ/BAŞLA, madde ve onay kutusu yok), süre 3:00'da durur; "Sonraki" ile gelen bulmaca doğrudan başlar (7 Ara 2026, Parça 267).
- [ ] **Bulamayınca** (süre bitince) doğru hamle tahtada SİLİK taşlarla görünür (sonuç penceresinin arkasında da, KAPAT'tan sonra da); taşlara dokunmak hücreye geçer, raf dolu kalır.
- [ ] Giriş → tanıtım penceresi (3 madde + "Bir daha gösterme"); süre 3:00'da DURUR, "BAŞLA" ile akar; "VAZGEÇ" bulmacayı yakmaz.
- [ ] **Süre biterken parmak taşın üzerindeyken** (savunma amaçlı; hata webde görüldü, portta GÖZLENMEDİ — Parça 256): hayalet taş/rafta boşluk KALMAMALI, sonraki bulmacada da. **Sürükleme gerçek parmakla:** raftan tahtaya, konmuş taşı taşıma/rafa bırakma, ıskalama kurtarma, çift dokunuş zoom + pan; joker (harf penceresi). Sürüklerken sayfa kaymaz.
- [ ] Doğru hamle → "Tebrikler! 🎯", Seri +1; daha düşük geçerli hamle → "N puan aldın — daha iyisi var", pozisyon başa döner, süre SÜRER.
- [ ] Süre bitince "Üzgünüz" → KAPAT → doğru hamle tahtada; ⚠ **donma süresini ölç** (Dart çözücüsü ana izolatta senkron; kabul ≤ ~1 sn, fazlaysa `compute` ile izolata alınmalı — ROADMAP #48). Kelimelere dokununca anlam açılır.
- [ ] Seri > 0 iken ÇIK/logo/geri tuşu → "Serin sıfırlanır" uyarısı; ÇIK → seri 0, rekor korunur.
- [ ] Üye: rekor/görülenler başka cihazda da gelir; çevrimdışı oynayıp bağlanınca eşitlenir. Misafir: yalnızca cihazda.
- [ ] **Ölçüm:** her bulmaca için TEK satır `hamle_avi_events` (`platform=ios|android`, `app_version` dolu, `source='prod'` yalnızca release derlemede, `user_id` kolonu YOK); admin "Hamle Avı" kartında uygulama oyuncusu görünür.
- [ ] **Gizlilik/Yardım:** Gizlilik Politikası §2/§5/§6'da Hamle Avı cümleleri + "dokuz durum"; "Nasıl oynanır › Detaylı Kurallar"da "Hamle Avı" bölümü.
- [ ] Hesap silme (test hesabıyla, kullanıcı yapacak): hesapta Hamle Avı rekoru varken sil → `hamle_avi_stats` satırı gitti mi (FK cascade).

## Test ortamları ve derleme dağıtımı → `mobile/docs/test-ortamlari.md`

Web derlemesi (tarayıcı test ortamı), **FAZ B — cihaza özel tur (iOS +
Android)**, TestFlight kurulumu ve Appetize.io emülatörü 25 Ağustos
2026'da bu dosyadan **`mobile/docs/test-ortamlari.md`**'ye taşındı (kök
`CLAUDE.md` → "Doküman Boyutu Bütçesi"; bu dosya uyarı bandındaydı).
İçerik AYNEN duruyor — kesme noktası içeriğin türü: burası her sürüm önce
baştan koşulan KONTROL LİSTESİ, orası "nereden/nasıl koşulur" bilgisi.

## 14-25. Etkileşim ve görünüm turları (tarihli) → `mobile/docs/testing-ux-turlari.md`

Sürükleme eşiği · dokunma hedefleri (üç tur) · "Yükleniyor…" · "← Geri"nin
yeni yeri · tahta açılışı · taslak sürerken kelime anlamı · hesap silme ·
nömorfik dekor önbelleği · "Buradan başla" balonu · sistem yazı boyutu ·
tahta zoom'u 3 Eylül 2026'da bu dosyadan **`mobile/docs/testing-ux-turlari.md`**'ye
taşındı (kök `CLAUDE.md` → "Doküman Boyutu Bütçesi"; bu dosya uyarı
bandındaydı). İçerik AYNEN duruyor, bölüm numaraları korundu — kesme
noktası içeriğin türü: burası her sürüm baştan koşulan ÖZELLİK listesi,
orası belirli bir Parça'nın gerilemediğini doğrulayan TARİHLİ turlar.

## 36. Uygulama içi puan isteği (20 Kasım 2026, ROADMAP #42 — `[Sonraki sürüm]` taslak PR, Parça 258)

⚠ OS penceresi yalnızca GERÇEK cihazda ve mağaza kurulumunda görülür; yan yüklenmiş `.apk`da Play pencereyi vermez, TestFlight'ta pencere çıkar ama yorum gönderilemez.

- [ ] Yeni kurulumda ilk iki oyunda (kazanılsa bile) pencere ÇIKMAZ.
- [ ] 3. biten oyunu KAZANINCA (kutlama penceresi yoksa) oyun sonu penceresi kapandıktan sonra OS puan penceresi çıkar (iOS: çıkmayabilir, kota OS'ta).
- [ ] Kaybedilen/teslim edilen oyunda çıkmaz.
- [ ] Çıktıktan sonraki oyunlarda 120 gün boyunca tekrar çıkmaz.
- [ ] Canlı oyun kazancında da aynı kural (iki ekran).

## 37. Oyun sonunda rafta kalan joker −10 (24 Kasım 2026 — `[Sonraki sürüm]` taslak PR, Parça 260)

⚠ Canlı oyun maddeleri SQL migration'ı UYGULANDIKTAN sonra anlamlı (kesim günü).

- [ ] *(26 Kas 2026: iPhone turunda GÖRÜLMEDİ — kullanıcı oyunu kendisi bitirdi, bu yüzden senin rafındaki jokerin −10'u sınanmadı; rakibin bitirdiği bir oyun gerek.)* Yerel oyun: rafında joker varken rakip (YZ) oyunu bitirince bitiş ekranında senin "Kalan" sütunun `-10` (+ varsa diğer taşların puanı), Toplam buna göre.
- [ ] İki joker kalırsa `-20`. Skor 10'un altındaysa Toplam 0'a iner, eksiye düşmez.
- [ ] Oyunu SEN bitirirsen rakibin rafındaki joker rakibe `-10` yazar, sana EKLENMEZ.
- [ ] Yardım → "Oyunun Sonu": "Elinde kalan joker en değerli harf gibi sayılır…" paragrafı var.
- [ ] Canlı oyun (migration sonrası): bitiş ekranındaki "Kalan" satırı ile Toplam tutuyor.
- [ ] **Son-raf joker balonu (25 Kasım 2026, Parça 261):** torba BOŞALDIKTAN sonra sıra sana geçtiğinde rafında joker varsa rafın ÜSTÜNDE mavi balon çıkar: "Tek veya çift jokerle bit, +25/50 puan bonus kazan. Ama dikkat, elinde kalırsa -10 puan yazar." ~7 sn (diğer balonlardan UZUN) kalır, taş koymaya başlayınca erken kapanır, aynı cihazda bir daha ÇIKMAZ. Rafa dokunma/sürükleme balonun varlığında da çalışmalı. Rakibin sırasında, torba doluyken ya da jokersiz rafta ÇIKMAMALI. Hem yerel/YZ hem Canlı oyunda dene. — ✅ **iPhone TestFlight'ta DOĞRULANDI (kullanıcı bildirdi, 26 Kas 2026; balon yalnızca 1.1.7'de var): balon çıktı, metin DOĞRU, ~7 sn kaldı.** Yalnızca "taş koymaya başlayınca kapanır" ayrıntısı bildirilmedi.

## 38. Kaybeden misafire kayıt çağrısı + üyelik kutusu maddeleri (27 Kasım 2026 — `[Sonraki sürüm]` taslak PR)

⚠ Bayrak CİHAZDA tutulur: her denemede uygulamayı silip yeniden kur (ya da veriyi temizle) — yoksa çağrı bir daha çıkmaz.

- [ ] Misafir, yeni kurulum, YZ'ye KAYBET: oyun sonu penceresinde "Oyun bitti. Sonraki oyunlarının puanı k-lig sıralamasına girsin, geçmişin saklansın: hemen giriş yap." çıkar; **"hemen giriş yap"** vurgulu ve dokununca giriş penceresi açılır.
- [ ] Aynı cihazda İKİNCİ oyun (kaybet ya da kazan): çağrı BİR DAHA ÇIKMAZ.
- [ ] Misafir, yeni kurulum, İLK oyunu KAZAN: eski "Tebrikler, ilk puanını kazandın…" metni çıkar (DEĞİŞMEDİ).
- [ ] Girişli kullanıcı kaybedince bu çağrı ASLA çıkmaz.
- [ ] Setup → misafir → "Neden Ücretsiz Üye Olmalıyım?": 2. madde "Puanların k-lig sıralamasına girsin, skorların saklansın", 4. madde "Bir cihazda başla, öbüründen kaldığın yerden devam et". Web ile aynı metin.
- [ ] Büyük yazı ölçeğinde (1.3) çağrı satırı kesilmiyor/taşmıyor (kutlama kutusu saran bir cümle).
- [ ] **Hamle Avı kartı (28 Kas 2026):** sağdaki `›` yerine yeşil oynat üçgeni; "SIRA SENDE" yanındaki üçgenle aynı renk/şekil, kartın sağ iç kenarında ve dikeyde ortada. Web (390 px) ile aynı yerde.

## 39. Hamle Avı çözülen bulmaca sayacı (27 Kasım 2026, ROADMAP #51 ön adımı — `[Sonraki sürüm]` taslak PR, Parça 263)

> Web ikizi: kök `TESTING.md` §12. Sunucu migration'ı CANLI (`20261127094405`).

- [ ] Giriş yapmış hesapla Hamle Avı'nda 2 bulmacayı çöz, 1'i süre doldurarak kaçır. Supabase'de `select cardinality(solved_ids), cardinality(seen_ids) from hamle_avi_stats where user_id = …` → `2` ve `3` (çözülen yalnızca BULUNANLAR).
- [ ] Aynı hesapla uçak modunda bir bulmaca çöz, bağlantıyı aç ve ekrandan çık-gir: çözülen sayısı 3'e çıkar, ÇİFT sayılmaz (kuyruk tekrarı şişirmemeli).
- [ ] Misafirken çözülenler cihazda kalır; sonra girişte (aynı cihaz) sunucuya birleşir.
- [ ] Gizlilik Politikası §2: "…doğru hamlesini bulduklarınızın numaraları (çözdüğünüz bulmaca sayısı)" cümlesi ve "Son güncelleme: 27 Kasım 2026" var.

## 40. Başkasının skor kartında oyun geçmişi o kişinin gözünden (27 Kasım 2026, ROADMAP #49 (a) — `[Sonraki sürüm]` taslak PR, Parça 266)

> Web ikizi: kök `TESTING.md` §11.

- [ ] Hesap A ile bir oyun bitir. Hesap B ile A'nın skor kartını aç → "TÜM OYUNLAR": A'nın oyununda A'nın satırı kalın + altın puan, A'nın GÜNCEL adıyla ("Sen" yazmaz).
- [ ] O oyunda "Hamleler": A'nın kutuları (vergi dahil) çıkar, yalnızca TOPLAM değil.
- [ ] Favoriler: A'nın beğendiği ama OYNAMADIĞI oyunda vurgu YOK, Hamleler yalnızca toplam (bilinçli); A'nın kendi oyunu olan favoride vurgu var.
- [ ] Kendi kartımda değişen bir şey yok ("Sen", 4 kutu); sohbet/"Tekrar Oyna" başkasının kartında hâlâ gizli.

## 41. Kelime Avı (12 Aralık 2026, ROADMAP #54 — `[Sonraki sürüm]` taslak PR, Parça 268)

`flutter test` ekranı sahte sözlükle sınıyor; cihazda gerçek sözlük (5.745 beş harfli) + gerçek klavye + anlam deposu gerekir.

- [ ] **Giriş:** Setup'ta Hamle Avı'nın HEMEN altında 🔎 "KELİME AVI" · "5 dakikada 5 harfli kelimeyi bul!" düğmesi + "YENİ" balonu; iki düğme arası 20 px, "Ya da bir oyun kur" ayırıcısı İKİSİNİN de altında. Web (390 px) ile aynı yerde.
- [ ] **Tanıtım:** 4 madde ("Mavi"/"Turuncu" renkli), "Bir daha gösterme"; işaretliyse sonraki açılışta yalnız cümle + Başla/Vazgeç (oyun kendiliğinden başlamaz). Süre BAŞLA'ya kadar 5:00'da durur.
- [ ] **Klavye:** 29 harf (10+11+8) + ⌫ + GÖNDER; sistem klavyesi HİÇ açılmaz. 320-375 pt'te tuşlar taşmaz, İ/I/Ş/Ğ/Ü/Ö/Ç doğru harfi yazar. Büyük sistem yazısında (×1,3) tuş harfleri kesilmez.
- [ ] **Tahmin:** 5 harften azı → "Kelime 5 harfli olmalı"; sözlükte olmayan → "Sözlükte yok" (hak yanmaz, 1,8 sn sonra silinir). Renkler: mavi doğru yer, turuncu başka yerde, gri yok; tekrarlayan harfte fazladan turuncu YOK; klavye renkleri geri DÜŞMEZ.
- [ ] **Sonuç:** buldun → "Tebrikler! N. hamlede buldun 🎯", seri +1, SONRAKİ ›; bulamadın/süre bitti → "Bulamadın — serin sıfırlandı". Tahta ile klavye arasında cevap + TDK anlamı (3 satır + "Tümünü gör ›" anlam penceresi); anlamsız kelimede "Bu kelimenin anlamı bulunamadı."
- [ ] **Pas:** PAS (2) → onay penceresi (süre DURUR) → kelime değişir, PAS (1), seri bozulmaz; Vazgeç hak yakmaz; hak 0'da düğme soluk. Seri bozulunca hak 2'ye döner.
- [ ] **Çıkış:** seri varken ÇIK/logo/geri → "Çıkmak istiyor musun?" (Rekor korunur); seri yokken doğrudan çıkar. Uygulamayı arka plana atıp dönünce süre duvar saatiyle akmış olur (web ile aynı).
- [ ] **Rekor:** kapat-aç sonrası "Rekor N" korunur (yalnız cihazda; sunucuya hiçbir şey gitmez). Son cevaplar tekrar etmez (50).
- [ ] **Yardım:** Nasıl Oynanır › Detaylı Kurallar'da ayrı "Kelime Avı" bölümü (iki paragraf).
- [ ] **iPad + fiziksel klavye:** harf tuşları/Enter/Backspace tahtaya girer (sanal klavyeyle aynı doğrulama).
- [ ] **iPad YATAY:** tahta dikeydekinden küçük, sonuç + anlam kartı açıkken klavye ilk karede tamamen görünür (kesilmez, kaydırma gerekmez).

## 43. Harf Ağı + Hamle Avı'nın yeni yeri (15 Aralık 2026, ROADMAP #57 — `[Sonraki sürüm]` taslak PR, Parça 271)

`flutter test` ekranı sahte sözlükle ve sentetik jestle sınıyor; cihazda gerçek sözlük + gerçek parmak + anlam deposu gerekir. (§42 #1052'nin.)

- [ ] **Ana sayfa:** "KELİMEKİ OYNA" → Yapay Zeka → Arkadaş → 🎯 HAMLE AVI → "YA DA BİR MİNİ OYUN DENE" → 🔎 KELİME AVI → 🔠 HARF AĞI; aralar 20 px, üç mini oyunda da "YENİ" balonu. Web (390 px) ile aynı sıra.
- [ ] **Tanıtım:** 5 madde + 4×4/5×5 seçici ("Rekor —" ya da sayı) + "Bir daha gösterme"; işaretliyse sonraki açılışta madde YOK ama boy seçici VAR, oyun kendiliğinden başlamaz. Seçilen boy sonraki açılışta hatırlanır.
- [ ] **Sürükleme:** komşu harfler (çapraz dahil) parmakla birleşir, seçili taşlar mavi + turuncu çizgi; bir önceki taşa geri dönünce son harf düşer; çapraz geçişte yandaki taş YANLIŞLIKLA seçilmez. Sürüklerken sayfa kaymaz/yakınlaşmaz.
- [ ] **Mesajlar:** bulunca "KELİME +N puan" (mavi), tekrar "Zaten buldun", kısa "En az 3/4 harf", sözlükte yoksa "Sözlükte yok" + taşlar kısa süre kırmızı.
- [ ] **Kelime kutusu:** oyunda sabit yükseklik, yeni kelimede sona kayar, kelimelerin yanında soluk "(puan)".
- [ ] **BİTİR:** onay penceresi (süre DURUR) → "Tur bitti! N kelime · P puan", rekorsa "YENİ REKOR"; kutu kalan alanı doldurur; bulunanlara ve "Kaçırdıkların · en uzunlar"a (10) dokununca anlam penceresi. YENİ TUR › aynı boyda yeni tahta.
- [ ] **Süre:** son 30 sn kırmızı; dolunca "Süre doldu!". Uygulamayı arka plana atıp dönünce süre duvar saatiyle akmış olur.
- [ ] **Çıkış:** kelime varken ÇIK/logo/geri → "Çıkmak istiyor musun?" (tur sayılmaz, rekor korunur); kelime yokken doğrudan çıkar.
- [ ] **Rekor:** boy başına ayrı; kapat-aç sonrası korunur; daha kötü tur rekoru ezmez.
- [ ] **Hız:** BAŞLA ile tahta arasında hissedilir bekleme yok (ilk açılışta sözlük ağacı kurulur; eski Android'de ölç).
- [ ] **Düzen:** iPhone SE/mini (375 pt) ve iPad dikey+yatayda 5×5 tahta + kutu taşmadan sığar; büyük sistem yazısında (×1,3) skor kartı taşmaz.
- [ ] **Yardım:** Detaylı Kurallar'da ayrı "Harf Ağı" bölümü; Kelime Avı paragrafı "mini oyunlar arasındaki" diyor.
