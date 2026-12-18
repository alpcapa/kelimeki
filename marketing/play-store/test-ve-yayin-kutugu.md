# Play Console — 12 tester + 14 gün sayacı ve Production ilk yayın kütüğü

> `marketing/play-store/console-formlari.md`'den 18 Aralık 2026'da BİREBİR taşındı (boyut bütçesi; kesme noktası içeriğin türü: orası "Console'a ne yazılacak" cevap kağıdı, burası tarihli operasyon kütüğü — sayaç, onay, ilk yayın, #19 vakası). Bölüm numaraları (`§7`, `§7.5`) ve alt başlıklar DEĞİŞMEDİ; dışarıdan `console-formlari.md §7`/`§7.5` atfı çok (kod yorumu `src/utils/storeLinks.ts` dahil) — ana dosyada aynı başlık + işaretçi satırı duruyor.


## 7. 12 tester + 14 gün

**Şart:** kapalı testte **en az 12 tester**, **kesintisiz 14 gün** kayıtlı.
Sayaç "yükledim" ile değil, **12 kişi opt-in olduğunda** işlemeye başlıyor.

| Tuzak | Ne yapmalı |
|---|---|
| Listeye eklemek YETMEZ | Her tester **opt-in bağlantısına tıklayıp kabul etmeli** |
| **Google tester'lara MAİL ATMIYOR** | Listeye eklemek yalnızca yetkilendiriyor; daveti geliştirici kendi kanalından gönderir |
| **Linke tıklayan otomatik katılmaz** | Liste bir izin listesi. Listede olmayan biri linkte "bu test sana açık değil" görür. |
| Link her zaman orada DEĞİL | 25 Ağustos'ta yoktu, 26 Ağustos'ta (liste 11 kişiyken, 372 incelemedeyken) vardı — §6.5'teki tablo. Kapısının ne olduğu ölçülmedi; görmüyorsan kanalda işlenmiş bir sürüm olduğundan emin ol |
| **İki ayrı link var** | *Join on Android* (Play uygulaması üzerinden) ve *Join on the web*. Kişiye telefonundaki Play hesabıyla açacağı için Android linkini vermek daha az aksaklık çıkarır |
| ⚠ **Linki DOĞRU KANALDAN kopyala** | *Internal testing* ve *Closed testing → Alpha* sayfalarının İKİSİNDE de aynı başlıklı "How testers join your test" bölümü var. Internal'dan kopyalanan link Play'de **"App not available — your account hasn't yet been invited to participate in this app's _internal testing_ program"** veriyor. **İpucu mesajın içinde: "internal" yazıyorsa yanlış sayfadasın.** 26 Ağustos 2026'da ölçüldü, doğru sayfadan kopyalanınca çalıştı |
| ⚠ **Mağaza adresini ELLE yazma** | `play.google.com/store/apps/details?id=com.kelimeki.kelimeki` herkese açık vitrin adresi; production sürümü olmadığı sürece (Dashboard: *Production: Inactive*) **404** veriyor — "istenen URL bu sunucuda bulunamadı". Bu bir yetki/tester sorunu DEĞİL, sayfanın hiç var olmaması. Her zaman **Copy link** kullan. ⚠ **13 Eyl 2026'da production ERİŞİMİ onaylandı — bu ölçüm DEĞİŞMEDİ:** vitrin, production kanalına bir sürüm yayınlanana kadar 404 |
| Adres, kişinin TELEFONUNDAKİ Play hesabı olmalı | En sık aksaklık: iş adresi verilir, telefonda başka Gmail açıktır. Sorulacak soru "hangi adresi istersin" değil, "telefonunda hangi hesap açık" |
| Biri çıkarsa sayaç kırılır | **15-20 kişi topla**, 12 tabandır |
| Adresler Google hesabı olmalı | Gmail ya da Google'a bağlı bir adres; şirket/okul adresi olabilir ama Play hesabı olmalı |
| Cihazdaki eski CI `.apk` | **Tester'lar için sorun değil** — kimseye `.apk` gönderilmedi (§5). Yalnızca geliştirme cihazında var |
| Production başvurusu geri bildirim soruyor | Tester'lardan **yazılı geri bildirim topla** — başvuruda "nasıl test ettirdin" sorusu var |
| **Play'den kuran testerda `kelimeki.com` linkleri UYGULAMAYI açar** | 25 Ağustos 2026'dan beri beklenen davranış (`assetlinks.json` yayında, §6.6). Tarayıcıda açmak isteyen Ayarlar → Uygulamalar → Kelimeki → *Varsayılan olarak aç*'tan kapatabilir. CI `.apk`'sında GEÇERSİZ — o derleme farklı anahtarla imzalı |

### İlerleme sayacı track sayfasında DEĞİL (28 Ağustos 2026, ölçüldü)

Kullanıcı sordu: *"12 kişi oldu mu, test süresi başladı mı? Console'da geçen
gün bulmuştum ama şimdi bir türlü bulamıyorum."* İki sayfa açıldı ve
**ikisinde de sayaç yok** — bu bir "bulamadım" değil, ölçülmüş bir yokluk:

| Sayfa | Ne gösteriyor | 12/14 ilerlemesi |
|---|---|---|
| `Closed testing - Alpha` (track) | `Active · Latest release: 1.0.0 (405) · 177 countries/regions`; sekmeler **Releases / Countries·regions / Testers** | **YOK** |
| Aynı track → **Testers** sekmesi | `Email lists` → liste `Kelimeki Testers`, **Users: 56**; `Feedback URL or email address` = `destek@kelimeki.com` | **YOK** |

⚠ **Testers sekmesindeki sayı OPT-IN sayısı değil, İZİN LİSTESİ sayısıdır.**
56 adres davetli; kaçının gerçekten "Become a tester" dediği bu ekranda
görünmüyor. §7'nin ilk tuzağı ("listeye eklemek yetmez") tam olarak bu
yüzden var — ve listenin 56'ya çıkmış olması sayacın başladığı anlamına
GELMİYOR.

### ✅ SAYACIN YERİ BULUNDU: Dashboard → Production kartı (28 Ağustos 2026)

**Sol menü → `Dashboard` → sayfayı aşağı kaydır → `Production` başlığı →
`Apply for access to production` kartı.** Test menüsünde DEĞİL — aranan yer
burası, bir daha kaybolmasın.

Kart üç maddelik bir kontrol listesi ve ilerlemeyi kendisi yazıyor
(28 Ağustos 2026, 08:56'da okundu):

| Adım | Durum |
|---|---|
| Publish a closed testing release | ✅ üstü çizili |
| Have at least 12 testers opted-in to your closed test | ✅ üstü çizili |
| Run your closed test with at least 12 testers, for at least 14 days | ⏳ *"**12 testers have currently been opted in for 1 day**"* |

`Apply for production` butonu şart tamamlanana kadar **gri/pasif**. Kartta
ayrıca **`Preview questions`** bağlantısı var — başvuru soruları 14 gün
dolmadan okunabiliyor, cevaplar bu pencerede hazırlanmalı.

**Kartın yazdığı sayı: 12.** İzin listesinde **56 adres** var.

✅ **KAPANDI (6 Eylül 2026) — 12 bir TAVAN.** Kullanıcı Console'a bakarak
kapattı: *"12 kişi Tavan, google daha fazla olsa bile gerçek sayıyı
göstermiyor."* Yani kart `min(gerçek, 12)` gösteriyor.

Bu bölüm iki kez yanlış yazıldı, iki farklı yönde — ikisi de aynı kök
hatadan, **Console'a bakmadan Console hakkında hüküm kurmaktan**:

1. Önce *"Ölçülen kritik gerçek: sayı TAM 12, yani pay YOK"* yazıyordu; bu
   bir ölçüm değil bir OKUMAYDI. Kullanıcı 2 Eylül'de itiraz etti
   (*"12'den fazla katılım olduğunu düşünüyorum"*) ve haklı çıktı.
2. Sonra iki tez yan yana bırakıldı ve ayırt edici gözlem olarak *"sayının
   12'nin ÜSTÜNE çıktığının bir kez görülmesi"* işaret edildi. **O gözlem
   hiçbir zaman gerçekleşemezdi** — tavan tam da onu engelliyor. Yöntem
   baştan kusurluydu.

**Pratik sonucu — kartın sayısı bir kapasite ölçüsü DEĞİL:** şartın
sağlandığını (≥12) söyler, ama kaç kişi olduğunu ve payın ne kadar
olduğunu söyleMEZ. Dolayısıyla *"biri düşerse eşiğin altına iner miyiz"*
sorusu **kartla yanıtlanamaz**; gerçek katılım için Test → Closed testing →
(track) → **Testers** (izin listesi) ve **Statistics** (indirme)
sekmelerine bakılmalı. §7'nin "15-20 kişi topla, 12 tabandır" tavsiyesi
aynen geçerli — pay artık görünmediği için daha da değerli.

**Sayaç 27/28 Ağustos'ta başladı, 14. gün ~10 Eylül 2026.** (Console'un günü
tam olarak nasıl saydığı — opt-in anı mı, gün sonu mu — ölçülmedi; ±1 gün
kabul et ve tarihi kartın kendi metninden takip et.)

**Not — "Latest release: 1.0.0 (405)"** burada da görünüyor ama yanında
"1 version code" yazıyor ve o kod **407**. Sürüm adı serbest metin bir
etikettir, paket değişince güncellenmez (ayrıntı: `ROADMAP.md` → "Sürüm
sıralaması" §3).

### ✅ SAYAÇ DOLDU, BAŞVURU GÖNDERİLDİ — 10 Eylül 2026, 15:26

→ **SONUÇ: ONAYLANDI** (13 Eylül 2026, 00:14) — bu bölümün sonundaki
"PRODUCTION ERİŞİMİ ONAYLANDI" başlığına bak. Aşağısı başvurunun kendisi;
ret gelseydi buradan devam edilecekti, artık ARŞİV değeri taşıyor.

Kart üç şartı da çizili gösterdi ve `Apply for production` butonu AKTİF oldu
(09:35'te görüldü). Başvuru aynı gün **15:26**'da gönderildi; Console'un
kendi yazdığı: *"We're reviewing your application form. We'll email the
account owner with an update. **This usually takes 7 days or less**, but may
occasionally take longer."* — yani sonuç `destek@kelimeki.com` kutusuna
düşecek (§8), Console'da bir bildirim beklenmemeli.

⚠ **Form ÜÇ sayfa, dokuz soru ve her serbest metin alanı 300 KARAKTER**
(kelime değil). Bu ölçü önceden bilinmediği için ilk hazırlanan cevaplar
üç katı uzunluktaydı ve baştan yazıldı. Yeniden başvuru gerekirse
aşağıdaki metinler sınırın altındadır.

⚠ **`Preview questions` hiç açılmadı** — sorular ancak `Apply`'a basınca
görüldü. Bir sonraki uygulamada kartı görür görmez o linki aç.

#### Verilen cevaplar (ret gelirse buradan devam edilir)

**Sayfa 1 — About your closed test**

| Soru | Cevap |
|---|---|
| How did you recruit users for your closed test? | *Friends, family and acquaintances who play word games - no paid provider. Google does not email testers, so I invited 56 people one by one over WhatsApp with the opt-in link and followed up personally. 12+ opted in and stayed enrolled for the full 14 days.* (256) |
| How easy was it to recruit testers? | **Difficult** — gerekçe veri: 12 opt-in için 56 davet |
| Describe the engagement you received | *24 testers played 641 games. All features were used: solo games against the AI, 38 friend matches (1,294 moves), 76 in-game chat messages and 21 friend requests. Usage matched real play - multi-day async matches, not one-off launches.* (234) |
| Summary of the feedback + how collected | *Collected through an in-app feedback form (8 messages), our support inbox destek@kelimeki.com (set as the track feedback address) and WhatsApp messages from testers. Themes: positive reception of the core game, requests for missing Turkish words, and praise for the new AI difficulty levels.* (291) |

**Sayfa 2 — About your game**

| Soru | Cevap |
|---|---|
| Who is the intended audience? | *Turkish-speaking word game players, 13+, matching the target audience we declared in App content. Mostly adults who already play Scrabble-style or daily word games and want one built for Turkish. Not directed at children. No ads and no in-app purchases.* (253) — ⚠ bilerek §3.6'nın beyanıyla AYNI (13+, çocuklara yönelik değil); iki beyan çelişmemeli |
| Describe what makes your game stand out | *It is not a Scrabble clone. On a 13x13 board each player owns a corner and grows a territory with their own tiles; playing into a rival's territory hands part of your score to them - a territory tax. So every move is two decisions: points, and ground. Turkish dictionary from TDK.* (280) |
| Installs expected in first year | **0 - 10K** — tek dil, ağırlıklı tek ülke, reklam bütçesi yok, o gün 52 kayıtlı üye. `I don't know` daha güvenli görünüyor ama zayıf cevap; yardım metni bu bölümün uygunluğu ETKİLEMEDİĞİNİ zaten yazıyor |

**Sayfa 3 — Production readiness**

| Soru | Cevap |
|---|---|
| What changes did you make based on the closed test? | *Nine updates (1.0.1-1.0.9). A tester using large system text read a score of 241 as 24/1, so we rebuilt text scaling. We also added double-tap board zoom for small screens, fixed a tile-swap bug that lost placed tiles, fixed crashes caught by our telemetry, and added AI difficulty levels.* (289) |
| How did you decide it is ready for production? | *Bug reports stopped: by the end of the test feedback was about words and difficulty, not defects. Telemetry is monitored daily and the only events still logged are transient backend timeouts, handled in-app, not crashes. 641 games over 14 days on real devices confirmed it.* (273) |

#### Cevapların dayandığı ÖLÇÜMLER (canlı veritabanı, 27 Ağu → 10 Eyl 2026)

Uydurulmadı; başvuru günü tek tek sorgulandı. Ret gelip yeniden yazılması
gerekirse aynı sorgular tekrarlanmalı, bu sayılar KOPYALANMAMALI:

| Ne | Değer |
|---|---|
| Oyun | **641** · oynayan **24** kişi |
| Canlı oyun | **38** masa · **1.294** hamle |
| Sohbet mesajı | **76** |
| Arkadaş isteği | **21** |
| Uygulama içi geri bildirim | **8** |
| Android istemci hatası | **14** — ⚠ 1 Eylül'den sonrakilerin HİÇBİRİ çökme değil: üçü sunucudan dönen `504 Gateway Timeout`, biri süresi dolmuş oturum jetonu. "Çökme yok" iddiası buna dayanıyor |

⚠ **Açık uç — "eksik kelime" bildirimi doğrulanmadı.** Bir testçi 28
Ağustos'ta `ıs · kanola · sü`, 29'unda `refil` eksik dedi. **Dördü de
sözlükte VAR** — hem `src/data/words.ts`te hem `1.0.9`'un paketindeki
`words_tr.txt`te, üstelik o tarihte de vardı (10 Eylül 2026'da ölçüldü).
Yani ya testçi yanlış hatırladı ya da kelime doğrulamasında gerçek bir hata
var. 7 Eylül'deki **`regl` ise gerçekten YOK** ve eklenmedi. Production'a
çıkmadan bakılmalı.

### 🎉 PRODUCTION ERİŞİMİ ONAYLANDI — 13 Eylül 2026, 00:14

Play Console'dan e-posta: *"Congratulations! Your app has been granted
Google Play production access"* — `com.kelimeki.kelimeki` için başvuru
**kabul edildi**. Başvuru 10 Eylül 15:26'da gönderilmişti; Console
*"7 gün ya da daha az"* demişti, sonuç **~2,5 günde** geldi. (Saat,
e-postanın okunduğu andır — Google'ın gönderim damgası ölçülmedi.)

Yani §7'nin tamamı (12 tester × 14 gün, başvuru, cevaplar) **kapandı**.
Aşağıdaki tester metni ve tuzak tablosu bir sonraki uygulama/hesap için
işletim bilgisi olarak duruyor.

⚠ **ERİŞİM ≠ SÜRÜM — vitrin HÂLÂ 404.** Onaylanan şey production
KANALINI kullanma hakkı; `play.google.com/store/apps/details?id=com.kelimeki.kelimeki`
adresi, o kanala bir sürüm yayınlanıp **kendi incelemesinden** geçene
kadar 404 vermeye devam eder (yukarıdaki tuzak tablosundaki ölçüm aynen
geçerli). Pratik sonuçları:

| Soru | Cevap |
|---|---|
| Mağaza rozetleri (`ROADMAP.md` §26) açıldı mı? | **HAYIR.** Tetikleyici yayınlanmış bir production sürümü; onay e-postası değil |
| Kapalı test kapanıyor mu? | **Hayır**, kapatılması da gerekmiyor. E-postanın kendi uyarısı: *"We recommend testing your app extensively before publishing your app to production"* |
| Sıradaki paket (665) nereye? | **Karar işi** — kapalı test ↔ production. `mobile/docs/surumler-arsiv.md` → "1.1.0 (665)" |
| Production sürümü anında mı yayınlanır? | Hayır, kendi incelemesi var. Kapalı test incelemeleri bu hesapta 10-34 dk sürdü; **production incelemesinin süresi bu depoda ÖLÇÜLMEDİ** — kapalı testin süresini ona uyarlama |

---

**Tester'a gönderilecek metin (taslak):**

> Kelimeki'nin kapalı testine davetlisin. İki adım:
> 1. Şu bağlantıyı Android telefonundan aç ve "Become a tester" de:
>    *(Play Console'un verdiği opt-in linki)*
> 2. Aynı sayfadaki Play Store bağlantısından uygulamayı kur.
>
> Testin sayması için **14 gün boyunca listede kalman** yeterli — uygulamayı
> silsen bile testerlıktan çıkma. Takıldığın ya da tuhaf gelen bir şey olursa
> yaz, iyi olur.

---

## 7.5 — Production kanalı: ilk yayın (13 Eylül 2026 kararı)

**Kullanıcı kararı:** 665 kapalı testten geçirilmeden **doğrudan
production'a** yüklenecek. Gerekçe: 659 zaten kapalı testte yayında ve
665'in ondan farkı üç iş (mesaj satırı kırpması · ipucu tavanı 2→1 · oyun
sonu kutlaması); Apple tarafında 1.1.0 (665) zaten incelemede, iki mağaza
aynı gün açılabilsin diye Play bir tur daha bekletilmiyor.

⚠ **Bu bölüm §5'in (kapalı test ilk yükleme) production ikizi, ama
Console'un production akışı bu depoda HİÇ görülmedi.** Aşağıdaki adımlar
§5'in ölçülmüş akışından ve paket gerçeklerinden türetildi; ekranda farklı
bir şey görürsen ekranın dediği doğrudur ve buraya yazılmalı.

### Yüklemeden önce — üç sağlama

| Sağlama | Neden |
|---|---|
| `.aab` **`mobile-latest`**ten indirildi ve `versionCode` **665** | Etiket her mobil derlemede EZİLİR (`mobile/docs/surumler.md` → "SÜRÜM SENKRONU"). Yükleme ekranı numarayı gösteriyor: 665 değilse dosya değişmiş demektir |
| `versionCode` 665 Play'de HİÇ kullanılmadı | Bir `versionCode` uygulama başına bir kez kullanılır. Play'de bugüne kadar 627 ve 659 yayınlandı; 665 temiz |
| App content beyanları tam | §3'te bitti. Production kanalı bunları YENİDEN sormaz, ama eksik olan bir beyan yayını bloke eder |

Play App Signing'e **yeniden kaydolunmaz** — 25 Ağustos'ta kaydolundu
(§6.6, `assetlinks.json` o parmak izine bağlı).

### Adımlar

1. **ÖNCE ÜLKELER.** Sol menü → **Test and release** → **Production** →
   **Countries / regions** sekmesi → hepsini ekle ve kaydet. ⚠ Sürümü
   ülke seçilmeden kaydedemezsin (13 Eyl 2026'da ölçüldü: `Save` hata
   verdi) ve ülkeleri sonradan düzeltmek paketi bekleyen listede geride
   bırakabiliyor — aşağıdaki "şüphe doğrulandı" vakası tam bu.
2. **Create new release** → `.aab`'yi yükle (§2 · `mobile-latest`).
3. **Release name:** `1.1.0 (665)` — §5'teki `<sürüm adı> (<versionCode>)`
   deseni. **Release notes:** Türkçe; ilk production sürümü.
4. **Ülkeler.** Kapalı test 177 ülkeye açıktı; production'ın kendi ülke
   seçimi var ve varsayılanı **devralmayabilir** — ekranda DOĞRULA.
   §5'in gerekçesi burada da geçerli (kısıtlamanın kazancı yok).
5. **Kademeli yayın (staged rollout).** Production'a özgü: sürüm
   kullanıcıların yüzde kaçına gitsin. ⚠ **Bu hesapta ölçülmedi** — ekran
   ne sunuyorsa o. İlk yayında düşük yüzde muhafazakâr seçimdir, ama
   bugünkü kullanıcı tabanı zaten testerlar; %100 de savunulabilir.
6. **Publishing overview → `Submit N changes for review`.** Sürüm tek
   başına gitmez; Play bekleyen TÜM değişiklikleri birlikte yollar
   (aşağıdaki ölçüm). Paket listede görünmüyorsa gönderme.
7. **İnceleme.** Sürümün kendi incelemesi var; **Managed publishing
   KAPALI** olduğu için onaylanınca kendiliğinden yayınlanır.

### Yayından SONRA

| İş | Not |
|---|---|
| **Vitrini ÖLÇ** | `curl -sI 'https://play.google.com/store/apps/details?id=com.kelimeki.kelimeki'` — 404 bitmişse vitrin canlı. Bu, `ROADMAP.md` §26'nın (mağaza rozetleri) Android yarısının GERÇEK tetikleyicisi; onay e-postası değil. ⚠ **Bu ölçümü AJAN YAPAMAZ** (13 Eyl 2026'da denendi): oturumun ağ politikası `play.google.com`'a `CONNECT` 403 veriyor. Siteye özel — aynı anda `kelimeki.com` 200 dönüyor, yani web derleme kimliği ölçümü ("Deploy Doğrulaması") çalışmaya devam ediyor. **Play vitrinine yalnızca kullanıcı bakabilir** |
| **Kapalı test** | Kapatmaya gerek yok. Bir kullanıcı hem testere hem production'a uygunsa Play en yüksek `versionCode`u sunar — yani 665 production'a çıkınca testerlar da onu alır |
| **Sürüm senkronu** | `mobile/docs/surumler-arsiv.md` → "1.1.0 (665)" bölümü YAYINDA'ya çekilir, 659 pasife |

### 🔴 "Play'de arayınca ÇIKIYOR" vitrin açıldı DEMEK DEĞİL (13 Eylül 2026, ölçüldü)

Kullanıcı #19 incelemedeyken telefonunda Play'de `kelimeki` aradı ve uygulama
**çıktı** — arama sonucunda, ekran görüntüleriyle, `Yüklü` rozetiyle. Doğal
sonuç *"demek ki yayınlandı"* olurdu. **Değildi:** aynı anda Console `#19 ·
In review` diyordu.

**Sebep: geliştirici kendi hesabıyla ölçemiyor.** O hesap `Kelimeki Testers`
listesinde, yani Play ona **kapalı test** listesini gösteriyor. Üç işaret
telefon ekranının kendisinde yazılıydı:

| Ekranda | Ne söylüyor |
|---|---|
| Başlık: *Kelimeki… **(Erken Erişim)*** | Play test kanalındaki kişiye listeyi bu ekle gösterir |
| *"Bu uygulama için **erken erişim** kapsamındasınız"* | Açıkça: bunu testçi olduğun için görüyorsun |
| *Son güncelleme **12 Eyl 2026*** | Bu **659** (kapalı test). 665 yayınlansaydı 13 Eyl yazardı |

⚠ **Dashboard'ın `Production: Active` satırı da tek başına yetmez** — aynı
panelde `Update status: In review` yazıyordu. Uzlaştıran yer dashboard
değil: **Publishing overview → Submission activity** (gönderimin kendi
durumu) ve **Test and release → Production → Releases** (*Track summary*).

**Kural: "vitrin açıldı mı" sorusu OTURUM AÇMADAN ölçülür** — gizli
sekmede, ya da testçi OLMAYAN birinin cihazında. Kendi Play uygulamanda
bakmak her koşulda bir liste gösterir, yani yanlış pozitif üretir.
`ROADMAP.md` §26'nın tetikleyicisi bu yüzden `curl` ile yazılmıştı; ölçümü
telefona taşırken bu koşul düşmemeli.

**Cihazdaki paketi kesin söyleyen tek şey Setup teşhis satırı:**
`Derleme 7bccbf7` = 659 · `Derleme 9c62289` = 665.

### ✅ Publishing overview — ÖLÇÜLDÜ (13 Eylül 2026, 00:39-00:41)

Sol menü → **Publishing overview**. Production akışının bu depoda ilk kez
görülen parçası; aşağısı ekrandan okundu, türetilmedi.

**Play değişiklikleri BİRİKTİRİR, tek tek göndermez.** Sayfa
*"Changes not yet submitted for review"* başlığı altında bekleyen
değişiklikleri listeler ve tek düğmeyle (*Submit N changes for review*)
hepsini birlikte incelemeye yollar. Satır başına `Save for later` var.

⚠ **Sonucu bir SIRA kuralı:** `.aab`yi eklemeden gönderirsen incelemeye
yalnızca öteki değişiklikler gider, sürüm YAYINLANMAZ. 00:39'da tam bu
durum görüldü — listede iki satır vardı ve ikisi de *Countries / regions*,
paket yoktu. **Önce Production → Create new release ile paketi kaydet,
sonra hepsini tek seferde gönder**; ayrı göndermenin kazancı yok, iki ayrı
bekleme demek.

| Ekrandan okunan | Değer |
|---|---|
| **Managed publishing** | **OFF** — yani onaylanan sürüm KENDİLİĞİNDEN yayınlanır, "yayınla" demeye gerek yok |
| Last published | **12 Eylül 2026** (kapalı testteki 659) |
| Bekleyen değişiklikler | 2 × *Countries / regions* → "Add 176 countries / regions" + "Add rest of world", ikisi de **`Affects other tracks`** rozetli |
| İncelemede olan | YOK (*Changes in review* bölümü hiç çıkmadı) |

**Managed publishing OFF, "Apple beklemez" kararıyla TUTARLI**
(`mobile/docs/surumler.md` → "YAYIN SIRASI"): Play onaylanır onaylanmaz
açılır, App Store ise *Manually release*'te bekler. İki mağazayı aynı
DAKİKADA açmak istenseydi bu ayarın açılması gerekirdi — istenmedi.

**`Affects other tracks` beklenen davranış:** ülke ayarı uygulama
düzeyinde, kapalı test kanalını da genişletir. Kapalı test zaten 177
ülkeye açıktı (§5), kaybı yok.

**EU Geo-blocking bilgi kartı** (*Regulation (EU) 2018/302*) ülke
genişletmesiyle birlikte çıkıyor; bilgilendirme, bir form ya da onay
DEĞİL — `Dismiss` edilebilir.

### Submission activity — gönderim kütüğü (13 Eylül 2026, 00:43'te okundu)

**Publishing overview → `Submission activity`.** Her gönderim bir
**Submission ID** alıyor; tablo `Submitted` · `Changes` · `Status`
sütunlarını ve satır başına bir **→** (içindekileri açan) oku taşıyor.

| Submission | Ne | Durum |
|---|---|---|
| **19** · 13 Eyl 2026, 00:49 | **Production** — sürümü (665) taşıyan gönderim | ⏳ *In review* (01:04) |
| **18** · 13 Eyl 2026, 00:42 | **Production** — yalnızca ülkeler, paketsiz | ✅ **Published** · 00:42 → ≤01:04, yani **≤22 dk** |
| 17 · 12 Eyl 12:24 | Closed testing - Alpha | ✅ Published (659) |
| 16 ve öncesi (11 Eyl'e kadar) | hepsi Closed testing - Alpha | ✅ Published |

⚠ **`Changes` sütunu "Production" der, İÇİNDEKİNİ söylemez.** Gönderimin
paketi taşıyıp taşımadığı ancak **→** okuyla açılınca görülür. Bu ayrım
teorik değil: 00:39 ve 00:41'de bekleyen listede yalnızca iki
*Countries / regions* satırı vardı, 00:42'de gönderim yapıldı — yani 18'in
`.aab`yi içerdiği EKRANDAN DOĞRULANMADI. Sadece ülke değişikliği
gönderildiyse onay gelse bile sürüm yayınlanmaz ve vitrin 404 kalır.
**Kural: gönderdikten sonra satırı aç ve paketin içeride olduğunu gör.**

✅ **ŞÜPHE DOĞRULANDI (00:46).** `Test and release → Production` →
*Track summary*: **`Inactive · Draft release: 1.1.0 (665) · 177 countries /
regions · 22 installs`**. Yani paket **taslakta kalmış**, #18 gerçekten
yalnızca ülke değişikliğini taşıyor. Track `Inactive` olduğu sürece vitrin
404'tür. Taslak varken **`Create new release` düğmesi de gri** — bu, "bir
taslağın var" işaretidir, hata değil.

⚠ **Bu tuzağın kökü bir SIRA:** Play sürümü ülke seçilmeden kaydettirmiyor
(kullanıcı önce paketi yükleyip `Save` dedi, hata aldı), ülkeleri
düzeltmek bekleyen listeye kendi satırlarını düşürdü ve o liste
gönderilince **paket geride kaldı**. Doğru sıra: **önce
`Countries / regions`, sonra sürüm.**

**Track summary tek bakışta doğrulama noktasıdır** — `Inactive` /
`Draft release` / `In review` / yayında olduğunu oradan oku, bekleyen
değişiklik listesinden değil.

### ✅ Gönderim ÖNCESİ bir adım daha var: quick checks (00:49'da ölçüldü)

Taslak `Edit release` → *Start rollout* ile gönderilince değişiklikler
**doğrudan incelemeye girmiyor**. Önce *Changes in review* başlığı altında
bir ön tarama koşuyor:

> **Running quick checks for commonly found issues** — *"These checks help
> to find certain policy and app quality issues, so you can fix them before
> review. Changes will be sent for review as soon as checks complete
> successfully."* · **Up to 14 minutes remaining**

⚠ **Bu 14 dakika YAYIN süresi değil.** Zincir üç adım:
`quick checks (≤14 dk)` → `inceleme` → `yayın`. 14 dakika sonra beklenecek
şey "yayında" değil, *In review*'ya geçmiş olmasıdır. (Kullanıcı bu turda
tam bunu sordu — sayaç yayın sanılmaya çok müsait.)

⚠ Bu ekrandaki **`Remove changes`** gönderimi geri çeker; yanlışlıkla
basılacak yerde duruyor.

**Partinin son hâli (13 Eyl 2026, 00:49) — üç satır:**

| Item changed | Description |
|---|---|
| **1.1.0 (665)** | **Start full rollout** |
| Countries / regions | Add 176 countries / regions | 
| Countries / regions | Add rest of world |

**İki bilinmeyen daha kapandı:**

- **Kademeli yayın:** akış *"Start full rollout"* (yani %100) seçeneğini
  verdi ve o seçildi. Kullanıcı tabanı zaten testerlar olduğu için
  kademeli yayının kazancı yoktu.
- **İnceleme sürerken ikinci bir gönderim YAPILABİLİYOR.** #18 (yalnızca
  ülkeler, 00:42) incelemedeyken sürüm gönderildi; Play engellemedi.
  ⚠ **Ama "aynı partide birleşti" DEĞİL** — bu ilk okuma 01:04'te kütükle
  çürüdü: gönderim **#19** ayrı bir kayıt olarak açıldı. *Changes in
  review* paneli tek bir gönderimi değil, **incelemedeki TÜM
  değişiklikleri topluca** gösteriyor. Bir partinin sınırını o panelden
  değil `Submission activity`den oku.

### Hâlâ ölçülmemiş — vaat etme

- **PAKETLİ production incelemesinin süresi.** Elde üç ölçüm var ve
  hiçbiri bunu tahmin etmeye yetmiyor, çünkü aynı türden değiller:

  | Ne | Süre |
  |---|---|
  | Kapalı test güncellemeleri (17 gönderim) | 10-34 dk |
  | **#18** — Production, **paketsiz** (yalnızca ülkeler) | **≤22 dk** |
  | **#19** — Production, **ilk kez paket taşıyor** | süre YOK; alt sınır **9 GÜNDEN fazla** — 22 Eyl 2026'da hâlâ `In review` (aşağıdaki bölüm) |

  ⚠ **Kapalı test süresini buraya uyarlama** — ve artık bunun bir KANITI
  var. Kullanıcı 13 Eylül gecesi yatarken #19 **hâlâ `In review`**'daydı
  (bildirim: *"Hala in review"*), yani süre hem kapalı testin 10-34 dk
  bandını hem #18'in ≤22 dk'sını **çoktan aştı**. **13 Eyl 09:00'da hâlâ
  `In review`** (kullanıcı bildirdi) → gönderim 00:49 olduğuna göre alt
  sınır artık **8 saatin üstünde**. Paketli production
  incelemesi bu depoda ölçülen her şeyden farklı bir tür; Google'ın kendi
  yönlendirmesi de "7 güne kadar sürebilir" diyor. Kullanıcıya süre
  VAAT ETME.

  ⚠ **Sabah bu satırı nasıl kapatacaksın — tahminle DEĞİL.** Kullanıcı
  *"saatini tam bilemeyeceğiz"* dedi, ama Console'da bilinebilir:
  **Publishing overview → `Submission activity`** her gönderimin kendi
  zaman damgasını taşıyor (#18'in `00:42`si oradan okundu). Sıra:

  1. `Submission activity` → #19 satırını aç; `Submitted` **00:49**,
     `Status` yayınlandıysa kapanış zamanını oradan OKU → gerçek süre.
  2. Satır zamanı vermiyorsa `Test and release → Production` →
     *Track summary*: `Inactive`/`Draft` değil de yayında mı — bu
     yalnızca DURUM verir, süre vermez.
  3. İkisi de saati vermezse **uydurma**: "13 Eyl 00:49 → sabah ilk
     görüldüğü saat, yani ≤ N saat" diye ALT/ÜST SINIR yaz ve satırı
     *"kullanıcı bildirimi, Console'dan okunmadı"* diye işaretle —
     659 turunun disiplini (`mobile/docs/surumler.md`).

### 🔴 #19 DOKUZ GÜNE ÇIKTI — destek talebi açıldı (22 Eylül 2026)

Gönderim 13 Eyl 00:49; **22 Eyl'de hâlâ `In review`** → **9 gün**. Bu, bu
hesapta ölçülen her şeyin dışında: kapalı test 10-34 dk, paketsiz
production (#18) ≤22 dk. Google'ın kendi yönlendirdiği **"7 güne kadar"**
bandı da aşıldı — bekleme artık "normal uzun" değil.

**Bekleme BİZDEN kaynaklanmıyor — üç kapı da ölçüldü ve temiz:**

| Kapı | Durum |
|---|---|
| `App content` → `Need attention` | **BOŞ** — bekleyen beyan yok (18 Eyl ölçüldü, 22 Eyl teyit edildi) |
| `Policy and programs` → `Policy status` | ihlal/uyarı **YOK** |
| Geliştirici hesabının e-postası (spam dahil) | Google'dan bekleyen mesaj **YOK** |
| `Managed publishing` | **KAPALI** → onaylanınca kendiliğinden yayınlanır, bizden tıklama beklemiyor |

⚠ **Bu tablo, cevapları değil SORULARI kaydetmek için var.** Aynı üç kontrol
iki ayrı oturumda baştan soruldu (kullanıcı: *"zaten daha önce de sormuştun
ve teyit etmiştik"*) — `CLAUDE.md`'nin "neyin YAPILDIĞINI yazan bir yer
yoksa her oturum aynı soruyu baştan sorar" kuralının bu depodaki ikinci
vakası. Durum yazılır, değerler değil.

**Destek talebi (22 Eyl 2026).** Yol: Console → sağ üst **`?` (Help &
feedback)** → aramaya `app review taking too long` → panelin altında
**Contact support**. Talep yalnızca **Console'un kendi verisine** dayandı:
bu hesaptaki önceki inceleme süreleri, yukarıdaki üç kapı, kapalı managed
publishing. Paket künyesi: `com.kelimeki.kelimeki` · 1.1.0 (665) ·
Production · full rollout · 177 ülke.

⚠ **Apple'ın onayı talebe BİLEREK KONMADI** (22 Eyl, kullanıcı sordu:
*"Apple App Store'da 1 haftadır yayında notunu da yazmak iyi olabilir
mi?"*). Gerekçe: Play temsilcisinin Apple kararıyla yapabileceği bir şey
yok (ayrı politika çerçevesi: Data safety, Families, target API, izinler),
durum sorusunda kıyas/baskı tonu üretiyor, ve talebin gücü olan "her fakt
Google'ın kendi konsolundan" odağını dağıtıyor. **Ama ATILMADI:** inceleme
bir **rede ya da politika itirazına** dönerse orada meşru bağlam —
cümlesi hazır: *"the same build (665, commit `9c62289`) was approved by
App Store review on 15 September 2026"*. İki mağazaya giden paket
gerçekten aynı commit (`surumler-ios.csv` · `surumler-android.csv`).

**AS-BUILT — talep GÖNDERİLDİ (22 Eyl 2026, 11:12).** Formun tam yolu ve
seçimleri, bir dahakine aranmasın diye:

| Alan | Seçilen |
|---|---|
| Yol | Sol menü **`Help`** → **New support ticket** |
| Kategori (ilk açılır liste) | **`App releases`** ⚠ `Google Play policies` DEĞİL — bizde ret/ihlal yok, oradan girilse talep politika kuyruğuna düşerdi |
| Common issue | **"I submitted a new app or app update but it's not live"** (ikinci seçenek *managed publishing* bizde kapalı olduğu için yanlış olurdu) |
| Uygulama | `Kelimeki: Türkçe Kelime Oyunu` — **ayrı alan**, metinde tekrar etmek gerekmiyor |
| Ek dosya | **KONMADI** — temsilci konsolu zaten görüyor; ek, onun GÖREMEYECEĞİ bir şey varsa anlamlı |

⚠ **`Describe your issue` alanı 1000 KARAKTERLE sınırlı.** Gönderilen metin
**845** karakterdi (sayaç ekrandan doğrulandı, kırpılma yok). Sınır bir daha
zorlanırsa atılacak ilk paragraf kıyas paragrafıdır (*"For comparison…"*);
dört doğrulama maddesi ve kapanış sorusu KALMALI — o maddeler olmadan ilk
cevabın *"lütfen App content'i kontrol edin"* olma ihtimali yüksek.

**Gönderim onayı (ekrandan):** *"We'll respond via email within 15 days for
the final decision. Google reserves the right to reject requests that do not
meet the eligibility criteria"*. Üç sonucu var:

- **Kanal e-posta**, Console değil → geliştirici hesabının gelen kutusu
  (spam dahil) takip edilir.
- **SLA 15 gün** → ~7 Ekim 2026. O tarihte #19 incelemede **24.** gününde
  olur. Talep incelemeyi durdurmuyor; arada kendiliğinden de bitebilir.
- ⚠ **İKİNCİ BİR TALEP AÇMA.** Mükerrer talep kuyrukta sırayı bozabiliyor —
  aynı sınıfın bedeli Apple tarafında zaten ödendi
  (`app-store/console-formlari.md` §16: yeniden gönderim sırayı KESİN
  kaybettirir). Sıkışınca doğru hamle yeni talep değil, **aynı talebe
  e-postayla cevap**.

**Bu bölüm nasıl kapanacak:** cevap/yayın geldiğinde gerçek süre
`Publishing overview → Submission activity → #19` satırından OKUNACAK
(yukarıdaki üç adımlı sıra), tahminle değil; sonra
`mobile/docs/surumler/gonderimler-android.csv`'deki #19 satırı ve
`surumler-ios.csv`'nin 665 satırındaki *"Play: inceleme sürüyor"* hücresi
birlikte güncellenecek.

### ✅ Google cevapladı — talep AYNI GÜN karşılandı (22 Eylül 2026, 18:22)

Talep 11:12'de gönderildi, cevap **18:22**'de geldi: ~7 saat. Ekrandaki
taahhüt *"within 15 days"* idi, yani SLA'nın çok altında; kanal gerçekten
**e-posta** oldu (Console'da hiçbir iz yok), bölümün öngördüğü gibi.
Künye: `[6-4584000041347]`, gönderen `googleplay-developer-support@google.com`.

Cevabın özü üç madde: (1) uygulama **Review Team'e hızlandırıldı**
(*"We've expedited your app to the Google Play Review Team"*), (2) sonuç
Console'dan izlenecek, bizden bir şey isteniyorsa ayrıntısı orada yazacak,
(3) aşağıdaki kural.

⚠ **YAZILI KURAL — inceleme saati her YENİ GÖNDERİMDE sıfırlanır.**
Birebir: *"Please refrain from submitting any further versions until the
current review is finished and the issue is resolved… each new submission
will reset the review turnaround time, as the evaluation period is counted
from the date of the most recent change."* Bu, bu depoda ilk kez TAHMİN
değil **kaynağından yazılı**: 13 Eylül'den beri biriken 9 gün, Play'e yeni
bir paket yüklendiği anda baştan başlar.

⚠ **Kapsamı karıştırma: "submission" = Play'e YENİ PAKET yüklemek, `main`'e
merge DEĞİL.** Bu depoda Play'e giden otomatik yol yok (gönderim elle);
merge yalnızca `mobile-build`ı koşturur → `mobile-latest` ezilir ve
TestFlight'a build gider, ikisi de Play kuyruğuna DOKUNMAZ. Yani Google'ın
cümlesi merge dondurmasını teknik olarak zorunlu kılmıyor — ama dondurma
yine de doğru tarafta duruyor: merge, incelemedeki paketin (665) `.aab`sini
`mobile-latest`ten siler ve bir sonraki elle yüklemeyi kazara "yeni sürüm"
yapmayı kolaylaştırır. **Bağlayıcı kapı yükleme, merge değil** — biri
dondurmayı gevşetmek isterse tartışılacak şey budur.

⚠ **Bu, kapalı testin "14 gün sayacı" ile AYNI ŞEY DEĞİL** (o, test
kullanıcısı penceresiydi; kullanıcı 6 Eylül'de haklı olarak itiraz
etmişti — `docs/decisions/roadmap-arsiv-cilt-1.md` → "1.0.7 sürüm turu"). Bu,
inceleme süresinin kendi saati; ikisini aynı cümlede anma.

⚠ **Apple'ın onayı bu turda ağa GİRDİ — ve BİLEREK.** Yukarıdaki *"Apple'ın
onayı talebe BİLEREK KONMADI"* kararı TALEP METNİ içindi ve orada tutuldu;
kullanıcının 20:40'taki teşekkür cevabına ayrıca tek satır *"P.S. Already on
App Store."* eklendi. **Niyet kullanıcının kendi sözleriyle:** *"I mentioned
Apple to show them that their competitor already gave a go to our app. That
may make them feel behind."* Yani atlanmış bir ayrıntı değil, kasıtlı bir
kaldıraç.

İki metnin işi farklı, çelişki yok: **durum sorusunda** kıyas zayıflatıyordu
(talebin gücü "her fakt Google'ın kendi konsolundan" olmasıydı ve kıyas o
odağı dağıtırdı), **hızlandırma teyidinden sonraki teşekkürde** ise baskı
tam da amaç. Kural şöyle okunmalı: Apple kartı TALEBİN GÖVDESİNDE
oynanmaz, takipte oynanabilir.

⚠ **Bedeli: kart artık açık.** Yukarıda *"inceleme bir rede ya da politika
itirazına dönerse orada meşru bağlam"* diye saklanan cümle (*"the same build
(665, commit `9c62289`) was approved by App Store review on 15 September
2026"*) artık temsilcinin BİLDİĞİ bir şey. Bir itirazda aynı bilgi ikinci
kez "yeni bilgi" olarak sunulamaz — orada işe yarayacak olan onay değil,
Apple'ın hangi politika başlığını (Data safety ≠ App Privacy, Families,
target API) nasıl karşıladığının SOMUT dökümü olur.

Cevap **aynı talebe** verildi, ikinci talep AÇILMADI — bölümün "İKİNCİ BİR
TALEP AÇMA" kuralı uygulandı, doğru hamle buydu.

---
