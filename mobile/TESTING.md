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

> **Gövde `mobile/docs/testing-tanitim.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 1.9.1 Tanıtımın devamı — ipuçları ve tekrar oynama (Onboarding Faz 2·3, 8 Eylül 2026)

> **Gövde `mobile/docs/testing-tanitim.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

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

## 4. Biten oyun kayıtları ve istatistikler → `mobile/docs/testing-oyun-kayitlari.md`

Taşındı (15 Aralık 2026, doküman bütçesi) — bkz. `mobile/docs/testing-oyun-kayitlari.md`.

## 5. Oyun geçmişi → `mobile/docs/testing-oyun-kayitlari.md`

Taşındı (15 Aralık 2026, doküman bütçesi) — bkz. `mobile/docs/testing-oyun-kayitlari.md`.

## 6. Paylaşma → `mobile/docs/testing-oyun-kayitlari.md`

Taşındı (15 Aralık 2026, doküman bütçesi) — bkz. `mobile/docs/testing-oyun-kayitlari.md`.

## 7. Son Oynadıklarım → `mobile/docs/testing-oyun-kayitlari.md`

Taşındı (15 Aralık 2026, doküman bütçesi) — bkz. `mobile/docs/testing-oyun-kayitlari.md`.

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

> **Gövde `mobile/docs/testing-ux-turlari.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 28. Oyun ORTASINDA giriş — ad + "Devam Eden Oyunlar" (15 Eylül 2026, Parça 207)

> **Gövde `mobile/docs/testing-ux-turlari.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 31. Hata metinleri — ham makine çıktısı ekrana düşmüyor (13 Eylül 2026, Parça 205)

> **Gövde `mobile/docs/testing-ux-turlari.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 26. iPad'de MANZARA (9 Eylül 2026 — App Store'un dayattığı yeni yüzey)

> **Gövde `mobile/docs/testing-ux-turlari.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 30. Kayıt onayı — kırmızı uyarı + onay linkinin pencereyi kapatması (16 Eylül 2026, Parça 211)

> **Gövde `mobile/docs/testing-ux-turlari.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 27. Taş değiştirme sınırı — torbada kalan kadar (14 Eylül 2026, Parça 206)

> **Gövde `mobile/docs/testing-ux-turlari.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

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

> **Gövde `mobile/docs/testing-bildirimler.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 35. Hamle Avı (3 Kasım 2026, ROADMAP #48 — `[Sonraki sürüm]` taslak PR, Parça 256)

> **Gövde `mobile/docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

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

> **Gövde `mobile/docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 40. Başkasının skor kartında oyun geçmişi o kişinin gözünden (27 Kasım 2026, ROADMAP #49 (a) — `[Sonraki sürüm]` taslak PR, Parça 266)

> Web ikizi: kök `TESTING.md` §11.

- [ ] Hesap A ile bir oyun bitir. Hesap B ile A'nın skor kartını aç → "TÜM OYUNLAR": A'nın oyununda A'nın satırı kalın + altın puan, A'nın GÜNCEL adıyla ("Sen" yazmaz).
- [ ] O oyunda "Hamleler": A'nın kutuları (vergi dahil) çıkar, yalnızca TOPLAM değil.
- [ ] Favoriler: A'nın beğendiği ama OYNAMADIĞI oyunda vurgu YOK, Hamleler yalnızca toplam (bilinçli); A'nın kendi oyunu olan favoride vurgu var.
- [ ] Kendi kartımda değişen bir şey yok ("Sen", 4 kutu); sohbet/"Tekrar Oyna" başkasının kartında hâlâ gizli.

## 41. Kelime Avı (12 Aralık 2026, ROADMAP #54 — `[Sonraki sürüm]` taslak PR, Parça 268)

> **Gövde `mobile/docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 42. Setup alt ekran başlığı TEK satır + "← Geri" yazısı dokunulabilir + ana sayfa başlık rengi (14 Aralık 2026, 1.1.9 cihaz bildirimi — `[Sonraki sürüm]`)

Kullanıcı 1.1.9'da (iPad + iPhone) "YAPAY ZEKAYA KARŞI" başlığını 2-3 satırda gördü. Kök neden: `SetupSubScreenTitle`da `Row` içindeki `Flexible` metin iki `Expanded` çizgiyle eşit (1/3) pay alıyordu; düzeltme `setup_mode_cards.dart`ta, kilit `test/setup_subscreen_title_test.dart` (eski kodda 4 test düşüyor).

- [ ] iPhone: Setup → Yapay Zekaya Karşı ve Arkadaşınla Canlı başlıkları TEK satır, iki yanda çizgi görünür.
- [ ] iPad (dikey + yatay): aynı iki başlık tek satır.
- [ ] Yazı ölçeği büyükken (Ayarlar → Büyük Metin) başlık taşmaz, gerekirse kırılır ve çizgiler kaybolmaz.
- [ ] **"← Geri" YAZISINA** dokunmak ana sayfaya döner (yalnızca logoya değil) — Android + iOS. Kök neden: etiket dokunma kutusunun dışına taşıyordu (`SetupLogo`); düzeltme logo birimini `kSetupBackExtra` kadar uzatıp altındaki boşluktan düşüyor. Kilit: `test/setup_logo_back_test.dart` (eski kodda 2 test düşüyor).
- [ ] Ana sayfada "KELİMEKİ OYNA" ve "YA DA BİR MİNİ OYUN DENE" başlıkları kalın + Kelimeki mavisi (web ana sayfasıyla aynı; web 14 Ara 2026'da #1053 ile yayında).
- [ ] Alt ekranda logo, avatar ve başlığın yerleri düzeltmeden ÖNCEKİYLE aynı (kayma yok): logo/avatar aynı hizada, başlık eski yüksekliğinde.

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

## 44. Hata avı 2. tur 3. parça — port yarıları (17 Aralık 2026, `[Sonraki sürüm]` taslak PR, Parça 275)

Web ikizleri `TESTING.md`'de ("Canlı ekran" ve "Hamle Avı deposunun sahibi" bölümleri); aynı adımlar cihazda.

- [ ] **Açılmamış yeni oyunda mesaj rozeti (W6).** A, B'yi Canlı'ya davet etsin; B kabul etsin ama oyunu AÇMASIN; A iki mesaj yazsın → B oyunu uygulamada ilk kez açsın: Mesajlaşma rozeti **2**. Sohbeti açıp kapatınca 0; uygulamayı kapatıp açınca yine 0. Web'de aynı oyunu sonra açınca da 0 (damga sunucuya gitti).
- [ ] **Değiştirme sonrası mod (W2).** Canlı oyunda DEĞİŞTİR → taş seç → onayla: sıra rakibe geçince değiştirme modu kapalı, raf normal (birkaç kez, tercihen rakip YZ).
- [ ] **Üst üste senkron (W1).** Canlı oyunu aç → uygulamayı arka plana al → rakip oynasın → hemen öne dön: rakibin hamlesi tahtada kalır, bir an görünüp geri GİTMEZ.
- [ ] **Hamle Avı hesap değişimi (W7).** A ile Hamle Avı'nda seri yap → çıkış → B ile gir → Hamle Avı: rekor B'nin kendi rekoru, A'nın bulmacaları "görülmüş" değil. B'den çık, A ile gir → A'nın rekoru sunucudan döner. Misafirken yapılan seri ilk girişte hesaba geçer. "Bir daha gösterme" tercihi hesap değişince korunur.

## 45. Hata avı 2. tur 4. parça düzeltmeleri (17 Aralık 2026, `[Sonraki sürüm]` taslak PR #1094, Parça 276)

Kayıt: kök `ROADMAP.md` → "Hata avı 2. tur — 4. parça". Hepsi yalnız port; web ikizi yok.

- [ ] **Girişte senkron hâlâ koşuyor (M1).** Misafirken YZ oyununa 2+ hamle oyna → Setup'a dön → giriş yap: oyun "Devam Eden Oyunlar"da girişli hesabın satırı olarak görünür (misafir migrasyonu profil yüklenince koşar), Canlı rozeti doğru sayıyı gösterir.
- [ ] **Token yenilemesinde sessizlik (M1, isteğe bağlı).** Girişli, Setup açık, uygulama 1+ saat önde (ya da arka plan → öne): Supabase API günlüğünde aynı cihazdan saatlik `local_game_saves` / `register_push_token` tekrarı GÖRÜLMEZ; öne dönüşte `register_push_token` yine gider.
- [ ] **Sohbet penceresi gönderim sürerken kapatılır (M2).** Zayıf ağ (ya da uçak modu) → Canlı oyunda Mesajlaşma → mesaj yaz → Gönder → yanıt gelmeden pencereyi kapat (dışına dokun / geri): uygulama çökmez, `client_errors`'a yeni satır düşmez. Aynısı Sohbet Ayarları → şikâyeti geri çek → onay → hemen kapat.
- [ ] **Çıkışsız hesap değişiminde push (M3, iki hesap).** A ile girişliyken B hesabına şifre sıfırlama e-postası iste, bağlantıya cihazda dokun (oturum B'ye geçer, yeni şifre belirle). Sonra A'nın bir Canlı oyununda rakip hamle yapsın: bildirim bu cihaza GELMEZ; B'nin oyununda gelir. (`push_tokens`: cihazın satırı `user_id = B`.)


## 46. Hata avı 2. tur 5. parça — port yarısı (17 Aralık 2026, `[Sonraki sürüm]` taslak PR, Parça 277)

`flutter test` ikinci parmağı sentetik jestle sınıyor; gerçek çoklu dokunuş cihazda denenmeli. Web ikizi #1101.

- [ ] **Harf Ağı, iki parmak:** bir parmakla kelime çizerken ikinci parmak tahtaya değip sürünse de yol BOZULMAZ; ikinci parmak kalkınca kelime GÖNDERİLMEZ; ilk parmak kalkınca kelime normal değerlendirilir.
- [ ] **Harf Ağı, tek parmak:** sürükleme, geri dönüş ve mesajlar §43'teki gibi, değişiklik yok.
- [ ] **Hamle Avı:** bulmacaya girip çıkmak (birkaç kez, tahta yakınlaştırılmışken de) hata ya da takılma üretmiyor.

## Canlı oyun formu — arkadaş şeridi (25 Aralık 2026)

- [ ] Arkadaş şeridi yana kayıyor, yarım kolon görünüyor; sayfa sonunda "Davet Gönder" görünür.
- [ ] "+" paylaşım sayfasını açıyor (iPad dahil).
