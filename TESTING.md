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

## 3. Oyun içi mesajlaşma

- [ ] **İlk açılış.** Tahtanın altındaki "Mesajlaşma" → hoşgeldin popup'ı
      ("Devam") → sohbet penceresi. Buton yalnızca Canlı oyunlarda görünmeli,
      YZ oyununda hiç olmamalı.
- [ ] **Sohbet Kuralları onayı (25 Eylül 2026).** Kuralları hiç kabul
      etmemiş bir hesapla ilk mesajı gönder → mesaj GİTMEDEN "Sohbet
      Kuralları" penceresi çıkmalı. "Vazgeç" → mesaj gitmemeli, yazdığın
      metin kutuda KALMALI. Tekrar gönder → "Kabul ediyorum" → pencere
      kapanıp mesaj HEMEN gitmeli. Sayfayı yenile, başka bir oyunda ve
      mobilde aynı hesapla yaz → pencere bir daha ÇIKMAMALI (onay hesaba
      bağlı). Sunucuda: `select chat_rules_version, chat_rules_accepted_at
      from profiles where id = …` → `1` ve kabul anı. "Kullanım
      Koşulları'nın tamamı" bağlantısı koşulları pencerenin ÜSTÜNDE açmalı.
- [ ] **Küfür süzgeci (25 Eylül 2026, ROADMAP #37).** Listede olan bir
      kelimeyi içeren mesaj gönder ("bu hamle salak" gibi) → İKİ tarafta da
      `bu hamle *****` görünmeli, mesajın geri kalanı ve büyük/küçük harfi
      aynen kalmalı. "ama" / "amaç" / "sıkıcı" gibi masum kelimeler
      MASKELENMEMELİ. Mağazadaki ESKİ mobil paketten gönderilen mesaj da
      maskeli gitmeli (süzgeç sunucuda). Admin dökümü: `docs/testing-admin.md`
      §9.25.
- [ ] **Takma isim süzgeci.** Kayıt formunda ya da Hesap Ayarları'nda
      listede olan bir kelimeyi takma isim olarak yaz (ör. `Salak_Test`) →
      "Bu takma isim kullanılamaz." ve buton pasif. Mağazadaki eski mobil
      pakette aynı ad "kullanımda" görünür (bilinen, #640 düzeltir).
 ve canlı "x/200" sayacı çalışmalı.
      Kendi mesajın sağda/kendi renginde, karşınınki solda.
- [ ] **Yönlendirme etiketi (2 Eylül 2026, kullanıcı isteği).** Mesaj
      kutusunun HEMEN ÜSTÜNDE "Oyunculara buradan mesaj gönder" yazmalı;
      yazmaya başlayınca kaybolan `Mesajınızı girin` yer tutucusu da
      YERİNDE kalmalı (etiket onun yerine geçmedi, ona EK). Aynı satır
      portta da var — ikisi birlikte kontrol edilmeli.
- [ ] **Sıralama — en yeni EN ÜSTTE, ÜÇ ekranda birden.** Sohbet penceresi
      (`ChatModal`), biten oyunun sohbet arşivi (Tüm Oyunlarım → konuşma
      balonu rozeti) ve admin sohbet dökümü (Şikayetler → "Sohbeti
      Görüntüle"). Üçü de aynı `ChatThread`'i besliyor ama yön kararı her
      birinin KENDİ çağrısında — biri değişirse üçü de kontrol edilmeli.
      (9 Ağustos 2026'ya kadar yalnızca sohbet penceresi doğru yöndeydi;
      iki arşiv ekranı ters duruyordu. Admin dökümü ise 10 Ağustos akşamına
      kadar canlıda hâlâ ters kaldı — düzeltme port dalında mahsur
      kalmıştı, bkz. `CLAUDE.md` → "Port dalında mahsur kalan web
      düzeltmeleri".)
- [ ] **Yazışma gizliliği (10 Ağustos 2026).** k-lig'den başka bir oyuncunun
      kartına gir → "Tüm Oyunlar". Onun **katılmadığın** bir Canlı oyununun
      kartında konuşma balonu rozeti **HİÇ ÇIKMAMALI** — ne sayı ne içerik.
      Kendi katıldığın oyunlarda normal görünmeli; admin hepsini görebilmeli.
      (O tarihe kadar `games.messages` girişli HERKESE açıktı — skor/tahta
      herkese görünür olsa da yazışma değil.)
- [ ] **Kafa kafaya oran çubuğu (3 Eylül 2026) — İKİ HESAP GEREKİR.**
      A hesabıyla gir, k-lig listesinden B'nin kartını aç. Alt satırda solda
      `Tüm Oyunlar` butonu (SOLA yaslı; kendi Skor Kartı'ndaki buton da artık
      aynı adı taşıyor ve sola yaslı — ikisini yan yana karşılaştır), sağda
      ÜÇ satır: en üstte yüzdeler, ortada **B'nin avatarı · üç renkli çubuk ·
      A'nın (senin) avatarı**, en altta oyun sayısı ORTALI. İsim YAZMAMALI.
      - **Yüzdeler kendi renklerinde ve kendi alanlarının üzerinde:** sol
        kırmızı, sağ yeşil. Çok tek taraflı bir skorda (ör. 1–19) dar
        dilimin etiketi çubuğun dışına TAŞMAMALI ve iki etiket
        ÇAKIŞMAMALI.
      - **Beraberliğin yüzdesi HİÇ yazmamalı** — ortadaki gri bant görünür,
        ama üstünde sayı yok.
      - Bir uç %0 ise o etiket yazılmamalı, ama kalan etiket ortaya
        KAYMAMALI (sağdaysa sağda, soldaysa solda kalmalı).
      - Renkler soldan sağa: **B'nin kazandıkları (kırmızı) · beraberlik
        (gri) · senin kazandıkların (yeşil)** — yani her avatar kendi
        tarafındaki dilime bakıyor.
      - **AYNA KONTROLÜ (asıl kontrol bu):** B hesabıyla gir ve A'nın
        kartını aç. Oyun sayısı AYNI olmalı, kazanma/kaybetme rakamları
        TERSİNE dönmeli (A'da 5-9 ise B'de 9-5). Tutmuyorsa sunucudaki
        eşleme yanlış.
      - **Kendi kartında ÇUBUK HİÇ ÇIKMAMALI** (hesap menüsü → Skor Kartı).
      - Hiç oynamadığın birinin kartında da çıkmamalı — çubuk yerine
        yalnızca `Tüm Oyunlar` butonu görünür.
      - **YALNIZCA 2 kişilik Canlı oyunlar sayılır** (kullanıcı kararı): 4
        kişilik ortak bir oyununuz varsa sayıya girmemeli. YZ oyunları da
        girmemeli.
      - Teslim olarak biten bir oyununuz varsa teslim olan taraf KAYBETMİŞ
        sayılmalı — iki taraf da 0 puanla bitmiş olsa bile beraberlik
        görünmemeli.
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
- [ ] **Hamle geçmişi ikonu (12 Ağustos 2026).** Tüm Oyunlarım'da, dökümü
      OLAN kartlarda küçük bir döküman ikonu olmalı; dokununca o oyunun TAM
      hamle dökümü açılmalı (kelime + ham puan + ×2/×3 rozetleri,
      Bingo/Sınır İhlali etiketleri, toplam puan).
      Çevrimdışıyken dokunulunca "kaydedilmemiş" DEĞİL "Bağlantını kontrol
      edip tekrar dene." demeli — ikisi ayrı durum.
- [ ] **İkon YALNIZCA dökümü olan kartta (aynı gün düzeltildi).** Kolon
      12 Ağustos 2026 15:27 UTC'de açıldı; ondan ÖNCE biten YEREL oyunların
      dökümü kurtarılamıyor, Canlı oyunlar geriye dönük dolduruldu. Yani
      **eski YZ kartlarında ikon HİÇ çıkmamalı** (ilk sürüm çıkarıyor ve
      boş bir diyalog açıyordu), Canlı kartlarda çıkmalı.
      **EN KRİTİK KONTROL — kural tür bazlı DEĞİL:** yeni bir YZ oyunu
      sonuna kadar bitir; O kartta ikon ÇIKMALI ve döküm dolu gelmeli.
      Çıkmıyorsa `buildGameRecord`/`saveGame` zinciri `moves`u yazmıyor
      demektir (yani "YZ'de hiç gösterme" gibi yanlış bir kural kalmış).
- [ ] **Dokunmatikte ikona tek dokunuşta basılabilmeli (aynı gün, mobil
      cihaz testinden geldi).** iPad/telefonda parmakla dene: "tam
      basamazsan kart açılıp kapanıyor" olmamalı. Ölçüt yanındaki **sohbet
      rozetiyle aynı kolaylık** — dokunma kutuları ölçülerek eşitlendi
      (280px² vs 255px²). İkonun GÖRSEL konumu ve sohbet rozetiyle
      arasındaki 6px boşluk değişMEmeli (`-mx-1` negatif margin tam bunun
      için); kayma varsa dolgu/margin dengesi bozulmuş demektir. Mobil
      uygulamada aynı kartı aç — iki platform aynı hissi vermeli.
- [ ] **Karşı tarafta.** Sohbet kapalıyken gelen mesaj için popup (gönderenin
      avatarı + adı + metin) çıkmalı ve **yalnızca elle** kapanmalı; butonda
      **sayı rozeti** belirmeli (16 Ağustos 2026'ya kadar sayısız bir
      noktaydı). İKİ mesaj gelirse rozet **2** göstermeli; sohbeti açınca
      sıfırlanıp kaybolmalı. Rozet "Mesajlaşma" etiketinin son harflerini
      kapatır — bilinen ve kabul edilen bedel, kırpılma DEĞİL; ama sağdaki
      "Nasıl Oynanır?" ile ÇAKIŞMAMALI (dar bir telefonda kontrol et).
- [ ] **Geç giriş.** Uygulama kapalıyken mesaj gelsin; tekrar girince rozet
      doğru sayıyla çıkmalı. Hiç yeni mesaj yokken **çıkmamalı** (ilk sürümde
      yanlış pozitif veriyordu).
- [ ] **Engelleme (eski "Sessize alma").** Sohbet başlığındaki dişli → kişi → "Kişiyi Engelle"
      → onay. Artık o kişiden **popup ÇIKMAMALI**, ama **rozet ARTMALI**
      (15 Ağustos 2026 kararı: mute yalnızca popup'ı bastırır) ve mesajları
      sohbette görünmeye devam etmeli. İsminin yanında 🚫 çıkmalı.
      Aynı oyunda susturulMAMIŞ başka biri yazarsa hem rozet hem popup
      çıkmalı (4 kişilik bir oyunda kontrol edilebilir).
- [ ] **Rapor etme.** Aynı panelden neden yazıp gönder → onay → **"Şikayetiniz
      iletildi."** ekranı. Rozet 🚩'a dönmeli (rapor otomatik olarak engeller
      de). Raporlanan kişide **hiçbir değişiklik olmamalı** (bilinçli:
      endüstri standardı, misilleme riski).
- [ ] **Mesaja dokunma.** Karşı tarafın mesaj balonuna dokununca da aynı ayar
      paneli o kişiyle açılmalı.
- [ ] **Kişi bazlı kalıcılık.** Aynı kişiyle YENİ bir Canlı oyun aç: 🚫/🚩
      rozetleri orada da görünmeli (durum oyuna değil kişiye bağlı).
- [ ] **Geri çekme.** "Raporu Geri Çek" → onay. Bayrak kalkmalı; engel
      bundan etkilenmemeli (bağımsız). Aynı kişi tekrar raporlanabilmeli.
- [ ] **Oyun BİTTİKTEN sonra geri alma (14 Ağustos 2026).** Şikayet ettiğin
      kişiyle oyun bitsin (ya da listeden düşsün). Hesap menüsü → Arkadaşlar →
      "Arkadaşlar": o kişinin satırında, "arkadaşlıktan çıkar" ikonunun
      **SOLUNDA** 🚩 (yalnızca engellediysen 🚫) çıkmalı; dokununca
      "Kişi Ayarları" paneli açılmalı ve oradan şikayet geri çekilip/sessizden
      çıkılabilmeli. Panel kapanınca ikon **HEMEN** kaybolmalı.
      **Negatif eş:** hiçbir moderasyon durumu OLMAYAN bir arkadaşın satırında
      bu ikon **hiç görünmemeli** — ikisini birlikte kontrol et, yoksa
      "koşulsuz çizen" bir hata da geçer gibi görünür.
      Bu, o güne kadar kapalı olan tek yolun açılması: geri almanın tek girişi
      AKTİF bir oyunun sohbet ayarlarıydı, yani şikayeti geri çekmek için
      raporladığın kişiyle yeni bir oyun açman gerekiyordu.
      **Yeni şikayet buradan açılAMAZ** (bilinçli — şikayet konuşmaya bağlı);
      panel bunu söyleyen bir not göstermeli.
- [ ] **Geri çekilen rapor admin'de hâlâ "okunmamış".** Kart "Geri Çekildi"
      rozetini alır ama soluklaşMAmalı ve bekleyen sayaçlarından düşMEmeli —
      admin ne yaşandığını görüp okundu işaretlemeyi kendisi seçmeli. (Bir
      dönem geri çekme otomatik `handled=true` yapıyordu; rapor admin hiç
      bakmadan "incelenmiş" görünüyordu.)
      **Bu madde 14 Ağustos 2026'ya kadar hiç GEÇMİYORDU ve kimse fark
      etmedi:** 4 Ağustos'taki düzeltme yanlış bir SQL overload'ına
      uygulanmış, istemcinin çağırdığı sürüm 10 gün boyunca `handled=true`
      yapmaya devam etmişti (`fix_withdraw_report_wrong_overload`). Bu
      pencerede hiç geri çekme yapılmadığı için bozulan veri olmadı —
      yani liste "yeşil" görünüyordu çünkü kimse maddeyi koşmamıştı.
      Koşarken **hesap menüsündeki "Admin Paneli" kırmızı sayacına da bak**,
      yalnızca kartın rengine değil: asıl kırılan şey oydu.
      **14 Ağustos 2026'da GERÇEK hesapla koşuldu ve GEÇTİ** — geri çekme
      `handled`'a dokunmadı, kart "Yeni" kaldı, sayaç düşmedi; admin okundu
      işaretleyince `handled` true'ya döndü. Yani madde artık yalnızca
      "yeşil görünmüyor", gerçekten kanıtlanmış durumda.
- [ ] **Admin.** Admin Paneli → Geri Bildirim → Şikayetler: kart "Yeni"
      rozetiyle görünmeli, "Sohbeti Görüntüle" (yalnızca BİTMİŞ oyunlarda)
      dökümü açmalı, "Kişiye Git →" Üyeler tablosunda o satırı vurgulamalı.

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

Bunlar Edge Function değil, Supabase Auth'un kendi mailleri. Şablonlar
`supabase/email-templates/*.html`'de duruyor ama **repodan otomatik
okunmuyor** — Dashboard → Authentication → Emails → Templates'e elle
yapıştırılmaları gerekiyor. Şablon dosyaları değiştiyse Dashboard'daki
kopyanın da güncellendiğini doğrula.

- [ ] Kayıt onayı, şifre sıfırlama, e-posta değişikliği — üçü de marka kartıyla
      gelmeli, gönderen "Kelimeki &lt;noreply@kelimeki.com&gt;" olmalı.
- [ ] **Kayıt sonrası kırmızı uyarı** (16 Eylül 2026): "Kayıt Ol"a basınca
      pencere giriş moduna döner ve kırmızı satır çıkar — tamamı
      **BÜYÜK HARF ve KALIN**: *"**LÜTFEN E-POSTANIZI KONTROL EDİP DOĞRULAMA
      YAPIN.**"* ("Hesap oluşturuldu." 26 Eylül 2026'da kaldırıldı — hesabın
      hazır olduğu sanılıyordu). ⚠ Türkçe harflere bak: `LÜTFEN`/`EDİP`
      noktalı **İ** taşımalı (`I` görüyorsan biri metni CSS `uppercase`
      sınıfına bağlamış demektir — `trUpper` kuralının CSS'teki eşi).
- [ ] **Onay linki pencereyi KAPATIR** (16 Eylül 2026, kullanıcı bildirdi):
      yukarıdaki kırmızı uyarı EKRANDAYKEN e-postadaki onay bağlantısına
      bas. Uygulama açılıp oturum kurulduğunda *"onay verin"* penceresi
      **kendiliğinden kapanmalı** — X'e basmak GEREKMEMELİ. Aynı kontrolü
      PWA (ana ekrana eklenmiş) kurulumunda da yap: hata tam orada
      görülmüştü, çünkü link uygulamanın AÇIK örneğine düşüyor.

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
- [ ] **YZ sekmesi.** "Son Oynananlar"a geç, "Arkadaşınla"ya gidip dön —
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

Hepsi Türkçe olmalı — ham İngilizce ("User is banned", "Invalid login
credentials") görünmemeli. Bilinmeyen bir hata olduğu gibi geçer, bu doğru:
uydurma bir Türkçe cümleyle gizlemek hata ayıklamayı imkânsız kılardı.

- [ ] **Hatalı giriş.** Yanlış şifre → "E-posta ya da şifre hatalı."
- [ ] **Dondurulmuş hesap.** → "Hesabınız donduruldu. Gerekçesi ve itiraz yolu
      e-posta adresinize gönderildi." Şifre doğru da yanlış da olsa aynı mesaj
      çıkar (GoTrue şifreyi doğrulamadan ban'a bakıyor, ölçüldü).
- [ ] **Zaten kayıtlı e-posta.** Kayıt formunda mevcut bir adresle dene.
- [ ] **Form doğrulamaları bozulmamış.** Alınmış takma isim, işaretlenmemiş
      Kullanım Koşulları → kendi Türkçe mesajları çıkmalı (bunlar aynı
      `catch`'ten geçiyor, çeviri katmanı onları ezmemeli).
- [ ] **Eski sekme, yeni dağıtım (web, 11 Aralık 2026).** kelimeki.com'u aç,
      sekmeyi AÇIK bırak; `main`'e web değişikliği merge olup Vercel deploy
      ettikten sonra aynı sekmede `/auth` ya da `/game` gibi YENİ bir rotaya
      git. Beklenen: "Bir şeyler ters gitti" ekranı GÖRÜNMEZ, sayfa bir kez
      kendiliğinden yenilenir ve açılır. (Tetiklemek zor — asıl kapı
      `npm run verify-chunk-reload`; bu yalnızca bir dağıtımın ardından
      fırsat olursa bakılacak saha kontrolü.)
- [ ] **Passkey (web, 2 Ekim 2026 — ROADMAP #43). YALNIZCA kelimeki.com'da**
      (RP ID; Vercel önizlemesinde tören başarısız olur). Girişliyken Hesap
      Ayarları → "Passkey'ler" → PASSKEY EKLE → Face ID / parmak izi → liste
      satırı + "Passkey eklendi…". Çıkış yap → Giriş → PASSKEY İLE GİRİŞ →
      doğrudan giriş. Pencereyi iptal et → hata YOK, sessiz. Ayarlar → Sil →
      satır kalkar. **Passkey'i hiç eklenmemiş cihazda** PASSKEY İLE GİRİŞ →
      OS penceresi AÇILMAZ, "Passkey'i giriş yaptıktan sonra Hesap
      Ayarları'ndan ekleyebilirsin." + "Bu cihazda passkey'im var, devam et"
      (o bağlantı töreni açar). Üç ortam: iPhone Safari (iCloud Keychain), masaüstü
      Chrome, Android Chrome. WebAuthn'suz tarayıcıda iki yüzey de HİÇ
      çizilmez.
- [ ] **Çıkış yalnızca O cihazı kapatır (web, 2 Ekim 2026).** İki cihazda
      (ör. iPad + Android Chrome) aynı hesapla girişli ol. Android'de Çıkış
      Yap → iPad'de sayfayı YENİLEMEDEN Hesap Ayarları → "Passkey'ler" listesi
      dolu gelmeli, PASSKEY EKLE "Auth session missing!" VERMEMELİ, iPad
      girişli kalmalı. (Öncesi: web çıkışı supabase-js varsayılanıyla
      `global`ti, öteki cihazların oturumu sunucuda siliniyordu.)
- [ ] **Şifre en az 8 karakter (web 2 Ekim 2026, uygulama 1.1.3).** Kayıtta
      şifrenin altında "En az 8 karakter olmalı."; 7 karakterle KAYIT OL →
      tarayıcı/form engeller. Şifre sıfırlamada 7 karakter → "Yeni şifre en
      az 8 karakter olmalı." **Girişte** de 7 karakter → "Şifre en az 8 karakter
      olmalı." (ayar baştan beri 8, kısa şifreli hesap yok).
- [ ] **Ad/soyad İSTEĞE BAĞLI (web 2 Ekim 2026, uygulama 1.1.3).** Kayıt
      formunda sıra: Takma isim · E-posta · Şifre (üçü `*`) → "İSTEĞE BAĞLI"
      çizgisi → Ad | Soyad, Cinsiyet | Doğum Tarihi → onay kutuları. Ad/soyad
      BOŞ bırakılarak hesap açılabilmeli; Hesap Ayarları'nda da boş ad/soyadla
      kaydet çalışmalı. Hoş geldin maili takma isimle selamlar.
- [ ] **E-posta linkinden gelen geri bildirim.** Bir bildirim mailindeki
      "cevap için tıklayın" ile gel, mesaj gönder: gönderim sonrası
      **üyelik teklifi çıkmamalı**, yalnızca teşekkür + "Kapat". (Uygulama
      içinden — oyun sonu, Terms/Privacy — açılan formda teklif hâlâ çıkar.)

## 9.5. Profil fotoğrafı (Hesap Ayarları)

13 Ağustos 2026'da iki şey birden değişti; ikisi de web'de elle
doğrulanmalı (mobil eşi `mobile/TESTING.md` bölüm 12'de).

- [ ] **Fotoğrafı DEĞİŞTİRME.** Zaten avatarı olan bir hesapta yeni bir
      fotoğraf yükle: hata ÇIKMAMALI. 20 Temmuz 2026'da `security_hardening`
      `avatars_public_read` SELECT politikasını düşürünce bu **web'de de**
      kırılmıştı (`upsert` var olan satırı görmeyi gerektiriyor) ve 13
      Ağustos'a kadar fark edilmemişti — yalnızca İLK yükleme çalışıyordu.
      `avatars_owner_read` ile düzeltildi.
- [ ] **10 MB giriş sınırı + küçültme.** Gerçek bir telefon fotoğrafı
      (2-10 MB) seç: yükleme başarılı olmalı. Sonra Supabase Dashboard →
      Storage → `avatars` → `<uid>/avatar.*` boyutuna bak: **saklanan dosya
      ~50-150 KB olmalı**, seçtiğin megabaytlar DEĞİL — 10 MB yalnızca
      giriş sınırı, `shrinkAvatar` yüklemeden önce 512 px kenara indirip
      JPEG'e çeviriyor. Avatar bulanık/bozuk görünmemeli. 10 MB üstünde
      "Görsel 10 MB'den küçük olmalı." çıkmalı.
- [ ] **Oyun ekranında avatarın dikey hizası (17 Ağustos 2026).** Profil
      FOTOĞRAFI olan bir hesapla bir oyuna gir: sağ üstteki avatarın dikey
      merkezi, solundaki skor kutularının merkeziyle aynı hizada olmalı.
      3.5px yukarıda duruyorsa `UserMenu`'deki avatar butonundan `flex`
      düşmüş demektir (`<img>` inline-level olduğundan butona taban çizgisi
      payı ekleniyor — ayrıntı `CLAUDE.md`, `UserMenu`). **Baş harfli
      (fotoğrafsız) bir hesap bu hatayı GÖSTERMEZ.**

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
- [ ] **"Son Oynananlar" — YALNIZCA "Yapay Zeka ile" sekmesinde, İKİ dalı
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
- [ ] **Canlı sekmesinde "Son Oynananlar" ÇEVRİMDIŞI HİÇ ÇİZİLMEZ — bu
      doğru davranış.** "Arkadaşınla"da uçak modu: üç alt sekme de (Devam
      Edenler / Oyun Davetleri / Son Oynananlar) tek bir **"İnternet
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



## 10. k-lig ödül & rütbe sistemi

Ödül/rütbe kayıtları sunucuda, `games` tablosuna satır ekleyen bir trigger'la
(`games_award_league_rewards`) açılır; kutlama banner'ının "bir kez göster"
garantisi `league_rewards.seen_at` ile cihazdan bağımsızdır. Bu zincirin
büyük kısmı otomatik test edilemiyor (gerçek oturum + gerçek oyun bitişi
gerekiyor).

- [ ] **Standart Setup — girişli YZ tarafı (27 Eylül 2026, ROADMAP #41).**
      Otomatik test misafir dalını kapsıyor; girişli dal gerçek oturum ister.
      Girişli hesapla Setup → "KİME KARŞI" → Yapay Zeka: turuncu "Yeni Oyun
      Kur" listenin ÜSTÜNDE. Dokununca form: Oyuncu sayısı ("2 Kişi"/"4
      Kişi") → altında tek satır açıklama (koltuk listesi YOK) → Zorluk →
      OYUNU BAŞLAT + Vazgeç. ⚠ iPhone Safari'de (yüzen alt çubuk) OYUNU
      BAŞLAT ilk ekranda görünmeli — "altta sabit" şerit 27 Eylül 2026'da
      tam burada çubuğun arkasına düştü ve geri alındı. Misafirde üyelik
      kutusu düğmenin ALTINDA.

- [ ] **Seviyeye göre puan — Kolay (6 Eylül 2026, ROADMAP #23 Faz 3).**
      Girişli hesapla Yapay Zeka sekmesi → listenin üstündeki "Yeni Oyun Başlat" (29 Eylül 2026'ya kadar "Yeni Oyun Kur") (27 Eylül 2026'ya kadar "+ Yeni Yapay Zeka Oyunu Aç") →
      "Oyuncu sayısı"nın ALTINDA **Zorluk** satırı: `Kolay` · `Normal` ·
      `Zor` (Zor Faz 5'le, 7 Eylül 2026'da girdi), Normal seçili (27 Eylül 2026'dan beri hiç oynamamış kullanıcıda Kolay seçili). Seçicinin altında
      seçili seviyenin açıklaması: Normal'de "Ortalama bir
      oyuncuyum diyorsanız… birincilik 2 k-lig puanı kazandırır, ikincilik puan
      kazandırmaz.", Kolay'ı seçince "Karşımda o kadar zor bir rakip istemiyorum… birincilik 1 k-lig
      puanı kazandırır, ikincilik puan kazandırmaz."; 4 Oyunculu'ya geçince
      Normal: "birincilik 2, ikincilik 1 k-lig puanı kazandırır", Zor:
      "birincilik 4, ikincilik 2 k-lig puanı kazandırıyor. Bol şans!" (7
      Eylül 2026: her bileşimde ikincilik de yazılır). **Girişsiz** açınca
      cümlenin ardında, AYRI bir not olarak "(Puan takibi üyelik gerektirir)"
      var (nokta parantezin ÖNÜNDE; Zor'da "Bol şans!" en sonda), girişli
      hesapta YOK. Aynı turda misafir Setup'ında "Nasıl oynanır?" linkinin
      üstü/altı daraltıldı ve EŞİTLENDİ: paragraf→link ve link→"Oyun Tipi"
      arası ikisi de 16px (48→32px hedef, üst marj 12→4px, alt `-mb-3`). Oyunu başlat, Setup'a
      dönüp "Devam Edenler"e bak: kartta avatarların hemen SAĞINDA küçük YEŞİL
      `Kolay` rozeti (Normal oyun kartında TURUNCU `Normal`; 6 Eylül gece
      kuralı: Kolay yeşil · Normal turuncu · Zor kırmızı, YZ oyununda her
      seviyede; Canlı kartında HİÇ rozet yok). Zorluk butonları Arkadaşınla
      sekmesinin Devam Edenler / Oyun Davetleri / Son Oynananlar pilleriyle
      AYNI boy ve puntoda (küçük), "Oyuncu sayısı"nın büyük butonu gibi
      DEĞİL. Oyun içinde tahtanın altındaki şeritte "Hamleler · Kolay"
      (Canlı oyunda burada "· Mesajlaşma" var, rozet yok). Oyunu birinci
      bitir: oyun sonu ekranında başlığın altında `Kolay` rozeti ve k-lig
      sütununda **+1** (Normal'de turuncu rozet, +2). "Son Oynadıklarım"da tarihin
      yanında rozet ve +1; "Tüm Oyunlarım"da "Yapay Zeka" rozetinin sağında
      `Kolay` ve +1; aynı kartı beğenip **Favoriler** sekmesinde de aç —
      orada da +1 (bu sekme ayrı bir RPC'den okuyor, `list_liked_games`).
      Skor Kartı/k-lig listesindeki toplam da +1 artmış olmalı (sunucu
      `league_points_for` ile aynı sayıyı verir — kart +1 gösterirken liste
      +2 artıyorsa iki kopya ayrışmış demektir). Oyun sonu "Tekrar Oyna" →
      yeni oyun da Kolay (devam eden kartında rozet). 4 kişilik Kolay oyunda
      ikinci bitir: **0** (Normal'de +1). Teslim/7 gün terk: her seviyede
      -2. Canlı oyun kartlarında rozet HİÇBİR koşulda çıkmaz.

- [ ] **k-lig'de OHP kolonu (12 Ağustos 2026).** Sıralamada "Puan"ın
      SOLUNDA bir OHP kolonu olmalı: rakamlar DÜZ GRİ ve kalın değil (Puan
      mavi/kalın kalır), biçim iki basamak ("12.78"), veri yoksa "—";
      rakamlar satırın kendi puntosundan (14px) küçük görünmeli.
      **Açıklama balonu:** başlıktaki "OHP"ye tıklayınca balon başlığın
      TAM ÜSTÜNDE, aşağı bakan bir kuyrukla açılmalı ("Ortalama Hamle
      Puanı tüm oyunlarda yapılan tüm hamlelerin ortalamasıdır."); tekrar
      tıklayınca VE ekranda başka bir yere dokununca kapanmalı. Metin
      BÜYÜK HARFE dönmemeli (başlık satırı `uppercase` taşıyor) ve
      modalın üst kenarında kırpılmamalı. Masaüstünde fareyle üzerine
      gelince açılıp çekilince kapanmalı — bu sırada tarayıcının kendi
      sarı `title` balonu ÇIKMAMALI (ikinci bir balon = regresyon).
      **En kritik kontrol:** bir oyuncunun k-lig satırındaki OHP,
      o oyuncunun kartındaki (Skor Kartı → "Genel" sekmesi) "Ortalama
      Hamle Puanı" ile BİREBİR aynı olmalı — ikisi aynı SQL ifadesinden
      geliyor, ayrışırlarsa biri bozulmuş demektir. Listede kendi satırın
      görünmeyecek kadar aşağıdaysan alttaki "senin sıran" kısayolunda da
      OHP dolu olmalı (boş/hizasız DEĞİL). Balon metninin sonunda artık
      "Puanlar eşitse OHP yüksek olan üstte sıralanır." cümlesi de olmalı
      (20 Ağustos 2026).
- [ ] **Yaş/cinsiyet satırı BAŞKASININ kartında (29 Ağustos 2026).**
      İki hesap gerekir (ya da profilinde doğum tarihi/cinsiyet girmiş
      mevcut bir üye). k-lig listesinde o kişinin satırına dokun: kartta
      ismin ALTINDA `Y:59/C:E` biçiminde satır olmalı — kendi Skor
      Kartı'ndaki satırla birebir aynı biçim (mono, gri, küçük).
      **Değişmez:** aynı kişi için kendi kartında gördüğü yaş ile
      başkasının onun kartında gördüğü yaş AYNI olmalı — biri istemcide
      (`calculateAge`), öteki sunucuda (`get_profile_age_gender`)
      hesaplanıyor. Doğum tarihi de cinsiyeti de girmemiş bir oyuncuda
      satır HİÇ çıkmamalı. **Misafirken de (çıkış yapıp) k-lig'den bir
      kart aç — satır yine görünmeli** (RPC `anon`a da açık). Ayrıca
      DevTools ağ sekmesinde `get_profile_age_gender` yanıtında ham
      `birth_date` OLMAMALI, yalnızca `age` sayısı dönmeli.
- [ ] **Sıra numarası liste ile Skor Kartı'nda AYNI (20 Ağustos 2026).**
      Bu, bildirilen hatanın kendisi: eşit puanlı oyuncular vardı ve aynı
      kişi listede 13., kendi kartında "#10" görünüyordu. Kontrol: k-lig
      listesinde **aynı puana sahip** iki oyuncu bul (bugün canlıda 2 puanlı
      dört kişi var), sıralarının OHP'ye göre ayrıştığını doğrula (yüksek
      OHP ÜSTTE), sonra alttakinin satırına dokunup kartını aç — başlıktaki
      "#sıra" listede gördüğün sayının AYNISI olmalı. Kendi hesabınla da
      yap: listede kaçıncıysan hesap menüsündeki/Skor Kartı'ndaki sayı o
      olmalı. **İkinci kontrol (sayfalama):** listeyi sonuna kadar kaydır —
      hiçbir oyuncu İKİ KEZ görünmemeli ve kimse atlanmamalı (eski sıralama
      eşitlikte kararsızdı, `.range()` ile sayfalanınca bu mümkündü).
      Listenin ALTINDAKİ nottaki "YZ'ye karşı oynanan oyunlar da sayılır." cümlesinin yanında "Puanlar eşitse OHP yüksek olan üstte." yazmalı (üst açıklamada artık YOK, 5 Ekim 2026).
      Skor Kartı'ndaki metrik etiketi de "Ortalama Hamle Puanı (OHP)"
      olmalı — dar bir telefonda kutuyu taşırmadan sarmalı.
- [ ] **Kutlama banner'ı bir kez çıkar.** Görülmemiş bir ödülün varken
      (test için bir satırın `seen_at`'i SQL'le null'a çekilebilir) siteye
      gir: mühür damgalı, konfetili banner ekranın ORTASINDA, karartılmış
      arka planla çıkmalı. "Devam"dan sonra sayfa yenilense de, BAŞKA bir
      cihazdan girilse de bir daha çıkmamalı.
- [ ] **Banner oyun ortasında çıkmaz.** Devam eden bir YZ/Canlı oyunun
      ekranındayken banner asla belirmemeli; oyun bitince (ya da Setup'a
      dönünce) bekleyen kutlama kendiliğinden gösterilmeli.
- [ ] **Birleşik özet.** Aynı anda birden fazla görülmemiş kayıt varken
      (ör. geçmişe dönük backfill) TEK banner çıkmalı: rütbe varsa başlık
      rütbe, ödül puanı yeşil satırda toplam olarak.
- [ ] **Ödül toplama doğru.** 50 k-lig puanına İLK ulaşmada +5 eklenmeli
      (toplam 55 olur); puan -2 cezalarıyla eşiğin altına inse de verilmiş
      ödül GERİ ALINMAMALI. "Genel = 2 kişilik + 4 kişilik + ödül" toplamı
      tutmalı.
- [ ] **Mühür popup'ı.** Skor Kartı başlığı ile ✕ arasında ortalanmış büyük
      mühre (dış kenarı TIRTIKLI — noter mührü gibi) dokun: damga
      animasyonuyla bilgi popup'ı açılmalı (kademe adı +
      puan + "+N eşik ödülü dahil" + sıradaki rütbe hedefi + hedefe akan
      ilerleme çubuğu; en üst kademede çubuk yok). Çubuk etiketleri: sol
      eşiğin ödülü YEŞİL "(+5)✓" (alınmış), hedef eşiğin ödülü GRİ "(+10)"
      (henüz alınmamış) — yeşil+✓ yalnızca alınmış ödülde. Popup İSTENDİĞİ
      KADAR
      tekrar açılabilmeli (kutlamanın aksine "bir kez göster" kuralı yok).
      Başkasının kartında da (PlayerScoreCard) aynı mühür/popup çalışmalı.
- [ ] **Mühür artık İSİMLERİN yanında da — yedi yüzey (18 Ağustos 2026).**
      Hepsinde ismin SAĞINDA, isimle aynı dikey merkezde ve satırın
      puntosuna göre boyutlanmış olmalı: hesap (avatar) menüsünün başlığı
      (18px) · Skor Kartı'ndaki kendi ismin (20px) · başka bir oyuncunun
      kartı (20px) · Setup'ta 1. koltuktaki hesap adı (18px) · Arkadaşlar
      penceresinin ÜÇ sekmesi de (18px — "Arkadaşlar", "Davetler",
      "Ara & Ekle") · "Yeni Oyun Başlat"taki arkadaş seçici (18px) · Oyun
      davetleri kartındaki katılımcı isimleri (16px). **Skor kartlarında
      artık İKİ mühür var** — başlıktaki 34px'lik tıklanabilir mühür VE
      ismin yanındaki 20px'lik; ikisi AYNI kademeyi göstermeli.
- [ ] **"Puan bilinmiyor" ile "0 puan" AYRI.** Hiç oyun bitirmemiş bir
      kullanıcının yanında **Çaylak (Ç)** mührü çıkmalı (o gerçekten 0
      puan — `leaderboard` view'ında satırı YOK, 0 sayılıyor). Ama liste
      ilk açılırken, puanlar gelmeden bir an için HERKESİN yanında Çaylak
      mührü BELİRMEMELİ. YZ koltuklarında ve misafirde mühür HİÇ olmamalı.
- [ ] **✕ var, "KAPAT"/"DEVAM" butonu YOK — popup'ta DA banner'da DA.**
      (12 Ağustos 2026, kullanıcı isteği; önce yalnızca popup'a
      uygulanmıştı, aynı gün kutlama/düşüş banner'ına da genişletildi.)
      Kapatma yalnızca sağ üstteki ✕ (ve Escape) ile; kartın altında tam
      genişlikte bir buton OLMAMALI. **KRİTİK — banner'da ✕ yalnızca
      kapatmıyor:** ödülleri "görüldü" işaretleyen tek yol o. Kapattıktan
      sonra sayfayı yenile: banner **BİR DAHA ÇIKMAMALI**. Çıkıyorsa ✕
      `mark_league_rewards_seen`'e bağlanmamış demektir (bilgi popup'ında
      tam tersi doğru: hiçbir şeye dokunmaz, istendiği kadar açılır).
- [ ] **Kart gölgesinde beyaz hale yok.** Hem bilgi popup'ının hem kutlama/
      düşüş banner'ının kartı karartılmış zeminde yalnızca yumuşak, koyu
      bir düşen gölge taşımalı — sol/üst kenarda beyaz bir parıltı (nömorfik
      `shadow-raised`) GÖRÜNMEMELİ. İkisi aynı kart, biri değişirse öteki de.
- [ ] **Rozet: dalgalı disk + iki kurdele kuyruğu (18 Ağustos 2026 — eski
      tırtıklı/noter mührü TAMAMEN bırakıldı, kullanıcı referans görsel
      verdi).** Her boyda AYNI siluet: dolu, dalgalı kenarlı bir disk +
      altında V kesikli iki kurdele; kurdele diskten bir tık KOYU.
      Testere dişli/ince tırtıklı eski mühür HİÇBİR yerde kalmamalı.
      Fark yalnızca iç halkada: 34/76px'lik rozetlerde harfin etrafında
      açık renkli ince bir halka VAR, 18px'lik k-lig satırlarında YOK
      (harf orada daha büyük). Banner'ın rakamlı glyph'lerinde ("+1000")
      halka HİÇBİR boyda çizilmez — rakamlar halkaya sığmıyor.
- [ ] **Harfin yazı tipi: yuvarlak hatlı (M PLUS Rounded 1c 800, 18 Ağustos
      2026 — öncesi Space Grotesk).** Harf basık ve yuvarlak köşeli
      görünmeli; kutu/tofu ya da düz bir yedek fonta düşmüş ince bir glyph
      GÖRÜNMEMELİ. En kolay kontrolü rakamlarda yapılır: banner'ın
      "+1000"/"10000" glyph'i madalyonun dışına TAŞMAMALI. (Font
      `font-display: swap` ile geliyor; ilk boyamada bir kare yedek fontla
      çizilmesi normal, kalıcı olması değil.)
- [ ] **Harf dikeyde ortalı — kuyruklu olanlar dahil.** Ç ve Ş (sedillalı)
      dairede M/O/U/D ile AYNI ölçüde ortalı durmalı; alta yakın/aşağı
      kaymış görünmemeli. Kolay kontrol: k-lig listesinde Çaylak ve
      Şampiyon satırlarını Oyuncu/Ustaca ile yan yana karşılaştır.
- [ ] **Dokuz kademe ve eşikleri.** Çaylak 0 (Ç) · Meraklı 50 (M) · Oyuncu
      100 (O) · Usta **250** (U) · Şampiyon 500 (Ş) · Destan 1000 (D) ·
      Efsane **2500** (E) · Uzaylı **5000** (Z) · Kozmik **10000** (K).
      Ödül her eşikte eşik/10 (+5/+10/+25/+50/+100/+250/+500/+1000).
      Usta 12 Ağustos 2026'da 200'den 250'ye çekildi — eski 200 eşiği
      HİÇBİR yerde görünmemeli. Uzaylı'nın harfi **Z** (Usta'nın U'suyla
      karışmasın); üç yeni renk çivit/camgöbeği/parlak altın.
- [ ] **"Nasıl oynanır?" ekranında rütbe bölümü (12 Ağustos 2026).**
      Detaylı Kurallar'ın sonunda, "Skor Kartı ve Puanlama"nın hemen
      altında **"Rütbeler ve Ödüller"** başlıklı bir bölüm olmalı: dokuz
      kademe alt alta, her satırda kademe renginde harf + ad + eşik +
      (Çaylak hariç) yeşil "(ödül +N)". Tablo `leagueRank.ts`'ten
      ÜRETİLİYOR, elle yazılmıyor — yani yukarıdaki maddede doğruladığın
      eşik/ödüllerle BİREBİR aynı olmalı; ayrışırsa biri elle yazılmış
      demektir. Aynı bölümde ödülün hayatta bir kez verildiği, rütbenin
      düşebileceği ve Kozmik'in en üst kademe olduğu yazmalı; "Skor Kartı
      ve Puanlama"nın sonunda da -2 cezasının üç kaynağı (Canlı 48 saat,
      yerel 7 gün) geçmeli. **Mobil portta da birebir aynı bölüm var**
      (`mobile/TESTING.md` bölüm 13) — iki ekran ayrışmamalı.
- [ ] **Ödül bir sonraki eşiği tetikleyebilir.** Ödül puanı toplamın
      İÇİNE sayıldığından, eşiğe çok yaklaşmış biri ödülü alınca aynı
      anda bir üst eşiği de geçebilir; iki banner değil TEK birleşik
      banner çıkmalı ve iki ödül de verilmiş olmalı.
- [ ] **Rütbe düşmeli.** -2 ceza alıp eşiğin altına inen bir hesabın mührü
      (k-lig listesi, Skor Kartı, PlayerScoreCard) bir alt kademeye İNMELİ —
      üç yer de aynı kademeyi göstermeli (hepsi güncel `total_score`'dan
      türetiliyor). Puan tekrar eşiği aşarsa damga geri gelir ama rütbe
      banner'ı İKİNCİ kez ÇIKMAMALI ve ödül İKİNCİ kez VERİLMEMELİ (her
      eşik hayatta bir kez).
- [ ] **Başlık emojileri (12 Ağustos 2026).** Rütbe yükselince 👏, 100'lük
      kilometre taşında 🎉, düşüşte 😔 — üçü de görünmeli. Kart HER
      varyantta 280px ve ✕ kartın İÇİNDE olmalı (mobil portta kutlama
      kartı içeriğe göre büzülüp ✕'i dışarı taşırıyordu; web'de kart
      zaten sabit genişlikte, orada aynı hata YOK).
- [ ] **Rütbe düşüş banner'ı.** Eşiğin altına inince konfetisiz, üzgün bir
      banner çıkmalı ("Rütben geriledi! 😔 … Kazandıkça geri yükselirsin!" —
      başlıktaki üzgün emoji görünmeli, boş kare DEĞİL) ve
      bir kez gösterilmeli; aynı eşikten İKİNCİ kez düşülürse yeniden
      çıkmalı (diğer banner'ların aksine tekrarlanabilir). Görülmemiş
      olumlu bir kutlama ile çakışırsa yalnızca olumlu olan gösterilmeli.
      Banner'da kaybedilen eşiğe geri dönüş çubuğu olmalı; hedef etiketi
      YALNIZCA SAYI ("50" — "puan" kelimesi YOK) ve altında yeşil "(+5)✓"
      (ödül + onay işareti =
      zaten alındı — kişi geri düşse bile yeşil ✓ kalır). Aynı kural bilgi
      popup'ında: düşmüş biri mühre dokununca hedef rozeti yeşil "(+N)✓"
      olmalı — hiç düşmemişte hedef GRİ "(+N)", ✓ yok.
- [ ] **k-lig sırası tutarlı.** Listedeki sıra/puan (leaderboard view) ile
      "senin sıran" satırı (my_leaderboard_rank RPC) aynı toplamı (ödül
      dahil) göstermeli.
- [ ] **OHP ↔ Puan hizası (14 Ağustos 2026).** k-lig tablosunda OHP sütunu
      Puan'a yakın durmalı (aralarında geniş bir boşluk kalmamalı) ve
      başlık satırı / liste satırları / "senin sıran" kısayolu ÜÇÜ DE aynı
      hizada olmalı — üçü ayrı kod yerinde çizildiğinden biri atlanmışsa
      sütunlar kayar. **"OHP" başlığı, altındaki rakamların TAM ÜSTÜNDE
      (ortalı) durmalı** — sağa kaymış görünmemeli. Mobil uygulamayla yan
      yana koy: iki platformda da aynı görünmeli.
      **Negatif eş:** 1 basamaklı bir ortalaması olan bir oyuncu varsa
      (`9.50` gibi) onun rakamları da 2 basamaklılarla ondalık noktasında
      hizalı kalmalı — değerler SAĞA yaslı, yalnızca başlık ortalı.

## 10.5 k-lig — Beyin Ligi sekmesi (2 Ekim 2026)

Gerçek bir oturum gerektirir (view yalnızca `authenticated`a açık).

- [ ] **Pencere Puan Ligi ile açılır.** Hesap menüsünden k-lig'i aç: başlığın
      altında iki sekme (🏆 Puan Ligi · 🧠 Beyin Ligi), seçili olan Puan
      Ligi, liste ve metin dünküyle BİREBİR aynı. Kapatıp Beyin Ligi'ne
      geçtikten sonra yeniden aç: yine Puan Ligi'nde açılmalı (son sekme
      hatırlanmaz — kullanıcı kararı).
- [ ] **Beyin Ligi listesi.** Sekmeye geç: sütunlar **Sıra · Oyuncu · Oyun ·
      OHP**, puan kolonu YOK. **Her oyuncunun isminin hemen yanında rütbe
      mührü var (20 Kasım 2026, Puan Ligi'ndeki mührün AYNISI, 18px):** aynı
      kişinin Puan Ligi'ndeki mührüyle birebir aynı kademe olmalı; uzun isim
      kısalır (…), mühür kesilmez. "Senin sıran" satırında mühür YOK (Puan
      Ligi'nde de yok). OHP büyükten küçüğe; listedeki herkesin
      "Oyun" sayısı ≥ 5. Bir satırın OHP'si o oyuncunun Skor Kartı'ndaki
      "Ortalama Hamle Puanı" ile AYNI olmalı (satıra dokun, kart açılır).
      En altta not: *"YZ'ye karşı oynanan oyunlar da sayılır. OHP eşitse daha
      çok oyun oynayan üstte."*
- [ ] **Eşiğin altındaki hesap.** 5'ten az oyunu olan bir hesapla aç: listede
      yoksun, altta "senin durumun" ayıracı ve *"… N oyun daha oyna, listeye
      gir."* kartı + ilerleme çubuğu (`3 / 5 oyun` gibi). Bir oyun bitir,
      pencereyi yeniden aç: N bir azalmalı.
- [ ] **Eşiği geçmiş ama ilk sayfada olmayan hesap:** altta "senin sıran"
      satırı; sayısı, listeyi kaydırıp kendini bulduğunda gördüğünle AYNI.
- [ ] **Sekmeler arası gidip gelme** listeyi yeniden indirmemeli (Beyin
      Ligi'nde aşağı kaydır → Puan Ligi → geri: kaydırma konumu duruyor).
- [ ] **İlk 10'da OLMAYAN hesapla telefonda:** "senin sıran" satırı açılışta
      pencerenin İÇİNDE tam görünmeli (iki sekmede de), pencereyi kaydırmak
      gerekmemeli. Liste onun üstünde kayar. (2 Ekim 2026: satır 390×844'te
      bile alttan kesiliyordu. `Modal` `fillBody` + `min-h-0` zinciri.)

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

> Mobil port ikizi (Parça 256) cihaz kontrolleri: `mobile/TESTING.md` §35.

Otomatik kapsam: `npm run verify-hamle-avi` (mantık + banka tazeliği + **görüldü ≠ çözüldü: çözülmemişler geri gelir, "Hepsini çözdün" yalnızca hepsi ÇÖZÜLÜNCE**). Aşağısı elle:

- [ ] Setup (her görünümde: misafir formu, girişli liste, misafirin devam eden oyunu, Arkadaşınla sekmesi): en üstte geniş "Hamle Avı" satırı (🎯, "3 dk · en iyi hamleyi bul", "YENİ" balonu) + "Ya da bir oyun kur" ayırıcısı; Zorluk seçicisinin yanında DEĞİL.
- [ ] "Bir daha gösterme" işaretliyken Hamle Avı'na girince oyun KENDİLİĞİNDEN başlamaz: tek cümle + Vazgeç/Başla kutusu çıkar, süre 3:00'da durur (7 Ara 2026).
- [ ] Süre bitince doğru hamle tahtada SİLİK taşlarla görünür (sonuç penceresinin arkasında ve Kapat'tan sonra), dokunuşlar hücreye geçer, raf bozulmaz.
- [ ] "YENİ" balonu HEP görünür (Hamle Avı'na girip çıkınca da kalkmaz).
- [ ] İlk giriş: pozisyon tahtanın ÜSTÜNDE tanıtım balonu, süre 3:00'da DURUR; "Başla" ile sayım başlar. "Bir daha gösterme" işaretliyse sonraki girişte balon çıkmaz.
- [ ] Doğru (en yüksek net puanlı) hamle → "Tebrikler", Seri +1; daha düşük geçerli hamle → "N puan aldın — daha iyisi var", pozisyon sıfırlanır, süre SÜRER.
- [ ] Süre bitince "Üzgünüz — en yüksek hamle puanı X (kelime) idi", seri 0, rekor korunur. Son 30 sn geri sayım kırmızı. "Kapat" → doğru hamle TAHTADA taslak taşlarla yerleşik görünür (mesaj: "Doğru hamle: KELİME — N puan"), üstte ÇIK'ın yanında SONRAKİ; tahta kilitli (Oyna/Geri Al pasif).
- [ ] Seri > 0 iken ÇIK → "Serin sıfırlanır" uyarısı.
- [ ] Deneme kelimesi GEÇERSİZSE mesaj şeridi nedeni yazar (kırmızı; ör. "Kelime mevcut harflere bağlanmalı."), GEÇERLİYSE "Oyna tuşuyla kelimeyi onayla." (yeşil).
- [ ] Üye: rekor ve görülenler başka cihazda/tarayıcıda da gelir (`hamle_avi_stats`); çevrimdışı oynayıp bağlanınca eşitlenir; aynı bulmaca ikinci kez ÇIKMAZ. Misafir: yalnızca cihazda. (Bayrak `HAMLE_AVI_SERVER_ENABLED = true`; Gizlilik metni 1.1.6'da.)
- [ ] Tahtadaki oynanmış kelimeye dokununca anlam penceresi açılır; oyun sırasında taslak taş varken AÇILMAZ. Süre bitip "Kapat"tan sonra doğru hamlenin kelimesine (ve eski kelimelere) dokununca anlam açılır, modal kendiliğinden kapanmaz.
- [ ] Ölçüm: her bulmaca için TEK anonim olay (bulundu/süre bitti/çıktı) `hamle_avi_events`e düşer (devtools → Network; yalnızca kelimeki.com `source='prod'` sayılır, preview 'preview'); admin kartı için bkz. `docs/testing-admin.md` §9.17.
- [ ] Uçak modu: banka bir kez indiyse oynanır; ilk açılışta çevrimdışıysa "Bulmacalar yüklenemedi" mesajı çıkar (banka parçasının SW önbelleğine girdiği ayrıca doğrulanmalı).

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

> Mobil port ikizi: `mobile/TESTING.md` §39. Sunucu migration'ı CANLI (`20261127094405`).

- [ ] Girişli hesapla Hamle Avı: 2 bulmacayı çöz, 1'ini kaçır → `select cardinality(solved_ids), cardinality(seen_ids) from hamle_avi_stats where user_id = …` = `2` / `3`.
- [ ] Aynı bulmaca ikinci kez "bulundu" sayılmaz (sayfayı yenile, devtools → Network `hamle_avi_report` gövdesinde `p_solved_ids` tekrarsız).
- [ ] Misafir çöz → giriş yap: cihazdaki çözülenler sunucuya birleşir.
- [ ] `/gizlilik/` sayfası ve uygulama içi Gizlilik penceresi §2: "çözdüğünüz bulmaca sayısı" cümlesi, tarih 27 Kasım 2026.
- [ ] Eski önbellekli sayfa (1.1.7-öncesi JS) Hamle Avı'nı hâlâ açabilir, rekor kaydı çalışır (eski 2 argümanlı RPC imzası).

## Harf Ağı (15 Aralık 2026, ROADMAP #57 — web)

Otomatik kapsam: `npm run verify-harf-agi` (kurallar, çözücü, üretici) + `smoke.spec.ts` "Harf Ağı"
(açılış → boy → sürükleyerek kelime → tekrar → BİTİR → sonuç → anlam → rekor). Aşağıdakiler cihazda elle:

- [ ] **Dokunmatik sürükleme (iPhone + Android):** çapraz kayarken yandaki taş yakalanmıyor; bir önceki taşa
      geri dönünce son harf çıkıyor; sürüklerken sayfa kaymıyor, tahtada çift dokunuş yakınlaştırmıyor.
- [ ] Hızlı sürüklemede harf atlanmıyor (parmak bir taşın merkez dairesine hiç girmeden geçerse o taş SAYILMAZ —
      bu bilinçli; çok sık oluyorsa isabet dairesi (`cellAt`, %72) genişletilecek).
- [ ] 320 px genişlikte 5×5 tahta + kelime kutusu sığıyor; yatay telefonda / iPad'de tahta ekrandan taşmıyor.
- [ ] Kelime kutusu oyunda sabit (~3 satır), dolunca içinde kayıyor ve yeni kelimede sona iniyor; sonuçta kalan
      boşluğu dolduruyor; kelimelerin yanında soluk puan `(2)`.
- [ ] Süre son 30 sn'de kırmızı; 0:00'da "Süre doldu!", tahta soluk, kelimeler linkli; bir kelimeye dokun →
      anlam penceresi (çevrimdışıyken yerel sözlük).
- [ ] ÇIK: kelime bulduysan onay sorar ("bu tur sayılmaz"), rekor değişmez. BİTİR: onay → puan sayılır, rekorsa
      "YENİ REKOR". 4×4 ve 5×5 rekoru AYRI; açılış penceresinde ikisi de görünüyor, son boy hatırlanıyor.
- [ ] "Bir daha gösterme" → sonraki açılışta kural maddeleri yok, boy seçici ve Başla/Vazgeç VAR.
- [ ] Tur sürerken site güncellemesi sayfayı yeniden yüklemiyor (`setActivelyPlaying`).
