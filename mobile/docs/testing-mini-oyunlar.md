# Mobil — mini oyunlar (Hamle Avı · Kelime Avı) cihaz testleri

> `mobile/TESTING.md`'nin devamı: mini oyunların elle koşulan kontrol listesi. Sınıfı `active` (baştan sona koşulur).

> **`mobile/TESTING.md`'den taşındı (18 Aralık 2026, boyut bütçesi).** Bölümler OLDUĞU GİBİ; ana dosyada numaralı başlık + işaretçi kaldı, numaralara yapılan atıflar ("mobile/TESTING.md §N") çözülmeye devam eder.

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

## 39. Hamle Avı çözülen bulmaca sayacı (27 Kasım 2026, ROADMAP #51 ön adımı — `[Sonraki sürüm]` taslak PR, Parça 263)

> Web ikizi: kök `TESTING.md` §12. Sunucu migration'ı CANLI (`20261127094405`).

- [ ] Giriş yapmış hesapla Hamle Avı'nda 2 bulmacayı çöz, 1'i süre doldurarak kaçır. Supabase'de `select cardinality(solved_ids), cardinality(seen_ids) from hamle_avi_stats where user_id = …` → `2` ve `3` (çözülen yalnızca BULUNANLAR).
- [ ] Aynı hesapla uçak modunda bir bulmaca çöz, bağlantıyı aç ve ekrandan çık-gir: çözülen sayısı 3'e çıkar, ÇİFT sayılmaz (kuyruk tekrarı şişirmemeli).
- [ ] Misafirken çözülenler cihazda kalır; sonra girişte (aynı cihaz) sunucuya birleşir.
- [ ] Gizlilik Politikası §2: "…doğru hamlesini bulduklarınızın numaraları (çözdüğünüz bulmaca sayısı)" cümlesi ve "Son güncelleme: 27 Kasım 2026" var.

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

## 42. Harf Ağı + Kelime Avı rekoru hesaba bağlı (19 Aralık 2026, ROADMAP #58 — `[Sonraki sürüm]` taslak PR, Parça 278)

Adımların TAMAMI (iki oturum, web ↔ uygulama, iki hesap tek cihaz, çevrimdışı, hesap silme, Gizlilik metni): kök `docs/testing-mini-oyunlar.md` → "Harf Ağı + Kelime Avı rekoru hesaba bağlı". Uygulamaya özgü ek:

- [ ] Girişliyken Harf Ağı/Kelime Avı aç → açılış penceresindeki "Rekor" web'deki ile aynı (sunucu yavaşsa ≤ 2,5 sn sonra cihaz değeri).
- [ ] Hesap değiştir (çıkış → başka hesap) → yeni hesapta rekor SIFIR; eski hesaba dönünce geri gelir.
- [ ] Misafirken yapılan rekor girişten sonra hesapta görünür.
- [ ] Uygulama içi Gizlilik: yeni "Harf Ağı ve Kelime Avı'nda ulaştığınız rekorlar" maddesi + tarih 19 Aralık 2026.

## Harf Ağı süresi boya göre (24 Aralık 2026, Parça 279 — `[Sonraki sürüm]`)

- [ ] 4×4 turu 4:00, 5×5 turu 5:00 başlıyor; açılış penceresinde boy değişince "… dakikada" cümlesi de değişiyor. Ana ekran düğmesi "4-5 dakikada …", sığıyor. Yardım → Harf Ağı: 8+ harf **10** puan.

## Harf Ağı kelime kutusu gruplu (2 Ocak 2027, Parça 285 — `[Sonraki sürüm]` #1179)

- [ ] Oyunda kelimeler mavi, harf sayısına göre gruplu (uzun üstte); satır ancak o uzunlukta ilk kelime bulununca çıkıyor, kalan sayısı hiçbir yerde yok, sığmayan alt satıra iniyor.
- [ ] Kutu dolunca yeni kelimeye kayıyor; tahtada sürükleme eskisi gibi, kutu parmakla kaydırılabiliyor.
- [ ] Sonuçta "BULUNANLAR (n) · GRİ: KAÇIRDIKLARIN (m)"; liste baştan başlıyor, mavi ve gri kelimeye dokununca anlam açılıyor.
- [ ] Rekorda açık sarı "YENİ REKOR! 🎉". Sistem yazı boyutu büyükken satır başlıkları ("8+ harf") bölünmüyor.
