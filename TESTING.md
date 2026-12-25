# Kelimeki — Elle Test Kontrol Listesi

Bu dosya, `npm run test`'in (Playwright, `tests/smoke.spec.ts`) **yapısı gereği**
kapsayamadığı akışlar içindir: iki ayrı gerçek oturum, gerçek bir gelen kutusu
ve gerçek Supabase Auth gerektiren her şey. Otomatik testin kapsamı bilinçli
olarak dar (uygulama açılıyor mu, oyun başlıyor mu, YZ oynuyor mu) — aşağıdakiler
onun ulaşamadığı yer.

**Bu liste bir ilerleme kaydı değildir.** "Şu an nerede kaldık" bilgisi bilerek
yok: o bilgi her testten sonra yanlışa döner. Liste her sürüm öncesi (ya da
ilgili alana dokunan bir değişiklikten sonra) baştan koşulabilecek şekilde
yazıldı. Bir bölümü koşarken sonuçları not almak istersen bu dosyayı değil,
oturumun kendisini kullan.

**Mobil tarafın "bu turda nereye kadar geldik?" durumu** (hangi bölümler
koşuldu, hangi maddeler son düzeltmelerden sonra hiç koşulmadı)
`mobile/CLAUDE.md`'nin **"FAZ A1 — Cihaz Testi Tur Durumu"** bölümünde;
oradaki liste web'i ilgilendiren birkaç maddeye (9.6 gibi) de işaret
ediyor.

**Ön koşul:** iki ayrı test hesabı (ör. T1/T2) ve ikisine de erişebildiğin
gerçek e-posta adresleri. Mailinator gibi geçici kutular font/logo render'ı
için güvenilir DEĞİL (gelen HTML'i sanitize edip uzak görselleri düşürüyorlar) —
e-posta görünümünü gerçek bir gelen kutusunda doğrula.

**Deploy sonrası:** test etmeden önce sayfayı bir kez yenile. PWA servis
çalışanı yeni sürümü arka planda alıp uyguluyor, ilk açılışta hâlâ eski JS
çalışıyor olabilir (bkz. `CLAUDE.md` → "PWA — Servis Çalışanı Güncellemesi").

---

## 1. Canlı oyun — davet akışı

- [ ] **Davet gönderme.** "Arkadaşınla" → listenin üstündeki "Yeni Oyun Başlat" → 2
      kişi, bir arkadaş seç → seçilen arkadaş "RAKİBİN" altında kırmızı koltuk
      kartında görünmeli (✕ ile boşalır). Boş koltuğa (+) dokununca sayfa
      aşağıdaki "ARKADAŞLARIN" listesine kaymalı (klavye AÇILMAMALI; YZ
      koltuğu dokunulmaz). Arkadaş listesi kendi içinde kayıyorsa SAĞ
      kenarda ince bir kaydırma çubuğu HEP görünmeli ve kaydırdıkça
      tutamaç inmeli (az arkadaşta çubuk YOK). Başlığın sağındaki "Tüm
      oyuncular →" → başlık "TÜM OYUNCULAR", bağlantı "← Arkadaşlar"; listede
      arkadaşlar seçilebilir (kutucuk), ötekilerde EKLE · İSTEK GİTTİ (dokun →
      iptal) · KABUL ET — KABUL ET'ten sonra kişi seçilebilir olmalı. Arama bu
      görünümde tüm oyuncularda arar. **"SIK OYNADIKLARIN" şeridi**
      (arama kutusunun üstü): son 90 günde en çok canlı oynanan en fazla 5
      ARKADAŞ, çok oynanandan aza, kaydırma YOK. Sık oynanan 5'ten azsa boş
      yerler RASTGELE arkadaşlarla dolmalı ve başlık "HIZLI SEÇ" olmalı
      (formu kapatıp açınca sıra değişebilir, açıkken DEĞİŞMEMELİ). Avatara
      dokunmak listedeki satırla aynı (seçer/bırakır, halka koltuk renginde,
      listedeki kutucuk da işaretlenir). Arkadaş 2'den azsa, arama yazılınca
      ve "Tüm oyuncular"da görünmemeli → "Davet Gönder". **"Davetin
      gönderildi"** ekranı çıkmalı, kime gittiğini ve 7 gün notunu yazmalı.
      "Oyunlarıma git"e basınca listeye dönmeli. (27 Eylül 2026'ya kadar:
      listenin üstünde "+ Yeni Canlı Oyun Aç", onay "Davetiniz
      gönderilmiştir." / "Tamam".)
- [ ] **Tek davet = tek oyun.** Gönderimden sonra `online_games`'te o çift için
      TEK satır olmalı. (Onay ekranı eklenmeden önce, geri bildirim olmadığı
      için insanlar butona tekrar basıp 25-35 saniye arayla ikinci bir oyun
      açıyordu — iki farklı kullanıcıda görüldü.)
- [ ] **4 kişilik + YZ.** 4 Kişi → 2 arkadaş seçince üç koltuk kartından
      ikisi arkadaşların (kırmızı, yeşil), üçüncüsü **"🤖 Yapay Zeka"** olmalı;
      "Davet Gönder" ARA PENCERE SORMADAN göndermeli (27 Eylül 2026, ROADMAP
      #41: eski "4. koltuk Yapay Zeka ile doldurulacak, tamam mı?" onayı
      kalktı). 3. arkadaşı seçince o koltuk mor karta dönmeli, 4. seçim
      reddedilmeli (tavan 3). `online_games.slots`: 4 kişilik, sonda `ai`.
- [ ] **Arkadaşını davet et (27 Eylül 2026).** Arkadaş seçicide arama
      kutusunun HEMEN altında kesik çerçeveli "+ Arkadaşını davet et" düğmesi;
      Arkadaşlar penceresini AÇMAMALI — telefonda doğrudan sistem paylaşım
      sayfası (WhatsApp orada) açılmalı, ilk dokunuşta (link önceden
      alınıyor; iOS'ta ikinci dokunuş gerekiyorsa izin düşüyor demektir).
      Masaüstünde "WhatsApp'ta gönder" + "Linki kopyala" penceresi çıkmalı.
      Paylaşılan link `/davet/<token>?ref=arkadas` olmalı.
      "Arkadaş Ekle" satırı YOK. "Davet Gönder" + "Vazgeç" koltuk kartlarının
      HEMEN altında, akışta (27 Eylül 2026'ya kadar ekranın altına `fixed`
      sabitliydi ve iPad/iPhone tarayıcısının yüzen alt çubuğunun arkasına
      yarı giriyordu — kullanıcı ekran görüntüsüyle gösterdi).
- [ ] **Setup ana sayfası (12 Aralık 2026).** Açılışta (misafir de girişli de,
      bekleyen iş olsa bile) HEP ana sayfa: "Kelimeki oyna" altında
      "Yapay Zekaya Karşı" + "Arkadaşınla Canlı" + Hamle Avı kartları (Hamle
      Avı 15 Aralık 2026'da buraya taşındı), "Ya da bir mini oyun dene" altında
      Kelime Avı + Harf Ağı. Girişte Arkadaş sekmesine
      OTOMATİK atlama YOK (kaldırıldı). Kartlardaki kırmızı sayılar: Yapay Zeka =
      devam eden oyun, Arkadaş = sırası sende + davet + bitişini görmediğin oyun.
      Karta dokun → kendi ekranı; logonun altında "← Geri" (tahtadaki "← Çıkış"
      gibi) ana sayfaya döndürmeli. Canlı/YZ oyundan çıkınca dönülen yer son
      açılan alt ekran olmalı. `?rastgele=1` bağlantısı ve Arkadaşlar
      penceresindeki OYNA doğrudan Arkadaş ekranını (formla) açmalı.
- [ ] **Girişsiz "Arkadaşınla Canlı" (27 Eylül 2026; 12 Aralık 2026'da
      değişti).** Çıkış yapmış hâlde ana sayfada Arkadaş kartına dokun: ekran
      DEĞİŞMEDEN alttan "Arkadaşınla oynamak için giriş yap" penceresi açılmalı.
      Üye Ol → kayıt formu, Giriş Yap → giriş formu; giriş tamamlanınca Arkadaş
      ekranı açılmalı. "Şimdi değil" ya da arka plana dokunmak pencereyi kapatıp
      ana sayfada BIRAKMALI (eskiden Yapay Zeka'ya atıyordu).
- [ ] **Davetlinin görünümü.** Karşı hesapta "Oyun Davetleri" sekmesinde kart
      görünmeli, katılımcıların yanında "Davet gönderen"/"Bekliyor" etiketleri
      ve "N gün M saat kaldı" satırı olmalı. (Metin iki kez değişti: 5 Ağustos
      2026'da "Bugün iptal edilir" gibi yanlış/süresiz ifadelerden "… sonra
      iptal edilecek"e, 30 Ağustos 2026'da kullanıcı isteğiyle yalnızca
      "… kaldı"ya — üç sayaç da artık aynı kalıpta.)
- [ ] **Kabul.** Oyun `active` olmalı, tahta/torba kurulmalı, iki tarafta da
      "Devam Edenler"e geçmeli. Kabul sonrası arkadaş önerisi modalı çıkmalı
      (henüz arkadaş olunmayan katılımcılar varsa).
- [ ] **Kabul sonrası rozet** (28 Eylül 2026). Sırası RAKİPTE olan bir
      daveti kabul et: "Arkadaşınla (N)" rozeti liste tazelenir tazelenmez
      düşmeli — sayfayı yenilemeden, sekme değiştirmeden. Öncesinde rozet
      yalnızca Realtime olayıyla düşüyordu; olay kaçınca "1"de kalıyordu.
      (Aynı hesap: sekmeye her dönüşte liste yeniden yüklenir, rozet onunla
      hizalanır — `countPendingActions`.)
- [ ] **Ret.** Kart, daveti GÖNDERENİN listesinden de **anında** kalkmalı
      (oyun `abandoned` olur). Hiçbir yerde "bekliyor" olarak durmamalı.
- [ ] **Login varsayılanı.** Bekleyen bir davet varken çıkış yapıp tekrar gir:
      "Arkadaşınla" sekmesi otomatik açılmalı ve "Oyun Davetleri" alt sekmesi
      seçili gelmeli (davetler devam eden oyunlardan öncelikli). **Testi
      "Yapay Zeka ile" sekmesindeyken çıkarak koş** — Canlı sekmesindeyken
      çıkarsan seçim yeni oturuma taşındığından test, varsayılan hiç
      çalışmasa bile geçer (5 Ağustos 2026'ya kadar tam olarak bu oluyordu,
      bkz. bölüm 8'in son iki maddesi).
- [ ] **Arka plandan dönüş de "giriş" sayılır (21 Ağustos 2026).** Girişli
      kullanıcıyla Setup'ta **"Yapay Zeka ile"** sekmesinde dur. Uygulamayı
      (masaüstü PWA penceresi ya da tarayıcı sekmesi) arka plana al —
      **başka bir pencereye geçmek yeterli, minimize etmeye gerek yok**; bu
      ayrım önemli, çünkü masaüstünde o durumda `visibilitychange` hiç
      tetiklenmiyor. **5 dakikadan uzun** bekle (bu arada karşı taraf hamle
      yapsın ya da davet göndersin), sonra pencereyi öne getir:
      **"Arkadaşınla" sekmesi kendiliğinden açılmalı** (davet varsa "Oyun
      Davetleri" alt sekmesiyle).
- [ ] **Negatif eş — kısa dönüş kullanıcıyı yerinden ETMEZ.** Aynı senaryoyu
      bu kez ~30 saniyelik bir alt-tab ile koş: sekme DEĞİŞMEMELİ (yalnızca
      rozet güncellenir). Beş dakikayı beklemek istemiyorsan bu maddeyi
      atlama — asıl risk burada, yanlış tarafa düşen bir eşik kullanıcıyı
      bilerek oturduğu sekmeden koparır.
- [ ] **Bekleyen iş yokken dönüş de yerinden ETMEZ.** Canlı'da hiçbir
      bekleyen davet/hamle yokken 5+ dakika uzaklaşıp dön: "Yapay Zeka ile"
      sekmesinde kalmalısın.
- [ ] **Kurma formunun arkadaş listesi hesap değişiminde tazelenmeli.** Bir
      hesapla "Yeni Oyun Başlat"ı aç (arkadaş listesi yüklensin), kapatmadan
      çıkış yapıp BAŞKA bir hesapla gir, tekrar "Yeni Oyun Başlat"a bas.
      Yeni hesabın KENDİ arkadaş listesi görünmeli — önceki hesabınki (hatta
      kendi adının listede belirmesi) DEĞİL. (5 Ağustos 2026: `LiveGameCreateForm`
      arkadaşları yalnızca mount'ta çekiyordu, bu form modal değil tam görünüm
      olduğundan çıkış→giriş döngüsünü mount'ta kalarak atlatabiliyordu.)

## 2. Canlı oyun — oynanış

- [ ] **Sıra netliği.** Sırası sende değilken "Sıra: {isim}" bandı görünmeli;
      YZ koltuğunda ise nabız gibi atan "hamlesini hesaplıyor…" hâli.
- [ ] **Kalan süre yalnızca sende.** "Devam Edenler" listesinde "N saat M
      dk sonra teslim (-2 puan)" **yalnızca sırası sende olan** satırlarda
      görünmeli. "SIRA RAKİPTE" satırında görünmemeli — o süre rakibe ait.
      Sırası sende olan satırın ("SIRA SENDE") yanında yeşil bir ÜÇGEN (oynat
      tuşu), rakipteki satırda ise kırmızı bir YUVARLAK olmalı; ikisi asla
      aynı anda görünmez.
- [ ] **Off-turn deneme.** Sıra sende değilken de taş yerleştirebilmeli,
      Board'da geçerlilik dış hattı/puan rozeti çalışmalı, "Oyna" pasif
      kalmalı. Rakip oynayınca deneme taşları rafa dönüp "Oyna" aktifleşmeli.
- [ ] **Geçerli taslakta mesaj kararlı.** Sıra sende + tahtada geçerli
      (yeşil çerçeveli) bir taslak varken alttaki mesaj HER ZAMAN "Oyna
      tuşuyla kelimeyi onayla." olmalı — taş seçmeden boş hücreye dokunmak
      ("Önce bir harf seç."i yazsa bile), uygulamayı arka plana alıp geri
      dönmek (senkron) ya da başka ekrana geçip dönmek metni DEĞİŞTİRMEMELİ;
      özellikle rakibin son hamle özeti ("X: +N puan …") görünmemeli
      (6 Ağustos 2026'da bulunan üç-farklı-mesaj hatası).
- [ ] **"Kalan Taşlar" (TORBA) dökümü bekleyen taşları rakibe yazmamalı
      (18 Ağustos 2026'da bulunan hata).** Tahtaya birkaç taş koy ama OYNA'ya
      **basma**, sonra `TORBA` düğmesine dokun: "toplam N taş dışarıda"
      sayısı, taşları koymadan ÖNCEKİ sayıyla **aynı** kalmalı (her bekleyen
      taş için 1 artıyorsa hata geri gelmiş demektir). Taşları rafa geri
      alınca da aynı sayı. **Joker eşi:** bir jokeri bir harfe (ör. `A`)
      çevirip masaya koy — dökümdeki `A` sayısı artmamalı, dışarıdaki joker
      sayısı 1 azalmalı.
      **Asıl değişmez oyun sonunda ölçülür:** torba boşken, son hamleni
      onaylamadan hemen önce dökümdeki toplam PUANI hesapla (adet × puan),
      sonra OYNA'ya bas — bitiş kartının **"Kalan" sütununda** rakibin yanında
      yazan negatif sayı o puanla **birebir aynı** olmalı (en sağdaki
      **k-lig** sütunundaki sayıyla KARIŞTIRMA — o oyunun lig katkısı). Kullanıcı bu hatayı tam böyle
      yakaladı (10 saydı, kartta -7 gördü).
      **İKİ ekranda da koş:** yerel/YZ oyunu VE Canlı oyun (Canlı'da ayrıca
      sıra sende DEĞİLKEN yapılan "egzersiz" yerleştirmeleriyle).
- [ ] **Oyun sonu kartında k-lig sütunu (20 Ağustos 2026).** Bir oyunu
      sonuna kadar bitir. Kartta soldan sağa **Kalan · Toplam · k-lig**
      başlıkları olmalı; kazananın k-lig hücresi **+2**, 2 kişilikte ikincinin
      **-** (puan yok, ceza da yok). **Teslim olan varsa** (4 kişilik, süre
      aşımı) onun satırında **-2** k-lig sütununda durmalı — "Kalan"da DEĞİL;
      kullanıcının "kaybeden -2 aldı, kazanan puan almadı" diye bildirdiği
      karışıklık tam olarak buydu ve kart o gün DOĞRUYDU, yalnızca lig
      katkısını göstermiyordu.
- [ ] **Teslim olan oyuncu sırada ATLANIR (22 Ekim 2026).** 4 kişilik Canlı
      oyunda biri süre aşımıyla teslim olsun (ya da test için `online_game_states`
      satırında `players->i->>'surrendered'`ı elle işaretle); kalan üç kişi
      sırayla oynasın. **Sıra hiçbir turda teslim olana düşmemeli** — başlıkta
      "SIRA: … BEKLENİYOR" teslim olanın adıyla görünüyorsa oyun kilitlenmiştir.
      Vaka: `docs/decisions/live-game.md` → "`submit_move` teslim olmuş oyuncuyu
      ATLAMIYORDU".
- [ ] **Üç sütunun sayısı da kolonun SAĞINA yapışık (21 Ağustos 2026).**
      Özellikle k-lig'in `-` gösterdiği ve skorun 2 haneli olduğu bir satıra
      bak (ör. 4 kişilikte 3./4. sıra): skor ORTALI durmamalı, sağ komşusuna
      belirgin biçimde daha yakın olmalı. Sütunlar daha önce de sağa yaslıydı
      — şikâyet hizalamadan değil, kutuların içerikten geniş olmasından
      geliyordu (skorun solunda 19.5, sağında 20.0 px boşluk kalıyordu).
- [ ] **Uzun ad kartı TAŞIRMAZ.** 4 kişilik bir YZ oyunu bitir: "Yapay Zeka 1"
      gibi uzun adlar satırı ikiye sarmadan `…` ile kırpılmalı ve skor kartın
      sağ kenarından ASLA taşmamalı (dar bir telefonda/dar pencerede bak —
      hata tam olarak 320px'te görünüyordu). Alt satırdaki hamle sayısı
      etiketin YANINDA ve ortalı olmalı, satırın iki ucunda değil.
- [ ] **Bingo bonusu mesajda yazıyor (17 Ağustos 2026).** Rafın 7 taşını
      birden koyup OYNA'ya bas → mesaj satırında `(Bingo bonusu +25)`
      görünmeli. **DÖRT yerde ayrı ayrı koş, biri ötekini kanıtlamaz:**
      (a) yerel oyunda KENDİ hamlende, (b) yerel oyunda **YZ** bingo
      yapınca (`Yapay Zeka 2 "…" oynadı. +N puan. (Bingo bonusu +25)`),
      (c) Canlı oyunda kendi hamlende, (d) Canlı oyunda **rakibin** bingo'su
      geldiğinde — Canlı ekran mesajı reducer'dan DEĞİL `online_game_moves`
      satırlarından yeniden üretiyor, yani ayrı bir kod yolu.
      Negatif eş: bingo OLMAYAN sıradan bir hamlede bu parantez
      görünmemeli. Jokerli bitiş bonusu ile ASLA aynı mesajda olamaz
      (7 joker gerekirdi, torbada 2 var).
- [ ] **Tahta alt şeridi — "Nasıl Oynanır?" (14 Ağustos 2026).** Tahtanın
      altında SOLDA "Hamleler" (Canlı'da yanında "· Mesajlaşma"), SAĞDA
      **"Nasıl Oynanır?"** olmalı; eski `- kelime X2 · - kelime X3`
      açıklaması HİÇBİR yerde görünmemeli. Dokununca kurallar açılmalı —
      hem yerel/YZ hem Canlı oyun ekranında ayrı ayrı dene (ikisi farklı
      kod yolundan açıyor). Yerel ekranda kapatınca oyun normal devam
      etmeli (kurallar penceresi oyunu etkilemez).
- [ ] **Boş taslakta OYNA (14 Ağustos 2026).** Sıra sendeyken hiç taş
      koymadan OYNA'ya bas: mesaj satırında **"Harf yerleştirilmedi."**
      çıkmalı. Önceden Canlı ekranda hiçbir şey olmuyor, bir önceki metin
      ("Taşlar rafa geri alındı") duruyordu — YZ oyunu bunu baştan doğru
      yapıyordu, iki ekranı yan yana karşılaştır.
- [ ] **Çevrimdışı Canlı oyun AÇILIŞI (14 Ağustos 2026).** Uçak modunda
      Setup'tan bir Canlı oyuna dokun: beyaz "Yükleniyor…" ekranında ASILI
      KALMAMALI — "Canlı oyun için internet gerekiyor" paneli + "Tekrar
      Dene" + "← Canlı Listesi" çıkmalı. Bağlantı gelince "Tekrar Dene"
      oyunu açmalı. (Canlı oyun yapısı gereği çevrimiçidir; offline
      dayanıklılık yalnızca Yapay Zeka oyunları için vardır.)
- [ ] **Çevrimdışı sekme metinleri (14 Ağustos 2026).** Uçak modundayken
      Setup'a dön: **Arkadaşınla**'nın üç alt sekmesi de "İnternet bağlantısı
      yok" demeli ("davetiniz yok"/"Yükleniyor…" DEĞİL). **Yapay Zeka ile**
      sekmesinde ise, devam eden bir oyunun YOKSA, "…yapay zeka ile çevrimdışı
      da oynayabilirsin. **Hemen oyun aç.**" çıkmalı; linke dokunmak
      "+ Yeni Yapay Zeka Oyunu" ile aynı formu açmalı. Devam eden bir YZ
      oyunun VARSA liste normal görünmeli (çevrimdışı oynanabiliyor).
- [ ] **Çevrimdışı kelime anlamı (14 Ağustos 2026, WEB'e özel).** Uçak
      modunda bir YZ oyununda oynanan kelimeye dokun: "Kelime anlamları için
      internet bağlantısı gerekiyor." çıkmalı — "Bu kelimenin anlamı
      bulunamadı." DEĞİL (kelime sözlükte olabilir, veri indirilemiyor:
      `meanings.json` 6.3 MB, precache'e bilerek alınmıyor). Çevrimiçiyken
      gerçekten sözlükte olmayan bir kelimede hâlâ "bulunamadı" demeli.
      **Uygulamada (Flutter) bu mesaj HİÇ çıkmamalı** — orada sözlük pakette.
- [ ] **Konmuş taşı BİR ÜST hücreye taşıyabilmeli (23 Ekim 2026).** Tahtanın
      orta bir satırına bir harf koy; o harfi parmağınla tutup hayaleti bir
      üstteki BOŞ hücrenin üstüne getirip bırak. Taş o hücreye GİTMELİ, rafa
      dönmemeli. Aşağı / sola / sağa taşıma da eskisi gibi çalışmalı. Taşa kısa
      dokunuş yine geri almalı (üst hücre boşsa 10-24 px kaydıran dokunuş artık
      taşı yukarı taşıyabilir — bilinçli). Yerel ve Canlı oyunda dene.
- [ ] **Son taslak taşı geri alınca bayat "onayla" mesajı KALMAZ (23 Ekim 2026).**
      Bir harfi tahtaya koy (ör. geçersiz bir kelime olsun), sonra o harfi geri
      al (taşa dokun ya da rafa sürükle). Mesaj satırında "Oyna tuşuyla
      kelimeyi onayla." **kalmamalı** — Oyna'ya basınca "Harf yerleştirilmedi."
      çıkıyordu, yani yazı yanlış yönlendiriyordu. Hem yerel/YZ hem Canlı oyunda
      dene; iki taş koyup yalnızca birini almak mesajı DEĞİŞTİRMEMELİ.
- [ ] **Gönderim hatası GÖRÜNÜR (14 Ağustos 2026).** Geçerli bir kelime
      kurup uçak modunda OYNA'ya bas: mesaj satırında bir ağ hatası
      görünmeli — "Oyna tuşuyla kelimeyi onayla." DEĞİL. Alttaki
      **"Çevrimdışı"** yazısı da alt şeritteki öteki linklerle (Hamleler ·
      Mesajlaşma · Nasıl Oynanır?) AYNI puntoda olmalı; belirgin şekilde
      küçükse regresyon. Sonra bir taşı oynat: hata kaybolmalı. Aynı
      kontrol PAS GEÇ/DEĞİŞTİR için de geçerli.
- [ ] **Sohbet ön plana dönüşte tazelenir (14 Ağustos 2026).** Oyun ekranı
      AÇIKKEN sekmeyi/uygulamayı arka plana al, karşı taraftan mesaj
      gönder, sonra geri dön: mesaj kendiliğinden gelmeli (oyundan çıkıp
      girmek gerekmemeli). Popup çıkmamalı, yalnız okunmamış sayacı artmalı.
- [ ] **Okundu bilgisi cihazlar arası (23 Eylül 2026, web).** İki tarayıcı
      (ya da tarayıcı + gizli pencere) AYNI hesapla. (a) Karşı taraf iki mesaj
      atsın; oyunu **daha önce hiç açmadığın** tarayıcıda aç → "Mesajlaşma"da
      **2** görünmeli (eskiden 0 çıkıyordu). (b) Mesajları A tarayıcısında
      oku, B'de oyunu aç/öne getir → sayı **çıkmamalı**. (c) A'da uçak
      modunda oku, bağlantıyı aç, B'yi öne getir → sayı yine çıkmamalı
      (cihaz damgası bağlantı gelince sunucuya yetişir). ⚠ **Uygulama henüz
      cihaz damgasıyla çalışıyor** (port dondurmada), yani uygulamada okumak
      web'e yansımaz — bu turda bir hata DEĞİL.
- [ ] **Sürükle-bırak.** Raftan tahtaya, tahtada taşıma, tahtadan rafa geri
      alma — üçü de çalışmalı (yerel oyundakiyle aynı davranış).
- [ ] **Realtime.** Karşı taraf oynadığında ekran kendiliğinden güncellenmeli.
      Sekmeyi arka plana alıp geri dönünce de senkron olmalı (mobil tarayıcılar
      arka plandaki websocket'i askıya alıyor, ön plana dönüşte elle yenileniyor).
- [ ] **4 kişilikte YZ turu.** 3. insan oynadıktan sonra YZ kendiliğinden
      oynamalı — uygulamayı kapatıp açmaya gerek kalmadan.
- [ ] **Skor kutusu → skor kartı.** Header'daki bir insan oyuncunun kutusuna
      dokununca `PlayerScoreCard` açılmalı; YZ kutusu tıklanabilir olmamalı.
- [ ] **Oyun bitince "Tekrar Oyna" (11 Ağustos 2026).** Oyun bitince "Oyna"nın
      yerini **"Tekrar Oyna"** almalı ("Canlı Listesi" DEĞİL). Tıkla → onay
      ("… ile aynı kadroda yeni bir oyun açılacak … Emin misin?"). Vazgeç
      hiçbir şey göndermemeli; onayla → "Davetiniz gönderilmiştir." → Tamam
      listeye dönmeli, yeni oyun "Rakip Bekleniyor"da görünmeli ve karşı
      hesaba davet + `notify-game-invite` e-postası gitmeli. **Biten oyunu
      SEN kurmamışsan da çalışmalı** (kurucu artık sen olursun) ve 4 kişilik
      + YZ'li bir oyunda YZ yine 4. koltukta kalmalı. Rakibi arkadaşlıktan
      çıkarıp denersen "Yalnızca arkadaşlarını davet edebilirsin." görünmeli
      ve ekranda kalınmalı.
- [ ] **Davet kuralları (4 Ekim 2026; iki hesap).** (a) A, B'ye 2 kişilik
      davet gönderir; B YANITLAMADAN A aynı B'ye ikinci 2 kişilik daveti
      dener → "Bu arkadaşına zaten yanıtlanmamış bir 2 kişilik davetin var…".
      (b) Aynı anda A, B'ye 4 kişilik davet gönderebilmeli (ayrı hak); ikinci
      4 kişilik reddedilmeli. (c) B kabul edince A yeni 2 kişilik gönderebilmeli.
      (d) A, kaç arkadaşı varsa her birine birer 2 kişilik gönderebilmeli (genel tavan
      YOK). (e) B, A'yı sohbette SESSİZE alır (ya da şikayet eder) → A, B'ye
      davet dener → "<B'nin takma adı> kullanıcısı sizi engelledi." görünmeli;
      susturma/şikayet geri alınınca davet geçmeli. (f) Rastgele ilan (en
      çok 3) bu sınırlardan bağımsız; arkadaş koltuğu olan rastgele ilanda
      aynı kişiye çift davet de reddedilmeli.
      (g) **Engel arkadaşlık yolunda (4 Ekim 2026):** B, A'yı engeller (sohbette
      engelleme ya da şikayet) → A, B'ye ARKADAŞLIK isteği dener → "<B> kullanıcısı
      sizi engelledi."; B'nin arkadaş DAVET LİNKİNİ A açınca da aynı mesaj, arkadaş
      OLUNMAMALI. Engel kalkınca ikisi de geçmeli. (h) **Engelle (5 Ekim 2026; iki hesap).** B'nin gelen arkadaşlık isteği
      kartında YALNIZCA "Reddet / Kabul et" + küçük "Engelle" olmalı (şikayet
      YOK). Engelle → onay penceresi → onaylayınca istek kaybolmalı; A tekrar
      istek/davet gönderince "<B> kullanıcısı sizi engelledi.". Aynısı bekleyen
      OYUN DAVETİ kartında (Kabul Et / Reddet + "Engelle"); engelleyince davet
      listeden kalkmalı. (i) **Arkadaşlar → "Engellediklerim"** (listenin en
      altında): A burada görünmeli (arkadaş olmasa da); "Engeli Kaldır" onayla →
      A yeniden davet/istek gönderebilmeli. Şikayet ETMİŞSEN satırda 🚩 ve
      "Şikayeti Geri Çek" de olmalı; şikayet açıkken "Engeli Kaldır" tek başına
      kişiyi SERBEST bırakmaz (iki adım). (j) Sohbet ayarlarında "Kişiyi Engelle"
      / "Engeli Kaldır" metinleri ("sessize al" kalmamalı). ⚠ Beklenen yan etki:
      engel artık davetleri de kapatır. Arkadaş ⋯ menüsü: durum yoksa
      "Engelle" (onaylı), yalnızca engelliyse "Engeli kaldır", şikayet de
      varsa "Engel / şikayet ayarları" (5 Ekim 2026; port ikizi 19 Ekim). **Biten oyunu SEN
      kurmamışsan da çalışmalı** (davet edilen taraf da rövanş açabilir).
      ⚠ **Bir YZ oyununun kartında "Tekrar Oyna" ÇIKMAMALI** — kapsam
      bilerek yalnızca Canlı oyunlar (yerel yeni oyun, kaydedilmiş devam
      eden oyunu ezebilirdi). ⚠ Admin panelinden BAŞKA bir üyenin geçmişine
      bakarken de çıkmamalı (o oyunun tarafı değilsin).
- [ ] **Yabancıyla biten oyunda "Tekrar Oyna" (S2, 13 Ekim 2026, `random-opponent.md` §20).**
      Rastgele ilandan eşleşip biten bir oyunu (rakip ARKADAŞ DEĞİL) aç → "Tekrar Oyna". Önce kısa bir
      "Kadro kontrol ediliyor…", sonra onay: *"Arkadaşınız olmayan oyuncunun yerine rastgele bir oyuncu
      aranacak."* Onayla → "İlanın yayında" (ya da uygun ilan varsa "Oyuna katıldın"); sunucu
      "Yalnızca arkadaşlarını davet edebilirsin" DEMEMELİ. 4 kişilikte arkadaş + yabancı karışık: arkadaşa
      davet gitmeli ("<ad> davet edildi."), yabancı koltukları açık kalmalı, **YZ kendiliğinden
      eklenmemeli** (eski oyunda YZ yoksa). Tüm rakipler arkadaşsa eski akış AYNEN. Aynısını oyun
      geçmişinden de dene. Uçak modunda arkadaş listesi okunamayınca eski akışa düşmeli (herkes yabancı
      sayılıp ilan açılmamalı).
- [ ] **Engellediğin biriyle "Tekrar Oyna" (13 Ekim 2026, `random-opponent.md` §20).**
      İki hesap, aynı oyunda. A, B'yi oyunun sohbet ayarlarından engellesin, oyun bitsin.
      **A'da:** "Tekrar Oyna" AÇIK; onaydan sonra oyun KURULMAMALI, pencere "B kullanıcısını
      engellediğiniz için önce engeli kaldırmanız gerekiyor." demeli + **Engel Ayarları**.
      Engel Ayarları pencerenin ÖNÜNDE açılmalı (arkada kalmamalı); B'yi kaldırıp kapat → rövanş
      kendiliğinden gönderilmeli. Aynısını oyun geçmişindeki "Tekrar Oyna"dan da dene.
      **B'de:** düğme açık, basınca "A kullanıcısı sizi engelledi." (eskisi gibi). 4 kişilikte iki
      rakibi engelle → ikisi de adıyla listelenmeli ("A ve B kullanıcılarını …"). Flight modu/ağ
      yokken: liste okunamayınca akış ENGELLENMEZ (sunucu zaten reddeder).
- [ ] **Yerel/YZ oyununda da "Tekrar Oyna" (11 Ağustos 2026).** Bir YZ oyununu
      bitir: buton "Yeni Oyun Aç" DEĞİL "Tekrar Oyna" olmalı; onaydan sonra
      Setup'a uğramadan aynı kadroyla taze bir oyun açılmalı. **Aynı ekranda
      iki oyunu üst üste bitir** — Skor Kartı → "Tüm Oyunlarım"da İKİSİ de
      görünmeli (Flutter portunda burada sessiz bir kayıt kaybı bulunmuştu).
- [ ] **Biten oyunun "Hamleler" dökümü SON hamleyi içermeli (15 Ağustos 2026).**
      Bir Canlı oyunu gerçekten sonuna kadar oyna (rafını torba boşken bitiren
      taraf ol ya da rakibin bitirmesini bekle), sonra Skor Kartı → "Tüm
      Oyunlarım" → o kartın hamle ikonu. **Dökümdeki en son satır, oyunu
      BİTİREN hamle olmalı** — kendi son hamlen değil. Aynı kontrolü teslimle
      biten bir oyunda da yap (48 saatlik süre aşımı, bkz. bölüm 4): son satır
      "Teslim" olmalı. Arşiv `online_game_moves`'tan üretildiğinden buradaki
      bir eksik, oyunun kendisini değil yalnızca kaydı bozar — yani oyun doğru
      bitmiş görünse bile bu maddeyi ayrıca koş.

- [ ] **Canlı oyunda TASLAK rakip oynayınca / çıkıp girince KALIR (5 Kasım 2026, ROADMAP).**
      İki hesap (A ve B), 2 kişilik bir Canlı oyun. **Sıra B'de iken** A'nın
      ekranında rafından iki taş koy (deneme taşları). Kontrol et:
      (a) **B'nin hamlesi A'nın taslağıyla ÇAKIŞMIYORSA** (tahtanın başka
      yerine oynasın) A'nın taşları **YERİNDE KALMALI**, sıra A'ya geçince
      mesaj satırı durumu söylemeli ("Oyna tuşuyla kelimeyi onayla." ya da
      geçersizse nedeni) — **geçersiz de olsa taşlar silinmemeli**;
      (b) **B, A'nın taslağının BİR HÜCRESİNE oynarsa** A'nın taşları rafına
      DÖNMELİ ve mesaj satırında "Rakibin hamlesi taslağınla çakıştı, taşların
      rafa döndü." yazmalı; (c) **A ekrandan çıkıp** (Setup'a dön) tekrar
      girerse taslak **geri gelmeli** — B bu arada çakışmayan bir hamle
      yaptıysa yine gelmeli, çakışan bir hamle yaptıysa gelmemeli (bilgi satırı
      bir kez çıkar, bir sonraki girişte tekrarlanmaz); (d) A kendi hamlesini
      oynayınca eski taslak **geri gelmemeli**; (e) **başka cihaz/tarayıcı**
      açılırsa taslak sıfırdan başlar (bilinçli). Taş sayısı hep 7 kalmalı
      (raf + taslak), hiçbir taş çoğalmamalı/kaybolmamalı. Joker taşıyla da dene
      (seçilen harf geri gelmeli). **5 Kasım 2026 elle test (T2/T3): (a)-(e) GEÇTİ, joker
      DENENEMEDİ** (rafa joker gelmedi) — rafın jokerli geldiği ilk oyunda koş; portun
      ekran testi bunu kapsıyor, web penceresi akışı henüz elle görülmedi.

## 3. Oyun içi mesajlaşma → `docs/testing-mesajlasma.md`

Taşındı (15 Aralık 2026, doküman bütçesi) — bkz. `docs/testing-mesajlasma.md`.

## 4. Süre aşımı ve cezalar

Bunlar gerçek zamanda 24-48 saat/7 gün bekler; acele ediyorsan veritabanından
`turn_deadline`/`updated_at`/`created_at` geçmişe çekilerek tetiklenebilir.

**Süreyi geçmişe çekerken:** yalnızca test hesaplarının satırlarına dokun,
`id` ile hedefleyerek. Bu tablolarda gerçek kullanıcıların oyunları da duruyor
ve buradaki her akış gerçek bir e-posta gönderip gerçek bir k-lig cezası
uyguluyor. Değişiklikten sonra, tetiklemeden önce, cron'un/süpürmenin gerçekte
neyi kapsayacağını bir kez sorgulayıp doğrula.

**Mail hangi hesaba gidiyor:** uyarılan/teslim olan taraf hangi hesapsa mail
ona gider. Görsel doğrulama yapacaksan testi, o taraf **gerçek gelen kutusu
olan** hesap olacak şekilde kur (bkz. yukarıdaki Mailinator notu) — gerekirse
önce bir hamle oynayıp sırayı o tarafa geçir.

- [ ] **24 saat uyarısı.** Sırası gelen oyuncuya "Oyun Süresi Doluyor!" maili.
      Fonksiyonun **iki ayrı dalı** var (Canlı oyun + devam eden YZ oyunu) —
      ikisini aynı anda pencereye sokup **iki mail** geldiğini doğrula, tek
      dal çalışıyor olabilir. Metin isme iyelik eki eklememeli: "X **tarafından
      açılan** oyun" (takma isimlerde ünlü uyumu garanti edilemez).
- [ ] **48 saat aşımı (Canlı).** Sırası gelen otomatik teslim: puanı 0, rafı
      torbaya karışır. 2 kişilikte oyun anında biter. Teslim olana -2, karşı
      tarafa galibiyet +2. Teslim olana "Süre Aşımından Sona Erdi" maili.
- [ ] **Teslim sonrası torba sayacı.** `online_game_states.bag_count`, teslim
      olanın rafı geri karıştıktan sonra gerçek torbaya (`online_game_secrets.
      bag`) eşit olmalı. **4 kişilikte** asıl görünür: teslim oyunu bitirmediği
      için kalan oyuncular tahtada torbayı doğru görmeli, bir sonraki hamleyi
      beklemeden.
- [ ] **7 gün (YZ oyunu).** Devam eden YZ oyunu terk edilmiş sayılır, -2 ve
      bilgilendirme maili. Misafirde yalnızca yerel kayıt silinir (ceza yok).
- [ ] **Hiç oynanmamış YZ oyunu iz bırakmamalı.** Girişliyken bir YZ oyunu aç,
      **hiç hamle yapmadan** logoya bas. Setup'ta "Devam Edenler" listesinde
      hiçbir satır kalmamalı ve "Yapay Zeka ile" rozeti artmamalı — sekme
      değiştirip dönmeye gerek kalmadan, **ilk görünüşte**. (Satır zaten
      siliniyordu; listeyi çeken sorgu silme sunucuda commit edilmeden yola
      çıktığından kaydı bir kez daha gösteriyordu — 5 Ağustos 2026. Bu yüzden
      "sekme değiştirince düzeliyor" bir geçiş sayılmaz.) Oyunu 2+ hamle
      oynayıp terk edince ise satır listede KALMALI, bu doğru davranış.
- [ ] **Süpürme öne dönüşte de çalışıyor.** Uygulamayı Setup'ta açık bırakıp
      arka plana al, süreyi geçmişe çek, sonra öne getir — tam yeniden
      yüklemeden süpürülmeli. (Eskiden yalnızca mount'ta çalışıyordu, ceza
      kullanıcı uygulamayı baştan açana kadar gecikiyordu.)
- [ ] **7 gün (davet).** Yanıtlanmamış davet kendiliğinden iptal olur —
      **iki tarafta da**. Kuranın "Rakip Bekleniyor" listesinden ve
      **davetlinin "Davet Bekliyor" listesinden** kalkmalı; davetli tarafı
      ayrıca kontrol et, iptal yalnızca `online_games.status`'ü değiştirip
      `game_invites` satırını `pending` bıraktığından bu kova bir dönem
      filtrelemeyi atlamıştı. Rozetlerin de düşmesi lazım (Setup'taki
      "Arkadaşınla", "Oyun Davetleri" alt sekmesi, PWA ikonu).

### 4.x Girişli kullanıcının offline dayanıklılığı (12 Ağustos 2026)

Bu bölüm **kurulabilir PWA'da** (ana ekrana eklenmiş) koşulmalı — normal bir
tarayıcı sekmesinde uçak modunda sayfa yenilenirse Safari/Chrome kendi
"internet yok" sayfasını gösterir ve uygulama zaten açılmaz; asıl senaryo
service worker'ın precache'iyle açılan kurulu uygulama.

Hepsi GİRİŞLİ hesapla. Ayna/önbellek anahtarları: `kelimeki:cloud-save-mirror`,
`kelimeki:cloud-save-cache`, `kelimeki:cloud-save-deletes` (DevTools →
Application → Local Storage'dan izlenebilir; online akışta ilk ikisi boş kalmalı).

- [ ] **Offline hamleler kaybolmuyor.** Bir YZ oyunu aç, birkaç hamle oyna,
      uçak moduna geç, birkaç hamle daha oyna. Ağı geri aç, Setup'a dön ve
      oyuna devam et — offline oynanan hamleler DURUYOR olmalı (skor/tur
      sayısı geri gitmemeli). Ağ kapalıyken `cloud-save-mirror` dolmalı,
      geri açılıp senkron olunca boşalmalı.
- [ ] **Offline'da liste görünüyor.** Uçak modundayken Setup'a dön —
      "Devam Eden Oyunlar" boş DEĞİL, oyunlar (offline oynanmamış olanlar
      dahil) listede olmalı ve tıklanınca devam edilebilmeli.
- [ ] **Offline biten oyun geri gelmiyor.** Uçak modundayken bir oyunu
      SONUNA kadar bitir, sonra ağı aç ve Setup'a dön — oyun "Devam Eden
      Oyunlar"da GÖRÜNMEMELİ (silme kuyruğu onu temizlemeli) ve Skor
      Kartı'nda bir kez görünmeli.
- [ ] **7 gün kuralı offline'da atlatılamıyor.** Bir oyunu aç, uçak moduna
      geç, satırın `updated_at`'ini 8 gün geriye çek (ağ açıkken, sonra
      tekrar kapat), sonra ağı aç ve Setup'a dön — oyun terk sayılıp -2
      uygulanmalı; ağa çıkar çıkmaz "taze" sayılıp cezadan KURTULMAMALI.
- [ ] **Taze offline hamle haksız ceza almıyor** (yukarıdakinin tersi):
      satırı 8 gün geriye çek, sonra uçak modunda BİR HAMLE oyna, ağı aç —
      oyun listede DURMALI, ceza uygulanMAMALI.

## 5. E-posta bildirimleri

Onbir Edge Function var; hepsi `noreply@kelimeki.com`'dan, Brevo üzerinden.
**Gerçek bir gelen kutusunda** kontrol et (bkz. yukarıdaki Mailinator notu).
Her birinde: marka kartı + logo görünüyor mu, Türkçe karakterler doğru mu,
buton doğru yere gidiyor mu.

- [ ] Arkadaşlık isteği (`notify-friend-request`)
- [ ] Arkadaşlık isteği hatırlatması — 3 gün sonra, tek sefer
- [ ] Canlı oyun daveti (`notify-game-invite`)
- [ ] Süre uyarısı (`notify-deadline-warnings`, cron)
- [ ] Canlı süre aşımı teslimi (`notify-turn-timeout-surrender`)
- [ ] Yerel oyun terk edilmesi (`notify-local-game-abandoned`)
- [ ] Hesap dondurma / dondurmayı kaldırma
- [ ] Geri bildirim yanıtı ve admin mesajı — "cevap için tıklayın" linki
      siteyi `?contact=1` ile açıp formu otomatik açmalı
- [ ] **Opt-out.** Hesap Ayarları'ndan e-posta bildirimlerini kapat; tercih
      edilebilir olanlar (yukarıdaki ilk altı) gitmemeli, hesap güvenliği ve
      admin yazışması gitmeye devam etmeli.

## 6. Auth e-postaları (Supabase şablonları)

> **Gövde `docs/testing-auth.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 7. Bildirim rozetleri (site geneli)

Kırmızı yuvarlak sayı rozeti tek bir bileşenden gelir (`CountBadge`) ve her
zaman **bekleyen iş sayısını** gösterir. Bu, bölüm bölüm test edilirken
gözden kaçıyor: bir sekmeye rozet eklenip onu kapsayan üst sekmenin toplamı
güncellenmeyince sayılar sessizce ayrışıyor (iki ayrı kez oldu). Aşağıdakileri
tek turda, gerçekten bekleyen bir iş varken kontrol et.

- [ ] **Toplama zinciri.** Bekleyen bir geri bildirim VE bekleyen bir şikayet
      aynı anda varken: Admin Paneli'ndeki "Gelen Kutusu" ve "Şikayetler" alt
      sekmeleri kendi sayılarını, üstteki "Geri Bildirim" tab'ı ikisinin
      TOPLAMINI, `UserMenu`'deki "Admin Paneli" satırı da aynı toplamı
      göstermeli — üçü asla ayrışmamalı.
- [ ] **Diğer rozetler.** `UserMenu` → "Arkadaşlar" (bekleyen istek), Setup →
      "Yapay Zeka ile"/"Arkadaşınla" ve bunların alt sekmeleri (`FriendsModal`in
      "Davetler" rozeti 27 Eylül 2026'da sekmeyle birlikte kalktı; istekler
      pencerenin en üstünde "İSTEKLER · N" başlığıyla). Hepsi sağ üst köşede yuvarlak rozet olmalı; başlığa
      gömülü " (N)" biçiminde bir sayı **hiçbir yerde kalmamalı**.
- [ ] **Eski noktalar da artık sayı gösteriyor (16 Ağustos 2026).** Board
      footer'ındaki "Mesajlaşma" ve `UserMenu` avatarı — ikisi de sayısız
      kırmızı noktaydı, kullanıcı fark edilmediklerini bildirince `CountBadge`e
      çevrildi. **Avatar rozeti TOPLAMDIR:** bekleyen arkadaşlık isteği +
      (admin isen) bekleyen geri bildirim/şikayet; menüyü aç, içerideki
      "Arkadaşlar" ve "Admin Paneli" rozetlerinin toplamı avatardakine eşit
      olmalı. Rozet avatarın sağ üst köşesinden taşar (bu doğru); GameHeader'ın
      yatay kaydırılan şeridinde **kırpılmamalı** — oyun ekranında da kontrol et.
- [ ] **Rozet olMAması gerekenler.** "Değiştir (N)" (seçili taş sayısı) ve
      "Rakiplerin · N/3" (seçim ilerlemesi; 27 Eylül 2026'ya kadar "Arkadaşlarını Seç (N/3)") — bunlar bekleyen iş değil,
      metin içinde kalmalı.

## 8. "Bekleyen iş öne çıksın" — varsayılan sekmeler

Rozet bekleyen işi gösterir; bu kural kullanıcıyı oraya götürür. Dört ekran
aynı deseni paylaşıyor, dolayısıyla biri bozulduğunda diğerleri de şüpheli.
Her birinde gerçekten bekleyen bir iş varken ekranı **kapatıp yeniden aç**.

- [ ] **Canlı sekmesi.** Bekleyen davet varsa "Oyun Davetleri", yoksa
      "Devam Edenler" açık gelmeli.
- [ ] **Davet SONRADAN gelmişken.** Yukarıdakinin asıl kırıldığı hâl, ayrıca
      koş: önce "Arkadaşınla"ya bir kez gir (davet YOKKEN — liste önbelleğe
      girsin), çık; **sonra** sana bir davet gönderilsin; tekrar gir.
      "Oyun Davetleri" açılmalı. (Önbellekten hidrate edilen bayat liste
      varsayılanı bir kez yanlış uygulayıp kalıcılaştırıyordu — 5 Ağustos
      2026. Aynısı hesap değiştirmeden, sadece "Yapay Zeka ile"ye gidip
      dönerek de üretilebilir.)
- [ ] **Arkadaşlar penceresi — tek ekran (27 Eylül 2026).** Sekme YOK.
      Sıra: turuncu "Arkadaşını davet et" (telefonda sistem paylaşım sayfası,
      WhatsApp orada) → bekleyen istekler → "ARKADAŞLARIN · N" başlığı
      (sağında "Tüm oyuncular →") → arama kutusu → liste. Gelen istek
      kartında KABUL ET / REDDET **onaysız**, kart düşmeli, KABUL'de kişi
      listeye eklenmeli. "GÖNDERDİĞİN İSTEKLER" (yalnızca bekleyen varsa):
      "Cevap bekleniyor" + GERİ AL (onaysız, satır düşmeli). Aramadan EKLE'ye
      basınca kişi o bölümde belirmeli. Arkadaş satırı: isim + rütbe +
      "3 haftadır", OYNA ve ⋯. **OYNA** → pencere kapanır, Setup →
      Arkadaşınla → form O ARKADAŞ SEÇİLİ, 2 kişi. Aynısını oyun ekranının
      başlığındaki hesap menüsünden dene: oyun kaydedilip kurulum ekranına
      dönmeli. **⋯** → Skor kartı · 2 kişilik oyun kur · 4 kişilik oyun kur
      (form o kişi sayısıyla) · (durum yoksa "Engelle"; engelli/şikayet edilmişse geri alma)
      ayarlar · Arkadaşlıktan çıkar (TEK onaylı eylem). Aramada ("ay") her
      satırda duruma göre TEK düğme: OYNA · EKLE · İSTEK GİTTİ (dokun →
      iptal) · KABUL ET. "Tüm oyuncular →" → başlık "TÜM OYUNCULAR" (SAYISIZ),
      arkadaşlar dahil herkes alfabetik, kaydırdıkça yüklenmeli; "←
      Arkadaşlar" geri dönmeli. Bekleyen istekler bu görünümde de durmalı.
- [ ] ~~**Arkadaşlık ikonları (11 Ağustos 2026).**~~ ⚠ 27 Eylül 2026'dan
      beri Arkadaşlar penceresinde ikon YOK (yazılı düğmeler, yukarıdaki
      madde); bu madde yalnızca Skor Kartı'nın ikonu için geçerli. Eski
      metin: Satır aksiyonları metin değil ikon: kişi-ekle (mavi) · kum saati (gri, dokun → iptal) ·
      kişi-onay (mavi, gelen isteği kabul) · adam- (kırmızı, çıkar —
      yalnızca "Arkadaşlar"da). **Dördü de önce onay sorar**, hiçbiri
      dokunulduğu an iş yapmaz; onayı iptal edince karşı hesapta hiçbir şey
      olmamalı. "Ara & Ekle" (arama + Tüm Üyeler) **zaten arkadaş olunanları
      HİÇ göstermez** — orada kırmızı adam- görünmemeli; bir gelen isteği
      oradan kabul edince satır listeden düşmeli. Bir sayfanın tamamı
      arkadaş çıksa bile "Tüm Üyeler" boş kalmamalı (sonraki sayfa gelir).
      **Aynı üye İKİ KEZ çıkmamalı (27 Ağustos 2026, `20260827153857`):**
      karşılıklı istek göndermiş bir çift varsa o üye tek satır olmalı —
      `list_users_for_friend`/`search_users_for_friend` `friend_requests`'e
      karşılıklı `OR` ile `left join` yaptığından iki yön de satırsa aynı
      profil çoğalıyordu (bkz. `docs/decisions/friends.md`).
      Skor kartında (k-lig → bir satır) arkadaş durumu **yeşil kişi-onay**
      — listedeki kırmızı adam- DEĞİL (bilinçli), dokununca yine çıkarma
      onayı açmalı.
- [ ] **Modal ✕'leri mobil tarayıcıda ıskalamıyor (27 Ağustos 2026).**
      Telefonda (ya da DevTools cihaz kipinde) bir modal aç ve ✕'in tam
      ortasına değil biraz ALTINA/yanına dokun — kapanmalı. Görsel olarak ✕
      aynı boyutta ve aynı yerde durmalı; büyüyen yalnızca tıklama alanı
      (`.tap-expand`, `src/index.css`). Aynısını Setup, Skor Kartı,
      Arkadaşlar, Sohbet, k-lig bilgi ve kutlama banner'ında da dene.
- [ ] **Raf taşını yakalamak kolaylaştı (aynı gün, portla birebir).**
      Taşın biraz ALTINDAN (rafın alt dolgusundan) ya da iki taşın
      ARASINDAN tutmayı dene — sürükleme başlamalı. Taşların boyutu,
      aralarındaki 3 px boşluk ve rafın dış kutusu DEĞİŞMEMELİ.
- [ ] **Titreşimli dokunuş (aynı gün, portla birebir).** Dokunurken
      parmağı biraz kaydır: taslak taş geri alınmalı, raf taşı seçilmeli ve
      istemeden tahtaya konmamalı. Gerçek sürükleme hâlâ çalışmalı.
- [ ] **Taslak taşı geri alma — ilk tıklamada (aynı gün, portla birebir).**
      Tahtaya taş koy, geri almak için üzerine tıkla; biraz altına/yanına
      denk gelse ve o hücre boş olsa bile taş geri gelmeli. Negatif kontrol:
      raftan taş SEÇİLİYKEN komşu boş hücreye tıklayınca harf konmalı.
- [ ] **Oyun kartındaki kalp / mesaj / hamle ikonları (aynı gün).**
      "Tüm Oyunlarım"da bu ikonların biraz altına/üstüne tıkla — ikonun
      eylemi çalışmalı, kart açılıp kapanmamalı. İkonlardan uzak bir yere
      tıklayınca kart eskisi gibi açılmalı. Görsel hiç değişmemeli.
- [ ] **Joker harf ızgarası (aynı gün, portla birebir).** Bir joker oyna →
      harflerin biraz altına/üstüne tıkla: istediğin harf gelmeli, komşu
      satırdaki değil. Harflerin boyutu ve aralığı değişmemeli; konmuş bir
      jokeri düzenlerken "Geri Al" butonu tam eski yerinde olmalı.
- [ ] **Kişiye tıklamak skor kartını açar (11 Ağustos 2026; 27 Eylül'den
      beri sekme yok — istek kartı, arkadaş listesi, arama, tüm üyeler).** "Arkadaşlar", "Davetler" ve "Ara & Ekle" (arama + Tüm
      Üyeler) satırlarında **avatara/isme** tıkla → o kişinin skor kartı
      açılmalı. Aksiyon ikonu bundan ayrışık: ikona tıklamak kartı DEĞİL
      onay diyaloğunu açmalı. Kartın kendi arkadaşlık simgesinden bir işlem
      yapıp (ör. çıkar) kartı kapatınca satırdaki ikon ANINDA yeni duruma
      dönmeli.
- [ ] **Dokunmatikte yapışkan hover (11 Ağustos 2026).** Telefon/tablette
      Setup'ın altındaki "Kullanım Koşulları"na dokun, modalı kapat: linkin
      altında **kalıcı bir çizgi kalmamalı**. Aynısı "Nasıl oynanır?" ve menü
      satırları için de geçerli. Masaüstünde fareyle üzerine gelince alt
      çizgi HÂLÂ çıkmalı (o davranış korunuyor).
- [ ] **Admin paneli.** Bekleyen geri bildirim/şikayet varsa "Geri Bildirim"
      açık gelmeli (yoksa "Büyüme"). Gelen kutusunda bekleyen yokken yalnızca
      şikayet varsa doğrudan **"Şikayetler"** alt sekmesi açılmalı — aksi
      halde rozette sayı görünüp boş bir "Gelen Kutusu" karşılar.
- [ ] **YZ sekmesi.** "Bitenler"e geç, "Arkadaşınla"ya gidip dön —
      "Devam Edenler" açılmalı. (İki taraf da sıfırlanır; bu bilinçli, akıllı
      varsayılan ancak sıfırlanan bir sekmede çalışabiliyor.)
- [ ] **Elle seçim ezilmemeli.** Bir ekranı açıp veri yüklenmeden HEMEN bir
      sekmeye dokun — liste gelince seçimin değişmemeli.
- [ ] **Sekme kendiliğinden DEĞİŞMEMELİ.** Bir sekmede otururken yeni bir
      davet/istek gelsin: yalnızca rozet artmalı, sekme zıplamamalı.
- [ ] **Seçim bir sonraki oturuma TAŞINMAMALI.** "Arkadaşınla" sekmesindeyken
      çıkış yap, sonra Canlı'da **hiçbir bekleyen işi olmayan** bir hesapla
      gir (rozet 0, aktif oyunda sıra rakipte olsun): "Yapay Zeka ile" ile
      açılmalı. Bu, bölüm 1'deki "Login varsayılanı"nın negatif eşi — orada
      sekmenin doğru açılması varsayılanın çalıştığını KANITLAMIYOR, çünkü
      taşınan seçim de aynı sonucu veriyordu. (`Setup`/`LiveGamesTab` çıkışta
      unmount olmuyor, `mainView` hiçbir yerde sıfırlanmıyordu — 5 Ağustos
      2026.)
- [ ] **Varsayılan İKİNCİ hesaba da uygulanmalı.** Bekleyen işi OLMAYAN bir
      hesapla gir (sekme "Yapay Zeka ile"de kalsın), çıkış yap, sonra bekleyen
      daveti/sırası OLAN başka bir hesapla gir: "Arkadaşınla" açılmalı. Aynı
      sekmede ikinci giriş olduğundan, "bir kez uygula" bayrağı hesap başına
      sıfırlanmazsa bu adım sessizce çalışmaz — yukarıdaki maddeyle birlikte
      koş, ikisi birbirinin kör noktasını kapatıyor.

## 9. Auth hata mesajları

> **Gövde `docs/testing-auth.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 9.5. Profil fotoğrafı (Hesap Ayarları)

> **Gövde `docs/testing-auth.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 9.6. Oyun geçmişi — ağ hatası (14 Ağustos 2026)

`fetchMyGames` artık boş listeden AYRI bir `failed` bayrağı taşıyor.
`npm run verify-fetch-my-games` sekiz senaryoyu (çevrimdışı, Favoriler'in
ayrı RPC yolu, misafir, tazelenemeyen token…) sahte bir Supabase ucuyla
otomatik doğruluyor; aşağıdaki liste bunun GERÇEK tarayıcıdaki teyidi.
Mobil eşi `mobile/TESTING.md` bölüm 5'te.

**iPad/mobil Safari'de DevTools yok — uçak modu kullan, ama SAYFAYI
YENİLEME.** Uygulama bir PWA; çevrimdışıyken yenilersen Safari kendi
"internet yok" sayfasını gösterebilir ve test ettiğin şey uygulama olmaz.
Gerek de yok: `fetchMyGames` modal açılınca / sekme değişince koşuyor.

> Bu bölümün ilk sürümü CİHAZDA DÜŞTÜ (14 Ağustos 2026): çevrimdışı hâlâ
> "Bu kategoride henüz kayıtlı oyun yok." çıkıyordu. Sebep `getUser()`in
> ağa gitmesi, `viewer`ın null dönmesi ve akışın `failed` bayrağı devreye
> girmeden erken dönmesiydi (`getSession()`e geçilerek düzeltildi). Yani
> bu maddeler teorik değil — bir kez gerçek bir hata yakaladılar.

- [ ] **Çevrimdışı liste.** DevTools → Network → Offline (ya da uçak modu),
      sonra Skor Kartı → "Tüm Oyunları Gör": **"Oyun geçmişi yüklenemedi.
      Bağlantını kontrol edip tekrar dene."** çıkmalı — "Bu kategoride henüz
      kayıtlı oyun yok." DEĞİL.
- [ ] **Skor Kartı / Arkadaşlar / Canlı davet (3 Kasım 2026).** Çevrimdışı
      Skor Kartı istatistikleri ve Arkadaşlar listesi **"İnternet bağlantısı
      yok"** demeli ("kaydın yok" / "arkadaşın yok" DEĞİL); Canlı oyun
      formunda davet → "…yapay zeka ile çevrimdışı da oynayabilirsin."
- [ ] **Favoriler sekmesi de aynı.** Aynı çevrimdışı durumda "Favoriler"e
      geç: orada da "yüklenemedi" çıkmalı ("Henüz favori işaretlediğin bir
      oyun yok." DEĞİL — o ayrı bir kod yolu, `list_liked_games` RPC'si).

> **Beklenen (hata DEĞİL): "Tümü"de mesaj ~5 sn gecikiyor, "Favoriler"de
> anında çıkıyor.** 17 Ağustos 2026 cihaz turunda gözlendi ve kabul edildi.
> Muhtemel sebep iki yolun HTTP metodunun farklı olması — "Tümü"
> `from('games').select()` ile **GET**, "Favoriler" `list_liked_games`
> RPC'siyle **POST** gönderiyor; tarayıcılar bağlantı hatasında idempotent
> istekleri (GET) yeniden deniyor, POST'u denemiyor. Bekleme her "Tümü"
> dönüşünde tekrarlıyor (tek seferlik bir önbellek etkisi değil). Ölçülerek
> KANITLANMADI; düzeltmek istenirse yol açık: `GameHistoryModal` çevrimdışı
> olduğunu `useOnlineStatus` ile baştan bilip çekimi hiç denemez, mesajı
> anında gösterir ve bağlantı dönünce kendiliğinden tazeler.
- [ ] **"Bitenler" (eski adı Son Oynananlar) — YALNIZCA "Yapay Zeka ile" sekmesinde, İKİ dalı
      da, BU SIRAYLA.** `RecentGamesSection` çevrimdışıyken SADECE orada
      render ediliyor (aşağıdaki Canlı maddesine bkz.), ve koşulu
      (`setGames(cur => (!failed || cur === null ? rows : cur))`) iki
      dallı — yalnızca ikincisini test etmek yarım kalır:
      1. **Önce önbelleksiz:** o oturumda "Son Oynananlar"a HİÇ girmeden
         çevrimdışı ol ve gir → **"İnternet bağlantısı yok ama sorun değil,
         yapay zeka ile çevrimdışı da oynayabilirsin." + "Hemen oyun aç."**
         çıkmalı. **"yüklenemedi" DEĞİL** — `RecentGamesSection`
         `nothingToShow && !online && offlineNode` iken çağıranın verdiği
         düğümü gösteriyor, çünkü çevrimdışıyken "yüklenemedi" demek doğru
         ama kullanıcıya ne yapacağını söylemiyor.
      2. **Sonra önbellekli:** çevrimiçi ol, sekmeye gir (liste dolsun),
         tekrar çevrimdışı ol ve gir → **ESKİ liste kalmalı** (`cur !== null`
         — başarısız çekim ekrandaki listeyi ezmiyor); öneri de çıkmamalı,
         çünkü gösterilecek bir şey VAR.
      (Bu maddenin ilk sürümü 1. dalda "yüklenemedi" bekliyordu ve YANLIŞTI:
      madde 14 Ağustos 2026'da `failed` bayrağıyla birlikte yazıldı, AYNI
      GÜN daha sonra eklenen çevrimdışı öneri [`offlineNode`] onu geçersiz
      kıldı ve bölüm o günden beri hiç koşulmadığı için 17 Ağustos'a kadar
      fark edilmedi. `RecentGamesSection`'da "yüklenemedi" artık yalnızca
      çevrimİÇİ ama çekim başarısızken görünebilir.)
- [ ] **Canlı sekmesinde "Bitenler" ÇEVRİMDIŞI HİÇ ÇİZİLMEZ — bu
      doğru davranış.** "Arkadaşınla"da uçak modu: üç alt sekme de (Devam
      Edenler / Oyun Davetleri / Bitenler) tek bir **"İnternet
      bağlantısı yok"** gösterir; `LiveGamesTab`'ın `!online` dalı hepsini
      birden kısa devre yapıyor, yani orada "eski liste kalmalı" diye bir
      beklenti YOK. Önceden dolu olan liste kaybolur — bilinçli: Canlı
      tarafın her parçası sunucudan geliyor ve o listeden bir oyuna dokunmak
      zaten "bağlantı yok" paneline çıkıyor.
- [ ] **NEGATİF EŞİ ŞART.** ÇevrimİÇİ, gerçekten hiç oyunu olmayan bir
      hesapla aynı ekranları aç: orada NORMAL boş mesajlar çıkmalı. Bu
      olmadan yukarıdaki üç madde hiçbir şey kanıtlamaz — "her durumda
      yüklenemedi yazan" bir hata da onları geçerdi.

## 9.7-9.15. Admin paneli kontrolleri → `docs/testing-admin.md`

Admin panelinin **dokuz** kontrol bölümü (Aktif Oyuncu/Aktivasyon/Retention,
Platform dökümü, Kaynak Hunisi, Oyun Süresi + YZ Dengesi, metrik `?`
rozetleri, Üyeler tablosu alanları, "Hatalar" sekmesi, Sürüm Dağılımı,
kart başlıklarındaki gönderen adı) **ayrı bir dosyaya taşındı** (26 Ağustos
2026, doküman bütçesi: bu dosya 124 KB ile uyarı bandındaydı).

Kesme noktası içeriğin TÜRÜ: hepsi YALNIZCA admin hesabıyla ve çoğu zaman
canlı veriyle koşulan kontroller; buradaki geri kalan liste normal bir
kullanıcı hesabıyla koşuluyor. Hiçbir madde değişmedi, numaralar korundu.
Kararların kendisi (neden bu metrik, neden bu tanım) hâlâ
`docs/decisions/admin-panel.md`'de.



## 10. k-lig ödül & rütbe sistemi → `docs/testing-klig.md`

Taşındı (15 Aralık 2026, doküman bütçesi) — bkz. `docs/testing-klig.md`.

## 10.5 k-lig — Beyin Ligi sekmesi (2 Ekim 2026) → `docs/testing-klig.md`

Taşındı (15 Aralık 2026, doküman bütçesi) — bkz. `docs/testing-klig.md`.

## 11. Karşılama katmanı (18 Ağustos 2026)

> **Gövde `docs/testing-tanitim.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 12. Hoş geldiniz e-postası (21 Ağustos 2026)

Yeni üyeye tek seferlik karşılama maili. **Kayıt anında DEĞİL, e-posta
adresi DOĞRULANDIĞINDA** gönderilir — bu ayrım testin tamamını belirliyor.

- [ ] **Onay linkine tıklamadan mail GELMEMELİ.** Tek kullanımlık bir
      adresle kayıt ol, onay mailini AÇMA: hoş geldiniz maili gelmemeli.
      (Gelirse tetikleyici yanlış yere bağlanmış demektir.)
- [ ] **Onay linkine tıklayınca GELMELİ.** Aynı hesapta onayı tamamla →
      "Kelimeki — Hoş Geldiniz" konulu mail gelmeli.
- [ ] **Metin ve marka.** Logo + beyaz kart (diğer maillerle aynı), hitap
      baştan sona SİZ, "hoş geldiniz" AYRI yazılmış, "Görüş Bildir" adı
      geçiyor, tek düğme: **Hemen Oyna**.
- [ ] **Düğme çalışıyor** → kelimeki.com açılmalı.
- [ ] **İKİNCİ bir mail GELMEMELİ.** Aynı hesapla çıkış yapıp tekrar giriş
      yap, birkaç saat sonra tekrar kontrol et — karşılama maili hayatta
      bir kez gider.
- [ ] **Mevcut üyelere GİTMEMELİ.** Özellik canlıya çıktıktan sonra eski
      üyelerin hiçbiri karşılama maili almamalı (geriye dönük doldurma bunu
      garantiliyor; biri alırsa doldurma atlanmış demektir).
- [ ] **Admin panelinde iz.** Üyeler tablosunda yeni üyenin satırı normal
      görünmeli; hata olursa Supabase Edge Function loglarında
      `[notify-welcome]` satırlarına bak.
- [ ] **Bildirimleri kapatan almamalı** (uç durum): Hesap Ayarları'ndan
      "e-posta bildirimleri"ni kapatmış bir hesap yeni bir adresi
      doğrularsa mail gitmemeli.

## 13. Canlı liste — düşen istek (21 Ağustos 2026)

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
## 13.5 Tanıtım — ilk oyun ("Oynayarak öğren", 7 Eylül 2026)

> **Gövde `docs/testing-tanitim.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 13.6 Tanıtımın devamı — ipuçları, tekrar oynama, ölçüm (8 Eylül 2026)

> **Gövde `docs/testing-tanitim.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 13.7 Oyun sonu kutlaması — ilk galibiyet / ilk puan (12 Eylül 2026)

> **Gövde `docs/testing-tanitim.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 13.8 Taş değiştirme sınırı — torbada kalan kadar (14 Eylül 2026)

Kullanıcı raporuyla (Asnmzr) bulundu: torbada 4 taş kalmışken 7 taş
değiştirilebiliyordu. Kural dört kopyada birden değişti, ama **sunucu
dalı** (Canlı oyun + YZ) otomatik koşulamıyor — iki gerçek oturum ve
torbanın gerçekten tükenmesi gerekiyor.

Kurulum: torbanın 7'nin altına inmesi için oyunu sona doğru götür
(`Torba` penceresi kalan sayıyı yazıyor).

- [ ] **Yerel/YZ oyunu:** torbada 4 taş varken "Değiştir" → 5. taşa
      dokunulduğunda taş SEÇİLMİYOR ve *"Torbada 4 taş var — en fazla 4 taş
      değiştirebilirsin."* çıkıyor. Dördüncüye kadar seçim normal.
- [ ] Seçimi 4'ten 3'e düşür → uyarı kayboluyor, "Değiştir (3)" çalışıyor.
- [ ] Değişim uygulandıktan sonra `Torba` penceresindeki sayı DEĞİŞMİYOR
      (4 kalmalı) ve raf 7 taş.
- [ ] **Canlı oyun:** aynı senaryo, aynı metin. ⚠ Ters yön: sınırın
      ALTINDAKİ bir değişim (torba 4, seçim 2) sunucuda REDDEDİLMEMELİ.
- [ ] **YZ (Canlı):** torba 7'nin altındayken YZ'nin tıkandığı bir tur
      yakalanırsa, YZ **pas geçmiyor**, taş değiştiriyor (hamle geçmişinde
      `Değiştirme`). ⚠ Bu, migration ile `play-ai-turn` deploy'unun
      birlikte gittiğinin tek saha kanıtı — biri eksikse YZ sessizce pas
      geçmeye düşer, hata görünmez.
- [ ] **Eski istemci (mağazadaki paket):** sunucu kuralı istemciden önce
      canlıya çıktıysa, eski uygulamada 7 seçilip gönderilebilir — beklenen
      sonuç sessiz başarı DEĞİL, aynı Türkçe metnin hata olarak görünmesi.

## 13.9 Canlı oyun — telefon YATAY tutulduğunda (22 Eylül 2026)

Kullanıcı ekran görüntüsüyle bildirdi (ana ekrana eklenmiş web uygulaması,
iPhone yatay, 844×390 CSS px): Canlı bir oyunda tahta ekranı dolduruyor, raf
ve butonlar altta kalıyor ve **hiçbir uyarı çıkmıyordu**. Sebep:
`App.tsx` Canlı oyunda `<OnlineGameScreen/>` ile ERKEN DÖNÜYOR, oysa
`<LandscapeHint/>`in iki mount noktası da o dönüşün altındaydı.

⚠ **Bu blok otomatik test edilemez** — iki gerçek oturum + gerçek Supabase
gerektiriyor. `tests/board-fit.spec.ts` yalnızca YEREL oyun ekranını ölçüyor.

**Telefonda, Canlı bir oyun açıkken:**

- [ ] Telefonu **yatay** tut → **TAM EKRAN** "Telefonunuzu dikeye çevirin"
      bloğu çıkıyor. (22 Eylül 2026'dan önce bu ekranda HİÇ uyarı yoktu.)
- [ ] ⚠ **Arkada hiçbir şey görünmüyor** — ne tahta, ne yarım raf, ne açık
      kalmış bir pencere. Kullanıcının isteği birebir buydu: *"boş ekranda,
      arka planda bozuk görüntü vb olmadan"*.
- [ ] ⚠ **Blok KAPATILAMAZ** — ✕ yok, dokunmayla geçilmiyor. Tek çıkış
      çevirmek. (Kapatılabilseydi geriye yine bozuk düzen kalırdı.)
- [ ] **Dikeye dön** → blok kalkıyor ve oyun **kaldığı yerden** devam ediyor
      (taşlar, skor, sıra korunmuş — blok kaplayıcı, sökücü değil).
- [ ] ⚠ **TABLETTE ve açık KATLANABİLİRDE blok ÇIKMAMALI** — blok yalnızca
      TELEFONDA (ekranın kısa kenarı < 600px) ve yükseklik yetmediğinde
      çıkar. ⚠ **iPad'de SAFARİ'de (ana ekran uygulamasında değil) yatay
      aç** — adres/sekme çubuğu + üstteki "Open in the Kelimeki app" bandı
      sayfayı ~619px'e indiriyor, yani yalnızca yüksekliğe bakan eski kapı
      burada HER açılışta blok çıkarıyordu (23 Eylül 2026, kullanıcı
      bildirdi). Blok çıkmamalı; tahta küçülür, raf en fazla birkaç piksel
      kaydırmayla görünür. **Bu madde kritik:** blok sert olduğu için
      yanlış tetiklenmesi uygulamayı tamamen kullanılamaz yapar — eski
      `#landscape-block` tam bu yüzden (iPad'de trackpad varken) kaldırılmıştı.

**Klavye — kullanıcının işaret ettiği vaka (22 Eylül 2026):**

- [ ] **DİKEY** telefonda Canlı oyun sohbetini aç, mesaj kutusuna dokun →
      klavye açılıyor, ekran kısalıyor ama **blok ÇIKMIYOR**, yazmaya devam
      edebiliyorsun.
- [ ] Mesajı gönder / kutudan çık → klavye kapanıyor, blok yine çıkmıyor
      (dikeydesin).
- [ ] iPad'de klavye kılıfıyla, **yatay** konumda mesaj yazılabiliyor — iPad
      hiçbir koşulda bloklanmamalı (telefon değil — bkz. yukarıdaki Safari
      maddesi).

**Aynı oyunda, tahtanın boyu:**

- [ ] Yatay iPad'de (ana ekran web uygulaması) köşe rakamları ("1"/"2") ve
      "X2" filigranı tahtanın içinde kalıyor — 23 Eylül 2026'ya kadar "2"
      tahtanın alt kenarından taşıyordu.

- [ ] Yatay iPad / açık katlanabilir gibi "geniş ama kısa" bir ekranda raf ve
      butonların tamamı **kaydırmadan** görünüyor.
- [ ] ⚠ Görünmüyorsa `BOARD_CHROME_PX` bayatlamıştır: o sabit YEREL ekranda
      ölçüldü, Canlı ekranın başlığı 6px daha uzun olduğu için **7px pay**
      eklendi. Canlı ekranın alt şeridi de değiştiyse pay yetmez — sayıyı
      yeniden ölç ve `utils/boardFit.ts`teki notu güncelle.

⚠ **Telefon YATAYDA tahta zaten küçük kalır (324px taban) ve bu bilinçli:**
o boyda krom tek başına ~308px, viewport 375–430 — hiçbir sınır değeri oyunu
oynanabilir yapmaz. Doğru davranış banner'ın "dikeye dön" demesi. Telefon
yatayı gerçekten açmak YAN YANA bir düzen ister (ROADMAP #38 — eski #26).

## 13.10 Rastgele Oyuncu — açık ilan (3 Ekim 2026) → `docs/testing-rastgele.md`

İki gerçek hesap (+ eşzamanlı kabul için üçüncü) ve eski sürümlü bir istemci
ister: ilan aç/kabul/ayrıl/iptal, 3 sınırı, "önce bir oyun bitir" kapısı, karma
kadro, eski istemci maskesi, rozetlerin DEĞİŞMEMESİ, şerit yoklaması. TESTING.md
uyarı bandına girdiği için ayrı dosyada (kök `CLAUDE.md` → "Doküman Boyutu
Bütçesi"); yeni Rastgele Oyuncu kontrolleri BURAYA değil oraya yazılır.

## 14+ — Tarihli turlar → `docs/testing-turlari.md`

Belirli bir düzeltmenin gerilemediğini doğrulayan tarihli turlar (14'ten
sonrası: "← Çıkış" (eski "← Geri", 5 Kas), giriş varsayılanı, joker dokunmatik, hukuki sayfalar,
dokunma hedefleri, bölge kuralı, davet sayfası, hesap silme, `destek@`
ayrımı ve devamı) ayrı dosyaya taşındı — 7 Eylül 2026, doküman boyutu
bütçesi. Bölüm numaraları korundu.

## Canlı oyun — sahte "Sıra sende değil." (11 Eylül 2026'da düzeltildi)

Bu maddenin kaynağı gerçek bir saha hatası: hamle sunucuda İŞLENMİŞKEN
ekranda `Sıra sende değil.` çıkıyordu. Düzeltme idempotency anahtarını
hamleye bağlı tutuyor; otomatik testler anahtarın korunduğunu kanıtlıyor
ama **gerçek ağ koşulunu** (yanıtı kaybolan istek) kanıtlayamaz.

- [ ] **Zayıf/kesintili ağda hamle gönder.** Sırası sendeyken taşları koy,
      `OYNA`ya bas ve gönderim sürerken bağlantıyı kes/aç (uçak modunu
      kısa süre aç-kapa). Beklenen: ya hamle geçer, ya "bağlantı yok"
      mesajı çıkar. **ÇIKMAMASI gereken:** `Sıra sende değil.`
- [ ] **Hata gördükten sonra TEKRAR dene.** Herhangi bir sebeple gönderim
      hatası aldıysan aynı taşlarla `OYNA`ya tekrar bas. Beklenen: hamle
      geçer (sunucu aynı anahtarı "zaten işledim" der). ⚠ Ekranda ham
      `PostgrestException(...)` dizesi ASLA görünmemeli — yalnızca Türkçe
      cümle.
- [ ] **Aynı turda ikinci bir hamle SESSİZCE yutulmamalı.** Bir hamle
      oynadıktan sonra sıra sana tekrar geldiğinde normal oyna: hamle
      işlenmeli. (Anahtar başarıda temizlenmezse sunucu bunu "zaten
      işledim" sayıp yutardı — düzeltmenin ters yöndeki riski.)
- [ ] Aynı üçü **PAS GEÇ** ve **DEĞİŞTİR** için de geçerli.
- [ ] **Arka plandan dönüp hemen oyna (29 Eylül 2026).** Uygulamayı/sekmeyi
      birkaç dakika arka planda tut (rakip bu arada oynasın), dön ve
      hemen hamleni gönder. Beklenen: `OYNA`dan sonra taşlar yerleşir, raf
      7'ye tamamlanır, düğme kapanır — Realtime soketi düşmüş olsa bile
      (ekran sunucuyu kendisi okuyor). **OLMAMASI gereken:** taşlar taslak
      gibi tahtada kalıp `OYNA`nın etkin kalması, ikinci basışta
      `Sıra sende değil.` Web + uygulama.

- [ ] **Yavaş/zayıf ağda bir Canlı oyuna gir.** Listeden bekleyen bir oyuna
      dokun. Beklenen: ya ekran açılır, ya **en geç ~20 sn içinde**
      "Tekrar Dene" paneli çıkar. **OLMAMASI gereken:** dakikalarca
      `Yükleniyor…` yazısında asılı kalmak.

Kayıt: `docs/decisions/live-game.md` → "Sahte 'Sıra sende değil.'" ve
"Sonsuz 'Yükleniyor…'".

## 9. Hamle Avı (3 Kasım 2026, ROADMAP #48 — web yarısı)

> **Gövde `docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 10. Son-raf joker balonu (25 Kasım 2026 — #983'ün ÜSTÜNE istifli taslak PR)

> Mobil port ikizi (Parça 261): `mobile/TESTING.md` §37. Otomatik kapsam: `npm run verify-tutorial-script` (karar tablosu + metindeki 25/50/−10'un kurala bağlanması).

- [ ] Yerel oyun (YZ'ye karşı): torba BOŞALANA kadar oyna (~30. hamle, "Torba 0"); rafında joker varken sıra sana geçince rafın ÜSTÜNDE mavi balon: "Tek veya çift jokerle bit, +25/50 puan bonus kazan. Ama dikkat, elinde kalırsa -10 puan yazar." ~7 sn kalır (öteki balonlardan uzun).
- [ ] Bir kez: oyundan çıkıp yenisinde (ya da sayfayı yenileyip) aynı durumda TEKRAR çıkmamalı (cihaz sayacı; sıfırlamak için devtools → localStorage `kelimeki:hint-shown:joker` sil).
- [ ] Taş koymaya başlayınca (taslak) balon hemen kalkar.
- [ ] ÇIKMAMALI: rakibin sırasında, torba doluyken, rafta joker yokken.
- [ ] Canlı oyun (iki oturum): aynı koşullarda kendi rafının üstünde çıkar; rakibin ekranında (rafında joker yoksa) çıkmaz. Balonun mesaj şeridini kapatması sorun değil (4-7 sn).
- [ ] Balon diğer eğitim balonlarıyla AYNI anda iki tane görünmez (yeni balon eskisinin yerine geçer).

## 11. Başkasının skor kartında oyun geçmişi o kişinin gözünden (27 Kasım 2026, ROADMAP #49 seçenek (a))

> Mobil port ikizi: `mobile/TESTING.md` §40. Otomatik kapsam YOK (iki hesap + gerçek oyun gerekir).

✅ **Web CANLIDA DOĞRULANDI (27 Kas 2026, kullanıcı: *"Test ettim, doğru çıktı"*; `kelimeki.com` sha `a884f57`).** Madde madde hangilerinin koşulduğu bildirilmedi; bildirilirse buraya işlenir. Port yarısı (§38) henüz yayında değil.

- [ ] Hesap A ile bir oyun bitir (4 kişilik, rakipler arkadaş/YZ olabilir). Hesap B ile giriş → Skor Kartı/k-lig'den A'nın kartını aç → "Tüm Oyunlar": A'nın oyununda A'nın satırı KALIN + altın puanla görünür ("Sen" yazmaz, A'nın GÜNCEL takma adı yazar).
- [ ] O oyunun tahta altındaki "Hamleler" penceresi: A'nın koltuğunun kutuları (vergi dahil) çıkar, yalnızca TOPLAM kutusu değil.
- [ ] Eski kayıt (players alanı yok): A'nın satırı "Sen" değil A'nın adı; rakip "En iyi rakip".
- [ ] A, takma adını değiştirmişse eski oyunlarında A'nın satırı yeni adla görünür; başkasının satırları eski adlarıyla kalır.
- [ ] Favoriler sekmesi: A'nın beğendiği, A'nın OYNAMADIĞI bir oyunda hiçbir satır vurgulanmaz ve hamle penceresi yalnızca toplamı gösterir (BİLİNÇLİ — seçenek (a)); A'nın kendi oyunu olan favoride vurgu çıkar.
- [ ] Sohbet ve "Tekrar Oynat" B'nin A'nın kartında göremeyeceği yerde KALIR (gizli).
- [ ] Kendi kartımda (Hesap A kendi geçmişine bakar) hiçbir şey değişmedi: "Sen"/güncel takma ad, 4 kutu.

## 12. Hamle Avı çözülen bulmaca sayacı (27 Kasım 2026, ROADMAP #51 ön adımı — 1.1.8 taslak PR)

> **Gövde `docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## 13. Kelime Avı sonuç ölçümü — web (15 Aralık 2026, ROADMAP #56, 1.2.0 treni)

> **Gövde `docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## Harf Ağı (15 Aralık 2026, ROADMAP #57 — web)

> **Gövde `docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## Harf Ağı sonuç ölçümü — web (15 Aralık 2026, ROADMAP #57, 1.2.0 treni)

> **Gövde `docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## Hata avı 2. tur — 3. parça: Hamle Avı deposunun sahibi — web (17 Aralık 2026, HA2-W7)

> **Gövde `docs/testing-mini-oyunlar.md`'e taşındı (18 Ara 2026, boyut bütçesi).** Başlık ve numara burada kaldı; aynı başlıkla orada ara.

## Hata avı 2. tur — 3. parça düzeltmeleri — web (17 Aralık 2026, PR #1089)

Kayıt: `docs/decisions/roadmap-arsiv.md` → "Hata avı 2. tur — 3. parça". Hepsi yalnız web.

- [ ] **Kart rozeti arka plandan dönüşte (HA2-W3).** Telefonda girişli ana sayfayı aç → uygulamayı/sekmeyi arka plana al → başka hesaptan bir Canlı davet gönder (ya da sırayı bu hesaba geçir) → dön: "Arkadaşınla Canlı" kartının rozeti sayfa yenilemeden gelmeli, uygulama ikonundaki rozetle AYNI sayı olmalı.
- [ ] **Canlı ekranın onay pencereleri klavyede (HA2-W5).** Masaüstünde Canlı oyunda: vergili hamle → OYNA ("Sınır İhlali!"), PAS ("Pas Geçiyorsun!"), biten oyunda "Tekrar Oyna", ilk açılışta mesajlaşma tanıtımı, yeni mesaj penceresi. Her birinde açılınca odak pencerenin içinde, Tab dışarı kaçmıyor, kapanınca odak geri dönüyor. Esc: Sınır İhlali/Pas/yeni mesaj/Tekrar Oyna (onay, engel, hata aşaması) KAPATIR; Tekrar Oyna "Gönderiliyor…"/"gönderildi" aşamasında ve mesajlaşma tanıtımında KAPATMAZ.
- [ ] **Arkadaş araması (HA2-W8).** "Ara & Ekle"de hızlıca yaz/sil (her adımda ~0,5 sn bekleyerek): liste her zaman kutudaki SON metnin sonuçlarını göstermeli. "Tüm Üyeler" aşağı kaydırılınca sayfalar tek tek gelmeli, aynı kişi iki kez listelenmemeli.

## Hata avı 2. tur — 3. parça düzeltmeleri — Canlı ekran (17 Aralık 2026, PR #1090)

Kayıt: `docs/decisions/roadmap-arsiv.md` → "Hata avı 2. tur — 3. parça" (HA2-W1 · W2 · W6). Port yarısı sürüm treniyle ayrı gelir; aradaki günlerde mobil eski davranışta.

- [ ] **Açılmamış YENİ oyunda mesaj noktası (HA2-W6).** A, B'yi Canlı'ya davet etsin; B kabul etsin ama oyunu AÇMASIN; A sohbete iki mesaj yazsın → B oyunu web'de ilk kez açsın: Mesajlaşma düğmesinde **2** görünmeli. Sohbeti açıp kapatınca 0; sayfayı yenileyince yine 0. (Eski bir oyunu — 2 Ekim 2026 öncesi — ilk kez açmak hâlâ 0 gösterir, bilinçli.)
- [ ] **Taş değiştirmeden sonra mod kapanıyor (HA2-W2).** Canlı oyunda DEĞİŞTİR → taş seç → onayla: sıra rakibe geçince ekranda "Değiştireceğin taşları seç" kalmamalı, raf normal görünmeli. (Yarış dar; özellikle rakip YZ ise birkaç kez dene.)
- [ ] **Üst üste senkron (HA2-W1).** Telefonda Canlı oyunu aç → arka plana al → rakip oynasın → hemen öne dön (ön plan senkronu + Realtime aynı anda): rakibin hamlesi tahtada kalmalı, bir an görünüp geri GİTMEMELİ; sıra göstergesi geri dönmemeli.

### Canlı oyun formu — arkadaş şeridi (25 Aralık 2026)

- [ ] Arkadaşlar iki satırda yana kayıyor; sağdaki kolon yarım görünüyor; altta konum çubuğu.
- [ ] Sayfa sonuna kadar kaydırınca "Davet Gönder" hâlâ görünüyor.
- [ ] Seçilen arkadaşta koltuk renginde halka + ✓; arama şeridi süzüyor; "?" ve "+" hep duruyor.
