# Cihaz testi — tarihli sürüm turları (§36 ve sonrası)

> `mobile/TESTING.md`'nin 36 ve sonrasındaki tarihli bölümleri. 28 Aralık 2026'da o dosya 76 KB ile
> uyarı bandında olduğu için buraya taşındı (kök `CLAUDE.md` → "Doküman
> Boyutu Bütçesi"). **Hiçbir madde değişmedi**, bölüm numarası korundu.
>
> Belirli bir sürümün/PR'ın değişikliğini sınayan turlar; çekirdek listeden ayrı okunur.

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

## 40. Başkasının skor kartında oyun geçmişi o kişinin gözünden (27 Kasım 2026, ROADMAP #49 (a) — `[Sonraki sürüm]` taslak PR, Parça 266)

> Web ikizi: kök `TESTING.md` §11.

- [ ] Hesap A ile bir oyun bitir. Hesap B ile A'nın skor kartını aç → "TÜM OYUNLAR": A'nın oyununda A'nın satırı kalın + altın puan, A'nın GÜNCEL adıyla ("Sen" yazmaz).
- [ ] O oyunda "Hamleler": A'nın kutuları (vergi dahil) çıkar, yalnızca TOPLAM değil.
- [ ] Favoriler: A'nın beğendiği ama OYNAMADIĞI oyunda vurgu YOK, Hamleler yalnızca toplam (bilinçli); A'nın kendi oyunu olan favoride vurgu var.
- [ ] Kendi kartımda değişen bir şey yok ("Sen", 4 kutu); sohbet/"Tekrar Oyna" başkasının kartında hâlâ gizli.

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
