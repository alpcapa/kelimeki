# Elle test — oyun içi mesajlaşma (web)

> Kök `TESTING.md`'nin 3. bölümü. 15 Aralık 2026'da o dosya 135 KB ile
> uyarı bandında olduğu için buraya taşındı (kök `CLAUDE.md` → "Doküman
> Boyutu Bütçesi"). **Hiçbir madde değişmedi**, bölüm numaraları korundu.
>
> **Neden bu bölüm:** tek bir özelliğin (sohbet, sessize alma, raporlama) kendi içinde bütün bir turu; iki gerçek oturum ister. Gerekçeler: `docs/decisions/chat-moderation.md`. Ön koşullar ana dosyanın başında.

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
