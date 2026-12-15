# Elle test — k-lig ödül & rütbe sistemi + Beyin Ligi (web)

> Kök `TESTING.md`'nin 10. ve 10.5. bölümleri. 15 Aralık 2026'da o dosya 135 KB ile
> uyarı bandında olduğu için buraya taşındı (kök `CLAUDE.md` → "Doküman
> Boyutu Bütçesi"). **Hiçbir madde değişmedi**, bölüm numaraları korundu.
>
> **Neden bu bölüm:** dosyanın en büyük bölümlerinden biriydi ve tek bir özelliğin (ödül/rütbe, Beyin Ligi) kendi turu; mobil ikizi aynı gerekçeyle `mobile/docs/testing-klig.md`'ye taşınmıştı (27 Eylül 2026). Ön koşullar ana dosyanın başında.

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
