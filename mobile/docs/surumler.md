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

- **25 Ara 2026:** #1134 (yalnız test satırı) `main`'e mobil dosya soktu → koşu 1136: `mobile-latest` 1.2.0 olarak EZİLDİ (`7abea0f`; mağazadaki 1081 paketi DEĞİL), TestFlight adımı kırmızı (1.2.0 kapalı; beklenen). Kullanıcı kararı: sürüm numarası kesim gününe kadar yükseltilmez; kesim için **Pazar 27 Ara** konuşuldu ("belki").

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

### 🧊 KOD DONDU · 🔒 Freeze kalkınca — MERGE PLANI → `surumler-arsiv.md`

İkisi de 12-25 Eylül 2026'nın 665 dondurmasına ait, tarihli ve kapanmış (merge turu 25 Eylül'de bitti). 17 Aralık 2026'da satırları değişmeden `mobile/docs/surumler-arsiv.md`'ye taşındı; kural (yukarıdaki üç cümle) ve "YAYIN SIRASI" burada.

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

## 1.2.2 — BEKLEYEN (28 Aralık 2026, kullanıcı: *"Evet 1.2.2 olacak"*)

- **#1143** `[Sonraki sürüm]` (taslak): iOS derlemesi `xcode-27` runner'ında (ROADMAP #50) + `appVersion`/`pubspec` **1.2.2+1**. Merge sonrası bak: imzalı TestFlight yüklemesi (PR'da koşmaz) ve iOS 27 cihaz denemesi.

## 1.2.1 — KESİM (27 Aralık 2026, kullanıcı: *"Kesime başla"*)

**Kesim:** `appVersion`/`pubspec` **1.2.1+1**. On taslak PR TEK entegrasyon PR'ında, tek squash (tek mobil derleme, tek TestFlight build'i): #1085 · #1081 · #1092 · #1094 · #1102 · #1120 · #1124 · #1128 · #1133 · #1135. Kaynak PR'lar "içinde" notuyla kapatılır. Çakışmalar yalnız belgelerdeydi (`ROADMAP.md`, `mobile/TESTING.md`, parça günlüğü); iki taraf da korundu.
- **Kesim öncesi ölçüm (birleşik ağaç):** motor 6933/0 · `flutter test` 1466/1466 · `flutter analyze` hata/uyarı 0 · lint, build, tüm `verify-*` · Playwright 97/97 · golden'lar güncel.
- **Kesim anında cihazda denenmemişti.** Tur listesi: `mobile/TESTING.md` §44 · §45 · §46 · "Canlı oyun formu — arkadaş şeridi" · `mobile/docs/testing-mini-oyunlar.md` (rekor, 4×4 süresi, Kelime Avı klavyesi) · iPad "← Geri".
- **`main`:** #1138 squash `216eb9d`, koşu **#1141** → build/versionCode **1141**. TestFlight yüklemesi ✅ (iOS işi 07:27 UTC bitti). `.apk`/`.aab` 07:03 UTC. Web `kelimeki.com` sha `216eb9d` (curl ile okundu). Kullanıcı: *"Testflight ok"*; Android `.apk` turu bildirilmedi.
- 🍎 **iOS GÖNDERİLDİ — 27 Ara 11:35 TSİ:** `1.2.1 (1141)` · Waiting for Review · Submission ID `b4115d9b-e0fd-40e7-afa8-d4e780bf0572` (ASC ekran görüntüsünden OKUNDU).
- 🤖 **Play GÖNDERİLDİ — 27 Ara 11:40 TSİ:** Production · `1.2.1 (1141)` · Start full rollout · **Submission 33** · In review (Console ekran görüntüsünden OKUNDU). SÜRÜM SENKRONU sağlandı. → ✅ **Play YAYINDA — 27 Ara 12:00 TSİ** (Console ekran görüntüsünden OKUNDU; gönderimden 20 dk). 
- 🍎 **iOS YAYINDA — 27 Ara 22:44 TSİ:** Waiting for Review 11:35 → In Review 22:36 → Pending Developer Release 22:43 → Ready for Distribution 22:44 (TSİ; ASC History ekran görüntüsünden OKUNDU; elle yayın). Kuyruk 11 sa 1 dk, inceleme 7 dk. **1.2.1 (1141) İKİ MAĞAZADA, AYNI GÜN** → mobil merge donması KALKTI.
- **Cihaz (kullanıcı, 27 Ara):** TestFlight 1.2.1 kuruldu; iPad ilk anda eski sürümü gösterdi (4×4 5:00, rekor 31), güncellenince düzeldi (*"Düzeldi"*). Sunucudaki rekor 40/30 ile iPhone aynıydı.
- **What's New / Play sürüm notu (`tr-TR`, TASLAK — mağazaya girilince "as-built" diye işaretle):**
```
• Canlı oyun kurarken arkadaşların artık yana kayan şeritte; Davet Gönder hep görünüyor.
• Harf Ağı ve Kelime Avı rekorun hesabında: web ve uygulamada aynı.
• Harf Ağı 4×4 süresi 4 dakika; açılışta puan tablosu.
• Kelime Avı klavyesi büyüdü.
• Canlı oyun, sohbet ve Harf Ağı'nda hata düzeltmeleri.
```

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

## 1.1.8 ve öncesi — kapanmış sürüm bölümleri → `surumler-arsiv.md`

17 Aralık 2026'da satırları ve başlıkları değişmeden `mobile/docs/surumler-arsiv.md`'ye taşındı (bu dosya her kesimde baştan sona okunuyor; kapanmış paketlerin anlatısı ~70 KB'tı). Paketlerin kendisi yukarıdaki **Kütük**te kalıyor. Bir `surumler.md → "X"` atfı burada yoksa arşivdedir — taşınan başlıklar:

- 1.1.8 — KESİM (7 Aralık 2026)
- 1.1.7 — KESİM (26 Kasım 2026)
- 1.1.6 — KESİM (9 Kasım 2026)
- 1.1.5 — KESİM (2 Kasım 2026)
- 1.1.4 — HAZIRLIK (15 Ekim 2026; kesim 19 Ekim)
- 1.1.3 — KESİLDİ (11 Ekim 2026, build 875)
- 1.1.2 (831) — ✅ İKİ MAĞAZADA YAYINDA (2 Eki 2026)
- 1.1.1 (723) — ✅ İKİ MAĞAZADA YAYINDA (26 Eyl 2026)
- 1.1.0 (665) — ✅ İKİ MAĞAZADA YAYINDA (Play production 24 Eyl 2026)
- 1.1.0 (659) — ✅ YAYINDA (kapalı test/Alpha, 12 Eyl 2026)
- 1.1.0 (627) — ✅ YAYINDA (kapalı test/Alpha, 11 Eyl 2026)
- 1.0.9 (581) — ✅ YAYINDA (kapalı test/Alpha, 8 Eyl 2026)
- 1.0.8 (569) — ✅ YAYINDA (kapalı test/Alpha, 7 Eyl 2026)
- 1.0.7 (545) — PASİF (7 Eyl 2026'da 1.0.8 devraldı) — gönderim 6 Eyl 2026; saat ölçülmedi
- 1.0.6 (525) — PASİF (6 Eyl 2026'da 1.0.7 devraldı) — gönderim 4 Eyl 2026, 15:53 · Published 16:22'den önce

## Ne yapıldı — sürüm sürüm → `surumler-arsiv.md`

0.1.0 → 1.1.0 arası her paketin içine giren mobil commit'lerin dökümü (4 Eylül 2026'da eklendi, ölçüm yöntemiyle birlikte). 17 Aralık 2026'da satırları değişmeden `mobile/docs/surumler-arsiv.md`'ye taşındı. Yeni paketlerin içeriği kesim bölümlerinde ve `surumler/degisiklikler.csv`'de.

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
