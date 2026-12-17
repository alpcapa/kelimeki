# ROADMAP Arşivi — kapanmış maddeler ve sürüm turları

> **Bu dosya `ROADMAP.md`'nin geçmişi.** Orası yalnızca AÇIK maddeleri tutar;
> bir madde kapandığında (✅ / YAPILDI / KAPANDI / CANLIDA / SAHADA) **aynı
> PR'da** buraya taşınır. Kural kök `CLAUDE.md` → "İŞ BİTTİĞİNDE" tablosunda.
>
> **Sınıfı `reference`:** baştan sona okunmaz, GREP'lenir. Bir bölümü ararken
> başlığıyla ara — başlıklar taşınırken hiç değiştirilmedi, madde numaraları
> korundu, tek bir satır bile yeniden yazılmadı. Böylece koddaki ve öteki
> dokümanlardaki "ROADMAP → Faz 6", "madde 10" gibi atıflar bu dosyada
> karşılığını bulur.
>
> **İlk taşıma: 2 Eylül 2026.** Kullanıcı isteği: *"Kapanmışları arşive taşı,
> bundan sonra da kapanmışları düzenli kontrol edip taşı. ROADMAP'te sadece
> açık maddeler kalsın."* O gün ölçüldü: `ROADMAP.md`'nin **%45'i** kapanmış
> işti (109.329 → 58.054 karakter). Dosya 118 KB'a "eşik düşük olduğu için"
> değil, kendi 8. satırındaki kuralı (*"bir madde bitince buradan SİLİNİR"*)
> uygulamadığı için gelmişti.
>
> **İkinci taşıma: 15 Eylül 2026.** `ROADMAP.md` yeniden `active` uyarı
> bandına girmişti (122 KB / 120 KB). Taşınanlar: **madde 24 (FAZ C — App
> Store yayını)**, uygulama 15 Eylül 06:02'de yayına alındığı için; ve
> **güvenlik geçişinin #19-#20**'si, ikisi de "ölçüldü, kabul edildi" diye
> kapandığı için. Sonuç: ROADMAP 122 → **94 KB**, bu dosya 210 → **241 KB**.
> ⚠ Bu dosya artık kendi uyarı bandında (200 KB / 300 KB): bir sonraki
> dokunuşta ya bayat anlatı budanmalı ya da bir CİLT dondurulmalı (aday
> kesme noktası: sürüm turları ↔ kapanmış maddeler).
>
> **Üçüncü taşıma: 20 Eylül 2026.** Taşınanlar: **madde 31 (davet linki
> `use_count`'u)**, sunucu 18 · istemci 19 Eylül'de kapandığı için; ve
> **madde 24'ün ROADMAP'te kalan kapanış özeti** — gövdesi 15 Eylül'de
> buraya gelmişti ama başlık hâlâ *"YÜRÜYOR"* diyordu, yani arşivin kendisi
> bayattı. ⚠ Ders: bir maddeyi taşırken ARŞİVDEKİ başlığın durumunu da
> güncelle; yoksa iki yerde iki farklı gerçek kalır (aynı hata Play özet
> tablosunda yaşanmıştı). Sınıf bandı bu arada 200/300'den **260/400
> KB**'a çıktı (bkz. kök `CLAUDE.md` → "Doküman Boyutu Bütçesi"), yani
> yukarıdaki ⚠ artık geçerli değil. Bu taşımadan sonra: ROADMAP 113 →
> **104 KB**, bu dosya 244 → **254 KB** — uyarıya (260 KB) **6 KB** kaldı,
> yani BİR SONRAKİ taşımada önce bayat anlatı budanmalı ya da bir cilt
> dondurulmalı (aday kesme noktası değişmedi: sürüm turları ↔ kapanmış
> maddeler).
>
> **Dördüncü taşıma: 24 Eylül 2026.** `ROADMAP.md` yine uyarı bandındaydı
> (120,5 KB). Taşınan: **"Sayaç — nerede okunur, 14. gün ne zaman"** (Faz B'nin
> 14 günlük sayacı, 10 Eylül'de kapandı). Bilerek KÜÇÜK tutuldu: bu dosyanın
> uyarıya ~5 KB payı vardı. ⚠ Artık pay ~2 KB — bir sonraki taşımadan ÖNCE
> bayat anlatı budanmalı ya da bir cilt dondurulmalı (aday kesme noktası
> değişmedi: sürüm turları ↔ kapanmış maddeler).
>
> **Cilt 1 donduruldu: 25 Eylül 2026.** Bu dosya 258 KB'tı (uyarıya ~2 KB).
> Aşağıdaki **İçindekiler tablosunun ALTINDA kalan her şey** — 2 Eylül'deki
> ilk taşımanın gövdesi, 1.0.3-1.1.0 sürüm turları, madde 23'ün fazları,
> incelemenin geçişleri — satırı değişmeden
> **`docs/decisions/roadmap-arsiv-cilt-1.md`**'ye taşındı ve dondu
> (`check-doc-size` → `FROZEN`). Bu dosya 258 → **~56 KB**. İçindekiler
> tablosu burada kaldı: tablodaki bir satırın gövdesi bu dosyada yoksa
> cilt 1'dedir. ⚠ **Yeni kapanan maddeler YALNIZCA bu dosyaya** — cilt 1
> büyürse CI düşer. Bir atıfı ararken: `grep -n "X" docs/decisions/roadmap-arsiv*.md`.
>
> **Beşinci taşıma: 25 Eylül 2026 (merge turu sonu).** Taşınanlar: **#33 +
> #36** (gizlilik metni, PR #626), **merge turunun planı** (sıra, dal ↔ PR
> eşlemesi, ölçümler), "Sıradaki sürüme binecekler"in 12 Eylül paragrafları
> + 665'le çıkmış üç satır, ve **madde 0 — FAZ B'nin tamamı** (Play
> production 24 Eylül'de yayında). ROADMAP 125 → ~104 KB (uyarı bandından
> çıktı).
>
> **Altıncı taşıma: 1 Ekim 2026 (1.1.2 gönderimi).** Taşınanlar: **#37**
> (küfür süzgecinin koşul metni + port yarısı #640'la `main`'de), **#38**
> (tahtanın yükseklik bütçesi, port #657) ve **#41**'in indeks satırı (ilk
> oyun akışı v2 — port #739-#746, 1.1.2 cihaz turu ✅; gövdesi
> `onboarding.md`'de). Gövdeler İçindekiler'in hemen üstünde. ROADMAP 123 →
> ~112 KB (uyarı bandından çıktı).

### Sayaç — nerede okunur, 14. gün ne zaman

✅ **KAPANDI 10 Eylül 2026** — sayaç doldu, başvuru gönderildi (15:26).
Aşağısı bir sonraki uygulama/hesap için işletim bilgisi olarak duruyor.
⚠ Tahmin TUTTU: bu bölüm *"14. gün ~10 Eylül"* diyordu ve kart tam o gün
açıldı.

⚠ Bu bir MADDE değil, açık pencerenin işletim bilgisi. *"Davetlilere
hatırlatma"* maddesi 2 Eylül 2026'da KAPANDI (kullanıcı: *"Hep ben
hatırlatıyorum zaten, burada madde olarak durmasına gerek yok"*) — arşivde:
`docs/decisions/roadmap-arsiv.md` → *"3. Davetlilere hatırlatma"*. Aşağısı
o maddeyle birlikte kaybolmasın diye burada kaldı.

**Sayacın yeri:** Dashboard → (aşağı kaydır) Production → `Apply for access
to production` kartı. Test menüsünde DEĞİL; track sayfasında da yok
(ölçüldü). **14. gün ~10 Eylül 2026** (sayaç 27/28 Ağustos'ta başladı;
Console'un günü nasıl saydığı ölçülmedi, ±1 gün kabul et ve tarihi kartın
kendi metninden takip et).

**Katılan/indiren sayısı:** Test → Closed testing → (track) → **Testers**
sekmesi — ⚠ oradaki sayı opt-in DEĞİL, **izin listesi**; indirme adedi için
**Statistics**.

**14 gün dolmadan yapılabilecek iki iş** (ikisi de hâlâ açık): karttaki
**`Preview questions`**'dan başvuru sorularını okuyup cevapları hazırlamak,
ve tester'lardan **yazılı geri bildirim** toplamak (başvuru "testi nasıl
yürüttün" diye soruyor).

#### ✅ "12" TAVAN — kapandı (6 Eylül 2026, kullanıcı tespiti)

Kullanıcı, Console'a bakarak kapattı: *"12 kişi Tavan, google daha fazla
olsa bile gerçek sayıyı göstermiyor."* Yani kart `min(gerçek, 12)`
gösteriyor; 2 Eylül'deki sezgisi (*"12'den fazla katılım olduğunu
düşünüyorum"*) doğruymuş.

Eski kayıt iki tezi yan yana tutuyordu ve ayırt edici gözlem olarak
*"sayının 12'nin ÜSTÜNE çıktığının bir kez görülmesi"*ni işaret ediyordu.
**O gözlem hiçbir zaman gerçekleşemezdi** — tavan tam da onu engelliyor.
Ayırt etme yöntemi olarak yanlış seçilmişti; doğru kaynak baştan beri
Console'un kendisiydi ve ona yalnızca kullanıcı bakabiliyor (bu oturumların
Play Console erişimi YOK).

**Pratik sonucu — kartın sayısı bir kapasite ölçüsü DEĞİL:**

| Soru | Kart cevaplıyor mu |
|---|---|
| Şart sağlanıyor mu (≥12)? | ✅ evet, 12 yazıyorsa sağlanıyor |
| Kaç kişi var, payımız ne kadar? | ❌ hayır, 12'de sabitleniyor |
| Biri düşerse eşiğin altına iner miyiz? | ❌ karttan ANLAŞILMAZ |

Son satır önemli: *"biri düşerse sayaç sıfırlanır"* endişesi kartla
yanıtlanamaz, çünkü kart payı gizliyor. Gerçek katılım için **Test →
Closed testing → (track) → Testers** (izin listesi) ve **Statistics**
(indirme) sekmelerine bakılmalı — ikisi de yukarıda tarif edildi.

Kaynak kayıt: `marketing/play-store/console-formlari.md` §7.


## 33 · 36. Gizlilik metni: "dört → yedi" + Huni v2 üye olayları — ✅ **KAPANDI** (PR #626, 25 Eylül 2026)

**#33 — gizlilik metni kendi içinde çelişiyor: "dört durumda" diyor, BEŞ
madde sayıyor** → 🔒 **PR #626 AÇIK, dondurmayı bekliyor** (24 Eylül 2026;
#36 ile aynı PR, sayı artık "yedi"). (21 Eylül 2026, kod
okunurken bulundu — kullanıcı bildirmedi, yani sahada kimse fark etmemiş
olabilir ama metin CANLIDA yanlış).

`src/legal/LegalContent.tsx`: *"Bu kod **dört** durumda sunucuya iletilir:
(1)… (2)… (3)… (4)… **(5)** Oyunu tanıtan kısa turu…"* ve paragraf
*"**Bu beş kaydın** hiçbirinde…"* diye bitiyor. Tanıtım turu (5) 8 Eylül'de
eklenirken açılış cümlesindeki sayı güncellenmemiş. Aynı hata portun birebir
kopyasında da var (`mobile/app/lib/src/ui/auth/legal_modals.dart`: satır 417
"dört durumda", 442 "(5)", 447 "Bu beş kaydın") — kopya sadık, hatayı da
taşımış. `/gizlilik/` statik sayfası aynı kaynaktan üretildiği için hata
yayında.

**Düzeltme tek kelime** (`dört` → `beş`), ama ⚠ **iki dosyada birden ve
`Son güncelleme` tarihiyle**: `mobile/app/test/legal_text_test.dart` port
kopyasının tarihini doğrudan web kaynağını okuyarak karşılaştırıyor, yani
tek taraflı düzeltme web CI'ın `parite` işini düşürür. `mobile/app/` dosyası
olduğu için **mobil derlemeyi tetikler** → dondurma bitmeden yapılmaz;
**port merge turuyla AYNI PR'da** halledilmeli (bkz. "Dondurulmuş port
PR'ları — merge turu SIRASI").

⚠ **Ders (aynı gün ikinci kez):** bir listeye madde eklerken listeyi SAYAN
cümle de güncellenmeli — bu, rozet zincirinin metindeki karşılığı.

**#36 — Huni v2'nin gizlilik metni yarısı: "Üye" sütunu + üye bitişi** →
🔒 **PR #626 AÇIK, dondurmayı bekliyor** (24 Eylül 2026: metin (6)+(7),
tarih, port kopyası, bayrak `true`; #33 aynı PR'da. Merge = kapanış → arşive
taşı). (24 Eylül 2026, kullanıcı kararı: *"ikiye
böl"*). Sunucu + web yarısı (`funnel_events`, admin "Huni v2") bu tarihte
yayında, ama web yalnızca gizlilik metninin BUGÜN saydığı olayları yazıyor
(ziyaret, YZ oyunu başlangıcı, misafir bitişi). `signup` ve üye oyun bitişi
`FUNNEL_MEMBER_EVENTS_ENABLED` (`src/utils/funnelEvents.ts`) bayrağının
arkasında, çağrı yerleri hazır. Yapılacak TEK PR: 6. bölüme yeni durumları
ekle (anonim kodla, hesap kimliği OLMADAN, yalnızca GÜN: "hesap açtığınızda"
+ "girişliyken oyun bitirdiğinizde") + tarihi güncelle + port kopyası
(`legal_modals.dart`) + bayrağı `true` yap. `npm run verify-funnel-events`
bayrağın metin güncellenmeden açılmasını engelliyor. **#33'ün "dört → beş"
düzeltmesiyle AYNI PR** (ikisi de aynı paragraf, aynı tarih, aynı port
dosyası). Mobil derlemeyi tetikler → merge turunda; Huni v2'nin mobil yarısı
(PR 2, `docs/decisions/funnel-v2.md`) ile birleştirilebilir.

## Dondurulmuş port PR'ları — merge turu SIRASI (21 Eylül 2026) — ✅ **TAMAMLANDI** (25 Eylül 2026)

> Tur 25 Eylül'de on PR'la (sıraya #601 · #611 · #626 eklendi) bitti; özet
> `ROADMAP.md` → "merge turu ✅ TAMAMLANDI". Aşağısı planın kendisi.

Play production incelemesi (#19) kapanınca girecek yedi PR (+ 24 Eylül'de
eklenen #626, sekizinci — aşağıda). Önerilen sıra:
**#565 → #562 → #579 → #576 → #554 → #557 → #547**.

⚠ **Dondurmanın artık YAZILI bir dayanağı var (22 Eylül 2026).** Play
destek talebine gelen cevap: *"each new submission will reset the review
turnaround time, as the evaluation period is counted from the date of the
most recent change"* — yani Play'e yeni bir paket yüklemek #19'un saatini
SIFIRLAR. ⚠ Ama kapsamı karıştırma: bağlayıcı olan **Play'e yükleme**,
`main`'e merge değil (merge yalnızca `mobile-build` + TestFlight'ı
tetikler, Play kuyruğuna dokunmaz). Merge dondurması yine de duruyor,
çünkü merge incelemedeki paketin `.aab`sini `mobile-latest`ten siliyor.
Cevabın tamamı ve talebin künyesi:
`marketing/play-store/console-formlari.md` → "Google cevapladı".

Sıra tahmin DEĞİL, ölçüldü (`main` = `3a55492`): yedisinin başı çekilip
`merge-tree` ile tek tek denendi, sonra ayrı bir çalışma ağacında *"her
adımda temiz birleşenler arasından, sonrasında en çok PR'ı temiz bırakanı
seç"* diyen ileriye bakan bir simülasyon koşuldu.

⚠ **"Çakışmasızları öne al" İŞE YARAMIYOR — denendi ve elendi.** Bugünkü
`main`'e karşı üçü temiz (#557, #576, #579), ama bu özellik ilk merge'ü
yaşamıyor: altı PR `mobile/docs/parca-log.md`'ye, altısı
`mobile/TESTING.md`'ye ekleme yapıyor. Hangisi önce girerse KALAN ALTISI
çakışıyor — simülasyonda en iyi adayın skoru bile **0**. Yani sıra
çakışmayı önlemiyor, yalnızca kimin bedava geçeceğini seçiyor. Ölçüt bu
yüzden "çakışmasız" değil, **küçükten büyüğe**: her çözüm olabildiğince
küçük kalsın, en geniş iki PR temiz zemine otursun.

⚠ **"Mobil tetiklemeyenleri öne al" seçeneği de YOK:** yedisi de
`mobile/app` ya da `mobile/kelimeki_core` altında KOD değiştiriyor, yani
her merge ayrı bir `mobile-build` + TestFlight yüklemesi demek.

| Sıra | PR | Dosya | Neden burada |
|---|---|---|---|
| 1 | **#565** oyun bitiş `platform` damgası | 3 | `parca-log`'a hiç dokunmuyor — turun tek gerçekten temiz halkası |
| 2 | **#562** kayıt onayı | 5 | küçük; tek dart dosyası + testi. ⚠ #32'nin E/F alternatifleri bunun SAHAYA inmesini bekliyor |
| 3 | **#579** 504 yeniden deneme | 6 | `mobile/TESTING.md`'ye dokunmuyor, yalnızca `parca-log` |
| 4 | **#576** zoom balonu otomatik kapanma | 8 | kapsam dar |
| 5 | **#554** taş değiştirme sınırı | 9 | MOTOR dosyası (`constants.dart` + `reducer.dart`) → golden vector'lar + `dart run test/run_all.dart` aynı turda |
| 6 | **#557** oyun ortasında giriş | 22 | en geniş; `Runner.xcodeproj` + `pubspec.lock` taşıyor |
| 7 | **#547** ham hata metinleri | 20 | turun tek **web** dosyasını (`src/utils/errorMessage.ts`) ve `web-ci.yml`i o taşıyor; parite kapısı `error_message_parity_test.dart` onunla geliyor → en son, temiz zeminde. `npm run lint` + `verify-error-messages` |
| 8 | **#626** gizlilik 6. bölüm + Huni v2 üye olayları (ROADMAP #33 + #36) | 8 | 24 Eyl'de eklendi, `merge-tree` ile ÖLÇÜLMEDİ. Tek mobil dosya `legal_modals.dart` (öteki yedisi dokunmuyor); `parca-log`/`mobile/TESTING.md`'ye dokunmuyor. Huni v2 PR 2 (mobil) ile birleştirilebilir. `verify-funnel-events` + `legal_text_test.dart` |

### Dal ↔ PR eşlemesi — ⚠ İKİ DALIN ADI İÇERİĞİYLE UYUŞMUYOR

⚠ **Merge turunda seçimi DAL ADINA göre yapma, PR NUMARASINA göre yap.**
Aşağıdaki son iki satır bunun nedeni: dal adları o dalın taşıdığı işi
tarif etmiyor (iş, adı başka bir konuya göre konmuş bir dalın üstüne
yazılmış). Ada güvenen biri sırayı sessizce karıştırır ve — daha kötüsü —
"bu dal zaten şu işti" diye yanlış PR'ı merge eder.

| Sıra | PR | Dal |
|---|---|---|
| 1 | #565 oyun bitiş `platform` damgası | `claude/oyun-bitis-platform-port` |
| 2 | #562 kayıt onayı | `claude/kayit-onay-port` |
| 3 | #579 504 yeniden deneme | `claude/gecici-sunucu-hatasi-retry-port` |
| 4 | #576 zoom balonu otomatik kapanma | `claude/zoom-balonu-otomatik-kapanma-port` |
| 5 | #554 taş değiştirme sınırı | `claude/tas-degistirme-siniri-port` |
| 6 | #557 oyun ortasında giriş | ⚠ `claude/mobile-latest-merge-conflict-lf2og7` |
| 7 | #547 ham hata metinleri | ⚠ `claude/app-store-play-review-status-9wecvh` |
| 8 | #626 gizlilik 6. bölüm + Huni v2 üye olayları | `claude/funnel-v2-privacy-text-853ycj` |
| 8 | #601 kaynak hunisi (`app` kanalı) | `claude/frozen-port-prs-merge-cis79o` |
| 9 | #611 filigran tavanı (#609'un port ikizi) | `claude/ipad-filigran-tasmasi` |

⚠ **#601 bu turun SEKİZİNCİSİ.** Yukarıdaki yedili sıra 21 Eylül'de
ölçüldüğünde #601 henüz yoktu; o da aynı dondurmayı bekliyor ve en sona
biniyor (`mobile/app/` altında yedi dosya taşıyor, yani o da mobil
derlemeyi tetikler).

⚠ **#611 DOKUZUNCU** (23 Eylül 2026, kullanıcı: *"diğerleriyle sonraki
sürüme dahil et"*). Web ikizi #609 zaten canlıda; #611 `board_widget.dart`e
dokunuyor, yani ROADMAP #26 (portta yükseklik bütçesi) aynı dosyada
başlayacağı için #26'dan ÖNCE merge edilmeli.

**Eşleme 22 Eylül 2026'da canlıdan ölçüldü** (`git ls-remote --heads
origin 'refs/heads/claude/*'` + açık PR listesi): `origin`'de sekiz
`claude/*` dalı var ve **sekizinin de açık bir PR'ı var** — öksüz dal YOK.
Bu kontrol tekrarlanmaya değer, çünkü bu depoda PR'sız bırakılmış dallar
iki kez gerçek iş kaybetti (kök `CLAUDE.md` → "Git / Branch Kuralı").

**Çakışmaların tamamı EKLEME çakışması** (`parca-log.md`,
`mobile/TESTING.md`, bir kez kök `CLAUDE.md`): iki tarafı da tut, sırala,
içerik kaybı yok. ⚠ `mobile/TESTING.md`'de bölüm NUMARALARI var —
birleştirdikten sonra yeniden sırala. `ROADMAP.md` bugünkü ölçümde yedisinde
de otomatik birleşiyor, ama sıra ilerledikçe bu değişebilir.

⚠ **`mobile/docs/surumler.md` → "SÜRÜM SENKRONU" tur SONUNDA bir kez**
güncellenir, her merge'de değil — yedi merge yedi build tetikler, anlamlı
olan sonuncusudur.

**Dokuzlu yeniden ölçüm (23 Eylül 2026, `main` = `184dba1`, TAM geçmişle):**
dokuz PR sırayla, arka arkaya birleştirildi — dokuzu da birleşiyor, her
dosyada TEK blok. Tek KOD çakışması **#565 ↔ #601**
(`mobile/app/lib/src/data/games_api.dart`, `game_finishes` satırı): #565
`platform`, #601 `utm_source: d.source` + misafirde `anon_id` ekliyor —
**üçü de tutulur**. Geri kalanı ekleme çakışması (`ROADMAP.md`,
`parca-log.md`, `mobile/TESTING.md`, #547'de iki `CLAUDE.md`). ⚠ Sığ klonda
#547 13 dosyada çakışıyor GÖRÜNÜYOR — yanlış alarm, önce
`git fetch --unshallow`.



⚠ **Ölçüm `main` = `3a55492`'ye ait.** `main` ilerlediyse sıra yeniden
ölçülmeli:

```
git fetch origin main $(for n in 547 554 557 562 565 576 579; do \
  echo "refs/pull/$n/head:refs/remotes/pr/$n"; done)
git merge-tree --write-tree --name-only origin/main refs/remotes/pr/<n>
```

## Sıradaki sürüme binecekler — 1.1.1 (723) ile sahaya inen 13 satır (26 Eylül 2026'da taşındı)

> 1.1.1 (723, `8c1828f`) 26 Eylül 2026'da iki mağazada yayına girdi; aşağısı
> o sürüme binen satırlar ve yayından önceki son durum paragrafı.

⚠ **DURUM (25 Eylül 2026): İKİ MAĞAZADA `1.1.0 (665)` = `9c62289`.** App
Store 15 Eylül'de, Play production (#19) 24 Eylül'de yayına aldı; senkron
kapandı (`mobile/docs/surumler.md` → "1.1.0 (665)"). Aşağıdaki tablo
merge turunun (25 Eylül) on PR'ı — `main`'de, mağazada YOK. Kullanıcı
kararı: Play'e yeni paket hemen gönderilmez, önce canlıdaki 665 birkaç gün
izlenir (~27-28 Eylül); iOS aynı paketle gider. Önceki durum paragrafları
(12 Eylül: 659/665 senkronu) arşivde.

| Commit / PR | Ne | Neden porta dokunuyor |
|---|---|---|
| (15 Eyl) | **YZ robot avatarı iPhone/iPad'de ortalı değildi** | ⚠ **SÜRÜME BİNİYOR:** `ui/game/player_avatar_row.dart`. Apple Color Emoji'nin mürekkebi kendi kutusunda ortalı değil (advance ≈ 1,26 em, mürekkep 1,0 em ve sola yaslı); `Container(alignment: center)` kutuyu ortalıyor, mürekkebi değil. Kullanıcının ekran görüntüsünden daire maskesiyle ÖLÇÜLDÜ, dört yalıtık robotta birebir: **yatay −0,131 em · dikey +0,083 em**. Telafi aynı değerin tersi, YALNIZCA Apple platformlarında (Linux/Noto ölçümü 0,00 em → Android'de sapma yok). Kapı: `avatar_emoji_nudge_test.dart` (3 test; ⚠ piksel ölçmez — cihaz maddesi `mobile/TESTING.md` §29). **858 test yeşil**. Web ikizi bilerek dışarıda (ölçülmedi, telafisi CSS'e girer). Kayıt: Parça 210 |
| (15 Eyl) | **App Store ürün sayfası dili "EN English" görünüyordu** | ⚠ **SÜRÜME BİNİYOR:** `ios/Runner/Info.plist` + `Runner.xcodeproj/project.pbxproj`. Apple bu satırı Connect'ten değil PAKETTEN okuyor (`CFBundleLocalizations`, yoksa `CFBundleDevelopmentRegion`); ikisi de `flutter create` varsayılanındaydı (`en`). Artık `tr`. ⚠ Yalnızca YENİ derleme işlenince etkisini gösterir; Connect'te tıklanacak düğme yok. ⚠ Uygulama İÇİ yerelleştirme ayrı iş ve AYNI GÜN yapıldı: `flutter_localizations` + `MaterialApp` delegeleri + `supportedLocales: [tr]` (Parça 209) — öncesinde metin seçme menüsü/semantik etiketler İngilizceydi; `GlobalCupertinoLocalizations` olmadan hata YALNIZCA iPhone'da görünürdü. Kapı: `test/localization_test.dart` (3 test, ikisi duyarlılık kanıtlı); **855 test yeşil**. Kayıt: Parça 208-209 + `marketing/app-store/console-formlari.md` §17 |
| (15 Eyl) | **Oyun ORTASINDA giriş: ad "Misafir" kalıyor + bulutta HAYALET "Devam Eden Oyun"** | ⚠ **SÜRÜME BİNİYOR:** `game/game_session_host.dart` (YENİ) + `ui/setup/setup_screen.dart`. Kullanıcı cihazda bildirdi (1.1.0/665, `Derleme 9c62289`): bitiş ekranı "Misafir" diyor, Setup'ta aynı oyun girişin yapıldığı ANIN skorlarıyla listede kalıyor. Kök sebep web'de VAR olan iki effect'in portta hiç yazılmamış olması (mid-game `RENAME_PLAYER` + autosave hedefinin `user`a bağlı olması); ayrıca Setup'ın auth dinleyicisi oyun ekranı açıkken `migrateGuestSave` koşturup ikinci satırı doğuruyordu (kapı: `_gameRouteOpen`). **Web'de değişiklik YOK.** Kapılar: `game_session_host_test.dart` (5 test) + `setup_screen_test.dart` → "oyun ekranı AÇIKKEN giriş… TEK bulut satırı"; duyarlılık iki yönde de kanıtlandı; **852 test yeşil**. Kayıt: Parça 207 + `docs/decisions/local-game-persistence.md`. Cihaz maddesi: `mobile/TESTING.md` §28 |
| (13 Eyl) | **Ham hata metinleri kullanıcıya gösteriliyordu** — `{"message":"Gateway Timeout"}` | ⚠ **SÜRÜME BİNİYOR:** yeni `util/error_message.dart` + sekiz çağrı yeri (`auth_modal` · `reset_password_modal` · `account_settings_modal` · `delete_account_modal` · `chat_modal` · `feedback_modal` · `online_game_screen` · `friends_api`) + `main.dart` (telemetri bağı). Kullanıcı App Store ekran kaydı çekerken giriş penceresinde YAKALADI. Web ikizi aynı PR'da (`src/utils/errorMessage.ts` + `api.ts`'te 45 satır `rethrowSupabase`e çevrildi — SQLSTATE yolda düşüyordu). ⚠ Sunucunun Türkçe redleri (P0001: "Sıra sende değil.") KORUNUYOR, en büyük regresyon riski oydu. Kapılar: `npm run verify-error-messages` (66 kontrol) · `error_message_parity_test.dart` (22 test); **868 test yeşil**. Kayıt: `docs/decisions/telemetry.md` → "Ham hata metni" |
| (16 Eyl) | **Oyun bitiş telemetrisine `platform` damgası** | ⚠ **SÜRÜME BİNİYOR:** `data/games_api.dart` → `logGameFinish` artık `game_finishes`e `'platform': currentPlatform` yazıyor. Web yarısı + sunucu 16 Eylül'de `main`'e girdi (PR: admin paneli açılır tabloları); bu PR o işin **port ikizi** ve kullanıcı kararıyla AYRI bırakıldı — *"Mobile dokunma"*, inceleme dondurması sürüyor. Admin panelindeki "Oyun Sayısı" grafiğinin platform kırılımını (Web/iOS/Android/Diğer) besleyen tek alan — **bu PR merge edilene kadar app'ten biten her oyun "Diğer" kovasında görünür**, sunucu tarafı hazır olmasına rağmen. Kolon + geriye doldurma canlıda uygulandı (`20260916054513_game_finishes_platform`; geçmişin %71'i `games`ten kurtarıldı). Davranış değişikliği YOK, yeni izin/veri sınıfı YOK (`games.platform` aynı değeri zaten aylardır yazıyor). Kararlar: `docs/decisions/admin-panel.md` → "Açılır tablolar + üç grafiğin kaldırılması"; cihaz maddeleri `docs/testing-admin.md` §9.17 |
| (16 Eyl) | **Kayıt onayı: kırmızı uyarı BÜYÜK+kalın · onay linki pencereyi kapatıyor** — port yarısı | ⚠ **SÜRÜME BİNİYOR** (⛔ PR henüz merge EDİLMEDİ — Play production incelemesi/665 dondurması): `ui/auth/auth_modal.dart` (mesajın eylem cümlesi `Text.rich` ile kalın+BÜYÜK; `AuthService` dinleyicisiyle oturum açılınca pencere kendini `pop` ediyor) · `app/test/signup_test.dart` (İKİ yeni widget testi). **Web yarısı AYRI PR (#561) ve merge edildi**, yani hata web'de düzeldi, mobilde ancak bu sürümle düzelir. ⚠ Port farkı bilinçli: web'de pencere bir BİLEŞEN (efekt kapatıyor), portta bir ROTA — kapanma yalnızca *"oturum yokken açıldı"* geçişinde tetikleniyor (`_oturumVardi`), çünkü mount anında koşulsuz bir `pop` pencereyi değil SAYFAYI kapatırdı (widget testleri modalı doğrudan `Scaffold` gövdesine gömüyor). Duyarlılık kanıtlandı: dinleyici susturulunca yeni test düşüyor. Kayıt: Parça 211, cihaz maddesi `mobile/TESTING.md` §30 |
| (17 Eyl) | **504 geçici sunucu hatası yeniden denenir + oturum kapısı** | ⚠ **SÜRÜME BİNİYOR:** `util/offline_notice.dart` (`isTransientServerError`) + `data/online_games_api.dart` (`_fetchWithRetry` · `load()` rapor kapısı · gateway `hasValidSession`). Admin panelindeki `client_errors` yığılmasından çıktı: 62 kaydın 11'i `online_games_repo.load` → 504 (android 9 · ios 2, 8 cihaz). Sunucu ELENDİ (aynı RPC en ağır kullanıcıda 12,7 ms), kusur sınıflandırmadaydı — 504 taşıma kalıplarına uymadığı için tekrarlanmıyor ve telemetriye düşüyordu. İkinci iş: oturumu düşmüş istemcinin yetki hatası artık raporlanmıyor (web `reportLiveListError` paritesi); oturum VARKEN gelen aynısı raporlanmaya devam ediyor. Web yarısı 17 Eyl'de `main`'e girdi (#578). Kapı: `live_games_test.dart` dört yeni vaka, duyarlılığı kanıtlandı |
| (16 Eyl) | **Zoom tanıtım balonu 4 sn sonra kendi kendine kapanır** | ⚠ **SÜRÜME BİNİYOR:** `ui/game/board_zoom.dart` (`kZoomHintAutoHide`) + iki oyun ekranı (`game_screen.dart` · `online_game_screen.dart`). Oyuncu bildirdi: *"tanıtımdan sonra zoom özelliği için sürekli kalan uyarı mesajı oyun oynamayı zorlaştırıyor... 3-5 saniye sonra gidecek şekle getirelim. İnsanlar okumuyor."* Öncesinde balonu kapatan TEK şey zoom'u denemekti. ⚠ Kapanma **"denedi" SAYILMAZ** (`markZoomTried` çağrılmaz), yani tavan 2 kuralı DEĞİŞMEDİ — denemeyen oyuncu balonu ikinci açılışta yine görür. Web yarısı ayrı PR'da (`ZOOM_HINT_AUTO_HIDE_MS`, aynı gün `main`'e girdi); bu PR port ikizi ve inceleme dondurması yüzünden AYRI bırakıldı. Kapı: `zoom_hint_test.dart` → "balon KENDİ KENDİNE kapanır" (erken kapanmayı da ölçüyor) |
| (14 Eyl) | **Taş değiştirme sınırı: torbada kalandan fazlası değiştirilemez** — port yarısı | ⚠ **SÜRÜME BİNİYOR** (⛔ PR henüz merge EDİLMEDİ — mağaza incelemesi/665 dondurması): `kelimeki_core/lib/src/constants.dart` (`maxSwapCount` + `swapLimitMessage`) · `kelimeki_core/lib/src/engine/reducer.dart` (seçim anı + `_confirmSwap` ikinci kapısı + `_aiPlay` dilimi) · `app/test/swap_limit_parity_test.dart` (YENİ) · `kelimeki_core/test/run_all.dart` (`testSwapLimit`). Kullanıcı raporu (Asnmzr): torbada 4 taş kalmışken 7 taş değiştirilebiliyordu. ⚠ **Web + sunucu yarısı AYRI PR (#553) ve sunucu ZATEN CANLIDA** (migration `20260914152808` + `play-ai-turn` v10) — yani **Canlı oyun eski pakette bile doğru davranıyor, YEREL oyun ancak bu sürümle düzeliyor**. Golden vector'lar DEĞİŞMEDİ (mevcut senaryoların hiçbiri bu yola girmiyordu); Dart core 6883 → **6890** kontrol, duyarlılık düzeltme geri alınarak kanıtlandı (5 hata). Kayıt: Parça 206, cihaz maddesi `mobile/TESTING.md` §27 |
| (22 Eyl) | **Kaynak Hunisi'nde app görünür oldu** — huninin DÖRT adımı da damgalanıyor | ⚠ **SÜRÜME BİNİYOR:** `data/device_stamp.dart` (YENİ) · `data/visits_api.dart` (YENİ) · `data/games_api.dart` (`game_starts`/`game_finishes` artık `anon_id`+`utm_source` yazıyor) · `data/auth_service.dart` (kayıtta `utmSource`) · `bootstrap.dart` · `ui/app.dart`. Kullanıcı bildirdi (*"bilinmeyen 1, üye 20 — %2000 conversion not possible"*) ve asıl işi istedi: *"Kaynak belliyse onun altına girecek… bilinmemesi mümkün olmamalı çünkü ya web'den direkt gelmiştir ya da app'den"*. Öncesinde port dört adımın HİÇBİRİNDE damgalamıyordu; app'in tabloya kattığı tek şey 20 damgasız üyeydi. Kaynak `'app'` (deep link'ten gerçek `?ref=` gelirse O kazanır). Web ikizi bu PR'dan DÜŞTÜ: #625 (24 Eyl) `app`i zaten **Mobil Uygulama** kanalına eşliyor ve huniyi Üye Kalitesi kohortuna indirdi; port damgası olmazsa yeni app kayıtları orada `Bilinmiyor`a düşer. Sunucu: `20260922070950_guest_visits_app_rows_out_of_web_breakdowns` CANLIYA UYGULANDI (app satırları web'e özgü iki dökümden eleniyor). ⚠ Gizlilik metni değişmedi — zaten platform-nötr kapsıyor (gerekçe: `docs/decisions/admin-panel.md`). Kapı: `test/source_stamp_test.dart` (9 vaka). Cihaz maddesi `mobile/TESTING.md` §32 |
| (23 Eyl) | **iPad yatayda filigranlar tahtadan taşıyordu** (köşe rakamı + "X2") | ⚠ **SÜRÜME BİNİYOR:** `ui/game/board_widget.dart` — punto ekran genişliğinden geliyordu, iPad yatayda tahta YÜKSEKLİĞE sığdırıldığı için punto tavanda (220/165) kalırken tahta küçülüyordu. Punto artık tahtanın kendi genişliğiyle de sınırlı (oran web'in 320 px'teki oranı: 0,371 / 0,279), telefonda tavan devreye girmiyor → web paritesi aynen. Web ikizi #609'da CANLIDA (taşma web'de görülmüştü: ana ekran uygulaması, iPad yatay). Portta bugün tahta yalnızca genişlikten boyutlandığı için etkisi Split View'le sınırlı; asıl işlevi **#26'nın (yükseklik bütçesi) ön koşulu** olmak. Kapı: `board_render_test.dart` → "filigran tahtadan taşmaz — iPad yatay" (düzeltme olmadan düşüyor); **847 test yeşil** |
| (24 Eyl) | **Gizlilik 6. bölüm: Huni v2 üye olayları + "dört → yedi"** (#626, ROADMAP #33 + #36) | ⚠ **SÜRÜME BİNİYOR:** `ui/auth/legal_modals.dart` — web `LegalContent.tsx`in birebir kopyası (metin (6)+(7) + `Son güncelleme` tarihi); `legal_text_test.dart` iki tarafın tarihini karşılaştırıyor. Web yarısı (üye olaylarının bayrağı) merge anında canlı. |
| (25 Eyl) | **Sürüm 1.1.0 → 1.1.1** (tur sonu PR'ı) | ⚠ **SÜRÜME BİNİYOR:** `pubspec.yaml` + `config/env.dart`. App Store onaylanmış 1.1.0 trenine yeni build almıyor (`90186`/`90062`); turun altı `main` derlemesi TestFlight adımında bu yüzden düştü. Kayıt: `mobile/docs/surumler.md` → "1.1.1" |

### Dondurulmuş port PR'ları — merge turu ✅ TAMAMLANDI (25 Eylül 2026) · tur kararları + TEST PLANI (1.1.1 yayını ile kapandı, 26 Eylül)

On PR tek günde, sırayla merge edildi: **#565 → #562 → #579 → #576 → #554
→ #557 → #547 → #601 → #611 → #626**. Her birinde `main` dala birleştirildi
(çakışmaların hepsi `ROADMAP.md`/`parca-log.md`/`mobile/TESTING.md`
eklemesiydi, bir de beklenen `games_api.dart` satırı), CI'ın yedi/dokuz
kontrolü (iOS derlemesi dahil) yeşilken squash edildi. Sıra planı, dal ↔ PR
eşlemesi ve çakışma ölçümleri arşivde: `docs/decisions/roadmap-arsiv.md` →
*"Dondurulmuş port PR'ları — merge turu SIRASI"*.

Turda alınan üç karar (kayıt için):
- **#601'in WEB yarısı merge'e girmedi** — #621/#622/#625 Kaynak Hunisi'ni
  bu arada "Kanal → Üye Kalitesi"ne indirmiş, `app`i "Mobil Uygulama"
  kanalına zaten eşliyordu. Port damgası + iki migration girdi (gerekçe:
  `docs/decisions/admin-panel.md` → "Port kaynak damgası (#601)").
- **Numara çakışmaları:** `mobile/TESTING.md` #547 → §31, #601 → §32;
  `parca-log` #601 → Parça 214 (205 #547'nindi).
- **`mobile-build` `cancel-in-progress`**: arka arkaya merge'lerde `main`'in
  önceki derlemesi iptal olur, yani TestFlight'a her PR için ayrı build
  GİTMEDİ; bağlayıcı olan SONUNCUSU (`fe3a25b`).

### Tur sonu TEST PLANI — son derleme üzerinde, BİR kez (23 Eylül 2026)

Kullanıcı kararı: dokuz PR tek sürümle çıkıyor, test her merge'de değil
SON derlemede yapılır. Sürüm "tamam" sayılmadan ÖNCE üçü birden:

1. **Son `main` commit'inde CI yeşil** (web CI'ın `parite` işi dahil) **ve
   son `mobile-build` koşusu BÜTÜN adımlarını bitirmiş** — CI yeşilken
   TestFlight yüklemesi ya da `.aab` imzası ayrıca düşebilir.
2. **Android `.apk` ile tam tur** — dokuz PR'ın `mobile/TESTING.md`
   maddeleri. Sekiz PR (#565 #562 #579 #576 #554 #547 #601 #611) yalnızca
   ortak Dart kodu değiştiriyor, yani APK'da doğrulanan iOS'ta da doğrudur.
3. **iPhone'da (TestFlight) KISA kontrol — yalnızca #557 için:** #557
   APK'nın hiç taşımadığı iOS dosyalarına dokunuyor (`Info.plist` +
   `Runner.xcodeproj` → paket dili `tr`; `flutter_localizations` → iOS'ta
   metin seçme menüsünü Cupertino çiziyor). Uygulama açılıyor mu, metin
   seçme menüsü Türkçe mi, kısa bir duman turu. Tam listeyi iOS'ta
   TEKRARLAMA.

⚠ Sunucuya dayanan PR'larda (ör. #601 huni damgası) ilgili migration/Edge
Function'ın CANLIDA olduğunu da doğrula — istemci alanı gönderir, sunucuda
karşılığı yoksa sessizce düşer. Adım adım test listesi tur sonunda,
derleme hazır olunca verilecek.
✅ Liste hazır (25 Eylül 2026): `mobile/docs/testing-1-1-1-turu.md`.
✅ #601'in iki migration'ı canlıda (`list_migrations`, 25 Eylül 2026).
⚠ **Test, 1.1.1 derlemesi üzerinde koşulur** — 1.1.0 numaralı tur
derlemeleri TestFlight'a yüklenemedi (`mobile/docs/surumler.md` → "1.1.1").


## Sıradaki sürüme binecekler — 12 Eylül durum notları + 665'te çıkan üç satır (25 Eylül 2026'da taşındı)

> `ROADMAP.md`'deki tablo 665 (`9c62289`) yayındaki paket olunca yeniden
> kuruldu; aşağısı eski başlık paragrafları ve 665'le sahaya inmiş üç satır.

⚠ **GÜNCELLEME (12 Eylül 2026, akşam): aşağıdaki üç satır ARTIK PAKETTE.**
PR #533'ün merge'i koşu **#665**'i tetikledi; `mobile-latest` ezildi ve
TestFlight'a 665 yüklendi. Kullanıcı kararı: **ASC'de her zaman son derleme
iliştirili olur, Play aynı numarayla takip eder** — ASC 665'e çekiliyor,
Play'e 13 Eylül'de 665'in `.aab`si yüklenecek. Kural ve aradaki pencerenin
riski: `mobile/docs/surumler.md` → "SÜRÜM SENKRONU". Senkron bitince bu
tablo yeniden BOŞALIR ve tur arşive taşınır.

⚠ **DURUM (12 Eylül 2026): 1.1.0 (659) SAHADA.** `7bccbf7` Play'in kapalı
testinde (Alpha) yayınlandı — gönderim ≤ 12:24, yayın ~13:42 (kullanıcı
bildirdi). Aynı kod App Store Connect'in 1.1.0 sürüm kaydında da iliştirili,
yani **iki mağaza ilk kez tek NUMARADA ve tek PAKETTE**. Turun tablosu
kuralı gereği aynı gün `docs/decisions/roadmap-arsiv-cilt-1.md` → **"1.1.0 sürüm
turu"**na taşındı (ROADMAP yalnızca AÇIK maddeleri tutar). Paket künyesi ve
sürüm notları: `mobile/docs/surumler.md` → "1.1.0 (659)".

⚠ **Liste yayın GÜNÜ yeniden doldu — üç satır** (aşağıda). 8 Eylül'ün
tıpatıp tekrarı: bu tablonun "boş" hâli bir DURUM değil, bir AN. Doğrulama
komutu (yayındaki paketin sha'sıyla):
`git log --oneline 7bccbf7..origin/main -- mobile/app mobile/kelimeki_core`

⚠ **`mobile-latest` her mobil derlemede ÜZERİNE yazılır** — sıradaki sürüm
adı Play'e yüklenene kadar `main`'e giren her mobil iş bu paketi de
değiştirir (1.0.4/467 dersi, arşivde). Yüklemeden önce indirdiğin `.aab`nin
derleme sha'sını `main`'in başıyla karşılaştır.

**Kapalı testteki paket:** 1.1.0 (659) = commit `7bccbf7` (#529),
12 Eylül 2026'da yayınlandı. Bir öncekisi: 1.1.0 (627) = `a4c809b` (#514).

**YAYINDAKİ PAKETTEN (659, `7bccbf7`) SONRA porta dokunan işler — sıradaki
sürümün içeriği:**

| Commit / PR | Ne | Neden porta dokunuyor |
|---|---|---|
| (12 Eyl) | **Oyun sonu kutlaması** — ilk galibiyet (girişli) / ilk puan + giriş çağrısı (misafir) | ⚠ **SÜRÜME BİNİYOR:** `util/onboarding.dart` · `storage/flags_store.dart` · `data/stats_api.dart` (`wins` alanı) · `ui/game/game_over_modal.dart` · iki oyun ekranı (+ web ikizi `utils/onboarding.ts` · `GameOver.tsx` · `App.tsx` · `OnlineGameScreen.tsx`). Karar saf fonksiyonda, İKİ dal AYNI şeyi ölçmüyor (girişli: GALİBİYET + hesabın `wins`i; misafir: PUAN + cihaz bayrağı) — gerekçe `docs/decisions/onboarding.md`. Kapılar: `npm run verify-tutorial-script` (dokuz vaka + CTA içermesi) · `tutorial_parity_test.dart` (metin paritesi); **846 test yeşil**. ⚠ Port farkı: portta oyun ekranından açılan giriş penceresi yok → misafir metni düz, web'de buton. Cihaz listesi `TESTING.md` §13.7 |
| (12 Eyl) | **Bağlamsal ipucu tavanı 2 → 1** (ipucu başına) | ⚠ **SÜRÜME BİNİYOR:** `util/onboarding.dart` (+ web ikizi `src/utils/onboarding.ts`). Kullanıcı kararı: *"İlk defa oynayan kişiye oyun sırasında çıkan max 6 gösterim iyi bir deneyim değil. Onu her bir mesaj için 1 kere olacak şekilde düzelteceğiz."* Üç ipucu × tavan 2 = **6 balon**du, artık en fazla **3**. Tavanın ipucu BAŞINA olması ve sıranın sabitliği (`vergi › carpan › bolge`) DEĞİŞMEDİ. Değer iki tarafta da sabitten okunuyor (testler/doğrulayıcı hard-code etmiyor), parite `tutorial_parity_test.dart` ile kilitli. Kapı: `npm run verify-tutorial-script` yeşil |
| (12 Eyl) | Canlı oyunda rafın üstündeki **mesaj satırı yazı ölçeğinde kesiliyordu** | ⚠ **SÜRÜME BİNİYOR:** `ui/live/online_game_screen.dart` — `SizedBox(height: 30)` + `maxLines: 2` → `ConstrainedBox(minHeight: 30)`, `maxLines`/`ellipsis` kaldırıldı. Kullanıcı iPhone'da ekran görüntüsüyle bildirdi (2. satır yarım). ⚠ **Android'de de vardı** — dosya tek, `textScaler` iki platformda da sistemden geliyor. ⚠ **Aynı hata 2 Eylül 2026'da YEREL ekranda düzeltilmişti** (`game_screen.dart` + `message_line_test.dart`); Canlı ikizi o turda atlandı — kök `CLAUDE.md`'nin "ikisi deseni paylaşıyor" çiftinin bir kez daha kaçırılması. Web ikizi ZATEN doğruydu (`min-h-[30px]`, iki ekranda da), yani web'de değişiklik YOK. Kapı: `online_game_screen_test.dart` → "mesaj satırı ölçekte kesilmez" (ölçek 1,0 + `kMaxTextScale`), duyarlılığı kanıtlandı (+10 px ile düşüyor); **845 test yeşil**. Kayıt: Parça 203, cihaz maddesi `mobile/docs/testing-ux-turlari.md` §25 |

## 0. FAZ B — Google Play yayını — ✅ **KAPANDI: PLAY PRODUCTION'DA YAYINDA** (24 Eylül 2026; eski başlık: SIRA OMURGASI)

**Durum eki (13 Eylül 2026, 00:14):** Bu fazın takvimini belirleyen kısıt
— aşağıdaki "12 tester × 14 gün" — **tamamen kapandı**: production erişimi
onaylandı (`console-formlari.md` §7). Fazın kalanı artık takvim değil karar
işi: 665 paketi hangi kanala yüklenecek (kapalı test ↔ production) ve
production sürümünün kendi incelemesi.

**Durum (22 Ağustos 2026):** Play Console hesabı açıldı ve kayıt işlemleri
bitti (*Personal account*, Account ID `5939732949280610022`), henüz **sıfır**
uygulama var. Aşağıdaki 1, 2 ve 4 numaralı maddeler bu fazın parçaları —
bu bölüm onların **hangi sırayla** yapılacağını söyler.

**TAKVİMİ BELİRLEYEN TEK ŞEY:** Kasım 2023'ten sonra açılan **kişisel**
hesaplarda Play, production'a başvurmadan önce kapalı testte **en az 12
tester'ın 14 gün boyunca kesintisiz kayıtlı** kalmasını istiyor. Yani
"her şey bitince yayınlarım" MÜMKÜN DEĞİL — ortada daha başlamamış 14
günlük bir sayaç var. Sol menüdeki **Android developer verification**
(kimlik doğrulama) da tamamlanmalı.

**Bu yüzden sıra "kolaydan zora" değil: ÖNCE SAYACI BAŞLAT.** Ağır işler
(hesap silme, deep link) o 14 gün içinde paralel yürür.

### 0.A — Sayacı başlatan minimum (bunlar olmadan dosya YÜKLENEMEZ)

**Model: Opus 5, efor `high`.** Tasarım kararı az, ama 0.A1'in kaybı
telafi edilemez (aşağı bkz.) — Sonnet'e verme.

Dördü de **ölçülmüş** eksikler, tahmin değil:

| | Eksik | Kanıt | Yapılacak |
|---|---|---|---|
| 0.A1 | ✅ **BİTTİ** (22 Ağu 2026) — release DEBUG anahtarıyla imzalanıyordu | `build.gradle.kts:31` → `signingConfigs.getByName("debug")` + `// TODO` | Upload keystore üretildi (RSA 4096, 2054'e kadar); `key.properties` varsa release, yoksa **bilerek** debug'a düşüyor |
| 0.A2 | ✅ **BİTTİ** (22 Ağu 2026) — CI yalnızca `.apk` üretiyordu | `mobile-build.yml:157` → `flutter build apk --release` | `android` işine `.aab` adımı eklendi; secret yoksa sessizce atlar, varsa paketin imzasını **geri okuyup** doğrular |
| 0.A3 | ✅ **BİTTİ** (22 Ağu 2026) — sürüm `0.1.0+1`di | `pubspec.yaml` + `env.dart` (`appVersion`) | İkisi de **`1.0.0`**; senkron artık `test/app_version_parity_test.dart` ile ZORLANIYOR. `versionCode`'u CI `--build-number=run_number` ile veriyor |
| 0.A4 | ✅ **BİTTİ** (23 Ağu 2026) | `marketing/play-store/` | İkon (512) + öne çıkan görsel (1024×500) + başlık/kısa/tam açıklama üretildi (`npm run generate-play-assets`). Telefon ekran görüntüleri **gerçek cihazdan alındı** (7 kare, 1080×2400) ve Play'in 2:1 oran tavanına sokmak için **1080×2072'ye kırpıldı**; dosyalar kullanıcıda. Kırpmanın neden zorunlu olduğu `marketing/play-store/metin.md` → "Teknik gereksinim" |
| 0.A5 | ✅ **BİTTİ** (23 Ağu 2026) — politika YALNIZCA SPA modalıydı | `?gizlilik=1` | `/gizlilik/` · `/kullanim-kosullari/` · `/hesap-silme/` derleme zamanı statik sayfa; metin tek kaynakta. Sonuncusu Data safety formunun istediği **web silme adresi** |

**0.A1 + 0.A2 + 0.A3 BİTTİ (22 Ağustos 2026).** GitHub secret'ları
(`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`) kullanıcı
tarafından girildi. Ayrıntı, ölçümler ve negatif eşler: `mobile/CLAUDE.md`
→ "Play Store İmzalama ve `.aab`".

**CI'DA DOĞRULANDI (23 Ağustos 2026, koşu 32644482976, sha `a22cea6`):**
`.aab` gerçekten üretildi (60.9 MB, artefakt `kelimeki-aab`) ve log'daki
`beklenen:` / `paket   :` parmak izleri hem birbirine hem üretilen upload
anahtarına eşit — yani secret'lar okundu, Gradle `key.properties`i gördü,
paket debug değil upload anahtarıyla imzalandı. `.apk` artefaktı da
yerinde (Appetize akışı bozulmadı).

**ÖLÇÜLDÜ (24 Ağustos 2026) — ikisi de temiz, aksiyon GEREKMİYOR.** Kaynağa
değil YAYINLANMIŞ pakete bakıldı: `mobile-latest`teki `kelimeki.apk`
(sha `18689eb`) indirilip derlenmiş `AndroidManifest.xml`i çözüldü.

| | Ölçülen | Sonuç |
|---|---|---|
| `minSdkVersion` | **24** (Android 7.0) | — |
| `targetSdkVersion` | **36** | Android'in en yeni API seviyesi; Play'in asgarisinin ALTINDA olması mümkün değil → **pinlemeye gerek yok** |
| İzinler | **3 adet** (aşağı) — Play'in `.aab`'de gösterdiği **4** (bkz. not) | Data safety beyanı etkilenmiyor |

İzinlerin tamamı: `INTERNET` (Parça 131 düzeltmesi — pakette olduğu böylece
ikinci bir yoldan da doğrulandı), `ACCESS_NETWORK_STATE` (connectivity_plus)
ve `com.kelimeki.kelimeki.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
(AndroidX'in kendi ürettiği iç izin — kullanıcıya görünmez, beyan edilmez).

**DÜZELTME (25 Ağustos 2026):** yukarıdaki "3 izin" YAYINLANMIŞ `.apk`'dan
ölçülmüştü; Play Console'un paket ayrıntısı `.aab` için **4** gösteriyor.
Fark `com.android.vending.CHECK_LICENSE` — beyanı değiştirmiyor (çalışma
zamanı izni değil, veri toplamıyor). Ders: `.apk` ölçümü `.aab`'yi
kanıtlamıyor, Play bundle'ı işlerken manifeste ekleme yapabiliyor. Ayrıntı:
`marketing/play-store/console-formlari.md` § 6.

**`image_picker` HİÇBİR izin eklememiş** — bu dosyanın beklediği risk
gerçekleşmedi. Modern Android'de Photo Picker/SAF üzerinden çalıştığı için
depolama/medya izni istemiyor. Yani Data safety formunda medya erişimi
beyan edilmeyecek.

**0.A bölümünün TAMAMI bitti.** Sıradaki: ilk `.aab` yüklemesi → kapalı test
kanalı → 12 tester → 14 günlük sayaç başlar.

**Console'a girilecek her formun cevabı yazıldı (24 Ağustos 2026):**
`marketing/play-store/console-formlari.md` — adım sırası, Data safety veri
türü eşlemesi (her satırın kodda karşılığıyla), IARC anketi, App access test
hesabı, kapalı test kanalı ve tester metni. Vitrin METİNLERİ hâlâ
`metin.md`'de.

**ÖLÇÜLDÜ (24 Ağustos 2026) — `.aab` indirilebilir DEĞİLDİ, düzeltildi:**
0.A2 paketi yalnızca `actions/upload-artifact` ile bırakıyordu; artefakt
bağlantısı oturum istiyor ve dosyayı ZIP'liyor — yani iPad'den yükleyecek
kişi için `.apk`nın 7 Ağustos'ta çözülen probleminin aynısı hâlâ açıktı
(`build-and-distribution-log.md` → Appetize). `mobile-build.yml`'in release
adımı artık `kelimeki.aab`'yi de `mobile-latest`e koyuyor:
`https://github.com/alpcapa/kelimeki/releases/download/mobile-latest/kelimeki.aab`.
Artefakt DURUYOR. **DOĞRULANDI (25 Ağustos 2026, koşu 349, sha `5eddf3d`):**
dosya release'te, 60.929.323 bayt. Kanıt PR'da alınamazdı — release adımı
PR'da bilerek atlanıyor (workflow başlığındaki "YAYINLAMA" notu) — bu yüzden
merge sonrası ilk `main` koşusunda okundu.
**Play'e YÜKLENEN: 372** (26 Ağustos 2026 sabahı, kapalı test — Release name
`372 (1.0.0)`). Uygulama içi hesap silmeyi İÇEREN ilk paket bu.
Console'un paket ayrıntısından ölçüldü: `targetSdk` **36**, `minSdk` **24+**,
**4 izin**, ABI 3, ekran düzeni 4, gerekli özellik 2 — yani 349'un satırıyla
her sütunda aynı.

**Yüklenmeye hazır EN YENİ paket: 374** (koşu 374, sha `42a1f67`, `.aab`
26 Ağustos 05:42'de `mobile-latest`e yüklendi — 60.972.640 bayt). 372'den
tek farkı silme onayındaki uyarı cümlesinin kırmızı/kalın olması (#341) —
**kozmetik**, bu yüzden 372 için ayrı bir yükleme turu harcanmadı. Bir
sonraki mobil sürüm bu tabandan gider.

**370 neden atlandı:** aynı akşam Kullanım Koşulları §2'ye hesabı kendin
silme cümlesi eklendi (#338) ve hukuki metnin tarihi portu da zorunlu kıldı
(`legal_text_test.dart`) — yani 370 daha yüklenmeden bayatladı.
**Kalıcı ders: hukuki metne dokunmak her zaman bir paket turudur**, "tek
cümle" diye ucuz sayma. **İkinci ders — koşu numarası ardışık DEĞİL:** sayaç
PR koşularında da ilerliyor, 371'i #338'in kendi koşusu yedi. Bir sonraki
paketin numarasını önceden yazma, merge sonrası `main` koşusundan OKU.

**Tuzaklar — 0.A1:**
- **Keystore repoya GİRMEZ.** `*.jks`/`key.properties` gitignore'a; CI'a
  base64 GitHub secret olarak. Bu dosyayı **kullanıcı kendi tarafında da
  yedeklemeli** — Claude'un ürettiği bir dosyanın tek kopyası CI'da kalırsa
  iş kaybedilebilir.
- **Play App Signing'e kaydol.** Kaydolursan upload anahtarı kaybedilse
  bile sıfırlanabilir; kaydolmazsan anahtarın kaybı = uygulamanın bir daha
  asla güncellenememesi.
- **`assetlinks.json`'a hangi parmak izinin gireceği bu kararla değişiyor:**
  Play App Signing kullanılıyorsa oraya **Play'in ürettiği** SHA-256 girer,
  senin upload anahtarınınki DEĞİL. Yanlışını koymak App Links'i sessizce
  kırar (madde 1 ile aynı iş).
  **YAPILDI (25 Ağustos 2026):** dosya `public/.well-known/assetlinks.json`
  olarak yazıldı, içinde Play'in ürettiği parmak izi var (`2B:7D:26:11…`) —
  upload anahtarı (`B6:CD:FB:A9…`) DEĞİL. ⚠ Değer, App signing sayfasının
  anahtar TABLOSUNDAN değil, aynı sayfanın **"Digital Asset Links JSON"**
  panelinden okunur; ilk tur tablodan okunup yanlış parmak iziyle canlıya
  çıktı ve aynı gün düzeltildi. Ayrıntı ve ölçümler:
  `marketing/play-store/console-formlari.md` → §6.6.

**Tuzaklar — 0.A2/0.A3:**
- `targetSdk` hâlâ `flutter.targetSdkVersion`'dan geliyor
  (`build.gradle.kts:47`), yani pinli DEĞİL — ama ölçüldüğünde **36** çıktı
  (yukarı), o yüzden bugün pinlemeye gerek yok. Flutter kanalı geri giderse
  bu sessizce düşebilir; sürüm yükseltmelerinde yeniden ölç.
- `image_picker`'ın izin eklemediği **ölçüldü** (yukarı) — paket yalnızca 3
  izin taşıyor ve hiçbiri medya/depolama değil.
- **Paket adı `com.kelimeki.kelimeki` ilk yüklemeden sonra KALICI**
  (`mobile/CLAUDE.md`). Değişecekse bu adımdan ÖNCE.

**0.A5 NEDEN 0.B'DEN BURAYA TAŞINDI (23 Ağustos 2026, ölçüldü):** Play'in
kendi dokümanı, **Data safety formunun kapalı/açık test kanallarındaki
uygulamalar için de zorunlu** olduğunu ve **formu tamamlamak için gizlilik
politikası URL'inin gerektiğini** söylüyor. Yani politika sayfası "14 gün
işlerken paralelde" yapılacak bir iş DEĞİL — onsuz ilk kapalı test
yayınlanamaz, dolayısıyla sayaç hiç başlamaz. Bu dosya 22 Ağustos'ta onu
0.B'ye koymuştu; o sıralama YANLIŞTI.

**Çıkış kriteri:** imzalı AAB kapalı test kanalına yüklendi, 12 tester
kaydoldu, **sayaç işlemeye başladı.**

**DURUM (25 Ağustos 2026):** Console'daki her form dolduruldu, kapalı test
sürümü incelemeye gönderildi ve **YAYINLANDI** — Submission 1 durumu
`Published`. Adım adım ne girildiği ve neden:
`marketing/play-store/console-formlari.md` § 6.5.
26 Ağustos'ta uygulama içi hesap silmeyi içeren **372** yüklendi.

**Kriter HENÜZ karşılanmadı:** Dashboard **`0 testers currently opted-in`**
diyor — listede olmak opt-in sayılmıyor, kişinin linke tıklayıp testi kabul
etmesi gerekiyor ve bugüne kadar kimseye link gönderilmemişti.

**26 Ağustos 09:03'te opt-in linkleri Console'da BELİRDİ** (Join on Android
+ Join on the web), liste 11 kişiyken. Bir gün önce yoklardı; kapısının ne
olduğu ölçülmedi (bkz. `console-formlari.md` §6.5 — o tabloda yalnızca
GÖRÜLEN kaydedildi, sebep uydurulmadı).

**26 Ağustos (öğleden sonra) — liste 11 → 54 KİŞİ.** Kullanıcı bildirdi;
Console'dan okunan sayı. §7'nin "15-20 kişi topla, biri çıkarsa sayaç
kırılır" tavsiyesinin çok üstünde, yani yedek payı bol.

⚠ **Listede olmak ≠ opt-in — ve aradaki fark ÖLÇÜLDÜ (26 Ağustos 2026):**
liste **54 kişi**, gerçekten opt-in olan **10 kişi**. Yani davetlilerin
%80'i linke tıklamamış. Sayaç için kişilerin linke tıklayıp testi KABUL
etmesi gerekiyor; `testers currently opted-in` bunu sayıyor.

**Eşik 12 ise 2 kişi eksik.** Buradan çıkan iki pratik sonuç:
- Yapılacak iş yeni adres toplamak DEĞİL (54 zaten fazlasıyla yeter),
  mevcut davetlilere *"linke tıklayıp 'Testçi ol' demen gerekiyor"* diye
  hatırlatmak.
- **Geliştiricinin kendi cihazından uygulamayı kaldırması artık RİSKLİ:**
  10 sayısı eşiğin altındayken tek bir düşüş oransal olarak büyük. Native
  `.apk` ile performans testi yapılacaksa opt-in OLMAYAN bir cihaz
  kullanılmalı. (Kaldırmanın opt-in'i gerçekten düşürüp düşürmediği
  ÖLÇÜLMEDİ — Play davranışı çıkarımla yazılmıyor.)

⚠ **Ve bugün ölçülen asıl darboğaz opt-in değil:** davetliler uygulamayı
kurup açsalar bile **tanıtım ekranında takılıyorlardı** (kaydırmayı
anlamıyorlar, atlama da yok → çıkmaz). 3 günde yalnızca 2 kayıt olmasının
sebebi buydu. Düzeltildi (Parça 143, "DEVAM ›" düğmesi) ama **uygulamaya
ancak yeni bir paket yüklenince ulaşır** — 54 kişi bekliyorsa bu yükleme
sıradaki en öncelikli iş.

### 0.B — 14 gün işlerken paralelde

Sırası önemli olan tek bağ: **#4, #2'den SONRA** (hesap silme kaskadı
çıkmadan test hesaplarını silmek aynı analizi iki kez yaptırır).

1. ✅ **BİTTİ (25 Ağustos 2026) — Madde 2, uygulama içinden hesap silme.**
   Play'in hesap açtıran uygulamalardan istediği İKİ şeyin ikisi de yerinde:
   web silme talep URL'i (`/hesap-silme/`, 0.A5) **ve** uygulama içi yol
   (Hesap Ayarları › Hesabımı Sil, web + port). Kaskad service-role bir Edge
   Function'da (`delete-my-account`) + `delete_account_cascade` RPC'sinde;
   `dryRun` bayrağıyla hiçbir şey silmeden sayan bir kuru çalıştırma modu
   var ve onay penceresi bunu gösteriyor. Karar/ölçüm/tuzaklar:
   `docs/decisions/account-deletion.md`.
   ✅ **Console'da yapılacak iş de YOK** (2 Eylül 2026'da düzeltildi).
   Burada *"App content › Data deletion formunda artık 'uygulama içi silme
   yolu VAR' seçilmeli"* yazıyordu; **böyle bir form alanı YOK.** Silme
   sorusunun cevabı `Evet → kelimeki.com/hesap-silme/` ve öyle kalıyor —
   Play'in uygulama içi şartı bir form alanı değil, **uygulamanın
   kendisinde** aranan bir politika şartı ve 372'de karşılandı.
   `console-formlari.md` §3.8 bunu 26 Ağustos'ta *"ENGEL KALKTI, beyanda
   değişen bir şey YOK"* diye kapatmıştı; bu satır o güne kadar geriye
   dönük olarak bayat kaldı.
3. ✅ **Madde 1 — deep link: KAPANDI** (30 Ağustos 2026, Faz 3'te ölçüldü;
   SAHADA 1.0.3 ile). Madde arşivde: `docs/decisions/roadmap-arsiv-cilt-1.md` →
   *"1. `kelimeki://` deep link kanalı"*. **Numara bilerek duruyor** —
   arşivdeki madde buraya (`0.B/3`) atıf yapıyor.
   ⚠ Bu satır 2 Eylül 2026'ya kadar bayat kaldı: hâlâ *"kayıt onayı maili
   uygulamayı değil web'i açıyor"* ve *"intent filter, Supabase redirect
   allow-list, e-posta şablonları, Flutter yönlendirme duruyor"* diyordu.
   Dördü de bitmişti — kayıt onayı 28 Ağustos'ta https'e geçti, intent
   filtreleri Parça 87/158'de zaten yazılmıştı, yönlendirmeyi Faz 3 ekledi.
   Açık kalan TEK parça **iOS Associated Domains**, o da bu maddenin değil
   **#24 FAZ C**'in (24.4). 8 Eylül 2026'da bloke kalktı; dosyanın içeriği
   Apple **Team ID**'sine bağlı, o gelmeden yazılamaz.
4. **0.C — App content formları** (aşağı).
5. ~~Test hesaplarının silinmesi~~ — **madde KALDIRILDI** (26 Ağustos 2026,
   kullanıcı kararı: *"gerekirse daha sonra hesabımı silden ben yaparım,
   önemli bir konu değil"*). Kalan test hesapları duruyor; büyüme
   metriklerini bir miktar kirletmeleri kabul edildi. ⚠ **`T2` ve
   `Ironman` hiçbir koşulda silinmez** — gerekçeleri
   `docs/decisions/account-deletion.md` → "ASLA SİLİNMEYECEK İKİ HESAP".

### 0.C — Play Console'da doldurulacak formlar (kod işi değil, zorunlu)

**Cevapların TAMAMI `marketing/play-store/console-formlari.md`'de** (24
Ağustos 2026). Aşağısı yalnızca hangi formun neden riskli olduğunun özeti.

- **Data safety — en dikkatli iş.** Beyan ile gerçek ayrışırsa askıya alma
  sebebi. Toplananlar: e-posta, ad/soyad, takma isim, cinsiyet, doğum
  tarihi, profil fotoğrafı, **oyun içi mesajlar**, anonim cihaz kodu
  (`anon_id`), hata telemetrisi (`client_errors`), ziyaret/oyun başlangıç
  olayları. **Kaynak metin hazır:** `PrivacyModal`'ın "Toplanan Veriler"
  bölümü satır satır forma eşlenmeli. Üçüncü taraflar: Supabase, Brevo,
  Vercel (19 Ağustos'ta politikaya eklendi). **"Paylaşılıyor" her satırda
  HAYIR** — hizmet sağlayıcı ve kullanıcının başlattığı görünürlük
  istisnalarıyla; 24 Ağustos 2026'da kullanıcı onayladı, gerekçe
  `console-formlari.md` §3.8'de.
- **Content rating (IARC):** ✅ **BİTTİ (25 Ağustos 2026).** Sohbet beyan
  edildi. Bu satır "yaş derecesini yükseltir" diyordu — **ölçüm bunu
  doğrulamadı:** sonuç en düşük bant (PEGI 3, USK 0, ESRB Everyone,
  IARC 3+). Sebebi, sohbete yalnızca kabul edilen arkadaşın girebilmesi ve
  sessize alma/şikayetin var olması.
- **UGC / moderasyon:** sohbet olduğu için gerekiyor. Karşılayacak
  mekanizma ZATEN var — sessize alma, şikayet, hesap dondurma, admin
  paneli; yalnızca beyan edilecek.
- **App access:** Canlı oyun/arkadaş özellikleri giriş istiyor →
  incelemeciye **çalışan bir test hesabı** verilmeli (bkz. 0.B/5).
  **Hesap seçildi: `T2` (`kelimekitest2`), 24 Ağustos 2026.** `T1`
  kullanılmıyor — e-postası geliştiricinin kişisel adresi. T2'nin durumu
  üretim veritabanından ölçüldü: doğrulanmış, dondurulmamış, 3 arkadaş,
  1 aktif Canlı oyun, 11 bitmiş oyun — yani incelemecinin göreceği dört
  ekran da boş değil.
- **Ads:** yok · **Advertising ID:** kullanılmıyor · **Government /
  Financial / Health:** hayır.
- **Target audience:** **13+ öner** — 13 yaş altı hedeflenirse "Families"
  politikası devreye girer, çok daha ağır bir rejim.

### 0.D — Vitrin varlıkları

**23 Ağustos 2026'da üretildi** (`npm run generate-play-assets`,
`marketing/play-store/`) — bu bölüm artık yalnızca kalanı listeliyor:

- İkon **512×512** ✓ — cihazdaki başlatıcı ikonun KAYNAĞINDAN küçültüldü
- **Feature graphic 1024×500** ✓ — üretim bileşenlerinden render edildi
- Başlık (29/30) · kısa açıklama (79/80) · tam açıklama (1906/4000) ✓ —
  `marketing/play-store/metin.md`
- ✅ **Telefon ekran görüntüleri** — 7 kare, gerçek cihazdan, 1080×2072'ye
  kırpıldı (23 Ağu 2026, dosyalar kullanıcıda). Çekim listesi + gizlilik
  uyarıları + oran kuralı `metin.md`'de. Tablet desteği iddia edilecekse
  tablet görselleri ayrıca gerekir.
- ✅ Kategori **Games → Word** (25 Ağustos), iletişim e-postası
  `destek@kelimeki.com`, web sitesi `https://kelimeki.com` — üçü de
  Console'a girildi.
  ⚠ Bu satır 2 Eylül'e kadar ⬜ duruyordu ve BAYATTI; aynı üç madde
  yukarıdaki "Console (elle)" düzeltme tablosunda 31 Ağustos'ta zaten
  kapatılmıştı. Kaydın iki yerde durmasının bu dosyadaki dördüncü örneği.

**Görseller elle çizilmez:** reklam kareleri (`scripts/sponsored-post/`) ve
reel (`scripts/reel/`) zaten ÜRETİM bileşenlerini sunucuda render eden bir
desen kurdu — mağaza görselleri de aynı yoldan üretilmeli, yoksa vitrin ile
ürün sessizce ayrışır. **Tuzak:** o betiklerde Tailwind sınıfı çalışmaz
(`content` yalnızca `index.html` + `src/**` tarar), yalnızca inline `style`.

## 31. Davet linki `use_count`'u gerçeğin ~12 katı — ✅ **YAPILDI** (sunucu 18 Eylül · istemci 19 Eylül 2026)

Kullanıcı yeni bir üyenin (Serbay → nadidesultan) linkten gelip gelmediğini
sordu. Arkadaşlık doğruydu (`friend_requests` = `accepted`, `invited_by`
dolu), ama satırın iki zaman damgası uyuşmuyordu: `created_at` 15:17:51,
`responded_at` 15:17:56. `accept_friend_invite` tek çağrıda ikisini de
`now()` yazar — beş saniyelik fark, fonksiyonun **iki kez** çağrıldığını
söylüyor (ilki `insert`, ikincisi `exists` dalına düşüp `responded_at`'i
tazeledi). Her çağrı `use_count`'u bir artırdığı için sayaç tek davetliye
**2** yazdı.

**Canlıdan ölçüldü — sapma tek vakaya özgü DEĞİL, beş linkin beşinde de var:**

| Link sahibi | `use_count` | `invited_by` ile atfedilen kişi | Link tarihi |
|---|---|---|---|
| Asnmzr | **84** | 2 | 3 Eyl 2026 |
| Zesiner | **32** | 4 | 27 Tem 2026 |
| Ironman | 9 | 4 | 26 Tem 2026 |
| Serbay | 2 | 1 | 18 Eyl 2026 |
| Minka | 1 | 0 | 28 Tem 2026 |
| **Toplam** | **128** | **11** | — |

Yani sayaç bugünkü hâliyle "bu linkle kaç kişi geldi" DEĞİL, **"oturumu açık
biri bu linke kaç kez tıkladı"** ölçüyor: zaten arkadaş olmuş biri linki her
açtığında `exists` dalı çalışıyor ve sayaç bir daha artıyor. 84/2 oranı bunu
tek başına gösteriyor.

⚠ **Bugün hiçbir şeyi bozmuyor** — `use_count` repoda hiçbir yerde OKUNMUYOR
(`grep use_count` → yalnızca migration'daki yazma + iki yorum satırı).
Arkadaşlığın kendisi doğru kuruluyor, fonksiyon idempotent. Bu madde bir
hata raporu değil, **metrik kurulmadan önce ödenecek bir borç**: admin
Büyüme panelinde "arkadaş daveti ile gelen kayıt" kartı `use_count`'a
bakarak yazılırsa rakam ilk günden ~12 kat şişik doğar.

✅ **SUNUCU YARISI AYNI GÜN KAPANDI — migration `20260918154109` + `20260918155030`, ikisi de canlıda.**
`accept_friend_invite` idempotent: taraflar zaten `accepted` ise çağrı **tam
no-op** (sayaç artmaz, `responded_at` tazelenmez, `invited_by`'a dokunulmaz).
Ayrıca yarış sertleştirmesi var (var olan satır `for update` ile kilitleniyor,
ekleme `on conflict do nothing` + `found` kontrolüyle yapılıyor), yani iki
EŞZAMANLI çağrıdan da yalnızca biri sayar. Dönen `inviter_name` ve üç `P0001`
reddi AYNEN korundu — iki istemci de yalnızca bu ikisine baktığından davranış
değişmedi.

⚠ **İKİNCİ TUR GEREKTİ — ilk migration bir BELİRSİZLİK soktu.** İlk sürüm
tek satır okuyordu (`select fr.status into v_status`), oysa `friend_requests`'te
aynı ikili için İKİ YÖNLÜ satır olabiliyor (`sendFriendRequest` düz `insert`,
PK `(user_id, friend_id)` ters yönü engellemez) ve canlıda bir örneği var.
Karışık durumda (biri `accepted`, biri `pending`) hangi satırın okunacağı
belirsizdi; eski kod bu yönden deterministikti. `20260918155030` kararı
`bool_or(status = 'accepted')`e bağladı — satırların tamamı kilitlenir, soru
tek ve kesin cevaplanır; kalıntı `pending` satırı da eski davranıştaki gibi
normalize edilir (sayaç yine artmadan). **Canlıdaki tek çift yönlü ikili
`accepted`/`accepted` olduğu için hiçbir kullanıcı etkilenmedi.**

**Canlıda ölçülen YEDİ yol** (hepsi ikinci migration'dan SONRA, gerçek veriyle;
yazanlar geri sarılan alt-işlemlerde):

| Yol | Sonuç |
|---|---|
| A) `pending` ileri yön (davet eden → çağıran) | kabul + sayaç **+1** |
| B) `pending` ters yön (çağıran → davet eden) | kabul + sayaç **+1** |
| C) karışık çift yön (`accepted` + `pending`) | sayaç **SABİT**, kalıntı normalize, `accepted` satırın damgası korundu |
| D) zaten arkadaş — **gerçek çağrı, geri sarmasız** | `use_count` **2 → 2**, damga sabit, dönen ad `Serbay` (öncesinde 3 olurdu) |
| E) mutlu yol (hiç satır yok) | sayaç **+1**, satır `accepted` |
| F) üst üste **İKİ** çağrı (asıl vaka) | ikisi de no-op, sayaç sabit |
| G) üç ret (oturum yok · kendi linki · geçersiz token) | üçü de `P0001`, **metinler birebir** |

Ayrıca `insert … on conflict do nothing` sonrası `found` semantiği geçici
tabloyla ölçüldü (ekleme `true`, çakışma `false`) — yanlış olsaydı gerçek
kabuller SESSİZCE sayılmaz olurdu.

Test sonrası çevre sağlaması: 49 ilişki · `use_count` toplam 128 · atfedilen 11
· çift yönlü ikili 1 (dokunulmadı) · yetkiler değişmedi (`anon` yok) · kaçak
JWT ayarı yok.

⚠ **Geçmiş değerler DÜZELTİLMEDİ** ve düzeltilemez (tıklama başına iz yok):
canlıdaki 128 olduğu gibi duruyor, kolon yorumu kesim tarihini yazıyor.
Büyüme kartı yazılırsa sayı `profiles.invited_by`'dan okunmalı.

✅ **İSTEMCİ YARISI DA KAPANDI (19 Eylül 2026).** Çift çağrının penceresi
SIRA hatasıydı: `/davet/:token` sayfası kuyruğu `.then()` içinde
temizliyordu, yani token RPC uçarken kuyrukta DURUYORDU. O pencerede
uygulamanın köküne düşen biri (doğrulama linki, yeni sekme, sayfayı kapatıp
dönme) `App.tsx`'in fallback'ini tetikliyor ve aynı token ikinci kez
gidiyordu. Temizlik çağrının ÖNÜNE alındı.

⚠ **Çift yol KALDIRILMADI** (ROADMAP'in kendi uyarısı) — varlık sebebi
gerçek. Ve erken temizlik kurtarma yolunu kesmesin diye: **geçici** arızada
token kuyruğa GERİ konuyor (`storePendingInviteToken` catch içinde), kalıcı
rette (P0001) konmuyor — ikinci deneme aynı reddi alır ve kuyruk sonsuza dek
dolu kalırdı. Sayfadaki "Tekrar Dene" zaten bellekteki `token` ile çalışıyor,
ondan etkilenmiyor.

**Kapı: `npm run verify-invite-queue`** (CI'da) — sıra kuralını, kurtarma
yolunu ve çift yolun DURDUĞUNU kaynaktan sınar. Duyarlılığı düzeltme geri
alınarak kanıtlandı (düzeltmesiz DÜŞÜYOR).

⚠ Port ETKİLENMEDİ: portta `/davet` sayfası yok, token `friend_invite_inbox.dart`
üzerinden tek yoldan giriyor.

**İki ayrı iş, karıştırma:**

1. ~~**Sayacın anlamı**~~ → ✅ **YAPILDI** (yukarı). Seçilen yol: sayaç
   "bu linkle KURULAN arkadaşlık" anlamına sabitlendi; ikinci ve sonraki
   çağrılar sayılmıyor. Eski metin referans için bırakıldı:
   **Sayacın anlamı** (asıl iş). Ya `use_count` artışı yalnızca `invited_by`
   o çağrıda İLK KEZ dolduğunda yapılsın (sayaç "benzersiz davetli"ye
   dönüşür — metriğin istediği sayı budur), ya da sayaç olduğu gibi bırakılıp
   metrik doğrudan `profiles.invited_by`'dan okunsun ve `use_count` "tıklama"
   olarak yeniden adlandırılsın. ⚠ Geriye dönük düzeltme: mevcut 128 sayısı
   kurtarılamaz, çünkü tıklama başına iz tutulmuyor — `invited_by` sayımı (11)
   tek güvenilir taban.
2. **Çift çağrının kendisi.** `/davet/:token` sayfasının kendi otomatik kabulü
   ile `App.tsx`'teki `localStorage` kuyruğu fallback'i (ikisi de
   `docs/decisions/friends.md`'de tarifli, e-posta doğrulaması yüzünden
   oturumun geç açılma riskine karşı BİLEREK çift yol) aynı token'ı arka
   arkaya işliyor olabilir. Kuyruk `read-then-clear` desenli, yani çağrı ile
   temizleme arasındaki pencere dar ama sıfır değil. ⚠ Çift yolu KALDIRMA —
   varlık sebebi gerçek; yapılacaksa token çağrıdan ÖNCE temizlenmeli.

⚠ **Yan etki, atlanmasın:** ikinci çağrı `responded_at`'i de tazeliyor ve
`fetchFriends` (`list_friends`) listeyi `responded_at desc` ile döndürüyor —
yani linke tekrar tıklayan eski bir arkadaş, listede yeniden "en yeni"ye
çıkıyor. İstemci zaten `trCompare` ile yeniden sıralıyor (bkz. kök
`CLAUDE.md`, "Türkçe Dil Notu"), o yüzden kullanıcıya YANSIMIYOR — ama
sunucunun sırasına güvenen yeni bir yüzey yazılırsa yansır.

⚠ **Kapsam: yalnızca SUNUCU** (`accept_friend_invite`). Düzeltme bir
migration ise `mobile/` DEĞİŞMEZ, yani mobil derleme tetiklenmez ve sürüm
dondurmasını beklemek gerekmez. İkinci iş (çift çağrı) web istemcisinde;
portta `/davet` sayfası yok, token `friend_invite_inbox.dart` üzerinden tek
yoldan giriyor — port ETKİLENMİYOR, ama düzeltilirse orada da ölçülmeli.

---

## 24. FAZ C — App Store yayını — ✅ **KAPANDI: UYGULAMA YAYINDA** (15 Eylül 2026)

✅ **Altı fazın altısı da kapandı ve `1.1.0 (665)` 15 Eylül 2026 06:02'de App
Store'da yayına alındı** (vitrin ~06:39'da kullanıcı tarafından görüldü ve
indirildi). Başlık AYNEN korundu, yani koddaki ve dokümanlardaki
`ROADMAP.md → #24 FAZ C` atıfları (ör. `mobile/app/lib/src/data/push_init.dart`,
`mobile/docs/test-ortamlari.md`) karşılığını BURADA bulur; `ROADMAP.md`'de
yalnızca "tek bakışta" tablosunun indeks satırı kaldı.

**Cevap kâğıdı taşınmadı, yerinde:** `marketing/app-store/console-formlari.md`
(§ durum tablosu) — Console'da neyin yapıldığını yazan tek kaynak orası.

⚠ **Kapanan şey FAZ C, App Store işi DEĞİL.** Yayındaki sürümün bakımı,
sonraki gönderimler ve inceleme yazışmaları `console-formlari.md`'den
yürür; §26'nın Apple yarısı da bu yayınla açıldı ve YAPILDI (§26 ROADMAP'te
AÇIK kaldı: Android yarısı bekliyor).

**Bu bölüm bir İNDEKS. Kaynak: `marketing/app-store/console-formlari.md`** —
Console cevapları, kararlar, ölçümler ve tuzaklar orada; burada yalnızca
hangi fazın nerede olduğu duruyor. (Play tarafında bunun tersi bir kez
yaşandı ve özet tablo altı gün bayat kaldı.)

| Faz | Durum |
|---|---|
| **24.1** Hesap & kimlik | ✅ üyelik aktif · Team ID `8277D85FY9` · App ID + capability'ler · APNs anahtarı `RL4JLXL389` · uygulama kaydı · Free Apps Agreement · **DSA trader: beyan ✅, doğrulama `In Review`** (9 Eyl) · ✅ **API anahtarı `.p8` ALINDI** (9 Eyl akşamı, bir Mac'ten — §3) |
| **24.2** Mac'siz imzalama + TestFlight | ✅ **UÇTAN UCA DOĞRULANDI** (9 Eyl, koşu #614): zincir baştan sona koştu ve paket App Store Connect → TestFlight'ta **"Ready to Submit"** olarak GÖRÜLDÜ. Altı koşu, sekiz ayrı arıza; teşhis zinciri `console-formlari.md` §3'te. ⚠ Dokuzuncu arıza yeşil koşudan SONRA bulundu: paket **1.0.9 (1)** olarak yüklendi, 614 olarak değil — araya giren bayraksız `flutter build ios` `Generated.xcconfig`i eziyordu. Düzeltildi (bayrak + fastlane öncesi doğrulama) ve **koşu #616 ile kanıtlandı: TestFlight'ta `1.0.9 (616)` · Complete**; post-mortem `console-formlari.md` §3 |
| **24.3** APNs / push | ✅ **UÇTAN UCA ÇALIŞIYOR** (15 Eyl 2026): `GoogleService-Info.plist` · `Runner.entitlements` · `AppDelegate` kanalı · `push_tokens`te iOS satırları · **bildirim cihaza düştü**. ⚠ Aynı gün bir arıza bulunup kapatıldı: ilk APNs anahtarı (`RL4JLXL389`) **Sandbox-only**du, her gönderim `403 BadEnvironmentKeyInToken` ile reddediliyordu; ortam kısıtı düzenlenemediğinden yeni anahtar (`V85TL79C5R`, Sandbox & Production) üretilip Firebase'in iki satırına da yüklendi. Kanıt: yüklemeden sonra push log'unda **sıfır hata** + kullanıcı cihazda gördü. İstemcide tek satır değişmedi |
| **24.4** Universal Links | ✅ web yarısı **CANLIDA ölçüldü** (`200` + `application/json`) · ✅ iOS yarısı yazıldı · ⚠ doğrulama TestFlight ister — **kapı: iç test grubu** (aşağı, madde 0) |
| **24.5** Mağaza vitrini | ✅ cevap kâğıdı · metinler (ölçülü) · App Privacy eşlemesi · yaş derecesi · demo hesap `T2` · ✅ **ekran görüntüsü boru hattı ÇALIŞIYOR** — 9 Eyl, run #1 ile CI'da DOĞRULANDI: iPhone 6.9" karesi **tam 1320×2868**, artefakt 1,6 MB. iPad yarısı da run #2'de DOĞRULANDI (`2064×2752`) · ✅ **6/6 kare, iki cihazda da CI'da DOĞRULANDI** (9 Eyl, run #4: on iki PNG'nin on ikisi tam ölçüde) · ✅ **KOMPOZİSYON KARARI VERİLDİ** (11 Eyl, kullanıcı): kareler **başlıklı** + **7. kare** (k-lig) eklendi — şerit `MaterialApp.builder` ile Flutter ağacının içinde, son işlem YOK, piksel ölçüsü değişmiyor; eksik kare artık koşuyu düşürüyor (`KARE_SAYISI`). ⚠ **Aynı turda bir yükleme blokeri bulundu ve kapatıldı:** kareler ALFA kanalı taşıyordu (ölçüldü: 7/7 `hasAlpha: yes`) ve ASC saydamlık kabul etmiyor — arıza ancak Console'da görünecekti; düzeltme `test_driver/png_flatten.dart`, kapı hem Linux birim testi hem iş akışı. ⚠ **İKİNCİ yükleme blokeri, kullanıcı yakaladı (11 Eyl):** karelerin sağ üst köşesinde Flutter'ın kırmızı **DEBUG bandı** vardı — `flutter drive` debug modda derliyor ve bayrak hiç kapatılmamıştı; bugüne kadarki BÜTÜN setler bu yüzden çöp. Düzeltildi (`debugShowCheckedModeBanner: false` × 6) ve kapı kondu (`_kareCek` her karede bandın yokluğunu iddia ediyor, duyarlılığı ölçüldü). ⚠ **Ders:** sayım/piksel/alfa kapılarının üçü de dosyanın ŞEKLİNE bakıyor, İÇERİĞİNE değil — ajan artefaktı indiremediğinden **kareye bakan bir insan olmadan set onaylanamaz.** ⚠ Kalan: yeni koşunun artefaktını indirip **bir kareyi GÖZLE kontrol etmek**, sonra Console'a yüklemek |
| **24.6** Gönderim | ⬜ DSA doğrulaması ✅ (10 Eyl) · paket ✅ (24.2) · kareler ✅ (24.5, 11 Eyl) · **sürüm kaydı `1.1.0` + derleme iliştirme ✅** (11 Eyl, kullanıcı — teşhis ve ders `console-formlari.md` §15: belirti "ikon çıkmıyor"du, sebep sürüm dizesi uyuşmazlığıydı). ⚠ **Kalan TEK adım:** koşu `7d6361e`nin artefaktlarını indirip kareleri 6.9" + iPad 13" slotlarına yüklemek — sonra gönderimin önünde kapı yok |

⏳ **TRADER: beyan ✅, doğrulama SÜRÜYOR (9 Eylül 2026).** Console'un
Compliance tablosu `Digital Services Act · 27 ülke · In Review` diyor —
yani gönderim kapısı HÂLÂ AÇIK. ⚠ Bu satır bir kez *"kapandı"* diye
yazıldı ve aynı gün düzeltildi: sözlü bildirim değil, **Console'un kendi
STATUS alanı** kanıttır (gerekçe `console-formlari.md` §2).

**Sırayı tıkayan şeyler (10 Eylül 2026 GECE tazelendi — ÜÇ maddenin ÜÇÜ de
düştü; bu listede artık tıkayan bir şey YOK):**
0. ✅ **TestFlight iç test grubu KURULDU ve uygulama iPad'de ÇALIŞTI**
   (10 Eylül 2026 akşamı). `İç Test` grubu · 2 testçi · dağıtılan derleme
   **`1.0.9 (620)`**; cihazda Setup teşhis satırı `Derleme 46664f6`
   gösterdi. Cihaz turu koşuldu ve **temiz geçti** (manzara/düzen/taşma
   yok); tek bulgu hiç oynanmamış YZ oyununun bulut kaydıydı → düzeltildi
   (aşağıdaki sürüm tablosuna bak). Böylece 24.3 (`aps-environment`), 24.4
   (Universal Links iOS yarısı) ve `mobile/TESTING.md` §26 artık
   koşulabilir durumda. ⚠ *"Ready to Submit"* bir engel DEĞİLDİ: o durum
   DIŞ dağıtımı anlatır, iç testçi için Beta App Review yok — ölçüldü.
   Kurulumun tuzakları (ekip daveti ≠ testçi daveti, "Redeem" ekranı bir
   kod istemiyor, tester statüsü teşhis aracı değil):
   `console-formlari.md` §14.
1. ✅ **API anahtarı ALINDI (9 Eylül 2026 akşamı)** — bir **Mac'ten**, ilk
   denemede. iPadOS'ta (özel sekme dahil) defalarca başarısız olmuştu;
   ölçüm arızanın istemci/platform tarafında olduğunu gösteriyor, Apple'ın
   sunucusunda değil. Support hiç yanıt vermeden çözüldü. ✅ **Ardından
   secret'lar girildi ve 24.2 uçtan uca doğrulandı** (#614 zinciri
   bitirdi, #616 doğru build numarasını kanıtladı) — yani bu madde artık
   hiçbir şeyi tıkamıyor. ⚠ Ama anahtar **imzalama için zorunlu değil, OTOMASYON için
   zorunlu** — `openssl` CSR + elle sertifika/profil + uygulamaya özel şifre
   ile anahtarsız bir zincir kurulabilir (kayıt `console-formlari.md` §3).
   Arıza uzarsa gönderim buna çevrilir.
2. ✅ **DSA doğrulaması BİTTİ (10 Eylül 2026, 22:21).** Apple'ın
   e-postası: *"We successfully verified your trader contact information…
   Your information is now live on the App Store in the European Union."*
   Beyan 9 Eylül → doğrulama 10 Eylül, yani **~1 gün** (ölçüldü, tek
   ölçüm). Gönderim kapısı DÜŞTÜ — kayıt `console-formlari.md` §2.

✅ **Bizde kod işi KALMADI** (11 Eylül 2026): 24.5'in kompozisyon kararı
verildi ve uygulandı (başlıklı set + 7. kare). Sıradaki adım **sende ve
Console'da**: (1) sürüm numarasını `1.1.0` yapıp derlemeyi iliştir,
(2) `ios-screenshots.yml`in bir sonraki koşusunun artefaktını indirip
kareleri 6.9" ve iPad 13" slotlarına yükle.

**Durum:** kullanıcı Apple Developer hesabını açtı. Bu, bugüne kadar altı
ayrı yerde *"🔒 Apple Developer üyeliğine bloke"* diye kayıtlı olan işleri
birden açıyor. Bu bölüm onların **hangi sırayla** yapılacağını söyler —
`0. FAZ B`nin (Google Play) App Store ikizi.

⚠ **Play'in sayacının burada karşılığı YOK.** Faz B'nin takvimini "12
tester × 14 gün" belirliyordu; Apple'da böyle bir bekleme yok. Buradaki
takvimi belirleyen tek şey **App Review** (reddedilirse tur başa döner).
TestFlight'ın *iç* test kanalı incelemesiz; *dış* kanal ayrı bir Beta App
Review istiyor. *(Apple dokümanından; bu depoda ÖLÇÜLMEDİ.)*

**Hesap kimliği (8 Eylül 2026, kullanıcı bildirdi + ekran görüntüsü):**
**Bireysel** (Individual), ad **Alp Reşat Çapa**, Apple ID
**`destek@kelimeki.com`**. Play tarafının karşılığı da kişiseldi
(*Personal account*, Account ID `5939732949280610022`), yani iki mağazada
tutarlı.

✅ **ÜYELİK AKTİF** — aynı gün 14:48'de `(Pending)` düştü (ekran
görüntüsüyle doğrulandı: *Program resources* açıldı, yani **App Store
Connect · Certificates, IDs & Profiles · Membership details** erişilebilir).
Ödeme→aktivasyon **~12 dakika** sürdü; Apple'ın vaat ettiği 48 saatlik
tavan bu turda hiç kullanılmadı. Kimlik taraması İSTENMEDİ.
**24.1 artık koşulabilir.**

⚠ **Bireysel hesabın geri alınamaz sonucu:** App Store'da satıcı olarak
**kişinin yasal adı** görünür ve sonradan değiştirilemez. 24.5'in cevap
kâğıdı bunu veri olarak alır, yeniden sormaz.

⚠ **`destek@kelimeki.com` artık kritik bir kutu:** üyelik yenileme,
sözleşme değişikliği ve App Review yazışmaları oraya düşüyor. Adres Zoho'da
(bkz. `docs/decisions/support-email.md`) ve o kutuya erişimi kaybetmek
geliştirici hesabına erişimi kaybetmek demek. Aynı sebeple Apple ID'nin
2FA'sındaki güvenilir numara/cihaz kalıcı olmalı.

⚠ **`(Pending)` iken hiçbir 24.1 adımı yapılamaz** (bu tur ~12 dakika
sürdü, ama kayda geçsin): Team ID, Identifiers ve Keys ekranları üyelik
aktifleşmeden açılmıyor. Pending sayfasındaki *"complete your purchase
now"* banner'ı hem "ödeme yapılmadı" hem "işleniyor" durumunda göründüğü
için **tek başına kanıt değil** — ayrım Apple'ın makbuzuyla yapılır
(`destek@` kutusu ya da `reportaproblem.apple.com`). Apple bireysel
kayıtlarda ayrıca kimlik taraması isteyebiliyor ve bunu web'den değil
iPad/iPhone'daki *Apple Developer* uygulamasından yaptırıyor; **bu turda
istenmedi**, ama uzun süre Pending kalan bir hesapta ilk bakılacak yer
orası. *(Apple'ın süreci; bu depoda ÖLÇÜLMEDİ.)*

### 24.0 — Neyin HAZIR olduğu (8 Eylül 2026'da depodan ölçüldü)

Beklenenden fazlası hazır; özellikle **sunucu tarafı push tamamen
iOS-hazır**, çünkü tasarım baştan FCM üzerinden yazıldı:

| Hazır olan | Kanıt |
|---|---|
| Bundle id `com.kelimeki.kelimeki` (Android'le AYNI), deployment target iOS 13 | `ios/Runner.xcodeproj/project.pbxproj:385,363` |
| CI'da macOS runner'lı `ios` işi — `--no-codesign` cihaz + Appetize simülatör derlemesi | `.github/workflows/mobile-build.yml:369` |
| `push_tokens.platform` **`'ios'` değerini zaten kabul ediyor**, `register_push_token` doğruluyor | `20260828114349_push_tokens_and_preference.sql:39` · `20260831093203_...:60` |
| Çakıştırma etiketinin iOS yarısı **yazılmış**: `apns-collapse-id` | `supabase/functions/_shared/push.ts:310` (`npm run verify-push-payload` kilitliyor) |
| Admin hata panelinde platform filtresi (#11) | ✅ 31 Ağustos 2026 |
| Sürüm kapısı iOS anahtarını okuyor | `config/version_gate.dart:35` → `Platform.isIOS ? 'ios' : 'android'` |
| `Info.plist`'te `kelimeki://` şeması + iPad yönelimleri | `ios/Runner/Info.plist:30,83` |

### 24.1 — SENDE: hesap & kimlik (Console işi, kod yok)

Bunlar bitmeden 24.2 ve 24.3 test EDİLEMEZ.

1. Üyeliğin aktifleştiğini doğrula (satın alma → aktivasyon Apple'da 24-48
   saat sürebiliyor).
2. **Team ID'yi not et.** 24.4'ün `apple-app-site-association` dosyası buna
   bağlı ve **ben üretemem** — Membership sayfasında yazıyor.
3. Identifiers → App ID `com.kelimeki.kelimeki`; capability olarak **Push
   Notifications** ve **Associated Domains** işaretlensin.
   ⚠ Bundle ID tipi **Explicit** olmalı — *Wildcard* App ID push
   DESTEKLEMEZ ve sonradan değiştirilemez.
   ⚠ Bu adım **5'i kilitliyor**: App Store Connect'in "New App" formunda
   bundle ID bir AÇILIR LİSTE, burada kayıtlı olmayan görünmez.
4. Keys → **APNs Authentication Key** (`.p8`) üret.
5. Keys → **App Store Connect API Key** (rol: Admin ya da App Manager) —
   `.p8` + **Key ID** + **Issuer ID**. CI'ın Mac'siz imzalama yolu bu.
6. App Store Connect → yeni uygulama: ad **Kelimeki**, birincil dil
   **Türkçe**, SKU, bundle id yukarıdaki.

⚠ **5 ve 6 burada İLK KEZ yazılmıyor** — `mobile/docs/test-ortamlari.md`
→ *"TestFlight kurulumu"* onları 25 Ağustos 2026'da adım adım yazmıştı.
O dosya kaynak, burası indeks.

⚠ **İki `.p8` KARIŞTIRILMAZ:** biri APNs (→ Firebase Console'a yüklenir),
biri App Store Connect API (→ GitHub secret'ı olur). İkisi de **yalnızca
bir kez indirilebilir**; kaybolursa iptal edip yenisi üretilir.

### 24.2 — BENDE: Mac'siz imzalama + TestFlight (CI)

**Kısıt, `mobile-build.yml`in kendi notundan:** *"geliştirici iPad'den
çalışıyor; elinde ne Mac ne Android cihaz var"* (satır 461). Yani imzalama
ve yükleme **tamamen CI'dan** yürümek zorunda — Xcode'da elle "Archive"
seçeneği YOK. Android'de `.aab` için kurulan desenin aynısı:

**KAYNAK BU BÖLÜM DEĞİL:** işletim adımları `mobile/docs/test-ortamlari.md`
→ *"TestFlight kurulumu"*'nda zaten yazılı (25 Ağustos 2026) ve orası daha
ayrıntılı. Burada yalnızca indeks duruyor — karar oradan okunur.

- `mobile-build.yml`'e `ios` işinin yanına imzalı `.ipa` adımı: App Store
  Connect API anahtarıyla headless sertifika + App Store profili, sonra
  `upload_to_testflight`.
- Secret'lar: `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`,
  `APP_STORE_CONNECT_KEY_P8`, `MATCH_PASSWORD`.
- ⚠ **`fastlane match` + AYRI BİR ÖZEL DEPO zorunlu, tercih değil:** Apple
  hesap başına dağıtım sertifikası sayısını sınırlıyor, yani her koşuda
  yenisini üretmek ÇALIŞMAZ — sertifika/profil şifreli olarak kalıcı bir
  depoda saklanmalı (gerekçenin tamamı `test-ortamlari.md`'de).
- **Secret yoksa adım sessizce atlanır** — `ANDROID_KEYSTORE_BASE64`'ün
  kuralı; mevcut Appetize/imzasız akışlar bozulmaz.
- ⚠ **Bu iş ancak gerçek anahtarla doğrulanabilir.** Yazıldığı an "çalışıyor"
  denemez; kanıt, TestFlight'ta beliren derlemedir (Faz B'de `.aab`'nin
  parmak izini CI log'undan geri okumakla aynı refleks).
- ⚠ **`mobile-build.yml`in başlığındaki iki yorum BAYAT ve bilerek
  düzeltilmedi** (satır 42-48 *"TestFlight… o iş üyelik geldiğinde
  eklenecek"*, satır 462 *"Apple Developer üyeliği (TestFlight) askıda"*).
  Sebep: o dosyaya dokunmak `paths` listesi gereği **tam bir macOS+Android
  derlemesi tetikliyor** ve deponun *"yalnızca doküman değişikliği
  ücretsizdir"* ilkesini bir yorum için bozmak anlamsız. **Düzeltme 24.2'nin
  kendi PR'ında yapılır** — imzalama adımı zaten o dosyaya giriyor.

### 24.3 — SENDE + BENDE: APNs / push

ROADMAP bunu bugüne kadar *"APNs anahtarını Firebase'e yükle + Push
capability ekle"* kadar kısa yazıyordu; ölçünce istemci tarafında üç dosya
daha çıktı.

| Kim | İş |
|---|---|
| Sen | Firebase Console → projeye **iOS uygulaması** ekle (`com.kelimeki.kelimeki`) → `GoogleService-Info.plist` indir |
| Sen | ✅ **YAPILDI (8 Eylül 2026)** — `.p8` Firebase'e yüklendi. **İKİ SATIR DA dolu** (*development* + *production*), ikisinde de `RL4JLXL389` / `8277D85FY9`. ⚠ Bu konsol sürümü ortamları AYRI satır olarak listeliyor ve **kritik olan `production`**: TestFlight/App Store derlemeleri production APNs'e bağlanır, yalnız development doluyken bildirim **hatasız** düşmez. *development* pratikte kullanılmıyor (Xcode debug derlemesi Mac ister, yok) — boş bırakılabilirdi, doldurmanın zararı yok |
| — | ⚠ **Yer bulma notu:** APNs yükleme ekranı *Project settings*'in **Cloud Messaging** sekmesinde ve dişli menüsünde GÖRÜNMÜYOR — dişliden **General**'a girip sekme şeridini kullanmak gerekiyor. Firebase bu bölümü birkaç kez taşıdı |
| — | ✅ **ÇÖZÜLDÜ 15 Eylül 2026 — yeni anahtar `V85TL79C5R`** (*Kelimeki APNs Prod*, Team Scoped (All topics) + Sandbox & Production), Firebase'in development+production satırlarının İKİSİNE de yüklendi; bildirim aynı dakika cihaza düştü, log temiz. Aşağısı vakanın kaydı. ⛔ **APNs anahtarı `RL4JLXL389` YANLIŞ ORTAMDAYDI** — bu satır 8 Eylül'de *"Team Scoped (All Topics) + Sandbox & Production"* diyordu; **15 Eylül 2026'da konsoldan okundu: `Sandbox`.** Sonuç: TestFlight/App Store token'ları production APNs'ten geldiği için Apple her gönderimi reddediyor (aşağıdaki teşhis). ⚠ **Ortam düzenlenemiyor — konsolda denendi** (15 Eyl): `Configure Key` sayfası Environment/Key Restriction'ı düz METİN gösteriyor. Çözüm YENİ anahtar: APNs · **Team Scoped (All Topics)** · **Sandbox & Production**, `.p8`yi Firebase'e yükle, çalıştığı doğrulanınca eskisini revoke et (takım başına en fazla 2 APNs anahtarı). ⚠ Ders: konsoldan okunmamış bir ayar "yapıldı" diye YAZILMAZ — bu satır bir haftadır yanlıştı ve kimse göremedi, çünkü kimse iOS'ta bildirim beklemiyordu | ✅ **Eski anahtar aynı gün revoke edildi** (durum: `marketing/app-store/console-formlari.md` § durum tablosu).
| Ben | ✅ **YAPILDI (8 Eylül 2026)** — `ios/Runner/GoogleService-Info.plist`. Aynı Firebase projesi doğrulandı (`kelimeki` / `791040026998`, bundle id eşleşiyor). Android'in `google-services.json`'ı da repoda, aynı karar. ⚠ **Klasöre atmak YETMEZ:** `project.pbxproj`'a dört yerden kaydedildi (PBXFileReference · PBXBuildFile · Runner grubu · **Runner hedefinin Resources fazı**). Sonuncusu olmadan dosya pakete GİRMEZ ve `Firebase.initializeApp()` cihazda sessizce başarısız olur. ⚠ Firebase Console'un **"Flutter"** akışı KULLANILMADI — o akış `firebase_options.dart` üretip Android tarafını da yeniden yazar; bu depo yapılandırmayı iki platformda da NATIVE dosyadan okuyor |
| Ben | `ios/Runner/Runner.entitlements` — dosya bugün **hiç yok**; `aps-environment` + `Info.plist`'e `UIBackgroundModes: remote-notification` |
| Ben | `AppDelegate.swift`'e bildirim paneli kanalı |

⚠ **`.p8` DOSYALARI DEPOYA GİRMEZ — depo PUBLIC** (8 Eylül 2026'da
doğrulandı: `alpcapa/kelimeki`, `visibility: public`). Burada yalnızca
**Key ID** ve **Team ID** kayıtlı; ikisi de gizli değil (Team ID her iOS
uygulamasının AASA'sında zaten yayınlanıyor, APNs Key ID her push JWT'sinin
`kid` başlığında gidiyor) ve özel anahtar olmadan işe yaramıyorlar.
Kaydedilmelerinin sebebi operasyonel: hesapta birkaç anahtar birikince
"Firebase hangisini kullanıyor" sorusunun cevabı olmazsa **yanlış anahtar
iptal edilip canlıda push düşer**.

⚠ **APNs anahtarının iki ayarı sessiz arıza üretir** (bu turda seçildi,
kayda geçsin): *Environment* **Sandbox & Production** olmalı — TestFlight
ve App Store derlemeleri Production'a, Xcode'dan çıkan geliştirme
derlemeleri Sandbox'a bağlanır; tek ortam seçilirse öteki tarafta bildirim
**hata vermeden** gelmez. *Type* **Team Scoped (All Topics)** — kısıtlı bir
anahtar, sonradan eklenen bir bundle ID'de aynı şekilde sessizce çalışmaz.

**Kanal adı ve metot BUGÜNDEN belli, uydurulmayacak** —
`data/notification_shade.dart:52,56` Kotlin tarafıyla birebir aynı olmak
zorunda diyor ve iOS için ne yapılacağını da yazmış: kanal
`kelimeki/bildirimler`, metot `hepsiniTemizle`, iOS karşılığı
`removeAllDeliveredNotifications()`. **Dart tarafı DEĞİŞMEZ.** Parite testi
(`test/notification_shade_parity_test.dart`) bugün Kotlin'i okuyor; iOS
yarısı eklenince Swift'i de okumalı — yoksa uyuşmazlık SESSİZ arıza
(çağrı `MissingPluginException` fırlatır ve yutulur).

⚠ **iOS rozeti bugün hiç ARTMAZ ve bu ayrı bir karar.** Rozet
`aps.badge`den geliyor, sunucu onu **hiç göndermiyor**
(`notification_shade.dart:26`). Yani "paneli temizle" işi iOS'ta rozet
değil yalnızca bildirim satırlarını hedefler. Sunucuya `badge` eklenip
eklenmeyeceği bu fazın parçası DEĞİL — açılırsa `_shared/push.ts` +
`verify-push-payload` birlikte değişir.

### 24.4 — Universal Links (Associated Domains) — **CİHAZDA DOĞRULANDI ✅** (13 Eylül 2026)

✅ **İki yarı da çalışıyor, kanıt cihazdan geldi.** iPad'de Safari'de
`kelimeki.com` açılınca üstte **"Kelimeki: Türkçe Kelime Oyunu — Open in
the Kelimeki app · OPEN"** bandı çıktı (TestFlight 665 kurulu). Bandın
çıkması iki şeyi birden kanıtlıyor: Apple'ın CDN'i AASA'yı **doğrulamış**
ve uygulama `associated-domains` yetkisini **taşıyor**. Aynı anda
depodan/canlıdan ölçüldü: `content-type: application/json` ✅ (aşağıdaki
Vercel tuzağı geçilmiş).

⚠ **Bu bant §26'nın Smart App Banner'ı DEĞİL** — depoda `apple-itunes-app`
meta etiketi yok (13 Eyl 2026'da `index.html`/`src/`/`public/` tarandı,
sıfır eşleşme). İkisi kolay karışıyor ama işleri farklı: Universal Links
bandı yalnızca **uygulamayı ZATEN kurmuş** kişiye çıkar; §26'nın rozetleri
ve Smart App Banner'ı uygulamayı hiç görmemiş ziyaretçi içindir. Biri
ötekinin yerini tutmaz.

**Aşağısı işin nasıl kurulduğunun kaydı.**

**ROADMAP 0.B/3'ün açık kalan TEK parçası buydu** (satır 858).

**Team ID: `8277D85FY9`** (8 Eylül 2026, Membership details'ten okundu —
gizli değil, uygulama kimliğinin parçası).

✅ **Web yarısı YAZILDI** (8 Eylül 2026):
`public/.well-known/apple-app-site-association`, tek `appID`
`8277D85FY9.com.kelimeki.kelimeki`.

**Kapsam Android'le BİLEREK aynı: `/*`, yani tüm `kelimeki.com` yolları.**
`AndroidManifest.xml`'deki `autoVerify` intent-filter'ında da `android:path`
kısıtı yok. İkisi ayrışırsa aynı link iki platformda farklı davranır ve bu
**sessiz** bir arızadır — kapsamı daraltmak isteyen iki tarafı BİRLİKTE
daraltmalı.

⚠ **Vercel'de `Content-Type` ELLE verilmek zorunda ve bu iOS'a özgü.**
Apple dosyayı **uzantısız** istiyor, Vercel ise Content-Type'ı uzantıdan
türetiyor — yani dosya varsayılan olarak `application/json` etiketlenmez ve
Apple'ın CDN'i doğrulamayı reddedebilir. `vercel.json` → `headers`'a açık
bir kural eklendi. `assetlinks.json`'ın böyle bir derdi YOK (`.json`
uzantısı var; canlıda ölçüldü: `content-type: application/json`), o yüzden
bu tuzak Android turunda hiç görülmedi.
⚠ `vercel.json`'a **şema dışı anahtar YAZILMAZ** — gerekçe yorumu olarak
bir `comment` alanı denendi ve geri alındı; Vercel `vercel.json`'ı şemaya
göre doğruluyor, bilinmeyen anahtar deploy'u kırabilir.

**Ölçüldü (derlemeden sonra):** dosya `dist/.well-known/`e kopyalanıyor ve
service worker precache'ine **girmiyor** (`globPatterns` varsayılanı
uzantıya bakıyor, uzantısız dosya eşleşmiyor) — yani SW araya girmiyor.

**KALAN — iOS yarısı, 24.3 ile AYNI PR'da:**
- `ios/Runner/Runner.entitlements` (dosya bugün hiç yok) →
  `com.apple.developer.associated-domains` = `applinks:kelimeki.com`
- `project.pbxproj` → `CODE_SIGN_ENTITLEMENTS` bu dosyayı göstermeli
- ⚠ App Links'in Android'deki dersi burada da geçerli: doğrulama yalnızca
  **TestFlight/mağaza imzalı** derlemede sınanabilir, CI'nın imzasız
  çıktısında değil (`mobile/docs/sonraya-birakilanlar.md`).

⚠ **Yayından sonra `curl` ile OKU** (deploy doğrulamasının aynı kuralı):
```
curl -sI https://kelimeki.com/.well-known/apple-app-site-association | grep -i content-type
```
`application/json` dönmüyorsa Apple doğrulaması yapılmadan iOS yarısına
geçme — entitlements doğru olsa bile link uygulamayı açmaz.

### 24.5 — SENDE + BENDE: mağaza vitrini

- **Ben:** `marketing/app-store/console-formlari.md` — Play'in cevap
  kâğıdının iOS ikizi. **App Privacy**, Play'in Data safety'sinin eşi ve
  büyük ölçüde ondan türer (`marketing/play-store/console-formlari.md` §3).
  Kategori **Games → Word**, destek URL `kelimeki.com`, gizlilik URL
  `kelimeki.com/gizlilik/`, hesap silme `kelimeki.com/hesap-silme/`.
- **Ekran görüntüleri — cihaz yokluğu burada ısırıyor.** Apple hem büyük
  iPhone hem (uygulama iPad'i desteklediği için) **13" iPad** seti istiyor.
  Play'de bunlar gerçek cihazdan alınmıştı; burada kaynak CI'nın zaten
  ürettiği **simülatör derlemesi** (`kelimeki-ios-simulator.zip`) ya da
  Appetize. Çözülmemiş: simülatör penceresinden Apple'ın istediği tam
  piksel ölçüsünde kare almanın yolu — **ölçülmedi, tur açılırken bak.**
- ⚠ **App Store 4.8 kapısı bugün KAPALI ve öyle kalsın:** uygulamada
  üçüncü taraf girişi YOK, o yüzden "Apple ile giriş" de zorunlu değil.
  #17 (Google ile giriş) iOS'a girdiği gün ikisi **birlikte** gider —
  gerekçe #17 → "Apple neden bu maddede YOK".
- ⚠ **`in_app_update` Android'e özgü**, iOS'ta karşılığı yok
  (`mobile/CLAUDE.md`). Yani iOS'ta elimizdeki TEK fren sürüm kapısı
  (`app_config.mobile_min_supported_version`).
  ✅ **9 Eylül 2026'da CANLIDAN ölçüldü: anahtar EKSİK DEĞİL** —
  satır `{"ios":"0.0.0","android":"0.0.0"}`. Bu bölüm *"o anahtarın satırı
  doldurulmalı"* diyordu; yanlıştı, `version_gate.dart`in okuduğu `'ios'`
  anahtarı zaten yazılı. **`0.0.0` bugün DOĞRU değer** (fail-open: kapı
  kapalı, zorunlu güncelleme yok) çünkü henüz yayınlanmış bir iOS sürümü
  yok. Gerçek iş şu: ilk TestFlight/App Store sürümünden SONRA bu satır
  iOS'ta tek fren olduğu için bilinçli yükseltilmeli — Android'deki gibi
  bir mağaza diyaloğu devreye girmiyor.

### 24.6 — Gönderim & inceleme

TestFlight'ta çalışan bir derleme + 24.5'in formları tamamlanınca gönderim.
Faz B'nin dersi burada da geçerli: **bir işin kaydı iki yerde durursa biri
kapanırken öteki kapanmıyor** — bu tablo bir İNDEKS, kararların kaynağı
`marketing/app-store/console-formlari.md` olacak.

### Sıra ve bağımlılıklar

```
24.1 (sende, Console)
  ├─→ 24.2 (imzalama/TestFlight)  ─┐
  ├─→ 24.3 (APNs)                  ├─→ 24.6 (gönderim)
  ├─→ 24.4 (Universal Links)      ─┤
  └─→ 24.5 (vitrin) ───────────────┘
```

**24.1 tek gerçek kilit.** 24.5'in cevap kâğıdı ondan bağımsız yazılabilir
(hesap tipi hariç); 24.2/24.3/24.4 anahtarlar ve Team ID gelmeden
YAZILABİLİR ama DOĞRULANAMAZ — ve bu depoda "yazıldı" ile "çalışıyor"
arasındaki farkın bedeli defalarca ödendi.

---

## Güvenlik geçişi — kapanan maddeler (#19, #20) — ✅ **ÖLÇÜLDÜ, KABUL EDİLDİ** (5 Eylül 2026)

⚠ Bu iki madde "düzeltildi" diye değil, **ölçülüp bilinçli olarak kabul
edildi** diye kapandı — yani burada duran şey bir çözüm değil, bir KARAR ve
onun gerekçesi. Geçiş bir gün yeniden açılırsa önce bunlar okunmalı.
`ROADMAP.md`'de yerlerinde tek satırlık bir işaret bırakıldı; 18 ve 22
orada AÇIK duruyor.

### 19. `anon` için sınırsız telemetri yazımı — **ÖLÇÜLDÜ: KABUL EDİLDİ**

`client_errors`, `device_visits`, `guest_visits`, `game_starts` — dördünde
de INSERT politikası `with_check: true`, yani oturumsuz sınırsız satır
eklenebiliyor. **İlk yazımda "feedback_rate_limit desenini kopyala" deniyordu;
o tavsiye ÖLÇÜMDEN ÖNCEYDİ ve GERİ ALINDI.** Ölçünce üç şey çıktı:

**1. İddia edilen zarar büyük ölçüde YOK — tüketici zaten dayanıklı.**
Dokuz admin RPC'sinin sekizi `count(distinct ...)` kullanıyor.
`admin_source_funnel`ın "Ziyaretçi" adımı YALNIZCA
`count(distinct gv.anon_id)`; `game_starts`/`game_finishes` adımları ham `n`
ile `uniq`i YAN YANA döndürüyor (ham sayı meşru olarak ham: "toplam
başlangıç"). `admin_activation_stats` bu tabloların hiçbirine dokunmuyor.
Yani bir sel `uniq` sütunlarını oynatamaz.

**2. Bugün kötüye kullanım yok ve hacim küçük** (5 Eylül 2026):

| Tablo | Toplam | Farklı cihaz | Son 7 gün |
|---|---|---|---|
| `client_errors` | 40 | 27 | 12 |
| `device_visits` | 877 | 731 | 184 |
| `guest_visits` | 2.316 | 2.032 | 128 |
| `game_starts` | 931 | 181 | 346 |

**3. IP'ye anahtarlanan bir limitin İKİ yan etkisi, faydasından büyük:**
- **CGNAT.** Türk mobil operatörleri operatör düzeyinde NAT kullanıyor;
  gerçek kullanıcılar tek çıkış IP'sini paylaşıyor. Ziyaret/oyun başına
  yazan bir tabloda IP limiti gerçek satırları SESSİZCE düşürür (istemci
  hatayı yutuyor — ölçüldü, iki tarafta da fire-and-forget) ve huni EKSİK
  sayar. Bu, önlemeye çalıştığımız zararın aynı sınıfı, ters yönü.
- **`client_errors`'ta olayı gizler.** Tek cihazdan gelen hata seli tam da
  görmek istediğin şeydir; limit gerçek bir çökme olayında kanıtı kısar.
  Üstelik #10 ile istemci tarafında zaten hız sınırı var.

**Karar: bugün bir şey yapma.** Yeniden açılma tetikleyicisi: telemetri
tablolarından birinde `count(*)` ile `count(distinct anon_id)` arasında
açıklanamayan bir uçurum görülmesi, ya da satır sayısının maliyet yaratacak
mertebeye çıkması.

⚠ Limit ileride gerekirse **IP'ye DEĞİL `anon_id`'ye anahtarla** — CGNAT
komşularını vurmaz. Saldırgan `anon_id`yi de döndürebilir (yani naif seli
durdurur, kararlıyı durdurmaz), ama dürüst kullanıcıya maliyeti sıfırdır.

### 20. `CRON_SECRET` fail-open — **ÖLÇÜLDÜ: DÜŞÜK, kabul edilebilir**

**Durum (5 Eylül 2026): `CRON_SECRET` Dashboard'da TANIMLI DEĞİL** (kullanıcı
ekran görüntüsüyle doğruladı — Custom secrets'ta yalnızca `BREVO_API_KEY` ve
`FCM_SERVICE_ACCOUNT` var). Yani `if (CRON_SECRET && ...)` kapısı fiilen
açık ve **üç** fonksiyon (beş değil — ilk sayım yanlıştı) internetten
çağrılabiliyor: `notify-deadline-warnings`,
`notify-friend-request-reminders`, `sweep-unconfirmed-accounts`.

**Ama etkisi ölçüldü ve düşük** — üçünde de atomik "iddia" koruması var
(`.is(alan, null)` filtreli UPDATE), yani `notify-turn-timeout-surrender`
ile aynı desen:

| Fonksiyon | Dışarıdan tekrar çağrılırsa |
|---|---|
| `notify-deadline-warnings` | `deadline_warning_sent_at` → satır başına tek mail |
| `notify-friend-request-reminders` | `reminder_sent_at` → aynısı |
| `sweep-unconfirmed-accounts` | Yaş ölçütünü kendi uyguluyor → erken silme YOK |

Saldırgan zaten gönderilmeyecek tek bir mail bile göndertemiyor; kalan etki
yalnızca boşa çağrı maliyeti. **Bu yüzden acil değil.**

⚠ **Düzeltmenin bedeli faydasından büyük olabilir — üç parça aynı anda
değişmek zorunda.** Ölçüldü: `cron.job`taki üç komut da **hiçbir
`Authorization` başlığı göndermiyor** (`headers` yalnızca `Content-Type`).
Yani secret'ı tek başına tanımlamak üç özelliği birden 401'e düşürür ve
arıza SESSİZ olur (mailler durur, hata veren bir yüzey yok). Sıra şu
olmalı: secret + cron komutları + kodun fail-closed'a çevrilmesi, hepsi
tek turda.

**İki seçenek:**

- **(a) Vault ile, Dashboard adımı OLMADAN:** sır `supabase_vault`'ta
  (0.3.1 kurulu), cron komutu onu okuyup `Authorization` başlığına koyar,
  Edge Function beklenen değeri kendi `service_role` istemcisiyle DB'den
  okur. Depoda ve sohbette sır geçmez, tamamen ajandan doğrulanabilir.
  Bedeli: çağrı başına bir DB okuması (15 dk/saatlik/günlük iş için
  önemsiz) ve koddaki `Deno.env.get('CRON_SECRET')` deseninden sapma.
- **(b) Kabul et ve YAZ:** bugünkü fiili durum bu; ölçüm yukarıda. Bu
  seçilirse koddaki `if (CRON_SECRET && ...)` satırlarına "secret bilerek
  tanımlı değil, koruma iddia sütunlarından geliyor" notu düşülmeli —
  aksi halde bir sonraki okuyan onu çalışan bir kapı sanır.

⚠ **`inbound-email` bu maddeye DAHİL DEĞİL.** O fail-closed yazılmış
(`INBOUND_EMAIL_SECRET` yoksa 503) ve sırrının tanımsız olması BİLİNÇLİ:
Brevo Inbound webhook'u ücretli plana bloke, bkz.
`docs/decisions/support-email.md` → "GELEN ZİNCİRİ DURDURULDU". Boş
`support_inbox` (0 satır) beklenen durum, arıza değil.

---

## 25. iPad MANZARA düzeni — **KAPANDI** (9-10 Eylül 2026)

**Kullanıcı kararı, sözleri birebir:** *"Ipad olmazsa olmaz. Bu oyunun en
iyi oynandığı yer orası."*

Bu, iPad'in konumunu değiştiriyor: "desteklenen ikinci cihaz" değil,
**birinci sınıf yüzey**. Dolayısıyla manzara sorusu da değişiyor —
*"kırılıyor mu?"* değil, ***"iyi mi?"***

**Nasıl açıldı:** App Store yüklemesi bundle'ı reddetti (90474) — iPad'i
destekleyen bir uygulama `UISupportedInterfaceOrientations~ipad` altında
DÖRT yönelimi bildirmek zorunda. `Info.plist` düzeltildi (#501) ve bunun
sonucu şu: **uygulama iPad'de artık döndürülebilir.**

⚠ **`main.dart`in portre kilidi iPad'de FİİLEN ÖLÜ.**
`setPreferredOrientations([portraitUp])` iPhone'da tutuyor, ama çoklu göreve
açık bir iPad uygulamasında iOS onu yok sayıyor; `UIRequiresFullScreen` ile
kapatmak da modern SDK'larda güvenilir değil. Yani manzara artık bir
"ihtimal" değil, kullanıcının bir saniyede ulaşacağı hâl.

⚠ **Portta manzara için HİÇBİR ŞEY yok** (kaynak taramasıyla doğrulandı):
web'in `LandscapeHint` bileşeninin karşılığı hiç port edilmedi, manzaraya
özgü bir düzen de yok.

**Sıra (hepsi tamamlandı):**

1. ✅ **ÖLÇÜLDÜ — ve ölçümün kendisi bir yolu ELEDİ.**
   - **Ön ölçüm (9 Eylül, Linux widget ağacı):** oyun · kurulum · yardım ×
     portre (1032×1376) · manzara (1376×1032) · dar pencere (458×1032) =
     dokuz kombinasyonda **taşma SIFIR**. Manzara kırılmıyor. Asıl bulgu
     başka: uygulama `max-w-680` kolonuyla çizildiğinden 13" iPad'de
     manzarada genişliğin ~%50'si, portrede altta ~%25'i boş kalıyor — yani
     manzara portreden daha KÖTÜ değil, ikisi de "telefon düzeni büyük
     ekranda".
   - ⚠ **GERÇEK SİMÜLATÖRDE ÖLÇÜM DENENDİ ve ELENDİ.** 24.5'in kare boru
     hattı zaten gerçek bir `iPad Pro 13"` simülatörü koşturduğu için ölçüm
     oraya bindirildi (`ios-screenshots.yml`e ikinci iş). **Simülatör
     DÖNMEDİ** ve sebebini iOS'un kendisi yazdı:
     ```
     UISceneErrorDomain Code=101 "The current windowing mode does not
     allow for programmatic changes to interface orientation."
     ```
     Yani çoklu göreve açık bir iPad uygulamasında
     `SystemChrome.setPreferredOrientations` **İKİ YÖNDE DE** geçersiz —
     bu bölüm bunun yalnızca portre yönünü yazıyordu, artık iki yönü de
     alıntılanabilir bir hata koduyla kanıtlı. **Sonuç: iş silindi.**
     Manzara metriklerini kurabilen tek şey `tester.view.physicalSize`
     override'ı ve o platformdan bağımsız, yani 14 dakikalık macOS işi
     hiçbir şey eklemiyordu.
   - ⚠ **İKİ TURLUK DERS:** ilk sürüm dönüşü bir `expect` ile zorunlu
     kılmıştı; koşu #6'da altı testin altısı o satırda düştü ve bulgunun
     GERİ KALANINI (kareler, taşma raporu, kutular) beraberinde götürdü.
     Dönüş raporlamaya çevrilince (koşu #7) ölçüm baştan sona koştu ve
     iOS'un hata satırı ancak o zaman görüldü. **Bir ölçü aletinin düşme
     koşulu, ölçtüğü şey OLMAYABİLİR diye kurulmaz.**
   - **Cihazda kalan yarım — SENDE.** `mobile/TESTING.md` §26: gerçek
     dönüşün hissi, gerçek Split View/Slide Over jesti, klavye açıkken
     daralan modal. Bunlar tanım gereği otomatikleştirilemiyor.

2. ✅ **KARAR VERİLDİ — (b): mevcut düzen kalıyor** (9 Eylül 2026,
   kullanıcı; sözleri birebir): *"Eğer Apple açısından sıkıntı yoksa bazı
   ekran tiplerinde alt kısımda boşluk kalması ok. Sonuçta her ekran
   tipine göre ekran design etmek çok maliyetli bir iş olur ve riskli
   olur."*
   Elenen iki yol: (a) manzaraya özgü düzen — maliyet/risk gerekçesiyle,
   (c) `LandscapeHint` portu — manzara kırılmadığı için uyarılacak bir şey
   yok, uyarı yalnızca çalışan bir ekranı kapatırdı.
   **Kararın koşulu ÖLÇÜLDÜ (Apple'ın yazılı kuralı, aynı gün okundu):**
   bugünkü **2.4.1** yalnızca *"iPhone apps should run on iPad whenever
   possible"* diyor — letterboxing/"ekranı tam kullan"/"büyütülmüş iPhone
   uygulaması" diye bir yasak metni YOK; **2.3.3** ekran görüntüsünden
   yalnızca *"uygulamayı kullanımda göstersin"* istiyor. Bu turda Apple'dan
   gelen tek sert kapı **90474**'tü (dört yönelim bildirimi) ve kapandı.
   ⚠ **Ölçülemeyen taraf:** App Review'ın İNSAN yorumu. Bu depoda
   kanıtlanabilecek şey yazılı kuraldır, inceleyicinin takdiri değil.
   **Sonucu:** bu madde artık bir TASARIM işi değil, bir **gerileme
   kontrolü** — sorulacak soru *"iyi mi?"* değil, tekrar *"kırılmıyor mu?"*.
3. ⚠ **iPad desteğini bırakmak SEÇENEK DEĞİL** — kullanıcı kararı yukarıda.
   `TARGETED_DEVICE_FAMILY = "1,2"` kalıyor.
4. ✅ **GERİLEME KAPISI KURULDU** — `mobile/app/test/ipad_layout_test.dart`
   (10 Eylül 2026). Üç ölçüde (portre · manzara · Split View 1/3) taşma
   yok + tahta/raf ekranın içinde + `OYNA`/`PAS GEÇ`/`OYUNU BAŞLAT`
   erişilebilir; 9 test, ~4 saniye, her push'ta. **Boşluk ÖLÇÜLMEZ** —
   kararın kendisi bunu bilinçli kabul yaptı. Duyarlılığı kanıtlandı: dar
   pencere geçici olarak 200×320'ye çekilince hem tahta hem `OYUNU BAŞLAT`
   yakalandı.

**Neden ROADMAP'te:** bu bir gönderim kapısı DEĞİL (Apple bundle'ı yönelimler
bildirildiği an kabul ediyor), ama iPad birinci sınıf yüzeyse App Store'da
"en iyi oynandığı yer" olarak sunulan cihazda ölçülmemiş bir düzen bırakmak
kabul edilebilir değil.

## Kalan işlerin tamamı — tek bakışta (2 Eylül 2026 sürümü) — ✅ **YERİNE YENİSİ YAZILDI** (26 Eylül 2026)

✅ **O BLOKER DÜŞTÜ — ve 13 Eylül 2026, 00:14'te ONAYLANDI.** Aylardır
sırayı belirleyen şey koda değil takvime bağlıydı: kişisel hesaplarda
**12 tester × 14 gün kesintisiz**. Sayaç doldu, kartın üç şartı da çizildi,
başvuru 10 Eylül 15:26'da gönderildi ve Google **kabul etti**
(*"Congratulations! Your app has been granted Google Play production
access"*, `com.kelimeki.kelimeki`) — Console *"7 gün ya da daha az"*
demişti, **~2,5 günde** geldi. Cevaplar, ölçümler ve soruların tam metni:
`marketing/play-store/console-formlari.md` §7.

⚠ **ERİŞİM ≠ SÜRÜM.** Onaylanan şey production KANALINI kullanma hakkı;
mağaza vitrini (`play.google.com/store/apps/details?id=com.kelimeki.kelimeki`)
o kanala bir sürüm yayınlanıp KENDİ incelemesinden geçene kadar **404**
vermeye devam eder. Yani §26'nın (mağaza rozetleri) Android yarısı bu
e-postayla AÇILMADI.

| Kova | Ne | Durum |
|---|---|---|
| **Sayaç** | 12 tester × 14 gün | ✅ **KAPANDI — production ERİŞİMİ ONAYLANDI 13 Eyl 2026, 00:14** (başvuru 10 Eyl 15:26, ~2,5 gün). ⚠ Erişim ≠ sürüm: vitrin, production kanalına sürüm yayınlanana kadar 404 · ⚠ karttaki **12**'nin gerçek adet mi şartın tavanı mı olduğu ÖLÇÜLMEDİ (2 Eylül, kullanıcı itirazı — aşağıda) · *Android developer verification* ✅ **BİTTİ** (Console'dan doğrulandı 31 Ağustos: `com.kelimeki.kelimeki` Registered, 3 anahtar, Identity dolu) |
| **Console (elle)** | — | ✅ **KAPANDI** (bu satır 31 Ağustos'a kadar bayat kaldı; ayrıntı aşağıda) |
| **1.0.4'e binecek kod** | Faz 6 istemci yarısı (rozet sıfırlama + sürüm damgası) · Faz 7 (iki çökme) · **+ #10 hata hız sınırı** (1 Eylül'de eklendi) | ✅ **1.0.4 (467) Play'e YÜKLENDİ, incelemede** (1 Eylül 2026) |
| **1.0.5'e binen kod** | Tahta zoom'u (+2 APK turu) · zoom tanıtım balonu · yazı ölçeği (sınıf 3+2) · mesaj kutusu etiketi · **cihaz turu düzeltmeleri (rozet kırpması · alt şerit · çevrimdışı şerit · zoom çerçevesi · filigranlar)** | ✅ **TUR KAPANDI** — `1.0.5 (501) — 4a0a29b` kapalı testte yayında (~15:03) ve üç işin cihaz doğrulaması da alındı (2 Eylül, kullanıcı). Ayrıntı: arşiv → "1.0.5 SÜRÜM TURU" |
| **1.0.6'ya binen kod** | Biten Canlı oyunun haberi (`OYUN BİTTİ`/`TESLİM OLDUN` + `YENİ` rozeti + sekme sayacı) · skor kartında kafa kafaya oran çubuğu · `Tüm Oyunlar` etiketinin tekleşmesi · **oyun geçmişine "Tekrar Oyna" (rövanş)** | ⏳ **`1.0.6 (525) — 711eaaa`** 4 Eylül'de kapalı teste çıktı (Submission 12; inceleme ≤29 dk), **6 Eylül'de `1.0.7 (545) — 78383eb` devraldı; 1.0.8 gönderilmeyi bekliyor** (kütük: `mobile/docs/surumler.md`). Kullanıcı kuralı sağlandı: APK önce cihazda koşuldu (§0-§4'ün koşulabilir maddeleri geçti). **TUR HENÜZ KAPANMADI.** Play imzalı paket 4 Eylül'de cihaza kuruldu ve §7'nin "güncelleme yokken pencere çıkmamalı" dalı geçti. §4.5 (davet linki uygulamayı açıyor) da geçti ve App Links doğrulamasını kanıtladı. Kalanlar: §4.1 (kayıt onayı) + kabul akışının uygulama içi maddeleri — ikisi de **YENİ bir hesap** ister (Ironman ↔ T3 zaten arkadaş, T2 Play'in test hesabı) · §1.4 ("ŞİMDİ DEĞİL") de KAPANDI (4 Eylül, kullanıcı gözlemi) · §7'nin "güncelleme VARKEN" dalı — ancak 1.0.6 kuruluyken 1.0.7 yayınlanınca koşulabilir. Kanonik paket kütüğü: `mobile/docs/surumler.md` |
| **Cihazda denenmemiş** | §3c'nin davete özgü dalları · GA4 DebugView | ⏳ bildirim→tahta DOĞRULANDI (sıcak+soğuk, 31 Ağustos); **1.0.5'in tamamı 2 Eylül'de onaylandı** (zoom turu, çevrimdışı şerit, filigranlar, balon, yazı ölçeği, mesaj etiketi) — kalan iki kalem bu ikisi |
| **Karar verilmiş, yapılmamış** | — | ✅ Kova BOŞ: **#3** hatırlatma, **#8** iPad paylaşımı (3 Eylül cihazda doğrulandı) ve **#16** kart düzeni kapandı; üçü de arşivde |
| **Ertelendi** | #2 zorunlu güncelleme | ✅ **KAPANDI/ARŞİVDE** (2 Eylül 2026, kullanıcı: *"Artık app'de güncelleme çıkıyor, bunu görünce zaten yapar"*). ⚠ Sürüm kapısı DURUYOR ve artık KULLANILABİLİR — acil fren olarak `app_config.mobile_min_supported_version` |
| **Seviyeli YZ** | **#23** Kolay/Normal/Zor + seviyeye göre k-lig puanı — 5 faz (sunucu → motor → web → port → Zor motoru) | ⬜ **Faz 0-5 kod ✅ (Faz 5 = Zor motoru, 7 Eylül 2026: GENİŞ arama, YZ↔YZ %70/%72 — web'de canlı, portta 1.0.8 sürümüyle); kalan: Faz 5 SAHA ölçümü** (`admin_ai_balance` seviye kırılımı iki hafta: Kolay ~%30 · Normal ~%51 · Zor ~%70). Faz 0 ölçtü: **Kolay = N=4** (200 oyun/N; N=3 %36, N=4 %33, N=5 %22 — backlog notu) |
| **İsteğe bağlı** | #5 k-lig grafiği · #9 admin filtre · #14 tembel liste | ⬜ hiçbiri yolu tıkamıyor · **#10 hata hız sınırı ✅** ve **#11 platform filtresi ✅ YAPILDI** (31 Ağustos 2026) |
| **Yapıldı** | #6 taranabilir `/nasil-oynanir/` sayfası | ✅ 31 Ağustos 2026 |
| **Play Store'a girdikten sonra** | **#17 Google ile giriş** — sunucu → web → mobil; migration BLOKER (OAuth bugün `handle_new_user`'da patlar) | ⏳ ERTELENDİ — acelesi yok, çalışan kimlik akışına şimdi dokunulmuyor (2 Eylül, kullanıcı). ⚠ Sayaçla İLİŞKİSİ YOK; o bağ aynı gün koptu, gerekçe #17'de |
| **iOS/App Store** | **#24 FAZ C** — hesap/kimlik · Mac'siz imzalama + TestFlight · APNs · Universal Links · vitrin · gönderim | ✅ **KAPANDI: `1.1.0 (665)` 15 Eylül 2026'da App Store'da YAYINDA.** Bölümün tamamı arşivde (`docs/decisions/roadmap-arsiv.md` → "24. FAZ C — App Store yayını"); işletim kaynağı `marketing/app-store/console-formlari.md` |

⚠ **"Console (elle)" satırı 31 Ağustos'a kadar BAYAT kaldı** — dört maddesi
de aslında 25-26 Ağustos'ta bitmişti ve bu tablo onları hâlâ "kullanıcıda"
gösteriyordu. Kullanıcı akşam "formları şimdi güncelleyelim" dediğinde
yapılacak iş olmadığı anlaşıldı. Tek tek:

| Satırın dediği | Gerçek |
|---|---|
| Data deletion → "uygulama içi yol VAR" seçimi | **Böyle bir form alanı YOK.** Silme sorusunun cevabı `Evet → kelimeki.com/hesap-silme/` ve öyle kalıyor; Play'in uygulama içi şartı bir form alanı değil, uygulamanın KENDİSİNDE aranan politika şartı — 372'de karşılandı. `marketing/play-store/console-formlari.md` §3.8 bunu 26 Ağustos'ta "ENGEL KALKTI, beyanda değişen bir şey YOK" diye kapatmıştı |
| Kategori (Oyunlar → Kelime) | ✅ Games → Word, 25 Ağustos |
| İletişim e-postası | ✅ `destek@kelimeki.com` |
| Web sitesi | ✅ `https://kelimeki.com` |

**Ders:** bir işin kaydı İKİ yerde durursa (burada özet tablo, orada cevap
kâğıdı) biri kapanırken öteki kapanmıyor. Bu tablo bir İNDEKS — bir kova
kapandığında kaynağı `console-formlari.md`'dir, karar oradan okunur.

### Aynı gün ROADMAP'in "Sonra / bloke" bölümünden taşınan kapalı satırlar

**#33 — gizlilik metnindeki "dört durumda" sayısı** → ✅ **KAPANDI** (25 Eylül
2026, PR #626 ile; metin artık "yedi"). Arşivde: `docs/decisions/roadmap-arsiv.md`.

**#8** (FAZ A1 Bölüm 6 — Paylaşma, iPad popover)
✅ **KAPANDI** 3 Eylül 2026 — hata bulunup düzeltildi ve Appetize/iPad'de
doğrulandı; arşivde.
**#11** (hata panelinde platform filtresi) ✅ **KAPANDI** 31 Ağustos 2026
— bu satır 2 Eylül'e kadar onu hâlâ bekleyen iş gibi gösteriyordu, oysa
aynı gün yukarıdaki özet tablo ✅ diyordu (kaydın iki yerde durması).
**#12** (sürüm dağılımı kapsamı) ✅ **KAPANDI** 31 Ağustos 2026 — bkz.
arşivde "Faz 6".
**#15 — uygulama öne gelince bildirim panelini temizle** → ✅ **KOD TAMAM**
(31 Ağustos 2026), sıradaki mobil sürümle çıkar. Ayrıntı arşivde: "Faz 6".
**iOS/App Store** → ✅ **KAPANDI** (15 Eylül 2026, `1.1.0 (665)` yayında);
**#24 FAZ C** arşivde. Push tasarımı bilerek FCM üzerinden
yazıldığı için **ikinci bir gönderici YAZILMAYACAK** — bu karar duruyor ve
sunucu tarafı ölçülünce zaten iOS-hazır çıktı (`apns-collapse-id` yazılmış,
`push_tokens.platform` `'ios'` kabul ediyor; kanıtlar #24.0'da). ⚠ Bu satır
uzun süre kalan işi *"APNs anahtarını yükle + Push capability"* kadar
gösterdi; ölçüm daha büyük çıktı (imzalama zinciri, entitlements, AASA,
vitrin) — tahmin, kaynak okunarak düzeltildi.

**#36 — Huni v2'nin gizlilik metni yarısı** → ✅ **KAPANDI** (25 Eylül 2026,
PR #626: metin (6)+(7), port kopyası, `FUNNEL_MEMBER_EVENTS_ENABLED = true`).
Arşivde: `docs/decisions/roadmap-arsiv.md`. Huni v2'nin MOBİL yarısı (PR 2,
`docs/decisions/funnel-v2.md`) hâlâ açık.

## Altıncı taşıma — #37 · #38 · #41 (1 Ekim 2026)

> 1 Ekim 2026 kesiminde ilgili PR'lar `main`'e girdi (#640 · #657 · #739-#746),
> 1.1.2 (831) cihaz turu kullanıcı tarafından onaylandı ve paket iki mağazaya
> gönderildi. Gövdeler aşağıda DEĞİŞTİRİLMEDEN. #41'in gövdesi zaten
> `docs/decisions/onboarding.md` → "İlk oyun akışı v2"de; ROADMAP'te yalnız
> indeks satırı vardı: *"Port tamamlandı; kalan: 1.1.2 cihaz turu, sonra
> arşive"* — tur 1 Eki akşamı ✅. #25 · #30 · #34 · #35 · #40 de `main`'de
> ama kendi kuralları gereği SAHAYA İNİNCE taşınacak.

### #38 — Tahtanın yükseklik bütçesi (port ikizi) — ✅ `main`'de (#657, 1 Eki 2026)

**#38 — Tahtanın yükseklik bütçesi PORTA da gerekli** (26 Eylül 2026'ya kadar
**#26** numarasını taşıyordu — mağaza yönlendirmesiyle çakışıyordu; arşivde,
`touch-ux-bugs.md`de ve `board_widget.dart` yorumunda eski adıyla geçer) →
⏳ **PORT YARISI TASLAK PR'DA — 5 Ekim kesimini bekliyor** (27 Eylül 2026;
dal `claude/roadmap-38-board-widget-port-74tu7z`, `[Sonraki sürüm]`). Üç
kalemin üçü de yapıldı (aşağıdaki listede ✅); merge edilince madde
arşive taşınır. Ayrıntı: `mobile/docs/parca-log.md` → Parça 215.

⚠ **Sıra: #611 merge edilmeden BAŞLAMA** (23 Eylül 2026). #611 (filigran
tavanı, #609'un port ikizi, merge turunun dokuzuncusu) da
`board_widget.dart`e dokunuyor ve tavanı bu maddenin ön koşulu olarak
yazıldı; #38'i onun üstüne kur, yan yana değil. (#611 25 Eylül merge
turunda girdi, 1.1.1'de yayında — ön koşul sağlandı.)

Kullanıcı bildirdi: *"Kelimeki'yi Samsung katlanabilirde denedim, tahta yatay
iPad gibi görünüyordu, raf ve butonlar ekranın altında kalıyordu. Görmek için
aşağı kaydırmak gerekiyor, oynamak imkânsız."*

Sebep: tahta YALNIZCA genişlikten boyutlanıyor, layout'ta "ne kadar boyum
kaldı" sorusu hiç yok. ⚠ **Katlanabilire özel DEĞİL** — yatay tablet ve 800px
yüksekliğindeki sıradan bir dizüstü tarayıcısı da aynı durumdaydı (webde
ölçüldü: açık Fold yatay 195px · yatay iPad 143px · dizüstü 1440×800 163px
taşma).

**Web yarısı yapıldı** (`src/utils/boardFit.ts` + `Board.tsx` + kapısı
`tests/board-fit.spec.ts`; kullanıcı kararı: *"Sadece web'de yap"*). Kalan:

- ✅ **Port ikizi** (27 Eylül 2026, `ui/game/board_fit.dart`; üç sabit
  web'den BİREBİR, `board_fit_test.dart` web kaynağını okuyup kilitliyor).
  Ölçüldü: önce PAS GEÇ'in altı üç görünümde de 985 (217 · 165 · 185 px
  taşma), sonra 765 · 817 · 797 — web'le AYNI tahta boyu. Portun başlığı
  web'inkinden 25 px uzun ama web formülünün kendi payı onu yutuyor
  (portta 3 px pay kalıyor). ⚠ Canlı ekranda sıra RAKİPTEYKEN bekleme
  bandı PAS GEÇ'i 9 px taşırıyor — butonlar o an pasif, bilerek kabul
  (porta özel terim tahtayı web'den küçük çizerdi). Eski metin:
  `mobile/app/lib/src/ui/game/board_widget.dart` aynı deseni
  taşıyor (`MediaQuery.sizeOf(context).width` + `aspectRatio: 1`, yükseklik
  bütçesi yok). ⚠ **Ölçülmedi**, yalnızca kaynaktan okundu; işe başlarken
  önce cihazda ya da bir Flutter testinde ölçülmeli. Ölçüler
  `boardFit.ts`teki üç sabitten gelmeli (301 krom · 680 tavan · 324 taban) —
  web↔port ayrışırsa iki platform aynı tahtayı iki boyda çizer.
- ✅ **Taş puntosu da tahtaya bağlanmalı** (27 Eylül 2026: `TileWidget
  .boardGridWidth` + X3 etiketi, oranlar `index.css`ten kilitli). Eski
  metin: (26 Eylül 2026) — web'de yükseklik
  bütçesi tahtayı küçültünce taş harfi `vw` tavanında (24 px) kalıp hücreyi
  taşırdı (iPad Safari'de ölçüldü: %128). Web'in düzeltmesi `index.css` →
  `.tile-board-letter` (`5.08cqw` / puan `2.18cqw`, ızgaranın iç genişliği).
  Port `tile_widget.dart` bugün `fluidSize(screenWidth…)` — tahta
  yükseklikten boyutlanmaya başladığı anda aynı hata porta gelir.
  Ayrıntı: `docs/decisions/components.md` → "Taş harfi/puanı tavanı".
- ✅ **`LandscapeHint` ikizi — BİLEREK YOK** (27 Eylül 2026): web'in
  bloğu yalnızca TELEFONDA çıkıyor, portta telefon portre kilitli; kilidin
  tutmadığı iPad/açık katlanabilir web'de de bloklanmıyor. Gerekçe
  `main.dart`in kilit yorumunda. Eski metin: web'de kural `(orientation: landscape)`ten
  YÜKSEKLİĞE taşındı (eski kural açık katlanabilirde de tetikleniyor ve
  *"dikeye dön"* orada yanlış tavsiye oluyordu). Portun karşılığı varsa aynı
  ölçüte geçmeli.

⚠ **Bu bir "yatay düzen" işi DEĞİL, ayrı bir madde:** telefon YATAYDA hiçbir
sınır değeri oyunu oynanabilir yapmaz — krom tek başına 301px, viewport
375–430, yani tahtaya 56–111px kalıyor (13 hücreye 4–9px). Orayı gerçekten
açmak tahta solda / raf+butonlar sağda bir YAN YANA düzen ister; karar
verilmedi, bu maddenin kapsamında değil.


### 37 → ✅ #640 `main`'de (1 Eki 2026)

## 37. Küfür / müstehcenlik filtresi — **KISMEN: sunucu + web CANLIDA · koşul metni + port #640'ta** (25 Eylül 2026)

**Durum (25 Eylül 2026 akşamı):** süzgeç canlıda (`20260925183810_chat_profanity_filter`
+ `…184216_nickname_blocked_message`), web'de takma isim uyarısı + admin
"Kelime Süzgeci" + dökümde `[süzgeç]` işareti. **Kalan:** Kullanım Koşulları
§5'in "mesajlar denetlenmez" cümlesi + Gizlilik'te orijinalin saklanması +
portun takma isim uyarısı → #640 (sürüm treni). Uygulama kaydı:
`docs/decisions/chat-moderation.md` → "Küfür / müstehcenlik süzgeci".
#640 merge edilince bu madde arşive taşınır.

Kullanıcı: *"Küfür filtresi işini konuşalım. Onu roadmap'e yaz."* Sohbet
Kuralları onayının (#639 web ✅, #640 port taslak) devamı. Bugün mesajlar
hiçbir otomatik süzgeçten geçmiyor; tek savunma kişinin sessize alıp şikâyet
etmesi.

**Neden:** Apple kuralı 1.2 kullanıcı içeriği olan uygulamadan dört şey
istiyor: kabul edilen kurallar (✅ onay penceresi), şikâyet (✅), engelleme
(✅ sessize alma) ve **uygunsuz içeriği süzme yöntemi (❌ YOK)**. Sohbetin
yalnızca kabul edilmiş arkadaşlar arasında olması riski bugün sınırlıyor ve
bir incelemede savunma olarak anlatılabilir, ama bu bir süzgeç değil.

**Önerilen yön — süzgeç SUNUCUDA, `online_game_messages` insert'ünde
(trigger):**
- Mağazadaki ESKİ paketler dahil (1.1.0/1.1.1) herkese aynı gün işler. İstemci
  süzgeci web + port + iki mağaza turu isterdi ve atlatılabilirdi.
- Liste bir tabloda (`blocked_words`), admin panelinden düzenlenir; kodda
  gömülü liste YOK (liste değiştikçe sürüm çıkmasın).
- Eşleştirme Türkçe'ye göre: `tr_lower` (İ/ı), harf tekrarı (`aaa` → `a`),
  araya konan boşluk/nokta/yıldız, sık rakam-harf değişimi (`0`→`o`, `1`→`i`).
  ⚠ **Yanlış pozitif** asıl risk: kelime İÇİNDE arama masum kelimeleri de
  keser. Yalnızca kelime sınırı + bilinen ek kalıpları.

**Kullanıcının vermesi gereken kararlar:**
1. **Maskele mi, reddet mi?** Maskele (`****`, mesaj gider) daha yumuşak ve
   yaygın; reddet ("Mesajın uygunsuz ifade içeriyor") gönderene net ama
   kelime avına iter. Reddedilen/maskelenen mesaj ayrıca admin'e düşsün mü?
2. **Kapsam:** yalnızca sohbet mi, **takma ad** da mı? Takma ad k-lig
   listesinde HERKESE görünüyor, yani risk orada daha geniş.
3. **Listeyi kim kuracak:** hazır bir Türkçe liste mi, elle mi?

**KARARLAR (25 Eylül 2026, kullanıcı):** (1) **maskele** · (2) **takma ad
DAHİL** · (3) **hazır liste**.

**Hazır liste:** `ooguz/turkce-kufur-karaliste` (697 madde, CC BY-SA 4.0) +
LDNOOBW `tr` (142 madde, CC BY 4.0) → birleşik **815** madde (83'ü çok
kelimeli). ⚠ BY-SA: listenin türevi aynı lisansla ve atıfla tutulur.

**Kuru ölçüm (25 Eylül 2026, canlı, yalnızca SAYIM — mesaj içeriği
okunmadı):** 320 canlı mesaj · 578 arşiv satırı (her oyunun mesajları
oyuncu başına bir `games` satırında, yani arşiv ≈ canlının iki katı) · 64
takma ad.

| Eşleştirme | Canlı mesajda yakalanan | Yorum |
|---|---|---|
| **Kelimenin BAŞI** (önek) | `am` 22 · `emi` 4 · `cim` 1 … | ❌ KULLANILAMAZ — `ama`, `emin`, `…cim` gibi masum kelimeleri kesiyor |
| **Tam kelime** | ~11 mesaj (%3): `bok`/`boktan` 4 · `ibne`/`ipne` 2 · `siktir` · `amk` · `salak` · **`ana` 1** | ✅ kullanılabilir; tek şüpheli `ana` (masum anlamı çok yaygın) |
| Takma ad, tam kelime | **0** | önek modunda 1 (`emi` → masum) |

**Sonuç:** yalnızca TAM KELİME. Ölçümde çıkmayan ama listede duran masum/
nötr maddeler de ayıklanmalı — en açıkları: `ana` · `mal` · `allah` ·
`oğlan` · `meme` · `kaka` · `dönek` · `düdük` · `kayyum` · `revizyonist` ·
`saksofon` · `dinsiz` · `çingene*` (etnik ad, küfür değil) · `cikar`
(ç'siz "çıkar") · `diktim` · `sokam`/`sokarım` (sokmak) · `koyum`/`koyarm` ·
`azdım`/`azdır` · `emi` · `cim` · `ag` · `cif` · `sie` · `krar` · `sekis`.

**Önerilen tasarım (ölçümden sonra):**
- **Sohbet:** `online_game_messages`e BEFORE INSERT trigger, eşleşen kelime
  harf sayısı kadar `*` olur. Arşiv (`games.messages`) canlıdan kopyalandığı
  için kendiliğinden maskeli gelir. Eski paketler dahil herkese aynı gün.
- ⚠ **Kanıt kaybolmasın:** şikâyeti inceleyen admin ORİJİNALİ görmeli.
  Orijinal ayrı, yalnız admin'in okuyabildiği bir tabloya yazılır
  (`online_game_message_originals`); katılımcılar maskeli metni görür.
- **Takma ad:** maskelenmez (`****` bir ad olamaz) — kayıt/değişiklikte
  **reddedilir** ("Bu takma ad kullanılamaz"). Bugün eşleşen ad 0, geriye
  dönük iş yok.
- **Geçmiş mesajlara dokunulmaz** (kanıt + kullanıcı görmüş).

**Uygulamadan ÖNCE ölçüm (değişmez):** mevcut mesajları (`online_game_messages`
+ `games.messages` arşivi) ve takma adları listeye karşı KURU koştur, kaç
tanesinin yakalanacağına ve kaçının yanlış pozitif olduğuna bak. Eşik o
sayılara göre ayarlanır.

**Dokunacağı yerler:** migration (tablo + trigger + `grant`) · admin
paneline liste düzenleme · `TermsModal`/`PrivacyModal` (otomatik süzgeç
cümlesi, web + port BİRLİKTE, `legal_text_test.dart`) · reddetme seçilirse
`friendlyErrorMessage`in P0001 yolu sunucunun Türkçe mesajını zaten
gösterir (web ✅; portta `error_message.dart` 1.1.0'da YOK, 1.1.1 ile
iniyor — eski pakette ret metni ham görünebilir, maskelemenin bir artısı
daha). Kayıt: `docs/decisions/chat-moderation.md` →
"Sohbet Kuralları onayı" → "Açık kalan".


## Yedinci taşıma — #25 · #34 · #35 + 1.1.2 (831) içerik kaydı (2 Ekim 2026)

> 1.1.2 (831) iki mağazada yayına çıktı: Play 2 Eki 00:56 TSİ, App Store 2 Eki
> akşamı (kullanıcı: *"Apple released"*). #25 · #34 · #35 kendi kuralları
> gereği ("sahaya inince arşive") taşındı; gövdeler DEĞİŞTİRİLMEDEN. #30 ve
> #40 ROADMAP'te kaldı — ikisinde de açık bir iş var (cihaz paydası kararı ·
> gizlilik beyanının cihaz modeli kontrolü). ROADMAP'in "Sıradaki sürüme
> binecekler" bölümündeki 1.1.2'ye özgü durum/karar/kesim metni ve içerik
> tablosu da aşağıda.

### ROADMAP "Sonra / bloke" — #25 · #34 · #35

> **1 Ekim 2026:** `main`'de (kesim), 1.1.2 (831) iki mağazada incelemede — sahaya inince arşive.

**#25 — iOS uygulama simgesinde rozet SAYISI çıkmıyor** → 🔧 **KOD HAZIR,
1.1.2 trenine biniyor** (18 Eylül 2026, kullanıcı bildirdi: *"Apple uyarılar geliyor ama
ikon üzerinde numara çıkmıyor"*).

**26 Eylül 2026 — yapıldı** (kullanıcı tekrar sordu; sayının tanımı
kararı: *"Bildirimlerde ne varsa onlar. Her bildirim sayıyı arttırmalı."*):
- Sayaç CİHAZ başına: `push_tokens.badge_count` — `bump_push_badge`
  (yalnızca service_role) artırır, `register_push_token` (her açılış/öne
  dönüş) sıfırlar. Migration `20260926182535_push_badge_count` **CANLIDA**
  (proacl doğrulandı: `bump_push_badge` → yalnızca postgres + service_role).
- `_shared/push.ts`: `apns.payload.aps.badge` yalnızca **iOS ≥ 1.1.2**
  cihaza (`ROZET_ILK_SURUM`). Aşağıdaki "iki yarım AYNI PR" kuralı bu
  sürüm kapısıyla GEREKSİZ kaldı: sunucu yarımı eski sürüme hiç sayı
  göndermiyor. Kapı: `npm run verify-push-payload` (42 kontrol).
- `AppDelegate.swift`: `hepsiniTemizle` artık rozeti de sıfırlıyor
  (iOS 16+ `setBadgeCount(0)`, 13-15 `applicationIconBadgeNumber = 0`);
  kapı `notification_shade_parity_test.dart`.
- ⏳ **KALAN TEK ADIM — beş push fonksiyonunun yeniden deploy'u**
  (`notify-your-turn`, `notify-game-invite`, `notify-friend-request`,
  `notify-friend-request-reminders`, `notify-deadline-warnings`;
  `verify_jwt` deploy ÖNCESİ `list_edge_functions`tan okunmalı — 26 Eylül'de
  your-turn/reminders/deadline `false`, friend-request/game-invite `true`). 1.1.2
  mağazaya çıkmadan yapılmalı; öncesinde yapmak da zararsız (kapı).
- Cihaz maddeleri: `mobile/docs/testing-bildirimler.md` → §3h.

Aşağısı 18 Eylül'ün teşhisi, tarihçe olarak duruyor:

Bildirimler geliyor, yalnızca sayı yok. Sebep bir regresyon DEĞİL, dayanağı
geçersizleşmiş bilinçli bir erteleme — kod üç yerde yazmış
(`_shared/push.ts`, `notification_shade.dart`, `AppDelegate.swift`):
*"iOS henüz CANLI DEĞİL… yükü BİLEREK vermiyoruz"*. iOS artık canlı
(18 Eylül'de ölçüldü: **9 token / 5 kişi**), varsayım düştü.

⚠ **İki platform rozeti tamamen farklı üretiyor.** Android'de rozet bizim
gönderdiğimiz bir sayı değil — One UI onu PANELDE DURAN bildirimlerden
türetiyor, yani `cancelAll()` rozeti de düşürüyor (#15). iOS'ta böyle bir
türetme YOK: sayı yalnızca `aps.badge`den gelir ve `buildFcmMessage`
`apns.payload`ı hiç göndermiyor.

**Düzeltme iki yarım ve İKİSİ AYNI PR'DA gitmeli:**

| Yarım | Nerede | Freeze |
|---|---|---|
| Rozeti göster — `apns.payload.aps.badge` + sayıyı hesapla | `supabase/functions/` + `verify-push-payload` | ✅ `mobile/` dışı |
| Rozeti sıfırla — açılışta `setBadgeCount(0)` | `ios/Runner/AppDelegate.swift` | ⛔ `mobile/` |

⚠ **Yalnızca sunucu yarımını göndermek işi BOZAR:** iOS rozeti MUTLAK bir
sayı, yeni bir push gelene kadar ekranda asılı kalır — 31 Ağustos'taki
*"9'da takılı kaldı"* hatasının iOS kopyası. `AppDelegate.swift` bunu zaten
öngörmüş (*"o değişiklik `verify-push-payload` ile birlikte gelmeli"*).

**Sayının tanımı da karar:** web'de `useAppIconBadge` üç şeyi topluyor
(arkadaşlık isteği + Canlı oyun + yerel kayıt); sunucuda bunu hesaplayan
hazır bir fonksiyon YOK, yazılması gerekiyor.

**Sıradaki adım:** Play production incelemesi kapanıp mobil merge kapısı
açılınca tek PR. Kullanıcı kararı (18 Eylül): acele yok, 5 test kullanıcısı
etkileniyor.
> **1 Ekim 2026:** `main`'de (kesim), 1.1.2 (831) iki mağazada incelemede — sahaya inince arşive.

**#34 — Canlı sohbet okundu bilgisinin PORT yarısı** → 🚆 **TRENDE — taslak
PR (26 Eylül 2026), 5 Ekim kesiminde merge** (23 Eylül 2026; web yarısı #610 ile `main`'de).
Port yarısı yazıldı: `util/chat_read.dart` (web'in sekiz vakası
`chat_read_test.dart`te birebir) + `ChatRepo.chatLastReadAt`/`markChatRead`
+ `online_game_screen.dart`. Ayrıntı: Parça 216. Aşağıdaki metin işin
ÖNCEKİ tarifi; madde 1.1.2 sahaya inince arşive gider.

Okundu damgası artık sunucuda (`online_game_chat_reads` +
`mark_online_game_chat_read` RPC'si), ama uygulama hâlâ yalnızca cihazdaki
`chat_read_store.dart`'ı kullanıyor. ⚠ **Sonuç SAHADA: uygulamada okunan
mesajlar web'e yansımıyor** (ve Android'deki "ilk açılışta her şey okundu"
tohumu hâlâ yeni mesajları yutuyor). Yapılacak: port tabloyu OKUSUN ve
RPC'yle YAZSIN; karar `decideChatRead`in (`utils/chatRead.ts`, kapı
`npm run verify-chat-read`) Dart ikizine geçsin — iki kaynağın büyüğü,
sunucu isteği düştüyse ve cihazda damga yoksa tohum sunucuya YAZILMAZ.
Tasarım ve tuzaklar: `docs/decisions/chat-moderation.md` → "Okundu damgası
SUNUCUDA". `mobile/app/` dosyası → mobil derlemeyi tetikler, merge turu
bitince.
> **1 Ekim 2026:** `main`'de (kesim), 1.1.2 (831) iki mağazada incelemede — sahaya inince arşive.

**#35 — Kayıt Hunisi'nin PORT yarısı: uygulama da `signup_events`e
yazsın** → 🚆 **TRENDE — taslak PR (26 Eylül 2026, #30 ile aynı PR), 5 Ekim
kesiminde merge** (23 Eylül 2026, kullanıcı isteği: *"Roadmap'e ekle"*).
Yapıldı: `data/signup_events.dart` (YENİ) + `auth_modal.dart`taki üç
`analytics.log` noktası + `bootstrap.dart`; kartın `?` metni ve
`logSignupEvent` yorumu güncellendi. Migration'daki "yalnızca web" notuna
BİLEREK dokunulmadı (uygulanmış dosya). Ayrıntı: Parça 217. Aşağıdaki
metin işin ÖNCEKİ tarifi.

Admin → Büyüme → Kullanıcı'daki "Kayıt Hunisi" kartı (#600) **yalnızca
web'i** sayıyor: port aynı iki olayı (`signup_started`/`signup_completed`,
`ui/auth/auth_modal.dart`) yalnızca Firebase Analytics'e yazıyor. Kayıtların
önemli bir kısmı mobilden geldiği için kart, kitlenin bir kısmını görüyor.
Kullanıcı "veri yok" deyince fark edildi. Canlıdan ölçüldü (23 Eylül): tablo
boştu ama arıza yoktu. 21 Eylül'deki yayından beri web'de kimse kayıt
formunu açmamış, hiçbir platformda yeni hesap da açılmamıştı (son hesap
20 Eylül).

Yapılacak: `auth_modal.dart`taki iki `analytics.log` noktasına paralel
olarak `signup_events` insert'i (`games_api.dart`taki `tutorial_events`
ucunun deseni: `platform` + `app_version` dolu, hata akışı bozmaz). Firebase
çağrısı KALIR. Kanal (`direct`/`form`) web'le aynı küme olmalı. ⚠ **`anon_id`
EKLEME:** tablo bilerek kimliksiz, gizlilik metnine dokunmamak için (bkz.
migration `20260921122031_signup_events_funnel.sql` başlığı ve #33). Aynı
PR'da şunlar da güncellenmeli: kartın `?` metnindeki "⚠ Yalnızca web"
paragrafı (`AdminDashboard.tsx` → `HINTS['kayit-hunisi']`), `logSignupEvent`
yorumu (`src/lib/api.ts`), migration'daki "tablo yalnızca web'den yazılıyor"
notu ve `docs/decisions/admin-panel.md`. Port da yazmaya başlayınca oran
yine AYNI tablodan kurulabilir, `profiles`a geçmeye gerek yok. `mobile/app/`
dosyası olduğu için mobil derlemeyi tetikler, merge turu bitince yapılır.

### "Sıradaki sürüme binecekler" — 1.1.2 dönemi (1 Ekim 2026 metni)

⚠ **DURUM (1 Ekim 2026 gece): 1.1.2 (831) PLAY'DE YAYINDA (2 Eki 00:56 TSİ), App Store İNCELEMEDE — iOS'ta yayındaki hâlâ `1.1.1 (723)`.** Play paketi yayında olduğu için `mobile-latest`in korunma gereği kalktı; ASC'deki build gönderime iliştirili, ezilmez. Mobil işler yine treni bekler (her Pazartesi, ilki 12 Ekim). Kayıt: `surumler.md` → "1.1.2 (831)".
⚠ **1 Ekim 2026 akşamı, kullanıcı kararı: #41'in port yarısının TAMAMI
(tasarım) 1.1.2'ye girer, 1.1.2 ancak o bitip test edilince TEK paket olarak
gönderilir** — *"Arka arkaya güncelleme iyi fikir değil … Hepsini koyalım,
test edelim, emin olunca review'a göndeririz. 90 gün süresi var nasılsa."*
(TestFlight build'i 90 gün geçerli.) Yani aşağıdaki "sıradaki adımlar"daki
gönderim, #41 port parçaları `main`'e girene kadar BEKLER; parçalar taslak
değil, doğrudan `main`e merge edilir (1.1.2 henüz gönderilmedi).
Kullanıcı kararı (1 Eki): *"Bizim gibi yeni uygulamalar daha sık güncelleme
geçiyorlardır"* → 5 Ekim beklenmedi, kesim 1 Ekim'de yapıldı ve tren
**haftalık** oldu; aynı gece sabit gün kondu: **her Pazartesi, ilki 12 Ekim** (`surumler.md` → "SÜRÜM TRENİ").
Aşağıdaki tablonun TAMAMI 1.1.2'nin içeriği.

**Kesim (1 Eki, ajan):** 17 PR sırayla squash-merge edildi — #642 #649 #655
#657 #670 #676 #678 #687 #697 #716 #637 #640 #647 #651 #659 #709 #731; son
`main` = `927e7bc`. Önce yerelde tek tek birleştirildi, çakışmalar orada
çözüldü (kod: `game_screen.dart` ×3, `board_widget.dart`, `bootstrap.dart`
×2, `auth_modal.dart`; geri kalanı doküman) ve birleşik ağaçta **app 1.020
test · core 6.895 kontrol · web lint + 9 doğrulayıcı** yeşil; her PR'a o
adımın ağacı merge commit'iyle kondu, `main`'in son ağacı test edilenle
BİREBİR aynı. Sunucu adımları: #647'nin migration'ı (`push_badge_count`)
26 Eyl'den beri canlıdaydı; #647 sonrası beş bildirim fonksiyonu yeni
`_shared/push.ts` ile deploy edildi (`verify_jwt` her birinde korundu);
#651'in migration'ı canlıya uygulandı → canlı sürüm `20261001104454`, dosya
adı ona çevrildi, `proacl` öncesiyle aynı.

**Sıradaki adımlar (1 Ekim 2026 akşamı güncellendi):** ✅ `main` derlemesi
(826 → bulgular #746 → **831**) · ✅ cihaz turu (kullanıcı: *"Herşey ok"*) ·
✅ App Store + Play gönderimi (`mobile/docs/surumler.md` → "1.1.2 (831)").
**Kalan:** (1) onaylar gelince yayın — Apple önce gelirse beklemeden
("YAYIN SIRASI"); (2) yarım oyun hatırlatması (#731) cihazda HENÜZ
GÖRÜLMEDİ — ilk bildirim 3 Ekim 19:00 bekleniyor (`mobile/TESTING.md` §34);
(3) sahaya inince bu bölüm + yukarıdaki "1.1.2'de" kovası arşive. (Admin'deki
"Web" etiketleri 2 Ekim'de kalktı — Ziyaretçi Yolculuğu'nunki tanım gereği kalır.)


**YAYINDAKİ PAKETTEN (723, `8c1828f`) SONRA porta dokunan işler — sıradaki
sürümün içeriği:**

> ⚠ Aşağıdaki satırlardaki *"taslak PR"*, *"sonraki tren"*, *"1.1.1'e
> BİNMİYOR"* ibareleri yazıldıkları günün durumu; **hepsi 1 Ekim
> kesiminde `main`'e girdi ve 1.1.2 (831)'in içinde.** Tablo paketin
> içerik kaydı olarak duruyor, yayından sonra arşive gider.

| Commit / PR | Ne | Neden porta dokunuyor |
|---|---|---|
| (26 Eyl, taslak PR) | **Canlı sohbetin okundu bilgisi artık SUNUCUDA — uygulamada okunan web'e, web'de okunan uygulamaya yansıyor** (ROADMAP #34) | ⚠ **1.1.1'DE HATA VAR, sonraki trende düzelir.** `util/chat_read.dart` (YENİ, web `chatRead.ts` ikizi) + `data/chat_api.dart` (`chatLastReadAt`/`markChatRead`) + `ui/live/online_game_screen.dart`; `chat_read_store.dart` yedek kaldı. Kullanıcının vakası: oyun bir cihazda ilk kez açılınca "ilk ziyaret" tohumu yeni mesajları da okunmuş sayıyordu (rozet 0, içeride 2 yeni mesaj). Sunucu tarafı canlıda, migration YOK. Aynı PR'da: tazeleme düşünce sohbet artık SİLİNMİYOR (web ikizi #650). Kapı: `chat_read_test.dart` (11) + `online_game_chat_test.dart` (9 yeni; eski ekranla 5'i düşüyor); app **921 test yeşil**. Cihaz maddesi `mobile/docs/testing-arkadaslar-canli.md` → "Okundu bilgisi cihazlar arasında" |
| (27 Eyl, taslak PR) | **Tahtanın yükseklik bütçesi — port ikizi (ROADMAP #38)**: açık katlanabilir / yatay iPad'de raf ve butonlar ekranın altında kalmıyor | ⚠ **Sonraki tren.** `ui/game/board_fit.dart` (yeni) + `board_widget.dart` · `tile_widget.dart` · `game_screen.dart` · `online_game_screen.dart` · `tutorial_game.dart` · `main.dart` (yorum). Web sabitleri birebir; taş harfi/puanı ve X3 tahtaya göre tavanlı. Telefon DİKEYDE davranış piksel piksel aynı (testli). Kapı: `board_fit_test.dart` + `online_game_screen_test.dart`; **917 test yeşil**. Cihaz maddesi `mobile/docs/testing-ux-turlari.md` §33 |
| (30 Eyl, taslak PR) | **Oyun içi ipuçları: vergi/×2-×3/bölge balonları kaldırıldı, yerine "Kelimenin üzerine tıklarsan anlamı gelir."** — web + port AYNI PR | `util/onboarding.dart` + `ui/game/game_screen.dart`: tek ipucu `anlam`, tahtaya kelime oturunca (YZ'nin hamlesi dahil) bir kez — ama ekran açılışından (= zoom balonundan) en az 3 hamle sonra (`onboardingHintMinMoves`); Canlı oyunda YOK (kullanıcı kararı). Kullanıcı kararı (Instagram'dan uçtan uca deneme). Çift tık balonu DEĞİŞMEDİ. `tutorial_parity_test.dart` web kaynağını okuduğundan web yarısı ayrılamadı → PR bütünüyle trende (5 Ekim). Kapı: `tutorial_script_test` + `tutorial_parity_test` (hamle eşiği dahil) yeşil, app **901 test yeşil**, `verify-tutorial-script` yeşil. Kayıt: `docs/decisions/onboarding.md` → "30 Eylül 2026" |
| (26 Eyl, taslak #647) | **iOS simge rozeti sayısı (#25)** — `AppDelegate.swift` açılışta rozeti sıfırlıyor | Sunucu 1.1.2+ iOS cihazlara `aps.badge` gönderiyor (her bildirim +1); sıfırlayan kod bu pakette. Kapı: `notification_shade_parity_test.dart`. ⚠ Beş push fonksiyonunun deploy'u ayrıca gerekli (ROADMAP #25) |
| (26 Eyl, taslak PR) | **Sürüm numarası 1.1.2** (`pubspec.yaml` `1.1.2+1` + `config/env.dart` `appVersion`) | Kesim günü (5 Ekim) trenin öteki taslaklarıyla BİRLİKTE merge edilir, tek başına DEĞİL. Kapı: `app_version_parity_test.dart` yeşil |
| (26 Eyl, taslak PR) | **Kayıt Hunisi uygulamayı da sayıyor + tanıtım olayları cihaz kodunu taşıyor** (ROADMAP #35 + #30) | `data/signup_events.dart` (YENİ, kimliksiz; web `logSignupEvent` ikizi) + `ui/auth/auth_modal.dart` (üç `analytics.log`in yanına) + `bootstrap.dart`; `data/games_api.dart` `tutorial_events` → `anon_id` artık `_damga()`dan. Web yarısı AYNI PR'da ama yalnızca metin: admin kartının `?`'i + `logSignupEvent` yorumu. Kapı: `signup_events_test.dart` (7). Sunucu değişmedi, migration YOK |
| (26 Eyl, taslak PR) | **Uçak modunda Canlı oyun mesajı ham `Failed host lookup: '…supabase.co'` gösteriyordu** | ⚠ **1.1.1'e BİNMİYOR — sonraki tren.** `util/error_message.dart`: makine kalıbına Dart'ın taşıma metinleri eklendi (`Failed host lookup` · `Connection refused/reset/closed/timed out` · `Network is unreachable` · `OS Error`). 1.1.1 cihaz turunda (D, §31 ilk madde) bulundu: `ClientException.message` sınıf adını taşımıyor, `SocketException` kalıbı `toString()`e bakıyordu. Web'de bu metinler oluşmuyor, web değişmedi; kalıp SAYISI parite için aynı (tek regex). Kapı: `error_message_parity_test.dart` üç yeni vaka; **904 test yeşil**. Metin düzeltmesi → acil istisna DEĞİL (`surumler.md` → "SÜRÜM TRENİ") |
| (26 Eyl, taslak PR) | **Oyun sonunda kendiliğinden açılan "Görüş Bildir" formu kaldırıldı** — port yarısı | ⚠ **1.1.1'e BİNMİYOR — sonraki tren.** `ui/game/game_screen.dart` + `ui/live/online_game_screen.dart`: GameOver kapanınca `openFeedback()` artık çağrılmıyor; modalın içindeki "GÖRÜŞ BİLDİR" linki DURUYOR. Kullanıcı: *"Oyun sonlarında çıkan görüş bildir popup'ı kaldıralım artık."* (Parça 48'in otomatik açılışının geri alınması.) Web yarısı AYRI PR, hemen merge. Kapı: `game_screen_test.dart` + `online_game_screen_test.dart` ters çevrildi (form AÇILMAZ); **904 test yeşil**. Cihaz maddesi `mobile/TESTING.md` "Kapatmak formu AÇMAZ" |
| (26 Eyl, taslak PR) | **Kayıt sonrası satır: "Hesap oluşturuldu." kaldırıldı** — port yarısı | ⚠ **1.1.1'e BİNMİYOR — sonraki tren.** `ui/auth/auth_modal.dart`: satır artık yalnızca *"LÜTFEN E-POSTANIZI KONTROL EDİP DOĞRULAMA YAPIN."* (tamamı kalın). Kullanıcı: insanlar hesabın hazır olduğunu sanıyor. Web yarısı #644. Kapı: `signup_info_parity_test.dart` (web kaynağını OKUR). Cihaz maddesi `mobile/TESTING.md` §30 |
| (26 Eyl, taslak PR) | **YZ taş değişimi elde kalan taşları siliyordu + daha açık mesaj** — port yarısı | ⚠ **1.1.1'DE DE VAR, sonraki trende düzelir.** `kelimeki_core/lib/src/engine/reducer.dart` `_aiPlay`: torba 7'nin altındayken hamle bulamayan YZ `maxSwapCount` kadar taş değiştirip rafını yalnızca yeni çektiklerinden kuruyordu → elde kalan taşlar oyundan siliniyordu (torba 4 → raf 7'den 4'e). Raf artık elde kalanlar + yeni çekilenler; mesaj insan/Canlı ile aynı: *"<ad> <n> taş değiştirdi ve sırasını kullandı."* Yalnızca yerel YZ oyunu (Canlı'da rafı `submit_move` kuruyor). Web yarısı #645 (canlıda). Kapı: `run_all.dart` `testSwapLimit` (yeni blok) + golden `reducer_crafted_ai_exchange.json` yeniden üretildi; Dart core **0 hata**, app **907 test yeşil**. Vaka: `docs/decisions/game-rules.md` |
| (27 Eyl, taslak PR) | **Zoom ipucu balonu: kısa metin + SOL-ALT bloğun boş karesini gösteriyor** — port yarısı | ⚠ **Sonraki tren.** `ui/game/board_zoom.dart` (`kZoomHintText` + `zoomHintTarget`) + `ui/game/board_widget.dart` (`_zoomHintBubble`). Kullanıcı: *"X3 üzerine göstermesi kafa karıştırıyor"*; yeni metin *"Boş kareye çift tık tahtayı büyütür. Şimdi Dene!"* (iki satır). Web yarısı AYRI PR, hemen merge — port PR'ı o merge'e BAĞLI (`zoom_hint_test.dart` metni web'in `ZOOM_HINT_TEXT`inden okuyor). Metin düzeltmesi → acil istisna DEĞİL. Cihaz maddesi `mobile/docs/testing-ux-turlari.md` |
| (28 Eyl, taslak PR) | **Oyun Geçmişi: üstte TOPLAM · (adın) · VERGİ(−) · VERGİ(+) kutuları** — port yarısı | ⚠ **1.1.1'e BİNMİYOR — sonraki tren.** `ui/game/move_history_modal.dart`: *"Bu oyunda kazanılan N hamle… Toplam X puan"* satırının yerine dört kutu (N pas turlarını saymadığından 44 yazıp 45. hamleyi listeliyordu): TOPLAM (oyunun puanı) · açanın ADI (skor tablosundaki puanı) · VERGİ(−) · VERGİ(+) (açanın kendisi; `moveHistoryStats`, web ile birebir). Çağrı yerleri koltuğu geçiriyor: `game_screen.dart` (0), `online_game_screen.dart` (`_mySlot`), `score/game_history_modal.dart` (sıradan koltuğa). Web yarısı #669 + #671. Kapı: `move_history_test.dart` |
| (28 Eyl, taslak PR) | **Kendi skor kartında "arkadaş ekle" simgesi çıkıyordu** — yalnızca port | `ui/score/player_score_card_modal.dart`: `relationWith` kendisi (ve misafir) için null dönüyor, kart null'ı "ilişki yok" diye çizip dokununca kişiye kendine davet teklif ediyordu. Artık gateway'in `currentUserId`si yoksa ya da kartın sahibiyse simge HİÇ çizilmez (web'in `!!user && user.id !== member.id` koşulu; web'de hata YOK). Kapı: `friends_test.dart` → *"ilişki simgesi YOK — kendi kartı / misafir"* (düzeltmesiz DÜŞÜYOR); **903 test yeşil**. Acil istisna DEĞİL → sonraki tren |
| (28 Eyl, taslak PR) | **"Arkadaşınla" rozeti davet kabulünden sonra "1"de takılı kalıyordu** — port yarısı | `ui/live/live_games_tab.dart` + `ui/setup/setup_screen.dart`: liste her başarılı yüklemede davet + sırası sende sayısını (`inviteBucket` + `myTurnCount`, rozet sorgusuyla AYNI fonksiyonlar) `onActionCount` ile Setup'a bildiriyor; liste ile rozet artık çelişemez. Öncesinde kabulden sonra liste tazeleniyor, rozet yalnızca Realtime olayını bekliyordu; olay kaçınca sekme değiştirmek düzeltmiyordu, uygulamayı yeniden açmak düzeltiyordu (kullanıcı bildirdi, canlıda ölçüldü: yeni oyunda sıra rakipteydi). Web yarısı AYRI PR, hemen merge. Kapı: `setup_screen_test.dart` → *"LİSTEYLE hizalanır"* (düzeltmesiz DÜŞÜYOR). Acil istisna DEĞİL → 5 Ekim treni |
| (29 Eyl, taslak PR) | **Skor kartında "Ekle" / "Kabul et" yazılı buton** — port yarısı | Sonraki tren. `ui/score/player_score_card_modal.dart`: eylem çağıran iki dal (ilişki yok, gelen istek) ikon yerine web `Pill` biçiminde hap ("EKLE" / "KABUL ET"); ✓ ve ⌛ ikon kaldı, ✓'ye dokunmak yine çıkarma onayı. Kullanıcı: *"o ikonlar çok anlaşılmıyor"*. Web yarısı #686 (canlıda). "Tüm oyuncular → skor kartı" kısmı portta YOK: o liste ROADMAP #41'in port yarısıyla gelecek. Kapı: `friends_test.dart` dört dal hap/ikon olarak yeniden çivilendi; **901 test yeşil** |
| (29 Eyl, taslak PR #687) | **Tüm Oyunlar → "Favoriler" sekmesinde küçük dolu kalp** — port yarısı | Sonraki tren. `ui/score/game_history_modal.dart` `_FilterTab`: `heart` bayrağı; seçili değilken kırmızı, seçiliyken beyaz (web ile aynı). Kullanıcı: *"oyunlardaki kalbin o işe yaradığı belli olsun"*. Kapı: `game_likes_test.dart` (sekme kalbi `kFavoritesTabHeartKey` ile satır kalbinden ayrılıyor + yeni test); **902 test yeşil** |
| (29 Eyl, taslak PR #687) | **Canlı oyun: hamle kabul edildikten sonra ekran Realtime'ı beklemeden kendini tazeliyor** — port yarısı | Sonraki tren. `ui/live/online_game_screen.dart` `_syncAfterSubmit`: üç gönderim dalında (oyna/pas/değiştir) `_moveIdTemizle()`'den sonra `_refresh()` BEKLENİYOR, `_busy` ancak sonra düşüyor. Kullanıcı web'de bildirdi: hamle sunucuya tek kez yazılmıştı (15:18:44), soket düşmüş olduğundan yankı gelmedi, OYNA etkin kaldı, ikinci basış gerçek "Sıra sende değil." aldı. Değiştir dalında swap modundan çıkış senkrondan ÖNCEYE alındı. Web yarısı ayrı PR. Kapı: `online_game_screen_test.dart` yeni regresyon (düzeltmesiz koşulda DÜŞTÜĞÜ doğrulandı); **903 test yeşil** |
| (29 Eyl, taslak PR #687) | **Skor kartları: ismin yanındaki rütbe mührü kalktı** + arkadaşlık hapı 26 px — port yarısı | Sonraki tren. `ui/score/score_card_modal.dart` + `player_score_card_modal.dart`: isim yanındaki 20px `RankSeal` çıktı, başlıktaki 34px mühür duruyor. Kullanıcı: *"zaten üstte var"*. Hap: görünen 26 px, dolgu 10 (web #690). Kapı: `score_card_test.dart` (20px mühür artık YOK); **903 test yeşil** |
| (29 Eyl, taslak PR) | **Avatar bazen hiç yüklenmiyor / yüklenirken boş gri daire** — port yarısı | ⚠ **Sonraki tren.** `ui/auth/k_avatar.dart`: yüklenirken boş gri daire yerine baş harf (`frameBuilder`); ilk hatada kalıcı baş harfe düşmek yerine BİR KEZ anında yeniden deneme (ikinci hata gerçek). `data/auth_service.dart` `uploadAvatar`: `cacheControl: '31536000'` (adres `?v=` ile sürümlü). Web yarısı #696. Sunucu temizdi (4 nesne, 68-123 KB, eksik yok). Kapı: `avatar_retry_test.dart` yeni vaka; **app 902 test yeşil**. Kalıcı disk önbelleği bilerek eklenmedi (yeni paket ister). Vaka: `docs/decisions/components-account.md` |
| (25 Eyl) | **Canlı oyunda sıra bandı kısaldı:** "Sıra: X — oynaması bekleniyor" → "Sıra: X bekleniyor" | ⚠ **1.1.1'e BİNMİYOR — sonraki sürüm** (1.1.1/723 incelemede; ⛔ Play'e 723 yüklenmeden MERGE ETME, `mobile-latest` ezilir): `ui/live/online_game_screen.dart` (yalnızca metin). Kullanıcı bildirdi: dar/kısa Android ekranında büyük yazıyla bant iki satıra sarıyor, raf altındaki buton şeridi ekranın altına itiliyordu. Web ikizi AYRI PR'da ve önden gitti (`OnlineGameScreen.tsx`, dal `claude/sira-bandi-kisa-web`). Tam çözüm değil — kalan alan seçenekleri (bant boyu, kısa ekranda sıkıştırma) karar bekliyor |
| (25 Eyl) | **Sohbet Kuralları onayı + Kullanım Koşulları §3/§5** — port yarısı + koşul metni | ⚠ **SÜRÜME BİNİYOR** (⛔ TASLAK PR, sürüm treni — kesimde merge): `ui/chat/chat_rules_modal.dart` (YENİ) · `util/chat_rules.dart` (YENİ) · `ui/chat/chat_modal.dart` (kapı) · `data/chat_api.dart` (iki uç) · `ui/live/online_game_screen.dart` (bağlantı) · `ui/auth/legal_modals.dart` (§3 yasak listesi + "sıfır tolerans", §5 mutlak muafiyet cümlesi yerine "sorumluluk gönderene ait; bildirilen içerik incelenir ve kaldırılır", Gizlilik'e onay kaydı satırı) + **küfür süzgecinin metin/port yarısı (#37)**: §5'te "denetlenmez" yerine otomatik süzgeç cümlesi, Gizlilik'e süzgeçlenen mesajın orijinalinin saklanması, `data/auth_service.dart` → `nicknameStatus` (`nickname_status` RPC'si; süzgece takılan ad "kullanımda" değil "kullanılamaz" — `auth_modal`/`account_settings_modal`, `signup_test` yeni vaka). ⚠ **Web `LegalContent.tsx` de BU PR'da** — `legal_text_test.dart` web tarihini okuduğu için ayrı gidemez. Web onay penceresi + `accept_chat_rules` migration'ı AYRI PR'da ve önce gitti (sunucu CANLIDA). Kapı: `chat_rules_parity_test.dart` + `chat_test.dart` (5 vaka). Kayıt: Parça 215 · `docs/decisions/chat-moderation.md` |
| (27 Eyl, taslak PR) | **Huni v2'nin mobil yarısı + "Cihaz" kartları uygulamayı da görsün (#40)** | ⚠ **5 Ekim treni** (kullanıcı: *"dahil edelim"*). `data/funnel_api.dart` (yeni): `funnel_events`e `land`/`visit`/`signup`/`game_start`/`game_finish`, kanal `app` (Play Install Referrer YOK — kullanıcı: *"önce kanalsız"*), eski cihaz `mevcut`. `data/device_info.dart` (yeni) + **`device_info_plus` paketi**: `device_visits`e girişli dahil günde bir satır + `guest_visits`in OS/model alanları. `bootstrap.dart` (sıra tuzağı: iz okuması `errorReporter`dan ÖNCE), `ui/app.dart`, `games_api.dart`, `auth_modal.dart`, `flags_store.dart`. Kapı: `funnel_events_parity_test.dart` (web + SQL okunur) + `source_stamp_test.dart`; **917 test yeşil**. Cihaz maddeleri `mobile/docs/testing-olcum.md` §33. Merge + mağaza sonrası: admin kartlarındaki "Web" etiketlerini kaldır (#658'in `PlatformTag`i), #40 ve Huni v2 satırlarını arşive taşı |
| (30 Eyl, taslak PR — #659'un ÜSTÜNE) | **Huni v2: Play Install Referrer → Android `land` kanalı** (Parça 218) | ⚠ **5 Ekim treni, #659'dan SONRA merge.** Kullanıcı: *"Referrer'ı 5 Ekim trenine ekle"*. **`play_install_referrer` paketi** + `data/install_referrer.dart` (yeni) + `funnel_api.dart` (`channelFromInstallReferrer`) + `bootstrap.dart`. Web rozetinin `?ref=` → Play `referrer=utm_source%3D…` zinciri uygulamada okunur; organik/bozuk → `app`, eski cihaz → `mevcut`. Kapı: `funnel_events_parity_test.dart` (web kalıbı okunur). Cihaz: `testing-olcum.md` §33 (mağazadan kurulum şart) |
| (1 Eki, taslak PR) | **Yarım kalan oyun hatırlatması — telefona kurulan TEK yerel bildirim (misafir dahil)** | ⚠ **#731 · 5 Ekim treni** (kullanıcı 1 Eki: önce *"sonraki trene taslak PR"*, aynı gün *"5 Ekim trenine ekle"*). Cihazda HİÇ denenmedi → kesim sonrası TestFlight/iç test turunda `mobile/TESTING.md` §34 önce koşulmalı. Yeni: `util/unfinished_reminder.dart` (saf: ayrılıştan ≥12 sa sonraki ilk 19:00 · oyun başına bir kez · izin) + `data/unfinished_game_reminder.dart` + native `kelimeki/hatirlatma` kanalı (`YarimOyunHatirlatmasi.kt` — `AlarmManager.setAndAllowWhileIdle`, yeni izin YOK · `AppDelegate.swift` — `UNTimeIntervalNotificationTrigger`) + manifestte `YarimOyunAlicisi`. Kancalar: `SetupScreen._openGame` (oyun ekranında `onHide` + logoyla çıkışta izin kartı → kur; oyun bitince iptal), `_HomeGate` (gerçekten gizlenip dönünce iptal). İzin kartı misafire de çıkıyor, sayacı Canlı kartıyla ORTAK. Gerekçe: Meta kalite okuması, ertesi gün dönüş ~%11 (`product-backlog.md` → "Ertelenenler" #1). Kapı: `unfinished_reminder_test.dart` + `unfinished_reminder_parity_test.dart` (Dart↔Kotlin↔Swift adları); app **927 test yeşil**. Cihaz maddesi `mobile/TESTING.md` §34 |
| (1 Eki, taslak PR) | **"Kelimenin üzerine tıklarsan anlamı gelir" balonu: karşılıklı 6. hamleden sonra (toplam 12) + ilk 3 satırda ALTA** — web + port AYNI PR | 1.1.2 cihaz turunda (iPhone) balon tahtanın üstünde kesik çıktı. `util/onboarding.dart` (`onboardingHintMinMoves` 3→12, `onboardingHintAltRows`, `onboardingHintYon`) + `ui/game/game_screen.dart`; web `utils/onboarding.ts` + `App.tsx`. Parite testi web kaynağını okuduğundan iki yarı ayrılamaz. Kapı: `verify-tutorial-script` + `tutorial_parity_test` + `tutorial_script_test`; app **1.020 test yeşil** |
| (1 Eki) | **Setup sadeleşti — misafir giriş uyarısı YOK · misafire her zaman / girişliye ilk oyunda Kolay (web+port) · misafir logo altı paragrafı YOK · 4. koltuk YZ onayı YOK** (ROADMAP #41 karar 4, 7, 2'nin parçası, 12'nin parçası) | Kullanıcı 1.1.2 turunda: *"insanların bir an evvel oyun başlatmasını istiyoruz"* → kontrol grubu iptal, 1.1.2'ye. `ui/setup/setup_screen.dart` (`_handleStart`, `_chosenLevel`/`_level`, `_ilkOyunMu`, seviye OYUNU BAŞLAT anında sabit) + `util/ai_level.dart` (`defaultAiLevel`) + `ui/live/live_game_create_form.dart`. Testler güncellendi; app **1.020 yeşil**. Karar kaydı `docs/decisions/onboarding.md` → "Kontrol grubu İPTAL" |
| (1 Eki) | **Tek standart Setup ekranı — port yarısı** (ROADMAP #41 karar 2 + 13; Parça 219) | **1.1.2** (kullanıcı 1 Eki: *"herşeyi 1.1.2'ye koyup gönderelim"*). `ui/setup/setup_screen.dart`: "KİME KARŞI" · "YAPAY ZEKA" · "N KİŞİ"; "OYUNCULAR" koltuk listesi yerine tek satır özet; turuncu OYUNU BAŞLAT akışta, zorluğun altında (altta yapışık çubuk KALKTI — 375 pt kapısı değiştirilmeden geçiyor); girişli listede "YENİ OYUN BAŞLAT". App **1.019 yeşil** |
| (1 Eki) | **Arkadaşınla ekranları — port yarısı: girişsiz alt pencere + "YENİ OYUN BAŞLAT"** (ROADMAP #41 karar 9 + 10; Parça 220) | **1.1.2.** `ui/live/guest_live_sheet.dart` (YENİ): misafir "Arkadaşınla"yı seçince alttan "Arkadaşınla oynamak için giriş yap" — ÜYE OL · GİRİŞ YAP · YAPAY ZEKAYLA DEVAM ET; kapatmak Yapay Zeka'ya döndürür, giriş penceresinden vazgeçince geri gelir. `live_games_tab.dart`: "+ YENİ CANLI OYUN AÇ" → "YENİ OYUN BAŞLAT" (52/16, listenin üstünde). `showLoginModal(startInSignup:)`. Metinler web'den testle okunuyor |
| (1 Eki) | **Canlı oyun formu — port yarısı: koltuk kartları, doğrudan davet paylaşımı, "Tüm oyuncular", "Hızlı seç"** (ROADMAP #41 karar 11, 12, 15-21; Parça 221) | **1.1.2.** `ui/live/live_game_create_form.dart` yeniden yazıldı (web #663-#666): oyuncu renginde koltuk kartları + numara filigranı, 4 kişide 2 arkadaşla 3. koltuk "Yapay Zeka", boş koltuk listeye kaydırır; DAVET GÖNDER/VAZGEÇ koltukların altında; "+ ARKADAŞINI DAVET ET" doğrudan paylaşım; her zaman görünen kaydırma çubuğu; "Tüm oyuncular →" (EKLE · İSTEK GİTTİ · KABUL ET, skor kartı); "Sık oynadıkların / Hızlı seç" (RPC `my_frequent_opponents`); "Davetin gönderildi". YENİ: `ui/friends/k_pill.dart`, `ui/friends/player_directory.dart` (Port 4 de kullanacak). Metinler web'den testle okunuyor |
| (1 Eki) | **Arkadaşlar penceresi TEK EKRAN — port yarısı + OYNA** (ROADMAP #41 karar 22-24; Parça 222) | **1.1.2.** `ui/friends/friends_modal.dart` yeniden yazıldı (web #665): sekme yok; turuncu "+ ARKADAŞINI DAVET ET" → gelen istek kartları (REDDET/KABUL ET, onaysız) → gönderdiğin istekler (GERİ AL, RPC `list_outgoing_friend_requests`) → "ARKADAŞLARIN · N" / "Tüm oyuncular →" → arama → satır (rütbe, "3 haftadır", OYNA, ⋯). Yalnızca "Arkadaşlıktan çıkar" onay sorar. OYNA / ⋯ "2-4 kişilik oyun kur" → pencere kapanır, oyun ekranı açıksa Setup'a dönülür, Canlı formu o arkadaş seçili açılır (YENİ `util/live_game_request.dart`). YENİ `util/friend_since.dart`. Moderasyon kısayolu ⋯ menüsünde |
| (1 Eki) | **Tanıtım: açılış penceresi YOK + yeni kapanış penceresi** (ROADMAP #41 karar 5 + 6; Parça 223) — web + port AYNI PR | **1.1.2.** "Kelimeki Tanıtım Turu / Devam" penceresi kalktı, 1. sahne doğrudan. Kapanış: onay mührü + "TANITIM TAMAM · 4/4", "Hazırsın!", SEN/RAKİP skor kutuları, gri şeritte "SIRADAKİ: YAPAY ZEKA · KOLAY · 2 KİŞİ" (Setup seçimi; tekrar turunda yok), turuncu düğme. Web `TutorialGame.tsx` + `tutorialScript.ts` ↔ `tutorial_game.dart` (`_BitisKarti`) + `tutorial_script.dart`; `tutorial_parity_test` + Playwright tanıtım testleri |
| (1 Eki) | **İlk açılış ekranı (`IntroScreen`) TEK EKRAN — web'in yeni ilk ekranı** (ROADMAP #41 karar 14; Parça 224) | **1.1.2.** `ui/intro/intro_screen.dart` yeniden yazıldı, `ui/intro/bolge_kesiti.dart` (YENİ, web `BolgeKesiti.tsx`); beş slayt + DEVAM kalktı. Cihaz: `mobile/TESTING.md` §0.4 |
| (1 Eki) | **1.1.2 cihaz turu bulguları: Setup'ta "Tanıtım" linki YOK · skor kartında "2/4 KİŞİ" ("Oyunculu" değil) · k-lig başlığında SIRA↔OYUNCU boşluğu** (Parça 225) | **1.1.2.** `setup_screen.dart`, `stats_api.dart`, `score_card_modal`/`player_score_card_modal`/`game_history_modal`, `leaderboard_modal.dart`; yeni `score_labels_parity_test.dart` |
| (1 Eki) | **Eğitim balonu SIRASI — menü · anlam · zoom · hamleler · torba · mesaj, birer kez, 2. turdan sonra 4'er tur arayla; zoom artık açılışta çıkmıyor** (Parça 226) — web + port AYNI PR | **1.1.2.** `util/onboarding.dart`, `storage/flags_store.dart`, YENİ `ui/game/onboarding_hints.dart` + `ui/game/hint_bubble.dart`, `game_header.dart`, `board_widget.dart`, iki oyun ekranı. Cihaz: `mobile/TESTING.md` §1.9.1 |
| (1 Eki) | **Yatay iPad'de alt düğmeler ~10 pt taşıyordu → oyun başlığı web geometrisine indi** (kartın üstü 88 → 62, web 63; "← Geri" yine logonun altına taşan etiket, dokunma alanı satırın tam boyu) (Parça 227) | **1.1.2.** `ui/game/game_header.dart`, `ui/tap_target.dart` (`TapTargetScope`), `board_fit.dart` yorumu; testler `board_fit_test`, `online_game_screen_test`, `game_header_test`, `layout_parity_test`. Cihaz: Geri/logo/avatar/skor kutusu dokunuşları yeniden denenmeli |


## Sekizinci taşıma — 1.1.3 treni (11 Ekim 2026)

> 1.1.3 (875) iki mağazada yayında: Play 11 Eki 16:06 TSİ, App Store aynı gün
> (kullanıcı: *"Just released ios 1.1.3"*; tam saat ASC'den okunmadı). ROADMAP'in
> "1.1.3 treni" bölümündeki içerik tablosu ve Rastgele Oyuncu TestFlight notu
> aşağıda, DEĞİŞTİRİLMEDEN. ROADMAP'te kalanlar: dal temizliği paragrafı
> (tutulan 5 dal) ve "üç açık karar" altbaşlığı (A hâlâ açık).

### 1.1.3 treni — içerik tablosu ve kesim kaydı

✅ 11 Ekim: kesim 12'den bugüne alındı (kullanıcı), 15 PR tek squash'ta + web Vercel'de (`9591736`). ✅ iPad TestFlight turu temiz (build 875) → ✅ ASC'ye gönderildi (11 Eki 12:31 UTC, `Waiting for Review`). ✅ Play Production'a gönderildi (#23, 15:41 TSİ, `In review`). ⬜ **Sıradaki:** iki mağazada onay → iOS `Release This Version`. Aşağıdaki satırlar mağazada yayına girince `roadmap-arsiv.md`'ye taşınır. (Eski başlık: taslak PR'lar.)

⚠ **Kesimde sürüm numarası da 1.1.3'e çıkmalı** (`pubspec.yaml` + `config/env.dart`,
`app_version_parity_test`) — 1.1.2 App Store'da onaylanınca o trene yeni
build girmez (`90186`/`90062`, `surumler.md` → "Neden 1.1.1 — tur sırasında
ÖLÇÜLDÜ").

| Taslak PR | Ne | Dokunduğu yer |
|---|---|---|
| #756 (2 Eki) | **Tanıtımın vergi penceresi: "Rakip kullanıcısına" → "rakibine"** — port yarısı (web #755 ile hemen yayında) | `ui/tutorial/tutorial_game.dart` (tek metin; gerçek oyunun `invasion_confirm.dart`ı DEĞİŞMEDİ). Kayıt: `docs/decisions/onboarding.md` |
| #757 (2 Eki) | **"Bildirimler kapalı" kartı** — yarım oyun çıkışında izin ayarlardan kapalıysa (Android `permanentlyDenied` · iOS `denied`) "AYARLARI AÇ"; ayarlardan dönüşte hatırlatma kurulur | `util/unfinished_reminder.dart` (`yarimOyunKartiSec`) · `data/unfinished_game_reminder.dart` · `ui/push/push_permission_flow.dart` · `setup_screen.dart` · `MainActivity.kt` + `AppDelegate.swift` (`bildirimAyarlariniAc`). Parça 228 · cihaz: `mobile/TESTING.md` §34 |
| #760 (2 Eki) | **Tanıtım kapısı: cihazda gerçek oyun başlayınca "görüldü"** — üye olarak oynayıp çıkış yapan cihaz misafirken tanıtıma düşmesin (web #759 ile hemen yayında) | `setup_screen.dart` (`_startNewGame`) · `live/open_online_game.dart`. Parça 229 · cihaz: `mobile/TESTING.md` §1.9 · kayıt `docs/decisions/onboarding.md` |
| #765 (2 Eki) | **Canlı oyun formu: 1. koltuk SEN, 4 kişide 2×2, numaralar hizalı, isim numaraya binmez** (web #764 ile hemen yayında) — #762'nin (koltuk numarası iPhone'da alta yapışıktı, taban çizgisi kuralı) üstüne kurulu, #762 buna katılıp kapandı | `ui/live/live_game_create_form.dart`. Parça 230 + 231 · cihaz: `mobile/TESTING.md` → "Canlı oyun formu" · kayıt `docs/decisions/onboarding.md` |
| #772 (2 Eki) | **Setup'ın oyuncu sayısı satırı: "2 kişilik oyunda yapay zekaya karşı oynarsın." / "4 kişilik oyunda 3 yapay zekaya karşı oynarsın."** (kullanıcı isteği; web yarısı hemen yayında) | `ui/setup/setup_screen.dart` (tek metin) + `setup_screen_test` / `setup_cloud_test` beklentileri |
| #774 (2 Eki) | **"Tüm oyuncular →" / "← Arkadaşlar" bağlantıları başlıkla aynı tipografide, mavi + kalın** (kullanıcı isteği; web yarısı #775 ile hemen yayında) | `ui/live/live_game_create_form.dart` (`_LinkButton`) + `ui/friends/friends_modal.dart`; `trUpper` ile büyük harf, sabitler web'le birebir |
| #795 (2 Eki) | **k-lig: Puan Ligi / Beyin Ligi sekmeleri** — port yarısı (web + sunucu #794 ile hemen yayında). Beyin Ligi: puansız, OHP'ye göre, ≥5 oyun | `ui/score/leaderboard_modal.dart` · yeni `ui/score/beyin_ligi_list.dart` + `util/beyin_ligi.dart` · `data/stats_api.dart`. Parça 233 · cihaz: `mobile/docs/testing-klig.md` → "13.x Beyin Ligi" · **+ düzeltme:** "SENİN SIRAN" satırı küçük ekranda pencerenin altında kesiliyordu (1.1.2'de de var; `KModal.fillBody`, `test/leaderboard_layout_test.dart`) · **+ Puan Ligi alt notu** *"YZ'ye karşı oynanan oyunlar da sayılır."* (web #797 ikizi, `kPuanLigiNote`, parite `test/beyin_ligi_test.dart`) · kayıt `docs/decisions/league-system.md` |
| #779 (2 Eki) | **Kayıt formu: ad/soyad isteğe bağlı, zorunlular üstte + Gizlilik "Ad ve soyad (isteğe bağlı)"** (kullanıcı isteği; web formu hemen yayında) | `ui/auth/auth_modal.dart` · `account_settings_modal.dart` · `legal_modals.dart` + web `src/legal/LegalContent.tsx` (Gizlilik tarihi 12 Ekim 2026 — `legal_text_test` web↔port tarih eşliği yüzünden İKİSİ BU PR'da). Cihaz: `TESTING.md` → "Ad/soyad İSTEĞE BAĞLI" |
| #789 (2 Eki) | **Bölüm başlıkları + form etiketleri KALIN** ("yazılar silik" geri bildirimi; web #788 + #790 ikizi) — SpaceMono 700 | `setup_screen` · `live_games_tab` · `recent_games_section` · `live_game_create_form` · `score_stats_section` · `friends_modal` · `help_modal` · `legal_modals` · `delete_account_modal` · `leaderboard_modal` · `auth_modal` · `account_settings_modal` (yalnızca `fontWeight: w700`) |
| #791 (2 Eki) | **Android ikonu: adaptive ön katman İKİ KEZ küçülmesin** (Samsung'da ikon ortada küçük, etrafı beyazdı) — `adaptive_icon_foreground_inset: 0` | `pubspec.yaml` + üretilmiş `mipmap-anydpi-v26/ic_launcher.xml` (`16%`→`0%`). Parça 232 · cihaz: `mobile/TESTING.md` ikon maddesi; yalnızca mağaza paketinde görülür |
| #795 (2 Eki) | **k-lig: Puan Ligi / Beyin Ligi sekmeleri** (web #794 ikizi) + **"SENİN SIRAN" satırı kesiliyordu** düzeltmesi (`KModal` `fillBody`; mağazadaki 1.1.2'de de var) | `util/beyin_ligi.dart` · `ui/score/beyin_ligi_list.dart` · `leaderboard_modal.dart` · `stats_api.dart` · `KModal`. Cihaz: `mobile/docs/testing-klig.md` → "13.x Beyin Ligi sekmesi" |
| (11 Eki, 1.1.3 TestFlight) | **Koltuk numarası alt yarıdan kırpılıyordu** (iPad, kullanıcı): `Text.overflow` varsayılanı `clip` rakamı paragraf kutusuna kesiyordu → `visible` | `ui/live/live_game_create_form.dart` + `test/live_games_test.dart`. Parça 239 · **+ yeni arkadaşlık isteği rozeti** menü açılışında/öne dönüşte tazelenir (web `UserMenu.tsx` ikizi aynı PR'da; Realtime YOK, bilinçli) · **+ avatar etrafında gri halka** (iPad, menü kapanınca; odak/hover şeffaf — cihazda doğrulanacak) · 1.1.3'ün ASC gönderiminden ÖNCE gitmeli |
| #815 (5 Eki) | **12 Ekim treni (11 Ekim kararı: 19'dan öne alındı, `main` parite kırmızısını kapatmak için) — Engelle port ikizi** (taslak): istek/davet kartında Engelle, Engellediklerim, ⋯ menüsü, sohbet terimi, Puan Ligi alt notu + parite-kilitli 4 metin (hukuki tarih **12 Ekim** — #779'la aynı satırlar, aynı değer; ikisi birlikte denendi: çakışma YOK, tam takım 1057 yeşil) | `ui/friends/*` · `live_games_tab.dart` · `chat_settings_modal.dart` · `chat_api.dart` · `legal_modals.dart` · `leaderboard_modal.dart`. Parça 236 · cihaz: `mobile/docs/testing-arkadaslar-canli.md` → "Engelle / Engellediklerim" · kayıt `docs/decisions/live-game.md` |
| (11 Eki) | **Oyun geçmişi: beraberlikte "ben" satırı** — `rank - 1` yerine aynı puanlı insan satırları arasında güncel takma adla eşleşme (web ikizi #828 hemen yayında; Canlı beraberlikte 2. koltuk rakibinin adını/puanını görüyor, "Tekrar Oyna" kendini davet ediyordu) | `ui/score/game_history_modal.dart` (`_findMeIndex`) + `test/game_history_find_me_test.dart`. Parça 235 |
| (11 Eki) | **Oyun sonu modalı yeni oyunda "BERABERE" diye açılıyordu** (Asnmzr raporu): TEKRAR OYNA'ya yavaş ağda basınca eski oyunun modalı CANLI state ile açılıyordu — biten durum artık donduruluyor, yeni oyun başladıysa modal açılmıyor | `ui/game/game_screen.dart` (modal bloğu) + `test/game_over_stale_modal_test.dart`. Parça 234 |
| #805 (4 Eki) | **Rastgele Oyuncu + oyun sonu arkadaş önerisi + Detaylı Kurallar "Rastgele Oyun"** — port yarısı; **web #804 ile BİRLİKTE 12 Ekim'de merge** (kullanıcı kararı 4 Eki: web tek başına işe yaramaz, bayrak yok). Merge sırası: #804 → #805 (base main'e çevrilir) | `ui/live/*` (şerit, kurulum formu, kartlar, oyun sonu önerisi) · `util/random_games.dart` · `util/friend_suggest.dart` · `ui/game/help_modal.dart` · `storage/flags_store.dart`. Çakışma beklenir: #765/#774/#779 (`live_game_create_form.dart`, `legal_modals.dart`); Gizlilik tarihi #779'da 12 Ekim — #804/#805'in 4 Ekim'i ona uydurulur (web+Dart birlikte). Cihaz: `docs/testing-rastgele.md` + `mobile/TESTING.md` |

### Rastgele Oyuncu (#804/#805) — TestFlight'a alınma notu

Web (#804) iki hesapla elle test edildi (`docs/testing-rastgele.md`, bulgular `random-opponent.md`). Kullanıcı: *"Herşeyi gönder, TestFlight'da test yaparım sonra."* → #804 + #805, #826 tren dalına birleştirildi (tek merge: web Vercel'e + mobil TestFlight'a aynı anda). Port yarısı CİHAZDA denenmedi — TestFlight turu bekliyor; port tarafında ayrıca web testinde bulunan iki değişiklik yansıtıldı: davet kartında açık koltuk "Rastgele oyuncu" + sağda kırmızı "Bekliyor", şerit yoklaması 30 sn.

### Tren tablosunun artık satırları (#789 · #791 · #805 ikinci biçimi)

| #789 (2 Eki) | **Bölüm başlıkları kalın** — port yarısı (web #788; kullanıcı: *"yazılar silik ve okunaksız"*) | `fontWeight: w700`: `setup_screen` · `live_games_tab` · `recent_games_section` · `live_game_create_form` · `score_stats_section` · `friends_modal` · `help_modal` (×2) · `legal_modals` · `delete_account_modal` · `leaderboard_modal` (sütun başlıkları). **+ Form etiketleri** (aynı gün ikinci tur, web eşi ayrı PR): `auth_modal` · `account_settings_modal` (`_labeled`) · `delete_account_modal` (onay etiketi). Ara yazılar dışarıda. App **1.037 test yeşil** |
| #791 (2 Eki) | **Android ikonu küçük ve etrafı beyazdı** — adaptive ön katman iki kez küçülüyordu (üretici %66 + `flutter_launcher_icons` varsayılan inset %16) | `pubspec.yaml` (`adaptive_icon_foreground_inset: 0`) + üretilmiş `mipmap-anydpi-v26/ic_launcher.xml`. Parça 232 · iOS etkilenmez |
| #805 (4 Eki, `claude/random-opponent-port`) | **Rastgele Oyuncu (#45) port ikizi** — açık ilan: kurulum formunda "?" avatarlı satır + esnek kadro, Devam Edenler'de yatay KARE ilan şeridi (30 sn yoklama; 3 tam + 4.'nün ~1/4'ü) + "Bekliyor n/N" satırları, **rastgele kökenli aktif oyun kartı (açık mavi + "RASTGELE" etiketi)**, açık koltuk "Yapay Zeka" DEĞİL, kova kuralı. Sunucu RPC'leri canlıda; web yarısı #804. ⚠ **Yasal metin + "Son güncelleme: 4 Ekim 2026" web+port BİRLİKTE** (`legal_text_test`); #779 da aynı tarihi 12 Ekim'e çekiyor — ikisi birleşirken tek tarih seçilmeli. ⚠ `live_game_create_form.dart`i #765/#774/#779 de değiştiriyor → merge sırası/çakışma. | `data/online_games_api.dart` (`OnlineSlot` açık koltuk + `isHuman`, ilan modelleri/RPC'leri) · `util/random_games.dart` · `ui/live/random_games_strip.dart` · `live_games_tab.dart` · `live_game_create_form.dart` · `ui/open_seat_avatar.dart` · `player_avatar_row.dart` · `auth/legal_modals.dart` + web `src/legal/LegalContent.tsx` (yalnız tarih). Testler: `random_games_test.dart` · `random_games_ui_test.dart`. Cihaz: `mobile/TESTING.md` → "Rastgele Oyuncu" (`docs/testing-rastgele.md`) |


## Dokuzuncu taşıma — 1.1.3/1.1.4 trenleri + "Değiştir → BERABERE" hatası (16 Kasım 2026)

`ROADMAP.md` uyarı bandındaydı (136 KB / 120 KB). Taşınanlar, başlıkları ve satırları DEĞİŞTİRİLMEDEN aşağıda: **✅ ÇÖZÜLDÜ (11 Ekim) — oyun başlarken Değiştir'e basınca BERABERE** (kök neden UI, PR #830); **1.1.3 treni** (11 Ekim'de iki mağazada; içerik tablosu 8. taşımada gelmişti, burada artık kalan kapanış/dal temizliği kaydı); **1.1.4 treni** ve **Rastgele Oyuncu (#804/#805) — üç açık karar KAPANDI** (1.1.4 (933): Play 23 Eki, App Store 24 Eki; Rastgele Oyuncu şerit/balon TestFlight turu 933'te görüldü). Kapanış ölçütü: `mobile/docs/surumler.md` sürüm satırları. **Bilerek taşınmayanlar:** "Sıradaki sürüme binecekler" (1.1.5/1.1.6 satırları içinde — hangi satırın mağazada olduğu ayrı okuma ister) ve "Faz planı" (29 Ağustos; açık madde taşıyıp taşımadığı okunmadı).

## ✅ ÇÖZÜLDÜ (11 Ekim 2026, taslak PR #830 — 12 Ekim trenine biner) — Asnmzr raporu: "oyun başlarken Değiştir'e basınca BERABERE"

**KÖK NEDEN BULUNDU (11 Ekim):** motor değil UI. Oyun sonu modalı, girişli kullanıcıda AĞ isteği olan `_ilkKutlama` beklendikten sonra CANLI `state` ile açılıyordu; istek yavaşken kullanıcı TEKRAR OYNA'ya basarsa modal yeni oyunun (0-0, dolu raflar) durumuyla "BERABERE" diye açılıyordu. Yeniden üretildi (`game_over_stale_modal_test.dart`, düzeltmesiz kodda düşüyor). Düzeltme: biten durum donduruluyor + yeni oyun başladıysa modal açılmıyor (#830). Aşağıdaki kayıt TARİHÇE; PR merge edilince bu madde `docs/decisions/roadmap-arsiv.md`'ye taşınır.

Android ekran görüntüsü (Zor, 2 kişi): 0-0, "Toplam hamle 0", KALAN -20/-19, k-lig +4/+4 BERABERE; arkada hâlâ `DEĞİŞTİR (6)` düğmesi (devre dışı) yani **oyun takas modu AÇIKKEN bitmiş**. Ölçüm (10 Eki): TS motoru (`gameReducer`) ve Dart motoru (`GameEngine`) ayrı ayrı 300'er oyun — insan başta 6 taş değiştirir, YZ oynar, bir kez daha — **0/300 bitiş** (YZ 2. tur dahil ilk turunda ~%2,3 raf değiştirir; oyunun bitmesi için art arda 4 puansız tur gerekir, `activePlayerCount × MAX_PASS_ROUNDS`). Yani raporlanan sonuç bu motor yolundan çıkmıyor. İpucu: `CONFIRM_SWAP` çıkışında `swapMode=false` yazıyor; takas modu açık kalan bitiş yalnızca `AI_PLAY` (satır ~585/803) ya da teslim dalından geçer → insan takas modundayken YZ turu bitirmiş olabilir. Aday: mağazadaki 1.1.2 (831) ile `main` farkı, ya da kayıttan devam edilmiş oyun (`consecutivePasses` taşınıyor mu). **EK (10 Ekim, kullanıcı): modalı kapatınca OYUN DEVAM ETMİŞ.** Bu, `isGameOver`un gerçekten true olmadığını/geri döndüğünü gösterir; reducer'da `isGameOver`u false'a çeviren tek yol `START` ve `controller.restore` (kayıttan devam: `setup_screen.dart` `_resumeSavedGame`/`_resumeCloudSave`). Ayrıca `game_screen.dart` modalı `_ilkKutlama(state)` ASYNC beklemesinden sonra, o ANKİ `state` kopyasıyla açıyor — modal bayat bir anlık görüntüyü gösterebilir. Önce şu ikisi ayrıştırılmalı: (a) oyun "Devam eden oyun"dan mı açıldı, (b) modal açıkken YZ/başka işlem state'i değiştirdi mi. **EK 2 (11 Ekim, kullanıcı cevabı):** oyun "TEKRAR OYNA" ile (rövanş, `_handleRematch`) yeni başlamış, yarım oyun YOKMUŞ; ilk eli uygun olmadığı için Değiştir'e basmış, **YZ'nin hamlesinden ÖNCE modal çıkmış** ve oyun devam etmiş. Yeniden üretim denemeleri (hepsi temiz): TS motoru 300 oyun · Dart motoru 300 oyun · **GameScreen widget testi** (Zor, teslimle biten oyun → modal kapat → TEKRAR OYNA onayı → Değiştir 6 taş → onay → YZ turu): modal ÇIKMADI, `consecutivePasses` 0→1→0, YZ kelime oynadı. Canlı DB (11 Eki): son 2 günde Android'de bu olaya uyan bitmiş oyun kaydı YOK (`games`/`game_finishes` — yalnızca 9 Eki 13:32'deki teslim) → oyun gerçekten bitmemiş, modal SAHTE/bayat olabilir. Elenen: oyun içinde `isGameOver`u true yapabilen tek yollar Pas/Değiştir/YZ (4 puansız tur gerekir); false'a çeviren tek yollar `START`/`restore`. Kalan şüpheli: `game_screen.dart` modal bloğu (`_gameOverShown` + `_ilkKutlama` async beklemesi + modalın o anki `state`i alması) ve rövanş sonrası `setState(_gameOverShown=false)` sırası. Aday savunma (YAPILMADI, kullanıcı onayı bekliyor, mobil → 12 Ekim taslak PR): modalı açmadan hemen önce `controller.state.isGameOver`u yeniden doğrula. **Bekleyen:** kullanıcıdan Setup teşhis satırı (`Derleme …`), kaç kez Değiştir'e bastığı, oyunun yeni mi kayıttan mı olduğu. Bilinen sonuç: 4 puansız tur (pas/takas, ikisi de) oyunu bitirir — kural gereği, hata değil; sorun beraberliğin 0 hamleyle gelmesi olabilir (ürün kararı: hiç kelime oynanmadan bitişte uyarı/k-lig ödülü).


## 1.1.3 treni — ✅ İKİ MAĞAZADA YAYINDA (11 Ekim 2026) → ARŞİVDE

✅ **KAPANDI 11 Ekim 2026:** 1.1.3 (875) Play'de 16:06 TSİ'de, App Store'da kullanıcının "Release This Version"ına basmasıyla yayında (kullanıcı: *"Just released ios 1.1.3"*). İçerik tablosu (15 PR + düzeltme turu), kesim kaydı ve Rastgele Oyuncu TestFlight notu aynen `docs/decisions/roadmap-arsiv.md` → "Sekizinci taşıma"da. Sürüm/gönderim kaydı: `mobile/docs/surumler.md` → "1.1.3", `gonderimler-ios.csv` #16.

✅ 11 Ekim: **dal temizliği** (workflow `Dal temizliği`, ajan tetikledi, kullanıcı onayladı). 16 `claude/*` dalı silindi; ölçüt commit sayısı değil, her commit'in eklediği satırların `main`'deki dosyada durması (≥%91, kalanı yalnız ROADMAP satırı). Geri yükleme için son SHA'lar: `kayit-113-play-yayinda`, `meta-teaser-ilk-okuma`, `roadmap-mau-hedefi` (#836 ile `main`'de) · `android-adaptive-icon-inset` `0631d11` · `beyin-ligi-port` `f0f3690` · `bildirim-ayarlari-karti` `7ec1eb8` · `engelle-port-ikizi` `b8b46a4` · `gecmis-beraberlik-ben-port` `afb3f8c` · `kayit-formu-port` `5499db4` · `oyun-sonu-modal-bayat` `90a656d` · `shorts-videolar` `1c0e31a` · `tanitim-kapisi-cihaz-port` `d910107` · `setup-oyuncu-metni-port` `18e0ee4` · `tum-oyuncular-link-port` `ad781ca` · `vercel-build-page-visibility-2dakrv` `898f2fa` · `vergi-metni-rakibine-port` `b9541a8`. **Bilerek TUTULAN 5 dal:** `koltuk-1-sen-port` (`live_game_create_form.dart` farkı bakılmadı), `random-opponent-port` + `team-league-phase-0-motor-pab2ye` (%84 / %71 — gerçek iş olabilir), `roadmap-b-rutbe-iptal` (#816) ve `yarim-oyun-izin-olaylari` (#837). Not: `kayit-toplu-11-eki` uzakta hiç yoktu.

**1.1.4'e binecekler (kendi PR'ı dahil):** "Tekrar Oyna" engelli rakip kuralı (S1) + arkadaş olmayan rakip → rastgele koltuk (S2), port yarısı (13 Ekim, Parça 243): `util/rematch_slots.dart`, `ui/chat_scope.dart`, `ui/friends_scope.dart`, iki yüzey (`online_game_screen.dart`, `game_history_modal.dart`), `ChatRepo.rematchBlockedNames`, `FriendsRepo.rematchFriends`; web yarısı ayrı PR'da hemen gider. Mobil derlemeyi tetikler.

⚠ **Kesimde sürüm numarası da yükselmeli** (`pubspec.yaml` + `config/env.dart`, `app_version_parity_test`): sıradaki sürüm **1.1.4** (kesim 19 Ekim). Mağazada onaylanmış bir sürüme yeni build girmez (`90186`/`90062`, `surumler.md` → "Neden 1.1.1 — tur sırasında ÖLÇÜLDÜ").

## 1.1.4 treni — kesim 19 Ekim 2026 (taslak PR'lar)

| PR | İş | Not |
|---|---|---|
| (bu PR) `claude/yarim-oyun-hatirlatma-kok` | Yarım oyun hatırlatması: "hatırlatıldı" işareti yalnızca platform GÖSTERDİYSE; eski işaretler sıfırlanır (`_v2`); Setup teşhis satırında `hatırlatma 13.10 19:00` / `KURULAMADI` | Parça 241. Cihaz testi: `mobile/TESTING.md` §34 |

**1.1.4'e binecekler (19 Ekim kesimi; kendi PR'ı dahil):** sözlük paketi (13 Ekim: efes, fuleli, tartolet, pa, regl, kufi) — mobil yarısı `words_tr.txt` + `meanings.db` + `reducer_ai2_zor.json` golden'ı, taslak PR. Sunucu + web yarısı ayrı PR'da hemen gider; o zamana kadar app'te bu 6 kelime geçersiz.

**1.1.4'e biner (16 Ekim 2026, taslak PR, web yarısı `main`e hemen gider):** k-lig "senin sıran" sabit satırı artık "görünür alanda mı" ölçer, "yüklü mü" değil (Parça 245: `own_row_pin.dart`, iki liste). Kullanıcı bildirdi: Beyin Ligi'nde 10. sıradaydı, satır yüklü ama görünmüyordu. Web ikizi `claude/klig-benim-siram-gorunur` (`verify-own-row-pin`).

### Rastgele Oyuncu (#804/#805) — üç açık karar KAPANDI (4 Ekim 2026, kullanıcı)

Kod YOK; karar kaydı. #804/#805 olduğu gibi **12 Ekim**'de çıkar (kesim riski
alınmaz); A/B/C ayrı küçük PR'larla `origin/main`'den yeni dallarda yapılır,
mobil dosya taşıyorsa taslak olarak **19 Ekim trenine** biner (C hariç: sunucu yarısı canlıda). Tasarım:
`docs/decisions/random-opponent.md` (#804'te).

⚠ **10 Ekim 2026 (kullanıcı): #804 iki hesapla test EDİLECEK** (`docs/testing-rastgele.md`); 12 Ekim kesimine yetişmezse **1-2 gün kayar, sorun değil** — #804/#805 testten sonra, diğer 1.1.3 işleriyle aynı sürümde çıkar (kesim günü sabit, bu iki PR için bekleme payı). Sürüm numarası 1.1.3 kalır.

- **A. Yabancıyla biten oyunda "Tekrar Oyna": gösterilsin — ama yalnızca TÜM
  rakipler arkadaşsa.** Sunucu rövanşta "Yalnızca arkadaşlarını davet
  edebilirsin" der; arkadaş olmayana düğme gösterilmez, oyun sonu arkadaş
  önerisi (zaten var) bu yolu açar. Açık nokta: kısmen arkadaş kadroda
  (ör. 4 kişide 1 yabancı) düğme gizli mi, yabancısız mı kurulsun — uygularken
  karar ver, `rematchSlots` ↔ `rematch_slots.dart` + `verify-rematch-slots`.
- **B. Rütbe mührü kartlarda OLSUN — ❌ VAZGEÇİLDİ (5 Ekim 2026, kullanıcı: *"Bu kutuya mühür koymayalım, yer yok."*).** Şerit kutusu kare ve eni en çok 7rem; ad zaten kırpılıyor. Bekleyen oyun satırında mühür zaten vardı (`ParticipantRow`, `LiveGamesTab.tsx`), yapılacak iş kalmadı. Devam Edenler avatar şeridine (`PlayerAvatarRow`, adsız) mühür de konmayacak. Yeniden açılırsa önce kutunun düzeni değişmeli.
- **E. Davet kuralları: engel + çift başına sınır + arkadaşlık yolu — ✅ SUNUCU CANLIDA (4 Ekim 2026, kullanıcı kararı).** Engel (sessize alma YA DA şikayet) oyun davetini, arkadaşlık isteğini ve arkadaş davet linkini kapatır ("<ad> kullanıcısı sizi engelledi."); aynı kişiye 1 adet 2 kişilik + 1 adet 4 kişilik bekleyen davet, genel tavan YOK (her arkadaşa 2 hak; toplam = arkadaş sayısı × 2). Migration'lar `…193412_invite_block_and_pair_limit` + `…202039_block_friend_requests` (yalnızca sunucu, sürüm gerektirmez). Eski 2 argümanlı yardımcı panelden düşürüldü ✅. **İSTEMCİ: WEB ✅ (5 Ekim 2026, merge bekliyor — kullanıcı görünümü onaylayınca), PORT HAZIR — taslak PR #815, **12 Ekim treni** (11 Ekim 2026 kararı; önce 19 Ekim'di).** Web: "Sessize al" → "Engelle" terimi, oyun davet + arkadaşlık isteği kartında yalnızca Engelle (şikayet yok), Arkadaşlar → "Engellediklerim" (arkadaş olmayanı geri almanın yolu), oyundan bağımsız `user_blocks` (`20261004203040`). `unblock_user` panelden çalıştırıldı ✅ (5 Ekim 2026, kullanıcı; gövdesinde DELETE, MCP aracı onay bekleyip zaman aşımına uğradığı için) ve canlıda doğrulandı. **Port (yazıldı, 12 Ekim'de merge):** aynı özellikler + listeler kendi içinde kayar (arkadaş/arama/Engellediklerim, `max-h-[55vh]`, web 4 Ekim 2026) + arkadaşın ⋯ menüsünde Engelle / Engeli kaldır (web 5 Ekim 2026); Puan Ligi'nde "Puanlar eşitse OHP yüksek olan üstte." üst açıklamadan alt nota ("YZ'ye karşı…" yanına) taşındı — `leaderboard_modal.dart` (`kPuanLigiNote`) + `score_card_test` aynı şekilde + parite-kilitli dört metin (arkadaş menüsü etiketi, `chatRules.ts`, hukuki metinler + yasal metin tarihi, karşılama cümlesi). Ayrıntı: `docs/decisions/live-game.md` → "Davet kuralları" + "Engel arkadaşlık yoluna da uzandı".
- **D. Eski istemcide açık koltuk "Yapay Zeka" görünür — OLDUĞU GİBİ KALSIN (4 Ekim 2026, kullanıcı: *"Böyle kalsın"*).** Cihazda yakalandı: "Oyun Davetleri → Bekleyen Oyunlar"da `Ironman` + `Yapay Zeka`, "Davet gönderen", 6 gün 18 saat kaldı. Canlıda doğrulandı: oyun `listing='random'`, ikinci koltuk `open`; `list_my_online_games` onu eski istemciler için `{type:'ai',open:true}`e maskeliyor, `main`'deki web + Dart `fromJson` `open`'ı tanımadığından YZ sanıyor. Tasarım kararı (`random-opponent.md` §6, "bilinen bedel"); #804/#805 12 Ekim'de düzeltir. Reddedilen: sunucu maskesini değiştirmek (canlıya anında yazılır, eski istemcinin boş `user_id` ile davranışı ölçülmedi), web'e öne çekilmiş yama (#804 ile çakışır). Gerekçe: ilan henüz kullanılmıyor, etki yalnızca görünüm.
- **C. İlan kabul edildi bildirimi OLSUN — ✅ SUNUCU YARISI CANLIDA, 12 Ekim'e DAHİL (4 Ekim 2026, kullanıcı: "12 Ekim'de bildirim de yayında olmalı"; A/B 19 Ekim'de kalır).** Yalnızca sunucu, istemci/sürüm gerektirmez: `_notify_random_game_started` (`after insert` on `online_game_states`, yalnızca `via: random` koltuklu oyun) → mevcut `notify-your-turn` (hiç hamle yoksa "Oyun başladı! … ilk hamle sende.", etiket `sira:<id>`). Migration'lar `20261004100205`/`…100300`, Edge v4 (`verify_jwt: false` korundu). **Normal davet de KAPSANDI** (kullanıcı sorusu: davetçi de kabulden haberdar olmuyordu — ölçüldü, başlangıcı haber veren tetikleyici yoktu): tetikleyici `_notify_game_started`, TÜM canlı oyunlar; metin "2 kişilik [rastgele ]oyunun başladı — ilk hamle sende!" (başlıkta "Oyun başladı" yok, başlık "Sıra sende!"). Edge v5. Eski rastgele-yalnız tetikleyici + fonksiyonu canlıdan DÜŞÜRÜLDÜ (kullanıcı Supabase panelinden çalıştırdı; araç DROP'ta onay bekleyip zaman aşımına uğruyor, DROP'u panelden yaptır). Canlı doğrulandı: yalnızca `notify_started` + `notify_turn` etkin. Eski not: oyun dolup başlayınca ilan sahibine
  "oyun başladı" bildirimi (sıra ondaysa ilk hamleyi hemen yapsın, yoksa oyun
  açık kalır). ⚠ Rozet zinciri kuralı: yeni bildirim rozete GİRMELİ Mİ ayrıca
  karar ver; web + port + push yükü (`verify-push-payload`) birlikte.

- **F. Şerit HEP görünür + "N koltuk kaldı" her yerde + tek seferlik tanıtım balonu — 19 Ekim treni (12 Ekim 2026, kullanıcı).** Veri: yayında 1,5 gün, 32 ilanın 15'i eşleşmiş, 13'ünde kurucunun kendi hesabı, yabancı iki kişinin eşleştiği oyun YOK; kullanıcı: *"çoğu insan bilmiyor"*. Web taslak PR **#850** (`claude/rastgele-bos-serit-web`) + port taslak PR (`claude/rastgele-bos-serit-port`, #850'nin ÜSTÜNDE): boşken tek satır "Bekleyen oyun yok. Hemen aç." (sunucu BAŞARIYLA boş dedikten sonra), "Bekliyor" etiketleri kalktı → "N koltuk kaldı" (benim ilanımda açık + yanıtı beklenen davetli: karma kadroda açık koltuk 0 olsa da oyun başlamaz), başlık çapalı balon (bir kez, 7 sn, *"Rastgele oyun ile herkesle oynayabilirsin. Oyun aç, isteyen katılsın. Önce gelen koltuğu kapar."*). Ayrıntı: `docs/decisions/random-opponent.md` §22. ⚠ **İKİ PR AYNI GÜN merge edilir** (web PR'ı `mobile/app/test/random_games_test.dart`a dokunduğu için tek başına da mobil derlemeyi tetikler). **Başarı ölçütü:** `online_games` → `listing='random'` günlük ilan sayısı ve FARKLI kurucu sayısı (taban 11 Eki 22, 12 Eki 6; çoğu kurucunun/test hesaplarının) — sorgu `docs/testing-rastgele.md`.


## ⚠ `main` web-ci `parite` işi KIRMIZI (4 Ekim 2026'dan beri) — bilinen, #815 ile kapanacak

✅ **KAPANDI (16 Kasım 2026):** `main`'in `web-ci` işinin son sekiz koşusu YEŞİL (5-11 Kas 2026, koşu #986 → #1004, hepsi `push`/`success`). #815 merge EDİLMEDEN kapatıldı (taslak PR, 11 Ekim); Engelle port ikizi 1.1.3/1.1.4 trenleriyle girdi ve `friends_test.dart` ↔ `FriendsModal.tsx` farkı kapandı. Aşağıdaki metin 11 Ekim tarihli kayıttır, olduğu gibi duruyor.


Tek düşen test: `friends_test.dart` → *"FriendsModal metinler web `FriendsModal.tsx` ile BİREBİR"* (web ⋯ menüsünde "Engel / şikayet ayarları" var — #813 — port hâlâ "Sessize alma / şikayet ayarları"). 11 Ekim'de ölçüldü: `main`'in son sekiz web CI koşusu aynı yüzden kırmızı; #828/#829/#830 de yalnızca bu testle kırmızı (tam takım 1037 geçti, 1 düştü). **Bilerek YAPILMADI:** yalnız etiketi değiştiren kısmi bir port yaması — menü "Engel…" derken içindeki pencere hâlâ sessize alma anlatırdı (1.1.3'te kullanıcıya yarım özellik vaadi). Kapanış #815 (Engelle port ikizi, tam özellik). **KARAR (11 Ekim, kullanıcı: *"12 Ekime alalım, her şey yeşil olsun"*): #815 12 Ekim kesimine ALINDI.** Birleşik durum (#815 + #779 + main) tam takım 1057 yeşil. ⚠ **Sıra:** #815 ilk merge edilenlerden olmalı (kırmızıyı kapatan o); diğer taslakların CI'ı o merge'den sonra yeniden koşulmalı (eski koşular kırmızı kalır).

## ROADMAP "Bekleyen, tarihli işler" — 1.1.5 KESİLDİ satırı (3-4 Kasım 2026; 16 Kasım'da taşındı)

1.1.5 iki mağazada yayında (Play 3 Kas 13:36 TSİ · App Store 3 Kas 23:55). Tablo satırı olduğu gibi aşağıda; tek geçerli uyarısı (`play-ai-turn`) `docs/decisions/ai-levels.md`'ye taşındı.

| **Salı–Çarş 3-4 Kas** | **1.1.5 KESİLDİ (2 Kas):** dokuz PR `main`'de (#905 #903 #898 #907 #909 #884 #889 #886 + sürüm PR'ı) | ✅ Kesim derlemesi #982 yeşil, TestFlight'ta build **982**. Sırada TestFlight turu, sonra Android `.apk` cihaz turu (`mobile/docs/surumler.md` → "1.1.5"), Perşembe gönderim. ⚠ `play-ai-turn` BİLEREK yeniden yüklenmedi: canlı (v10) ↔ repo farkı yalnızca Kolay sabitleri ve fonksiyon seviye almıyor (hep Normal) — bir sonraki davranış değiştiren `_game/` değişikliğinde birlikte gider |

## `board-fit.spec.ts:303` main'de KIRMIZIYDI (20-24 Kasım 2026) — KAPANDI

Sebep ürün değil TESTTİ. #966 (17 Kasım) `LandscapeBlock.telefon()`a en-boy oranı koşulu ekledi (`PHONE_MIN_ASPECT` 1,6). "YAZARKEN blok çıkmaz" testi klavyeyi viewport'u 390×450'ye küçülterek taklit ediyor; Playwright `setViewportSize`ta `window.screen`i de viewport'a eşitliyor (`test.use({ screen })` bunu ENGELLEMİYOR, ölçüldü: `screen=[390,450]`) → oran 1,15 → "telefon değil" → blok hiç çıkmıyor: `toBeHidden` bedavadan geçiyor, odak kalkınca `toBeVisible` düşüyor. Gerçek telefonda klavye `screen`i değiştirmez. Düzeltme: testte `screen`i `addInitScript` ile 390×844'e sabitlemek (yalnızca o test; dosya geneline konmadı, öteki testler tablet/katlanabilir oranını viewport'tan okuyor). Ürün koduna dokunulmadı. Ders: kapıya `screen` okuyan bir koşul eklenirse, viewport'u değiştiren her test `screen`i de sabitlemeli.

## İçindekiler

> Madde 0 (FAZ B), merge turu, #33/#36, madde 31, madde 24 (FAZ C),
> güvenlik #19-#20 ve madde 25'in gövdesi bu dosyada (yukarıda); tablonun geri kalanının gövdesi
> **`roadmap-arsiv-cilt-1.md`**'de (dondurulmuş, 25 Eylül 2026).

| Ne | Kapanış |
|---|---|
| ROADMAP "✅ ÇÖZÜLDÜ (11 Ekim)" (Değiştir → BERABERE, #830) · "1.1.3 treni" kapanış kaydı · "1.1.4 treni" + "Rastgele Oyuncu (#804/#805) — üç açık karar" · "web-ci `parite` KIRMIZI" (yeşile döndü) · "Bekleyen işler" tablosunun 1.1.5 satırı | 16 Kasım 2026 (1.1.4 iki mağazada: 23-24 Ekim) |
| ROADMAP "1.1.3 treni" — 15 PR'lık içerik tablosu + kesim kaydı + Rastgele Oyuncu TestFlight notu (#804/#805) | 11 Ekim 2026 (1.1.3 iki mağazada) |
| ROADMAP #45 (Rastgele Oyuncu, 1.1.4) · #48 (Hamle Avı, 1.1.6) — gövdeler dosyanın SONUNDA | 8 Aralık 2026 (1.1.4 / 1.1.6 iki mağazada) |
| ROADMAP #42 (uygulama içi puan isteği, 1.1.7) · #49 (başkasının skor kartında oyun geçmişi, web #999 + port 1.1.8) — gövdeler dosyanın SONUNDA | 8 Aralık 2026 (1.1.7 / 1.1.8 iki mağazada) |
| ROADMAP #25 (iOS simge rozeti sayısı) · #34 (canlı sohbet okundu — port) · #35 (Kayıt Hunisi — port) + 1.1.2 (831) içerik tablosu ve kesim kaydı | 2 Ekim 2026 (1.1.2 iki mağazada) |
| ROADMAP #37 (küfür süzgeci — koşul metni + port #640) · #38 (tahta yükseklik bütçesi, port #657) · #41 (ilk oyun akışı v2 — port #739-#746, 1.1.2 cihaz turu ✅) | 1 Ekim 2026 |
| ROADMAP'in 2 Eylül tarihli "tek bakışta" özet tablosu (kovaların hepsi kapanmıştı) + "Sonra / bloke"daki kapalı satırlar (#8 · #11 · #12 · #15 · #33 · #36 · iOS/App Store) | 26 Eylül 2026 |
| Madde 0 · **FAZ B — Google Play yayını** (0.A-0.D); Play production #19, `1.1.0 (665)` | 24 Eylül 2026 |
| Dondurulmuş port PR'ları — **merge turu** (on PR: #565 … #626) | 25 Eylül 2026 |
| #33 + #36 · gizlilik 6. bölüm "dört → yedi" + Huni v2 üye olayları (PR #626) | 25 Eylül 2026 |
| Madde 31 · **Davet linki `use_count`'u gerçeğin ~12 katı** — `accept_friend_invite` idempotent (iki migration) + `/davet` kuyruğu çağrıdan ÖNCE temizleniyor; kapı `verify-invite-queue` | 18-19 Eylül 2026 |
| Madde 24 · **FAZ C — App Store yayını**, altı fazın tamamı (hesap/kimlik · Mac'siz imzalama + TestFlight · APNs · Universal Links · vitrin + kare boru hattı · gönderim); `1.1.0 (665)` yayında | 15 Eylül 2026 |
| Güvenlik geçişi #19-#20 — `anon` telemetri yazımı · `CRON_SECRET` fail-open (ikisi de ölçülüp kabul edildi; #18 ve #22 ROADMAP'te AÇIK) | 5 Eylül 2026 |
| Madde 24 · Onboarding — "Oynayarak öğren" tanıtımı, BEŞ fazın tamamı (senaryo · bağlamsal ipuçları · tekrar izleme · port ikizi · ölçüm) | 8 Eylül 2026 |
| 1.1.0 sürüm turu — iki pakette (627 · 659), İKİ mağazaya birden; kapalı testte yayında | 11-12 Eylül 2026 |
| 1.0.9 sürüm turu — "oynayarak öğren" tanıtımının port ikizi, kapalı testte yayında | 8 Eylül 2026 |
| 1.0.8 sürüm turu — seviyeli YZ'nin tamamı (Kolay · Normal · Zor), kapalı testte yayında | 7 Eylül 2026 |
| Madde 23 · Faz 2 — motor: `findAIMoves`/`pickTopMove`/`AI_LEVEL_TOP_N` üç kopyada, `GameState.aiLevel`, golden sıfır fark + `reducer_ai2_kolay` | 6 Eylül 2026 |
| Madde 23 · Faz 1 — sunucu: `games.ai_level` + k-lig formülü TEK SQL fonksiyonu (`league_points_for`), `verify-league-points` | 6 Eylül 2026 |
| Madde 23 · Faz 0 — YZ seviye kadranının ölçüm aleti (`simulate-ai-levels`), Kolay N=4 | 6 Eylül 2026 |
| Hata avı geçişi (incelemenin 2. geçişi) | 5 Eylül 2026 |
| Performans geçişi (incelemenin 3. geçişi) | 5 Eylül 2026 |
| Temizlik geçişi (incelemenin 4. geçişi) | 5 Eylül 2026 |
| Madde 1 — `kelimeki://` deep link kanalı | 30 Ağustos 2026 (Faz 3'te ölçüldü) |
| Madde 6 — taranabilir `/nasil-oynanir/` sayfası | 31 Ağustos 2026 |
| Madde 10 — hata raporlama hız sınırı zamana bağlandı | 31 Ağustos 2026 |
| Madde 11 — hata panelinde platform filtresi | 31 Ağustos 2026 |
| Madde 2 — zorunlu güncelleme (Play'in kendi bildirimi yeterli) | 2 Eylül 2026 |
| Madde 8 — FAZ A1 Bölüm 6, iPad paylaş popover'ı (hata bulundu, düzeltildi, doğrulandı) | 3 Eylül 2026 |
| Madde 3 — davetlilere hatırlatma (kullanıcı: zaten yürüyen alışkanlık) | 2 Eylül 2026 |
| Madde 12 — sürüm dağılımının kapsamı | 31 Ağustos 2026 |
| Madde 13 — push bildirimleri + Firebase Analytics (spesifikasyon; gövdesi Faz 1-7'de) | 2 Eylül 2026 |
| Madde 16 — devam eden oyun kartlarının düzen ayrışması | 2 Eylül 2026 |
| Hata avı geçişi #24 — `CONFIRM_SWAP` taslak taşları yok ediyordu | 5 Eylül 2026 |
| Hata avı geçişi #25 — taş değiştirme seçimi indekse bağlıydı | 5 Eylül 2026 |
| Hata avı geçişi #23 — Edge Function'daki motor kopyası bayattı (CANLIDA) | 5 Eylül 2026 |
| Faz 1-7 + Faz dışı (push bildirimleri, madde 13'ün gövdesi) | 30-31 Ağustos, 1 Eylül 2026 |
| 1.0.3, 1.0.4 ve 1.0.5 sürüm turları | 31 Ağustos, 1 ve 2 Eylül 2026 |
| Sürüm A çıkışı + Sürüm B sözlük eklemeleri | 27 ve 31 Ağustos 2026 |

**1.0.5 sürüm turu da burada** (2 Eylül 2026 akşamı eklendi): ilk taşımada
ROADMAP'te bırakılmıştı çünkü üç işin cihaz doğrulaması ⬜'dü; kullanıcı aynı
gün *"1.0.5 turu testi tamam. Herşey düzgün çalışıyor."* deyince tur kapandı
ve kural gereği aynı gün taşındı.

**Apple Ads kredi/bitiş takibi KAPANDI** (30 Ekim 2026, kullanıcı: *"Konuyu kapatabilirsin. O tarihte duracak. Bir kaç dolar az/çok önemli değil."*): iki ad grubuna da bitiş tarihi 16 Kas 2026 00:00 girilmişti (27 Eki); ROADMAP'teki "~12 Kas: kredi bitince DURDUR" satırı ve apple-ads.md'deki "~10 Kas'ta bakiyeyi oku, ≤$5 ise elle durdur" adımı İPTAL — bakiye okunmayacak, elle durdurma yok. Kredi 16 Kas'tan önce biterse kartan birkaç dolar çıkması KABUL EDİLDİ. Kayıt: `marketing/app-store/apple-ads.md`.

---

## 1.1.7 kesimine binen satırlar (26 Kasım 2026'da taşındı)

> `ROADMAP.md` → "Sıradaki sürüme binecekler"den, 1.1.7 kesimi (PR #990, `8a76826`) yapıldığı için taşındı. Metinler OLDUĞU GİBİ, yalnızca "binecek" kipleri artık geçmiş: bunlar kesim ÖNCESİ yazıldı. Kesimin kendisi: `ROADMAP.md` → "1.1.7 KESİLDİ"; kütük: `mobile/docs/surumler.md` → "1.1.7 — KESİM".

**1.1.7'ye binecek (24 Kasım 2026, taslak PR) — Oyun sonunda rafta kalan joker −10 (kullanıcı kararı):** web + port + SQL, tek PR (golden'lar `mobile/` altında değiştiği için ayrılamaz). ⚠ **SQL migration (`20261124120000_joker_end_penalty.sql`) canlıya UYGULANMADI** — kesim gününde web merge ile BİRLİKTE uygulanır, sonra `list_migrations` ile dosya adı eşlenir. Karar/gerekçe: `docs/decisions/game-rules.md` → "Rafta kalan joker −10". Cihaz kontrolü: `mobile/TESTING.md` §37.

**1.1.7'ye binecek (25 Kasım 2026, taslak PR, #983'ün ÜSTÜNE İSTİFLİ) — Son-raf joker eğitim balonu (kullanıcı isteği):** torba boş + sırası gelenin rafında joker → rafa çapalı, cihaz başına bir kez, 7 sn: *"Tek veya çift jokerle bit, +25/50 puan bonus kazan. Ama dikkat, elinde kalırsa -10 puan yazar."* Web + port ikizi (Parça 261), sıraya GİRMEYEN bağlamsal balon. ⚠ **#983'e BAĞIMLI** (metin −10 diyor): birleşik dalda #983'ten SONRA, #983 olmadan ASLA tek başına merge etme. Tasarım: `docs/decisions/onboarding.md` → "Son-raf joker balonu". Kontroller: `TESTING.md` §10 · `mobile/TESTING.md` §37.

**1.1.7 KESİM GÜNÜ — MERGE SIRASI (20 Kasım 2026, kullanıcı isteği; taslak PR'lar #955 #968 #970 #973 #976 #977 #978 #979 #980 #983):** **⚠ GÜNCELLEME 24 Kasım 2026 (kullanıcı): yurtdışından Çarşamba gece döner, KESİM PERŞEMBE 26 KASIM'da başlar** (30 Kasım değil). #983 (rafta kalan joker −10, web+port+SQL) listeye girdi; ön-birleşik #982 onu İÇERMİYOR → Perşembe dalı yeniden kurulur (madde 8).
1. **Tek tek merge ETME — 1.1.6'daki gibi BİRLEŞİK PR aç** (#952 deseni: `claude/…` dalında hepsini birleştir, tek PR, tek merge). Gerekçe: `main`'e her mobil merge `mobile-build.yml`i koşturur → `mobile-latest` ezilir + TestFlight'a build gider; dokuz ayrı merge dokuz ayrı yayın demek.
2. **Birleştirme sırası:** önce Android'i onaran üçlü — **#979** (Flutter 3.50.0 sabitle) → **#977** (Gradle 9.3.1 + AGP 9.1.1) → **#980** (Gradle 9.5.0 + AGP 9.3.1; #977'nin üzerine kurulu) — sonra özellik/düzeltme PR'ları (#968 #970 #973 #976 #978 ve eski #955), EN SONA sürüm yükseltmesi.
3. **Sürüm yükseltmesi ŞART:** `appVersion` (`config/env.dart`) + `pubspec` 1.1.6+1 → 1.1.7+1 birlikte (`app_version_parity_test`). 1.1.6 Apple'dan ONAYLI; yükseltilmezse TestFlight adımı `90186` verir.
4. **Birleşik dalda merge'ten ÖNCE kanıt:** PR'ın Mobil derleme koşusunda **Android APK + `.aab` + iOS + Analiz/testler dördü de yeşil** olmalı. Android kırmızıysa merge ETME (`mobile-latest` bozulur). Gradle 9.5.0/AGP 9.3.1 kırmızı çıkarsa yalnızca #980 çıkarılır (#977 yeterli: Android 3.50.0 ile yeşil ölçüldü).
5. **Çakışma beklentisi:** `ROADMAP.md` ("binecekler" satırları), `mobile/docs/parca-log.md` (Parça 257 ↔ 258) ve `mobile/app/pubspec.lock` (#978 yeni bağımlılık; oturum hook'unun gürültüsünü commit'e ALMA — `git add` dosya adıyla, `-A` ile değil). Çakışmayı çözerken derleyiciye güvenme: `dart analyze` + `flutter test` koş.
6. **Merge'ten önce kök `CLAUDE.md` komutu:** `git diff --name-only origin/main...HEAD | grep -E '^(mobile/|\.github/workflows/mobile-build\.yml)' | grep -vE '^mobile/docs/|\.md$'` — COMMIT'TEN SONRA koş, dosya adı basmıyorsa ölçtüğün boşluktur.
7. **Merge sonrası:** sürüm kütüğü (`mobile/docs/surumler.md` "SÜRÜM SENKRONU"), bu satırı arşive taşı, #952'deki gibi "#NNN'e alındı" notuyla kapatılan taslakları kapat.
8. **PERŞEMBE 26 KASIM — SIRA (24 Kasım'da planlandı, kimse çalıştırmadı):** (a) `git fetch origin main`; `main` #981'den (`ab0b3a0`) ilerlediyse ön-birleşik dalı SIFIRDAN kur: `origin/main`'e sırayla #979 → #977 → #980 → #968 → #970 → #973 → #976 → #978 → #955 → **#983** → **#986** (son-raf joker balonu, #983'ün üstüne istifli, Parça 261; #983'ten SONRA, onsuz ASLA); çakışmalar yalnızca `ROADMAP.md`/`parca-log.md` olur (iki tarafı da koru; Parça numaraları: 257 TestFlight turu · 258 puan isteği · 259 Beyin Ligi · 260 joker −10 · 261 joker balonu; `TESTING.md` §36 puan isteği · §37 joker + joker balonu; web `TESTING.md` §10). Sonra 1.1.7+1 yükseltmesi. (b) `flutter test` + `dart analyze` yerelde, `git add` DOSYA ADIYLA (`-A` değil; `pubspec.lock` gürültüsü). (c) Taslak PR aç, **CI'da dört iş yeşil**: Android APK · `.aab` · iOS · Analiz/testler. ⚠ **#983 ve #986'nın KENDİ PR'larında CI HİÇ koşmaz** (`web-ci.yml` ve `mobile-build.yml` yalnızca `pull_request: branches: [main]`; ikisi de `main` değil `claude/joker-oyun-sonu-cezasi`/#983 tabanlı — 25 Kasım'da #986'da yalnızca Vercel+Supabase satırı çıktı, ölçüldü) → onların native/Web CI kanıtı YALNIZCA bu birleşik PR'da oluşur, "PR yeşil" diye varsayma. ~~Web CI'daki `board-fit.spec.ts:303` `main`'de KIRMIZI~~ **25 Kasım'da KAPANDI (#985, test düzeltmesi: `screen` sabitlendi)** — Web CI'ın `test` işi artık yeşil olmalı; kırmızıysa bu işlerden birinin suçudur. Android APK kırmızısı #977 ile kapanır (Gradle 9.1.0 < 9.3.1). (d) Merge ÖNCESİ kök `CLAUDE.md`'deki mobil-tetik komutunu koş ve kullanıcıya SÖYLE. (e) Kullanıcı onayıyla squash merge → mobil derleme + TestFlight; `90186` çıkmamalı. (f) **SQL migration `20261124120000_joker_end_penalty.sql` (#983) web merge'üyle AYNI sırada uygulanır:** `apply_migration` → `execute_sql` ile iki fonksiyonda `then 10` doğrula → `list_migrations` ile dosya adı/zaman damgası eşle (tutmazsa `git mv`). (g) `curl -s https://kelimeki.com/ | grep kelimeki-build` ile web sha'sını oku. (h) Merge sonrası: sürüm kütüğü, birleşen taslakları "#NNN'e alındı" notuyla kapat, bu satırı arşive taşı, `claude/*` dalları temizliği (dry_run önce).

**1.1.7'ye binecek (18 Kasım, taslak PR) — "Kime karşı" sekmesi `ARKADAŞINLA` → `ARKADAŞ` (kullanıcı isteği; web ikizi `Setup.tsx`, aynı gün). Yalnızca etiket; `setup_screen.dart` + beş test dosyası. Cihaz kontrolü gerekmez.

**1.1.7'ye binecek (19 Kasım, taslak PR) — `HandshakeException` artık ağ hatası sayılıyor** (`isNetworkError`): günlük hata özetinde `online_games_repo.load` → `HandshakeException: Connection terminated during handshake` (ios 1.1.6, 1 cihaz/1 kez) çıktı; TLS el sıkışmasında bağlantı kopması, uygulama kusuru değil, telemetriye düşmemeli. Cihaz kontrolü gerekmez.

**1.1.7'ye binecek (20 Kasım, taslak PR) — Beyin Ligi isimlerinin yanına rütbe mührü** (kullanıcı isteği; web ikizi aynı gün `BeyinLigiList.tsx`). Parça 259. Cihaz kontrolü: `mobile/docs/testing-klig.md` §13.x.

**1.1.7 KESİMİ 30 KASIM'A KAYABİLİR (11 Kasım 2026, kullanıcı: *"25 Kasım'a kadar yurtdışında olacağımdan… Acil duruma göre bakılacak"*).** 16 ve 23 Kasım kesimleri YOK; sonraki aday Pazartesi 30 Kasım. Bu tarihe kadar #955 ve tüm `mobile/` işleri taslak PR'da bekler, `main`'e mobil merge yok; acil durumda kullanıcıya sorulur. Ayrıntı: `mobile/docs/surumler.md` → "1.1.7 KESİM TARİHİ KAYABİLİR".

**1.1.7'ye binecek (20 Kasım 2026, taslak PR) — CI'da Flutter sürümü SABİTLENDİ (3.50.0):** `mobile-build.yml`in dört `subosito/flutter-action` adımı `channel: stable` ile kendiliğinden yükseliyordu ve 9 Kasım'dan beri Android derlemesini iki kez (Gradle ≥9.3.1, sonra AGP ≥9.1.1) yeni asgari eşikle düşürdü. Artık sürüm bilerek yükseltilir; yerel oturum hook'u (`.claude/hooks/session-start.sh`) ve `mobile/CLAUDE.md`in "sürüm CI'ınkiyle aynı olmalı" kuralı aynı sürümü kullanmalı. ⚠ Sabitleme bir BORÇ doğurur: Flutter'ı yükseltmek unutulmasın (Flutter 3.50.0'ın uyarı eşikleri: Gradle 9.5.0, AGP 9.3.1 — bir sonraki sürümde hataya dönebilir).

**1.1.7'ye binecek (20 Kasım 2026, taslak PR) — Android derlemesi Gradle 9.3.1'e yükseltildi:** CI'da `channel: stable` Flutter yükselince `Android APK` işi 9 Kasım'dan beri düşüyordu ("Gradle 9.1.0 < Flutter'ın asgari 9.3.1'i"; #1006–#1009, `main` o tarihten beri derlenmediği için fark edilmedi). `gradle-wrapper.properties` 9.1.0 → 9.3.1 + Android Gradle Plugin 9.0.1 → 9.1.1 (Flutter'ın asgarisi; Gradle düzelince sıradaki eşik olarak çıktı). ⚠ Flutter ayrıca "Gradle 9.5.0'a yakında geçin" uyarısı veriyor — henüz hata değil. Kesim gününden önce PR'ın Android işi YEŞİL olmalı; yeşilse kesim birleşiğine alınır.
**Gradle 9.5.0 geçiş planı **DURUM (20 Kas 2026): YAPILDI, taslak PR — Gradle 9.5.0 + AGP 9.3.1 (⚠ AGP 9.3.1'in lint'i Java 17'de `List.removeLast()` NoSuchMethodError ile düştü → Android işinin JDK'sı 17 → 21; Flutter'ın Java eşiği 17 ve 21 onu karşılıyor) (Flutter 3.50.0 uyarı eşikleri; AGP de gerekti). #977'nin Android APK + `.aab` adımları PR koşusunda YEŞİL çıktı → madde (4)'teki "PR'da `.aab` doğrulanmıyor" çekincesi YANLIŞTI: `.aab` adımı PR koşusunda çalışıyor (imzalı olup olmadığı ayrıca doğrulanmadı).** (20 Kasım 2026, kullanıcı: *"ileride sorun yaşamamak için 9.5.0'a geçişi planla"*; henüz YAPILMADI):** (1) Önkoşul: #977 (Gradle 9.3.1 + AGP 9.1.1) Android APK işinde YEŞİL. (2) Ayrı taslak PR, tek değişiklik `gradle-wrapper.properties` → `gradle-9.5.0-all.zip`; böylece kırılırsa yalnızca o PR kırmızı, #977 etkilenmez. (3) Riskli üç halka, hiçbiri ölçülmedi: AGP 9.1.1 ↔ Gradle 9.5.0 uyumu · Kotlin eklentisi 2.3.20'nin desteklediği en yüksek Gradle · `google-services` 4.4.3 eklentisi. Kanıt yalnızca CI. (4) ⚠ PR koşularında `.aab` adımı ATLANIYOR (keystore secret yok) — yani release imzalı paket Gradle/AGP değişikliğinde PR'da HİÇ doğrulanmıyor; #977 için de geçerli. `.aab` ancak `main`'e merge'de ya da dalda `workflow_dispatch`te üretilir (⚠ ikisi de `mobile-latest`i ezer, bkz. `mobile/CLAUDE.md` Deploy Doğrulaması). Karar: 9.5.0 PR'ı yeşil olunca ikisi 1.1.7 kesiminde BİRLİKTE merge edilir ve kesim koşusunun `.aab` adımı ilk gerçek sınav sayılır; kırmızı çıkarsa geri alma tek satır (wrapper sürümü). (5) Ayrı karar bekliyor: CI'da Flutter sürümünü sabitleme (`channel: stable` kendiliğinden yükselip 9 Kasım'dan beri iki kez yeni asgari eşik çıkardı).

**1.1.7'ye binecek (20 Kasım 2026, taslak PR) — Rastgele oyun boş şeridi:** "Hemen aç" bağlantısının alt çizgisi kalktı (`random_games_strip.dart`; web ikizi ayrı PR'la `main`'de). Cihaz kontrolü gerekmez.

**1.1.7'ye binecek (20 Kasım 2026, taslak PR) — Uygulama içi puan isteği (#42):** `in_app_review` eklendi (pubspec + `pubspec.lock`), oyun sonu kazanç anında OS puan penceresi. Cihaz kontrolü: `mobile/TESTING.md` §36. Pencere ancak Play/TestFlight kurulumunda görülür.

**1.1.7'ye binecek (9 Kasım 2026, 1.1.6 TestFlight turu bulguları, taslak PR, kesim 16 Kasım):** çevrimdışı metin kırmızı + çevrimdışıyken Skor Kartı ağa çıkmıyor (7-8 sn bekleme) + Arkadaşlar → Tüm oyuncular çevrimdışı dalı + iPad Giriş penceresinde e-posta yazarken klavye titremesi (`_KararliKlavye`; Parça 257; cihazda doğrulanmadı). Web ikizi #954 (kırmızı + Tüm oyuncular). Kullanıcı: *"hiçbiri versiyonu değiştirmek için acil değil"*. ⚠ 1.1.6 App Store'dan ONAYLANDIYSA bu PR `appVersion`/`pubspec`i 1.1.7'ye yükseltmeli (aksi hâlde TestFlight adımı kırmızı).

## ROADMAP #45 (Rastgele Oyuncu) + #48 (Hamle Avı) — 8 Aralık 2026'da taşındı

> `ROADMAP.md`'den, ikisi de canlıda olduğu için taşındı (kullanıcı isteği, 8 Aralık 2026: *"#45 ve #48'i kontrol edip arşive taşı"*). Metinler OLDUĞU GİBİ. **Kapanış kanıtı:** #45 → web #804 + port #805, **1.1.4 (933)** iki mağazada yayında (Play 23 Eki 23:42 TSİ, iOS 24 Eki 08:03 TSİ; TestFlight turu 933'te şerit/balon/Tekrar Oyna geçti, `mobile/docs/surumler.md`). #48 → **1.1.6 (1002)** iki mağazada yayında (Play 9 Kas, iOS 10 Kas), web gizlilik metni (`src/legal/LegalContent.tsx`, "Son güncelleme: 9 Kasım 2026") aynı merge'de yayınlandı; sonrasında 1.1.7/1.1.8 ile çözülen sayacı, çökme düzeltmesi, silik doğru hamle (#1018/#1021) geldi. **Açık kalan tek parça** (hesap silme testi) ROADMAP'in "Bekleyen, tarihli işler" kutusuna satır olarak alındı. Tasarım/karar kayıtları yerinde: `docs/decisions/random-opponent.md`, `docs/decisions/product-backlog.md` → "En iyi hamleyi bul".

### #45 — Rastgele Oyuncu

## 45. Rastgele Oyuncu — açık ilanla yabancıyla 2/4 kişilik oyun — **SUNUCU CANLIDA · WEB (#804) + PORT (#805) YAZILDI, taslak PR'da · 12 Ekim treni, İKİSİ BİRLİKTE MERGE** (3-4 Ekim 2026)
## 45. Rastgele Oyuncu — açık ilanla yabancıyla 2/4 kişilik oyun — **SUNUCU CANLIDA · WEB YAZILDI (PR'da, test bekliyor) · PORT YAZILDI (taslak PR, cihaz testi bekliyor) · hedef 12 Ekim treni** (3 Ekim 2026)

Kullanıcı (3 Ekim): arkadaş listesinin tepesine "?" avatarlı **Rastgele Oyuncu**;
ilan Devam Edenler'in üstünde **3 kutu yan yana, yatay kayan şeritte** kabul
edilir, kabul edilen oyun "Bekliyor" ile Devam Edenler'e girer. Motora dokunmaz.
Kayıt, kararlar (A-F kapandı) ve öneriler: `docs/decisions/random-opponent.md`. Kullanıcı: 12 Ekim trenine alınabilirse alınsın (port yetişmezse 19 Ekim);
Takım Ligi (#44) ile aynı `online_games.listing` altyapısı.
⚠ **4 Ekim (kullanıcı): web (#804) ve port (#805) AYNI GÜN merge edilir** (iki taraflı pazar yeri; web tek başına işe yaramaz) — `random-opponent.md` §19.

### #48 — Hamle Avı (tablo satırı)

| | #48 | **Hamle Avı** — süreli "en iyi hamleyi bul" bulmaca modu | **YAZILIYOR (3 Kas 2026, kullanıcı: *"Tamam, başla"*; hedef 1.1.6 / 9 Kasım treni).** Dal `claude/hamle-avi-web` (web yarısı, taslak PR; mobil port ikizi AYRI PR, taslak). Kararlar + ölçüm: `docs/decisions/product-backlog.md` → "En iyi hamleyi bul" → "UYGULAMA KARARLARI (3 Kas 2026)". Yazılanlar: `utils/hamleAvi.ts`, `scripts/generate-hamle-avi-bank.ts` + `lib/hamle-avi-solver.ts`, `verify-hamle-avi`, migration `hamle_avi_stats` (canlıya UYGULANMADI — SQL kullanıcıya gösterilecek); UI + gizlilik metni YAZILDI (PR #923, taslak; web yarısı kullanıcı onayını bekliyor, mobil port onaydan SONRA). Açık: yayın sonrası hesap silme testi (kullanıcı yapacak) · MOBİL PR'ına (web+port ikizi): "Nasıl Oynanır → Detaylı Kurallar" Hamle Avı bölümü (`HelpModal.tsx` + `help_modal.dart`, parite testi) · **3 Kas: web yayına hazır, sunucu verisi AÇIK, Gizlilik metni GECİKMELİ** (kullanıcı kararı; metin web+port 1.1.6 YAYINA ÇIKINCA (sabit tarih yok); 1.1.6 yayınlanınca bu satır kapanmadan metin yayında mı KONTROL ET — bkz. product-backlog.md → "gizlilik GECİKMELİ"; mobil PR'ında: gizlilik ikizi + help bölümü + hesap silme testi) · **MOBİL PORT YAZILDI (3 Kas 2026, dal `claude/hamle-avi-mobil`, taslak PR, 9 Kasım treni — MERGE EDİLMEZ, kesim gününe kadar):** Parça 256 — ekran + Dart çözücü + depo/RPC + Setup girişi + **Gizlilik ikizi (§2/§5/§6 dokuz durum, web+port TEK PR) + Detaylı Kurallar bölümü (web+port)**; testler yeşil, cihazda ÖLÇÜLMEDİ (çözücü donma süresi, sürükleme, ölçüm satırları → `mobile/TESTING.md` §35). ⚠ Merge hem web gizlilik metnini yayınlar hem mobil derlemeyi tetikler (`mobile-latest` ezilir, TestFlight'a build gider). Açık: hesap silme testi (kullanıcı) · 375 pt×1,3'te OYUNU BAŞLAT ilk kareden düştü (bilinçli takas, Parça 256) · 1.1.6 yayınlanınca gizlilik metni mağazada canlı mı KONTROL ET, sonra bu madde kapanır |

## ROADMAP "Sıradaki sürüme binecekler" — 1.1.4–1.1.8 satırları (8 Aralık 2026'da taşındı)

> Kullanıcı isteği (8 Aralık 2026): #45/#48 taşınırken atlanan "Sıradaki sürüme binecekler" satırlarını da halletmek. Sürümlerin HEPSİ iki mağazada yayında (1.1.4 · 1.1.5 · 1.1.6 · 1.1.7 · 1.1.8), satırlar "binecek" diyerek bayatlamıştı. Metinler OLDUĞU GİBİ (yalnızca bu notla ayrıldı); ROADMAP'te bu bölümde yalnızca AÇIK iş kaldı (1.1.2'den açık saha kontrolü, 31 Ekim kayıt hatası, "yayındaki paket" göstergesi, 1.1.9 adayı). Yayın kayıtları: `mobile/docs/surumler.md`.

### 1.1.7 ve 1.1.8 kesim kayıtları + 1.1.8 satırları

**1.1.7 KESİLDİ (26 Kasım 2026): `8a76826` (PR #990, squash)** — on bir `[Sonraki sürüm]` taslağın TEK dalda birleşimi: #979 · #977 · #980 · #968 · #970 · #973 · #976 · #978 · #955 · #983 · #986 (eski ön-birleşik #982 yerine geçti). Taslakların hepsi "#990'a alındı" notuyla kapatıldı ve dalları silindi (dal temizliği, 26 Kas; yalnızca açık #974'ün dalı kaldı). `appVersion`/`pubspec` **1.1.7+1**. Parça numaraları: 257 (#955, TestFlight turu) · 258 puan isteği · 259 Beyin Ligi (#973'ün kendi "257"si çakıştığı için 259'a çevrildi) · 260 joker −10 · 261 joker balonu. Kesim sırası dahil eski satırlar: `docs/decisions/roadmap-arsiv.md` → "1.1.7 kesimine binen satırlar (26 Kasım 2026'da taşındı)". Sürüm kütüğü: `mobile/docs/surumler.md` → "1.1.7 — KESİM".
- **Ölçüldü:** PR #990'ın beş CI işi yeşil; `main` koşusu #1020'de Android APK (`.aab` dahil), Analiz + testler, iOS yeşil ve TestFlight yükleme adımı başarılı (06:08 UTC = 09:08 TSİ), `90186` ÇIKMADI. Web `kelimeki.com` canlı sha `8a76826`. Yerelde: Dart core 6926 kontrol, `flutter test` 1331/1331, golden vector'larda fark yok.
- **SQL (#983) canlıya uygulandı:** `joker_end_penalty` — `submit_move` ve `check_turn_timeout`'ta yeni raf-düşümü ifadesi tam birer kez, eskisi yok, `proacl` aynı. ⚠ `list_migrations`'ta iki satır var (`20261124120000` — repodaki dosya adıyla eşleşen, büyük olasılıkla merge anında Supabase GitHub entegrasyonunun açtığı — ve MCP'den uyguladığım `20261126054252`); migration idempotent olduğundan zararsızdı; fazladan `20261126054252` satırı kullanıcı isteğiyle 26 Kas 2026'da SİLİNDİ (`schema_migrations`'ta yalnızca `20261124120000` kaldı, iki fonksiyon hâlâ yeni ifadeyi taşıyor — doğrulandı).
- ⚠ **Pages test ortamı 1.1.7'yi GÖSTERMİYOR:** `main` koşusunda `deploy-pages` düştü. İlk deneme: "0 artefakt" (artefakt yüklenmişti, GitHub tarafı tutarsız); yalnızca başarısız işi yeniden çalıştırınca aynı koşuya İKİNCİ `github-pages` artefaktı yüklendi ve `deploy-pages` "birden çok artefakt" diye reddetti — **aynı koşuda başarısız Pages işini yeniden denemek bu yüzden işe yaramaz**. Tüm koşuyu yeniden çalıştırmak da yanlış (TestFlight'a aynı build numarasını ikinci kez yüklemeye çalışır). Etki yalnızca `alpcapa.github.io/kelimeki`; üretim ve mağazalar etkilenmiyor. Düzelir: `main`'e bir sonraki mobil push'ta ya da eski artefaktı silip işi yeniden çalıştırınca.
- **iOS YAYINDA (26 Kas 20:58 TSİ; gönderim 09:19, In Review 20:10, Apple onayı 20:57, elle yayın 20:58, Red yok):** 1.1.7 (1020), Submission ID `4b58d8e5-a91d-4920-a575-c6120e6dd766` (ASC ekran görüntüsü). **Play YAYINDA (26 Kas 09:59 TSİ):** Submission 29, Production, Start full rollout, gönderimden 28 dk (Console ekran görüntüleri: paket "1.1.7 (1020)"; `.aab` manifest'i de 1020 / 1.1.7). **Sıradaki (kullanıcıda):** TestFlight cihaz turu (yayındaki paketin doğrulaması, sürümü bekletmez): joker −10 ve son-raf balonu (`mobile/TESTING.md` §36-37; Canlı oyun maddeleri migration sonrası geçerli), puan isteği yalnızca mağaza kurulumunda görünür.
- **1.1.8 KESİLDİ VE İKİ MAĞAZADA YAYINDA (7 Ara 2026: Play 12:31 · iOS 23:41): `43d5817` (PR #1008, squash; #1000·#1003·#1005 kapatıldı).** Koşu #1029: Android APK ✅, **iOS TestFlight'a YÜKLENDİ** (2. deneme; 1. deneme `xcodebuild` zaman aşımı), Pages ❌ (1.1.7'deki aynı çift-artefakt tuzağı, yalnızca test ortamı). **BEKLEYEN:** ASC'de build 1029 + App Store gönderimi, Play'e `.aab` + gönderim (iki mağaza aynı gün), web canlı sha doğrulaması. Ayrıntı: `mobile/docs/surumler.md` → "1.1.8 — KESİM". Parça numaraları: #1000 → **266** / §40 (262/§38 çakışması).
- **1.1.8 KESİM TARİHİ: 7 Aralık 2026 Pazartesi (kullanıcı kararı, 3 Ara 2026: *"1.1.8'i 7/12 Pazartesi çıkarız"*).** Kesimde birlikte merge: #1000 · #1003 · #1005 · #1008 (#1008 #1003'ün üstüne istifli: önce #1003, sonra #1008'in tabanı `main`'e çevrilir). Kesimden ÖNCE: `appVersion` + `pubspec` 1.1.8, `parca-log.md`/`TESTING.md` çakışmasında iki taraf korunur, TestFlight cihaz turu (`mobile/TESTING.md` §37·§38) bitmiş olmalı. Merge `mobile-latest`'i ezer ve TestFlight'a build gönderir.
- **1.1.8 — Hamle Avı: "Hepsini çözdün" yalnızca hepsi ÇÖZÜLÜNCE (3 Ara 2026, kullanıcı):** web + port `pickNext` (önce görülmemişler, sonra çözülmemişler, `avoidId`), #1003'ün (çözülen sayacı) ÜSTÜNE istifli; Parça 265. Web yarısı #1003'e bağlı olduğundan `main`'e tek başına GİRMEZ (aynı kesim).
- **1.1.8 — Hamle Avı çökmesi (2 Ara 2026):** Android 1.1.7'de `Invalid argument(s): 0` (`_me`'de `clamp(0, -1)`, banka tükenince oyuncusuz kontrolcü); düzeltme + regresyon testi `mobile/app` (Parça 264), taslak PR `[Sonraki sürüm]` — #1000 · #1003 · #1005 ile aynı kesimde.
- **1.1.8 adayları:** #49 (başkasının skor kartında oyun geçmişi o kişinin gözünden), #43 passkey port yarısı vb. — kesim takvimi kullanıcıyla netleşir.
- **1.1.8 — kaybeden misafire kayıt çağrısı + üyelik kutusu maddeleri + Hamle Avı kartında oynat üçgeni (27-28 Kas 2026):** WEB YARISI AYRI PR'la `main`'e girdi (kullanıcı kararı: *"Web'i ve portu ayırıp webi merge edelim"*) — web'de canlı, APP'TE HENÜZ YOK (web misafiri çağrıyı görür, app görmez; bilinçli, port 1.1.8'le gelir). Port yarısı taslak PR #1005 (1.1.8 treni): `misafirOyun` Dart ikizi + `TurnTriangleBox` + `MEMBERSHIP_PERKS` ikizi. Port PR'ı web kaynağını OKUYAN testler taşıyor (`tutorial_parity_test`) — web `main`'de olmadan merge edilemez, şimdi olduğundan sorun yok. `mobile/TESTING.md` §38.
- **1.1.8'e binecek (taslak PR, 27 Kas 2026): #49 port yarısı** (Parça 266 — `game_history_modal.dart` `_isOwnerRow`; web yarısı `main`'de). Öteki adaylar: #43 passkey port yarısı vb. — kesim takvimi kullanıcıyla netleşir.

### 1.1.4 · 1.1.5 · 1.1.6 satırları

**Sonraki trene binecek (5 Kasım, taslak PR #932, kesim 9 Kasım, #924 ile birlikte 1.1.6 — kullanıcı: *"port tarafı sonraki trene giriyor"*, sonra 5 Kasım: *"9 Kasım'a al"*) — Canlı oyunda taslak rakip oynayınca / çıkıp girince KALIR (Parça 255). ⚠ WEB yarısı 5 Kasım'da #933 ile YAYINDA (derleme `6991582`); mobil bir hafta eski "rafa döner" davranışında kalır:** sıra rakipteyken denenen hamle artık rakibin hamlesiyle silinmiyor ve ekrandan çıkıp girince geri geliyor; taslak YALNIZCA bir hücresine rakibin taşı oturduysa ya da raf uyuşmazsa atılır (geçersiz de olsa kalır; çakışmada tek satır bilgi). Yerel kayıt BU cihaz, SQLite `live_drafts` (**şema v5**). ⚠ `SYNC_ONLINE_STATE` değişti (31 Temmuz'dan beri bilinçli "rafa döner" davranışı); golden vector'lar bu davranışı KAPSAMAZ. Cihazda: `mobile/docs/testing-arkadaslar-canli.md` Tahta bölümü (eski sürümün ÜSTÜNE kurulum dahil), web: `TESTING.md` §2. **Web elle test (5 Kas, T2/T3 iPad+iPhone, önizleme): çakışan/çakışmayan/çıkıp girme/kendi hamle/başka cihaz GEÇTİ; joker denenemedi (raf jokersiz geldi) — portun ekran testi kapsıyor.** **Merge'de `mobile/` değiştiği için `mobile-latest` ezilir + TestFlight'a build gider; şema v5 (`live_drafts`).**

**1.1.6'ya binecek (3 Kasım, taslak PR, kesim 9 Kasım) — Hamle Avı (ROADMAP #48):** mobil port ikizi + Gizlilik metni (web+port) + Detaylı Kurallar bölümü. Ayrıntı: `mobile/docs/parca-log.md` → Parça 256. Cihaz kontrolü: `mobile/TESTING.md` §35. Sürüm numarası (`appVersion` + `pubspec`) kesim gününde 1.1.6'ya yükseltilir.

**1.1.5'e binecek (28 Ekim, taslak PR #898, kesim 2 Kasım):** `AuthRetryableFetchException(522)` artık sessizce yeniden deneniyor — durum kodu `statusCode` alanından da okunuyor (Parça 251; 25-27 Eki'de 8 kayıt, sunucuda iz yok). Cihaz kontrolü gerekmez; `client_errors`ta `online_games_repo.load` 522 satırlarının azalması izlenir.

**1.1.4'e binen (17 Ekim):** uçak modunda açılış hızı — çevrimdışıyken bulut senkronu ağa gitmiyor, "Devam Edenler" anında geliyor (Parça 246; kullanıcı uçakta ölçtü: 20-30 sn). Taslak PR, kesim 19 Ekim. Cihaz kontrolü: `mobile/TESTING.md` §8.

**1.1.5'e binecek (20 Ekim, taslak PR, kesim 2 Kasım) — Kolay YZ kolaylaştı:** `AI_LEVEL_TOP_N.kolay` 4 → 8 + `AI_LEVEL_SEARCH.kolay.maxWordLen` 7 → 5, üç motor kopyası (`src/` · `kelimeki_core` · Edge `_game/`) + golden'lar (`ai_level.json`, `reducer_ai2_kolay.json`). Saha: Kolay'da YZ %47 kazanıyordu (hedef ~%30); simülasyon Normal'e karşı %34 → %13. ⚠ Merge günü `play-ai-turn` yeniden deploy (`verify_jwt` değerini önce oku). Gerekçe: `docs/decisions/ai-levels.md` §9.

**1.1.6'ya binecek (8 Kasım 2026, taslak PR #951, kesim 9 Kasım):** sözlüğe `çıtır` eklendi — web/sunucu yarısı #950 ile `main`'de ve migration canlıda; #951 yalnızca mobil varlıklar (`words_tr.txt`, `meanings.db`, `mobile/CLAUDE.md` sayısı 63.972). Merge'e kadar app'te `çıtır` GEÇERSİZ, web/Canlı oyunda geçerli. Cihaz kontrolü gerekmez; isterseniz oyunda `ÇITIR` dizip kabul edildiğine bakın.

**1.1.6 KESİLDİ (9 Kasım 2026): `24e0101` (#952, dokuz taslağın birleşiği: #913 #915 #917 #924 #932 #938 #940 #943 #951; dokuzu "#952'ye alındı" notuyla kapatıldı).** `appVersion`/`pubspec` 1.1.6+1; mobil derleme tetiklendi (`mobile-latest` ezildi, TestFlight'a build gider). Gizlilik metni ("Son güncelleme: 9 Kasım 2026") web'e merge anında çıkıyor (kullanıcı kararı, 9 Kasım). **İKİ MAĞAZADA YAYINDA (Play 9 Kas 17:40 TSİ, iOS 10 Kas 08:28 ASC; `mobile/docs/surumler.md` → 1.1.6).** ~~Sıradaki: Salı–Çarşamba cihaz turu~~ (tur aynı gün yapıldı, temiz; gönderim 9 Kas). Eski plan: Salı–Çarşamba cihaz turu (`mobile/TESTING.md` §35, `testing-arkadaslar-canli.md` şema v5 yükseltmesi) → Perşembe iOS gönderimi; iOS'ta 1.1.6 sürümünü aç + keywords + Support/Marketing URL (aşağıdaki kesim günü maddeleri). Parça numaraları birleşirken yeniden numaralandı: 252 (#913) · 253 (#915) · 254 (#917) · 255 (#932) · 256 (#924).

**1.1.6 KESİLDİ (9 Kasım 2026): `24e0101` (#952, dokuz taslağın birleşiği: #913 #915 #917 #924 #932 #938 #940 #943 #951; dokuzu "#952'ye alındı" notuyla kapatıldı).** `appVersion`/`pubspec` 1.1.6+1; mobil derleme tetiklendi (`mobile-latest` ezildi, TestFlight'a build gider). Gizlilik metni ("Son güncelleme: 9 Kasım 2026") web'e merge anında çıkıyor (kullanıcı kararı, 9 Kasım). Sıradaki: Salı–Çarşamba cihaz turu (`mobile/TESTING.md` §35, `testing-arkadaslar-canli.md` şema v5 yükseltmesi) → Perşembe iOS gönderimi; iOS'ta 1.1.6 sürümünü aç + keywords + Support/Marketing URL (aşağıdaki kesim günü maddeleri). Parça numaraları birleşirken yeniden numaralandı: 252 (#913) · 253 (#915) · 254 (#917) · 255 (#932) · 256 (#924).

**1.1.6 kesim günü yapılacaklar (6 Kasım 2026, kullanıcı hatırlatma istedi):** (1) iOS App Store anahtar kelimeleri 1.1.6 sayfasında `internetsiz` ile güncellenecek — değer ve yol `marketing/app-store/console-formlari.md` → Keywords. (2) Play kısa açıklaması YAYINDA (Submission 27, 6 Kas 10:02 TSİ); etki ölçümü ~4 Ara: Store listings → Default listing (başlangıç: 369 ziyaretçi, dönüşüm %42,9 — `metin.md`). (3) #924 gizlilik 'Son güncelleme' tarihi yayın gününe çekilecek. (4) **iOS 1.1.6 sürüm sayfasında Support URL + Marketing URL → `https://www.kelimeki.com`** (6 Kas 2026, SEO): şu an `https://kelimeki.com`; AASA kapsamı `/*` olduğundan uygulaması kurulu biri App Store'daki "Developer Website"e basınca Safari yerine UYGULAMA açılıyor (hata değil, Universal Links). `www` AASA'da yok ve siteye 308 ile yönlendiriyor (curl ile ölçüldü) → Safari'de açılması beklenir; DOĞRULA: yayından sonra uygulaması kurulu cihazda App Store sayfasından düğmeye bas. Alanlar yalnızca düzenlenebilir sürümde açık (1.1.5 kilitli). Sonucu `marketing/app-store/console-formlari.md` → "Sabit alanlar"a yaz. (5) **Play Website alanı (6 Kas 2026 kontrol edildi: `https://kelimeki.com`, e-posta/kategori doğru):** Android'de uygulaması kurulu telefondan mağaza sayfasındaki Developer contact → Website'e basınca uygulama mı tarayıcı mı açıldığı HENÜZ DENENMEDİ (kullanıcı telefonu yanında değildi). Uygulama açılıyorsa Play Console → Store settings → Store listing contact details → Edit ile `https://www.kelimeki.com` yap (sürüm gerektirmez); tarayıcı açılıyorsa dokunma. Sonucu `marketing/play-store/console-formlari.md`'ye yaz.

**1.1.6'ya binecek (5 Kasım 2026, taslak PR, kesim 9 Kasım):** Setup'ın alt teşhis satırından `Sözlük: N kelime` çıkarıldı (kullanıcı: kimseye faydası yok); `Derleme · Sürüm · sunucu · depo` kalıyor. `widget_smoke_test` + `test-ortamlari.md` maddesi güncellendi.

**1.1.6'ya binecek (5 Kasım 2026, taslak PR, kesim 9 Kasım):** Oyun başlığındaki "← Geri" etiketi "← Çıkış" oldu (web #942 canlıya gidince port ikizi; `game_header.dart` + `game_header_test`/`tap_target_test`). ⚠ Çıkış ↔ hesaptan çıkış karışıklığı riski biliniyor, kullanıcı seçti.

**1.1.6'ya binecek (5 Kasım 2026, taslak PR, kesim 9 Kasım):** Setup: logo sol üste (GİRİŞ/avatar satırı, oyun logosunun 1,2×'i), "Nasıl oynanır?" → footer'ın en sonunda herkese "Yardım" (web `App.tsx`/`Setup.tsx` + port `setup_screen.dart`, `setup_screen_test` güncellendi, smoke testi "Yardım"a çevrildi). ⚠ #924 (Hamle Avı satırı) `setup_screen.dart`'ı da değiştiriyor → kesim günü çakışma çözülür.

**Sıradaki treni bekleyen (23 Ekim 2026):** son taslak taş geri alınınca bayat "Oyna tuşuyla kelimeyi onayla." mesajı silinsin (kullanıcı ekran görüntüsüyle bildirdi) — `kelimeki_core` `RecallCellAction` + web `RECALL_CELL` ikizi + `reducer_human2.json` golden'ı. **Taslak PR #889, 2 Kasım 1.1.5 trenine biner** (kullanıcı kararı 23 Ekim: 1.1.4 gönderimi bitmeden `main`'e mobil merge YOK).

**9 Kasım treni (3 Kasım 2026):** çevrimdışıyken Skor Kartı / Arkadaşlar / Canlı davet "kaydın yok · arkadaşın yok · Bir sorun oluştu" yerine "İnternet bağlantısı yok" diyor (1.1.5 TestFlight turu madde 5; Parça 254). Taslak PR; web yarısı ayrıca yayında.

**Aynı tren (23 Ekim 2026):** konmuş taşı bir üst hücreye taşımak taşı rafa döndürüyordu (kullanıcı bildirdi) — web + port, hayalet ne gösteriyorsa o olsun (Parça 250). Taslak PR.

**Aynı tren (23 Ekim 2026):** uçak modunda avatar 45 sn "…" / Başlat 45 sn "HAZIRLANIYOR…" — profil çekimi çevrimdışıyken ağa gitmesin + 8 sn zaman aşımı (Parça 249). Taslak PR #889'da.

**1.1.5'e binecek (20 Ekim, taslak PR, kesim 2 Kasım):** gölge önbelleği öne dönüşte boşaltılıyor + ön planda değilken önbelleğe görüntü girmiyor (`ui/game/neo_box.dart` + `ui/app.dart`; Parça 248). Kullanıcı 1.1.4'te Setup'ta gölgeli düğmelerin üstünde koyu dikdörtgenler gördü (uygulama arkadayken e-posta linkiyle öne gelmişti); tekrarlanamadı, önlem. Cihaz kontrolü: `mobile/docs/testing-ux-turlari.md` §34.

**1.1.6'ya binecek (3 Kasım, taslak PR, kesim 9 Kasım):** istatistik okumaları (`stats_repo.my_rank` / `age_gender` / `my_beyin_rank`) 522 gibi geçici ağ geçidi hatasında bir kez sessizce yeniden deniyor (Parça 252; `data/stats_api.dart`). Günlük hata özetinde tek bir Android cihazın 522 kayıtları. Ölçüm: `mobile/docs/testing-olcum.md` §35.

**1.1.6'ya binecek (3 Kasım, taslak PR, kesim 9 Kasım):** iPad'de takılı klavyeyle yazarken pencereler (Giriş vb.) aşağı yukarı titriyordu → `KModal` klavye açıkken üste yaslanıyor (Parça 253; `ui/game/modal_shell.dart`). Cihaz kontrolü: `mobile/docs/testing-ux-turlari.md` §35.

**1.1.5'e binen (29 Ekim) — sözlük:** 59 yer/tarih adı eklendi (22 + ikinci grup 37 [aral dahil]: trakya, fırat, tuna, bizans, kapadokya, himalaya vb.) (kafkasya, rumeli, okyanusya, arabistan, türkistan, trablusgarp, yugoslavya, mezopotamya, sibirya, tibet vb.; kök: `kafkasyalı` sözlükte vardı, `kafkasya` yoktu). `proper-nouns.mjs` → `augment-dictionary`; migrationlar `20261029164819` + `20261029165053` + `20261029165409_add_words` CANLIDA (sunucu anında geçerli, web deploy'a, app paketine bağlı). `words_tr.txt`/`meanings.db` yenilendi (63.970 kelime). **31 Eki:** #896 KAPATILDI, ikiye bölündü — web+sunucu yarısı #904 `main`'de ve canlı (`c32daa2`), mobil varlıklar #903'te (+ `misli`, #902 `main`'de canlı; `words_tr.txt`/`meanings.db` 63.971 kelime). 2 Kasım treni. Adaylar TDK'den doğrulanmadı (GTS kaynağı/erişim yok); ikinci grup kullanıcı kararıyla eklendi; kişi adları bilerek eklenmedi.

**1.1.5'e binen (31 Ekim) — Rastgele Oyunlar boş durum metni:** "Hemen aç." → "Hemen aç" (sondaki nokta kalktı; `kRandomEmptyLink`, web ikizi `RANDOM_EMPTY_LINK` main'de). Taslak PR, kesim 2 Kasım.

## ROADMAP — 31 Ekim 2026 "Database error saving new user" kaydı (8 Aralık 2026'da taşındı)

> `ROADMAP.md` → "Sıradaki sürüme binecekler"den, kullanıcı onayıyla (8 Aralık 2026: *"Evet, ikisini tek PR yap"*) kapatılıp taşındı. **Kapanış kanıtı (canlı `client_errors`, 8 Ara 2026):** `message` ilike `%saving new user%`/`%Database error%` sorgusu 11-12 Ekim Android 1.1.3 ×3 ve 30 Ekim iOS 1.1.4 ×1 kaydını buluyor (sorgu doğru çalışıyor) ve **31 Ekim'den bugüne (38 gün) HİÇ kayıt yok**; düzeltmeler (web #906, mobil #907) 1.1.5 ile 2 Kasım'dan beri sahada. ⚠ **Kök neden KANITLANMADI** (Postgres logu okunamadı; şüphe `profiles_display_name_tr_lower_key` çakışması) — kapanış "düzeltmelerden sonra tekrarlamadı" demek. Hata dönerse `client_errors`'ta yeniden görünür; o zaman Postgres logu (`unique_violation` mı, `check` mi, engelli ad mı) okunmalı ve yeni madde açılmalı. Metin OLDUĞU GİBİ:

**31 Ekim 2026 — "Database error saving new user" (kayıt/giriş ekranında ham 500).** `client_errors`: 11-12 Ekim Android 1.1.3 ×3, 30 Ekim iOS 1.1.4 ×1. GoTrue `handle_new_user` trigger hatasının metnini YUTUYOR (P0001 Türkçe mesajı kullanıcıya ulaşmaz), asıl neden Postgres logundan OKUNAMADI (`query_logs` bu oturumda çalışmadı) — güçlü şüphe: `profiles_display_name_tr_lower_key` çakışması (trigger yalnızca `profiles_username_key`'de yeniden deniyor; 12 Ekim düzeltmesi yalnız onu kapatmıştı). Kayıt formu "Bu takma isim kullanımda." uyarısını ZATEN veriyordu (web+mobil, canlı `nickname_status` RPC'si); açık kalan yol: kontrol `error` ile bitince gönderim engellenmiyordu (eski "DB unique kısıt doğruluk kaynağı" kararı — trigger yolunda mesaj yutulduğu için yanlış çıktı), ya da isim arada alınıyordu. **Kullanıcı kararı (31 Eki): hepsi yapılsın.** Yapılan: (1) gönderimde taze kontrol, yapılamazsa kayıt gönderilmez, (2) `friendlyAuthMessage`: ham metin → "Yeni kullanıcı kayıt hatası oluştu." PR'lar: web #906, mobil #907 (taslak, 2 Kasım treni). **Yapılmadı (bilinçli):** `handle_new_user`'da sessiz sonek — kullanıcının seçtiği adı sessizce değiştirirdi. Açık: neden doğrulanmadı; hata yeniden gelirse Postgres logu (`unique_violation` mı, `check` mi, engelli ad mı) okunmalı. Kök neden başka çıkarsa bu madde güncellenir.

## ROADMAP #42 (puan isteği) + #49 (başkasının kartında oyun geçmişi) — 8 Aralık 2026'da taşındı

> `ROADMAP.md` → "Sıradaki sürüme binecekler"den, kullanıcı onayıyla (8 Aralık 2026: *"Evet, bu dört satırı kontrol et"*) kontrol edilip kapananlar taşındı; gövdeler AYNEN. **Kapanış kanıtı:** #42 → `mobile/docs/surumler.md` 1.1.7 kesimi (26 Kas, #990 içinde; iki mağazada) + Parça 258; cihazda görme koşulu (3. oyunu kazanınca, yalnızca mağazadan kurulu pakette) `mobile/TESTING.md` §36-37'de. #49 → web #999 canlı + kullanıcı doğruladı; port #1000, 1.1.8 kesiminde #1008'e katıldı (7 Ara, iki mağazada), Parça 266. ROADMAP'te KALANLAR: #43 web yarısı (Android/masaüstü Chrome turu) ve Meta "3 Kas" satırı (sıradaki Meta kararı kullanıcıda).

| | #42 | Uygulama içi puan isteği (App Store + Play) | **20 Kas 2026: KOD YAZILDI, taslak PR — 1.1.7 treni (Parça 258).** Kural: galibiyet + ≥3 biten oyun + kutlama yok + toplam ≤3 istek, arası ≥120 gün. **30 Eyl 2026, kullanıcı kararı: #41 (tasarım) yayına girdikten SONRAKİ bir trene.** App Store'da hiç yorum yok. Kendi uygulamana yorum yazmak YASAK (Review Guidelines 5.6, geliştirici hesabı riski), bu yüzden ilk yorumların yolu işletim sisteminin kendi penceresi: `in_app_review` paketi (iOS `SKStoreReviewController` — yılda en fazla 3 gösterim, Apple kısıtı; Android In-App Review API). Tetik bir KAZANÇ anında (ör. 3.-5. biten oyun ya da bir galibiyet sonrası), tanıtımda/ilk oyunda ASLA. Karar `utils/onboarding.ts` desenindeki gibi saf fonksiyonda. Web'de karşılığı yok (yalnızca port). Gelen yorumlara ASC'de `Kelimeki Destek` adıyla cevap verilebilir |

| | #49 | **Başkasının skor kartına bakınca OYUN GEÇMİŞİ O KİŞİNİN gözünden görünsün** (hamle penceresi kutuları dahil) | **27 Kas 2026: KARAR = (a), WEB YARISI CANLIDA + KULLANICI DOĞRULADI** (PR #999, sha `a884f57`; port taslak PR #1000) (kullanıcı: *"Bence a yeterli, b ve c yapmaya gerek sanırım."*): "sahip" = `userId ?? user.id` (`GameHistoryModal.tsx`: `ownerId`/`isSelfView`); başkasının kartında hedefin KENDİ oyunlarında satır vurgusu + hamle penceresinde 4 kutu + hedefin güncel adı; Favoriler'de sahibi başkası olan oyunda koltuk −1 KALIR (bilinçli, b/c yapılmayacak). `fallbackPlayers` artık başkasının oyununda hedefin adını yapıştırmıyor (nötr "Oyuncu"). Port ikizi: taslak PR, 1.1.8 treni. ⚠ Aşağıdaki "Bugün/Plan/AÇIK SORU" metni KARAR ÖNCESİ kayıttır. | **25 Kas 2026, kullanıcı: *"Bunu beklet, roadmap'e yaz. 1.1.7 gittikten sonra 1.1.8'e başlayınca ele alırız."* Kapsam (aynı gün, kullanıcı sözleri): *"Hangi kişinin kartına bakıyorsak o kişinin detayları çıkmalı. Favoriler de o kişinin favorileri olmalı, oyun detayındaki diğer şeyler de. Sadece chat diğer kişiye gözükmemeli, o kadar (şu andaki gibi)."*** **Bugün:** `GameHistoryModal`ın "bu satır benim" kararı (`isMyRow = entry.user_id === user.id`, ~767 + hamle penceresi ~1114) oturumdaki kullanıcıya bağlı; başkasının kartında hep false → `meIndex` −1: hamle penceresi yalnızca TOPLAM kutusu çiziyor (`MoveHistoryModal` 4 kutuyu zaten çizebiliyor), hedef kişinin satırı kalın/altın vurgulanmıyor, güncel takma ad ikamesi yok. **Zaten doğru olanlar:** Favoriler sekmesi hedef kişinin beğendiklerini çekiyor (`list_liked_games`, `p_user_id`), sohbet ve "Tekrar Oyna" `!userId` ile gizli (kalmalı). **Plan:** web'de "sahip" = `userId ?? user.id`; berabere kalan puanda `findMeIndex`e `targetName`; hamle penceresi, satır vurgusu, tahta önizlemesinin `meIndex`i, `fallbackPlayers` hep bu karardan beslensin. **AÇIK SORU:** Favoriler'deki satır hedef kişinin KENDİ oyunu değilse (`entry.user_id` ≠ hedef) onun koltuğunu bulmanın güvenilir yolu yok — `GamePlayerSnapshot`ta kullanıcı kimliği yok, yalnızca ad (`database.types.ts`); isimle eşleme takma ad değişince/aynı adda kırılır. Seçenekler: (a) yalnızca kendi oyunlarında vurgula, başkasınınkinde −1 bırak; (b) isimle eşle, belirsizse vurgulama; (c) `players`a `user_id` yazan sunucu değişikliği (eski kayıtlar yine boş). Karar 1.1.8'de verilecek. **Port ikizi:** `game_history_modal.dart` `_showMoves` (`widget.isMe && …`) + satır vurgusu — AYNI düzeltme, `[Sonraki sürüm]` taslak PR + "Sıradaki sürüme binecekler" satırı; web yarısı `main` tabanlı ayrı PR. Web kodu 27 Kas'ta yazıldı (yukarı bak); port henüz YOK |

## ROADMAP #53 (Hamle Avı doğrudan giriş) — 11 Aralık 2026'da KAPANDI, YAPILMAYACAK

> `ROADMAP.md`'den kullanıcı kararıyla kapatılıp taşındı; gövde AYNEN. **Kapanış (11 Ara 2026, kullanıcı):** *"Bu yanlış anlaşılmış bir konu. Reklamdan direkt hamle avına gelmesi istediğimiz bir şey değil. Reklam her zaman anasayfaya gönderecek. Bu maddeyi kapat."* Kod hiç yazılmadı. Ocak Meta testi ana sayfaya yönlenir; ölçüt değişmedi (web `move_5`, ana sayfadan başlayan oyunda da üretiliyor). İlgili kayıtlar aynı gün güncellendi: kampanya kütüğü (11 Ara satırı) ve `marketing/buyume-yol-haritasi-kasim-2026.md` §5/1-2.

| | #53 | **Hamle Avı doğrudan giriş (web) — reklamdan/bağlantıdan tek tıkla Hamle Avı** | **KOŞULA BAĞLI — KOD YOK (8 Ara 2026, kullanıcı onayı).** **Tetik:** Ocak Meta testi (≤₺500, `marketing/buyume-yol-haritasi-kasim-2026.md` §4 Faz 3) KURULMADAN birkaç gün önce — Meta Ocak'a kadar kapalı olduğundan şimdi yapmanın değeri yok (kullanıcı: *"bunun için reklam çıkmak gerek ama sonuçta değil mi?"* → evet). **Bugün:** Hamle Avı web'de yalnızca uygulama İÇİNDEN açılıyor (`App.tsx` `hamleAviOpen`, Setup düğmesi); ona giden URL yok, reklam tıklayan karşılamaya düşer ve düğmeyi aramak zorunda kalır → "anında oyna" kancası ölür. **Yapılacak:** `kelimeki.com/?ref=…` gibi bir bağlantıda Hamle Avı doğrudan açılsın (`boot.tsx`/`App.tsx`'te açılış kararı; bağlantı biçimi etki analiziyle seçilecek — sorgu parametresi mi yeni yol mu). `?ref=` kanal ölçümü korunur. **Değişmezler:** (1) Hamle Avı gerçek oyun DEĞİL — yalıtım bozulmaz (kayıt/k-lig/istatistik çalışmaz, `App.tsx` yorumu); (2) static sayfa yolu eklenirse `scripts/static-pages.js` + service worker denylist; (3) web işi → Vercel deploy eder, mobil derleme TETİKLEMEZ, port ikizi gerekmez (port zaten uygulama içinden açıyor). **Ölçüt:** web `move_5` (kütük 8 Ara kararı). **Bağ:** Hamle Avı → ardından YZ oyunu geçişi (yol haritası Faz 1) ayrıca düşünülmeli. **Organik kullanım** (Faz 2 üretici bağlantıları, Reel/biyografi) aynı girişten yararlanır ama bu plan henüz kararlaştırılmadı. Sıradaki adım: etki analizi (iki okuyucu: `?ref=` atıf zinciri + `web_sessions` kanal etiketi) → kod → `TESTING.md` |

### Kapananlar — 14 Aralık 2026 (1.1.9 kesimi, PR #1047 `00b1aae`)

| | #52 | **Mobil `move_5` (5. hamle) ölçümü — `funnel_events`'e olay** | **KARAR VERİLDİ, KOD YOK (8 Ara 2026, kullanıcı onayı; hedef 1.1.9 treni).** **Neden:** uygulamada `game_start` ile `game_finish` arası KÖR — oyuncunun oyuna girip bırakıp bırakmadığı ayırt edilemiyor (8 Kas+ oyun başlatan cihaz: Android 46 · iOS 36 · web 10, yani %89'u uygulama; `move_5` bugün YALNIZCA web yolculuğunda: `webJourney.ts` → `web_sessions`). Bitirme kötü ölçüt (oyun uzun: yeni cihazların %17-40'ı başlatıyor, %2-15'i bitiriyor). **Kapsam:** `funnel_events` olay listesi + migration (`verify-funnel-events` SQL ↔ istemci kilidi) + web ve port ikizi (`mobile/app/lib/src/` içinde olay çağrısı) + `docs/decisions/funnel-v2.md` + `mobile/docs/testing-olcum.md`. Olay adı web ile AYNI (`move_5`), cihaz başına BİR kez (idempotent). ⚠ `funnel_events` olay listesine yeni ad eklemek eski istemciyi etkilemez ama sunucu kapısı (CHECK/RPC) önce güncellenmeli — sunucu önce, istemci sonra. **Bağ:** Ocak Meta testinin ölçütü web `move_5` (`marketing/buyume-yol-haritasi-kasim-2026.md` §5/1) ve bu madde ONA BAĞLI DEĞİL; Hamle Avı + 1.1.8 kayıt kohortlarını okurken uygulamadaki körlüğü kapatır. **Sürüm treni uyarısı:** `mobile/app` dosyası içerir → `main`'e girince `mobile-latest` ezilir ve TestFlight'a build gider; #1019 ile AYNI trende, taslak PR (`[Sonraki sürüm]`), kesim günü birlikte merge. **11 Ara 2026: etki analizi yapıldı + SUNUCU CANLIDA** (`20261211091100_funnel_move_5.sql`: CHECK + cihaz başına tek unique index + `v_events` + admin Huni v2'ye **5. Hamle** sütunu; kapı `verify-funnel-events` en yeni migration'ı okuyor). **Analizin bulduğu engel ve kullanıcı kararı (11 Ara 2026, "Başla"):** gizlilik metni bunu KAPSAMIYORDU ((8) yalnızca web misafiri) → 6. bölüme **(10)** maddesi eklenecek; `legal_text_test.dart` web↔port metnini kilitlediği için **web istemcisi de metinle birlikte 1.1.9 treninde** gider. **İstemci yarısı YAZILDI (11 Ara 2026), taslak PR `[Sonraki sürüm]`** (`claude/funnel-move5-istemci`) — kesimde merge; sonra cihaz kontrolü `mobile/docs/testing-olcum.md` §36. Sözleşme düzeltmesi: devam ettirilen oyun da yeni insan hamlesiyle sayılır. Ayrıntı: `docs/decisions/funnel-v2.md` → "move_5" |
| | #55 | **Setup ana sayfa yeniden tasarımının MOBİL ikizi (`setup_screen.dart`)** | **WEB CANLIDA (#1045/#1046, 12 Ara 2026) · MOBİL PORT YAZILDI (12 Ara 2026, taslak PR `[Sonraki sürüm]`, Parça 268, 1.1.9 treni; YZ seviye metinleri web+port bu PR'da).** Web ana sayfası artık dört kart (Yapay Zekaya Karşı · Arkadaşınla Canlı · Hamle Avı · Kelime Avı), kartlar kendi ekranını açar, alt ekranda "← Geri", girişte otomatik Arkadaş sekmesi KAPALI (`decideInitialMainView` web'de çağrılmıyor). Port ayrışık kalıyor: `setup_screen.dart` hâlâ sekmeli. **Yapılacak (mobil, `[Sonraki sürüm]` taslak PR):** `SetupModeCards`/`SetupLogo` ikizleri (KIcon kalktı: kartlar emoji, 12 Ara 2026), `mainView` home|local|live, misafir Arkadaş penceresi ana sayfada + "Şimdi değil", giriş varsayılanını KAPAT (+ `initial_main_view_parity_test`/golden kararı: fonksiyon web'de ölü, port kapatınca golden da emekli), `mobile/TESTING.md`. **YZ seviye açıklamaları (12 Ara 2026, kullanıcı kararı) — web+port AYNI trende, web TEK BAŞINA girmez** (`ai_level_parity_test.dart` web `aiLevel.ts`'i okuyor, ayrışırsa web CI `parite` işi düşer): Kolay `'Karşımda o kadar zor bir rakip istemiyorum diyorsanız doğru yerdesiniz.'` · Normal `'Ortalama bir oyuncuyum diyorsanız burası size göre.'` · Zor `'İyi oyuncuyum, genelde kazanırım diyorsanız bunu denemelisiniz.'`; dokunulacaklar: `src/utils/aiLevel.ts` `AI_LEVEL_PITCH`, `tests/smoke.spec.ts`, `TESTING.md`, `ai_level.dart` `aiLevelPitch`, `ai_level_parity_test.dart`, `setup_screen_test.dart`, `mobile/docs/testing-klig.md`. Ayrıntı: `docs/decisions/components.md` → `Setup`. |
| | #54 | **Kelime Avı — süreli kelime tahmin modu (Hamle Avı kardeşi)** | **FİKİR, KARARLAR VERİLDİ — KOD YOK (11 Ara 2026, kullanıcı).** 5 harfli kelimeyi renkli ipuçlarıyla tahmin et; süreli, rastgele kelime, seri + rekor (Hamle Avı kalıbı; herkese aynı günlük bulmaca DEĞİL). **Ad: "Kelime Avı"** — "Wordle" adı/yeşil-sarı-gri görünüm KULLANILMAZ. **Kararlar:** yalnız 5 harf; rekor = en uzun seri → eşitlikte seri içi tahmin ortalaması → o da eşitse toplam süre; süre ÖLÇÜMLE (5 dk tavanla başla, dağılıma göre daralt); **cevap havuzu = sözlükteki 5 harflilerin TAMAMI (5.745), hiçbir kelime ÇIKARILMAZ, düz RASTGELE, seviye YOK; her seride 2 PAS hakkı** (pas seriyi bitirmez, seriye sayılmaz; 11 Ara 2026 — seviye fikri iptal edildi). **WEB EKRANI YAZILDI (11 Ara 2026, dal `claude/optimistic-edison-jkn8w4`, PR AÇILMADI):** `components/KelimeAvi.tsx` + `utils/kelimeAvi.ts`/`kelimeAviStore.ts` + Setup girişi (`HamleAviButton`ın altında) + `verify-kelime-avi` (CI'da). **6 hamle · 5 dk (kelime başına) · seri başına 2 pas · PAS ÇIK'ın yanında · sanal 29 harfli klavye (+ masaüstünde fiziksel) · "Bir daha gösterme" → kısa Başla penceresi (Hamle Avı deseni).** **Tasarım kararları (kullanıcı, görsellerle):** simge 🔎 · ana sayfada iki buton alt alta · sonuç penceresi YOK, tahta-klavye arası satır + SONRAKİ › + TDK anlam kartı · Sil tuşu ⌫ kırmızı. Rekor YALNIZCA cihazda; sunucu kaydı/sıralama, `funnel_events` ölçümü, port ikizi YOK → ilk ölçümden sonra karar. **WEB CANLIDA (11 Ara, #1039, `e22da9b`). PORT YAZILDI (12 Ara 2026, taslak PR `[Sonraki sürüm] Kelime Avı (mobil port)` — merge EDİLMEZ, 1.1.9 treni):** `ui/kelime_avi/kelime_avi_screen.dart` + `util/kelime_avi.dart` + `storage/kelime_avi_store.dart` + Setup'ta ikinci giriş + `help_modal.dart` ayrı bölüm (web de ayrı `<Section>`a bölündü). Testler: `kelime_avi_parity_test` (web kaynağına karşı sabitler/klavye/maddeler/davranış) + `kelime_avi_screen_test` (11 akış). ⚠ Setup'ta ikinci düğme 393 pt @1,3'te OYUNU BAŞLAT'ı ilk kareden 19 px aşağı itti — `setup_screen_test` ikinci muafiyet (web ile aynı yerleşim, ürün kararı). **12 Ara 2026: kullanıcı web'de denedi, sorun yok ("ok"); iPad yatay düzeni düzeltildi (tahta yüksekliğe bağlı), yatay telefonda mevcut `LandscapeBlock` zaten çıkıyor.** **ÖLÇÜM (12 Ara 2026, kullanıcı: "funnel_events ile"): sunucu yarısı CANLIDA** (#1041, `20261212104835_funnel_kelime_avi.sql`: `kelime_avi` = cihaz başına ilk Başla, admin Huni v2 sütunu); **istemci + gizlilik (11) maddesi YAZILDI** (taslak PR `claude/funnel-kelime-avi-istemci`; port çağrısı `kelime_avi_screen.dart`ta, #1040'ta) — ayrıntı `docs/decisions/funnel-v2.md`. Sıradaki: sunucu rekoru-sıralama kararı (ilk ölçümden sonra) + mobil taslak PR #1040'ın 1.1.9 kesimi. Analiz: `docs/decisions/product-backlog.md` → "Kelime Avı" |

## Onuncu taşıma — Hata avı 2. tur 1-3. parça (17 Aralık 2026)

`ROADMAP.md` uyarı bandındaydı (137 KB / 120 KB) ve 4. parçanın raporu eklenecekti. Taşınanlar, başlıkları ve satırları DEĞİŞTİRİLMEDEN aşağıda: hata avı 2. turunun **1. parça (motor ve pariteler)**, **2. parça (SQL ve sunucu — KAPANDI, iki bulgu da canlıda)** ve **3. parça (web arayüzü — web yarıları `main`'de)** bölümleri. Açık kalan maddeler (taslak #1085: HA2-1 + HA2-2'nin Dart yarısı · taslak #1092: W1·W2·W6·W7 port yarıları · W6 eşiği `2026-10-02`) `ROADMAP.md`'de *"Hata avı 2. tur — 1-3. parça → ARŞİVDE"* başlığı altında kısa liste olarak duruyor; 4. parça orada. ⚠ Bu dosya bu taşımayla kendi uyarı bandına girdi (`reference` 260 KB): bir sonraki dokunuşta önce bayat anlatı budanmalı, hâlâ büyükse bir CİLT dondurulmalı.

## Hata avı 2. tur — 1. parça: MOTOR ve PARİTELER (17 Ara 2026) — **TEMİZ, 2 düşük bulgu, ikisi de düzeltmeye alındı (17 Ara, kullanıcı kararı)**

Kapsam: `06f7123..origin/main` (abefa68), motor dosyaları — `src/game/*` + `src/utils/` kural dosyaları (validator · ai · board · bag · ranking · leaguePoints · turkish · random · tiles · gameReducer · constants · types · onboarding · tutorialScript · aiLevel · liveDraft), `mobile/kelimeki_core/lib`, `supabase/functions/_game/` + `play-ai-turn`, canlıdaki `submit_move` / `check_turn_timeout` / `league_points_for` / `_km_*`. Yalnızca inceleme; kod değişmedi.

**Ölçümler (hepsi yeşil):** `verify-edge-engine-parity` · `verify-sql-engine-parity` · `verify-league-points` · `verify-swap-invariants` · `verify-tutorial-script` · `lint` geçti; `generate-golden-vectors` → **sıfır fixture farkı**; Dart `run_all` **6.926 kontrol, 0 hata**; port `tutorial_parity` / `tutorial_script` / `swap_limit_parity` / `ai_level_parity` testleri geçti. **Canlı gölge:** `move_shadow_diffs` tablosu BOŞ — 5 Eyl'den beri 12.388 gerçek hamle (vergili 1.633 · jokerli 610 · blokta rakip 1.259 · teslimli 121), SQL aynası ile istemci arasında **0 sapma** (`online_game_moves`teki 12.470 `play` ile karşılaştırıldı; fark 82 = sayacın ilk gün yarıdan başlaması). **Rastgele eylem koşumu** (400 oyun, 2/4 kişi, YZ karışık, dört seviye, 13 eylem türü): taş korunumu (=100) **0 ihlal**, negatif skor 0, istisna 0, "seçim > torba" 0.

**Elle doğrulanan, TEMİZ çıkan noktalar:** joker −10 dört kopyada (canlıda raf toplayan yalnız iki fonksiyon var, ikisi de `then 10 else` taşıyor; TS/Dart/ekranlar tek `rackEndTotal`dan geçiyor, `+ t.pts` artığı yok) · `maxSwapCount` dört kopyada (reducer TOGGLE+CONFIRM · Dart · SQL `exchange` · `play-ai-turn` `slice(0, bagCount)`) + YZ dilimi `kept` · oyun bitişi/pas sayacı aktif oyuncu sayısıyla (TS `advanceTurn`/`endGame` ↔ SQL birebir) · teslim (`SURRENDER` ↔ `check_turn_timeout`) · `liveDraft` TS ↔ Dart birebir · Edge `_game/` fonksiyon gövdeleri `src/` ile aynı (`calcScore`/`getFormedWords` farkı yalnız satır kırma) · Türkçe harf kuralı (motor dosyalarında native `toUpperCase`/`localeCompare` yok) · Dart `List.sort` kararsızlığı `rankPlayers`/`computeRanks`te indeks tie-break'iyle kapalı · `pickTopMove` rastgelelik sözleşmesi TS ↔ Dart aynı · `codec.dart` bilinmeyen `aiLevel` → Normal.

**Bulgular:**

- **HA2-1 · DÜŞÜK — swap modunda raf indeksleri kayıyor (reducer değişmezi UI'ya emanet; #24'ün kardeşi).** ⏳ **DÜZELTİLDİ, taslak PR #1085 `[Sonraki sürüm]` (17 Ara) — 21 Ara treninde merge.** `src/game/gameReducer.ts:479` (`PLACE_TILE`), `:573` (`SHUFFLE_RACK`), `:620` (`TOGGLE_SWAP_TILE` raf dışı indeksi kabul ediyor) + Dart ikizi `engine/reducer.dart` aynı. `swapSelection` raf İNDEKSİ tutuyor; swap modu açıkken `PLACE_TILE`/`SHUFFLE_RACK` rafı değiştirince seçim başka taşı gösterir ya da raf dışına düşer, `CONFIRM_SWAP` (`recallAll` taslağı rafın SONUNA ekler) kullanıcının seçmediği taşı değiştirir. Taş korunumu BOZULMUYOR (ölçüldü). *Tekrar üretme:* raf [A,B,C] → `TOGGLE_SWAP_MODE` → `TOGGLE_SWAP_TILE 2` (C) → `PLACE_TILE rackIndex 0` → `CONFIRM_SWAP` → C değil A değişir. Koşucuda 400 oyunun çoğunda tetiklendi (415 `PLACE_TILE`, 29 `SHUFFLE_RACK` kaynaklı). *Erişilebilirlik:* bugün **ulaşılamaz** — `App.tsx:1653/1905` ve `OnlineGameScreen.tsx:922/1153` swap modunda yerleştirmeyi, Karıştır düğmesi `!state.swapMode` bloğunda; port ekranlarında da 6 koruma var. *Öneri:* reducer'da `PLACE_TILE`/`MOVE_PLACED_TILE`/`SHUFFLE_RACK` swap modunda no-op, `TOGGLE_SWAP_TILE` `index >= rack.length`'i reddetsin. **Web + Dart motoru aynı PR + golden yeniden üretim** (yeni bir `reducer_crafted_*` fixture'ı); SQL/Edge ETKİLENMEZ (sunucu harf listesi alıyor). Veri kaskadı yok.
- **HA2-2 · DÜŞÜK (belge) — YZ seviyesi yorumları bayat.** ⏳ **Web yarısı DÜZELTİLDİ (17 Ara, PR #1084: `types.ts`, `ai.ts`, `ai-levels.md`); Dart yarısı (`types.dart`, `find_move.dart`) HA2-1'in tren PR'ına (#1085) bindi.** `src/game/types.ts:72` "Kolay = en iyi N=4" + "Zor … o güne kadar Normal'le aynı oynar" · `mobile/kelimeki_core/lib/src/model/types.dart:48` "o güne kadar Normal" · `src/utils/ai.ts:24` (`getWordPool` üstü) ve `find_move.dart:21` "Normal/Kolay 7" · `docs/decisions/ai-levels.md:410` "Kolay 4 · … havuz 2-7". Gerçek: Kolay N=8, havuz 2-5 (20 Eki 2026). Davranış etkisi yok; bir sonraki okuyanı yanıltır. *Öneri:* dört yorumu güncelle (motor dosyası yorumu → golden etkisiz, ama kural gereği yine koş).

**Yanlış pozitif (elendi):** (1) `play-ai-turn` `findAIMove`a seviye geçmiyor → Canlı oyunda YZ BİLEREK hep Normal (`ai-levels.md`: "Canlı oyunlar hep alansız"). (2) `league_points_for` bilinmeyen seviyede 0, TS'te Normal → `games.ai_level` CHECK kısıtı (`kolay/normal/zor/null`) bunu imkânsız kılıyor. (3) Edge `calcScore`/`getFormedWords` "farklı" → yalnız biçim.

**Kapsam dışı bırakılan / sonraki parçaya devredilen:** `OnlineGameScreen`'in koltuğa sabitleyen sarmalayıcısı (`:240-245`, taslak taşların `owner`ı) → 3. parça (web UI). Bulmaca motorları (`hamleAvi`/`kelimeAvi`/`harfAgi`) listede yoktu, okunmadı. Gölge sayacında `teslim_var` kapsaması ince (121 hamle) — bulgu değil, not.

## Hata avı 2. tur — 2. parça: SQL ve SUNUCU (17 Ara 2026) — **KAPANDI: 2 bulgu (1 orta, 1 düşük), ikisi de DÜZELTİLDİ ve CANLIDA (17 Ara, kullanıcı kararı)**

Kapsam: `06f7123..origin/main` (70fe52b) — 111 migration + `_game/` dışındaki Edge Function'lar. İnceleme CANLI gövde üzerinden (`pg_get_functiondef`), yalnızca okuma ve `begin … rollback`; canlıya hiçbir şey yazılmadı. 1. parçanın ölçtükleri (kural paritesi, joker −10, `maxSwapCount`, `league_points_for`, gölge aynası) ve 16 Ara code review'unun kayıtları (advisor uyarıları, `anon`a açık üç `admin_*`, telemetri tablolarının `with check (true)`'su, CRON_SECRET, kimlik alanı tetikleyicileri) YENİDEN yazılmadı.

**Envanter (temiz):** `list_migrations` ↔ repo **321 = 321**, sürüm+ad listesinin md5'i birebir. `verify_jwt:false` canlıda tam SEKİZ fonksiyon, kök `CLAUDE.md` listesiyle birebir. Son 30 saatte `net._http_response` (görünen ~6 saat) **0 × 401** — bugünkü `notify-your-turn` fail-closed geçişinden sonra onu çağıran iki SQL yolu (`_notify_your_turn`, `_notify_game_started`) Vault başlığını taşıyor.

**Bulgular:**

- ✅ **DÜZELTİLDİ, CANLIDA** (migration `20261217151433_search_users_for_friend_tr_case.sql`; kendi küçük harfli adıyla bulunan profil 154/160 → 160/160, `proacl` aynı). **HA2-S1 · ORTA (Türkçe) — arkadaş aramada İ/I/ı: küçük harfle yazan kişi büyük İ/I'lı takma adı BULAMIYOR.** Canlı `search_users_for_friend` (son tanım `20261002093109_search_users_for_friend_last_name.sql`; desen 26 Tem'den beri) `display_name/first_name/last_name ilike '%' || p_query || '%'` kullanıyor; veritabanı `en_US.UTF-8`, yani `ilike` Türkçe değil. *Ölçüldü:* `'İlker' ilike '%ilk%'` → **false** (`lower('İ')` iki karakter: `i` + birleşik nokta), `'IŞIK' ilike '%ışık%'` → **false**, `'Işıl' ilike '%ışıl%'` → **false**. Canlıda takma adında büyük İ/I olan **6 profilin 6'sı** kendi takma adının küçük harfli (`tr_lower`) hâliyle hiçbir alandan bulunamıyor (160 profil; herhangi bir ad alanı sayılırsa 8). *Tekrar üretme:* takma adı `İrem` olan bir hesap → başka hesaptan "Ara & Ekle"ye `irem` yaz → sonuç yok. *Öneri:* dört koşulu `public.tr_lower(col) like '%' || public.tr_lower(trim(p_query)) || '%'` yap (aynı veritabanında `tr_lower` zaten var, `check_nickname_available`/`nickname_status` onu kullanıyor) ve `%`/`_`'yi kaçır. **Yalnız SQL, imza/dönüş tipi değişmez** → web/port/kurulu sürümler etkilenmez. Veri kaskadı yok.
- ✅ **DÜZELTİLDİ, CANLIDA** (`notify-your-turn` v8, `verify_jwt: false` korundu; metin: *"X süre aşımıyla oyundan çekildi — 4 kişilik oyunda sıra sende."*; elle kontrol maddesi `mobile/docs/testing-bildirimler.md`). **HA2-S2 · DÜŞÜK (bildirim metni) — 4 kişilik oyunda çekilen oyuncudan sonra gelen "sıra sende" bildirimi "<çekilen oyuncu> hamlesini yaptı" diyor.** `check_turn_timeout` önce `online_game_moves`'a çekilenin `player_user_id`'siyle bir `action = 'surrender'` satırı yazıyor, sonra `current`'ı ilerletiyor; `online_game_states_notify_turn` tetikleyicisi → `notify-your-turn` (`supabase/functions/notify-your-turn/index.ts:92-134`) "son hamle"nin sahibini `actorName` alıyor ve `action`'a hiç bakmıyor. *Ölçüldü:* canlıda 4 kişilik oyunlarda **5** `surrender` satırı, beşinin de ardından oyun sürmüş (2 kişilikte 77 satır, hiçbiri sürmüyor — oyun bitiyor, tetikleyici `is_game_over`'da çıkıyor). *Tekrar üretme:* 4 kişilik Canlı oyunda sırası gelen bir insan süresini doldursun → sonraki insan oyuncunun bildirimi "X hamlesini yaptı" der. *Öneri:* `select('player_user_id, action')`; `action = 'surrender'` ise metin "X oyundan çekildi — sıra sende." gibi bir şey (metin kararı kullanıcının). **Yalnız Edge**, deploy'da `verify_jwt: false` AÇIKÇA geçilmeli (sekizli listede). SQL/web/port/veri değişmez.

**Elenenler (ölçüldü, bulgu DEĞİL):**
- *Rastgele oyun yarışları* (`create/accept/cancel/leave_random_game`, `take_random_seat`, `_random_preflight`, `respond_to_game_invite`): kilit sırası davet → rastgele, her yeniden kontrol `for update` altında. Canlıda boş koltuklu aktif oyun 0, koltuğu dolu bekleyen ilan 0, durumsuz aktif oyun 0, yinelenen davet 0.
- *Repo ↔ canlı gövde kayması:* normalize edilince yalnız `submit_move`/`check_turn_timeout` farklı, ikisini de `replace` yamalı migration'lar açıklıyor (ilk ölçümdeki 44 fark benim normalizasyonumdan, üçü Python'un `lower('İ')`'sinden — tekrar ölçüldü, md5'ler birebir).
- *Edge deploy ↔ repo:* rozet sayacı beş fonksiyonda canlı (iOS ≥1.1.2 cihazlarda `badge_count > 0` görülüyor); `feedback-reply`/`admin-send-message` canlı sürümü 29 Eyl commit'iyle birebir ("Kelimeki Destek", destek notu yok — deploy commit'ten ~70 dk ÖNCE yapılmış, içerik aynı). Gönderen seçimi: iki insan-maili `KELIMEKI_SUPPORT_SENDER`, kalan 11 fonksiyon noreply@ + `buildNoReplyNoticeHtml()`. Tek ayrıntı: `notify-admin-alerts`'in canlı `push.ts`'i rozet öncesi sürüm — yönetici uyarısı rozeti artırmıyor; yalnız admin'i etkiliyor, bilerek yazılmadı.
- *SQL → Edge çağrıları:* `net._http_response`'ta 0 × 401; başlık taşımayan iki yol (`check_turn_timeout` → `notify-turn-timeout-surrender`, `_notify_welcome_email`) hedefleri CRON_SECRET istemediği için tutarlı. Beş cron işinin beşi de başlıklı.
- *Native `lower`/`ilike`:* `is_valid_word` İ/I'yı önceden çeviriyor; `word_meaning`'e istemci `trLower`'lı veriyor; `kelimeki_points('IŞIK')` = 7 ≠ 9 ama yalnız küçük harfli migration sabitleriyle çağrılıyor; `log_funnel_event`/`admin_funnel` kanal adlarında (ASCII) zararsız.
- *İki yönlü arkadaşlık satırı* (6 çift, hepsi kabul edilmiş): silme iki yönü de siliyor, zararsız. `unblock_user` açık şikâyeti geri çekmiyor — `BlockedUsersModal` bunu açıkça söylüyor, tasarım.
- *`record_visibility_probe` iki aşırı yüklemesi* (11/15 argüman, varsayılansız): belirsizlik yok.
- *İnsan koltukları:* boş/null `user_id` yok. `_award_league_rewards` `on conflict` ile idempotent.
- *Kilitli kalan aktif oyunlar:* 24 aktif Canlı oyunun 7'si `turn_deadline`'ı 7+ gün geçmiş (en eskisi 56 gün), hiçbir katılımcı süre sonrası uğramamış. Bu tembel zaman aşımı TASARIMI ("Cron/arka plan job'u YOK", `docs/decisions/live-game.md`); rastgele ilan tavanı yalnız `pending`'i saydığından kimseyi de bloklamıyor. Bir sweep cron'u istenirse ayrı bir ürün kararı.
- *`handle_new_user` yedek adları* (`ad soyad` boşluklu / e-posta yerel kısmı) takma ad CHECK'ini/benzersizliğini ihlal edebilir — ama iki istemci de kayıtta `display_name`'i her zaman gönderiyor; aynı anda aynı takma adla iki kayıt yalnız genel bir 500 alır. Ölçülebilir vaka yok.

**Kaskad/karma değişiklik gerektiren bulgu YOK** — HA2-S1 yalnız SQL, HA2-S2 yalnız Edge. **Sıradaki: 3. parça — web arayüzü** (1. parçadan devreden `OnlineGameScreen` koltuk sarmalayıcısı dahil).

## Hata avı 2. tur — 3. parça: WEB ARAYÜZÜ (17 Ara 2026) — **8 bulgu (1 orta, 7 düşük); yalnız web olan dördü (W3·W4·W5·W8) DÜZELTİLDİ (PR #1089); W1·W2·W6'nın web yarısı PR #1090'da (2a), port yarıları sürüm treni taslağında; W7 ayrı PR (2b)**

Kapsam: `06f7123..origin/main` (fb3885a) — (a) `OnlineGameScreen.tsx` + `App.tsx` ortak desenleri, (b) `src/components` · `src/hooks` · `src/lib` · `App.tsx` (81 dosya), (c) `src/utils`'in motor DIŞI dosyaları. Yalnızca inceleme; kod değişmedi, canlıya yazılmadı. 1. ve 2. parçanın ölçtükleri yeniden ölçülmedi.

**Ölçümler:** `lint` geçti · 27 UI doğrulayıcısı (`verify-recent-game-avatars` … `verify-kelime-avi`, `verify-auth-user-identity`, `verify-error-messages`, `verify-sw-update-loop`, `verify-chunk-reload`, `verify-random-games`, `verify-live-draft`, `verify-chat-read`, `verify-shared-realtime` dahil) hepsi 0 çıkış kodu · `npm run test` (Playwright) **97/97** geçti · kaynak taramaları: native `toUpperCase`/`toLowerCase`/`localeCompare` (kapsamdaki 81 dosya + motor dışı utils), ham `err.message`, `user` nesnesine bağlı effect, `add`/`remove` dinleyici çifti, `fixed inset-0` pencerelerde `useModalA11y`.

**1. parçadan devreden madde — ELENDİ (temiz):** `OnlineGameScreen.tsx:240-246` sarmalayıcısı. `PLACE_TILE` taşı `owner: state.current` ile yaratıyor (`gameReducer.ts:494`); sarmalayıcı `current`'ı koltuğuma çevirip çağırdığı için sıra rakipteyken konan taslak da `owner = mySlot` alıyor, `RECALL_CELL`/`RECALL_ALL`/`SHUFFLE_RACK`/`TOGGLE_SWAP_MODE` da benim rafıma işliyor; `SYNC_ONLINE_STATE` sarmalanmıyor. Taslağın kalıcı kaydı `owner`'ı taşıyor (`liveDraft.ts:93/124`), sahibi olmayan eski kayıt yalnız rengi `currentColor`'a düşürür. Doğrulama `mySlotIndex`'le (`:1209`), gönderim `canAct` (sıra bende) kapısının arkasında `state.current`'la (o anda ikisi eşit). Tek kusur bayat bir yorum: `:881-884` "sıra değişince taslak taşlar rafa döner" diyor, 5 Kasım 2026'dan beri taslak korunuyor (bulgu değil, yorum).

**Bulgular:**

- 🟡 **WEB YARISI PR #1090'DA (17 Ara, 2a — `refresh` başına başlama sırası; uygulanmış en büyük numaradan küçük yanıt hiçbir şeye dokunmaz, YZ/zaman aşımı tetiklemesi dahil). Port yarısı taslak #1092 (sürüm treni).** **HA2-W1 · DÜŞÜK — Canlı ekranda üst üste binen iki senkrondan GEÇ dönen ESKİSİ yeniyi eziyor (sıra sayacı geri gidebiliyor).** `OnlineGameScreen.tsx:614-704` (`refresh`) + `gameReducer.ts:986` (`SYNC_ONLINE_STATE`); port ikizi `online_game_screen.dart:905` (`_refresh`) aynı. `refresh` beş kaynaktan tetikleniyor (Realtime · `visibilitychange`/`focus`/`online` · 10 dk aralık · `syncAfterSubmit` · otomatik yeniden deneme) ve aralarında sıra/nesil kapısı YOK; reducer da `turn_count`ı yalnız `!==` ile karşılaştırıp geri giden bir durumu da uyguluyor (port `>` ile `turnAdvanced`ı hesaplıyor ama durumu yine uyguluyor). *Tekrar üretme (yapısal):* ön plana dönüş senkronu A uçuştayken rakip oynasın → Realtime senkronu B yeni durumu getirsin → A (eski, hamle öncesi) B'den SONRA dönsün → ekran rakibin hamlesini geri alır, `current` rakibe döner, OYNA kapanır; yeni bir olay (ön plan / 10 dk tarama / Realtime) gelene kadar öyle kalır. Mobil ağdaki gecikme dalgalanmasında mümkün; sahada **ölçülmedi** (bu sınıf `client_errors`a iz düşürmez). *Öneri:* `refresh` başına artan bir sayaç, dönüşte "ben en son başlatılan mıyım" kontrolü — `LiveGamesTab`'ın `loadSeqRef`'i (11 Eki 2026, aynı sınıfın "Ayrıl" vakası) hazır desen (ya da reducer'da `publicState.turn_count < state.turnCount && !is_game_over` ise yok say). **Web + port birlikte** (portta `_refresh`), port yarısı **sürüm treni**. Motor değişirse golden + `reducer_sync` fixture'ı.
- 🟡 **WEB YARISI PR #1090'DA (17 Ara, 2a — toggle yerine ekranın sarmalayıcısında `EXIT_SWAP_MODE`: karar reducer'da GÜNCEL state üzerinde, `stateRef` okumak aynı yarışı taşırdı; motora action EKLENMEDİ). Port yarısı taslak #1092 (sürüm treni).** **HA2-W2 · DÜŞÜK (teorik) — başarılı taş değiştirmeden sonra swap modu bir "aç/kapa" ile kapatılıyor; araya senkron girerse mod YENİDEN AÇILIR.** `OnlineGameScreen.tsx:1564` `dispatch({ type: 'TOGGLE_SWAP_MODE' })`; port `online_game_screen.dart:1294` aynı sıra (yorumu riski biliyor ama yalnızca `_syncAfterSubmit` için). `submitMove` dönmeden önce bir senkron (Realtime yankısı ya da o pencerede başlamış bir ön plan senkronu) `turnAdvanced` ile `swapMode`'u zaten `false` yaptıysa toggle onu `true`'ya çevirir; sarmalayıcı `current`'ı koltuğuma sabitlediği için reducer bunu kabul eder, sonraki `syncAfterSubmit` aynı `turn_count`la geldiğinden modu KORUR → rakibin sırasında "Değiştireceğin taşları seç" yazan açık bir swap modu (gönderim `canAct`'le kapalı, yani zarar yalnız görsel/kafa karışıklığı). Pencere = commit ile RPC yanıtı arası, pratikte çok dar; **ölçülmedi**. *Öneri:* toggle yerine koşullu kapat (`if (stateRef.current.swapMode)`) ya da ayrı bir "swap modundan çık" — reducer'a action eklemek motor değişikliği sayılır, koşullu dispatch yeterli. **Web + port birlikte**, port yarısı **sürüm treni**.
- ✅ **DÜZELTİLDİ (17 Ara, PR #1089 — `addEventListener` geri, gerekçe yorumuyla).** **HA2-W3 · ORTA (rozet zinciri, REGRESYON 12 Ara 2026) — ana sayfa kartlarının rozeti arka plandan dönüşte TAZELENMİYOR: `visibilitychange` dinleyicisi kaldırılıyor ama hiç EKLENMİYOR.** `src/components/Setup.tsx:518-531`: temizlemede `document.removeEventListener("visibilitychange", onVisibility)` duruyor, `addEventListener` satırı yok. #1045 (`833a15ee`, "Setup ana sayfası: dört kart") `awayReturn` bağlantısını sökerken ekleme satırını da sildi (`git show 833a15ee -- src/components/Setup.tsx`); öncesinde (#441'den beri) vardı. Kalan tetikleyiciler: Realtime (`subscribeMyOnlineGames` — arka planda askıya alınan sokette kaçan olay tekrar oynatılmaz) + `window` `focus`/`online`. *Ölçüldü (kaynak taraması):* `src/` genelinde `add`/`remove` sayısı tutmayan tek bileşen dinleyicisi bu (diğer üç uyuşmazlık `main.tsx`/`pwa.ts`'in ömür boyu modül dinleyicileri, bilinçli). *Etkisi:* telefonda (özellikle iOS Safari/PWA, uygulama değiştirip dönmek `focus` üretmeyebiliyor) arka plandayken gelen davet / "sıra sende" / biten oyun haberi **ana sayfa kartlarının rozetine** (`SetupModeCards` ← `liveActionCount` + `finishedUnseen`) yansımıyor; aynı anda `useAppIconBadge` (`:108`, dinleyicisi YERİNDE) uygulama ikonunu doğru güncelliyor → **zincirin iki seviyesi birbirinden ayrışıyor** (ikon "1", kart rozetsiz). Bir sonraki Realtime olayına, ağ dönüşüne ya da sayfayı yeniden açmaya kadar sürer. *Tekrar üretme:* telefonda girişli ana sayfayı aç → uygulamayı arka plana al → başka hesaptan bir Canlı davet gönder → dön: kart rozeti gelmez (ikon rozeti gelir). *Öneri:* tek satır — `document.addEventListener("visibilitychange", onVisibility);` geri. Kalıcı kapı için `verify-auth-user-identity`'nin kaynak taraması desenine bir "add/remove çifti" taraması eklenebilir. **Yalnız web** (port ana sayfası kendi yaşam döngüsünü dinliyor; port ikizi GEREKMEZ), mobil derleme tetiklemez.
- ✅ **DÜZELTİLDİ (17 Ara, PR #1089 — sıra/son tarih ve ikinci tur `await`'lerinden sonra `seq` kapısı).** **HA2-W4 · DÜŞÜK — `LiveGamesTab`'ın sıra numarası kapısı yalnız İLK `await`'ten sonra bakılıyor; sıra/son tarih aşamasında yok.** `src/components/LiveGamesTab.tsx:913-916` kapı var; `:961-965` (`fetchOnlineGameTurns`/`Glances`) ve `:1011-1015` (ikinci tur) sonrasında `seq !== loadSeqRef.current` kontrolü YOK → bayat bir yüklemenin `setTurns`/`setGlances`/`reportActionCount`'ı daha yeni yüklemenin listesinin üstüne düşebilir: liste yeni, "sıra sende" ve süre eski; `onActionCount` → Setup kart rozeti eski sayıyla yazılır. *Tekrar üretme (yapısal):* A yüklemesi listeyi alıp sıra sorgusuna geçsin → B (ör. Realtime) başlasın ve iki aşamasını da bitirsin → A'nın sıra yanıtı geç dönsün. Pencere dar (iki ardışık RTT), etkisi bir sonraki yüklemeye kadar; **ölçülmedi**. *Öneri:* her `await`'ten sonra `cancelledRef` kontrolünün yanına `seq` kontrolü (üç satır). **Yalnız web**; port `live_games` ekranı ayrı yazılmış — aynı soru orada da sorulmalı (4. parçaya not).
- ✅ **DÜZELTİLDİ (17 Ara, PR #1089 — beş pencereye `useModalA11y` + `role`/`aria-*`; Esc: Tekrar Oyna'nın gönderim/gönderildi aşamasında ve mesajlaşma tanıtımında KAPALI, orada çıkış düğmeleri oyundan da çıkıyor / tanıtımı işaretliyor).** **HA2-W5 · DÜŞÜK (erişilebilirlik, App ↔ Online desen ayrışması, ESKİ) — Canlı ekranın satır içi onay pencerelerinde `useModalA11y` YOK.** `App.tsx:1134-1135` "Sınır İhlali!" ve "Pas Geçiyorsun!" pencerelerini `useModalA11y` + `role="dialog"`/`aria-modal`/`aria-label` ile kuruyor; `OnlineGameScreen.tsx`'teki ikizleri (`:1870` Sınır İhlali, `:1906` Pas) ve yalnız orada olan üç pencere (`:1934` Tekrar Oyna, `:2052` mesajlaşma tanıtımı, `:2074` yeni mesaj) ne hook'u ne `role` niteliğini taşıyor (dosyada `useModalA11y` sıfır kez geçiyor). *Etkisi:* klavye/ekran okuyucu kullanıcısında odak pencereye taşınmıyor, Esc kapatmıyor, odak arkadaki tahtada kalıyor; fare/dokunmatikte fark yok. *Tekrar üretme:* masaüstünde Canlı oyunda vergili bir hamle kur → OYNA → Tab: odak pencereye değil arkadaki düğmelere gider; Esc bir şey yapmaz (yerel oyunda aynı adım odağı pencereye alır). *Öneri:* App.tsx'teki iki satırı ve dört niteliği beş pencereye uygula. **Yalnız web**; port `KDialogCard` ile zaten odaklı. Tabandan önce de böyleydi (bulgu bu geçişin regresyonu değil).
- 🟡 **WEB YARISI PR #1090'DA (17 Ara, 2a — `decideChatRead`e `gameCreatedAt`; eşik `CHAT_READ_SERVER_SINCE = 2026-10-02`, önerilen 23 Eyl DEĞİL: port sunucuya damga yazmaya #649 ile 1 Eki'de başladı, 23 Eyl–1 Eki arası kurulup yalnız eski mobilde okunan oyunlar yanlışlıkla "okunmamış" görünürdü. Kalan risk: hâlâ 1.1.1 ve öncesini kullanan cihazda okunan YENİ oyun web'de bir kez okunmamış görünebilir — zararsız yön). Port yarısı taslak #1092 (sürüm treni).** **HA2-W6 · DÜŞÜK — bir Canlı oyunu İLK kez açmadan önce rakibin yazdığı mesajlar "okundu" sayılıyor (kırmızı nokta çıkmıyor).** `src/utils/chatRead.ts` `decideChatRead` (`known === null` dalı: sunucuda da cihazda da damga yoksa tohum = en son mesaj, `unread: 0`); port ikizi `mobile/app/lib/src/util/chat_read.dart:117` aynı. Bu dal 23 Eyl 2026'da sunucu tablosu (`online_game_chat_reads`) devreye girerken **eski oyunların geçmişi** okunmuş sayılsın diye bilerek bırakıldı; ama o tarihten SONRA kurulan bir oyunda "iki yerde de damga yok" = "bu oyunu hiç açmadım" demek, yani tam da migration'ın kapattığı şikâyetin (1) numarası (*"mesajlaşma üstünde numara yoktu ama tıkladığımda yeni yazdığı 2 mesaj olduğunu gördüm"*) yeni oyunlarda hâlâ yaşıyor. Popup da çıkmaz (yalnız Realtime dalı açar). *Ölçüldü (canlı, yalnız SELECT):* 24 Eyl'den beri kurulan oyunlarda 720 (oyun × katılımcı) çiftinin **23**'ünde rakibin mesajı katılımcının İLK hamlesinden önce yazılmış (üst sınır — oyunu hamlesiz açmış olabilir). *Tekrar üretme:* A, B'yi davet etsin → B kabul etsin ama oyunu açmasın → A sohbete yazsın → B oyunu ilk kez açsın: Mesajlaşma düğmesinde nokta yok. *Öneri:* tohum dalını oyunun kuruluş tarihine bağla — `online_games.created_at` ≥ 23 Eyl 2026 ise `known = null` → bütün yabancı mesajlar okunmamış (`decideChatRead`e `gameCreatedAt` girdisi). **Web + port birlikte** (`chat_read.dart` + `verify-chat-read` + port testi), port yarısı **sürüm treni**.
- **HA2-W7 · DÜŞÜK (bugün) → ORTA (#51 açılınca) — Hamle Avı cihaz deposu hesaba bağlı DEĞİL; aynı cihazda hesap değişince önceki hesabın rekoru/görülen/çözülen kümesi yeni hesabın SUNUCU satırına birleşir.** `src/utils/hamleAviStore.ts:8` anahtar `kelimeki:hamle-avi:v1` (kullanıcı kimliği yok); `HamleAvi.tsx:153-158` açılışta `mergeWithServer(server)` → `reportHamleAvi(...)`; sunucu `hamle_avi_report` yalnız İLERİ gider (`greatest(best_streak)` + küme birleşimi, `20261103111854_hamle_avi_stats.sql:56-59`), yani bulaşma GERİ ALINAMAZ. `signOut` (`api.ts:4046`) bu anahtarı temizlemiyor. Port ikizi `mobile/app/lib/src/storage/hamle_avi_store.dart:14` (`hamle_avi_v1`) aynı. *Tekrar üretme:* A hesabıyla Hamle Avı'nda seri 5 yap → çık → B (yeni hesap) ile gir, Hamle Avı'nı aç → B'nin rekoru 5, A'nın gördüğü bulmacalar B'de "görülmüş". *Ölçüldü (canlı, SELECT):* 27 satır; 2-500 görülenli hesaplar arasında birebir aynı küme taşıyan çift **0** → sahada iz yok. Bugün etkisi yalnız kişinin kendisine görünüyor (Gizlilik §2 "yalnızca size görünür"); **ROADMAP #51 (k-lig Hamle Avı sekmesi, birincil ölçüt `best_streak`) açılınca sıralamayı bozan bir veri hatasına dönüşür** — sekmeden ÖNCE kapanmalı. Misafir → giriş geçişinde aktarım muhtemelen İSTENEN davranış (misafirin tek kaynağı cihaz) — o yüzden öneri "silmek" değil: depoya `owner` (kullanıcı kimliği ya da `guest`) yaz; farklı bir hesabın deposu yeni hesaba birleşmesin, misafir deposu ilk girişte bir kez sahiplensin. Kelime Avı/Harf Ağı depoları (`kelime-avi:v1`, `harf-agi:v1`) sunucuya rekor GÖNDERMİYOR (yalnız anonim olay tablosu) → etkilenmez. **Web + port birlikte**, port yarısı **sürüm treni**.
  - 🟡 **WEB YARISI PR #1091'DE (17 Ara, 2b — depoya `owner`; `claimHamleAviFor` ekran ilk okumadan önce: sahipsiz/misafir deposu girişli hesapça BİR KEZ sahiplenilir, başka hesabın deposu sıfırlanır — o hesabın verisi zaten sunucusunda; tanıtım tercihi korunur; `verify-hamle-avi` §4). Kalan: sahip alanından ÖNCE yazılmış bir depoyu ilk açan hesap sahiplenir (eski A deposu + ilk kez B → B'ye geçer; sahada iz 0, kabul). Port yarısı taslak #1092 (sürüm treni).**
- ✅ **DÜZELTİLDİ (17 Ara, PR #1089 — arama `iptal` bayrağı; `loadMore` kilidi güncelleyiciden ref'e taşındı).** **HA2-W8 · DÜŞÜK — arkadaş aramasında geç dönen ESKİ sorgunun sonucu yeni sorgunun üstüne yazılıyor.** `src/hooks/usePlayerDirectory.ts:34-48`: temizleme yalnız 350 ms'lik zamanlayıcıyı iptal ediyor; zamanlayıcı ateşledikten sonra uçan `searchUsersForFriend` isteği iptal edilmiyor, dönüşte koşulsuz `setResults(r)`. *Tekrar üretme (yapısal):* "Ara & Ekle"ye `ali` yaz, 0,4 sn bekle (istek uçtu) → bir harf sil/ekle (`al`/`alim`), 0,4 sn bekle → ilk istek ikinciden SONRA dönerse liste kutudaki metne değil önceki metne ait kalır. Mobil ağda mümkün; **ölçülmedi**. *Öneri:* effect içinde `let iptal = false` + temizlemede `iptal = true`, `then` içinde `if (iptal) return` (LiveGamesTab'ın `cancelledRef` deseni). Yan not: `loadMore` ağ çağrısını bir `setLoadingMore` GÜNCELLEYİCİSİNİN içinden yapıyor — React StrictMode/geliştirmede güncelleyici iki kez koşar ve aynı sayfa iki kez istenir (üretimde tek koşar, zararsız; yine de güncelleyici saf olmalı). **Yalnız web**; port `friends_modal.dart` 4. parçada aynı soruyla okunmalı.

**Küçük notlar (bulgu sayılmadı) — ✅ üçü de PR #1089'da düzeltildi (`refreshProfile` `null`'da ve hesap değiştiyse yazmıyor; passkey listesi tazelenemezse hata yazmıyor — ilk yükleme `[]`'i zararsız çıktı, boş liste için metin yok; yorum güncellendi):** (1) `useAuth.tsx` `refreshProfile` ağ hatasında `fetchMyProfile` `null` döndürünce profili `null`'a çeviriyor (ad/avatar bir sonraki yüklemeye kadar kaybolur) — "bilmiyorsak son bilineni koru" doktrinine aykırı, tabandan beri böyle. (2) `PasskeySection.tsx:43` liste okunamazsa `[]` yazıyor ("passkey'in yok" der); `:66` ekleme başarılı olup liste yeniden okunamazsa hem "eklendi" hem hata metni görünür. (3) `OnlineGameScreen.tsx:881-884` yorumu 5 Kas 2026 taslak kuralından önceki davranışı anlatıyor.

**Elenenler (ölçüldü, bulgu DEĞİL):**
- *Koltuk sarmalayıcısı* — yukarıda, temiz.
- *App.tsx ↔ OnlineGameScreen sürükleme/joker/ghost click:* `beginDrag`…`handleCellClick` yorumsuz karşılaştırıldı; fark yalnız `canAct` ↔ `canEdit` (Canlı'da sıra dışı taslak, bilinçli) ve `openMeaning`'in yeri. `swallowNextClick` iki dalda da (`tapPlacedTile` + sürükleme bitişi) var.
- *Swap indeks sınırı:* `handleConfirmSwap` sınır dışı indekste gönderimi iptal ediyor (`:1554`), `SYNC_ONLINE_STATE` raf değişince seçimi düşürüyor. Reducer yarısı HA2-1'de (#1085).
- *Çift gönderim:* OYNA/Pas/Değiştir `busy` + `move_id` (hamleye bağlı anahtar) ile korunuyor; Rastgele kabul `busyId`.
- *Native harf/sıralama:* yalnız `AdminDashboard` (`localeCompare(…, 'tr')` ve ISO tarih karşılaştırması) ve `visitTracking`/`funnelEvents`/`adminGroups`'ta ASCII kanal adlarının `toLowerCase`'i — zararsız.
- *Ham `err.message`:* `FriendInvitePage` yalnız P0001 (sunucunun Türkçe reddi, bilinçli), `AccountSettingsModal` kendi `trDateToIso` metni, `MemberMessageModal` yalnız admin panelinden açılıyor (kapsam dışı).
- *`user` nesnesine bağlı effect:* yok (`verify-auth-user-identity` + elle tarama).
- *Setup ↔ LiveGamesTab devam eden oyun kartı:* sınıflar birebir (`gap-2.5`, `text-[15px] … tracking-[1px]`, `mt-1.5` süre satırı).
- *Rozet zincirinin geri kalanı:* `countPendingActions` tek kaynak, `null` = bilinmiyor doktrini üç tüketicide de uygulanıyor; `useAppIconBadge` dinleyicileri yerinde (sorun yalnız HA2-W3).
- *Rastgele Oyunlar şeridi:* `inflight` + 8 sn alt sınır + `null`'da listeyi koruma doğru; hook'lar erken `return`'ün üstünde.
- *iOS form yakınlaştırması:* `index.css:22` `16px !important` geçerli; yeni `input`lerde satır içi `font-size` yok (yalnız onay kutusu boyutu).
- *Mesaj gönderimi:* `sending` kilidi + `friendlyErrorMessage`.
- *Bulmacalar (Hamle Avı/Kelime Avı/Harf Ağı):* `verify-hamle-avi`/`verify-kelime-avi`/`verify-harf-agi` geçti; `pickNext` rastgele + "önce görülmemiş" doğru; Kelime Avı/Harf Ağı yalnız cihaz + anonim olay (HA2-W7'den etkilenmez).
- *`swUpdate`/`chunkReload`/`awayReturn`:* doğrulayıcıları geçti; `awayReturn` artık yalnız `LiveGamesTab`'da, orada `add`/`remove` çifti tam.

**Karma (web + port) bulgular — sürüm treni:** HA2-W1, W2, W6, W7. **Yalnız web:** W3 (orta — tek satır, öncelik), W4, W5, W8. Kaskad/migration gerektiren bulgu YOK. **Sıradaki: 4. parça — mobil port UI** (ayrı oturum; W4/W8'in port ikizleri — `live_games` yükleme sırası, `friends_modal` arama yarışı — orada okunmalı).
