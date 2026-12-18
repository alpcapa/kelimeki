# Kelimeki — Claude Code Rehberi

## Proje Nedir?

Türkçe kelime oyunu. 13×13 tahtada köşe bölgeleriyle oynanan özgün bir mekanik. React + TypeScript, Vite ile build edilir, Vercel'e deploy edilir. Backend opsiyonel — Supabase env değişkenleri yoksa uygulama tamamen offline çalışır.

## Durum Sorusu — önce grep (18 Ara 2026)

⚠ **"X bitti mi / ne bekliyor" türü bir soruda cevaplamadan ÖNCE `grep -rn "<konu>" ROADMAP.md docs/decisions/`; en yeni TARİHLİ satır geçerlidir, çelişen eski satırı söyle ve bayat say.** Tek bir bölümü ya da kesilmiş (`cut`) satırı okuyup cevaplama — bu depoda iki kez yanlış "yapılmadı" cevabı doğurdu (code review 4-5. aşama, `CRON_SECRET`).

## Tech Stack

- **UI:** React 18 + TypeScript
- **Build:** Vite 5
- **Stil:** Tailwind CSS (nömorfik tasarım dili)
- **Backend (opsiyonel):** Supabase (auth, lider tablosu, istatistik, kelime anlamları)
- **Deploy:** Vercel

## Komutlar

```bash
npm run build   # TypeScript derleme + üretim build
npm run dev     # Geliştirme sunucusu
npm run preview # Üretim derlemesini yerelde önizle
npm run lint    # tsc --noEmit (ayrı bir ESLint kurulumu yok)
npm run test    # Playwright duman testleri (tests/*.spec.ts)
npm run generate-golden-vectors  # Flutter portu parite fixture'ları (bkz. "Flutter / Mobil Port")
npm run generate-meanings-db     # Flutter portu için meanings.json → SQLite asset'i
# Diğer ~50 doğrulayıcı/üretici betik (verify-*, generate-*, simulate-*, measure-*, build:dict …) ve ne kilitledikleri:
#   docs/decisions/komutlar.md  (tam liste: package.json → scripts). Bir alana dokunurken ilgili verify-* betiğini oradan bul.
```

⚠ **Web CI mobil testleri de koşuyor** (`web-ci.yml` → `parite` işi): mobil testlerin bir bölümü web KAYNAK dosyalarını okuyor, yani saf bir web değişikliği bir mobil testi düşürebilir. **Mobil testlere `mobile/` dışından yeni bir dosya okutursan o yolun `web-ci.yml`in `paths` listesinde karşılığı olmalı.** `ios-screenshots.yml` BİLEREK ayrı bir iş akışı (ona "yönelim ölçümü" işi EKLEME). Tam metin: `.claude/rules/ci-ve-testler.md`.

**`npm run test` neyi kapsıyor, neyi kapsamıyor:** `tests/smoke.spec.ts` kapsamlı bir test paketi DEĞİL — "uygulama açılıyor, 2 kişilik bir oyun başlatılabiliyor, YZ hamle yapıyor, bilinmeyen bir path SPA fallback'iyle açılıyor" düzeyinde bir kritik-yol kontrolü. Buraya kadar hatasız gelmek reducer/YZ/skor/bölge hesaplama zincirinin ucuna kadar çalıştığı ve `ErrorBoundary`'nin devreye girmediği anlamına geliyor.

Projenin geri kalanının çok büyük bölümü (Canlı oyun, mesajlaşma, e-posta bildirimleri, admin paneli) **yapısı gereği otomatik test edilemiyor**: iki ayrı gerçek oturum, gerçek gelen kutusu ve gerçek Supabase Auth gerektiriyor. Bunlar için elle koşulan kontrol listesi ayrı bir dosyada: **`TESTING.md`** (admin paneli kontrolleri **`docs/testing-admin.md`**'de, tarihli regresyon turları **`docs/testing-turlari.md`**'de, mesajlaşma **`docs/testing-mesajlasma.md`**'de, k-lig **`docs/testing-klig.md`**'de, karşılama + tanıtım **`docs/testing-tanitim.md`**'de, Hamle Avı/Kelime Avı/Harf Ağı **`docs/testing-mini-oyunlar.md`**'de, Auth e-postaları/hata mesajları/profil fotoğrafı **`docs/testing-auth.md`**'de). Yeni bir Canlı oyun/mesajlaşma/e-posta özelliği eklendiğinde o listeyi de güncelle — `CLAUDE.md`/`README.md` senkron kontrolüyle aynı refleks.

## İlk Oyun: Tanıtım Ekranı (7 Eylül 2026)

İlk oyunda Hızlı Başlangıç penceresi açılmaz; yerine raylı, 60 saniyelik bir mini oyun gelir (`TutorialGame` + `utils/tutorialScript.ts`). **Dört değişmez:** (1) tanıtım motora DOKUNMAZ (yeni reducer action'ı/`GameState` alanı YOK) · (2) tanıtım bir "oyun" DEĞİLDİR (kayıt, `games` satırı, k-lig, istatistik, ceza çalışmaz) · (3) senaryo/metin/ipucu sırası ya da motorun puan/vergi/çarpan kuralı değişirse `npm run verify-tutorial-script` · (4) port ikizi (`mobile/app/lib/src/ui/tutorial/*` + `util/onboarding.dart`) AYNI PR'da. Kapı `shouldShowTutorial` tek bayrağa bakmaz (dört sinyal). **Tam metin: `.claude/rules/tanitim.md`** (yola bağlı) ve `docs/decisions/onboarding.md`; o yollara dokunmadan tanıtımı tasarlıyorsan dosyayı AÇIK oku.

## Çalışma İlkesi: Önce Etki Analizi, Sonra Doküman Senkronu

Kullanıcı isteği (6 Ağustos 2026, **projenin tamamı için** — web, backend,
mobil port, hepsi): *"yapılacak her geliştirmenin etkilemesi muhtemel
yerleri iyi analiz etmek gerekiyor"* ve *"her tamamladığın işten sonra
ilgili dosyaları kontrol edip güncellemeyi unutma"*.

Bu bir nezaket kuralı değil; bu kodtabanının somut deneyimi. Aşağıdaki
bölümlerin ÇOĞU aslında bu iki adımın atlanmasıyla doğmuş hataların
kaydı — "rozet zinciri yukarı takip edilmedi" (bkz. `CountBadge`),
"filtrelerin hepsi okunmadan 'zaten eler' denildi" (bkz.
`check_invite_expiry`), "iki istemci aynı satıra yazarken sıra garanti
sanıldı" (bkz. `local_game_saves` yarışı), "README kelime sayısı koddan
koptu" (bkz. "Belgeleri Güncel Tutma").

**İŞE BAŞLAMADAN ÖNCE — üç soru:**

1. **Bu kodun ikinci bir okuyucusu/yazarı var mı?** Aynı tabloya yazan
   öteki istemci (web ↔ mobil!), aynı JSON'u ayrıştıran öteki taraf, aynı
   üreticiden beslenen ikinci dosya, aynı fixture'a bakan testler.
2. **Değiştirdiğim şey bir ZİNCİRİN halkası mı?** Bir sayaç/rozet/filtre
   ise onu KAPSAYAN her seviye de güncellenmeli; bir filtre ise aynı veriyi
   eleyen TÜM filtreler tek tek okunmalı ("şu zaten eler" varsayımı bu
   projede iki kez yanlış çıktı).
3. **Derleyicinin göremeyeceği hangi değişmeze dokunuyorum?** Türkçe dil
   kuralı (`trUpper`/`trLower`/`trCompare`), migration senkronu, Edge
   Function `verify_jwt`, golden vector paritesi, üretilmiş dosyalar
   (logo/k-lig/meanings.db/words_tr.txt), Terms/Privacy kapsamı.

**İŞ BİTTİĞİNDE — `git status` oku ve dokunduğun her alanın eşini güncelle:**

| Dokunduğun yer | Aynı PR'da güncellenecek |
|---|---|
| Yeni dosya/component/hook, klasör yapısı, somut rakamlar | `CLAUDE.md` + `README.md` ("Belgeleri Güncel Tutma") |
| Canlı oyun / mesajlaşma / e-posta özelliği | `TESTING.md` (elle koşulan liste) |
| Konsol/CI KURULUMU (secret girildi, depo açıldı, token üretildi, sözleşme imzalandı) | İlgili `console-formlari.md`'nin **durum tablosu**. Dokümanlar neyin GEREKTİĞİNİ yazar; neyin YAPILDIĞINI yazan bir yer yoksa her oturum aynı soruyu baştan sorar (9 Eylül 2026'da yaşandı: bir gün önce açılmış depo kullanıcıya tekrar soruldu). Değerler gizli, **durum değil** |
| Yeni kullanıcı verisi ya da görünürlük değişikliği | `TermsModal`/`PrivacyModal` |
| `ROADMAP.md`'deki bir madde/faz KAPANDI (✅ · YAPILDI · CANLIDA · SAHADA) | Aynı PR'da `docs/decisions/roadmap-arsiv.md`'ye TAŞI — ROADMAP yalnızca AÇIK maddeleri tutar. Başlığı/numarayı/satırları değiştirme (atıflar kırılır); dosyanın kendi kuralıydı, uygulanmayınca %45'i kapanmış işe döndü (2 Eylül 2026) |

**Yola bağlı satırlar** (`paths:` frontmatter; o yollardan birine dokunulunca otomatik yüklenir) `.claude/rules/` altında: `etki-motor-parite.md` (motor kopyaları, k-lig formülü, üretilmiş dosyalar) · `etki-mobil-ve-ci.md` (mobil port, MethodChannel) · `etki-migration.md` (RPC imzası/dönüş tipi, nullable kolon, tablo `grant`) · `etki-web-yuzeyleri.md` (rozet zinciri, PWA/chunk yeniden yükleme, `useEffect`/`catch` kuralları, `logGameFinish`, ikiz kartlar) · `tanitim.md`. **Dosyaya dokunmadan bir şeyi tasarlıyorsan ilgili dosyayı AÇIK oku.**

⚠ **Her iş ve KARAR aynı turda repoya yazılır — kod değişmese bile**
(29 Eylül 2026, kullanıcı: *"tüm yapılan işler yazılmalı ki sürekli güncel
kalalım"*). Oturumlar birbirini GÖRMEZ, ortak hafıza yalnızca repo. Sohbette
verilen karar ya da repo dışında yapılan iş (Ads Manager, konsol, mağaza,
Supabase paneli) ilgili kütüğe/durum tablosuna, yoksa `ROADMAP.md`'ye tarihli
bir satır olur; "sonra yazarım" yok. Vaka: Meta'da `kare` reklamı bir oturumda
kapatıldı, yazılmadı, ertesi oturum kullanıcıya "kapalı görünüyor, siz mi
kapattınız?" diye sordu.

Mobil portun kendi (daha ayrıntılı, Dart'a özgü) sürümü: `mobile/CLAUDE.md`,
"Etki Analizi" ve "Parça Bitirme Kontrol Listesi" bölümleri — orada tek
komutluk bir grep taraması da var.

## Bağımlılık Sınıfı — `dependencies` = TARAYICIYA GİDEN

Yeni bir paket eklerken sınıfı "kim import ediyor" sorusuyla seç: `src/`
altındaki bir dosya import ediyorsa `dependencies`, yalnızca `scripts/` /
`tests/` / build yapılandırması kullanıyorsa `devDependencies`. **Bir
scriptin çağırdığı CLI de bir bağımlılıktır** — transitif olarak "zaten var"
olması onu bildirmemek için gerekçe değil.

Temizlik geçişinde (5 Eylül 2026) iki yönde de ihlal bulundu ve düzeltildi:
üç `@fontsource/*` paketi `dependencies`'teydi ama `src/`'de hiç import
edilmiyordu (fontlar repoda duruyor, bkz. "Font Yükleme Stratejisi";
paketlere yalnızca derleme-zamanı görsel üreticileri erişiyor), buna karşılık
14 npm script'in çağırdığı `esbuild` hiç bildirilmemişti. Ölçümler:
`docs/decisions/roadmap-arsiv-cilt-1.md` → "Temizlik geçişi".

## Git / Branch Kuralı

- Branch adı: `claude/<kısa-açıklama>` formatı
- Her feature/fix ayrı branch → PR → main'e merge
- Main'e merge = Vercel otomatik deploy tetiklenir

⚠ **"Merge et" denince, MERGE MOBİL DERLEMEYİ TETİKLİYORSA ÖNCE UYAR**
(12 Eylül 2026, kullanıcı isteği: *"merge et dediğimde mobil tetiklenecekse
uyar önce"*). Merge, PR'ın yapmadığı şeyi yapar: `main`'e mobil bir dosya
girdiği anda `mobile-build.yml` **yayınlar** — `mobile-latest`teki
`.aab`/`.apk` EZİLİR (mağazaya gidecek paket artık indirilemez), Appetize
tazelenir ve **TestFlight'a yeni bir build yüklenir**. Yani merge yalnızca
kodu birleştirmiyor, SÜRÜM DURUMUNU değiştiriyor.

**Merge'den önce koş ve sonucu SÖYLE:**

```
git diff --name-only origin/main...HEAD \
  | grep -E '^(mobile/|\.github/workflows/mobile-build\.yml)' \
  | grep -vE '^mobile/docs/|\.md$'
```
⚠ İki aşamalı, çünkü `grep -E` negatif lookahead DESTEKLEMEZ — tek satırlık
`(?!docs/)` denemesi *"warning: ? at start of expression"* verip **hiçbir
şey eşleştirmiyor**, yani uyarı sessizce hiç çıkmaz (denendi, 12 Eylül
2026). Elemeyi ikinci `grep -v` yapıyor.

⚠ **COMMIT'TEN SONRA koş.** `origin/main...HEAD` yalnızca COMMIT'LENMİŞ
farkı görür; çalışma ağacında duran (henüz `git add`lenmemiş) mobil bir
değişiklik bu komuta GÖRÜNMEZ ve sonuç yanlışlıkla "eşleşme: 0" çıkar —
yani uyarı yine sessizce kaybolur. 12 Eylül 2026'da tam bu sırayla koşuldu
ve boş liste döndü; o turda gerçekten mobil değişiklik yoktu, ama olsaydı
yakalanmayacaktı. **Sağlama:** komut dosya adlarını da bassın; hiç dosya
basmıyorsa ölçtüğün şey diff DEĞİL, boşluktur — önce commit'le, sonra
tekrar koş. (En sağlamı PR'ın kendi dosya listesi üzerinden bakmak.)

Eşleşme varsa uyarı tek cümle: *"Bu merge mobil derlemeyi tetikler →
`mobile-latest` ezilecek ve TestFlight'a yeni build gidecek; sürüm senkronu
(`mobile/docs/surumler.md` → 'SÜRÜM SENKRONU') buna göre güncellenmeli."*
Eşleşme yoksa merge sürüm durumuna DOKUNMAZ, uyarıya gerek yok.

⚠ Tetikleyici `mobile/**`; `mobile/**.md` ve `mobile/docs/**` HARİÇ, artı
`mobile-build.yml`in kendisi DAHİL. Kök `CLAUDE.md`/`README.md`/`docs/` gibi
depo kökündeki dosyalar tetiklemez.

**Mobil sürüm TRENİ — HER PAZARTESİ (1 Ekim 2026, kullanıcı kararı; ilk kesim
12 Ekim; 25 Eylül–1 Ekim arası 2 haftaydı, iş azalınca 2 haftaya dönülebilir).** `mobile/` (docs/`.md` hariç) dokunan bir iş, acil
değilse, **taslak PR** olarak açılır (`[Sonraki sürüm] …`) ve MERGE EDİLMEZ;
hepsi kesim günü birlikte merge edilir. Web+port birlikte değişiyorsa iki PR'a
böl, web yarısı hemen gider. Acil istisnanın tanımı, takvim ve ilk kesim:
`mobile/docs/surumler.md` → "SÜRÜM TRENİ".

**Bir dal PR'sız BIRAKILMAZ (4 Eylül 2026, kullanıcı isteği).** Oturum
biterken dalda iş varsa iki seçenek vardır: PR aç, ya da dalı sil. Üçüncü
seçenek — "dursun, sonra bakarız" — bu depoda İKİ gerçek işi kaybetti:
`origin`'de duran sekiz eski `claude/*` dalı tarandığında, ikisinin `main`'e
HİÇ girmemiş iş taşıdığı görüldü (mağaza başlık görseli üreticisi, 22
Ağustos; ve kullanıcının bildirdiği bir hatanın web+port düzeltmesi, 21
Ağustos). İkisi de iki hafta boyunca kayıptı ve yalnızca dal temizliği
sırasında, tesadüfen bulundu. Kurtarma bedeli ayrıca düz bir cherry-pick
değildi: `main` o arada ilerlediğinden ikisi de elle uyarlandı (PR #441).
Bir dalı bilerek açık bırakıyorsan nedenini ve sıradaki adımı `ROADMAP.md`'ye
yaz — dalın kendisi bir hatırlatıcı DEĞİL, kimse ona bakmıyor.

⚠ **"Bu dal merge edilmiş mi?" sorusunu commit sayısıyla cevaplama.** Depo
**squash** merge ediyor (commit'ler `main`'de ayrı SHA olarak GÖRÜNMEZ),
oturumun klonu sığ olabiliyor (`git fetch --unshallow`), ve Türkçe metinde
`grep` harf duyarlı (İ/ı için `trUpper`/`trLower` refleksi). `git cherry` de
tek başına yetmez. Doğrusu: commit'in getirdiği İÇERİĞİ `main`'de ara. Üç
tuzağın tam tablosu ve vakası: `docs/decisions/supabase-ops.md`.

⚠ **Dal silme:** ajan `workflow_dispatch`i (dal temizliği,
`ios-screenshots.yml`…) kendisi başlatabilir (1 Ekim 2026'dan beri). Sıra
değişmez: önce `dry_run` AÇIK, listeyi kullanıcıya göster, onay gelince
KAPALI ile tekrar — silme geri alınamaz. Yetkinin geçmişi:
`docs/decisions/supabase-ops.md` → "Dal silme yetkisi".

## Belgeleri Güncel Tutma

Anlamlı bir değişiklik yapıldığında (yeni dosya/component/util/hook, klasör yapısı değişikliği, sözlük kelime sayısı gibi somut rakamlar, migration/akış değişikliği vb.) **standart olarak** hem bu dosyayı (`CLAUDE.md`) hem de `README.md`'yi kontrol et ve gerekiyorsa aynı PR'da güncelle — özellikle "Klasör Yapısı" (burada) ve "Proje Yapısı" (`README.md`) ağaçları, ve `README.md`'deki kelime sayısı gibi rakamlar zamanla koddan kopabiliyor (23 Temmuz 2026'da fark edildi: README hâlâ eski **92.503** kelime rakamını taşıyordu, gerçek liste sonradan yapılan çok-sözcüklü madde temizlikleriyle ~64 bine düşmüştü; ayrıca `ErrorBoundary`/`PlayerBadge`/`useModalA11y`/`useOnlineStatus`/`gameStorage`/`gameSync`/`feedbackSync`/`onboarding`/`ranking`/`visitTracking` gibi dosyalar hiç listeye girmemişti). Bu bir "fırsat bulunca yapılır" işi değil — migration senkron kontrolü (aşağıda, "Migration'lar" bölümü) gibi asıl işin bir parçası say.

## Deploy Doğrulaması — "düzelttim" ≠ "canlıda"

Kullanıcı isteği (15 Ağustos 2026): *"bu yaşanan deploy sorunlarını kalıcı
olarak çözecek bir sistem geliştir"*. O gün aynı hata İKİ KEZ tekrarlandı:
düzeltme yazıldı, testler yeşildi, kullanıcı **BAYAT bir derlemeyi** test
edip "düzelmemiş" dedi. Kural (Parça 19: *"'deploy oldu mu?' kontrolü
teşhisin parçasıdır"*) zaten vardı ve yine atlandı — bu yüzden çözüm bir
kural değil bir MEKANİZMA: derleme kimliği artık ürünün İÇİNDE.

| Yüzey | Nereden | Ne zaman |
|---|---|---|
| `kelimeki.com` | Vercel | `main`'e her merge |
| `alpcapa.github.io/kelimeki` (Flutter test ortamı) | Actions `mobile-build.yml` → Pages | YALNIZCA `main`'e push **ve** `mobile/**` değiştiyse |
| Supabase (migration / Edge Function) | MCP ile doğrudan | Anında — dal/merge ile İLGİSİZ |

**Feature dalındaki bir commit sitede ASLA görünmez**; PR açmak da yetmez
(workflow PR'da bilerek yayınlamıyor). Üçüncü satır tersine bir tuzak:
sunucu değişikliği anında canlıdır, yani istemci düzeltmesi henüz yokken
sunucu davranışı değişmiş olabilir.

**Derleme kimliği:** web'de `<meta name="kelimeki-build">` +
`window.__KELIMEKI_BUILD__` (`vite.config.ts`, Vercel
`VERCEL_GIT_COMMIT_SHA`; yerelde `yerel`) — görünmez, çünkü normal
kullanıcıya sha göstermenin anlamı yok, devtools/`view-source` yeter.
Mobilde GÖRÜNÜR karşılığı Setup teşhis satırındaki `Derleme a1b2c3d · …`
(`mobile/app/lib/src/config/env.dart`, CI `--dart-define` ile veriyor).
**Bir düzeltmenin kullanıcıda görüneceğini söylemeden önce o sha'yı iste
ya da ekran görüntüsünden oku** — eşleşmiyorsa tartışılacak bir hata yok,
deploy bekleniyor demektir. **Web'de sha'yı ajan KENDİ okur** (2 Eylül
2026'da ölçüldü, ajan vekili üzerinden) — deploy doğrulamasının en kesin
yolu, kullanıcıdan ekran görüntüsü beklemeye gerek YOK:
```
curl -s https://kelimeki.com/ | grep kelimeki-build
kelimeki-build" content="ea0a1c8"
```
⚠ `WebFetch` bunu YAPAMAZ (içeriği markdown'a çevirir, `<meta>` etiketini
göstermez) ve Flutter/Pages yüzeyi için kanıtlanmadı. Ayrıntı (bu oturumun
gözlem sınırı, merge sonrası dal hijyeni, PR'da CI koşmazsa ne yapılacağı):
`mobile/CLAUDE.md` → "Deploy Doğrulaması".

⚠ **`main`'e merge YAYIN GARANTİSİ DEĞİL — Vercel bir commit'i sessizce
atlayabiliyor** (4 Eylül 2026'da ölçüldü: merge yeşildi, dağıtım listesinde
o commit için HİÇ satır yoktu, üretim 30+ dakika bir öncekinde kaldı; hata
mesajı yok, düşen iş yok). **Tek kanıt sha** — `curl` ile OKU.

**Kurtarma:** dalın Preview'ını Production'a yükselt (squash merge'te ağaç
aynı; bedeli: sayfa DALIN sha'sını bildirir). ⚠ **Günlük kota 100
deployment (Hobby)** — dolunca merge yayına çıkmaz, Redeploy 402 alır
(pencere KAYAN 24 saat — 20-30 dk sonra tekrar dene). `vercel.json` → `ignoreCommand` (`scripts/vercel-ignore-build.mjs`):
yalnızca `*.md`/`docs/`/`mobile/`/`marketing/`/`supabase/`/`tests/`/
`.github/`/`.claude/` değiştiren push DERLENMEZ — siteye giren bir dosyayı
bu klasörlere koyma. Ayrıntı: `docs/decisions/supabase-ops.md` → "Vercel'in
atladığı commit" + "Vercel günlük dağıtım kotası".

## Flutter / Mobil Port (`mobile/`)

5 Ağustos 2026'da başladı — iOS+Android için Flutter portu. **Tüm port
kararları/yapısı AYRI bir rehberde: `mobile/CLAUDE.md`** (bu dosyayla aynı
"anlamlı değişiklikte aynı PR'da güncelle" disiplinine tabidir). Web tarafını
ilgilendiren iki kanca:

- **Motor dosyalarına dokunan her PR golden vector'ları yeniden üretmeli:**
  `src/game/` ya da `src/utils/`'ın kural dosyaları (validator, ai, board,
  bag, ranking, leaguePoints, turkish, random, tiles, gameReducer, constants,
  types) değişirse `npm run generate-golden-vectors` koşulup
  `mobile/kelimeki_core` Dart testleri (`dart run test/run_all.dart`) aynı
  PR'da geçirilmeli — Dart motoru web motorunun birebir kopyası, parite bu
  fixture'larla kanıtlanıyor. Ayrıntı: `mobile/CLAUDE.md`, "Golden Vector İş
  Akışı".
- **`src/data/meanings.json` değişirse `npm run generate-meanings-db`
  koşulmalı:** Flutter portu anlamları JSON olarak DEĞİL, build-time'da
  üretilen bir SQLite asset'i olarak taşıyor (mobilde 6.5 MB JSON parse
  etmemek için) — script `mobile/app/assets/dictionary/meanings.db`'yi
  yeniden üretir. Web tarafı bu değişiklikten hiç etkilenmiyor, hâlâ
  `src/data/meanings.ts` üzerinden JSON'u kendisi yüklüyor. Ayrıntı:
  `mobile/CLAUDE.md`, "Üst Düzey Kararlar" #4.
- **Marka (wordmark) üreticileri iki tarafı birden yazar:** `npm run
  generate-logo-paths` ve `npm run generate-klig-paths`, web bileşenlerinin
  (`LogoMark.tsx`/`KLigMark.tsx`) yanında Flutter portunun path verisini de
  (`mobile/app/lib/src/ui/game/logo_mark_data.dart`,
  `mobile/app/lib/src/ui/score/klig_mark_data.dart`) üretir — logo/marka
  değişirse tek komut yeter, elle senkron YOK.
- **Play Store imzalama `mobile/` DIŞINDA da dosya değiştirdi (22 Ağustos
  2026):** `.github/workflows/mobile-build.yml`'in `android` işi artık `.apk`
  yanında imzalı bir `.aab` da üretiyor (Play `.apk` kabul etmiyor). Adım
  `ANDROID_KEYSTORE_BASE64` secret'ı yokken sessizce atlanıyor, yani bu
  değişiklik mevcut Appetize/web akışlarını HİÇ etkilemiyor. **24 Ağustos
  2026'da aynı adım `.aab`'yi `mobile-latest` prerelease'ine de yüklemeye
  başladı** — öncesinde paket yalnızca artefakttı, yani indirmek için GitHub
  oturumu + zip açma gerekiyordu (iPad'den yükleyen için `.apk`nın çözülmüş
  probleminin aynısı). Karar/ölçüm/tuzaklar (özellikle: keystore repoya
  girmez, Play App Signing'e kaydolma zorunluluğu ve `assetlinks.json`'a
  HANGİ parmak izinin gireceği): `mobile/CLAUDE.md` → "Play Store İmzalama
  ve `.aab`". Play Console'a girilecek formların cevap kağıdı (Data safety
  eşlemesi dahil): `marketing/play-store/console-formlari.md`; **iOS ikizi**
  (App Store Connect formları, DSA trader kararı, gönderim kapıları):
  `marketing/app-store/console-formlari.md`.
- **`src/utils/random.ts`'teki `setRandomSource()`** yalnızca bu fixture
  üreticisi için var — üretim kodu hiç çağırmaz, davranış değişmedi
  (varsayılan `Math.random`).


## Doküman Boyutu Bütçesi — `npm run check-doc-size`

Kullanıcı isteği (24 Ağustos 2026): büyüyen `.md` dosyaları oturumları takıyordu; ölçüm OTOMATİK olmak zorunda
(bölmek sorunu çözmedi, yer değiştirdi). Betik her `.md`'yi sınıfına göre ölçer (CI: `.github/workflows/docs-size.yml`):

| Sınıf | Ne | Uyarı / Sınır |
|---|---|---|
| **auto** | Her turda bağlama YÜKLENİR: `CLAUDE.md`, `mobile/CLAUDE.md` | 80 KB / **120 KB** |
| **active** | BAŞTAN SONA okunur: `TESTING*`, `README`, `ROADMAP` | 75 KB / **90 KB** (tek Read ≈ 97 KB; bölünmemiş dosya YOK (`ACTIVE_ISTISNA` boş; mekanizma duruyor), büyüyemez) |
| **reference** | Yalnızca GREP'lenir: `docs/decisions/*`, `mobile/docs/parca-log*` | 350 KB / **400 KB** (+ en büyük yaprak bölüm 40 KB uyarısı) |
| **frozen** | Dondurulmuş arşiv; tek kural BÜYÜMEMESİ | kendi tavanı |

**Kurallar:** uyarı bandındaki dosyayı bir sonraki dokunuşta böl · kesme noktası boyut değil İÇERİĞİN TÜRÜ (kural ↔ anlatı,
normal kullanıcı ↔ admin) · satır DEĞİŞTİRME, başlık/numara koru, yerinde işaretçi bırak · `reference` dosyayı BÖLME, uyarıda
cilt dondur — budama yalnızca betiğin ölçtüğü ikinci kopya ≥ 10 KB ise (göstermelik budama YOK) · bölmeden önce "bunu baştan sona okuyan var mı?" diye sor · `auto` aşılırsa tarihli
anlatıları `docs/decisions/*.md`'ye taşı, burada yalnız HER YERDE geçerli kural kalsın · 0 baytlık/tabanın altına düşen dosya da arıza.
**ROADMAP arşiv uyarısı (18 Ara 2026):** başlığında KAPANDI/✅/YAPILDI/CANLIDA/SAHADA geçen, KISMEN/SIRADA/AÇIK/ARŞİVDE demeyen ve gövdesi 8 dolu satırı aşan `ROADMAP.md` bölümü `check-doc-size`da UYARI verir (kapı değil).
**Tam metin (gerekçeler, ikinci ölçü, alt sınır):** `docs/decisions/doc-size-budget.md` · bölme günlüğü: `docs/decisions/doc-size-history.md`.

## Oturum Hijyeni — yeni oturum ÖNERİSİ ajanın işi (3 Eylül 2026)

Kullanıcı isteği: *"Bana gerektiğinde yeni session önerisi yap"*. İş kapandı (merge + doğrulama) ve sıradaki iş İLGİSİZSE tek
cümle öner (*"…`/clear` ile temiz bir oturumda başlamak daha verimli olur"*); zincir sürüyorsa ya da bağlam değerliyse ÖNERME.
Ölçüt süre değil KONU DEĞİŞİMİ. ⚠ **Devir notu KISA: en fazla 5-6 madde, tablo/başlık YOK** (dal adı, açık PR, bekleyen iş, varsa
TEK tehlike; gerekçe/tarihçe repoda). Tam metin ve vaka: `docs/decisions/session-hygiene.md`.

## Karar Kayıtları (`docs/decisions/`) — geçmiş, arşivlenmiş

Bu dosya **yaşayan bir indeks**: mimari, komutlar, oyun kuralları ve asla ihlal edilmemesi gereken değişmezler. Tarihli "neden böyle" anlatıları `docs/decisions/*.md` altında; **bir konuda çalışırken ilgili dosyayı OKU**. "bkz. CLAUDE.md, 'X bölümü'" atfı burada yoksa o dosyalarda arıyor olabilir.

| Konu | Dosya |
|---|---|
| Tanıtım ("Oynayarak öğren"), kapı sinyalleri, ipucu metinleri/sırası, `tutorial_events` | `docs/decisions/onboarding.md` |
| Karşılama katmanı (`/`, landing/) | `docs/decisions/landing-page.md` |
| Bileşen notları — hesap/kimlik · skor/k-lig · oyun ekranı/kabuk | `docs/decisions/components-account.md` · `components-score.md` · `components.md` |
| Dokunmatik/hover hata sınıfları, iOS form zoom, tahta yakınlaştırma ve joker düzenleme yolu | `docs/decisions/touch-ux-bugs.md` |
| PWA servis çalışanı / Android uyumluluğu | `docs/decisions/pwa-and-android.md` |
| Sözlüğe kelime/anlam ekleme + kelime listesi code-splitting | `docs/decisions/dictionary.md` |
| Admin paneli (sekmeler, rozet zinciri, büyüme, huni, retention) | `docs/decisions/admin-panel.md` |
| Oyun kurallarının "neden böyle" kayıtları (kuralların KENDİSİ `.claude/rules/oyun-kurallari.md`'de) | `docs/decisions/game-rules.md` |
| k-lig ödül & rütbe + Beyin Ligi | `docs/decisions/league-system.md` |
| Seviyeli YZ (Kolay · Normal · Zor): motor sözleşmesi, ölçümler, parite kapıları | `docs/decisions/ai-levels.md` |
| Arkadaşlık, davet linki, işlemsel e-postalar | `docs/decisions/friends.md` |
| Canlı Oyun: veri modeli, RPC'ler, zaman aşımı, cron | `docs/decisions/live-game.md` |
| Canlı oyun EKRANI (`OnlineGameScreen.tsx`): sürükleme, joker, raf, senkron | `docs/decisions/online-game-screen.md` |
| Oyun içi mesajlaşma, sessize alma, raporlama | `docs/decisions/chat-moderation.md` |
| Reklam/pazarlama görselleri | `docs/decisions/marketing-assets.md` |
| Hukuki statik sayfalar · hesap silme · SEO · hata telemetrisi | `docs/decisions/legal-pages.md` · `account-deletion.md` · `seo.md` · `telemetry.md` |
| Ölçüm v2: `funnel_events`, kohort hunisi | `docs/decisions/funnel-v2.md` |
| Yerel oyun kalıcılığı, terk-edilme cezası, offline kuyruk | `docs/decisions/local-game-persistence.md` |
| E-posta gönderenleri (`noreply@` ↔ `destek@`), Zoho, inbound webhook | `docs/decisions/support-email.md` |
| Supabase işletimi: Brevo/SPF-DKIM, migration geçmişi, dal temizliği, Edge Function deploy tuzakları, "dal merge edilmiş mi" tuzakları | `docs/decisions/supabase-ops.md` |
| Takım Ligi (PARKTA) · Rastgele Oyuncu · ürün fikirleri | `docs/decisions/team-league.md` · `random-opponent.md` · `product-backlog.md` |
| ROADMAP arşivi (aktif cilt + donmuş ciltler) · AÇIK maddelerin uzun gövdeleri | `docs/decisions/roadmap-arsiv.md` (+ `-cilt-1/2.md`) · `roadmap-acik-ayrintilar.md` |
| App Store Connect kapanmış vakaları (§16 dahil; cevap kağıdı `marketing/app-store/console-formlari.md`'de) | `docs/decisions/app-store-gecmis.md` |
| Komutlar (~50 `npm run` betiği) · doküman boyutu bütçesi/bölme günlüğü · oturum hijyeni | `docs/decisions/komutlar.md` · `doc-size-budget.md` · `doc-size-history.md` · `session-hygiene.md` |
| Bu dosyadan kısaltılan TAM metinler (Klasör Yapısı, bu tablonun uzun hâli, Türkçe sıralama vakası) | `docs/decisions/claude-md-budama-arsivi.md` |

**Yeni bir dated not:** HER YERDE geçerli bir kural/değişmezse (Türkçe harf kuralı, migration disiplini, web↔port senkronu) burada kalsın; bir özelliğin "neden böyle" gerekçesiyse ilgili `docs/decisions/*.md`'ye, yeni konuysa yeni dosya + bu tabloya satır.

## Klasör Yapısı

```
src/
  main.tsx · boot.tsx   # ince kabuk (fontlar + derleme kimliği + kapı kararı) · uygulamanın gerçek açılışı; App, /davet ve /game LAZY
  landing/              # karşılama katmanı — derleme zamanında statik HTML (Landing.tsx SUNUCUDA render edilir)
  legal/                # SPA DIŞI statik sayfaların üreticisi (dizin adı TARİHSEL; sayfa yolları scripts/static-pages.js'te)
  components/ · hooks/  # React UI bileşenleri · hook'lar (useAuth, useModalA11y, useBoardZoom, ...)
  game/                 # constants.ts · gameReducer.ts · types.ts
  utils/                # saf fonksiyonlar (validator, board, ai, bag, ranking, leaguePoints, turkish, ... — `ls` ile bak)
  data/ · lib/ · fonts/ # kelime listesi (~63k) + anlamlar + wordSetLoader · Supabase istemcisi/API · @font-face + woff2
.claude/                # hooks/session-start.sh (npm install + Flutter) · rules/ (YOLA BAĞLI kurallar, `paths:` frontmatter)
marketing/ · mobile/    # reklam çıktıları (uygulamaya girmez) · Flutter portu (bkz. mobile/CLAUDE.md)
supabase/ · scripts/    # migration + Edge Function + e-posta şablonları · doğrulayıcı/üretici betikler
```

Dosya başına yorumlu TAM ağaç: `docs/decisions/claude-md-budama-arsivi.md` → "Klasör Yapısı".

## Kritik Sabitler (src/game/constants.ts)

| Sabit | Değer | Açıklama |
|-------|-------|----------|
| `SIZE` | 13 | Tahta boyutu (13×13) |
| `CORNER` | 4 | Köşe bölgesi kenar uzunluğu (4×4) |
| `RACK_SIZE` | 7 | Raftaki taş sayısı |
| `BINGO_BONUS` | 25 | 7 taşın hepsini tek hamlede kullanma bonusu |
| `MAX_PASS_ROUNDS` | 2 | Üst üste pas → oyun bitişi |

## Oyun Mekaniği Özeti

⚠ **Kuralların TAM metni `.claude/rules/oyun-kurallari.md`'de** (18 Aralık 2026'da
buradan birebir taşındı; `src/game/`, `src/utils/`, `src/components/`, `mobile/kelimeki_core/`,
`supabase/functions/_game/`, `supabase/migrations/` altındaki bir dosya okunduğunda otomatik
yüklenir). **Oyun kuralı soran ya da yazan, ama bu yollara dokunmayan oturum o dosyayı
AÇIKÇA OKUMALI** — kural okunmadan "şöyle çalışır" denmez. Özet:

- 13×13 tahta, 4 köşe bölgesi (4×4); ilk hamle oyuncunun köşe başlangıç hücresine değmeli; bölge köşeden kendi taşlarıyla genişler.
- Merkez 5×5 bölge x2, tam orta hücre x3 (yalnızca o tur yeni taş konursa; birleşmez). Bingo +25 (7 taş).
- Rakip bölgesine girme/değme = **bölge vergisi** (eylemin adı: `sınır ihlali`); pay `basePts*(n+1)/(6n)`.
- Oyun bitişi: raf+torba boş ya da arka arkaya 2 puansız tur; rafta kalan taş (joker dahil −10) düşer.
- Joker 2 adet, 0 puan; torba sabit 100 taş; taş değiştirme üst sınırı torbadaki taş sayısı; teslim olan oyuncu sıfırlanır, bölgesi doğal alana döner.
- Tahta çift dokunuşla yakınlaştırılır; YZ seviyeleri Kolay · Normal · Zor; yerel oyun kalıcılığı: `docs/decisions/local-game-persistence.md`.

## Font Yükleme Stratejisi

Fontlar kendi sunucumuzdan `.woff2` + `font-display: swap`; ilk boyamada görünen fontlar `public/fonts/`'tan preload edilir. **"Kısa süre görünüp düzeliyor" = FOUT sinyali** → önce preload edilmemiş ağırlıklara bak. Tam metin: `.claude/rules/tipografi-ve-form.md`.

## Form Input'ları — iOS Safari Zoom Kuralı

`input`/`textarea`/`select` font-size'ı **her zaman ≥16px** kalmalı (iOS Safari odakta zoom yapar); kural `index.css`te `!important` ile uygulanır, yeni form kendiliğinden miras alır. Tam metin: `.claude/rules/tipografi-ve-form.md`.

## Türkçe Dil Notu

Büyük/küçük harf dönüşümünde **mutlaka** `trUpper()` / `trLower()` (`src/utils/turkish.ts`) kullanılmalı. Native `toUpperCase()`/`toLowerCase()` i/İ ve ı/I harflerini yanlış dönüştürür.

Alfabetik sıralamada da aynı sebeple native `<`/`localeCompare()` (locale verilmeden) yerine **mutlaka** `trCompare()` (`src/utils/turkish.ts`, `localeCompare(..., 'tr')` sarmalayıcısı) kullanılmalı — aksi halde ş/ğ/ü/ö/ç/ı/İ gibi harfler yanlış sıralanır (`AdminDashboard.tsx`'teki Üyeler tablosunda zaten bu desen kullanılıyordu, `trCompare` bunu 1 Ağustos 2026'da paylaşılan bir yardımcıya çıkardı). **Arkadaş seçim listeleri** (`FriendsModal`, `LiveGameCreateForm`, `FriendSuggestModal`) da `trCompare` ile client tarafında (yeniden) sıralanır; vaka ve ayrıntı: `docs/decisions/claude-md-budama-arsivi.md` → "Türkçe Dil Notu".


## Supabase

Env değişkenleri olmadan uygulama offline çalışır — `useAuth` içindeki
`configured` flag'i `false` olur ve tüm hesap/lider tablosu özellikleri
gizlenir. Lokal geliştirmede Supabase gerekmez.

**Tarihli anlatılar/post-mortem'ler `docs/decisions/supabase-ops.md`'ye
taşındı** (Brevo SMTP'ye geçiş ve teslimat sorunu, SPF/DKIM/DMARC'ın gerçek
hâli, `feedback-reply`/`admin-send-message`'ın doğuşu, migration geçmişinin
iki kez repodan kopması, workflow'ların kaldırılması, dal temizliği). Burada
yalnızca HER SEFERİNDE uygulanacak kurallar var.

### E-posta — üç ayrı sistem, karıştırma

| Ne | Nereden | Yapılandırma nerede |
|---|---|---|
| Auth mailleri (kayıt onayı, şifre sıfırlama) | Brevo **SMTP** | Supabase Dashboard → Authentication → Emails (repoda İZ YOK) |
| Uygulamanın gönderdiği mailler | Brevo **Transactional API** | `BREVO_API_KEY` Edge Function secret'ı (repoda İZ YOK) |
| Gelen mail | **Zoho** (`destek@`) | Zoho paneli + DNS |

Şablonların kaynağı `supabase/email-templates/*.html` ama **otomatik
okunmaz** — her değişiklik Dashboard'a ELLE yapıştırılır. "Mailde branding
yok" denirse ilk bakılacak yer burasıdır.

⚠ **Gönderen seçimi zorunlu:** `noreply@` = makine konuşuyor, `destek@` =
insan konuşuyor (`_shared/email.ts` → `KELIMEKI_SENDER` ↔
`KELIMEKI_SUPPORT_SENDER`). `sendBrevoEmail`'e `sender` verilmezse noreply@
kullanılır. Yeni bir mail gönderen fonksiyon yazarken ikisinden birini SEÇ,
üçüncü bir adres uydurma. Ayrıntı: `docs/decisions/support-email.md`.

⚠ **Kurumsal ad tek: `Kelimeki Destek`** (29 Eylül 2026, kullanıcı:
*"standartımız bu olacak"*). Mail imzası (`Saygılarımızla, Kelimeki Destek`)
ve destek@'in gönderen adı bunu kullanır — "Müşteri Hizmetleri" gibi ikinci
bir ad UYDURMA. Zoho'dan elle
yazılan cevapların görünen adı da aynı (Zoho → Send Mail As, doğrulandı).

### Migration'lar — CI YOK, her migration ELLE uygulanır

Kullanıcı iPad'den çalışıyor; bunu tetikleyecek bir CLI/CI erişimi yok.
**Migration dosyasını repoya eklemek TEK BAŞINA YETMEZ.** Her seferinde:

1. Dosyayı `supabase/migrations/` altına yaz.
2. SQL'i kullanıcıya açıkça göster.
3. Supabase MCP ile canlıya uygula, sonra `execute_sql` ile DOĞRULA.
4. Uyguladığını açıkça söyle — sessizce dosya eklemekle yetinme.
5. **ZORUNLU:** `list_migrations` çağır, gerçek versiyon numarasını dosya
   adındaki zaman damgasıyla karşılaştır; tutmuyorsa `git mv` ile düzelt ve
   commit'e dahil et. (Bu adım atlandığı için 23 Temmuz 2026'da ayrı bir PR
   açmak gerekti.)

⚠ **TABLO YARATAN migration `grant` da yazmak ZORUNDA (30 Ekim 2026'dan
itibaren).** Supabase `public`te yaratılan YENİ tablolara Data API iznini
otomatik vermeyi bırakıyor; izinsiz doğan tablo PostgREST'ten
`permission denied` verir. Bizi ilgilendiriyor çünkü istemciler RPC'lerin
yanında **tabloları doğrudan da okuyor** (`.from('games')` gibi; web 25,
port 22, Edge 15 tablo).

```sql
grant select on public.<tablo> to anon;                              -- misafir okuyacaksa
grant select, insert, update, delete on public.<tablo> to authenticated;
grant select, insert, update, delete on public.<tablo> to service_role;
```

⚠ Bu bir şablon değil ÜST SINIR — **ihtiyaca göre daralt** (canlıda 35
tablonun 6'sında `authenticated` select bile YOK, bilerek). `grant` RLS'in
YERİNE geçmez. **Mevcut tablolar etkilenmiyor, geriye dönük iş yok;** tek
istisna migration'ların sıfırdan oynatıldığı yer (yeni proje, preview
branch, `db reset`) — 28 migration'ın yalnızca 5'inde açık `grant` var.
Duyuru, ölçümler ve o istisnanın bugünkü riski:
`docs/decisions/supabase-ops.md` → "Data API izinleri".

### Edge Function deploy — `deploy_edge_function`'ın İKİ tuzağı

1. **Dosya yerleşimi:** `entrypoint_path: "source/index.ts"` VER, entrypoint
   dosyasının adını da `"source/index.ts"` YAP, kardeş bağımlılıkları
   (`_shared/email.ts`) `source/` öneki OLMADAN adlandır. Doğru göreli yol
   her zaman `'../_shared/email.ts'`.
2. **`verify_jwt` sessizce sıfırlanır:** parametre geçilmezse araç `true`
   varsayar ve önceki değeri KORUMAZ. **Her deploy'dan ÖNCE
   `list_edge_functions` ile mevcut değeri oku ve AYNI değeri açıkça geçir.**
   `false` olması gereken SEKİZ fonksiyon (5 Eylül 2026'da canlıdan sayıldı,
   30 Eylül'de `notify-admin-alerts` eklendi):
   `notify-deadline-warnings`, `notify-friend-request-reminders`,
   `notify-turn-timeout-surrender`, `notify-welcome`,
   `sweep-unconfirmed-accounts`, `inbound-email`, `notify-your-turn`,
   `notify-admin-alerts`.
   Hepsi bir cron/webhook hedefi, yani gerçekten herkese açık bir POST
   ucu olmak zorunda; güvenlik geçişi (5 Eylül 2026) üçünü ayrıca okuyup
   doğru yazıldıklarını (atomik iddia, taze pencere, hedefi gövdeden değil
   canlı durumdan alma) kayda geçirdi.
   ⚠ Liste 30 Ağustos'ta SEKİZDİ; sekizinci `push-selftest` teşhis
   fonksiyonuydu ve temizlik geçişinde canlıdan silindi (aşağı bkz.).
   **Yeni bir fonksiyon `verify_jwt: false` alacaksa buraya YAZ** — bu liste
   deploy öncesi okunan tek envanter, eksik kalırsa bir sonraki deploy onu
   sessizce `true`ya çevirir.



## Web'de Yapılacak İşler (mobil porttan gelen fikirler)

Bekleme listesi, kod DEĞİL; uygulanan madde buradan silinip kendi tarihli
notuna taşınır. Şu an bekleyen madde YOK.
