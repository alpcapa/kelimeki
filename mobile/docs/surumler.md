# Sürüm Kütüğü — mağazalara giden her paket (Play + TestFlight)

**Bu dosya KANONİK kaydıdır:** hangi sürüm, hangi `versionCode`, hangi
commit'ten, ne zaman yüklendi ve şu an ne durumda. "Yayında olan paket
hangisi?" sorusunun tek cevap yeri burasıdır.

📊 **Tablo hâli — `mobile/docs/surumler/` (CSV, ANDROID + iOS AYRI):**
`surumler-android.csv` · `gonderimler-android.csv` · `surumler-ios.csv` ·
`gonderimler-ios.csv` · `degisiklikler.csv` (her commit hangi Android
paketine ve hangi iOS build'ine girdi). Anlatı burada kalır, satırlar
orada; **bir paket yüklendiğinde İKİSİ birden güncellenir** (kullanıcı
isteği, 11 Eylül 2026). ⚠ Çelişkide BU dosya doğrudur.
⚠ iOS'un kendi kütüğü bu dosyada YOK, yalnız CSV'de — TestFlight'a
`main`'e her push'ta yükleniyor, yani build'ler burada anlatılacak kadar
"sürüm" değil (ayrıntı: `marketing/app-store/console-formlari.md` §14).

**Neden ayrı bir dosya (4 Eylül 2026, kullanıcı isteği):** kütük daha önce
`build-and-distribution-log.md`in içinde, "Play Store İmzalama" bölümünün
altında bir alt başlıktı — yani adı imzalamayı anlatan 25 KB'lık bir karar
kaydının içinde gömülüydü ve bulunması için önce o dosyayı bilmek
gerekiyordu. Kullanıcı *"bir tane App version dosyası yap, bugüne kadar
çıkan tüm sürümleri güncel tut"* dedi. İçerik taşındı, **kopyalanmadı**;
eski yerinde yalnızca buraya bir işaret var.

⚠ Bu dosyanın kendisi bir bölünme dersinin ürünü: 2 Eylül 2026'ya kadar
kütük diye bir şey YOKTU, "hangi `versionCode` yayında" bilgisi
`ROADMAP.md`'nin sürüm turu bölümüyle karar kaydı arasında ikiye bölünmüştü
ve biri kapanırken öteki kapanmamıştı. **İş bölümü:** burası hangi PAKETİN
yayında olduğunu tutar; `ROADMAP.md` sürüm TURUNU (ne girdi, hangi kapı
açıldı) anlatır; `docs/decisions/roadmap-arsiv.md` kapanmış turları saklar.

---

## SÜRÜM TRENİ — HER PAZARTESİ (1 Ekim 2026; 25 Eyl–1 Eki arası 2 haftaydı)

⚠ **1 Ekim 2026 gece, kullanıcı kararı — SABİT GÜN:** *"Bir sonraki tren 12
Ekim Pazartesi ve sonraki her Pzt diyelim. İşler azaldıkça 2 haftaya
çıkartırız. Şimdilik hala bir çok şey çıkıyor."* → kesim **her Pazartesi**,
ilki **12 Ekim 2026** (1.1.3). Gün artık kaymıyor; aşağıdaki takvim
tablosu (Pazartesi kesim · Salı–Çarşamba tur · Perşembe gönderim) yeniden
birebir geçerli, yalnızca aralık 1 hafta. **2 haftaya dönüş ölçütü:**
kullanıcı kararı, iş akışı azalınca — ajan önerebilir, kendisi değiştirmez.

⚠ **19 Ekim 2026, kullanıcı kararı — 26 Ekim treni YOK:** *"Bir sonraki, 1.1.5 ise sonraki 2 Kasım Pazartesi olacak, 26 Ekim değil."* Sebep: kullanıcı yurtdışında, App Store Connect girişi için SMS'e erişemiyor; 1.1.4 (933) iOS **ve** Google Play gönderimi Cuma 23 Ekim'de AYNI ANDA yapılacak. Yani bu tur haftalık ritim 2 haftaya çıktı (tek seferlik); **bir sonraki kesim 2 Kasım Pazartesi (1.1.5)**. Kesimden önce `mobile/` dokunan işler taslak PR olarak bekler (gönderim yapılana kadar `main`e mobil merge YOK).

⚠ **Aynı gün, daha önce (1 Ekim):** *"Bence bizim gibi yeni uygulamalar
daha sık güncelleme geçiyorlardır. … 19 Ekim'i de haftaya bu günlere çekme
taraftarıyım."* → 1.1.2 kesimi 5 Ekim beklenmeden **1 Ekim (Perşembe)**
yapıldı (17 PR, ayrıntı `ROADMAP.md` → "Sıradaki sürüme binecekler") ve
tren **haftalık** oldu. Kesimden önceki 2 haftalık gerekçe tarihçe olarak
aşağıda.


Sözleri: *"Bundan sonra sürüm arası süre standardı belirlememiz lazım
(acil işler hariç)"* → **2 hafta**. Web bu trene BAĞLI DEĞİL: her merge
anında yayında.

**Takvim (her tur):**

| Gün | Ne |
|---|---|
| **Kesim** — Pazartesi | Biriken "Sonraki sürüm" taslak PR'ları TEK SEFERDE merge edilir → sürüm numarası artırılır → `main` derlemesi alınır |
| Salı–Çarşamba | Android `.apk` cihaz turu (`mobile/docs/testing-<sürüm>-turu.md`) + düzeltmeler |
| Perşembe | App Store'a gönderim (elle yayın); `.aab` hazır tutulur |
| Apple onayı | İki mağaza AYNI GÜN yayına (aşağıdaki "SÜRÜM SENKRONU") |
| Arada (~3-4 gün, haftalık trende) | Mobil işler **taslak PR** olarak birikir, başlık `[Sonraki sürüm] …`; `main`'e mobil kod GİRMEZ |

**İlk kesim:** 1.1.1 iki mağazada yayına alındıktan sonraki ilk Pazartesi → 1.1.1 26 Eyl'de yayında; kullanıcı kararı (26 Eyl): *"Daha yeni update geçtik"* → 28 Eylül ATLANDI, ilk kesim **Pazartesi 5 Ekim 2026** olarak planlandı → 1 Ekim'e çekildi (yukarı bkz.).

**Mobil + web birlikte değişen iş:** iki PR'a böl — web yarısı hemen
merge edilir (parite testi web kaynağını okumuyorsa; okuyorsa ikisi
birlikte trene biner), port yarısı taslak PR olarak treni bekler.
İlk örnek: #636 (web, merge) ↔ #637 (port, taslak).

**Acil istisna — tren beklenmez, ayrı düzeltme sürümü çıkar:** çökme /
açılmama · veri kaybı · güvenlik açığı · temel oyun akışı kırık (hamle
yapılamıyor, oyun başlamıyor) · mağazanın zorunlu kıldığı değişiklik.
Görsel/metin düzeltmesi acil DEĞİLDİR, trene biner.

**Neden:** trensiz dönemde dondurma süresi belirsiz uzuyordu, port işleri
dallarda bekliyordu ("Sıradaki sürüme binecekler" tablosu dört kez eksik
yakalandı). Tren, `mobile-latest`in ezilme riskini kesim→yayın arasındaki
birkaç güne indiriyor ve inceleme+cihaz turu emeğini ayda ikiyle sınırlıyor.

## SÜRÜM SENKRONU — kural (12 Eylül 2026, kullanıcı kararı)

Sözleri: *"ASC'yi 665 yapayım, yarın yeni aab yükleriz Play'e, ikisi de aynı
olur. Yeni bir şey gelir ve yeniden merge edersek, onu ASC'de düzeltir,
aab'yi ona göre günceller ve aynı şekilde versiyonları sync tutarız. **ASC'de
her zaman son versiyon olmalı.**"*

**Kural üç cümle:**

1. **ASC'nin sürüm kaydına HER ZAMAN en son derleme iliştirilir.** `main`'e
   mobil bir iş merge edildiyse ASC'deki build eskimiştir; güncellenir.
2. **Play aynı numarayla takip eder** — `mobile-latest`teki `.aab` yüklenir.
3. Sonuç: iki mağaza tek NUMARADA ve tek PAKETTE.

⚠ **ARADAKİ PENCERE BU KURALIN TEK GERÇEK RİSKİ.** ASC'yi güncellemekle
Play'e yüklemek arasında `main`'e mobil dokunan bir iş merge edilirse
`mobile-latest` EZİLİR ve Play'e giden paket ASC'dekinden FARKLI olur —
sessizce, hiçbir hata vermeden. Tam olarak böyle oldu: 654 → 656 → 659.
**Pencere açıkken mobil merge etme**; kaçınılmazsa ikisini birden yeni
numaraya çek (ASC'de build'i değiştir + yeni `.aab`yi yükle).

### 🧊 KOD DONDU — 665 sürüm paketi (12 Eylül 2026 akşamı, kullanıcı kararı)

Sözleri: *"Bundan sonraki düzeltmeler yapılacak bir şey kalmadı. Tabi acil
bug vb çıkmazsa."* Yani **665 mağazaya giden pakettir**; `main`'e mobil bir
iş girmediği sürece yukarıdaki "aradaki pencere" riski de kapanır.

- **Mobil merge YOK** — acil bir hata dışında. Acil bir düzeltme girerse
  kural aynen işler: yeni numara ASC'ye iliştirilir **ve** `.aab` Play'e
  yüklenir; ikisi ayrı bırakılmaz.
- **Web işleri serbest** (`src/`, `docs/`, `marketing/`) — mobil paketi
  etkilemiyor, `mobile-latest`i ezmiyor.

### 🚦 YAYIN SIRASI — Apple beklemez (12 Eylül 2026, kullanıcı kararı)

Sözleri: *"Apple önce gelirse direkt yayına alırız. Beklemeye gerek yok."*

Yani `Manually release` seçilmiş olması bir BEKLEME kararı değil, bir
KONTROL kararı: onay e-postası gelir gelmez `Release This Version` basılır,
Play'in production kapısı beklenmez. **İki mağaza farklı günlerde
açılabilir** ve bu kabul edilmiş durumdur — senkron kuralı SÜRÜM
NUMARASI hakkında, yayın TARİHİ hakkında değil.

⚠ Bunun tek görünür sonucu: mağaza rozetleri/linkleri turu ters sırayla
gelebilir (`ROADMAP.md` "önce Android yarısı" diyor, Apple önce çıkarsa o
satır tersine döner).

**✅ 15 Eylül 2026 — GERÇEKTEN ÖYLE OLDU: Apple önce çıktı.** 1.1.0 (665)
onaylandı (~05:46) ve kullanıcı aynı sabah `Release This Version`a bastı
(06:02); Play hâlâ incelemede. Yani yukarıdaki "ters sıra" ihtimali
gerçekleşti — §26'nın **Apple yarısı** önce yapılacak. Satır satır kayıt:
`surumler/gonderimler-ios.csv` (satır 9-13).

✅ **Vitrin ~06:39'da AÇILDI ve ölçüldü** — kullanıcı App Store'da gördü ve
indirdi (yayın butonundan ~37 dk sonra; Apple'ın "up to 24 hours"u üst
sınırmış). Ölçüm geldiği için `storeLinks.ts`'teki App Store `url`u
dolduruldu ve rozet siteye kondu (ROADMAP §26 Apple yarısı).
⚠ Bu ölçümü ajan YAPAMAZ: `apps.apple.com`, `itunes.apple.com` ve
`tools.applemediaservices.com` agent proxy'den 403 dönüyor (15 Eyl'de
denendi); yalnız `developer.apple.com` erişilebilir. Yani "vitrin açıldı mı"
sorusunun cevabı bu ortamda HER ZAMAN kullanıcıdan gelmek zorunda.

⚠ **Freeze DEVAM EDİYOR.** Apple'ın onayı mobil merge kapısını AÇMAZ —
`mobile-latest`teki `.aab` Play'in incelemesi bitene kadar korunmalı;
merge onu EZER.

### 🔒 Freeze kalkınca — MERGE PLANI (16 Eylül 2026, ONAY BEKLİYOR)

Kullanıcı kararı: *"Bunu not et, onay gelince bu şekilde yaparsın."* Kapı
tek bir bilgi: **Play'in production incelemesi (gönderim #19) kapandı mı?**
Ajan ölçemez, Console kullanıcıda.

**Bekleyen YEDİ PR** — bu satır 15 Eyl'de "iki", 16 Eyl'de önce "beş" sonra
"altı" diyordu; üçü de bayattı (yedincisi 17 Eyl akşamı eklendi, #579).
Yedisi de `mobile/app` ya da `mobile/kelimeki_core` taşıyor, yani her biri TEK
BAŞINA bir mobil derleme TETİKLER. ⚠ **"Tetikler" ile "TestFlight'a build
gönderir" AYNI ŞEY DEĞİL** — bu satır 16 Eyl'e kadar öyle diyordu ve yanlıştı;
sebebi aşağıdaki "Tur kaç mobil derleme demek" bölümünde ÖLÇÜLDÜ. CI'ları
17 Eyl itibarıyla **yedisinde de yeşil** (check run'lar okundu, statüs değil).

**16 Eyl, ikinci ölçüm (freeze SÜRÜYOR — kullanıcı: inceleme kapanmadı).**
Plan 3a7b777'ye göre yazılmıştı, `main` o gün 70c786f'e ilerledi (#567,
yalnızca bu dosya). Ölçüm tekrarlandı:

- **Çakışma haritası DEĞİŞMEDİ** — tablo 70c786f'e karşı da birebir geçerli
  (`git merge-tree --write-tree`, her PR `main`'e karşı TEK TEK).
- **CI beşinde de yeşil:** `Analiz + testler` · `Android APK` ·
  `iOS (imzasız)` · `Bütçe` · Vercel. #547 ayrıca web CI'ın `test` +
  `Mobil parite testleri` işlerini koşuyor (tek web kaynağına dokunan PR:
  `src/utils/errorMessage.ts` + `web-ci.yml`), beşi de başarılı.
- **#547'nin `CLAUDE.md` çakışması MEKANİK:** tek hunk, iki komşu tablo
  satırı. Çözüm = birinci satır #547'nin metni (parite kapısı artık VAR,
  "port ikizi `main`'de DEĞİL" uyarısı düşer) + ikinci satır `main`'inki
  (`logGameFinish` satırı; onu sırası gelince #565 aynı şekilde yeniden
  yazar).
- ⚠ **Tek KAYNAK dosyası örtüşmesi: `auth_modal.dart` (#547 ∩ #562).**
  İkili ölçümde otomatik birleşiyor, ama ikisi de aynı giriş penceresini
  düzenliyor — birleşme temiz diye DOĞRU olduğu varsayılmasın, #562 merge
  edilirken bu dosya elle okunmalı. Öteki dört PR hiçbir `.dart`/`.ts`
  dosyasında örtüşmüyor.
- **#557 × #565 ikilisi tamamen temiz** — aralarında tek çakışma yok.

**16 Eyl akşamı, ÜÇÜNCÜ ölçüm (freeze hâlâ sürüyor — kullanıcı: *"Bekliyor
hâlâ"*).** `main` o gün beş commit daha ilerledi (#568 · #571 · #572 · #573 ·
#574 — hiçbiri `mobile/` taşımıyor), ölçüm `8bc29da`'ya karşı tekrarlandı:

- **Çakışma haritası yine DEĞİŞMEDİ** — aşağıdaki tablo `8bc29da`'ya karşı da
  birebir geçerli (`git merge-tree --write-tree`, her PR `main`'e karşı TEK
  TEK). #557 hâlâ tek temiz PR.
- **CI beşinde de yeşil** (check run'lar okundu, statüs değil; PR başlarının
  hiçbiri değişmedi, yani koşular 15–16 Eyl'den duruyor). `Web (GitHub Pages
  test ortamı)` ve `Supabase Preview` beşinde de `skipped` — bu normal, PR'da
  bilerek yayınlamıyorlar.
- Tablonun başlığı o gün "`main` (70c786f)" diyordu; sayı bayattı, **içerik
  değil** — üç ölçümde de aynı çıktı. (Başlık 17 Eyl'de `467e758`'e
  tazelendi, aşağı bkz.)

**17 Eyl, DÖRDÜNCÜ ölçüm (freeze HÂLÂ sürüyor).** `main` iki commit daha
ilerledi (#577 · #578 — ikisi de #576/#579'un WEB yarısı, `mobile/` taşımıyor)
ve yedinci PR açıldı. Ölçüm `467e758`'e karşı tekrarlandı:

- **Çakışma haritası DÖRDÜNCÜ kez DEĞİŞMEDİ** — aşağıdaki tablo `467e758`'e
  karşı da birebir geçerli (`git merge-tree --write-tree`, her PR `main`'e
  karşı TEK TEK). Başlık artık bu sha'yı gösteriyor. #557 · #576 · #579 temiz.
- **CI yedisinde de yeşil:** `Analiz + testler` · `Android APK` ·
  `iOS (imzasız)` · `Bütçe` (+ #547'de `test` ve `Mobil parite testleri`).
  `Web (GitHub Pages test ortamı)` ve `Supabase Preview` yedisinde de
  `skipped` — normal, PR'da bilerek yayınlamıyorlar.

**18 Eyl, BEŞİNCİ ölçüm (freeze HÂLÂ sürüyor — Play production #19 incelemede).**
`main` üç commit daha ilerledi (#581 · #582 · #583 — üçü de `mobile/` taşımıyor;
#583 ROADMAP #25'in yalnızca kaydı). Ölçüm `2f09daa`'ya karşı tekrarlandı:

- **Çakışma haritası BEŞİNCİ kez DEĞİŞMEDİ** — aşağıdaki tablo `2f09daa`'ya
  karşı da birebir geçerli (`git merge-tree --write-tree`, her PR `main`'e
  karşı TEK TEK). Başlık artık bu sha'yı gösteriyor. #557 · #576 · #579 temiz.
- **CI yedisinde de yeşil** (check run'lar okundu, statüs değil). PR
  başlarının hiçbiri değişmedi — koşular 15-17 Eyl'den duruyor.
- ⚠ **Ölçüm refleksi:** `git merge-tree`in çıktısında yalnızca `CONFLICT`
  satırları çakışmadır; `Auto-merging` satırları TEMİZ birleşen dosyaları
  sayar. İkisini birden toplayan bir `grep` bu turda #547'ye üç fazladan
  dosya (`web-ci.yml` · `ROADMAP.md` · `mobile/TESTING.md`) yazdırdı ve
  harita bir an "değişti" sanıldı — ölçü `^CONFLICT`'e daraltılınca tablo
  birebir çıktı.

| PR | Parça | `mobile/TESTING.md` § | `main` (2f09daa) ile çakışma |
|---|---|---|---|
| #547 — ham hata metinleri | 205 | 27 | `CLAUDE.md` · `parca-log.md` |
| #554 — taş değiştirme sınırı | 206 | 27 ⚠ #547'yle AYNI numara | `parca-log.md` |
| #557 — oyun ortasında giriş | 207–210 | 28, 29 | **yok (temiz)** |
| #562 — kayıt onayı | 211 | 30 | `parca-log.md` |
| #565 — bitiş telemetrisi `platform` | — | §18'e madde | `mobile/TESTING.md` |
| #576 — zoom balonu kendi kendine kapanır | 212 | — | **yok (temiz)** |
| #579 — 504 yeniden denenir + oturum kapısı | 213 | — | **yok (temiz)** |

**Sıra: #547 → #554 → #557 → #562 → #565 → #576 → #579** — parça numarası
sırası; `parca-log.md` yeni-önce dizili olduğundan bu sıra dosyayı
kendiliğinden doğru diziyor. Bedeli § kaydırması: 547 → 27 kalır, 554 → 28, 557 → 29+30,
562 → 31. (#565'in çakışması önemsiz: #566 aynı §18 maddesini yeniden
yazmış; çözüm `main`'in metni + #565'in YENİ maddesi.)

**ALTINCI PR — #576, zoom balonu (16 Eyl akşamı eklendi).** Bir oyuncunun
geri bildirimi: balon sürekli kaldığı için oyunu zorlaştırıyor; artık 4 sn
sonra kendi kendine kapanıyor. Web yarısı AYNI GÜN `main`'e girdi, bu dal
port ikizi.

- **`main`'e (`e1f8212`) karşı ÇAKIŞMA YOK** — dal bugünkü baştan açıldı.
  Tur içindeki çakışması ötekilerle aynı yerde: `parca-log.md` (hepsi
  dosyanın başına yazıyor) ve `ROADMAP.md` (hepsi aynı tabloya satır
  ekliyor).
- **Sıraya SONA konuyor** çünkü parça numarası en büyüğü (212) — tablodaki
  "parça numarası sırası" kuralı kendiliğinden bunu veriyor.
- ⚠ **Tek KAYNAK dosyası örtüşmesi: `online_game_screen.dart` (#547 ∩ #576).**
  İkili ölçümde otomatik birleşiyor (`auth_modal.dart` ile aynı durum), ama
  #576 merge edilirken bu dosya ELLE okunmalı. Öteki dörtle hiçbir
  `.dart`/`.ts` örtüşmesi yok.
- Turun derleme maliyeti DEĞİŞMİYOR: aşağıdaki kilit altıncı merge'i de aynı
  gruba düşürür, tur yine TEK derleme ve TEK TestFlight build'i.

**YEDİNCİ PR — #579, 504 yeniden denenir + oturum kapısı (17 Eyl akşamı
eklendi).** Admin panelindeki `client_errors` yığılmasından çıktı:
`online_games_repo.load` → `PostgrestException(code: 504)`, 11 kayıt / 8
cihaz. Geçici sunucu hatası artık yeniden deneniyor, ayrıca oturumu düşmüş
kullanıcının yetki hatası BUG olarak raporlanmıyor. Web yarısı AYNI GÜN
`main`'e girdi (#578), bu dal onun port ikizi.

- **`main`'e (`467e758`) karşı ÇAKIŞMA YOK** — dal bugünkü baştan açıldı.
  Tur içindeki çakışması ötekilerle aynı yerde: `parca-log.md` (hepsi
  dosyanın başına yazıyor) ve `ROADMAP.md` (hepsi aynı tabloya satır
  ekliyor).
- **Sıraya SONA konuyor** çünkü parça numarası en büyüğü (213).
  `mobile/TESTING.md`'ye DOKUNMUYOR, yani § kaydırmasına bir şey eklemiyor.
- ✅ **Hiçbir PR ile KAYNAK dosyası örtüşmesi YOK** — dokunduğu dört dosya
  (`data/online_games_api.dart` · `util/offline_notice.dart` +
  `test/live_games_test.dart` · `test/support/fake_online_gateway.dart`)
  öteki altısının hiçbirinde geçmiyor. Yani #547 ∩ #562 (`auth_modal.dart`)
  ve #547 ∩ #576 (`online_game_screen.dart`) gibi bir "elle oku" borcu
  DOĞURMUYOR.
- Turun derleme maliyeti yine DEĞİŞMİYOR: kilit yedinci merge'i de aynı
  gruba düşürür, tur hâlâ TEK derleme ve TEK TestFlight build'i.

#### Tur kaç mobil derleme demek? — BEŞ DEĞİL, BİR (16 Eyl'de ölçüldü)

Soru: *"Sırayla merge demek 5 mobil tur mu demek?"* Hayır. Sebep
`mobile-build.yml`in kendi kilidi:

```yaml
concurrency:
  group: mobile-build-${{ github.ref }}
  cancel-in-progress: true
```

Beş merge'in beşi de `main`'e gidiyor → `github.ref` aynı → **beşi de AYNI
gruba düşüyor**, yani her yeni merge bir öncekinin KOŞAN derlemesini iptal
ediyor. `main`'deki son 15 koşu 17–27 dk sürmüş (tipik ~25 dk), yani birkaç
dakika arayla merge edilen her koşu iptal yiyor.

**Bu bir varsayım değil, yaşandı:** koşu **652, 10 dakika sonra
`cancelled`** — koşu 654 dokuz dakika sonra başladığı için. (İptal edilen
commit, bugün #557'de bekleyen "sahte *Sıra sende değil*" düzeltmesinin ilk
turuydu.)

| | Önceki plan ne ima ediyordu | ÖLÇÜLEN |
|---|---|---|
| Başlayan koşu | 5 | 5 |
| **Tamamlanan** derleme | 5 | **1** (sonuncusu) |
| **TestFlight'a giden build** | 5 ("her merge AYRI numara") | **1** |
| Yanan koşu numarası | — | 4 tanesi boşa |

TestFlight adımı `ios` işinin SON adımı ve `ios` de `needs: android` — yani
iptal, TestFlight'a varmadan çok önce düşüyor. Testçilere beş çöp paket
GİTMİYOR.

⚠ **Ama `mobile-latest` ayrı bir hikâye:** `.apk`/`.aab` yüklemesi `android`
işinde, koşunun ~9. dakikasında bitiyor — yani iptalden ÖNCE. Ara bir koşu
TestFlight'a hiçbir şey göndermeden `mobile-latest`i EZEBİLİR. Tur sonunda
son koşu tamamlandığı için doğru `.aab` üste yazılır, ama bu, aşağıdaki
"`versionCode`'u DOĞRULA" uyarısını süs olmaktan çıkarıp ZORUNLU yapar.

**Alternatif (SEÇİLMEDİ):** beş ayrı tam derleme istenseydi her merge
arasında ~25 dk beklemek gerekirdi; kazancı her adımın ayrı derlenme kanıtı,
bedeli 5 TestFlight numarası ve ~2 saat. Kullanıcı kararı (16 Eyl):
**hızlı tur.**

⚠ **Her merge `main`'i ilerletir ve sıradakinin çakışmasını YENİDEN
doğurur** — her dala önce `main` merge edilip çözülmeli, sonra merge.
⚠ **HEPSİ TEK OTURUMDA arka arkaya — "HIZLI TUR" (kullanıcı onayı, 16 Eyl;
o gün beş PR vardı, 17 Eyl'de yedi — kural sayıdan bağımsız).**
Bu artık yalnızca bir hijyen tercihi değil, workflow'un kilidinin dayattığı
şey: arka arkaya merge tam olarak BİR derleme ve BİR TestFlight build'i
üretir (aşağıda ölçüldü). Yarım kalan bir tur ikinci bir senkron penceresi
açar.
⚠ **Tur bitince ortaya 665'ten FARKLI bir paket çıkar.** App Store'da 665
yayında olduğu için bu artık bir senkron güncellemesi değil, **yeni bir
sürüm kaydı** demek (yukarıdaki "SÜRÜM SENKRONU").
⚠ Çakışma ÜÇ dosyada yığılıyor: `parca-log.md` (hepsi dosyanın BAŞINA
yazıyor), `mobile/TESTING.md` (§ numaraları) ve **`ROADMAP.md`**. Yalnızca
`mobile/docs/klasor-yapisi.md` hepsinde otomatik birleşiyor. Sonradan eklenen
#576 ve #579 de aynı iki dosyada (`parca-log.md` + `ROADMAP.md`) yığılıyor —
ikili ölçümle doğrulandı.

⚠ **Bu satır 16 Eyl'de DÜZELTİLDİ** — önce *"`ROADMAP.md` ve
`klasor-yapisi.md` beşinde de otomatik birleşiyor"* diyordu. `ROADMAP.md`
BUGÜNKÜ `main`'e karşı gerçekten temiz birleşiyor (beşi de), ama beşi de
AYNI dosyaya yazdığından zincir ilerleyince çakışıyor: ikili ölçümde
#547×#557, #554×#562, #554×#565 ve #562×#565 `ROADMAP.md`'de çakıştı.
"`main`'e karşı temiz" ile "tur boyunca temiz" AYNI ŞEY DEĞİL — tablonun
çakışma sütunu birinciyi ölçüyor.

⚠ **Play'e yüklemeden önce indirdiğin `.aab`nin kimliğini DOĞRULA** — yükleme
ekranındaki `versionCode` beklediğin numara mı? `mobile-latest` paylaşılan ve
üzerine yazılan bir etiket, "dün indirdiğim dosya" bir kanıt değil.

⚠ **Sıra: ÖNCE ASC'de build'i değiştir, SONRA gönder.** Tersi bir kez
yapıldı ve düzeltmesiz bir paket (629) iliştirilmiş hâlde kalmıştı.

## `versionCode` nereden geliyor

`.github/workflows/mobile-build.yml`:

```
flutter build appbundle --release "--build-number=${{ github.run_number }}"
```

Yani **`versionCode` = GitHub Actions koşu numarası.** `pubspec.yaml`'daki
`+1` Play'e HİÇ gitmez — orada hep `+1` yazması bir hata değil, CI onu
eziyor. (Play aynı `versionCode`'u iki kez kabul etmediğinden `pubspec`'in
sabit değeri ikinci yüklemede reddedilirdi; kural bu yüzden var.)

Pratik sonuç: **`versionCode` bir koşu numarasıdır**, o koşunun sayfasından
hangi commit'ten derlendiği okunabilir. `sha` sütununu doldurmanın en kolay
yolu budur.

---

## Kütük

| Sürüm | versionCode | sha | pubspec'te sürüm | Play'e yükleme | Durum | İçerik |
|---|---|---|---|---|---|---|
| 0.1.0 | — | `28b93ac` | 19 Ağu 2026 | **yüklenmedi** | — | Play öncesi; mağaza hazırlığı başlamamıştı. Yine de 16 mobil commit taşıyor (tanıtım ekranı, rütbe rozeti, dokunmatik düzeltmeler) — hepsi 1.0.0 ile yayına çıktı |
| 1.0.0 | ölçülmedi | `b4accee` (sürüm) · `48f01a1` (Sürüm B) | 23 Ağu 2026 | **5 gönderim** (25-28 Ağu) | yayınlandı → pasif | Mağaza kapısı + push/derin bağlantı + dokunma isabeti paketleri. In-App Update YOKTU (bkz. `build-and-distribution-log.md` → "Güncelleme modeli") |
| 1.0.1 | ölçülmedi | `7dd56ad` | 29 Ağu 2026 | **29 Ağu, 18:53** (Submission 7) | yayınlandı → pasif | Zorunlu güncelleme kullanılabilir hâle getirildi (mağaza butonu). Yaş/cinsiyet satırı aynı gün GERİ ALINDI — pakete girmedi |
| 1.0.2 | **435** | `d3d4702` | 30 Ağu 2026 | **30 Ağu, 12:07** (Submission 8) | yayınlandı → pasif | Faz 1 paketi + Play In-App Update. İnceleme **10 dk** (15:29 → Published 15:39, Console saatleri) |
| 1.0.3 | **449** | — | 31 Ağu 2026 (`c1c0437`) | **31 Ağu, 08:00** | yayınlandı → pasif | Telemetriden çıkan İKİ ÇÖKME (derin bağlantı rotası — 11 cihaz · rafta sınır dışı erişim) + bildirim rozetinin gerçekten sıfırlanması |
| 1.0.4 | **467** | — | 31 Ağu 2026 (`72278c3`) | **1 Eyl, 10:25** | yayınlandı → pasif | Faz 6'nın istemci yarısı + Faz 7'nin iki çökmesi + hata hız sınırı |
| 1.0.5 | **501** | `4a0a29b` | 1 Eyl 2026 (`f28b3da`) | **2 Eyl, 14:22** (paket) · sürüm 17:58'de güncellendi | yayınlandı → **pasif** (4 Eyl, 1.0.6 devraldı) | Tahta zoom'u + zoom tanıtım balonu + yazı ölçeği + mesaj kutusu etiketi + cihaz turu düzeltmeleri (rozet kırpması · alt şerit · çevrimdışı şerit · zoom çerçevesi · filigranlar). `.aab` 63.146.275 bayt, SHA-256 `200e82b9…451d4`. İnceleme ≈23 dk. Yayın sonrası cihazda doğrulandı (kullanıcı: *"1.0.5 turu testi tamam."*) |
| 1.0.6 | **525** | `711eaaa` | 3 Eyl 2026 (`a33fdaa`) | **4 Eyl, 15:53** (Submission 12) | yayınlandı → **pasif** (6 Eyl, 1.0.7 devraldı) | Aşağı bkz. |
| **1.0.7** | **545** | `78383eb` | 6 Eyl 2026 (`78383eb`) | **6 Eyl** (gönderim saati ÖLÇÜLMEDİ — Console okunmadı) | yayınlandı → **pasif** (7 Eyl, 1.0.8 devraldı) | Seviyesiz son paket: taş değiştirme motor düzeltmesi, hesap menüsü k-lig bayatlığı, arka plandan dönüş, kafa kafaya hizası, yardım cümlesi. Aşağı bkz. |
| **1.1.4** | **933** (koşu 39206404237, TestFlight yüklemesi ✅ 19 Eki 06:17 UTC; build numarasını kullanıcı bildirdi) | `bf550a3` | 15 Eki 2026 hazırlık (`claude/merge-version-1-1-4-axx8r1`: `pubspec.yaml` + `env.dart` = 1.1.4); kesim **19 Eki** | 🍎 **iOS: ✅ YAYINDA** (**24 Eki 2026 08:03 TSİ Ready for Distribution** — ASC History ekran görüntüsünden OKUNDU: Waiting for Review 23 Eki 23:00 → In Review 24 Eki 02:22 → Pending Developer Release 02:25 (Apple onayı, inceleme ~3 dk) → Release This Version → 08:03; kullanıcı: *"Apple released now"*) — *eski kayıt:* iOS Waiting for Review (23 Eki 2026, **23:00 TSİ** — kullanıcı: *"ASC saati 23:00"*; ASC → App Review ekran görüntüsü: *"Your submission has been submitted to App Review"*, 1 Item) · 🤖 **Play: ⏳ gönderildi** (23 Eki 2026, ~23:13 TSİ; Console → Publishing overview: *Changes in review*, *Running quick checks… up to 13 minutes remaining*; Production · `1.1.4 (933)` · **Start full rollout** · Managed publishing KAPALI · önceki yayın 11 Eki) — **Submission ID 24 → ✅ PUBLISHED 23 Eki 2026 23:42 TSİ** (gönderim 23:13, 29 dk; Console Submission 24 ekran görüntüsünden OKUNDU; Start full rollout) | 🧰 **11 PR `main`de (19 Eki 05:39–05:47 UTC)** — TestFlight yüklemesi ✅ (06:17 UTC); **TestFlight turu (933, 19 Eki, kullanıcı): temiz** — uçak modu açılışı, k-lig 10. sıra sabit satır, yarım oyun hatırlatması teşhis satırı, Rastgele Oyuncu boş şerit/balon/koltuk sayısı, Tekrar Oyna (yabancı → rastgele koltuk; engellediğin rakipte onaydan SONRA engel uyarısı → engel kaldırınca rövanş devam), gizlilik metni sekiz durum, sözlük kelimeleri geçti. Android kurulum kaynağı (#862) TestFlight'ta sınanamaz. **Sıradaki: 2 Kasım treni (1.1.5) — #884 #886 #889** | #837 #842 #850 #851 #855 #859 #862 **#876** (k-lig sabit satır, port ikizi; web yarısı #875 `main`e hemen gider) **#879** (gizlilik metni sekiz durum, port ikizi; web+sunucu yarısı #878 AYNI GÜN) + bu PR; ayrıntı aşağıda "1.1.4 — HAZIRLIK" |
| **1.1.3** | **875** | `877b43e` | 11 Eki 2026 (haftalık tren, 15 PR — #826 squash `9591736` + #832 düzeltme turu; kesim 12'den öne alındı) | ✅ **App Store: YAYINDA** (11 Eki, kullanıcı: *"Just released ios 1.1.3"* — "Release This Version"a basıldı; saat ASC'den okunmadı; incelemeye gönderim 11 Eki 15:31 TSİ / 12:31 UTC, ASC ekran görüntüsünden ölçüldü) · **Play: 11 Eki 15:41 TSİ gönderildi → 16:06 TSİ ✅ YAYINDA (`Published`, Start full rollout, 25 dk)** (Submission #23, Console ekran görüntüsünden ölçüldü; `.aab` 875) — TestFlight'a 11 Eki'de düştü (koşu 38137173645; ilk paket 871 / koşu 38132174191 iPad turunda bulunan 3 hatayla geçersiz); `.apk`/`.aab` `mobile-latest`te | ✅ **iPad TestFlight turu temiz** (875: koltuk numarası · avatar halkası · istek rozeti; Rastgele Oyuncu + Engelle akışları elle denendi) — web aynı anda Vercel'de | `ROADMAP.md` → "1.1.3 treni" |
| **1.1.2** | **807** | `927e7bc` | 1 Eki 2026 (haftalık trenin ilk kesimi, 17 PR) | ⏳ Henüz GÖNDERİLMEDİ — TestFlight'a 1 Eki 14:14'te düştü (koşu 36851189379, kullanıcı gördü); `.apk`/`.aab` `mobile-latest`te | 🧪 **CİHAZ TURU + #41 TASARIM PORTU** (1 Eki kullanıcı kararı: tasarımın tamamı 1.1.2'ye, tek gönderim; build 810 = `7246ca2` balon düzeltmesi; rozet ✅, Kayıt Hunisi ✅) | `ROADMAP.md` → "Sıradaki sürüme binecekler" |
| **1.1.1** | **723** | `8c1828f` | 25 Eyl 2026 (tur sonu PR'ı) | **App Store: 25 Eyl 13:21 incelemeye GÖNDERİLDİ, 25 Eyl 22:49 ONAYLANDI** (`Pending Developer Release`, elle yayın — Play'le aynı gün) · **Play: 26 Eyl 16:13 gönderildi, 16:42 YAYINDA (#21)** · iOS aynı gün yayında | ✅ **İKİ MAĞAZADA YAYINDA** | Merge turunun on PR'ı (#565 · #562 · #579 · #576 · #554 · #557 · #547 · #601 · #611 · #626); ayrıntı aşağıda |
| **1.1.0** | **665** (iOS ✅ + Play ⏳) | `9c62289` | 12 Eyl 2026 (PR #533 merge'i) | ✅ ASC: **665 iliştirildi + sürüm İNCELEMEDE** (12 Eyl 17:32, `Waiting for Review`, elle yayın) · ⏳ Play: 13 Eyl'de yüklenecek | ✅ **senkron KAPANDI** — Play production #19 yayında 24 Eyl 17:44, iki mağaza 665 | PR #533'ün merge'inin YAN ÜRÜNÜ (koşu #665). 659'dan farkı üç iş: mesaj satırı kırpması · ipucu tavanı 2→1 · oyun sonu kutlaması. Aşağı bkz. |
| **1.1.0** | **659** (iOS + **Play**) | `7bccbf7` | 11 Eyl 2026 (`c7ac2e9`, #528) | **Play: 12 Eyl 2026, ≤ 12:24** (kapalı test/Alpha) · App Store: **— GÖNDERİLMEDİ** (11 Eyl 23:02'de ASC History'den ölçüldü: gönderim satırı YOK) | ✅ Play: **YAYINDA** (Alpha, ~13:42) · App Store: **Prepare for Submission** — metadata giriliyor | İki Canlı oyun düzeltmesi (sahte "Sıra sende değil." + sonsuz "Yükleniyor…") + mağaza kareleri. ⚠ **Bu satır 11 Eyl akşamı DÜZELTİLDİ:** önce *"654 · 16:08 · App Store incelemesine GÖNDERİLDİ · ⏳ incelemede"* diyordu. Gerçek: `Add for Review` basıldı ama ikinci adım (Review Submission → `Submit to App Review`) tamamlanmadı; Description/Keywords o saatte BOŞTU, yani gönderim zaten geçemezdi. İliştirilen build 629 → 654 → 656 → **659** (11 Eyl gecesi; kullanıcı: *"ASC'yi de 659 yaptım, sürümler aynı olsun istiyorum"*). **Dört numara, TEK kod:** `mobile/app/lib` altında 654'ten 659'a tek satır değişmedi (`git diff c22b757 7bccbf7 -- mobile/app/lib` boş) — aradaki her fark doküman/CSV/workflow. ⚠ 659'un doğuş sebebi: `mobile-build.yml`in `paths` düzeltmesi (#529) kendi merge'inde son kez tam derleme tetikledi ve `mobile-latest`teki `.aab`yi (656) ezdi; `mobile-latest` her mobil derlemede ezilir, yani 656'nın paketi artık indirilemiyor ve Play'e zorunlu olarak 659 gidiyor. ASC de 659'a çekilince **iki mağaza yine tek numarada**. ✅ **Play'de 12 Eyl 2026'da YAYINLANDI** (kapalı test/Alpha) — iki mağaza artık yalnızca tek NUMARADA değil, tek PAKETTE. Aşağı bkz. |
| **1.1.0** | **627** (Play) | `a4c809b` | 10 Eyl 2026 (`a4c809b`, #514) | **11 Eyl 2026, 08:01** (Console) | yayınlandı → **pasif** (12 Eyl, 1.1.0/659 devraldı); Alpha'da ≤ 08:33'te "Published" olmuştu | İlk TestFlight turunun bulguları + onboarding Faz 2·3·5 + "Davetler" adlandırması. Aşağı bkz. |
| **1.0.9** | **581** | `1abde38` | 7 Eyl 2026 akşamı (`main`) | **8 Eyl 2026, 08:41** (Console) | yayınlandı → **pasif** (11 Eyl, 1.1.0 devraldı) | "Oynayarak öğren" tanıtımının PORT ikizi (Onboarding Faz 4) + tanıtımın cihaz/tarayıcı turu düzeltmeleri. Aşağı bkz. |
| **1.0.8** | **569** | `f4de936` | 6 Eyl 2026 (`5a540cb`) | **7 Eyl 2026, 13:28** (Console) | yayınlandı → **pasif** (8 Eyl, 1.0.9 devraldı) | Seviyeli YZ'nin TAMAMI (ROADMAP #23 Faz 2-5): ZORLUK seçici (Kolay · Normal · **Zor**), üç renkli rozet, seviyeye göre k-lig puanı, Zor = geniş arama motoru, kart altı puan satırı. Aşağı bkz. |

⚠ **1.0.0/1.0.1'in `versionCode`'u hâlâ ölçülmedi** (Console'un paket
listesi ekran görüntüsünde 435'te kesiliyordu). Ama gönderim ↔ SÜRÜM ADI
eşlemesi 4 Eylül 2026'da **tarih yakınlığından çıkarım olmaktan çıktı**:
`pubspec.yaml`'ın geçmişi hangi tarih aralığında hangi sürüm adının
derlendiğini kesin söylüyor (aşağıda "Ne yapıldı — sürüm sürüm"). Her
gönderim bu pencerelerden birine düşüyor ve üç ÖLÇÜLMÜŞ çapa (Submission
8 = 1.0.2/435, 11 = 1.0.5/501, 12 = 1.0.6/525) pencerelerle çelişmiyor.

⚠ **Bunun ilk düzelttiği şey:** eski tablo Submission 1-4'ü "1.0.0 öncesi"
sanıyordu. Değil — `pubspec` **23 Ağustos 19:36'dan** beri 1.0.0 diyordu,
yani mağazaya çıkan ilk beş gönderimin hepsi **1.0.0** adıyla gitti
(farklı `versionCode`'larla). "1.0.0'ın içeriği" derken tek bir paketi
değil, 23-29 Ağustos arasında art arda yüklenen beş paketi kastediyoruz.

⚠ **Eşlemenin dayandığı tek varsayım:** Console'un saatiyle git'in saatinin
aynı çerçevede olması. En dar marj 18 dakika (Submission 6, ki o zaten
paket değil form). Üç saatlik bir kayma varsayılsa Submission 8 = 1.0.1
çıkardı ve bu ÖLÇÜMLE çelişirdi — yani kayma yok.

⚠ 1.0.3 ve 1.0.4'ün `sha`sı boş: `versionCode` koşu numarası olduğundan
Actions'ta 449 ve 467 numaralı koşuların `head_sha`sına bakılarak
doldurulabilir. Doldurulmadı çünkü ölçülmedi.

---

## Gönderim geçmişi (Console → Publishing overview → Submission activity)

Console'un kendi kaydı, 4 Eylül 2026'da okundu. **Sürüm eşlemesi
`pubspec.yaml`'ın sürüm pencerelerine dayanıyor** (aşağıdaki "Ne yapıldı"
bölümü) — "ölçüldü" işaretli üç satır Console'dan doğrudan okundu,
ötekiler pencereye düşürüldü. `versionCode`'lar 435'in altında hâlâ
ölçülmedi.

| # | Gönderim | Kapsam | Durum | Sürüm (çıkarım) |
|---|---|---|---|---|
| — | **12 Eyl 2026, ≤ 12:24** | Closed testing - Alpha | ✅ **Published** (~13:42) | **1.1.0 (659)** — kullanıcı bildirdi (ID ve Console saatleri okunmadı) |
| 15 | **11 Eyl 2026, 08:01** | Closed testing - Alpha | ✅ **Published** | **1.1.0 (627)** — ölçüldü |
| 14 | 8 Eyl 2026, 08:41 | Closed testing - Alpha | ✅ **Published** | **1.0.9 (581)** — ölçüldü |
| 13 | 7 Eyl 2026, 13:28 | Closed testing - Alpha | ✅ **Published** | **1.0.8 (569)** — ölçüldü |
| 12 | 4 Eyl 2026, 15:53 | Closed testing - Alpha | ✅ **Published** | **1.0.6 (525)** — ölçüldü |
| 11 | 2 Eyl 2026, 17:24 | Closed testing - Alpha | Published | 1.0.5 (501) |
| 10 | 1 Eyl 2026, 13:27 | Closed testing - Alpha | Published | 1.0.4 (467) |
| 9 | 31 Ağu 2026, 11:01 | Closed testing - Alpha | Published | 1.0.3 (449) |
| 8 | 30 Ağu 2026, 15:29 | Closed testing - Alpha | Published | **1.0.2 (435)** — ölçüldü |
| 7 | 29 Ağu 2026, 18:53 | Closed testing - Alpha | Published | 1.0.1 (bump'tan 58 dk sonra) |
| 6 | 29 Ağu 2026, 17:37 | **App Content** | Published | paket değil — form gönderimi |
| 5 | 28 Ağu 2026, 00:54 | Closed testing - Alpha | Published | **1.0.0** |
| 4 | 26 Ağu 2026, 22:33 | Closed testing - Alpha | Published | **1.0.0** (eskiden "1.0.0 öncesi" yazıyordu — YANLIŞTI) |
| 3 | 26 Ağu 2026, 11:52 | Closed testing - Alpha | Published | **1.0.0** (aynı düzeltme) |
| 2 | 26 Ağu 2026, 08:57 | Closed testing - Alpha | Published | **1.0.0** (aynı düzeltme) |
| 1 | 25 Ağu 2026, 19:23 | Closed testing - Alpha, **Store Listing, App Content, Advanced distribution, Store settings** | Published | **1.0.0** + mağaza kaydının tamamı |

⚠ **Her gönderim bir SÜRÜM değil.** Submission 6 yalnızca "App Content"
formu; 1 numaralı gönderim mağaza kaydının tamamını taşıyor. Yani
"12 gönderim" ile "12 sürüm" aynı şey değil — kütükteki paket sayısıyla
buradaki satır sayısı bilerek tutmuyor.

⚠ Console'un kaydı **1 Mayıs 2026'dan itibaren** tutuluyor (sayfanın kendi
notu). Daha eskisi burada görünmez.

## 1.2.0 — KESİM (16 Aralık 2026 — 21 Ara'dan ERKENE ALINDI, kullanıcı: *"21'ini beklemeden hemen göndermek istiyorum"*)

**Kesim:** `appVersion`/`pubspec` **1.2.0+1** (1.1.9 iki mağazada yayında → numara yükseltildi; #1052 dalında). Dört PR ayrı squash, kalanlar iki entegrasyon PR'ında: **#1052** (`09bc765`, Setup başlık tek satır + sürüm) · **#1055** (`52beb04`, Kelime Avı sonuç ölçümü + admin kartları) · **#1058** (`68faacb`, Harf Ağı portu + Hamle Avı "Kelimeki oyna"ya) · **#1061** (`79be478`, Yardım: rafta kalan joker −10) · **#1076** (`8557c9e`: #1065 Bitenler sekmesi · #1068 Zorluk 12 · #1070 arkadaş listesi alttan hizalı · #1073 Hamle Avı "YENİ" etiketi kalktı · #1075 ayırıcı başlıklar 11) · **#1077** (`8db2ca9`: #1062 + #1063 Harf Ağı sonuç ölçümü, sunucu istemcisi + admin kartı + port ikizi + Gizlilik §6 (13) birlikte). Kaynak PR'lar (#1065 #1068 #1070 #1073 #1075 #1062 #1063) "içinde" notuyla kapatıldı.
- **Neden entegrasyon PR'ı:** her squash bir sonrakinin ROADMAP satırıyla çakışıyordu (#1047 emsali); #1062/#1063 yığılı olduğundan #1055/#1058 squash'larıyla çakıştı → yalnız kendi commit'leri (`27ffb42`, `bbf4f43`) güncel `main`'e cherry-pick edildi.
- **Merge öncesi uyarı verildi** (*"mobil derlemeyi tetikler → `mobile-latest` ezilir, TestFlight'a build gider"*); kullanıcı kesimi onayladı.
- **#1058'in CI'ı** #1071 (Harf Ağı 8+ puanı 11→10, web) `main`'e girmeden koşmuştu → parite testi kırmızıydı; `main` dala karıştırılınca yeşile döndü.
- **iOS "imzasız" işi macOS kuyruğunda 20+ dk bekledi** (her `main` merge'i kendi mobil derlemesini sıraya koyuyor, `cancel-in-progress` yalnız sonuncuyu bırakıyor); #1061 sonrası kalan PR'lar bu yüzden iOS işi bitmeden, Android + analiz + parite + tam test yeşilken merge edildi — **gerçek iOS derlemesi `main` koşusunda**.
- **Merge'in etkisi (ölçüldü, 16 Ara):** `main` koşusu **#1081** (`8db2ca9`). Android APK · Analiz + testler · Web Pages **yeşil**; `mobile-latest` ezildi (`.aab`/`.apk` 11:06 UTC, simülatör zip'i 11:31 UTC). ⚠ **iOS işi ilk denemede HİÇ runner almadı** (adım yok, `runner_name` boş; macOS kuyruğunda 15 dk bekleyip iptal → koşu `failure`, TestFlight'a build GİTMEDİ). `rerun-failed-jobs` ile 2. deneme **11:25:18-11:35:21 UTC başarılı**, "TestFlight'a yükle (imzalı .ipa)" adımı **başarılı**. Build/versionCode = koşu numarası **1081** (kuraldan). **Doğrulandı (16 Ara 14:45 TSİ, kullanıcı ekran görüntüleri):** TestFlight'a GELDİ, iPad + iPhone'da açıldı, teşhis satırı `Derleme 8db2ca9 · 16.12 11:25 · Sürüm 1.2.0` (sha eşleşiyor). **Bilinen hata (iOS/iPad, acil DEĞİL, sonraki sürüm):** Setup alt ekranında "← Geri" iPad'de alttan kesik, iPhone'da sorunsuz (ROADMAP). **`.aab` manifesti okunmadı — gerek görülmedi (kullanıcı kararı, 16 Ara):** versionCode/sürüm Console + cihaz teşhis satırı + koşu numarasından doğrulandı. **iOS gönderimi kullanıcıda** (promosyon metni: `marketing/app-store/console-formlari.md`). Web `kelimeki.com` sha'sı bu oturumdan okunamadı (403); Vercel dağıtım kaydı: sağlandı. CSV'ler güncellendi.

- 🍎 **iOS GÖNDERİLDİ — 16 Ara 2026 14:50 (ASC saati = TSİ):** `iOS App 1.2.0 (1081)` → **Waiting for Review**, Submission ID `d6872b80-4ac6-4c82-9beb-e85135c32f87`, Submitted By Alp Reşat Çapa (ASC → Distribution → App Review ekran görüntüsünden OKUNDU). Gönderim, kesimden (11:06 UTC derleme) ~3,5 sa sonra. Play ayrı satırda ↓.
- 🤖 **Play GÖNDERİLDİ — 16 Ara 2026 14:56 (Console, TSİ):** Production · **1.2.0 (1081) · Start full rollout** · **Submission ID 32** · **In review** (Console → Submission 32 ekran görüntüsünden OKUNDU; **Console paketi "1.2.0 (1081)" diye gösteriyor → versionCode Console'dan doğrulandı**). `.aab` = `mobile-latest` 11:06:59 UTC (65.914.933 bayt); manifest ayrıca indirilip okunmadı. Sürüm notu iOS ile AYNI metin (kullanıcı bildirdi). **SÜRÜM SENKRONU sağlandı:** iki mağazada da 1.2.0 (1081), gönderim farkı 6 dk (iOS 14:50 · Play 14:56). Yayın bekleniyor. → ✅ **Play YAYINDA — 16 Ara 2026 15:25 (Console, TSİ):** Submission 32 · Status **Published** · On Dec 16, 2026, 3:25 PM (Console ekran görüntüsünden OKUNDU, 15:40); gönderimden **29 dk** (14:56 → 15:25). iOS hâlâ Waiting for Review.
- 🤖 **Play → sahada DOĞRULANDI — 16 Ara 2026 ~15:45 TSİ (kullanıcı fotoğrafı):** Android cihaz Play'den 1.2.0'a güncellendi; Setup teşhis satırı `Derleme 8db2ca9 · 16.12 10:58 · Sürüm 1.2.0 · sunucu bağlı · depo ok` (sha kesim commit'iyle EŞLEŞİYOR; derleme saati satırı CI derleme başlangıcı, `.aab` yükleme saati 11:06 UTC ile çelişmez). Ana sayfada Hamle Avı 'Kelimeki oyna' altında, 'YENİ' yalnız Kelime Avı + Harf Ağı'nda. `.aab` manifesti okunmadı — **gerek görülmedi (kullanıcı kararı, 16 Ara 2026)**; Console versionCode 1081 + cihaz sürüm/sha yeterli sayıldı.
- 🍎 **iOS YAYINDA — 16 Ara 2026 21:13 (ASC saati = TSİ):** `1.2.0` → **Ready for Distribution** (ASC → History ekran görüntüsünden OKUNDU, 21:24). Çizgi: Prepare for Submission 14:47 → Ready for Review 14:49 → Waiting for Review 14:50 → **In Review 20:02** → **Pending Developer Release 21:05** (Apple onayı) → Processing 21:13 → **Ready for Distribution 21:13** (destek@, elle `Release This Version`). Gönderimden onaya **6 sa 15 dk** (bekleme 5 sa 12 dk + inceleme 1 sa 3 dk); onaydan yayına **8 dk**. Play 15:25'te yayındaydı → **iki mağazada 1.2.0 (1081) YAYINDA**, iOS Play'den ~5 sa 48 dk sonra. ⚠ Onay e-postayla geldi, ASC sürüm sayfası bir süre hâlâ `In Review` gösterdi (1.1.0'daki gibi) → bir sonraki sürümde Auto release (ROADMAP satırı). **Cihaz (iPhone, 16 Ara 21:33 TSİ, kullanıcı fotoğrafı):** teşhis satırı `Derleme 8db2ca9 · 16.12 11:25 · Sürüm 1.2.0 · sunucu bağlı · depo ok`, sha EŞLEŞİYOR; ana sayfa Android'le aynı (YENİ yalnız Kelime Avı + Harf Ağı). ✅ **KANITLANDI — madde KAPALI (kullanıcı kararı, 16 Ara 2026).** Not: fotoğraf kaynağı (App Store mu TestFlight mı) göstermez, build 1081 ikisinde de aynı; kapanış kullanıcının kararıdır.
- **What's New / Play sürüm notu (`tr-TR`, 360/500, iki mağazada AYNI metin; AS-BUILT — kullanıcı 16 Ara 2026'da girdiğini bildirdi, ajanın taslağıyla AYNI; Promotional Text de girildi, `console-formlari.md`):**
```
• Yeni mini oyun: Harf Ağı! 4×4 ya da 5×5 harf tahtasında komşu harfleri birleştirip 5 dakikada olabildiğince çok kelime bul.
• Hamle Avı artık ana sayfada "Kelimeki oyna" bölümünde.
• "Son Oynananlar" sekmesi "Bitenler" oldu.
• "← Geri" yazısına dokunarak da ana sayfaya dönebilirsin.
• Yardım'a rafta kalan joker kuralı eklendi.
• Küçük görünüm düzeltmeleri.
```

## 1.1.9 — KESİM (14 Aralık 2026)

**Kesim:** `00b1aae` (PR **#1047**, squash) — #1019 (Hamle Avı port ikizi) · #1034 (`move_5` istemci) · #1042 (`kelime_avi` istemci + gizlilik (11)) · #1040 (Kelime Avı mobil port) · Setup ana sayfa mobil ikizi (#55) · YZ seviye metinleri tek dalda. `appVersion`/`pubspec` **1.1.9+1** (1.1.8 Apple'da onaylı olduğundan numara yükseltildi). Dört kaynak PR "#1047 içinde" notuyla kapatıldı.
- **Merge öncesi (ölçüldü):** PR başı `5554c2d`, CI tamamen yeşil (Android APK ilk koşuda geçici Gradle ağ hatasıyla düştü, tek yeniden koşuda geçti); `main`'in 30 commit önünde, 0 geride; 52 dosya, 34'ü mobil. Kullanıcıya *"mobil derlemeyi tetikler → `mobile-latest` ezilir, TestFlight'a build gider"* uyarısı verildi, onay ("Et") sonrası merge.
- **Merge'in etkisi (ölçüldü, 14 Ara 07:33 UTC):** `main` koşusu **#1054 başarılı** (Android APK · Analiz + testler · Web Pages · iOS dört iş da yeşil). `mobile-latest` ezildi (`kelimeki.aab`/`.apk` 07:15 UTC, simülatör zip'i 07:25 UTC). iOS işinde "TestFlight'a yükle (imzalı .ipa)" adımı **başarılı** (iş 07:15:15 → 07:32:02 UTC). Build/versionCode = koşu numarası **1054** (kuraldan; `.aab` indirilip manifest OKUNMADI). Web: `kelimeki.com` canlı sha **`00b1aae`** (curl ile doğrulandı). CSV'ler güncellendi.
- ✅ **ASC/TestFlight'ta 1.1.9 (1054) GELDİ — 14 Ara 2026, kullanıcı bildirdi** (ekran görüntüsü/e-posta ajana verilmedi; saat ölçülmedi). Kullanıcı mağazalara yüklemeye başladı.
- 🍎 **iOS GÖNDERİLDİ — 14 Ara 2026 10:42 (ASC saati = TSİ):** `iOS App 1.1.9 (1054)` → **Waiting for Review**, Submission ID `a104fbd9-964b-4574-aefc-6de1266c1155`, Submitted By Alp Reşat Çapa (ASC → Distribution → App Review ekran görüntüsünden OKUNDU).
- 🤖 **Play GÖNDERİLDİ — 14 Ara 2026 10:47 (Console, TSİ):** Production · **1.1.9 (1054) · Start full rollout** · **Submission ID 31** · **In review** (Console → Submission 31 ekran görüntüsünden OKUNDU).
- ✅ **Play YAYINDA — 14 Ara 2026 11:15 (Console, TSİ):** Submission 31 → Status **Published** (Console → Submission 31 ekran görüntüsünden OKUNDU, 11:20); gönderimden 28 dk. **Apple henüz yayında DEĞİL** (kullanıcı: kuyruk 8-9 saat sürebiliyor) → SÜRÜM SENKRONU: iOS onayı gelince "Release This Version" AYNI GÜN yapılır.
- ✅ **iOS YAYINDA — 14 Ara 2026 21:57 (ASC saati = TSİ; ASC → History ekran görüntüsünden OKUNDU, 21:59):** Waiting for Review 10:42 → **In Review 21:19** → **Pending Developer Release 21:51** (Apple) → Processing for Distribution 21:57 → **Ready for Distribution 21:57** (`destek@`, kullanıcı elle yayınladı; kullanıcı: *"Apple yayında"*). Gönderimden onaya ~11 sa. **1.1.9 İKİ MAĞAZADA YAYINDA, AYNI GÜN** (Play 11:15 · iOS 21:57; SÜRÜM SENKRONU sağlandı). ⚠ App Store sayfasındaki "TestFlight version … installed" kutusu YAYIN kanıtı değil; gösterge "What's New"in sürüm numarası. **Tetiklenenler:** ROADMAP #56 (Kelime Avı ölçüm + admin kartı) ŞİMDİ başlayabilir (tetik: iOS 1.1.9 yayında); sonraki sürüm 1.2.0, ilk mobil merge sürümü 1.2.0'a yükseltir.
- **What's New (iki mağazada, kullanıcı girdi VE DOĞRULADI — 14 Ara 2026; ekran görüntüsü yok, kullanıcının sözü):** ajanın taslağıyla AYNI (taslak: Kelime Avı · yenilenen ana sayfa · Hamle Avı doğru hamle görünümü · YZ seviye metinleri · küçük düzeltmeler). **Promotional Text (155/170, App Store; kullanıcı girdi VE DOĞRULADI, ajanın önerisiyle aynı):** `Yeni: Kelime Avı! 5 harfli kelimeyi 6 hamlede bul. Hamle Avı'nda en iyi hamleyi yakala. Türkçe için sıfırdan tasarlanmış kelime oyunu. Ücretsiz, reklamsız.` (`console-formlari.md`'ye de işlendi). **Sonradan (14 Ara 2026, kullanıcı ASC'de güncelledi, 167/170): sonuna `, çevrimdışı` eklendi** → `…kelime oyunu. Ücretsiz, reklamsız, çevrimdışı.`
- 📝 **1.2.0 adayı: taslak PR #1052 `[Sonraki sürüm]` (14 Ara 2026, kullanıcı kararı: *"acil değil, 1.2.0'a taslak olarak ekle"*)** — 1.1.9 cihaz bildirimleri: (1) Setup alt ekran başlığı ("YAPAY ZEKAYA KARŞI" / "ARKADAŞINLA CANLI") iPhone'da 2-3 satıra/kelime ortasından bölünüyordu (`Flexible` metin 1/3 pay alıyordu); (2) "← Geri" YAZISINA dokunmak çalışmıyordu, yalnızca logo çalışıyordu (etiket dokunma kutusunun dışına taşıyordu). Her ikisi 1.1.9'da iki mağazada bu hâliyle yayında KALIR; hotfix yok. (3) **Ana sayfa ayırıcı başlıkları** ("KELİMEKİ OYNA" / "YA DA BİR MİNİ OYUN DENE") kalın + Kelimeki mavisi (`kAccent`) — **web yarısı 14 Ara 2026'da YAYINA ÇIKTI** (PR #1053, squash `a431302`; GitHub'da Production dağıtımı `success`. `curl` ile sha okuması Vercel bot kontrolüne takıldı, tarayıcıda görsel doğrulama kullanıcıda). Mobil ikizi kullanıcı kararıyla (*"Web'i yayına al, mobili 1.2.0'a ekle"*) #1052'ye eklendi; başlığı güncellendi, `setup_subscreen_title_test.dart` kilitler, tam takım 1398/1398. ⚠ Yayındaki 1.1.9 mobilde bu başlıklar eski renkte; 1.2.0'a kadar web ↔ mobil renk ayrışması BİLİNÇLİ. Taslak kalır, kesim gününde merge + sürüm 1.2.0'a yükseltilir. Cihazda: `TESTING.md` §42.
- 📝 **1.2.0 adayı: Yardım → Joker Taşı bölümüne rafta kalan joker −10 uyarısı (15 Ara 2026, kullanıcı isteği)** — kural 24 Kas'tan beri canlıydı, yardım metni 'Oyunun Sonu'nda vardı ama Joker bölümünde yoktu. Web `HelpModal.tsx` + port `help_modal.dart` AYNI metin; `help_text_parity_test` + `help_modal_test` geçti. Yalnızca metin, kural/motor değişmedi.
- 📝 **1.2.0 adayı: Harf Ağı sonuç ölçümü — port ikizi (15 Ara 2026, kullanıcı: *"Kelime Avı kalıbıyla yap"*)** — `harf_agi_api.dart` + `HarfAgiScreen` bağlama (`harf_agi_events`, anonim; tur başına bir satır: süre/BİTİR/ÇIKIŞ). Web + sunucu + admin kartı + Gizlilik §6 (13) #1062'de; **ikisi AYNI sürümde çıkmak zorunda** (metin yazılan veriyi anlatıyor). #1058'e (Harf Ağı portu) bağlı.
- 🔢 **Sonraki sürüm numarası = 1.2.0 (14 Ara 2026, kullanıcı kararı: *"1.2.0 olsun"*).** Gerekçe: geçmişte 1.0.9'dan sonra 1.0.10 değil 1.1.0 gelmiş (tek haneli artış örüntüsü); 1.1.10 da teknik olarak geçerliydi. **Kural:** 1.1.9 iki mağazada yayına çıktıktan sonra `main`'e giren İLK mobil iş `appVersion` + `pubspec`'i **1.2.0**'a yükseltir (birlikte). İlk aday: `claude/setup-baslik-tek-satir` (Setup alt ekran başlığı tek satır, 1.1.9 cihaz bildirimi); sürüm yükseltmesi o dalda YOK, kesim gününde yapılır.
- 👀 **Puan isteği (ROADMAP #42) izleniyor — 14 Ara 2026, kullanıcı kararı: *"Şimdilik bekleyelim, hiç çıkmazsa bakarız o zaman."*** iOS TestFlight'ta pencere çıkmadı; bildiğim kadarıyla `requestReview` TestFlight'ta pencere göstermez (Apple dokümanı ELLE doğrulanmadı), yani bu bir hata kanıtı değil. Doğrulama: 1.1.9 mağazadan kurulu cihazda (yeni kurulum → 1. oyunu kazan → 2. oyna → 3. oyunu kazan, kutlamasız). **Hiç çıkmazsa:** Setup teşhis satırına puan sayaçları (biten oyun/istek sayısı) eklenir (sonraki tren) ve `TESTING.md` §36'daki "TestFlight'ta pencere çıkar" notu düzeltilir.
- ⏳ **BEKLEYEN:** iOS onay/yayın saati · Play yayın saati (Published) · **iki mağaza AYNI GÜN yayına** · cihazda `TESTING.md` §1.8/§41 + `testing-olcum.md` §36/§37 (koşulduğu bildirilmedi).
- **BEKLEYEN:** cihazda `mobile/TESTING.md` §1.8 + §41 ve `testing-olcum.md` §36/§37 (kullanıcı). Sürüm kapandı (iki mağaza yayında).

## 1.1.8 — KESİM (7 Aralık 2026)

**Kesim:** `43d5817` (PR **#1008**, squash) — dört `[Sonraki sürüm]` taslağın TEK dalda birleşimi (1.1.7'deki #990 deseni): #1000 (başkasının skor kartında oyun geçmişi, port) · #1003 (Hamle Avı çözülen sayacı + Gizlilik) · #1005 (misafire kayıt çağrısı, üyelik kutusu, oynat üçgeni) · #1008 (Hamle Avı çökme düzeltmesi + "Hepsini çözdün" kuralı) + `appVersion`/`pubspec` **1.1.8**. #1000/#1003/#1005 içerik burada olduğu için KAPATILDI. Kullanıcı kararı: kesim 7 Aralık Pazartesi; cihaz turu "yapıldı" sayıldı, "yeşilse merge et".
- **Doğrulama (birleşik dalda):** `flutter test` 1339/1339, `npm run lint` + `verify-hamle-avi` + `verify-tutorial-script` yeşil; PR'ın dört CI işi (Analiz + testler, Android APK, iOS imzasız, Bütçe) yeşil.
- **Numara çakışması çözüldü:** #1000 ve #1005 ikisi de "Parça 262 / TESTING §38" almıştı → #1000'inki **Parça 266 / `mobile/TESTING.md` §40** oldu (§38 = misafire çağrı, §39 = çözülen sayacı).
- **`main` koşusu #1029 (ölçüldü):** 1. deneme: Android APK ✅, Analiz ✅, **iOS ❌** (`xcodebuild -showBuildSettings timed out after 4 retries`; TestFlight yüklemesi HİÇ başlamadı, numara yanmadı), **Web (Pages) ❌** (`0 artefakt`). Yalnızca başarısız işler yeniden çalıştırıldı: **iOS ✅ — TestFlight'a yüklendi (08:45:43 → 08:47:40 UTC, `Successfully uploaded the new binary to App Store Connect`)**; Pages yine ❌ (`Multiple artifacts named "github-pages"` — 1.1.7'deki AYNI bilinen tuzak, aynı koşuda yeniden deneme işe yaramaz).
- ⚠ **Pages test ortamı 1.1.8'i göstermiyor:** etki yalnızca `alpcapa.github.io/kelimeki`; mağazalar/üretim etkilenmiyor. Düzelir: `main`'e bir sonraki mobil push'ta.
- **`mobile-latest` ezildi** (paket = `43d5817`, versionCode **1029**; `.aab` indirilip DOĞRULANMADI).
- **Web (kelimeki.com):** `src/` değişti, Vercel derlemesi beklenir; canlı sha **doğrulanmadı** (`curl` 403 verdi).
- 📧 **ASC'de build 1029 GÖRÜLDÜ (7 Ara 11:48, Apple e-postası, ekran görüntüsünden OKUNDU):** *"delivery was successful"* + yalnızca ITMS-90725 (iOS 26.5 SDK uyarısı = ROADMAP #50, Nisan 2027). TestFlight'a güncelleme geldi, kullanıcı cihazda sürümü DOĞRULADI (teşhis satırı 1.1.8). Cihaz turu bulgusu bildirilmedi.
- 🍎 **iOS GÖNDERİLDİ — 7 Ara 2026 11:55 (ASC saati = TSİ):** `iOS App 1.1.8 (1029)` → **Waiting for Review**, Submission ID `f75cf24c-00a1-4830-a244-8dfd426a2c42`, Submitted By Alp Reşat Çapa (ASC → Distribution → App Review ekran görüntüsünden OKUNDU). Aynı gün kesim → gönderim. What's New girildi (metin aşağıda, AS-BUILT).
- 🤖 **Play GÖNDERİLDİ — 7 Ara 2026 12:02 (Console, TSİ):** Production · **1.1.8 (1029) · Start full rollout** · **Submission ID 30** · **In review** (Console → Submission 30 ekran görüntüsünden OKUNDU; **Console paketi "1.1.8 (1029)" diye gösteriyor → versionCode Console'dan doğrulandı**). `.aab` = `mobile-latest` 08:17 UTC (65.513.554 bayt). Manifest ayrıca indirilip okunmadı. Play sürüm notu girildi (metin aşağıda, AS-BUILT).
- **What's New / Play sürüm notu (`tr-TR`, iki mağazada AYNI metin, AS-BUILT — kullanıcı 7 Ara 2026'da girildiğini bildirdi, metin ajanın taslağıyla AYNI):**
```
• Hamle Avı'nda çözdüğün bulmacalar artık sayılıyor; çözemediklerin sonra tekrar karşına çıkıyor.
• "Hepsini çözdün!" yalnızca bütün bulmacaları gerçekten çözünce görünüyor.
• Hamle Avı'nda bazı Android cihazlarda görülen çökme giderildi.
• Bir oyuncunun skor kartından oyun geçmişine bakabilirsin.
• Misafir oyunculara kayıt daveti ve üyelik kutusu eklendi.
• Küçük görünüm düzeltmeleri.
```
- ✅ **Play YAYINDA — 7 Ara 2026 12:31 TSİ (Console → Submission 30 ekran görüntüsünden OKUNDU, 12:43):** Status **Published**; gönderimden 29 dk.
- ✅ **iOS YAYINDA — 7 Ara 2026 23:41 (ASC saati = TSİ; ASC → History ekran görüntüsünden OKUNDU, 23:42):** Waiting for Review 11:55 → **In Review 21:48** → **Pending Developer Release 22:59** (Apple) → Processing for Distribution 23:41 → **Ready for Distribution 23:41** (`destek@`, kullanıcı elle yayınladı). Gönderimden onaya ~11 sa. **1.1.8 İKİ MAĞAZADA YAYINDA, AYNI GÜN** (Play 12:31 · iOS 23:41; SÜRÜM SENKRONU sağlandı). Apple'ın "review completed" e-postası 22:10'da gelmişti; ASC'nin sol listesi ve sürüm sayfası saatlerce "In Review" gösterdi (durum etiketi gecikmesi — kullanıcı tarayıcı yenilemeyle çözemedi, sonunda "Release This Version" düştü). ⚠ **Tuzak:** App Store sayfasındaki "TestFlight version 1.1.8 is installed" kutusu YAYIN kanıtı DEĞİL; yayın göstergesi "What's New"in sürüm numarası.
- ⚠ **Apple 1.1.8'i ONAYLADI → o numaraya yeni build alınmaz (`90186`):** `main`'e giren İLK mobil iş sürümü **1.1.9**'a yükseltmeli (`appVersion` + `pubspec` birlikte).
- **BEKLEYEN:** yok (sürüm kapandı). Sıradaki tren kesimi: kullanıcı belirler. Kural (SÜRÜM SENKRONU): iki mağaza aynı gün yayına.
- **Bulgu bildirilmedi:** TestFlight turu temiz mi, yoksa bulgu 1.1.9'a mı — kullanıcıdan netleşecek.

## 1.1.7 — KESİM (26 Kasım 2026)

**Kesim:** `8a76826` (PR **#990**, squash) — on bir `[Sonraki sürüm]` taslağın TEK dalda birleşimi: #979 (CI'da Flutter 3.50.0'a sabit) · #977 (Gradle 9.3.1) · #980 (Gradle 9.5.0 + AGP 9.3.1) · #968 ("Kime karşı" sekmesi ARKADAŞ) · #970 (`HandshakeException` ağ hatası) · #973 (Beyin Ligi rütbe mührü) · #976 (Rastgele oyun boş şeridi) · #978 (uygulama içi puan isteği) · #955 (çevrimdışı kırmızı + 1.1.6 TestFlight turu bulguları) · #983 (oyun sonunda rafta kalan joker −10; web + port + SQL) · #986 (son-raf joker balonu). Eski ön-birleşik #982 yerine geçti; taslakların hepsi "#990'a alındı" notuyla kapatıldı, dalları silindi. `appVersion`/`pubspec` **1.1.7+1**. Çakışmalar yalnızca `ROADMAP.md` / `mobile/docs/parca-log.md` / `mobile/TESTING.md`'deydi (iki taraf da korundu); kod çakışması YOK. Parça numaraları: 257 · 258 · 259 (Beyin Ligi, #973'ün kendi "257"si çakıştığı için çevrildi) · 260 · 261.
- **Doğrulama:** Dart core 6926 kontrol 0 hata; tam `flutter test` 1331/1331; `dart analyze` hata/uyarı 0; golden vector'lar yeniden üretildi, fark yok; PR #990'ın beş CI işi yeşil.
- **TestFlight (ölçüldü):** `main` koşusu **#1020**'de iOS işinin "TestFlight'a yükle (imzalı .ipa)" adımı **başarılı** (06:01:54 → 06:08:15 UTC; 09:08 TSİ). `90186` ÇIKMADI (sürüm yükseltmesi doğruydu). Build numarası = koşu numarası kuralı gereği **1020**; ASC'de HENÜZ okunmadı. iOS imzasız derleme, Android APK + `.aab`, Analiz + testler aynı koşuda yeşil.
- **Merge'in etkisi:** `mobile-latest` ezildi (şimdiki paket = `8a76826`, versionCode **1020**). Web aynı anda yayına çıktı: `kelimeki.com` canlı sha `8a76826`.
- **SQL (#983) canlıya uygulandı:** `joker_end_penalty`; iki fonksiyonda (`submit_move`, `check_turn_timeout`) yeni ifade tam birer kez. `list_migrations`'ta aynı adla iki satır: `20261124120000` (repo dosyasıyla eşleşen) ve `20261126054252` (MCP'den uyguladığım); idempotent, zararsız; fazladan `20261126054252` satırı kullanıcı isteğiyle 26 Kas 2026'da SİLİNDİ (yalnızca `20261124120000` kaldı; iki fonksiyon hâlâ yeni ifadeyi taşıyor — doğrulandı).
- ⚠ **Pages test ortamı 1.1.7'yi göstermiyor:** koşu #1020'de "Web (GitHub Pages)" işi `deploy-pages`'te düştü ("0 artefakt" — artefakt yüklenmişti); yeniden deneme aynı koşuya ikinci bir `github-pages` artefaktı yükleyip "birden çok artefakt" hatası verdi. Etki yalnızca `alpcapa.github.io/kelimeki`. Düzelir: `main`'e bir sonraki mobil push'ta.
- 🍎 **iOS GÖNDERİLDİ — 26 Kas 2026 09:19 (ASC saati = TSİ):** `iOS App 1.1.7 (1020)` → **Waiting for Review**, Submission ID `4b58d8e5-a91d-4920-a575-c6120e6dd766`, Submitted By Alp Reşat Çapa (ASC → Distribution → App Review ekran görüntüsünden OKUNDU). **Build 1020 ASC'de ilk kez okundu** (koşu #1020 = `8a76826`). Gönderim TestFlight cihaz turundan ÖNCE yapıldı (aynı gün kesim → gönderim, 1.1.6'daki gibi). ⚠ What's New/Promotional Text'in ASC'ye ne girildiği ekran görüntüsünden okunamıyor; girilen metin bildirilince buraya AS-BUILT yazılır.
- 🤖 **Play GÖNDERİLDİ — 26 Kas 2026 09:31 (Console, TSİ):** Production · **1.1.7 (1020) · Start full rollout** · **Submission ID 29** · **In review** → ✅ **PUBLISHED 26 Kas 2026 09:59 TSİ** (gönderimden 28 dk; 10:17 TSİ ekran görüntüsünden OKUNDU) (Console → Submission activity + Submission 29 ayrıntı ekran görüntülerinden OKUNDU; **Console paketi "1.1.7 (1020)" diye gösteriyor → versionCode Console'dan da doğrulandı**; öncekiler: 28 = 1.1.6 Published). `.aab` = `mobile-latest` 05:51 UTC derlemesi; indirilip manifest'i okundu: versionCode **1020**, versionName **1.1.7**, paket `com.kelimeki.kelimeki`, SHA-256 `925a4c481bc60546a5e88fd763d313585125a00dfbde6c079e00e06484ecf7e7`, 65.512.600 bayt, UPLOAD imzalı. iPad'de Safari dosyayı `kelimeki.aab 2` diye kaydetti (uzantı `.aab 2` sayıldı, Play seçtirmedi) → `kelimeki 24.aab` olarak yeniden adlandırıldı. ⚠ Girilen Play sürüm notu ekran görüntülerinde YOK.
- 🟡 **Cihaz doğrulaması (KISMİ, kullanıcı bildirdi 26 Kas 2026, iPhone TestFlight):** son-raf joker balonu (#986) ✅ **çıktı, metin doğru, ~7 sn kaldı.** ⚠ **Joker −10 bitiş ekranı SINANMADI:** kullanıcı oyunu kendisi bitirdi, kural rafta jokerle oyunu RAKİP bitirince işler (`TESTING.md` §37 ilk iki madde açık). Beyin Ligi mührü, çevrimdışı kırmızı, Skor Kartı hızı vb. henüz bildirilmedi (`mobile/TESTING.md` §36-37).
- 🍎 ✅ **iOS YAYINDA — 26 Kas 2026 20:58 (ASC saati = TSİ; History ekran görüntüsünden OKUNDU):** Prepare for Submission 09:16 → Ready for Review 09:19 → Waiting for Review 09:19 → **In Review 20:10** → **Pending Developer Release 20:57 (Apple onayı)** → Processing for Distribution 20:58 → **Ready for Distribution 20:58** (kullanıcı `Release This Version`'a bastı, `destek@`; onaydan yayına 1 dk). Kuyruk 10 sa 51 dk, inceleme 47 dk. **Red/Resolution Center YOK.** **İKİ MAĞAZADA YAYINDA** (Play 26 Kas 09:59, iOS 26 Kas 20:58 — aynı gün, 11 sa fark; kabul edilmiş durum).
- ⚠ **Sonuç:** Apple 1.1.7'yi ONAYLADI → o numaraya yeni build alınmaz (`90186`): `main`'e giren İLK mobil iş (1.1.8) `appVersion` + `pubspec`i **1.1.8**'e yükseltmeli. Mobil merge yasağı (iki mağaza ayrışır) KALKTI; treni yine de kesim gününe kadar taslak PR.
- **Sıradaki (kullanıcıda):** TestFlight cihaz turu (joker −10: rakibin bitirdiği YZ oyunu gerek; puan isteği: 3. oyunu kazanınca, yalnızca mağazadan kurulu pakette; Beyin Ligi mührü; çevrimdışı kırmızı — `mobile/TESTING.md` §36-37). Bu artık YAYINDAKİ paketin doğrulaması: sürümü bekletmez, bulgu → 1.1.8.

## 1.1.6 — KESİM (9 Kasım 2026)

**Kesim:** `24e0101` (PR **#952**, squash) — dokuz `[Sonraki sürüm]` taslağın TEK dalda birleşimi: #913 (522 yeniden deneme) · #915 (iPad modal klavye) · #917 (çevrimdışı boş durumlar) · #924 (Hamle Avı portu + Gizlilik/Yardım ikizi) · #932 (Canlı taslak kalıcılığı, şema v5) · #938 (teşhis satırından sözlük sayısı) · #940 (Setup logo + Yardım) · #943 (← Çıkış) · #951 (sözlük "çıtır"). `appVersion`/`pubspec` **1.1.6+1**. Dokuz taslak "#952'ye alındı" notuyla kapatıldı (tek tek merge yerine birleşik PR: çakışmalar bir kez çözüldü). Parça numaraları yeniden numaralandı: 252 (#913) · 253 (#915) · 254 (#917) · 255 (#932) · 256 (#924).
- **Doğrulama:** Dart core 6920 kontrol 0 hata; tam `flutter test` 1320/1320 (kesim öncesi bir test eşiği düzeltildi: Hamle Avı düğmesi yüksekliği kesir toleransı); PR'ın dokuz CI kontrolü (Android APK, iOS imzasız, Analiz + testler, test, parite…) yeşil.
- **Merge'in etkisi:** `mobile-latest` ezildi, TestFlight'a yeni build gitti; web'e aynı anda gizlilik metni ("Son güncelleme: 9 Kasım 2026", kullanıcı kararı: *"gizlilik metni bugün çıksın"*) + Detaylı Kurallar'daki Hamle Avı bölümü çıktı (canlı sha `24e0101` doğrulandı).
- **TestFlight turu (1.1.6, 9 Kasım, kullanıcı): temiz**, dört bulgu — hiçbiri sürümü bekletmedi (*"hiçbiri versiyonu değiştirmek için acil değil"*): (1) iPad Giriş penceresinde **e-posta** yazarken titreme sürüyor, şifrede yok · (2) uçak modunda Skor Kartı 7-8 sn "Yükleniyor…" · (3) Arkadaşlar → Tüm oyuncular çevrimdışıyken "Başka oyuncu yok" · (4) "İnternet bağlantısı yok" kırmızı olmalı. → **1.1.7**: web ikizi #954 (hemen yayına), port taslak **#955** (Parça 257).
- **Sıradaki (kullanıcıda):** ASC'de 1.1.6 sürümünü aç + build iliştir · keywords `internetsiz` · Support/Marketing URL → `https://www.kelimeki.com` · aşağıdaki What's New/Promotional text · Play'e `.aab` 1002. (iOS gönderimi yapıldı, aşağı bkz.)
- **Promotional Text (149/170, kullanıcı ONAYLADI 9 Kas 2026; sürüm yayınlamadan da değiştirilebilir):**
```
Yeni: Hamle Avı! 3 dakikada en iyi hamleyi bul, serini büyüt. Türkçe için sıfırdan tasarlanmış kelime oyunu. Ücretsiz, reklamsız, çevrimdışı oynanır.
```
- **What's New / Play sürüm notu (`tr-TR`, 436/500, iki mağazada AYNI metin, kullanıcı ONAYLADI 9 Kas 2026):**
```
• Yeni: Hamle Avı! 3 dakikada tahtadaki en iyi hamleyi bul, serini ve rekorunu büyüt.
• Canlı oyunda sıra rakipteyken denediğin hamle, rakip oynayınca ya da ekrandan çıkıp girince kaybolmuyor.
• Çevrimdışıyken Skor Kartı, Arkadaşlar ve Canlı davet artık "İnternet bağlantısı yok" diyor.
• iPad'de klavye açıkken pencere üstte duruyor.
• Ana ekranda logo sol üstte, Yardım en altta.
• Oyun ekranında "← Çıkış".
• Sözlüğe "çıtır" eklendi.
```
  ⚠ iPad maddesi bilerek yalnızca "pencere üstte duruyor" diyor: e-postadaki titreme 1.1.7'de (#955) ve cihazda doğrulanmadı. **ASC'ye AYNEN girildi (AS-BUILT, kullanıcı doğruladı 9 Kas 2026); Play'e girişi henüz kaydedilmedi.**
- 🍎 **iOS GÖNDERİLDİ — 9 Kas 2026 16:13 (ASC saati = TSİ):** `iOS App 1.1.6 (1002)` → **Waiting for Review**, Submission ID `6c220305-9901-45c9-bae3-23df08ad5c0b`, Submitted By Alp Reşat Çapa (ASC → Distribution → App Review ekran görüntüsünden OKUNDU). Aynı gün kesim → TestFlight turu → gönderim (tren takvimindeki Perşembe beklenmedi). **Build 1002** = koşu numarası. ASC'ye girilen What's New/Promotional Text yukarıdaki metinle AYNI (kullanıcı doğruladı, 9 Kas 2026) ve build 1002 kesim commit'i `24e0101`den (kullanıcı doğruladı; ben ekran görüntüsünde sha'yı görmedim).
- ⚠ **Sonuç:** Apple 1.1.6'yı ONAYLADI (10 Kas 01:19) → o numaraya yeni build alınmaz (`90186`): `main`'e giren İLK mobil iş (#955, 1.1.7) `appVersion` + `pubspec`i **1.1.7**'ye yükseltmeli. #955 hâlâ taslak, kesim 16 Kasım.
- ⚠ **1.1.7 KESİM TARİHİ KAYABİLİR — 30 KASIM (11 Kas 2026, kullanıcı):** *"25 Kasım'a kadar yurtdışında olacağımdan 1.1.7 kesim tarihi 30 Kasım'a kayabilir. Acil duruma göre bakılacak."* Yani **16 Kasım ve 23 Kasım kesimleri YOK** (19 Ekim'deki "26 Ekim treni yok" kararıyla aynı sebep: gönderim kullanıcının erişimine bağlı); **bir sonraki kesim adayı Pazartesi 30 Kasım** (tahmini, gün gelince kullanıcıyla netleşir). O güne kadar: **#955 ve `mobile/` dokunan her iş taslak PR olarak BEKLER, `main`'e mobil merge YOK** (Apple 1.1.6'yı onayladı → yeni build `90186` verir; ayrıca merge `mobile-latest`'i ezer ve TestFlight'a build gönderir). **İstisna = ACİL durum:** kullanıcı "acil" derse ya da ajan canlıda sürümü bekletmeyecek bir hata görürse kullanıcıya SORULUR, kendi başına kesim yapılmaz (acil tanımı yukarıdaki "SÜRÜM TRENİ" bölümünde). Web/sunucu işleri bu kararın DIŞINDA, hemen gider.

- 🤖 **Play GÖNDERİLDİ — 9 Kas 2026 16:24 (Console, TSİ):** Production · `1.1.6 (1002)` · Start full rollout · **Submission ID 28** (Console → Submission activity ekran görüntüsünden OKUNDU; *Changes submitted Nov 09, 2026, 4:24 PM*, Source Play Console) → ✅ **PUBLISHED 9 Kas 2026 17:40 TSİ** (*Published On Nov 09, 2026, 5:40 PM*, 17:57 ekran görüntüsü; gönderim 16:24 → yayın 76 dk). `.aab` = `mobile-latest` 10:37 UTC derlemesi; indirilip manifest'i doğrulandı (versionCode **1002**, versionName **1.1.6**, SHA-256 `89a2cdf6701486008663259c7d711216dfdacb56cac3cefea56face13aec3568`, 65.703.244 bayt). **Play'de 1.1.6 YAYINDA (9 Kas 17:40); iOS 1.1.6 de YAYINDA — 🍎 ✅ 10 Kas 2026 08:28 (ASC saati; History ekran görüntüsünden OKUNDU):** Prepare for Submission 9 Kas 16:10 → Waiting for Review 16:13 → In Review 10 Kas 00:49 → Pending Developer Release 01:19 (Apple onayı; inceleme 30 dk, kuyruk 8 sa 36 dk) → Processing for Distribution 08:28 → **Ready for Distribution 08:28** (kullanıcı elle yayınladı, `destek@`). **İKİ MAĞAZADA YAYINDA** (iOS 10 Kas 08:28, Play 9 Kas 17:40). ⚠ **Sonuç:** App Store 1.1.6'yı ONAYLADI → o numaraya yeni build alınmaz (`90186`); `main`'e giren İLK mobil iş (#955, 1.1.7) `appVersion` + `pubspec`i 1.1.7'ye yükseltmeli.

## 1.1.5 — KESİM (2 Kasım 2026)

**Merge sırası (kullanıcı: *"Evet, kesimi yap"*):** #905 (doküman) → #903 (sözlük mobil varlıkları) → #898 (522 yeniden deneme) → #907 (kayıt takma isim) → #909 (Rastgele boş durum) → #884 (gölge önbelleği) → #889 (taslak taş geri alma + taş taşıma + uçak modunda profil) → #886 (Kolay YZ) → bu PR (sürüm `1.1.5+1`). Her PR'dan önce `main` dala birleştirildi (merge commit); çakışmalar yalnızca `ROADMAP.md` ve `parca-log.md`de ekleme-ekleme türündeydi, iki taraf da tutuldu.

- **Kuru koşu (merge ÖNCESİ, dokuz dalın yerel birleşimi):** `flutter test` 1281/1281, `npm run lint`, `verify-edge-engine-parity`, `verify-sql-engine-parity`, `verify-error-messages` yeşil; Dart core TEK hata verdi → aşağıdaki golden.
- **Golden çakışması (kod değil, veri):** #886'nın `reducer_ai2_kolay.json`u eski sözlükle üretilmişti, #903 `words_tr.txt`yi değiştirdi (63.971 kelime) → YZ farklı hamle buldu. #903'ten SONRA #886'da `npm run generate-golden-vectors` koşuldu, yalnızca bu dosya değişti, Dart core 6897/6897.
- **Parça numarası çakışması:** üç dal ayrı ayrı "Parça 248" almıştı → tarih sırasıyla 248 (gölge, 20 Eki) · 249 (uçak modu profil, 23 Eki, değişmedi) · **250** (taş taşıma, 23 Eki) · **251** (522, 28 Eki); ROADMAP + `telemetry.md` atıfları düzeltildi.
- **`play-ai-turn` yeniden YÜKLENMEDİ (bilinçli):** canlı v10 ile repo karşılaştırıldı (`get_edge_function`), tek davranış farkı `AI_LEVEL_TOP_N.kolay`/`AI_LEVEL_SEARCH.kolay`; fonksiyon seviye parametresi almıyor (Canlı oyun seviyesiz → hep Normal), yani fark canlıda ölü kod. Yükleme yalnızca 56 KB'ı MCP'ye elle aktararak mümkün (CLI yok) ve yazım hatası riski getirisinden büyük. Bir sonraki davranış değiştiren `_game/` değişikliğinde birlikte gider.
- **Kesim derlemesi ✅ koşu #982** (`46b7570`, 2 Kas 13:09 UTC): TestFlight'a yükleme ✅ · `.aab` + `.apk` `mobile-latest`te · build/versionCode **982**. Ara koşular (#972-#980) birbirini iptal etti (beklenen).
- **TestFlight turu (982, 3 Kas, kullanıcı): 8/8 ✅.** Tek bulgu (madde 5): çevrimdışıyken Skor Kartı / Arkadaşlar / Canlı davet yanlış boş durum gösteriyordu → web #916 yayında, port #917 taslak (9 Kasım treni). Madde 6 (I/ı takma isim uyarısı) Türkçe harf kuralı gereği beklenen davranış.
- **What's New / Play sürüm notu (`tr-TR`, 459/500, iki mağazada AYNI metin):**
```
• Kolay seviyede yapay zeka artık daha kolay.
• Sözlüğe yeni yer adları: Trakya, Fırat, Kapadokya, Himalaya ve dahası.
• Uçak modunda uygulama hemen açılıyor; avatar ve Başlat beklemiyor.
• Kayıtta takma isim, gönderirken yeniden kontrol ediliyor.
• Tahtadaki taşı bir üst kareye taşımak onu rafa göndermiyor.
• Son taşı geri alınca eski "Oyna" uyarısı kalmıyor.
• Uygulamaya dönünce ekranda koyu gölge kalmıyor.
• Bağlantı kopmalarında sessiz yeniden deneme.
```
- **🍎 iOS GÖNDERİLDİ — 3 Kas 2026 13:02 (ASC saati):** `iOS App 1.1.5 (982)` → **Waiting for Review**, Submission ID `78fb4b95-914d-4991-97dd-a5e2b146ad16` (ASC ekran görüntüsünden OKUNDU). 🤖 **Play GÖNDERİLDİ — 3 Kas 2026 ~13:09:** Production · `1.1.5 (982)` · Start full rollout · Managed publishing KAPALI (onaylanınca kendiliğinden yayına girer) · Console: *Changes in review — Running quick checks, up to 14 minutes remaining* (ekran görüntüsünden OKUNDU). → **Submission ID 25 · In review** (13:23 ekran görüntüsü; *Changes submitted Nov 03, 2026, 1:09 PM*). → ✅ **PUBLISHED 3 Kas 2026 13:36 TSİ** (Submission 25 ekran görüntüsünden OKUNDU; gönderim 13:09 → yayın 27 dk). 🍎 → ✅ **iOS YAYINDA — 3 Kas 2026 23:55 (ASC saati; ekran görüntüsünden OKUNDU):** Waiting for Review 13:02 → In Review 23:26 → Pending Developer Release 23:28 (Apple) → Processing for Distribution → **Ready for Distribution 23:55** (kullanıcı elle yayınladı, `destek@`). Yani 1.1.5 İKİ MAĞAZADA YAYINDA. ⚠ **Sonuç:** App Store 1.1.5'i ONAYLADI → o numaraya yeni build alınmaz (`90186`); `main`'e giren İLK mobil iş sürümü 1.1.6'ya yükseltmeli (`appVersion` + `pubspec` birlikte).
- **Sırada:** TestFlight turu → ASC `+ Version` 1.1.5 + build 982 → Play'e `.aab` 982. Gönderim günü kullanıcı kararı (takvim Perşembe diyor; 1.1.4'te tur kesim günü yapılmıştı).

## 1.1.4 — HAZIRLIK (15 Ekim 2026; kesim 19 Ekim)

**15 Ekim:** yedi taslak PR'ın her birine `main` birleştirildi (merge commit, rebase/force YOK): #837 #842 #855 #859 (temiz), #850 (`random-opponent.md` §21 çakışması), #851 (#850'yi taşıyor), #862 (`funnel-v2.md`). Sürüm adı bu PR'da (`pubspec.yaml` + `env.dart` → `1.1.4+1`; `app_version_parity_test` yeşil). Merge ÖNCESİ kullanıcıya "mobil derlemeyi tetikler" uyarısı verilir; onay gelmeden merge yok.

- **§21 numara çakışması:** #850 "Şerit HEP görünür" bölümünü `random-opponent.md` §21 diye yazmıştı, `main` aynı numarayı `?rastgele=1` bölümüne vermişti (`send-random-reminder` ve ROADMAP o §21'e atıf yapıyor). Şerit bölümü **§22**'ye alındı; atıflar (`testing-rastgele.md`, `parca-log.md` Parça 242, ROADMAP F satırı) düzeltildi.
- **#876 (16 Eki):** base `claude/klig-benim-siram-gorunur` (web #875). #875 merge edilince GitHub #876'yı `main`e çevirir; kesim günü sıra: #850 → #851 → öteki → #876. `ROADMAP.md` 1.1.4 satırı #876'da.
- **#877 (18 Eki, Parça 246):** uçak modunda açılış hızı — çevrimdışıyken bulut senkronu ağa gitmiyor ("Devam Edenler" 20-30 sn gecikiyordu, kullanıcı uçakta ölçtü). Taslak, base `main`; kesim günü sıra: … → #876 → **#877** → #874 (sürüm). `parca-log.md` (Parça 246 → #876'nın 245'inden sonra) ve ROADMAP satırında ekleme-ekleme çakışması beklenir, iki tarafı tut. Cihaz kontrolü merge SONRASI TestFlight build'inde: `mobile/TESTING.md` §8 "Uçak modunda AÇILIŞ hızlı olmalı".
- **#850 ↔ #851 AYNI GÜN, önce #850.** #851 #850'nin commit'lerini taşıyor; #850 squash edilince #851 `main`e çevrilir.
- **Kuru koşu (7 dal + bu PR birleştirme sırası denemesi):** gerçek çakışma YALNIZCA ekleme-ekleme türünde: `mobile/docs/parca-log.md` (Parça 240/241/242/243 art arda eklenmiş — hepsi KORUNUR, sıra 240 → 243) ve `ROADMAP.md` 1.1.4 tablosu (#855 ile). Her merge'den sonra gelen ilk PR'a `main` yeniden birleştirilip bu iki dosyada iki tarafı da tut.
- **#862 gizlilik metnini değiştirir** (`LegalContent.tsx` + Dart kopyası): web ve port AYNI merge turunda gitmeli.
- **Kimlik notu:** `funnel-v2.md` #46-1'de 15 Ekim "19 Ekim'de kalsın" notu, kodun #862'de 13 Ekim'de yazıldığı bilgisiyle birlikte korundu.
- **19 Ekim — merge turu (PLAN; gerçekte kullanıcı kendisi merge etti, aşağıdaki 'GERÇEKLEŞEN' satırına bak):** #850 → #851 → #837 → #842 → #855 → #859 → #862 → #876 → #877 → #879 → #874 (en son). #851/#837/#842/#855/#859/#862/#876/#877/#879'da `main` önce dala birleştirildi (merge commit); çakışmalar yalnızca `parca-log.md` (iki taraf da tutuldu), ROADMAP tablosu ve gizlilik tarihi (tek: 18 Ekim). `main`'de gizlilik web↔port parite kırığı #879 ile kapandı. Bu merge `mobile-build.yml`'i tetikler: `mobile-latest` ezildi, TestFlight build'i CI'dan izlenecek; build numarası ve kayıt satırı (yukarıdaki kütük) build gelince güncellenir.

- **GERÇEKLEŞEN (19 Ekim 2026, 05:39–05:47 UTC):** kullanıcı 11 PR'ı planlanan sırayla kendisi squash-merge etti: #850 → #851 → #837 → #842 → #855 → #859 → #862 → #876 → #877 → #879 → #874 (`main` başı `bf550a3`). Mobil merge'lerin her biri `Mobil derleme` tetikledi; aynı iş akışı öncekini iptal ettiğinden ilk koşular `cancelled`, SON koşu (39206404237, `bf550a3`) Android APK + `.aab` + `mobile-latest` + Appetize + iOS derleme ✅, **TestFlight yüklemesi ✅ 06:17 UTC**, koşu tamamen yeşil. Build numarası ASC'den okunup kütük satırına yazılacak. Gizlilik parite testi (`legal_text_test`) yerelde yeşil; `main`'de #879 sonrası `Web CI` koşusu okunmadı.

- **TESTFLIGHT TURU 933 (19 Ekim 2026, kullanıcı, iki gerçek hesap + iPad):** 1 uçak modu · 2 k-lig sabit satır · 3 hatırlatma teşhis satırı · 4 Rastgele Oyuncu şerit/balon · 6 gizlilik · 7 sözlük: geçti. **5 Tekrar Oyna:** S2 geçti (arkadaş olmayan rakip → "rastgele oyuncu olacak" onayı → ilan açıldı, kabul edildi). S1 ilk denemede ONAYA basılmadan değerlendirildi (engel kontrolü onaydan SONRA çalışır — kodda böyle, hata değil); yeniden denemede engel uyarısı → engel ayarları → engel kaldırınca "engellediğin kimse yok" → rövanş devam etti, rastgele oyun açıldı. ⚠ Raporlanmayan: iptal dalı (engeli kaldırmadan çıkış → oyun açılmaz) ve uyarının tam metni; kullanıcı "tüm adımları yaptım" dedi. Açık tasarım notu: engellenen rakip arkadaş değilse koltuğu açık kalıyor ve davet gitmiyor, uyarı yine de çıkıyor — karar 13 Ekim'de verildi (web ikizi aynı sıra), değiştirilmedi.

## 1.1.3 — KESİLDİ (11 Ekim 2026, build 875)

**11 Ekim (kullanıcı: *"Yarın yerine bugün gönderelim, onay 1-2 gün sürüyor"* ve *"Herşeyi gönder, TestFlight'da test yaparım sonra"*):** tek dal `claude/surum-1-1-3-kesim` (#826) üstünde 15 PR birleştirildi (#756 #757 #760 #765 #772 #774 #779 #789 #791 #795 #804 #805 #815 #829 #830), CI tam yeşil, squash `95917368`. Web `kelimeki.com` `9591736`e geçti; `Mobil derleme` (koşu 871) yeşil → TestFlight 1.1.3 (871). Aşağıdaki "Merge SIRASI" planı UYGULANMADI — tek birleşik dal kullanıldı. Kesimde elle çözülenler: #795↔#815 (`leaderboard_modal.dart`, k-lig metinleri web'le aynı), #805 koltuk kartı ↔ #765/#774 yeni kart, Parça numaraları (232-238). **TestFlight turu (11 Eki, iPad) 3 hata buldu → #832 (`877b43e`, build 875 = geçerli paket; 871 GÖNDERİLMEZ):** koltuk numarası kırpılıyordu (`Text.overflow`), yeni arkadaşlık isteği rozeti gelmiyordu (menü açılışı/öne dönüşte tazele; web ikizi), avatarda gri halka. **✅ Tur temiz → ASC gönderildi (12:31 UTC, `Waiting for Review`).** **✅ Play da gönderildi (#23, 15:41 TSİ) ve 16:06'da YAYINDA — iki mağaza AYNI paket (875).** **Açık:** iOS onayı → `Release This Version` (Apple beklemez kuralı); yayına girince ROADMAP'teki 1.1.3 satırları `roadmap-arsiv.md`'ye taşınır. ⚠ Gönderim açıkken `main`'e mobil merge ETME (875'i ezer).

(Aşağısı 4 Ekim hazırlık notu, tarihsel.)


**Durum (4 Eki):** hiçbir iş `main`'de değil; tren taslak PR'larda. Sürüm adı
`pubspec.yaml` + `env.dart` `appVersion` → `1.1.3+1`, **#805'in KENDİ dalında** yükseltildi
(4 Eki; `app_version_parity_test` ikisini eşler). #805 zaten ilk mobil merge olduğundan sürüm
adı onunla birlikte, tek adımda `main`'e girer; başka bir mobil PR'a bu bump'ı TAŞIMA.
Gizlilik/Koşullar "Son güncelleme" tarihi de her iki tarafta **12 Ekim 2026** (web
`LegalContent.tsx` + Dart `legal_modals.dart`).

**Merge SIRASI (4 Eki hazırlık turunda çıkarıldı, kullanıcı "merge et" demeden merge yok):**

1. **#804** (web, Rastgele Oyuncu) — mobil dosya YOK, yalnızca Vercel. CI'daki
   `parite` işi bu PR'da KIRMIZI: web `HelpModal.tsx` "Rastgele Oyun" bölümünü
   aldı, Dart `help_modal.dart` `main`'de henüz almadı
   (`help_text_parity_test.dart`; yerelde 1036 geçti / 1 düştü, başka kırık yok).
   Beklenen — #805 `help_modal.dart:630`'da ekliyor. **#804 ile #805 aynı
   oturumda art arda merge edilir**, aralarında başka merge olmaz.
2. **#805** (port ikizi) — base `main`'e çevrilir. ⚠ Mobil derlemeyi tetikler:
   `mobile-latest` ezilir, TestFlight'a yeni build gider.
3. **#765** → **#774** → **#779**, her biri öncekinden SONRA rebase.
   #765/#774 `live_game_create_form.dart` + `live_games_test.dart` ortak
   (#774 ayrıca `friends_test.dart`); #779 `legal_modals.dart`,
   `LegalContent.tsx`, `account_settings_modal.dart`, `auth_service.dart`,
   `reset_password_modal.dart` + 6 test dosyası ortak.

**TEK yasal tarih:** #805 "Son güncelleme"yi 4 Ekim 2026 yapıyor, #779 12 Ekim 2026.
Kesimde SON merge edilen hangisiyse tarih **12 Ekim** olmalı (web `LegalContent.tsx`
+ Dart `legal_modals.dart` BİRLİKTE, `legal_text_test.dart` zorluyor).

**Merge öncesi açık:** `docs/testing-rastgele.md` iki gerçek hesapla koşulmadı
(cihazda/gerçek Supabase'e karşı hiçbir akış denenmedi). Açık kararlar:
yabancıyla biten oyunda "Tekrar Oyna", rütbe mührü kartlarda yok, ilan
kabul edildi bildirimi yok.

## 1.1.2 (831) — ✅ İKİ MAĞAZADA YAYINDA (2 Eki 2026)

**İçerik:** 1 Eki kesiminin 17 PR'ı + #41 tasarım portunun tamamı (#739-#744)
+ 826 cihaz turunun bulguları (#746). Liste: `docs/decisions/roadmap-arsiv-cilt-2.md` → "Yedinci
taşıma" (ROADMAP'ten 2 Eki'de taşındı). Paket: koşu **#831**, `05f1c1f`; `.aab` `mobile-latest`te
(yükleme 20:16 UTC, koşu #831'in içinde — ölçüldü).

- [x] TestFlight 826 cihaz turu → bulgular #746'da düzeltildi.
- [x] TestFlight **831** turu ✅ (1 Eki akşamı, kullanıcı: *"Herşey ok,
      review'a gönderelim"*).
- [x] **ASC: 1.1.2 + build 831 incelemeye GÖNDERİLDİ** (1 Eki akşamı,
      kullanıcı: *"Apple gitti"*; ≤ 21:20 UTC). Manually release. Submission
      ID henüz yazılmadı.
- [x] **Play: `.aab` 831 YÜKLENDİ** (1 Eki ~21:28 UTC, kullanıcı; *"13 dk
      sonra incelemeye gidiyor"* — Console'un hazırlık süresi). İndirilen
      paketin SHA-256'sı `dd5fef32c126b7a893c20d803a7f7a3b6ad4e080b5faa75c1994e24148bfe233`
      (64.728.949 bayt, `mobile-latest` yüklemesi 20:16 UTC — ölçüldü).
      ⚠ İki mağaza onaylanana kadar `main`'e mobil merge YOK.
- [x] **Play: YAYINDA** — **2 Eki 00:56 TSİ = 1 Eki 21:56 UTC** (Console'un
      yayın saati, kullanıcı okudu). Gönderim ~21:41 UTC (yükleme ~21:28 +
      "13 dk") → inceleme **~15 dk**.
- [x] **App Store: YAYINDA** — 2 Eki 2026 akşamı (kullanıcı: *"Apple
      released"*; bildirim 2 Eki ~19:25 TSİ). Onay ve `Release This Version`
      saatleri Console'dan OKUNMADI. iOS'ta yayındaki artık `1.1.2 (831)`.

**App Store "What's New" (726 karakter):**
```
• Yeni, sade açılış ekranı ve daha kısa tanıtım.
• Oyun kurma tek ekranda: rakip, kişi sayısı ve zorluk bir arada.
• Arkadaşlar tek ekranda: gelen ve gönderilen istekler, tek dokunuşla "Oyna".
• Canlı oyun kurarken sık oynadıklarını hızlıca seç, davet linkini doğrudan paylaş.
• Yeni başlayanlara oyun içinde birer kez çıkan kısa ipuçları.
• Canlı oyunda mesajın okunduğu artık iki tarafta da görünüyor; sohbet kuralları eklendi.
• Uygulama simgesinde okunmamış bildirim sayısı.
• Yarım kalan oyunun için hatırlatma.
• Oyun Geçmişi'nde toplam puan ve bölge vergisi özeti.
• Yatay iPad'de tahta ve düğmeler ekrana tam sığıyor.
• Hata düzeltmeleri: yapay zekânın taş değişiminde taş kaybı, avatarın yüklenmemesi ve daha fazlası.
```

**Play sürüm notu — `tr-TR`, 470/500:** (iOS'a özgü simge rozeti
maddesi YOK; "yatay iPad" → "tablet")
```
• Yeni, sade açılış ekranı ve daha kısa tanıtım.
• Oyun kurma tek ekranda: rakip, kişi sayısı, zorluk.
• Arkadaşlar tek ekranda, tek dokunuşla "Oyna".
• Canlı oyunda sık oynadıklarını hızlı seç, davet linkini paylaş.
• Yeni başlayanlara birer kez çıkan kısa ipuçları.
• Canlı oyunda mesajın okunduğu görünüyor; sohbet kuralları eklendi.
• Yarım kalan oyun için hatırlatma.
• Oyun Geçmişi'nde puan ve vergi özeti.
• Tablette tahta ekrana tam sığıyor.
• Hata düzeltmeleri.
```

## 1.1.1 (723) — ✅ İKİ MAĞAZADA YAYINDA (26 Eyl 2026)

**İçerik:** merge turunun on PR'ı. Hepsi 25 Eylül'de `main`'e girdi. Liste
ve cihaz test planı: `ROADMAP.md` → "Sıradaki sürüme binecekler" +
"Tur sonu TEST PLANI". Doğrulama:
`git log --oneline 9c62289..origin/main -- mobile/app mobile/kelimeki_core`.

⚠ **Neden 1.1.1 — tur sırasında ÖLÇÜLDÜ.** Turun `main` derlemeleri
(**698 · 700 · 702 · 704 · 706 · 708 · 720**) Android, `.aab`, `mobile-latest` ve
Appetize adımlarını GEÇTİ, ama hepsi **TestFlight yüklemesinde** düştü:
`90186 — Invalid Pre-Release Train. The train version '1.1.0' is closed for
new build submissions` + `90062 — CFBundleShortVersionString [1.1.0] must
contain a higher version than that of the previously approved version`.
Yani App Store bir sürümü ONAYLADIKTAN sonra o numaraya yeni build almıyor;
`+N` build numarası yetmiyor. 710 · 714 · 717 `cancel-in-progress` ile
iptal oldu. Kullanıcı kararı (25 Eyl): **1.1.1** (düzeltme/ince ayar
turu). `pubspec.yaml` + `config/env.dart` birlikte (`app_version_parity_test`).

⚠ **Ders:** bir sürüm App Store'da onaylandıktan sonra `main`'e giren ilk
mobil iş SÜRÜM NUMARASINI da yükseltmeli, yoksa her `main` derlemesi
kırmızı biter. PR'larda bu görünmez: PR derlemesi TestFlight'a
yüklemiyor, adım yalnızca `main`'de koşuyor.

- [x] 1.1.1'in ilk `main` derlemesi **YEŞİL: #723** (`8c1828f`, #632) —
      TestFlight yüklemesi dahil bütün adımlar geçti. `mobile-latest` ve
      TestFlight'taki geçerli paket bu. (#720 = `fe3a25b`, #626'nın merge'i:
      hâlâ 1.1.0 taşıdığı için aynı `90186`/`90062` ile düştü — beklenen.)
- [x] Android `.apk` ile tam tur ✅ (26 Eyl, kullanıcı; G sunucu kayıtları
      ajan tarafından okundu, temiz). Tek bulgu (uçak modunda ham ağ metni)
      metin düzeltmesi → sonraki tren, 1.1.1'i durdurmuyor. + iPhone'da #557 duman turu
      — adım adım liste: `mobile/docs/testing-1-1-1-turu.md`
      (`ROADMAP.md` → "Tur sonu TEST PLANI").
- [x] iPhone duman turu ✅ (TestFlight 1.1.1, 25 Eyl — kullanıcı).
- [x] **ASC: 1.1.1 kaydı + build 723 + incelemeye GÖNDERİLDİ** (25 Eyl
      13:21 TSİ, `Waiting for Review`, Submission ID `6df19844-…`). Kullanıcı
      kararı: Apple Android'i beklemeden gider; yayın **Manually release**,
      yani onay gelince Play'le AYNI GÜN elle yayınlanır. Notes 1.1.0'dan
      aynen kaldı (§16'nın kalıcı cevabı). Android turunda hata çıkarsa:
      `Cancel Submission` → yeni build → yeniden gönder.
- [x] **Play'e `.aab` 723 YÜKLENDİ — 26 Eyl 16:13 TSİ, production,
      Submission #21 `In review`.** Sürüm adı `1.1.1 (723)`. ⚠ Managed
      publishing KAPALI: onaylanınca KENDİLİĞİNDEN yayına girer (hafta sonu
      dahil).
- [x] **İKİ MAĞAZADA YAYINDA — 26 Eyl 2026.** Play #21 `Published` 16:42 TSİ
      (full rollout); App Store aynı gün `Release This Version` (kullanıcı).

**App Store "What's New" — AS-BUILT (25 Eyl, onaylandı, artık kilitli):**
```
• Oyunun ortasında giriş yapınca adın artık hemen görünüyor; aynı oyun listede ikinci kez kalmıyor.
• Torbada kalandan fazla taş değiştirilemiyor.
• Tahtayı büyütme ipucu birkaç saniye sonra kendiliğinden kapanıyor.
• Kayıt onayı mesajı daha belirgin; onay linkine basınca pencere kendiliğinden kapanıyor.
• Bağlantı hatalarında teknik metin yerine anlaşılır bir mesaj çıkıyor.
• iPhone'da metin seçme menüsü Türkçe, YZ avatarı ortalı.
```
⚠ 5. madde 1.1.1'de KISMEN doğru: sunucu hataları (504 vb.) Türkçe, ama
cihaz çevrimdışıyken Canlı oyun mesajı hâlâ ham `Failed host lookup`
gösteriyor (tur bulgusu, düzeltmesi sonraki trende — #642). Onaylı metin
değiştirilemediği için bilerek bırakıldı.
      ⚠ O güne kadar `main`'e mobil merge YOK (`mobile-latest` ezilir).
- [x] **Apple onayı geldi: 25 Eyl 22:49 TSİ** (e-posta "Review of your
      submission is complete", 1.1.1 for iOS, Submission ID `6df19844-…`).
      Durum `Pending Developer Release` — BİLEREK henüz yayınlanmadı.
- [ ] `Release This Version` → **Play'deki 1.1.1 (723) yayına girdiği
      gün**, önce değil. Önkoşul: `.apk` turu A–E ✅. Turda hata çıkarsa
      onaylı ama yayınlanmamış sürüm "Developer Reject" ile geri çekilip
      yeni build'le yeniden gönderilebilir; yayınlanmış olan geri ALINAMAZ.

## 1.1.0 (665) — ✅ İKİ MAĞAZADA YAYINDA (Play production 24 Eyl 2026)

**Nasıl doğdu:** PR #533'ün merge'i (`9c62289`) `main`'e mobil kod soktu ve
`mobile-build.yml` koşu **#665**'i başlattı — yani bu paket bir "sürüm
kararı" değil, bir MERGE'ün yan ürünü. Koşu yayınladı: `mobile-latest`
EZİLDİ (659'un `.aab`si artık indirilemiyor) ve TestFlight'a imzalı `.ipa`
yüklendi.

| | |
|---|---|
| `versionCode` / build | **665** |
| Commit | **`9c62289`** (PR #533'ün squash merge'i) |
| `.aab` | 63.462.956 bayt · SHA-256 `4af885da…2fc9` · 12:55:32Z |
| `.apk` | 64.397.049 bayt · SHA-256 `689f30cb…dd7b6` |
| iOS simülatör | 61.260.122 bayt · SHA-256 `ad7a67dd…c116` · 13:06:14Z |
| Cihazda görünen | Setup teşhis satırı: **`Derleme 9c62289`** |

**659'dan farkı — üç iş:** Canlı oyunda mesaj satırının yazı ölçeğinde
kesilmesi · bağlamsal ipucu tavanı 2 → 1 · oyun sonu kutlaması (ilk
galibiyet / ilk puan). Ölçüm: `git log 7bccbf7..9c62289 -- mobile/app/lib
mobile/kelimeki_core/lib` → tek commit (squash).

**Senkron planı (kullanıcı kararı, yukarıdaki "SÜRÜM SENKRONU"):**

- [x] **ASC** → 1.1.0 sürüm kaydındaki build 659 → **665** ✅ **YAPILDI**
      (12 Eyl, kullanıcı bildirdi). **Aynı gün 17:32'de sürüm İNCELEMEYE
      GÖNDERİLDİ:** App Privacy (Published) + Pricing (Free) girildi,
      metadata zaten 11 Eyl'de girilmişti; durum
      `Prepare for Submission` → **`Waiting for Review`**. Yayın **elle**
      (Manually release), yani Apple onaylasa bile mağazaya kendiliğinden
      DÜŞMEZ — Play ile aynı gün yayınlanabilir. Ayrıntı:
      `marketing/app-store/console-formlari.md` §7.
      ⚠ **Bu andan itibaren senkron PENCERESİ AÇIK:** ASC 665, Play 659.
      Pencere Play yüklemesiyle kapanır; açıkken mobil merge EDİLMEZ.
      🔴 **13 Eyl 04:16'da REDDEDİLDİ — ama PAKET GEÇERLİ.** Guideline 2.1
      *Information Needed*; gerekçe *"limited App Review history"*, yani
      yeni geliştirici hesabına uygulanan TANIMA anketi. Bildirilen çökme/
      hata/giriş arızası YOK (demo hesap `kelimekitest2` ölçüldü: sağlam,
      son giriş 12 Eyl 21:43 UTC — inceleme penceresinin İÇİNDE).
      **Kod değişikliği gerekmiyor: 665 aynen kalır**, yeni `versionCode`
      ÜRETİLMEZ, `mobile-latest`e ve TestFlight'a dokunulmaz. Gönderim
      iptal EDİLMEZ; cevap `Reply to App Review` + Notes alanına yazılır.
      Cevap kâğıdı ve ekran kaydı çekim listesi:
      `marketing/app-store/console-formlari.md` **§16**.
      ✅ **13 Eyl'de CEVAPLANDI ve YENİDEN GÖNDERİLDİ.** Cevap 17:58
      (beş anlatımlı ekran kaydı, Unlisted YouTube linki olarak — 760 MB'lık
      dosyalar eke sığmadı), Notes 18:04, `Update Review` 18:13,
      `Resubmit to App Review` **18:15**. Durum: 🟡 **`Waiting for Review`**.
      **Paket hâlâ 665, kod değişmedi** — senkron bozulmadı.
- [x] **Play** → ✅ **YAYINDA (24 Eyl 2026, 17:44).** Gönderim **#19**,
      production, `1.1.0 (665)` · *Start full rollout*, gönderildi 13 Eyl
      00:49 (kullanıcının Console ekran görüntüsünden okundu). Senkron
      penceresi KAPANDI: iOS ve Play aynı paket, `9c62289`. **Merge
      dondurması kalktı** — kullanıcı kararı: tur 25 Eyl'de başlar, Play'e
      yeni paket hemen gönderilmez (önce canlıdaki 665 izlenir).
      Eski not: `mobile-latest`teki `.aab` (665) yüklenecek (13 Eyl).
      ⚠ Yükleme ekranında `versionCode`un **665** olduğunu DOĞRULA; arada
      mobil bir merge olursa etiket ezilir ve dosya değişir.
      ⚠ **KANAL DEĞİŞTİ → PRODUCTION** (13 Eyl 2026, kullanıcı kararı).
      Production ERİŞİMİ 00:14'te onaylandı
      (`marketing/play-store/console-formlari.md` §7), kullanıcı da 665'i
      kapalı testten geçirmeden **doğrudan production'a** yüklemeyi seçti —
      659 zaten kapalı testte yayında ve Apple'da 665 incelemede. Plan
      yazıldığında yalnızca kapalı test mümkündü; bu satır o yüzden
      "kapalı teste" diyordu. Adımlar ve sağlamalar: §7.5.
- [x] İkisi de bitti (24 Eyl) → bölüm YAYINDA; 659 pasif.

⚠ **Bu paket Play'de 1.1.0'ın ÜÇÜNCÜ `versionCode`u olacak** (627 → 659 →
665). Sürüm ADI aynı kalıyor; Play yalnızca `versionCode`un artmasını
istiyor.

## 1.1.0 (659) — ✅ YAYINDA (kapalı test/Alpha, 12 Eyl 2026)

**Durum:** Paket **12 Eyl 2026**'da Play'in kapalı testine (Alpha) yüklendi,
gönderildi ve **aynı gün YAYINLANDI**. Sürüm adı `1.1.0`, `versionCode`
**659** — yani iki mağaza artık yalnızca tek numarada değil, **tek
PAKETTE**: App Store Connect'in 1.1.0 sürüm kaydına da aynı derleme
(659 / `7bccbf7`) iliştirili.

⚠ **Bu satırın ZAMANLARI Console'dan OKUNMADI — ikisi de kullanıcının
bildirimi:** 12:24'te `In review` görüldü, 14:12'de *"yarım saat önce
canlıda"* dendi (→ yayın ~13:42, süre ~78 dk). Submission ID de okunmadı.
Kütüğün geri kalanında "ölçüldü" işaretli saatler Console'un KENDİ kaydından
geliyor; bu satır o güvende DEĞİL ve öyle işaretlendi. (11 Eylül'ün dersi:
gönderim ancak Console'un kendi kaydında görülürse kesin yazılır — burada
kapanış yönü aynı disipline tabi.)

⚠ **"Yayınlandı" = kapalı test (Alpha) kanalı.** Üretime (production)
yükseltme İDDİA EDİLMİYOR — bugüne kadarki on bir paketin hepsi Alpha'ya
gitti ve bu satır da öyle kaydedildi.

⚠ **"Published" ≠ testçinin telefonunda** — bu depoda ölçülmüş tuzak
(627 turunun notu). Cihazda kanıt tek: Setup teşhis satırının
**`Derleme 7bccbf7`** demesi.

| | |
|---|---|
| `versionCode` | **659** (koşu 34646827144 — `--build-number=github.run_number`) |
| Commit | **`7bccbf7`** (#529'un merge commit'i) |
| Derleme | 11 Eyl 2026, 20:56 → 21:21 UTC; `.aab` 21:04:35'te etikete yüklendi |
| Cihazda görünen | Setup teşhis satırı: **`Derleme 7bccbf7`** |
| `.aab` | <https://github.com/alpcapa/kelimeki/releases/download/mobile-latest/kelimeki.aab> · **63.443.376 bayt** · SHA-256 `e3437d2d…4ad8` |
| `.apk` (yan yükleme/Appetize) | aynı etiket, `kelimeki.apk` · 64.397.049 bayt · SHA-256 `871ae181…3dd04` |
| iOS simülatör paketi (Appetize) | aynı etiket, `kelimeki-ios-simulator.zip` · 61.253.914 bayt · SHA-256 `b885d732…23af` |
| Bir önceki Play paketi | **1.1.0 (627)** = `a4c809b`, 11 Eyl 08:01 |

⚠ **`main`'in başı bu paketin sha'sı DEĞİL.** Yükleme anında `main` =
`4760e03` (#532, admin cihaz tabloları — yalnızca web). Doğru karşılaştırma
`7bccbf7`; `git log 7bccbf7..4760e03 -- mobile/app mobile/kelimeki_core` BOŞ
döndüğü için pakette eksik mobil kod yok. 627 turunun aynı dersi.

### 627'den farkı — ikiliye giren TEK iş

İki paket arasında `mobile/app`/`mobile/kelimeki_core` altında **yedi**
commit var, ama mağazaya giden ikiliye dokunan tek iş **#525**:

| Commit | Ne | İkiliye |
|---|---|---|
| `530a96e` (#525) | Canlı oyun: sahte "Sıra sende değil." (idempotency anahtarı çağırana açıldı — `play`/`pass`/`exchange`), ham `PostgrestException` dökümü artık kullanıcıya gösterilmiyor, sonsuz "Yükleniyor…" (ilk yükleme + listeler + süpürmeler 20 sn'lik tavanın altına) | ✅ **girdi** |
| `8708896` (#523) | `SetupScreen.showDiagnostics` bayrağı | ⚠ girdi ama **üretim davranışı AYNI** — varsayılan `true`, `false` veren TEK çağıran mağaza karesi boru hattı |
| `6382820` (#519) | `integration_test` **dev** bağımlılığı + `test_driver/` | girmedi (dev bağımlılığı ikiliye alınmaz) |
| `c22b757` · `9b4a793` · `e0ea61b` · `a7eaf07` | Mağaza karesi boru hattı (`integration_test/`) | girmedi |

Ölçüm: `git show --stat <sha> -- mobile/app/lib mobile/kelimeki_core/lib`
(commit BAŞINA; `--stat` grep'lemek YANILTIR — `surumler/README.md`).

### Play sürüm notları — Console'a yapıştırılan metin (`tr-TR`, 385/500)

**Sürüm adı (Release name):** `1.1.0 (659)`

```
• Canlı oyunda hamle gönderirken bazen çıkan hatalı "Sıra sende değil." uyarısı giderildi; hamlen tek seferde işleniyor ve teknik hata dökümü artık ekrana basılmıyor.
• Yavaş bağlantıda oyun açarken sonsuza kadar "Yükleniyor…" yazan ekran kalktı: yanıt gelmezse "Tekrar Dene" paneli çıkıyor.
• Canlı oyun listeleri de aynı korumaya alındı; takılan bir istek artık listeyi kilitlemiyor.
```

### Yayın sonrası — ne yapıldı, ne kaldı

- [x] Kütük + "Gönderim geçmişi" + "İnceleme süresi" tabloları ve iki
      Android CSV'si güncellendi; **1.1.0 (627)** pasife çekildi.
- [x] `ROADMAP.md` → "Sıradaki sürüme binecekler" tablosu
      `docs/decisions/roadmap-arsiv-cilt-1.md` → **"1.1.0 sürüm turu"**na taşındı
      (satırlar değişmeden).
- [ ] **Console'un KENDİ saatleri ve Submission ID** — okunmadı. Okunursa
      yukarıdaki üç tablodaki `~` ve `≤` işaretleri gerçek ölçüme çevrilir.
- [ ] **Cihazda doğrula:** Setup teşhis satırı **`Derleme 7bccbf7`** demeli.
- [ ] **#525'in iki düzeltmesini Canlı oyunda elle gör:** hamle
      gönderiminde sahte "Sıra sende değil." çıkmamalı; yavaş/kopuk
      bağlantıda oyun açınca 20 sn içinde "Tekrar Dene" paneli gelmeli
      (maddeler `TESTING.md`'de).

## 1.1.0 (627) — ✅ YAYINDA (kapalı test/Alpha, 11 Eyl 2026)

**Durum:** `pubspec.yaml` + `env.dart` 1.0.9 → **1.1.0** (#514, 10 Eyl
gecesi). Paket `main`'e merge'in ardından koşu **627**'de derlendi ve
**11 Eyl 2026 saat 08:01'de** kapalı teste (Alpha) gönderildi ve
**08:33'ten önce "Published"** oldu (kullanıcı o an bildirdi; Console'un
kendi yayın saati OKUNMADI, bu yüzden inceleme süresi "≤ 32 dk").

⚠ **"Published" ≠ testçinin telefonunda.** Console yayınlanmış gösterirken
cihazdaki paket saatlerce bir önceki olabiliyor — bu depoda ölçülmüş bir
tuzak (`build-and-distribution-log.md` → "Kapalı test: Published ≠
testçinin telefonunda"). Cihazda kanıt tek: Setup'ın `Derleme a4c809b`
satırı.

| | |
|---|---|
| `versionCode` | **627** (koşu 34531097809 — `--build-number=github.run_number`) |
| Commit | **`a4c809b`** (#514'ün merge commit'i) |
| Derleme | 10 Eyl 2026, 21:15 → 21:23 UTC; `.aab` adımı 21:21-21:23 |
| Cihazda görünen | Setup teşhis satırı: **`Derleme a4c809b`** |
| `.aab` | <https://github.com/alpcapa/kelimeki/releases/download/mobile-latest/kelimeki.aab> · **63.439.370 bayt** · SHA-256 `f33540f6…81db1` |
| `.apk` (yan yükleme/Appetize) | aynı etiket, `kelimeki.apk` · 64.397.049 bayt · SHA-256 `aad56e64…3c39` |
| iOS simülatör paketi (Appetize) | aynı etiket, `kelimeki-ios-simulator.zip` · 61.250.971 bayt · SHA-256 `69f9fb1f…c419` · 21:27:50'de tazelendi |
| **TestFlight** | ✅ yükleme adımı **21:27:52 → 21:31:23** (3 dk 31 sn) yeşil — beklenen paket **1.1.0 (627)** |

⚠ **`mobile-latest` her mobil derlemede ÜZERİNE yazılır.** Yüklemeden önce
indirdiğin paketin `versionCode`'unun **627** olduğunu doğrula; `main`'e
girecek bir sonraki mobil iş bu etiketi değiştirir (1.0.4/467 dersi).

⚠ **"TestFlight adımı yeşil" ≠ "TestFlight'ta hazır".** İş akışı
`skip_waiting_for_build_processing: true` ile koşuyor (macOS runner
dakikası, bilinçli); Apple'ın işlemesi 10-40 dk. Kanıt CI'ın yeşili değil,
**App Store Connect'te beliren derleme** — 1.0.9 turunun aynı dersi.

**Koşu 627'nin dört işi de yeşil** (Analiz+testler 21:17 · Android 21:23 ·
Pages 21:16 · iOS 21:31). Yani Appetize'ın HER İKİ uygulaması da bu turda
tazelendi — Android 21:23:10, iOS 21:27:52. (Normalde ikisi ayrı zamanlarda
tazelenir ve arada bakan "iOS bayat" tuzağına düşer; bu turda ikisi de
tamam.)

⚠ **`main`'in başı bu paketin sha'sı DEĞİL.** #515 (yalnızca `ROADMAP.md`)
merge edildiğinden `main` = `ac93500`, ama o commit `mobile-build`in `paths`
filtresine takılmadı → yeni derleme YOK. Doğru karşılaştırma **`a4c809b`**;
bunu bilmeden bakan "paket bayat" diye yanlış teşhis koyar.

### ✅ CİHAZDA DOĞRULANDI — iPhone, 11 Eyl 2026

Kullanıcı TestFlight'tan kurup baktı: *"tanıtım 1. slayt legend'lar
sabitlenmiş. OYNA butonu setup'da alta sabitlenmiş ve iyi olmuş."* Yani
10 Eylül akşamı bildirilen iki düzen hatası da kapandı — üstelik aynı
cihazda, aynı ayarlarla (Dynamic Type varsayılan, ekran 375 pt sınıfı).

⚠ Bu gözlem aynı zamanda **paketin taze olduğunun kanıtı**: iki düzeltme de
yalnızca 627'de var, 620'de yoktu. Yani `Derleme a4c809b` satırını ayrıca
okumaya gerek kalmadan doğru paket kurulmuş oluyor.

✅ **Üçüncü bulgu da doğrulandı** (11 Eyl 2026, kullanıcı: *"kontrol
ettim, iz kalmıyor"*): yeni bir YZ oyunu açılıp hiç hamle yapmadan
çıkılınca "Devam Eden Oyunlar"da ne satır kalıyor ne de bir an belirip
kayboluyor. Yani ilk TestFlight turunun ÜÇ bulgusu da cihazda kapandı.

### Play sürüm notları — OLDUĞU GİBİ yapıştırılabilir (TR)

⚠ **Play'in sürüm notu alanı dil başına 500 karakter.** Aşağıdaki metin
**498 karakter** — ölçüldü, olduğu gibi yapıştırılabilir. Uzatırsan
Console kabul etmez; satır eklerken yeniden say.

**Sürüm adı (Release name):** `1.1.0 (627)`

```
• Yeni başlayanlara oyun içi ipuçları: bölge vergisi, çarpanlar ve bölgenin büyümesi tam yaşandığı anda anlatılıyor.
• Tanıtım turunu "Nasıl oynanır?" penceresinden tekrar oynayabilirsin.
• Arkadaşlar penceresinde sekmeler artık "Arkadaşlar" ve "Davetler".
• Dar ekranlı telefonlarda "Oyunu Başlat" düğmesi hep görünür; tanıtımdaki X2/X3 açıklaması tek satırda.
• "Kalan Taşlar" penceresinin bazı oyunlarda çökmesi giderildi.
• Hiç hamle yapmadan çıktığın yapay zekâ oyunları listede iz bırakmıyor.
```

### TestFlight "What to Test" — 1.1.0 (627)

```
Bu sürümün odağı ilk TestFlight turunda bulunan üç sorun:

1) Setup'ta "OYUNU BAŞLAT" artık ekranın altına yapışık — dar ekranlı
   telefonda (ya da Display Zoom açıkken) kaydırmadan görünmeli, sayfa
   kayarken yerinde kalmalı. "Arkadaşınla" sekmesinde ise HİÇ olmamalı.
2) Tanıtımın ilk slaydında X2/X3 açıklamaları tek satırda durmalı,
   alttaki cümle kesilmemeli.
3) Yeni bir yapay zekâ oyunu açıp hiç hamle yapmadan geri çık: "Devam
   Eden Oyunlar" listesinde iz kalmamalı (belirip kaybolan satır da yok).

Ayrıca: iPad'i yatay çevir (düzen kırılmamalı), bildirim izni ve sıra
bildirimi, kelimeki.com bağlantısının uygulamada açılması.
```

### Sabah kontrol listesi (yükleme adımları)

1. **Appetize — İKİSİ DE taze** (Android 21:23:10 · iOS 21:27:52). Bak: yapışık `OYUNU BAŞLAT` · tanıtımda tek satır rozet ·
   Ayarlar → Ekran → **Ekran boyutu**'nu büyütüp ikisini tekrar. Teşhis
   satırı `Derleme a4c809b` demeli.
2. **TestFlight (iPhone/iPad).** Beklenen paket **1.1.0 (627)**. TestFlight
   otomatik güncelleme açıksa kendi iner; hemen istiyorsan TestFlight →
   Kelimeki → UPDATE. Uygulamayı açmak güncellemeyi TETİKLEMEZ (In-App
   Update yalnızca Android + yalnızca Play'den kurulan pakette).
3. **Play Console → Kapalı test (Alpha) → Yeni sürüm oluştur** → yukarıdaki
   `.aab`yi yükle → `versionCode` **627** mü, doğrula → sürüm notlarını
   yapıştır → gönder.
4. **Yükleme yapıldıktan sonra bu dosyayı güncelle** (aşağıdaki "Bir sürüm
   yüklendiğinde ne yapılır" listesi): kütükteki durumu "yüklendi/yayında"
   yap, 1.0.9'u pasife çek, gönderim saatini ve inceleme süresini yaz.

## 1.0.9 (581) — ✅ YAYINDA (kapalı test/Alpha, 8 Eyl 2026)

**Durum:** `pubspec.yaml` + `env.dart` 1.0.8 → 1.0.9 (#486, 7 Eyl akşamı).
Paket 7 Eyl gecesi derlendi, **8 Eyl 2026 saat 08:41'de** kapalı teste
(Alpha) gönderildi — Console'un kendi kaydı — ve **09:10'dan önce
"Published"** oldu (kullanıcı o an bildirdi; Console'un kendi yayın saati
OKUNMADI, bu yüzden inceleme süresi "≤ 29 dk").

| | |
|---|---|
| `versionCode` | **581** (koşu 34164451695 — `--build-number=github.run_number`) |
| Commit | **`1abde38`** (#486'nın merge commit'i) |
| Derleme | 7 Eyl 2026, 21:48 → 21:57 UTC; `.aab` adımı 21:55-21:57 |
| Cihazda görünen | Setup teşhis satırı: `Derleme 1abde38` |

⚠ **`mobile-latest` her mobil derlemede ÜZERİNE yazılır.** Play'e yüklemeden
önce indirdiğin paketin `versionCode`'unun **581** olduğunu doğrula; `main`'e
giren bir sonraki mobil iş bu etiketi değiştirir (1.0.4/467 dersi).

**İçerik — tek konu, Onboarding Faz 4 ve ardından gelen tur:** ilk oyunu
açan kullanıcı artık Hızlı Başlangıç penceresi yerine **"oynayarak öğren"
tanıtımını** görüyor (dört sahne, ~60 sn, her hamleden sonra rakip de
oynuyor). Web'de 7 Eylül sabahı yayınlanmıştı; bu paket onun PORT ikizini
getiriyor. Kullanıcıya görünen:

- Tanıtım AÇILIRKEN karşılama penceresi ("Kelimeki Tanıtım Turu" + Devam) —
  oyuncu kendini gerçek oyunda sanmasın diye.
- Raylı dört sahne: ev karesi → bölgenin büyümesi → merkezde ×2 → merkez
  karesinde ×3 + bölge vergisi (gerçek "Sınır İhlali!" penceresiyle).
- Rafta o sahnenin harfleri yan yana vurgulu; taş dokunarak ya da
  sürüklenerek konuyor (sürükleme HİSSİ gerçek oyunla aynı —
  `ui/game/drag_feel.dart` üç ekranın ortak kaynağı).
- Kapı: tanıtım YALNIZCA yeni gelene, bir kere (dört sinyal —
  `util/onboarding.dart`). Mevcut oyuncuya, devam eden oyunu olana ve hesabı
  tanıtımdan eski olana AÇILMAZ.
- Tanıtım bir "oyun" DEĞİL: kayıt, bulut kaydı, `games` satırı, k-lig,
  istatistik ve terk-edilme cezası çalışmaz.
- Balon tipografisi büyüdü (`clamp(11,3.2vw,16)`) ve uzun cümleler iki
  satıra kırılıyor; aynı punto zoom ipucu ve "Buradan başla" balonlarında da
  geçerli — yani GERÇEK OYUNDA da görünür bir değişiklik.

**Cihazda doğrulanan (7 Eyl akşamı, Appetize):** kullanıcı tanıtımın
tamamını Appetize'da koştu — *"Appetize herşey ok"*. Öncesinde web
önizlemesinde üç tur düzeltme yapıldı (balon hizası, okun hedefi, balonun
mesaj şeridini örtmesi, metinler).

⚠ **APK turu:** kullanıcı kuralı *"apk ile test edip sorunsuz olduğundan
emin olmadan aab yapılmayacak"* — bu turda kullanıcı APK yerine
**Appetize**'ı yeterli gördü (*"apk denemesine gerek yok bence"*), karar
kayda geçti.

**Sürüm adı (Console):** `1.0.9 (581)`

**Sürüm notları — TASLAK (`tr-TR`, 348/500 karakter):**

```
Yenilikler
• Oyuna ilk kez başlayanlar için kısa bir tanıtım turu: dört sahnede kendi köşenden başlamayı, bölgeni büyütmeyi, ortadaki puan çarpanlarını ve bölge vergisini oynayarak öğreniyorsun (yaklaşık 1 dakika).
• Tur yalnızca yeni gelenlere bir kez açılır, "Atla" ile geçilebilir.
• Oyun içindeki ipucu balonları büyüdü, yazıları daha okunaklı.
```

⚠ "Düzeltmeler" başlığı YOK: bu paketteki düzeltmelerin hepsi tanıtımın
KENDİ turlarında bulundu ve hiç sahaya çıkmamıştı — mevcut bir testçinin
"düzeldi" diye tanıyacağı bir şey değil. Testçiye görünen tek eski-davranış
değişikliği balon puntosu, o da "Yenilikler"in son maddesinde.

**Derlenen paket — Play'e GİDECEK olan:** koşu **581**, `1abde38`
(#486'nın merge commit'i), `.aab` **63.418.306 bayt**, SHA-256
`e7f37832c91f74f0e920e8c46244420f781ac6ecc0879f995155c5f65dfbd671`
(7 Eyl 2026, 21:57 UTC — `mobile-latest`e yüklenme anı).
İndirme: `https://github.com/alpcapa/kelimeki/releases/download/mobile-latest/kelimeki.aab`

⚠ **"Published" ≠ testçinin telefonunda.** Kanala girdi demektir; dağıtım
kademeli. Cihazda doğrularken önce Setup'ın **`Derleme 1abde38`** satırına
bak. İnmiyorsa çare beklemek DEĞİL: testçi opt-in linkine tekrar gir
(`https://play.google.com/apps/testing/com.kelimeki.kelimeki`), sonra Play
Store önbelleği, sonra Internal testing kanalı (bkz.
`build-and-distribution-log.md` → "ÇARE").

**Tur kapandı:** "İnceleme süresi" tablosuna satır eklendi, 1.0.8 pasife
çekildi, ROADMAP'teki tur `docs/decisions/roadmap-arsiv-cilt-1.md` → "1.0.9 sürüm
turu"na taşındı. ⚠ Kalan TEK ölçüm cihazda: testçinin telefonunda
`Derleme 1abde38` göründü mü (kanala girmek ≠ cihaza inmek).

## 1.0.8 (569) — ✅ YAYINDA (kapalı test/Alpha, 7 Eyl 2026)

**Durum:** `pubspec.yaml` + `env.dart` 1.0.7 → 1.0.8 (#472, 6 Eyl akşamı).
Sürüm adı aynı kaldı ama paket o günden beri DÖRT kez yeniden derlendi
(#473 → 555, #474 → 562, #475 → 566, #479 → **569**); Play'e gidecek olan
sonuncusu. 566 cihazda test edildi ve temiz çıktı (kullanıcı: *"test tamam,
sorunsuz"*); 569 onun üstüne yalnızca iki KOZMETİK düzeltme koyuyor
(misafir Setup boşluğu, açıklama metninde noktanın yeri).
**Gönderim:** 7 Eyl 2026, **13:28** — Console'un kendi kaydı ("Submitted
1:28 pm", Submission activity), kapalı test (Alpha). Durum o an **In
review**; **13:57'den önce "Published"** (kullanıcı o an bildirdi; Console'un
kendi yayın saati OKUNMADI, bu yüzden inceleme süresi "≤ 29 dk"). ⚠ İlk
bildirilen gönderim saati 13:42'ydi (yükleme akışının bittiği an); kütüğe
CONSOLE'un yazdığı saat girer, çünkü "İnceleme süresi" tablosundaki öteki
satırlar da Console saatleriyle ölçüldü ve karışık kaynak o tabloyu
karşılaştırılamaz hâle getirir.

⚠ **"Published" ≠ testçinin telefonunda.** Kanala girdi demektir; dağıtım
kademeli. Cihazda doğrularken önce Setup'ın `Derleme f4de936` satırına bak
(bkz. `build-and-distribution-log.md` → "Kapalı test"). ⚠ **Yayın saati HENÜZ ÖLÇÜLMEDİ** —
"Published" görüldüğünde hem aşağıdaki "İnceleme süresi" tablosuna satır
eklenmeli hem 1.0.7 pasife çekilmeli hem de ROADMAP'teki tur arşive
taşınmalı. Geçmiş kapalı test incelemeleri 10-34 dakika sürdü; "Published"
rozeti kanala GİRDİĞİNİ söyler, cihaza indiğini DEĞİL (bkz.
`build-and-distribution-log.md` → "Kapalı test").

**İçerik:** ROADMAP #23'ün TAMAMI (Faz 2-5) — yedi port commit'i, aşağıda
"1.0.8 — 7 mobil commit". Kullanıcıya görünen: Yapay Zeka oyununda
**Zorluk** seçimi (Kolay · Normal · **Zor**); Zor yeni, daha güçlü bir
motor (geniş arama — YZ↔YZ'de Normal'i %70-72 yeniyor); seviye rozeti
üç renk (Kolay yeşil · Normal turuncu · Zor kırmızı) oyun sonu / geçmiş /
son oynananlar / devam eden kartlarında ve tahta altı şeridinde; k-lig
puanı seviyeye göre (Kolay +1 · Normal +2 · Zor +4; 4 kişilikte ikinci
0 / +1 / +2); seçicinin altında her seviyenin açıklaması ve puanı (misafirde
"Puan takibi üyelik gerektirir" notu); kart altında her puan kendi
avatarının altında; rövanş seviyeyi korur. Sahadaki 1.0.7'nin web'de
başlatılan Kolay oyununu +2 gösterme tutarsızlığı kapanır (sunucu zaten
doğru sayıyordu).

**Sürüm notları — TASLAK (`tr-TR`, 462/500 karakter):**

```
Yenilikler
• Yapay Zeka oyununda zorluk seçimi: Kolay, Normal veya Zor. Yeni başlıyorsanız Kolay; kendine güvenenler için Zor — daha güçlü bir rakip, birincilik 4 k-lig puanı.
• k-lig puanı seviyeye göre: Kolay +1, Normal +2, Zor +4. Kartlarda ve tahta altında seviye rozeti.
• Devam eden ve son oynanan oyun kartlarında puanlar avatarların altında.
• Rövanş seçilen zorluğu korur.

Düzeltmeler
• Web'de başlatılan Kolay oyunun puanı geçmişte doğru (+1) görünür.
```

**Derlenen paket — Play'e GİDECEK olan:** koşu **569**, `f4de936`
(#479'un merge commit'i), `.aab` **63.264.188 bayt**, SHA-256
`49483fadb12a97269efb262f9064182e28bf1f111ace4417f2ac35b84cc0ac9c`
(7 Eyl 2026 ~09:58 UTC). `mobile-latest`ten indirilip doğrulandı: boyut,
SHA-256 ve paketin manifesti (`versionName 1.0.8`, `versionCode 569`).
Aynı koşunun `.apk`si 64.265.961 bayt, SHA-256
`17984b2f341a3e00891f97f3392e85ae127444c9b18fe262ecb62ccfb2a54d9e`,
içindeki derleme kimliği `f4de936` (Setup teşhis satırı bunu gösterir).
⚠ `main`'e giren bir sonraki MOBİL iş bu paketi üzerine yazar; yüklemeden
önce koşu numarasını yeniden oku (doküman-only merge'ler tetiklemez).

<details><summary>Önceki derlemeler (aynı sürüm adı, artık bayat)</summary>

- koşu **566**, `dd55ae0` (#475), 63.262.794 bayt, SHA-256
  `20b55edb9753fef8b6000707905a3f48591775d93eacadea47ea9a9160b3450e`
  (7 Eyl 07:27 UTC) — CİHAZDA TEST EDİLEN paket, temiz çıktı; 569'dan tek
  farkı iki kozmetik düzeltmenin yokluğu.
- koşu **553**, `5a540cb` (#472), 63.239.362 bayt, SHA-256
  `a3dac1ee0628151c9a7e9c23a24ccb7f60df71036b1de1df039e182d9b59c586`
  (6 Eyl 18:51 UTC) — Zor yok, açıklama metinleri eski.
- koşu 555 (`7a7bc26`, #473) ve 562 (`df26f46`, #474) — özetleri kayda
  geçmedi.

</details>

**Yüklemeden önce:** cihaz turu — `mobile/TESTING.md` §13 "Seviyeye göre
puan" (üç seviye seçici + açıklama metinleri, Zor oyunu: kırmızı rozet,
YZ'nin düşünme süresi insan ölçeğinde, oyun sonu +4) + aynı hesapla iki
cihazda puan eşleşmesi + `mobile/docs/testing-bildirimler.md` §7'nin
"güncelleme VARKEN" dalı (1.0.7 kuruluyken 1.0.8 yayınlanınca In-App
Update penceresi). Kullanıcı kuralı *"apk ile test edip sorunsuz olduğundan
emin olmadan aab yapılmayacak"*. Setup'taki `Derleme f4de936` satırı
görünmeli.

**Cihaz turu 566'da KOŞULDU ve temiz çıktı** (7 Eyl 2026, kullanıcı: *"test
tamam, sorunsuz"*). 569 yalnızca iki kozmetik düzeltme ekliyor; misafir
Setup ekranına bir bakış ikisini birden doğrular (link üstü/altı eşit
boşluk, açıklamada nokta parantezin önünde).

---

## 1.0.7 (545) — PASİF (7 Eyl 2026'da 1.0.8 devraldı) — gönderim 6 Eyl 2026; saat ölçülmedi

**Paket:** koşu 545, `78383eb`'den derlenmiş, `.aab` SHA-256 `4df3928c…28837`
(kısaltılmış — tam özet kayda geçmedi), release varlığı 6 Eyl 2026 07:08:49
UTC. Kapalı test (Alpha) kanalında yayınlandı; **gönderim ve yayın saati
Console'dan okunmadı**, bu yüzden "İnceleme süresi" tablosunda satırı yok.

⚠ Bu satır kütüğe **geç yazıldı** (6 Eyl akşamı, 1.0.8 hazırlanırken): 1.0.7
PR'ı (#461) ROADMAP'i güncellemiş ama bu dosyaya dokunmamıştı; tur arşive
taşınırken de (`docs/decisions/roadmap-arsiv-cilt-1.md` → "1.0.7 sürüm turu") kütük
atlanmıştı. "Bir sürüm yüklendiğinde ne yapılır" listesinin 1. adımı tam
bunu önlemek için var — arşive taşımak kütüğe yazmanın yerine geçmez.

**Sürüm notları:** kayda geçmedi (Console'a ne yazıldığı bilinmiyor).

⚠ **`mobile-latest`'teki paket ARTIK BU DEĞİL (6 Eyl 18:10 UTC'den beri):**
Faz 4 merge'i (`42db22b`) `mobile-build` koşu **551**'i tetikledi ve
prerelease'teki `.aab` üzerine yazıldı — sürüm adı hâlâ 1.0.7 (bump henüz
yoktu) ama içerik Faz 2-4'lü, `versionCode` 551. Yani orada duran dosya ne
sahadaki 545'tir ne de 1.0.8; 1.0.4/467 dersinin aynısı. 1.0.8 adıyla
derlenen paket ancak sürüm PR'ı `main`'e girince oluşur.

**İçerik:** aşağıda "1.0.7 — 7 mobil commit". Ağırlık hata düzeltmesi; en
güçlüsü taş değiştirmede taslak taşların kaybolması (#452, motor).

---

## 1.0.6 (525) — PASİF (6 Eyl 2026'da 1.0.7 devraldı) — gönderim 4 Eyl 2026, 15:53 · Published 16:22'den önce

**Paket:** `mobile-latest` prerelease'indeki `kelimeki.aab`, koşu 525,
`711eaaa`'dan derlenmiş, release anahtarıyla imzalı (4 Eyl 10:36).

| | |
|---|---|
| İndirme | `https://github.com/alpcapa/kelimeki/releases/download/mobile-latest/kelimeki.aab` |
| Boyut | 63.210.820 bayt |
| SHA-256 | `96f176e64d79a622a2c33cb8e49588c9ce9f15ad13e6bb55060b0f99b4769aca` |
| Yüklendiği an | 4 Eyl 2026, 10:36:00 UTC (release varlığı) |

⚠ Bu SHA-256 **4 Eylül 10:36'daki** pakete ait. `mobile-latest` her mobil
derlemede üzerine yazıldığından, gönderimden önce indirdiğin dosyanın
özetini bununla KARŞILAŞTIR — tutmuyorsa arada yeni bir derleme olmuş
demektir ve gönderdiğin paket bu satırın anlattığı paket değildir.

**Sürüm adı (Console):** `1.0.6 (525)`

**Sürüm notları (`tr-TR`, 491/500 karakter):**

```
Yenilikler
• Oyun geçmişinde "Tekrar Oyna": biten bir Canlı oyunun aynı kadrosuyla rövanş daveti gönder.
• Skor kartında kafa kafaya oran çubuğu — bir rakibe karşı galibiyet/beraberlik/mağlubiyet dağılımın.
• Biten Canlı oyunlarda "Yeni" rozeti: sonucunu görmediklerin işaretli.
• Listelerde süresi bitmeye en yakın oyun en üstte.

Düzeltmeler
• iPad'de paylaşım penceresinin asılı kalması.
• Kafa kafaya oranında teslimlerin beraberlik sayılması.
• Terk edilen oyunun yanlış güne yazılması.
```

**Notlara giren commit'ler:** `c9f03fd` · `76a7151` · `a966dec` ·
`a33fdaa` · `d07c06d` · `711eaaa`.

⚠ **Notlara girmeyen iki değişiklik — ve biri hakkında YANLIŞ gerekçe
yazılmıştı (4 Eylül 2026'da düzeltildi):**

| PR | Gerçekte ne oldu | Notlara neden girmedi |
|---|---|---|
| #427 — "Yeni Canlı Oyun" çökmesi (`913c14f`) | `mobile/` altında **sıfır** dosya: `LiveGamesTab.tsx` + web CI kapısı | Doğru gerekçe: **web-only**, bu pakette yok |
| #426 — kafa kafaya avatarları 18 → 26 px (`1bfb997`) | `mobile/app/lib/src/ui/score/player_score_card_modal.dart` **DEĞİŞTİ** (16 satır) — yani pakete GİRDİ | Kozmetik (8 px'lik avatar); 491/500 karakterlik notta yer yoktu |

**Hata nasıl doğdu:** dosya listesi `git show --stat | grep mobile/` ile
okunmuştu ve `--stat` uzun yolları `.../lib/src/ui/score/…` diye kısalttığı
için o satır grep'e takılmadı. **Ders:** bir commit'in hangi alanlara
dokunduğunu `--stat` çıktısından grep'leme — `--name-only` kullan (o yolu
kısaltmaz). Sürüm notu YANLIŞ DEĞİL (o değişiklik zaten duyurulmayacak
kadar küçüktü), yalnızca gerekçesi yanlıştı.

**Cihaz doğrulaması:** APK (`711eaaa`) 4 Eylül'de cihazda koşuldu; §0-§4'ün
koşulabilir maddeleri geçti (ayrıntı: `cihaz-testi-log.md` → "FAZ B — İLK
GERÇEK CİHAZ TURU"). Kullanıcı kuralı sağlandı: *"apk ile test edip
sorunsuz olduğundan emin olmadan aab yapılmayacak."*

---

## Ne yapıldı — sürüm sürüm

**Bu bölüm 4 Eylül 2026'da eklendi**, kullanıcı sorusuyla: *"bu tabloda
nelerin yapıldığı bilgisi yok"*. Yukarıdaki kütük hangi PAKETİN yayında
olduğunu söylüyordu ama içeriğini tek satırlık etiketlerle geçiyordu.

**Yöntem — çıkarım değil, ölçüm:** her sürümün penceresi `pubspec.yaml`'ın
geçmişinden geliyor (hangi commit sürüm adını değiştirdi), pencereye düşen
commit'ler ise **mobil pakete gerçekten giren** dosyalara göre süzüldü:

```
git log --first-parent <önceki bump>..<bu bump> -- \
  mobile/app/lib mobile/app/android mobile/app/ios \
  mobile/app/assets mobile/kelimeki_core/lib
```

⚠ **Sadece `mobile/docs` değiştiren commit'ler listede YOK** — doküman
pakete girmiyor. ⚠ **`web + port` etiketi**, aynı commit'in `src/` altında
da dosya değiştirdiğini söyler (bu depoda çoğu düzeltme iki tarafa birden
gider); `yalnız port` ise değişikliğin tamamen Flutter tarafında olduğunu.

⚠ **Sürüm penceresi ile DERLEME anı aynı şey değil.** 1.0.5 ve 1.0.6 için
derleme sha'sı biliniyor (`4a0a29b`, `711eaaa`), o yüzden pencereleri orada
kesildi. Ötekilerde sınır bir sonraki sürüm bump'ıdır — yani son bir iki
commit teorik olarak o paketin derlemesinden SONRA girmiş olabilir.

### 0.1.0 — 16 mobil commit

*Pencere: 19 Ağu 02:15 → 23 Ağu 19:36*

**Play'e hiç yüklenmedi** — ama 16 mobil commit taşıyor ve hepsi 1.0.0
paketiyle sahaya çıktı. Öne çıkanlar: **ilk açılış tanıtım ekranı**
(`IntroScreen`, dört slayttan beşe, web'in karşılama katmanıyla hizalandı,
atlama yok), **yeni rütbe rozeti + kendi alt küme fontu** ve isim yanındaki
mühürler, en üst rütbenin adının **Tanrı → Kozmik** olması, k-lig sırasının
tek kaynağa (`k_lig_siralama` view'ı) indirilmesi, giriş sekmesi varsayılanı
("YZ tarafı boşken Arkadaşınla açılsın") ve iki dokunmatik jest hatası
(jokerin harfi kendiliğinden değişiyordu · titreşimli dokunuş kayboluyordu).

<details><summary>Commit dökümü (16)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `28b93ac` | 19.08.2026 | Tanıtım ikonları, yeni rütbe rozeti + fontu, isim yanı mühürler ve karşılama metin turu | web + port |
| `8a08499` | 19.08.2026 | Kozmetik metin/boşluk turu + hukuki metin ve doküman denetimi | web + port |
| `14ec7fb` | 19.08.2026 | Portun ilk açılış tanıtımı: IntroScreen (atlama yok) + Setup'ta Tanıtım linki | yalnız port |
| `0d75b98` | 19.08.2026 | Tanıtım ekranı: dört slayt web'in karşılama katmanıyla hizalandı | web + port |
| `958f1d3` | 19.08.2026 | Tanıtım ekranı: beş slayt, alt düğme kalktı, logo içerikle birlikte ortalanıyor | yalnız port |
| `478ffce` | 19.08.2026 | En üst rütbe: Tanrı → Kozmik (T → K), web + port | web + port |
| `e200c90` | 19.08.2026 | Port düzeltmeleri: footer telifi ortalandı, tanıtım 1./2. slayt dengelendi, X2/X3 legend'i yan yana | yalnız port |
| `53e423c` | 19.08.2026 | Tanıtım kromu 47 → 29 px: 1. slayt iOS Safari'de de sığıyor | yalnız port |
| `4a1d88a` | 19.08.2026 | Tanıtım: son satır leading'i kaldırıldı + boşluklar kırpıldı (~23px) | yalnız port |
| `f0f71e0` | 21.08.2026 | k-lig sırası tek kaynaktan: k_lig_siralama view'ı + OHP eşitlik bozucu | web + port |
| `6b35fb7` | 21.08.2026 | Oyun sonu kartı, kaynak hunisi, hata telemetrisi, admin üyeler tablosu ve hoş geldiniz e-postası | web + port |
| `bacbd9d` | 21.08.2026 | Canlı liste düşen istekte "oyunun yok" demesin + oyundan Setup'a dönüş görünür olsun | web + port |
| `20149e1` | 21.08.2026 | Giriş varsayılanı: YZ tarafı boşken "Arkadaşınla" açılsın | web + port |
| `3773ffb` | 22.08.2026 | test(mobile): kalan dört korumasız web↔port çiftini de kilitle | yalnız port |
| `0d4ccc1` | 22.08.2026 | Kaynak Hunisi: misafir hunisi (game_finishes/game_starts kaynak etiketi) | web + port |
| `c62e219` | 22.08.2026 | Dokunmatik jest hataları: joker harfi kendiliğinden değişiyordu + titreşimli dokunuş kayboluyordu | web + port |

</details>

### 1.0.0 — 28 mobil commit

*Pencere: 23 Ağu 19:36 → 29 Ağu 17:55*

**Mağazaya çıkan ilk sürüm adı — tek paket değil, 23-29 Ağustos arasında
art arda yüklenen BEŞ paket** (Submission 1-5). En kalabalık sürüm (28 mobil
commit). Dört blok hâlinde:

- **Mağaza kapısı:** imzalama + `.aab` üretimi, mağaza vitrini, hukuki statik
  sayfalar, **uygulama içinden hesap silme** (mağaza blokeriydi), `AD_ID`
  izninin kaldırılması, `/.well-known/assetlinks.json` parmak izi,
  onaylanmamış hesap süpürmesi.
- **Push + derin bağlantı** (`48f01a1`, "Sürüm B"): bildirim kanalı
  `IMPORTANCE_HIGH`, push token yaşam döngüsü, kanal parite testi.
- **Kapalı testten dönen dokunma isabeti paketleri** ("Sürüm A" ve "A2"):
  48 dp dokunma hedefleri, bırakma kararı için ayrı eşik, "Buradan başla"
  balonu, ıskalanan dokunuşun komşu taslağa yönlendirilmesi, "← Geri"nin
  ayrı satıra taşınması.
- **Performans ve çökme:** tahtanın HER KAREDE yeniden boyanması
  (`RepaintBoundary`) ve nömorfik dekorun raster önbelleğe alınması — oyun
  ekranının ağır çekimi buydu; ayrıca **release APK'da eksik `INTERNET`
  izni** (giriş ve tüm sunucu özellikleri ölüydü) ve kurucusu silinmiş
  oyunun (`created_by NULL`) Canlı listeyi düşürmesi.

Oyun kuralı da bu pencerede değişti: **kendi 4×4 bloğundaki desteksiz rakip
taşı artık bölge zincirini kesmiyor** (`18689eb`).

⚠ **In-App Update mekanizması bu sürümde YOKTU** — 1.0.0 kitlesinin
güncellenememesinin sebebi bu; bir kereye mahsus `app_config` eşiğiyle
süpürüldü (bkz. `mobile/CLAUDE.md` → "Güncelleme").

<details><summary>Commit dökümü (28)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `b4accee` | 23.08.2026 | Google Play yayını: imzalama, .aab, sürüm 1.0.0, mağaza vitrini, hukuki statik sayfalar | web + port |
| `f13af84` | 23.08.2026 | Onaylanmamış hesap süpürmesi: hatırlat, sonra sil | web + port |
| `4513c37` | 24.08.2026 | Admin kart başlıkları, hata telemetrisi gürültü filtresi ve mağaza öncesi sürüm/rota alanları | web + port |
| `d59306d` | 24.08.2026 | Cihaz dökümü artık girişli ziyaretleri de kapsıyor (device_visits) | web + port |
| `fafdcb2` | 24.08.2026 | Release APK'da eksik INTERNET izni: giriş ve tüm sunucu özellikleri ölüydü | yalnız port |
| `6e481b7` | 24.08.2026 | İki teknik borç ve elenen 8px eşiği kayda geçti | web + port |
| `18689eb` | 24.08.2026 | Bölge kuralı: kendi bloğundaki desteksiz rakip taşı zinciri kesmiyor | web + port |
| `71eb73a` | 24.08.2026 | Dokunma hedefleri 48 dp; "Yükleniyor…" okunur hâle getirildi (web + port) | web + port |
| `ee26383` | 24.08.2026 | "← Geri" ayrı satıra taşındı; açılış ve yükleme deneyimi her yerde aynı | web + port |
| `825451c` | 25.08.2026 | Taslak sürerken anlam açılmıyor; ıskalanan dokunuş komşu taslağa yönleniyor | web + port |
| `17b194f` | 25.08.2026 | Play imza parmak izi: /.well-known/assetlinks.json yayınla | yalnız port |
| `69d5478` | 26.08.2026 | Uygulama içinden hesap silme (ROADMAP madde 2, mağaza blokeri) | web + port |
| `53e401c` | 26.08.2026 | Kullanım Koşulları §2: hesabı kendin silme cümlesi (web + port) | web + port |
| `42a1f67` | 26.08.2026 | Hesap silme uyarısı kırmızı + kalın + ünlemli (web + port) | web + port |
| `c947b10` | 26.08.2026 | Canlı oyun listesi: kurucusu silinmiş oyun (created_by NULL) listeyi düşürüyordu | web + port |
| `4e9aac6` | 26.08.2026 | Hesap menüsü: k-lig satırı puan geç gelince açık menüde hiç belirmiyordu | yalnız port |
| `e7e1e79` | 26.08.2026 | Doküman bölünmesi + davet hataları görünür oldu + tanıtıma DEVAM düğmesi | web + port |
| `009d478` | 26.08.2026 | Sürükleme donması: tahta her karede yeniden BOYANIYORDU (RepaintBoundary) | yalnız port |
| `8d83ed6` | 26.08.2026 | Oyun ekranı ağır çekim: bir boyamanın MALİYETİ (nömorfik dekor raster önbelleği) | yalnız port |
| `5d8c549` | 26.08.2026 | "Buradan başla" balonu: ilk hamlenin nereye yapılacağı (web + port) | web + port |
| `f9c3846` | 27.08.2026 | Sürüm A: kapalı testten gelen dört düzeltme (dokunma hedefleri, Ara & Ekle, rozet, koltuk) | web + port |
| `24c5b0c` | 27.08.2026 | Sürüm A2: dokunma isabeti paketi — beş düzeltme (web + port) | web + port |
| `0651e5e` | 28.08.2026 | Titreşimli dokunuş kayboluyordu: bırakma kararı için AYRI eşik (web + port) | web + port |
| `48f01a1` | 28.08.2026 | Sürüm B: derin bağlantı kanalı + push bildirimleri (mağaza blokeri) + sözlük/görsel düzeltmeler | web + port |
| `6409458` | 28.08.2026 | Bildirim kanalı IMPORTANCE_HIGH + kanal parite testi + push token yaşam döngüsü | yalnız port |
| `b0cff6e` | 29.08.2026 | Cihaz testi turu: iki push hatası, sistem font ölçeği, offline profil ve görsel düzeltmeler | web + port |
| `0803b95` | 29.08.2026 | Bağlantı dönünce avatar yeniden denensin + 3.5 kaydı | yalnız port |
| `b1aa863` | 29.08.2026 | AD_ID izni kaldırıldı, gizlilik politikasına Google eklendi | web + port |

</details>

### 1.0.1 — 3 mobil commit

*Pencere: 29 Ağu 17:55 → 30 Ağu 13:43*

Tek amaçlı bir sürüm: **zorunlu güncelleme ekranının butonu çalışır hâle
geldi** (`UpdateRequiredScreen` → mağazaya yollama). 1.0.0'ın çıkışsız
ekranının çaresi.

⚠ Aynı gün eklenen **yaş/cinsiyet satırı GERİ ALINDI** (`a6a1776`,
revert #369) — yani bu pakete girmedi. Kütükte "üç commit" görünmesinin
sebebi bu; net içerik tek maddedir.

<details><summary>Commit dökümü (3)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `7dd56ad` | 29.08.2026 | Zorunlu güncelleme kullanılabilir hâle getirildi: sürüm 1.0.1 + mağaza butonu | yalnız port |
| `5b77159` | 29.08.2026 | Yaş/cinsiyet satırı tüm skor kartlarında (web + port) | web + port |
| `a6a1776` | 29.08.2026 | Revert #369 — yaş/cinsiyet satırı sıradaki işlerle birlikte yayına girecek | web + port |

</details>

### 1.0.2 — 6 mobil commit

*Pencere: 30 Ağu 13:43 → 31 Ağu 10:20*

**Play In-App Update** bu sürümle geldi — günlük güncelleme yolu. ⚠ Kod
1.0.2'nin İÇİNDE olduğundan sahadaki 1.0.0/1.0.1 kitlesi onu ancak bu
sürüme geçtikten SONRA görür.

Bildirim fazları 1-3 aynı pencerede kapandı: davet bildirimleri canlıya
alındı, **bildirime dokununca doğru yere gitme** ve Analytics'in ilk altı
olayı. Düzeltmeler: hayalet "Devam Eden Oyun" kartı, bekleyen oyun
sıralaması, header'da avatarın komşusunu boyaması, iPhone'da kaybolan pasif
skor kutusu kenarı (`outline` 0.5 → 1 px). Sözlüğe 5 kelime.

<details><summary>Commit dökümü (6)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `d3d4702` | 30.08.2026 | Faz 1 paketi + Play In-App Update — sürüm 1.0.2 | web + port |
| `37e68e4` | 30.08.2026 | Faz 2 (davet bildirimleri, canlıda) + kart/ikon cilası ve bir hata düzeltmesi | web + port |
| `afeb08d` | 30.08.2026 | Faz 3: bildirime dokununca doğru yere gitme + Analytics'in ilk altı olayı | yalnız port |
| `c9a4886` | 31.08.2026 | Header'da avatarın komşusunu boyaması + 5 yeni kelime + Faz 4 saha kayıtları | web + port |
| `d3d08a3` | 31.08.2026 | GameHeader: pasif skor kutusunun kenarı iPhone'da kayboluyordu (outline 0.5px → 1px) | web + port |
| `9a611b4` | 31.08.2026 | Hayalet "Devam Eden Oyun" + bekleyen oyun sıralaması + Üyeler başlık satırı sabit | web + port |

</details>

### 1.0.3 — 3 mobil commit

*Pencere: 31 Ağu 10:20 → 31 Ağu 23:08*

**Telemetriden çıkan iki çökmenin düzeltmesi** — sahada ölçülmüş, tahmin
değil: derin bağlantı rotası **11 cihazda** çökertiyordu ve rafta sınır dışı
bir erişim vardı. Ayrıca bildirim rozetinin gerçekten sıfırlanması
(ROADMAP #15) ve "kaç kişi hangi sürümde" ölçümünün açılması (#12).

<details><summary>Commit dökümü (3)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `c1c0437` | 31.08.2026 | Sürüm 1.0.3 — appVersion + pubspec birlikte artırıldı | yalnız port |
| `0783783` | 31.08.2026 | Bildirim rozeti gerçekten sıfırlansın (#15) + "kaç kişi hangi sürümde" ölçülebilsin (#12) | web + port |
| `b8d5e78` | 31.08.2026 | Telemetriden çıkan iki çökme: derin bağlantı rotası (11 cihaz) + rafta sınır dışı erişim | yalnız port |

</details>

### 1.0.4 — 2 mobil commit

*Pencere: 31 Ağu 23:08 → 1 Eyl 14:43*

Küçük bir telemetri turu: istemci hata **hız sınırı zamana bağlandı**
(#10), admin panelinde **platform filtresi** (#11), kaynak hunisine
"Bitiren Cihaz" kırılımı.

<details><summary>Commit dökümü (2)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `72278c3` | 31.08.2026 | Sürüm 1.0.4 — appVersion + pubspec birlikte artırıldı | yalnız port |
| `cec6cbc` | 01.09.2026 | Telemetri turu: hız sınırı ZAMANA bağlandı (#10) · panelde platform filtresi (#11) · huniye "Bitiren Cihaz" | web + port |

</details>

### 1.0.5 — 11 mobil commit

*Pencere: 1 Eyl 14:43 → 2 Eyl (derleme `4a0a29b`)*

**Tahta zoom'u:** boş kareye/çerçeveye çift dokunuşla 2× büyütme + parmakla
pan, üstüne merkez kareyi işaret eden **tek seferlik tanıtım balonu**. Tek
dokunuşlar birebir korunuyor.

**Yazı boyutu — üçüncü hata sınıfı (SARMA):** sabit genişlikli sütunlarda
metin ölçekle büyüyünce satır kırıyordu; bir kullanıcı bitirme modalında
`241` skorunu `24`/`1` diye okumuştu. Çözüm `ScaledCell`.

Mesaj kutusunun üstüne yönlendirme etiketi. Geri kalanı **APK cihaz
turlarından** dönen düzeltmeler: hamle puanı rozetinin kırpılması ve zoom'da
tahtanın dışına çizilmesi (rozet klibi transform'lu katmandaydı, işe
yaramıyordu), tahta alt şeridinin çevrimdışı hâli, k-lig sütunlarının
sarması, devam eden oyun kartının web'den ayrışması, zoom'da kalıcı çerçeve,
filigranların yazı ölçeğiyle bölgeyi taşırması, bölge çizgisinin kenarda
incelmesi.

<details><summary>Commit dökümü (11)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `f28b3da` | 01.09.2026 | Tahta zoom'u (1.0.5): çift dokunuşla 2× büyütme + parmakla pan | yalnız port |
| `db4ae31` | 01.09.2026 | Zoom, APK'dan gelen iki bulgu: bölge çizgisi kenarda incelmesin + kenarlar/boşluklar da çift dokunuş yüzeyi | yalnız port |
| `154cba8` | 01.09.2026 | Hamle puanı rozeti kırpılmasın (APK turu 3) + telemetri sınır notu | yalnız port |
| `f12f10e` | 01.09.2026 | Zoom tanıtım balonu (port): merkez kareyi işaret eden tek seferlik ipucu | yalnız port |
| `a238911` | 02.09.2026 | Yazı boyutu: sabit genişlikli sütunlarda sarma (bitirme modalı puanları bölünüyordu) | yalnız port |
| `df6fcce` | 02.09.2026 | Mesaj kutusunun üstüne yönlendirme etiketi (web + port) | web + port |
| `4a46900` | 02.09.2026 | Cihaz turu: üç bulgu (k-lig sütunları · devam eden oyun kartı · alt şerit) | web + port |
| `a3a7847` | 02.09.2026 | Hamle rozeti zoom'da tahtanın dışına çiziliyordu (web + port) | web + port |
| `d4d85be` | 02.09.2026 | Rozet klibi transform'lu katmandaydı — işe yaramıyordu | web + port |
| `1abbe23` | 02.09.2026 | Tahta alt şeridi + rozet kırpması: portu web ile hizala, çevrimdışı hâli düzelt | web + port |
| `4a0a29b` | 02.09.2026 | Zoom'da kalıcı çerçeve + filigranların yazı ölçeğiyle bölgeyi taşırması | yalnız port |

</details>

### 1.0.6 — 7 mobil commit

*Pencere: 3 Eyl (derleme sonrası) → 4 Eyl (derleme `711eaaa`)*

**Yenilikler:** oyun geçmişindeki aksiyon menüsüne **"Tekrar Oyna"** (biten
bir Canlı oyunun aynı kadrosuyla rövanş daveti), skor kartına **kafa kafaya
oran çubuğu** (+ avatarları 18 → 26 px), biten Canlı oyunlarda **"Yeni"
rozeti**, listelerde "süresi bitmeye en yakın olan üstte" sıralaması.

**Düzeltmeler:** iPad'de asılı kalan paylaşım penceresi, devam eden oyun
kartlarının iki sekmede ayrışması, kafa kafaya oranında teslimlerin
beraberlik sayılması, terk edilen oyunun yanlış güne yazılması.

<details><summary>Commit dökümü (7)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `c9f03fd` | 03.09.2026 | ROADMAP temizliği + iki gerçek hata: devam eden oyun kartlarının ayrışması ve iPad'de asılı kalan paylaşım | web + port |
| `76a7151` | 03.09.2026 | Liste sıralaması "bitmeye en yakın üstte" + madde 8 kapanışı (cihaz turu tamam) | web + port |
| `a966dec` | 03.09.2026 | Skor kartına kafa kafaya oran çubuğu + "Tüm Oyunlar" etiketi tekleşti | web + port |
| `a33fdaa` | 03.09.2026 | "Oyun Bitti (Yeni)" — biten Canlı oyunun haberi + sürüm 1.0.6 | web + port |
| `1bfb997` | 03.09.2026 | Kafa kafaya çubuğunun avatarlarını büyüt (18 → 26 px) | web + port |
| `d07c06d` | 04.09.2026 | Admin verisinde iki hata: terk kaydının tarihi ve kafa kafaya teslimi | web + port |
| `711eaaa` | 04.09.2026 | Oyun geçmişine "Tekrar Oyna" (rövanş) + FAZ B ilk gerçek cihaz turunun kaydı | web + port |

</details>


### 1.0.7 — 7 mobil commit

*Pencere: 4 Eyl (derleme `711eaaa` sonrası) → 6 Eyl (derleme `78383eb`)*

**Düzeltmeler:** taş değiştirmede **taslak taşların yok olması** (motor,
iki yeni golden) + senkron rafı yeniden sıralarsa seçimin düşmesi; hesap
menüsündeki k-lig puanının oturum boyunca **donması**; arka plandan dönüşün
"ekrana yeniden giriş" sayılması; skor kartındaki kafa kafaya çubuğunun
hizası; Hızlı Başlangıç'ın oyun sonu cümlesi. Görünmez: erişilemez `INIT`
action'ının kaldırılması.

<details><summary>Commit dökümü (7)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `f75a12c` | 04.09.2026 | Kurtarma: PR açılmadığı için main'e hiç girmemiş iki iş (arka plandan dönüş = ekrana giriş) | web + port |
| `19e17fe` | 04.09.2026 | Hızlı Başlangıç'ın oyun sonu cümlesi + ROADMAP: sıradaki sürüme binecekler | web + port |
| `7312eb8` | 04.09.2026 | Kafa kafaya çubuğu: yazılar bara yaklaştı, "TÜM OYUNLAR" barın hizasına oturdu | web + port |
| `b1b9daf` | 05.09.2026 | Taş değiştirme: taslak taşlar yok olmuyor + senkron seçimi düşürüyor | web + port |
| `91325d5` | 05.09.2026 | İnceleme 4. geçişi (temizlik): erişilemez spectating dalı ve INIT action'ı kaldırıldı | web + port |
| `45bec90` | 05.09.2026 | Hesap menüsündeki k-lig puanı bayat kalıyordu (menü 198 ↔ tablo 200) | web + port |
| `78383eb` | 06.09.2026 | Sürüm 1.0.7 — kapalı teste gönderilecek paket (yalnız sürüm adı) | yalnız port |

</details>

### 1.1.0 — 12 mobil commit (4'ü Android ikilisine giriyor)

*Pencere: `1abde38` (1.0.9'un paketi) → `a4c809b`. Komut:
`git log --oneline --first-parent 1abde38..a4c809b -- mobile/app mobile/kelimeki_core`*

⚠ **12 commit'in yalnızca DÖRDÜ `lib/` altına dokunuyor**, yani Android
paketinin içeriği bu dört satır. Geri kalanı `ios/` altında (Android'i
etkilemez), CI/fastlane'de (ikiliye girmez) ya da yalnızca `test/`te.
Sınıflandırma `git show --name-only` ile satır satır yapıldı — `--stat`
çıktısını grep'lemek yanıltır (1.0.6 → #426 vakası).

| sha | Ne | Pakete girer mi |
|---|---|---|
| `80f3769` | Onboarding Faz 2·3·5: bağlamsal ipuçları (vergi/çarpan/bölge), tanıtımı tekrar oynama, `tutorial_events` ölçümü | ✅ 9 dosya `lib/` |
| `46664f6` | "Kalan Taşlar" penceresi `myIndex` -1'de çöküyordu (port-only) | ✅ 1 dosya |
| `bc18730` | Arkadaşlar modalı "davet" diline geçti (sekmeler + içerideki metinler) | ✅ 3 dosya |
| `a4c809b` | İlk TestFlight turunun üç bulgusu: hiç oynanmamış oyunun bulut kaydı · tanıtım rozetleri · yapışık `OYUNU BAŞLAT` (+ sürüm 1.1.0) | ✅ 5 dosya |
| `61b278a` | iOS Firebase yapılandırması (`GoogleService-Info.plist`) | ⛔ yalnızca `ios/` + bir yorum |
| `9e65b7b` · `a0dc9dc` | iOS entitlements, bildirim kanalı, `Info.plist` iPad yönelimleri | ⛔ `ios/` (TestFlight'a girer, Play'e girmez) |
| `ef28e7b` · `1df055e` · `1755311` · `ecbbbaa` | Mac'siz imzalama zinciri + mağaza ekran görüntüsü boru hattı | ⛔ yalnızca CI/fastlane |
| `2015ab6` | iPad düzen kapısı (`ipad_layout_test.dart`) | ⛔ yalnızca `test/` |

### 1.0.9 — 2 mobil commit (+ sürüm adı)

*Pencere: `f4de936` (1.0.8'in paketi) → `main`. Komut:
`git log --oneline f4de936..origin/main -- mobile/app mobile/kelimeki_core`*

**Yenilik — tek konu:** "oynayarak öğren" tanıtımının port ikizi ve onun
cihaz/tarayıcı turu. Ayrıntı yukarıda, "1.0.9" bölümünde.

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `4f5d31f` | 07.09.2026 | Onboarding Faz 4 — tanıtımın port ikizi: `ui/tutorial/` (senaryo + ekran), kapı (`util/onboarding.dart`, `FlagsStore.seenTutorial`), `BoardWidget.targets`/`coach`, `RackWidget.highlight`, `ui/game/drag_feel.dart` (üç ekranın ortak sürükleme hissi) | web + port |
| `e2b6cfe` | 07.09.2026 | Tanıtımın tarayıcı turu: karşılama penceresi, balon hiza hatası (Stack gevşek kısıt), punto/iki satır, OYNA okunun hedefi, raf balonunun şeridi örtmemesi, "bölge" terimi | web + port |

⚠ `c235b25` (#483, Faz 1) komutun çıktısında görünür ama pakete GİRMEZ:
`mobile/` altında yalnızca bir test dosyasına dokundu.

### 1.0.8 — 8 mobil commit

*Pencere: 6 Eyl (derleme `78383eb` sonrası) → `f4de936` (7 Eyl). Komut:
`git log --first-parent 78383eb..dd55ae0 -- mobile/app/lib
mobile/kelimeki_core/lib mobile/app/pubspec.yaml`*

**Yenilik — tek konu, ROADMAP #23 seviyeli YZ, Faz 2'den 5'e:** Yapay Zeka
oyununda **Zorluk** seçici (Kolay · Normal · Zor); Kolay'da YZ en iyi 4
hamleden rastgele birini oynar (`aiLevelTopN`), Zor'da GENİŞ arama
(`aiLevelSearch`: kanca hücresinden paralel diziş + çok çapalı kelime —
`reducer_ai2_zor` golden'ı); k-lig puanı seviyeye göre; üç renkli rozet
üç kart + devam eden kartı + tahta şeridi; seçici altı açıklama; kart altı
puan satırı; `games.ai_level` yazılır ve okunur; rövanş seviyeyi taşır;
yardım ekranına zorluk paragrafı. Normal'de hiçbir şey değişmedi
(golden'lar bayt-eş).

<details><summary>Commit dökümü (7)</summary>

| sha | Tarih | Ne | Kapsam |
|---|---|---|---|
| `fb5eb51` | 06.09.2026 | ROADMAP #23 Faz 2: YZ seviye motoru — findAIMoves/pickTopMove + aiLevelTopN, GameState.aiLevel, golden sıfır fark | web + port |
| `a47c3d2` | 06.09.2026 | ROADMAP #23 Faz 3: web ürün yüzeyi — portta yalnızca `league_points.dart` imzası | web + port |
| `42db22b` | 06.09.2026 | ROADMAP #23 Faz 4: YZ zorluğu portta — ZORLUK seçici, seviyeli k-lig puanı/rozet üç kartta, games.ai_level, parite testi | web + port |
| `5a540cb` | 06.09.2026 | Sürüm 1.0.8 — yalnız sürüm adı (`pubspec.yaml` + `env.dart`) | port |
| `7a7bc26` | 06.09.2026 | Zorluk seçicisinin açıklaması: her seviyede, kullanıcıya hitapla, puanı leaguePoints'ten | web + port |
| `df26f46` | 07.09.2026 | Zorluk rozeti üç renk + tahta şeridi + seçici stili; kart altı hizalı puan satırı | web + port |
| `dd55ae0` | 07.09.2026 | ROADMAP #23 Faz 5: Zor motoru = geniş arama, seçici web+portta açık; seviye açıklamasında ikincilik + misafir notu; "Nasıl oynanır?" boşlukları | web + port |
| `f4de936` | 07.09.2026 | Misafir Setup boşluk eşitlemesi (link altı 16px) + açıklama metninde nokta cümlenin sonunda | web + port |

</details>

---

## Bir sürüm yüklendiğinde ne yapılır

1. **Kütüğe satır ekle** — sürüm, `versionCode`, `sha`, yükleme tarihi.
   `versionCode` ile `sha`yı BİRLİKTE yaz: sahadaki bir ekran
   görüntüsündeki `Derleme <sha>` satırını Console'daki kayda bağlamanın en
   kısa yolu bu.
2. **`.aab`nin SHA-256'sını yaz** — indirdiğin anda. `mobile-latest` her
   mobil derlemede ÜZERİNE yazıldığından "şu an orada duran paket" ile
   "Play'e yüklediğin paket" birkaç saat sonra aynı şey olmayabilir.
3. **Bir önceki sürümün durumunu güncelle** (yayında → pasif).
4. **"Ne yapıldı — sürüm sürüm"e bir bölüm aç** — özet + commit dökümü.
   Dökümü elle yazma, o bölümdeki `git log --first-parent … -- mobile/app/lib
   …` komutunu koş; "hangi commit gerçekten pakete girdi" sorusunun tek
   dürüst cevabı bu. ⚠ Bir commit'in dokunduğu alanları `--stat` çıktısından
   grep'leme, `--name-only` kullan (bkz. 1.0.6 → #426 vakası).
5. **Sürüm turunu `ROADMAP.md`'de kapat**, kapanınca arşive taşı — bu dosya
   turu değil PAKETİ tutar.
6. **CSV kütüğünü de güncelle** (`mobile/docs/surumler/`) — Play'e yükleme
   `surumler-android.csv` + `gonderimler-android.csv`'ye, TestFlight'a
   yükleme `surumler-ios.csv` + `gonderimler-ios.csv`'ye, commit dökümü
   `degisiklikler.csv`'ye. ⚠ iOS satırı `main`'e HER push'ta doğuyor;
   gruba dağıtılmayan build'ler de yazılır, yoksa "616 mı 620 mi" sorusu
   her turda yeniden sorulur. Sütun sözlüğü ve süzgeç komutları o
   klasörün `README.md`'sinde.

## İnceleme süresi

| Sürüm | Gönderim | Yayın | Süre | Kaynak |
|---|---|---|---|---|
| 1.0.2 (435) | 30 Ağu 15:29 | 15:39 | **10 dk** | Console |
| 1.0.5 (501) | 2 Eyl 17:24 | ~17:58 | **~34 dk** | Console (gönderim) + release satırının "Last updated"ı |
| 1.0.6 (525) | 4 Eyl 15:53 | ≤ 16:22 | **≤ 29 dk** | Console (gönderim) + 16:22'de "Published" görüldü |
| 1.0.8 (569) | 7 Eyl 13:28 | ≤ 13:57 | **≤ 29 dk** | Console (gönderim) + 13:57'de "Published" bildirildi (Console'un yayın saati okunmadı) |
| 1.0.9 (581) | 8 Eyl 08:41 | ≤ 09:10 | **≤ 29 dk** | Console (gönderim) + 09:10'da "Published" bildirildi (Console'un yayın saati okunmadı) |
| **1.1.0 (627)** | 11 Eyl 08:01 | ≤ 08:33 | **≤ 32 dk** | Console (gönderim) + 08:33'te "Published" bildirildi (Console'un yayın saati okunmadı) |
| **1.1.0 (659)** | 12 Eyl ≤ 12:24 | ~13:42 | **~78 dk** | ⚠ İKİ UÇ DA KULLANICININ BİLDİRİMİ, Console'un kendi kaydı OKUNMADI: 12:24'te `In review` görüldü, 14:12'de *"yarım saat önce canlıda"* dendi. Bu satır bir ÖLÇÜM değil, iki bildirimin arası — diğer satırlarla aynı güvende DEĞİL |
| **1.1.2 (831)** | 1 Eki ~21:41 UTC | 21:56 UTC (00:56 TSİ) | **~15 dk** | Yayın: Console (kullanıcı okudu) · gönderim: yükleme ~21:28 + "13 dk sonra incelemeye gidiyor" (kullanıcı bildirimi, tahmini) |

⚠ **DÜZELTME (4 Eylül 2026):** bu bölüm daha önce 1.0.5 için **"≈23 dakika
(~14:40 → ~15:03)"** diyordu. O rakam Console'dan değil kullanıcının
bildirdiği anlardan türetilmişti ve **YÜKLEME ile GÖNDERİMİ karıştırıyordu**:
Console'a göre paket 14:22'de YÜKLENDİ ama incelemeye 17:24'te GÖNDERİLDİ.
İkisi arasında üç saat var. Doğru süre ~34 dk.

**Ders:** `.aab`yi yüklemek onu incelemeye sokmaz. Süreyi ölçerken
"Submission activity"deki **gönderim** anını al, paket listesindeki yükleme
anını değil.

⚠ **1.0.6'nın süresi bir ÜST SINIR, ölçüm değil.** Console'un "Submitted"
sütunu gönderim anını verir ama YAYIN anını satırın kendisi göstermiyor;
elimizdeki tek şey 16:22'de çekilen ve satırı "Published" gösteren ekran
görüntüsü. Yani inceleme 29 dakikadan KISA sürmüş, ne kadar kısa
bilinmiyor. Kesin süre satırın ok işaretine girilerek okunabilir —
okunmadı.

Çıkarım: "10 dakika" bir kural değil **alt sınır**; üç ölçümün üçü de
(10 dk · ~34 dk · ≤29 dk) yarım saat bandında. Yarım saati normal say ve
"yayınlanmadı herhâlde" teşhisini bir saatten önce kurma.

⚠ **Published ≠ testçinin telefonunda.** Kapalı testte paket yayınlansa bile
testçiye ulaşması için ayrı koşullar var; ayrıntı ve çare (opt-in linkine
tekrar girme) `build-and-distribution-log.md` → "Kapalı test" bölümünde.
