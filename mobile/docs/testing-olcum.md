# Cihaz testi — ölçüm ve telemetri (sunucuya düşen satırlar)

> `mobile/TESTING.md`'nin 14., 18., 32. ve 33. bölümleri. 27 Eylül 2026'da o
> dosya 131 KB ile uyarı bandında olduğu için buraya taşındı (kök
> `CLAUDE.md` → "Doküman Boyutu Bütçesi"). **Hiçbir madde değişmedi**,
> bölüm numaraları korundu — atıflar kırılmasın diye.
>
> **Neden bu dördü:** hiçbiri ekranda görülen bir davranışı değil,
> SUNUCUYA yazılan telemetri/ölçüm satırını doğruluyor (`client_errors`,
> `game_starts`, `guest_visits`, `funnel_events`, `device_visits`) —
> kontrolü admin panelinden ya da Supabase'den okunuyor. Kesme noktası boyut
> değil, NEYİN doğrulandığı.

## 14. Hata telemetrisi (Parça 123)

Uygulamada doğan hatalar anonim olarak `client_errors` tablosuna yazılıyor
(hesap kimliği YOK). Portta okuma yüzeyi HİÇ YOK — kontrol web'deki Admin
Paneli → **Hatalar** sekmesinden yapılır (kök `TESTING.md` bölüm 9.12).

Bu bölümün tamamı **telemetrinin ÜRÜNÜ BOZMADIĞINI** doğrulamak içindir;
kayıtların panelde görünmesi ikincil.

- [ ] **Uçak modunda uygulama normal çalışıyor.** Çevrimdışıyken yerel/YZ
      oyunu oyna, Setup'a çık, gir — hiçbir yavaşlama/donma/ek uyarı
      olmamalı. Telemetri ağ hatasında sessizce vazgeçmek zorunda.
- [ ] **Çevrimdışı hamleler panelde İZ BIRAKMIYOR.** Uçak modunda bir Canlı
      oyunda hamle dene (ekranda "sunucuya ulaşılamıyor" uyarısı çıkar) →
      web panelinde bu yüzden YENİ bir hata satırı ÇIKMAMALI. Bu BEKLENEN
      bir durum; çıkıyorsa filtre bozulmuştur ve panel kısa sürede
      okunamaz hâle gelir.
- [ ] **Sunucunun kendi reddi de iz bırakmıyor.** Sırası sende değilken bir
      hamle göndermeye çalış ("Sıra sende değil.") → yeni satır olmamalı.
- [ ] **Panelde görünen kayıtların platformu doğru.** Gerçek bir hata
      düştüyse `ios`/`android` (Flutter web'de `app-web`) olmalı, `web`
      DEĞİL — `web` React uygulamasına ait.
- [ ] **Derleme kimliği dolu.** CI'dan kurulan bir derlemede kayıttaki
      `build`, Setup teşhis satırındaki sha ile AYNI olmalı. Boşsa
      "hangi sürümde?" sorusu cevapsız kalır — telemetrinin yarısı gider.
- [ ] **Yol her kayıtta `app`.** Portta ekran adı/token taşınmıyor.
- [ ] **Kırmızı ekran hâlâ çalışıyor** (debug derlemede): `FlutterError`
      yakalayıcısı raporu gönderirken ÖNCEKİ davranışı da çağırmalı, yani
      konsol logu/kırmızı ekran kaybolmamalı.

---

## 18. Telemetri — sürüm ve ekran adı (23 Ağustos 2026, Parça 130)

Cihazda koşulur; karşılığı admin panelinin "Hatalar" sekmesi ve
Büyüme > Kullanıcı > "Sürüm Dağılımı" tablosu.

- [ ] **Sürüm satırı doğru:** Setup'ın altındaki `Sürüm 1.0.0` metni
      `pubspec.yaml`taki sürümle aynı olmalı. (Ayrışırsa CI zaten düşer —
      `app_version_parity_test.dart` — ama cihazda bir kez gözle bak.)
- [ ] **Bir YZ oyunu aç** → panelde Sürüm Dağılımı tablosunda `iOS` (ya da
      `Android`) satırı belirmeli; satıra dokununca sürüm kırılımı açılmalı
      ve uygulamanın sürümü orada olmalı. Sürüm `—` çıkıyorsa `logGameStart`
      platform/sürüm göndermiyor demektir. (Tablo 16 Eylül 2026'da açılır
      hâle geldi — üst satır artık PLATFORM.)
- [ ] **Aynı oyunu BİTİR** (16 Eylül 2026) → Büyüme > Oyun'daki "Oyun Sayısı"
      grafiğinde `iOS`/`Android` serisi o günün kovasında **1 artmalı**.
      Artmıyor ve artış "Diğer"e gidiyorsa `logGameFinish` `platform`
      alanını göndermiyor demektir (`data/games_api.dart`) — grafiğin
      platform kırılımını besleyen TEK alan bu. ⚠ Mağazadaki ESKİ pakette
      bu alan yok, yani oradan biten oyunların "Diğer"e düşmesi BEKLENEN;
      testi bu değişikliği içeren bir derlemeyle koş.
- [ ] **Ekran adı:** oyun ekranındayken bir hata oluştur (ör. uçak modunda
      Canlı bir oyuna gir) → hata kaydının "Yol" alanı `game` /
      `online-game` / `intro` olmalı, `app` DEĞİL. `app` görünüyorsa ya
      gözlemci takılı değil ya push'ta `RouteSettings(name: …)` unutulmuş.
- [ ] **Zorunlu güncelleme kapısı hâlâ çalışıyor:** `app_config`taki eşiği
      geçici olarak uygulamanın sürümünün ÜSTÜNE çek → güncelleme ekranı
      çıkmalı; geri al → normal açılmalı. (Sürüm sabiti bu kapının girdisi;
      parite testi tam bunu koruyor.)

## 32. Kaynak Hunisi — app'in damgası (Parça 214, 22 Eylül 2026)

⚠ **Bu bölüm SUNUCUYA yazılanı doğrular** — `flutter test` sahte uçlarla
koşuyor, yani "satır gerçekten düştü mü" sorusunu YALNIZCA burası
cevaplıyor. Kontroller admin panelinden (web) ya da Supabase'den okunur.

- [ ] **Girişsiz açılışta `guest_visits`e satır düşer.** Uygulamayı
      ÇIKIŞ YAPMIŞ hâlde aç → `guest_visits` tablosunda en yeni satır
      `utm_source = 'app'`, `anon_id` dolu, `device_type` = `ios`/`android`
      olmalı. ⚠ `is_standalone` NULL olmalı (native uygulama "ana ekrana
      ekleme" sorusunun dışında).
- [ ] **Aynı gün ikinci açılış YENİ satır yazmaz.** Uygulamayı kapat/aç →
      satır sayısı artmamalı (günde bir kez kuralı).
- [ ] **GİRİŞLİYKEN hiç yazmaz.** Giriş yap, uygulamayı kapat/aç →
      `guest_visits`e yeni satır DÜŞMEMELİ. (Sunucu da RLS ile reddeder;
      burada istemcinin hiç denemediğini doğruluyoruz.)
- [ ] **Yeni kayıt `Uygulama` satırına düşer.** Uygulamadan yeni bir hesap
      aç → `profiles.signup_utm_source = 'app'` olmalı, admin panelinde
      Büyüme > Kullanıcı > **Kanal → Üye Kalitesi**'nde **Mobil Uygulama**
      satırının "Üye"si artmalı.
      ⚠ `bilinmiyor` satırı ARTMAMALI — artıyorsa damga metadata'ya
      girmemiş demektir (anahtar adı `utmSource`, camelCase).
- [ ] **YZ oyunu başlat/bitir → `game_starts`/`game_finishes`.** Misafirken
      bir YZ oyunu başlat ve bitir → iki satırda da `utm_source = 'app'`,
      `game_starts.anon_id` dolu. ⚠ **Girişliyken bitirilen oyunda
      `game_finishes.anon_id` NULL olmalı** (gizlilik: anonim kod ile hesap
      kimliği aynı satırda ASLA bulunmaz).
- ⚠ **Eski "dört adım aynı satırda" maddesi DÜŞTÜ (25 Eylül 2026):** bu
      bölüm yazıldığında panelde Gelen/Üye/Başlayan/Biten sütunlu bir
      Kaynak Hunisi vardı; #625 onu yalnızca üye kohortuna (Üye Kalitesi)
      indirdi, misafir adımları Huni v2'nin işi. Damganın kendisi
      yukarıdaki satır kontrolleriyle doğrulanır.
- [ ] **"Ana Ekrana Ekleme" dökümü app'ten ETKİLENMEZ.** App açılışlarından
      sonra o tablodaki toplam ziyaretçi sayısı artmamalı (migration
      `20260922070950` app satırlarını eliyor). Artıyorsa filtre düşmüş.

## 33. Huni v2 + Cihaz kartları — app'in satırları (Parça 216, 27 Eylül 2026)

⚠ Bölüm 32 gibi SUNUCUYA yazılanı doğrular (testler sahte uçla koşuyor).
Kontroller admin panelinden (Büyüme > Kullanıcı) ya da Supabase'den okunur.

- [ ] **Yeni kurulum → `land` kanalı `app`.** Uygulamayı SİL, yeniden kur,
      aç → `funnel_events`te o cihazın `land` satırı: `platform` =
      `ios`/`android`, `channel = 'app'`, `app_version` dolu. Aynı anda
      `visit` satırı. ⚠ `channel = 'mevcut'` çıkıyorsa "önceden iz"
      okuması anonim kod üretildikten SONRA yapılmış demektir
      (`bootstrap.dart`taki sıra).
- [ ] **Android, reklam etiketli kurulum → `land` kanalı etiket (Parça
      218).** Uygulamayı SİL. Telefonun tarayıcısında
      `kelimeki.com/?ref=test-referrer` aç → Google Play rozetine dokun →
      Play'den kur → aç → `land` satırında `channel = 'test-referrer'`.
      ⚠ Play referrer'ı yalnızca MAĞAZADAN kurulumda verir: sideload
      edilmiş `.apk` ya da iç test dışı yollar `app` yazar (beklenen).
      Mağazadaki paket yeni sürüme geçmeden bu madde koşulamaz — sürüm
      yayına girince ilk iş. Rozetsiz, doğrudan Play'den kurulum → `app`.
- [x] **Android, reklam etiketli kurulum → oyun/kayıt satırları da etiketli
      (#46-1, 1.1.4).** ✅ 30 Eki 2026, kullanıcı: *"play referrer da ok"*. Yukarıdaki `?ref=test-referrer` kurulumunu yap, açılışta
      tanıtımı ATLAMADAN bir oyun başlat → `game_starts.utm_source =
      'test-referrer'` (aynısı `game_finishes`, `guest_visits`, kayıtta
      `profiles.signup_utm_source`). Tanıtımı HEMEN atlayıp oyun başlatırsan
      `app` kalabilir (bilinen yarış, kullanıcı kararı); bu satırların oranı
      ölçülecek. ⚠ Mağazadan kurulum şart, sideload'da `app` yazar.
- [ ] **Eski cihaz güncellenince damga geriye dönük dolar (#46-1).** Reklam
      etiketiyle kurulmuş eski bir cihazı 1.1.4'e GÜNCELLE → `land` satırı
      `mevcut` kalır AMA sonraki `game_starts.utm_source` etiketli gelir.
- [ ] **Güncelleyen eski kullanıcı → `mevcut`.** Önceki sürümü kurulu bir
      cihazı GÜNCELLE, aç → `land` satırı `channel = 'mevcut'`. Panelde
      "Eski cihaz (kohort dışı)" sayısı artar, kohort satırları ARTMAZ.
- [ ] **Aynı gün tekrar açılış yeni satır yazmaz; ertesi gün `visit`.**
      Uygulamayı arka plana al/öne getir → aynı İstanbul gününde yeni satır
      YOK. Ertesi gün öne getir (kapatmadan) → yeni `visit`.
- [ ] **Olaylar:** YZ oyunu başlat → `game_start`; bitir → `game_finish`
      (girişli de, misafir de); uygulamadan hesap aç → `signup`. Üçünde de
      `channel` NULL. ⚠ 7 günlük terk kaydı `game_finish` YAZMAZ.
- [ ] **Hiçbir satırda hesap kimliği yok** — tabloda `user_id` sütunu da yok,
      saat de yok (`day`). Burada yalnızca "satır düşüyor mu" doğrulanır.
- [ ] **Cihaz pingi (`device_visits`) GİRİŞLİYKEN DE düşer.** Girişli aç →
      yeni satır: `device_type` = `ios`/`android`, `os_version` dolu (`18.1`
      / `14` biçimi), `device_model` iOS'ta `iPhone`/`iPad` (makine kodu
      DEĞİL), Android'de model kodu (`SM-…`). Aynı gün ikinci açılış yazmaz.
- [ ] **Panel:** "Cihaz" ağacında (Platform → Marka → Model → Sürüm; 7 Ekim 2026'da "Cihaz Markası" ile birleşti) uygulama satırları
      görünür (iOS → Apple, Android → marka). Görününce kartlardaki "Web"
      etiketini kaldır (ROADMAP #40), Huni v2'de iOS/Android satırları
      görününce onunkini de.

## 34. Yarım oyun hatırlatması — `reminder_events` satırları (11 Ekim 2026, 19 Ekim treni)

Kimliksiz sayaç (`anon_id`/`user_id` YOK). Okuma: Supabase SQL (admin kartı yok).
`select event, card, platform, count(*) from reminder_events group by 1,2,3 order by 1,2;`

- [ ] **Telefonu bırakarak ayrıl, izin HİÇ verilmemiş cihazda:** YZ oyununda ≥2
      tur oyna, ana ekrana dön → `skip_no_permission` düşer (kart ÇIKMAZ, bu bir
      kusur değil tespit: yeni gelenin asıl yolu).
- [ ] **Logoyla çıkış, izin yok:** `card_shown` (`izin`) → HATIRLAT → `card_accept`
      (`izin`) → sistem diyaloğu → `os_granted` YA DA `os_denied`; ŞİMDİ DEĞİL →
      `card_decline`. Ardından hatırlatma kurulduysa `set`.
- [ ] **İzin kapalıyken ayar kartı:** `card_shown` (`ayar`) → AYARLARI AÇ →
      `card_accept` (`ayar`); ŞİMDİ DEĞİL → `card_decline` (`ayar`).
- [ ] **İzin AÇIKKEN yarım oyundan çık:** kart çıkmaz, yalnız `set`.
- [ ] **Satırda kimlik yok:** `platform` (`ios`/`android`) + `app_version` dolu,
      tabloda kimlik kolonu YOK (`anon_id` 11 Ekim'de kaldırıldı).
- [ ] ⚠ Aynı ayrılış birden çok satır yazabilir (her arka plana gidiş) — hata
      değil, sayım kişi değil olay sayar.

## 35. İstatistik okumalarında 522 yeniden denemesi (3 Kasım 2026, Parça 252, 9 Kasım treni)

Cihazda üretilemez; sunucu tarafında izlenir.

- [ ] 1.1.6 yayınından ~1 hafta sonra `client_errors`: `stats_repo.my_rank` / `stats_repo.age_gender` / `stats_repo.my_beyin_rank` satırlarında 522 sayısı 1.1.6 sürümünde belirgin azalmış mı (`app_version` ile ayır; 1.1.4/1.1.5 cihazları azalma göstermez).


## 36. Huni v2 `move_5` — 5. hamle satırı (11 Aralık 2026, ROADMAP #52, 1.1.9 treni)

Sunucu 11 Ara'dan beri hazır (`20261211091100_funnel_move_5.sql`); bu paketten önce hiçbir istemci yazmıyor. Kontrol: `select platform, app_version, day from funnel_events where event = 'move_5' order by day desc limit 20;` (yalnızca toplamlar, `anon_id` okuma).

- [ ] **Yeni kurulum (Android ve iOS ayrı):** YZ oyunu başlat, 4 hamle yap → satır YOK; 5. hamleyi yap → `move_5` satırı, doğru `platform`, `app_version` 1.1.9, `channel` boş.
- [ ] **Cihaz başına bir kez:** yeni oyunda tekrar 5 hamle → ikinci satır YOK.
- [ ] **Devam ettirilen oyun:** başka bir cihazda/kurulumda 3 hamle yapıp uygulamayı kapat, aç, Devam Eden'den gir → giriş anında satır YOK; 5. hamleyi yapınca satır var.
- [ ] **Üye:** girişliyken de yazılır (metin (10) "girişli olsanız da").
- [ ] **Gizlilik metni:** Ayarlar → Gizlilik'te "on durumda" + (10) maddesi + "Son güncelleme" web ile aynı tarih.
- [ ] **Admin:** Huni v2 → 5. Hamle sütunu ilgili platform satırında +1, yüzdesi Başlatan'a göre.

## 37. Huni v2 `kelime_avi` — Kelime Avı ilk başlatma satırı (12 Aralık 2026, ROADMAP #54, 1.1.9 treni)

Sunucu 12 Ara'dan beri hazır (`20261212104835_funnel_kelime_avi.sql`). Kontrol: `select platform, app_version, day from funnel_events where event = 'kelime_avi' order by day desc limit 20;` (yalnızca toplamlar, `anon_id` okuma).

- [ ] **Yeni kurulum (Android ve iOS ayrı):** Kelime Avı'nı aç, intro'da Başla → `kelime_avi` satırı, doğru `platform`, `app_version` 1.1.9, `channel` boş.
- [ ] **Cihaz başına bir kez:** çık, tekrar gir, yeni tur başlat → ikinci satır YOK.
- [ ] **Açmak yetmez:** intro'da Başla'ya BASMADAN çık → satır YOK.
- [ ] **Üye:** girişliyken de yazılır (metin (11) "girişli olsanız da").
- [ ] **Gizlilik metni:** Ayarlar → Gizlilik'te "on bir durumda" + (11) maddesi + "Son güncelleme: 12 Aralık 2026", web ile aynı.
- [ ] **Admin:** Huni v2 → Kelime Avı sütunu ilgili platform satırında +1, yüzdesi Land'e göre.

## 38. `kelime_avi_events` — Kelime Avı tur sonuçları (15 Aralık 2026, ROADMAP #56, 1.2.0 treni)

Sunucu 15 Ara'dan beri hazır. Kontrol (yalnızca sayımlar; tabloda kimlik yok): `select platform, app_version, result, guesses, seconds, streak_before, is_guest from kelime_avi_events order by created_at desc limit 20;`

- [ ] **Bulundu:** bir kelimeyi bul → `found`, `guesses` = bulduğun hamle, `streak_before` = bulmadan ÖNCEKİ seri, doğru `platform` + `app_version` 1.2.0.
- [ ] **Bulunamadı:** 6 yanlış → `missed` (guesses 6); süreyi bitir → `missed`, `seconds` 300.
- [ ] **Pas:** pas geç → `pass` (seri bozulmaz); kelime değişir, sonraki sonuç AYRI satır.
- [ ] **Çıkış:** seri yokken ÇIK → `left` (onaysız); seri varken ÇIK + onay → `left`; DEVAM → satır YOK.
- [ ] **Tek satır:** bir tur = en fazla BİR satır (bulunca ÇIK ikinci satır doğurmaz); tanıtımdan Vazgeç satır YOK.
- [ ] **Üye/misafir:** girişliyken `is_guest = false`, misafirken `true`; tabloda `user_id`/kelime kolonu YOK.
- [ ] **Release/debug:** debug derleme `source = 'preview'` yazar ve admin kartı SAYMAZ; yalnızca release `prod`.
- [ ] **Gizlilik metni:** Ayarlar → Gizlilik'te "on iki durumda" + (12) + "Son güncelleme: 15 Aralık 2026", web ile aynı.
- [ ] **Admin:** Büyüme → Oyun → Kelime Avı kartı bu satırları sayar.

## 38. Harf Ağı sonuç ölçümü — `harf_agi_events` (15 Aralık 2026, ROADMAP #57, 1.2.0 treni)

Sunucu 15 Ara'dan beri hazır (`20261215165236_harf_agi_events.sql`). Kontrol: `select platform, app_version, size, result, words, score, longest, total_words, seconds, new_record, source from harf_agi_events order by created_at desc limit 20;`

- [ ] **Süre bitir (Android ve iOS ayrı):** tur sonu → `time`, `seconds` 300, doğru `platform`, `app_version` 1.2.0, `source = 'prod'` (mağaza paketinde; yerel/debug derlemede `preview`).
- [ ] **BİTİR (onaylı):** `finish`; rekor kırdıysa `new_record = true`; `words`/`score` ekrandakiyle aynı, `total_words` tahtadaki çözüm sayısı.
- [ ] **ÇIK:** kelime varken onay sonrası `left`, kelime yokken onaysız `left`; `new_record` false. DEVAM satır yazmaz.
- [ ] **Açılış penceresinden VAZGEÇ → satır YOK.** Bir tur = en fazla BİR satır (sonuç ekranından çıkış ikinci satır doğurmaz).
- [ ] **Üye:** girişliyken de yazılır (`is_guest = false`); tabloda hesap kimliği/kelime kolonu YOK.
- [ ] **Gizlilik metni:** Ayarlar → Gizlilik'te "on üç durumda" + (13) maddesi, web ile aynı.
- [ ] **Admin:** Büyüme → Oyun → Harf Ağı kartı ilgili turlarla artar (`docs/testing-admin.md` §9.19).
