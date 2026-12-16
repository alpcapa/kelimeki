# Cihaz testi — biten oyunlar: kayıtlar, istatistik, geçmiş, paylaşma, son oynadıklarım

> `mobile/TESTING.md`'nin 4-7. bölümleri. 15 Aralık 2026'da o dosya 125 KB ile
> uyarı bandında olduğu için buraya taşındı (kök `CLAUDE.md` → "Doküman
> Boyutu Bütçesi"). **Hiçbir madde değişmedi**, bölüm numaraları korundu.
>
> **Neden bu dört bölüm:** hepsi BİTMİŞ bir oyunun verisini okuyor (`games`,
> `player_stats`, oyun geçmişi, paylaşım görseli, son oynadıklarım) — aynı
> turda, aynı hazırlıkla (web'de oynanmış birkaç biten oyun + iki hesap)
> koşuluyor. Ön koşullar ana dosyanın başında.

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
