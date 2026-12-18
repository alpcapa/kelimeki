# Mobil — Tanıtım ("Oynayarak öğren") cihaz testleri

> `mobile/TESTING.md`'nin devamı: ilk oyun tanıtımı ve ipuçları. Sınıfı `active` (baştan sona koşulur).

> **`mobile/TESTING.md`'den taşındı (18 Aralık 2026, boyut bütçesi).** Bölümler OLDUĞU GİBİ; ana dosyada numaralı başlık + işaretçi kaldı, numaralara yapılan atıflar ("mobile/TESTING.md §N") çözülmeye devam eder.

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
