# Doküman boyutu — bölme günlüğü

> Kök `CLAUDE.md` → "Doküman Boyutu Bütçesi" bölümünden ayrıldı (7 Eylül
> 2026): kural orada kaldı, hangi dosyanın ne zaman/nasıl bölündüğünü
> anlatan tarihli örnekler buraya taşındı. Bu dosyanın kendisi bir
> `reference` — grep'lenir, baştan sona okunmaz.

Her kesme noktası boyut değil **içeriğin türü**: kural ↔ anlatı, tek oturum
↔ iki oturum, normal kullanıcı ↔ admin, her sürümde koşulan liste ↔ tarihli
tur. Hiçbir satır değiştirilmez, bölüm numaraları korunur — atıflar
kırılmasın diye.

**26 Ağustos 2026 — uyarı bandı TAMAMEN boşaltıldı** (kullanıcı: *"md
bölünme işini hallet"*). Beş dosya da kendi kuralına göre bölündü ve
`npm run check-doc-size` artık tek uyarı vermiyor:

| Dosya | Önce → Sonra | Nasıl |
|---|---|---|
| `CLAUDE.md` (auto) | 82 → **59 KB** | `## Supabase`'in tarihli anlatıları → `docs/decisions/supabase-ops.md`; kural/tablo burada kaldı |
| `docs/decisions/components.md` | 183 → **62 KB** | üç cilt: `-account` (59) · `-score` (64) · kendisi (62) |
| `mobile/docs/parca-log.md` | 151 → **12 KB** | Parça 110-138 donduruldu (`parca-log-110-138.md`, FROZEN listesinde) |
| `mobile/TESTING.md` | 141 → **109 KB** | Arkadaşlar + Canlı oyun → `mobile/docs/testing-arkadaslar-canli.md` |
| `TESTING.md` | 124 → **83 KB** | Admin kontrolleri (9.7-9.15) → `docs/testing-admin.md` |

**3 Eylül 2026 — `mobile/TESTING.md` yeniden uyarı bandına girdi** (121 KB)
ve aynı kuralla ikinci kez bölündü: tarihli etkileşim/görünüm turları (bölüm
14-25, sürükleme eşiği · dokunma hedefleri · yazı boyutu · akıcılık · zoom)
→ `mobile/docs/testing-ux-turlari.md`, dosya **93 KB**'a indi. Kesme noktası
yine içeriğin türü: her sürüm baştan koşulan ÖZELLİK listesi ↔ belirli bir
Parça'nın gerilemediğini doğrulayan TARİHLİ tur. Dosyanın bölüm
numaralarının 14'ten yeniden başlaması bu ayrımın zaten var olduğunun
kanıtıydı.

**4 Eylül 2026 — `mobile/CLAUDE.md` uyarı bandındaydı (80 KB), aynı
kuralla bölündü.** Dosyanın en büyük tek bloğu "Klasör Yapısı" ağacıydı:
**24,5 KB, dosyanın %30'u**, ve içeriğinin çoğu dosya başına tarihli
gerekçe/uyarı — yani her turda değil, O DOSYAYA dokunurken gereken bilgi.
Açıklamalı ağaç `mobile/docs/klasor-yapisi.md`'ye taşındı (satırlar
değiştirilmeden), yerine yalnızca KLASÖR düzeyinde bir özet + ağaçtan çıkan
iki kural (üretilmiş dosyalar listesi, elle senkron web↔port çiftleri)
kaldı; dosya **60 KB**'a indi. `auto` sınıfının kesme noktası bir kez daha
"kural ↔ dosya başına ayrıntı" oldu — kök `CLAUDE.md`'nin kendi 26 Ağustos
bölmesindeki ayrımın aynısı.

**7 Eylül 2026 — `TESTING.md` (120 KB) bölündü.** Kesme noktası mobil
tarafın 3 Eylül'deki ayrımının aynısı: her sürümde baştan koşulan ÖZELLİK
listesi (1-13) ↔ belirli bir düzeltmenin gerilemediğini doğrulayan TARİHLİ
turlar (14+). Turlar `docs/testing-turlari.md`'ye taşındı, dosya **88 KB**'a
indi. Aynı turda kök `CLAUDE.md` de 81 KB ile uyarı bandına girmişti; bu
dosya (bölme günlüğü) o yüzden ayrıldı.

## 7 Eylül 2026 (akşam) — `CLAUDE.md` uyarı bandından çıkarıldı

Onboarding Faz 4'ün port notu ("İlk Oyun: Tanıtım Ekranı" bölümü) dosyayı
81 KB'a, yani `auto` sınıfının 80 KB'lık uyarı bandına soktu. Kural "bir
sonraki dokunuşta böl" — aynı dokunuşta iki tarihli vaka anlatısı kendi
konusunun karar dosyasına taşındı, yerlerinde tek satırlık kural + işaretçi
kaldı: Space Mono 700 yanlış teşhis dersi → `components.md`; teslim sonrası
izleme dalının silinmesi → `roadmap-arsiv.md`. Kesme noktası içeriğin
TÜRÜ (vaka anlatısı ↔ her yerde geçerli kural), satırlar değişmedi.

## 7 Eylül 2026 (gece) — `mobile/docs/parca-log.md`: cilt donduruldu (139-174)

Tanıtımın tarayıcı turu (Parça 195) yazılınca aktif cilt 200 KB'a çıkıp
`reference` uyarı bandına girdi. `reference` sınıfının kuralı **bölmek
değil**: (1) bayat anlatıyı buda, (2) hâlâ büyükse bir CİLT dondur. Anlatı
buda­nabilir değildi (her giriş bir ölçümün kaydı), o yüzden ikinci adım:
Parça 139-174 `parca-log-139-174.md`ye dondu, aktif cilt 200 → 79 KB.
Kesim parça sınırından; hiçbir satır değişmedi. `check-doc-size.mjs`in
`FROZEN` listesine tavanıyla (135 KB) eklendi — arşive yanlışlıkla yazmanın
tek yakalayıcısı o. Cilt haritası `mobile/CLAUDE.md`de dört → beş oldu.


## Kuralın kendi tarihçesi — kök `CLAUDE.md`'den taşınan gerekçeler (8 Eylül 2026)

Aşağıdaki üç anlatı 8 Eylül 2026'da kök `CLAUDE.md`'den buraya alındı: dosya
79.939 bayttı (uyarı eşiği 80.000) ve tek satırlık bir kural eklemek onu
banda soktu — yani kuralın kendi tarihçesi, kuralın konusu olan dosyayı
sınıra dayamıştı. Kurallar orada kaldı, gerekçeler burada.

**`reference` sınıfı neden eklendi (29 Ağustos 2026).** Kullanıcı sordu:
*"Büyüyen md dosyalarını bölme işini tüm md'lerde yapıyor muyuz? Gerek var
mı?"* Ölçüldü: repoda 43 `.md`, 2.3 MB. Eski `active` bütçesi ÖDENMEYEN bir
maliyeti vekaleten ölçüyordu — o dosyalar isteğe bağlı ve çoğunlukla grep'le
okunuyor. **Bölmenin ise gerçek bedeli var ve bu repo onu ödedi:**
`docs/decisions/` 22 dosyaya çıktı ve doğru dosyayı bulmak için kök
`CLAUDE.md`'de bir indeks tablosu gerekli hâle geldi (koddaki eski atıflar
bölünmeyle kırıldı). Kural kaldırılmadı, **daraltıldı**: bölme refleksi
artık yalnızca baştan sona okunan dosyalar için.

**Alt sınırın vakası (7 Eylül 2026).** `ROADMAP.md` bir düzenleme betiğinin
`open(p, 'w')` satırıyla sıfırlandı, "bütçe içinde" sayıldı ve BOŞ hâliyle
`main`'e girdi (PR #475; #476 geri aldı). Betiğe alt sınır bu yüzden eklendi.

**25 Ağustos 2026 — `docs/decisions/live-game-and-friends.md`** tam "ilk
dokunuşta böl" kuralı gereği bölündü: 156 KB'lık dosya `friends.md` /
`live-game.md` / `online-game-screen.md` olarak üçe ayrıldı, üçü de 64 KB'ın
altında. Dosya "bir gün" değil, ilk dokunuşta bölündü.

**Kural yazılırken kök `CLAUDE.md`'nin kendisi 111 KB'a çıkmıştı** — kuralı
yazmak, kuralın konusu olan dosyayı büyüttü. Öngörülen çare hemen uygulandı:
en büyük tek konu bloğu (yerel oyun kalıcılığı, 35 KB)
`docs/decisions/local-game-persistence.md`'ye taşındı, dosya 76 KB'a indi.

---

## 11 Eylül 2026 — `CLAUDE.md` (80.049 → 74.7 KB), `auto` uyarı bandı

**Tetikleyen:** admin cihaz tabloları PR'ı (#520) dosyaya iki satır ekledi
(komut listesi + utils ağacı) ve dosya **79.910 → 80.049 bayta** çıkarak
`auto` sınıfının uyarı eşiğini (80.000) 49 baytla aştı. Kuralın kendisi:
*"Uyarı bandındaki dosyayı bir sonraki dokunuşunda böl."*

**Kesme ölçütü BOYUT DEĞİL TÜR.** `auto` sınıfının betikte yazılı öğüdü
zaten bunu söylüyor: *"tarihli 'neden böyle' anlatılarını ilgili
docs/decisions/*.md'ye taşı; burada yalnızca her yerde geçerli kural/
değişmez kalsın."* Ölçüm bunu doğruladı: "Oyun Mekaniği Özeti" tek başına
dosyanın **%31'iydi** (25.163 bayt) ve içindeki en büyük maddeler kuralın
kendisiyle vaka anlatısını bir arada taşıyordu.

**Taşınanlar (anlatı) ↔ kalanlar (kural):**

| Anlatı | Nereye | Kökte kalan |
|---|---|---|
| "İletken hücre" vakası: kullanıcının yakaladığı tutarsızlık, "üye olmaz" kararının gerekçesi, iki geçişli uygulama, `territory.json`ın duyarlılık kanıtı | `game-rules.md` (YENİ) | kuralın kendisi + istisnanın sınırı |
| Zor motorunun ölçümü (%70/%72), elenen dokuz sezgisel, düşünme süresi, Faz 3/4 ürün yüzeyi, seçici altı açıklama gerekçesi | `ai-levels.md` | sözleşmeler: Normal yazılmaz, üç kopya, parite kapıları, `leaguePoints` aritesi, terminoloji |
| Vergi terminolojisi tarihçesi (uydurulan üçüncü terim, üç ölü varyantın temizliği) | `game-rules.md` | iki terimin AYRIMI + "üçüncüsünü üretme" kuralı |
| Logo'nun "Çık" modalının kaldırılması, hotseat dalının neden hiç tetiklenmediği | `game-rules.md` | logo artık teslim etmez + tek tetikleyici 7 günlük kural |
| Vercel'in atladığı commit: #447 vakası, kurtarma ölçümü, ajanın gözlem sınırı | `supabase-ops.md` | "merge ≠ canlıda, tek kanıt sha" + kurtarma adımı ve bedeli |

**Sonuç:** 80.049 → **74.659 bayt** (−%6,7), uyarı bandının ~5 KB altında.

⚠ **Bu bölmede "hiçbir satır değişmez" kuralı UYGULANAMAZ ve bu bilinçli.**
O kural bölüm SINIRINDAN kesilen dosyalar için (`TESTING.md` →
`testing-admin.md` gibi); burada kesme bir maddenin İÇİNDEN geçiyor, yani
kalan kural cümlesi yeniden yazılmak zorunda. Taşınan anlatı birebir
korundu, kalan kural kısaltıldı ve her birine karar kaydına atıf konuldu.

⚠ **Denenmedi ve bilerek denenmedi:** "Komutlar" (7,5 KB) ve "Çalışma
İlkesi" (7,6 KB) bölümleri büyük ama TAMAMI kural/indeks — taşınacak anlatı
yok, bölmek yalnızca atıfları kırardı.


## 12 Eylül 2026 — `marketing/app-store/console-formlari.md` (121 → 72,6 KB)

**Tetikleyen:** dosya 11 Eylül'de `active` uyarı bandına (120 KB) girmişti
ve kural *"bir sonraki dokunuşunda böl"* diyor. İki tur ertelendi (araya
sürüm gönderimi ve iki özellik girdi), kullanıcı üçüncü turda *"böl"* dedi.

**Kesme noktası — CEVAP KAĞIDI ↔ KAPANMIŞ VAKA ANLATISI.** Bu dosyanın işi
"Console'a ne yazılacak" sorusuna cevap vermek; ama 2.226 satırının
**1.309'u** iki kapanmış vakanın adım adım kütüğüydü: §3'ün `.p8`
indirilemedi sagası (9 Eylül'de bir Mac'ten indirilerek çözüldü) ve §13'ün
kare boru hattı anlatısı (11 Eylül'de kareler Console'a yüklendi). İkisi de
"o cevaba nasıl gelindi" — yalnızca o vakaya dönüldüğünde gerekiyor.

**Taşınan ↔ kalan, alt bölüm alt bölüm:**

| Kalan (cevap kağıdı) | Taşınan (arşiv) |
|---|---|
| §3: anahtarın künyesi + `Access neden Admin` · *"imzalama için zorunlu DEĞİL"* · *"değerler bu dosyaya YAZILMAZ"* · **24.2 kurulum durumu tablosu** · 24.2'nin doğrulandığı koşu (#614) | §3: indirme hatası, `Team Keys` ↔ `Individual Keys`, Support vakası ve metni, bekleme günlerinin durum kayıtları, "arıza ASC genelinde" teşhisi, ilk dört koşunun kütüğü, yanlış derleme numarası post-mortem'i, #612'nin reddi |
| §13: gereksinim tablosu · çekim listesi · Android setinden İKİ FARK · mağazaya giden kompozisyon kararı · eksik kare kuralı · slot doğrulaması · **alfa kanalı kuralı** · yerel önizleme · kalan iş | §13: kaynağın simülatöre çevrilmesi, ilk piksel ölçümü ve sınırları, boru hattının gün gün kütüğü (kuruluş → ilk koşu → kompozisyon bulguları → 2. karenin konu değiştirmesi → DEBUG bandı → bayat set), modal karelerinin taşınması |

**Hedef `docs/decisions/` — `marketing/app-store/` DEĞİL, ve bu bilinçli.**
Dosya bir `reference`: grep'lenir, baştan sona okunmaz. `marketing/` altına
konsaydı betiğin sınıflandırması onu `active` sayardı (kural dosya adına
değil, `docs/decisions/` ↔ `parca-log*` YOLUNA bakıyor) ve bir gün "böl"
uyarısı verirdi — oysa bir arşivin doğru çaresi budamak ya da cilt
dondurmaktır. Ayrıca depoda tarihli post-mortem'lerin adresi zaten orası ve
bulunabilirliği kök `CLAUDE.md`'nin indeks tablosu sağlıyor (bir satır
eklendi).

**Bölüm numaraları korundu:** arşivin başlıkları `## §3 — …` / `## §13 — …`
diye adlandırıldı, yani "§3" diye yapılan eski atıflar iki dosyada da
karşılık buluyor. Cevap kağıdında her boşluğa tek paragraflık bir işaretçi
kaldı. Taşınan içerikte **hiçbir satır değişmedi** — doğrulandı: eski
dosyanın boş olmayan satırlarının çokluğu, yeni ikilinin toplamına birebir
eşit (kayıp 0; eklenen 55 satır işaretçiler + arşiv başlığı).

⚠ **Bölmenin bedeli yine ödendi:** repoda §3'ün TAŞINAN kısmına bakan iki
atıf vardı (`mobile/docs/test-ortamlari.md`) ve aynı turda arşive
yönlendirildi. Üçüncü bir atıf (`parca-log.md` → §13) KALAN içeriğe
bakıyordu, dokunulmadı. Bölmeden önce `grep -rn` refleksi bu yüzden var.

⚠ **YENİ DERS — bölme, bir başlığı YALAN hâline getirebilir.** İki bölüm
başlığı da kendi içindeki bir cümleyle düzeltilmişti: §3 *"`.p8`
İNDİRİLEMEDİ"* diyordu (9 Eylül'de indirildi), §13 *"simülatöre GEREK YOK"*
diyordu ve bu iddia **aynı gün** bölümün içinde çürütülmüştü. Düzeltmeler
arşive taşınınca başlıklar yalnız kaldı — yani bölmenin KENDİSİ bir an
için yanlış bilgi üretti. İkisi de aynı turda düzeltildi (numaralar
değişmeden, gerekçe başlığın altına yazılarak).

**Kural:** bir bölümü bölmeden önce *"bu bölümün BAŞLIĞI hangi cümleyle
düzeltiliyor?"* diye sor. Düzeltme taşınan tarafa gidiyorsa başlık da
düzeltilmeli. "Hiçbir satır değişmez" kuralı TAŞINAN metin için geçerli;
kalan tarafın kendi doğruluğu ayrı bir sorumluluk.

---

## 15 Eylül 2026 — kök `CLAUDE.md` (80 → 73 KB), `auto` sınıfı uyarı bandından çıkarıldı

**Tetikleyici:** dosya 80 KB'a ulaşıp `auto` sınıfının uyarı bandına
girmişti (80 / 120 KB) ve betiğin kendi tavsiyesi *"bir sonraki dokunuşta
böl"* diyordu. İki tur üst üste uyarı görüldü, ikincisinde bölündü.

**Kesme ölçütü sınıfın kuralı:** `auto` için bölme DEĞİL, **kural ↔ anlatı
ayrımı** — *"tarihli 'neden böyle' anlatılarını `docs/decisions/*`'e taşı,
burada yalnızca HER YERDE geçerli kural/değişmez kalsın."* Yani yeni bir
dosya AÇILMADI; mevcut karar kayıtlarına eklendi.

| Taşınan | Nereye | Neden anlatı |
|---|---|---|
| "İlk Oyun: Tanıtım Ekranı" bölümünün tamamı (~3.5 KB) | `onboarding.md` | Sahneler, karşılama penceresi, ölçüm tablosu, faz geçmişi — hepsi tek özelliğin "neden böyle"si |
| "Tahta yakınlaştırması" + "Tanıtım balonu" maddeleri (~2.5 KB) | `touch-ux-bugs.md` | Dokunmatik davranış ayrıntısı; dosyanın zaten konusu |
| "Joker" maddesinin `swallowNextClick()` paragrafı (~1.3 KB) | `touch-ux-bugs.md` | Zaten oraya işaret ediyordu, gövdesi de gitti |
| "YZ seviyesi" maddesinin tam dökümü (~3.3 KB) | `ai-levels.md` | Madde zaten *"TASARIM KAYDI ai-levels.md, önce onu oku"* diyordu |
| "Bu dal merge edilmiş mi" üç tuzak tablosu (~1 KB) | `supabase-ops.md` | Vaka anlatısı; dosyada "dal temizliği" başlığı zaten vardı |
| "Teslim sonrası izleme — SİLİNDİ" maddesi | *silindi* | İçeriği `roadmap-arsiv.md`'de zaten vardı ve madde oraya işaret ediyordu — ikinci kopya |

**Her taşınan blok BİREBİR gitti** (satır aralığıyla kesilip hedefe
eklendi, tek satırı yeniden yazılmadı) ve her hedefe *"kök `CLAUDE.md`'den
15 Eylül 2026'da taşındı"* künyesi düşüldü. `CLAUDE.md`'de yerlerine
**kural çekirdeği + işaret** kaldı: değişmez kalıyor, gerekçe gidiyor.

**İndeks tablosu aynı turda güncellendi** — dört satıra "…15 Eyl 2026'da
buraya taşındı" eklendi. Bölünen içeriğin bulunabilirliğini bu tablo
sağlıyor; güncellenmezse taşıma bir kayıp olurdu.

⚠ **Önceki turun dersi uygulandı ve bir hata yakalandı.** Günlüğün kendi
kuralı *"başlığı/numarayı değiştirme, atıflar kırılır"* diyor. İlk geçişte
`## İlk Oyun: Tanıtım Ekranı (7 Eylül 2026)` başlığından tarih düşürülmüştü;
`grep -rn` taraması kırık atıf bulmadı ama başlık **eski hâline geri
alındı** — atıf taraması "bugün kırık değil" der, "yarın da kırılmaz" demez.

⚠ **"Başlık yalan oldu mu?" kontrolü koşuldu** (26 Ağustos turunun dersi):
kalan üç başlık — "İlk Oyun: Tanıtım Ekranı", "Oyun Mekaniği Özeti",
"Git / Branch Kuralı" — taşımadan sonra da kendi içeriklerini doğru
anlatıyor, düzeltme gerekmedi.

**Sonuç:** 80.489 → 73.672 bayt (~%8,5 küçülme). Uyarı listesinden ÇIKTI —
betiğin uyarı listesinde artık yalnızca `roadmap-arsiv.md` var. `auto`
tavanına (120 KB) karşı ~%39 pay kaldı.

⚠ **Kazanç mütevazı ve bu bilinçli:** taşınan ~11,5 KB'ın yerine ~4 KB
kural çekirdeği kondu. `auto` sınıfında amaç dosyayı küçültmek DEĞİL,
her turda yüklenen şeyi KURALA indirgemek; çekirdeği de kesmek bu
dosyanın var olma sebebini kesmek olurdu.


## 16 Eylül 2026 — BÖLÜM ölçüsü düzeltildi + altı dosyaya alt başlık

Kullanıcı: *"admin-panel.md'ye alt başlık ekleme işi neydi?"* → *"başla, alt
başlıkları ekle, dosya işini optimize et. **Sürekli dosya bölme uyarısı
mantıklı değil.**"*

**Kök sebep bir ölçü hatasıydı, biriken iş değil.** 15 Eylül'de eklenen
BÖLÜM ölçüsü (`enBuyukBolum`) yalnızca `^## ` başlıklarına bölüyordu. Oysa
aynı kuralın reçetesi *"ilacı bölmek değil, bloğa ALT BAŞLIK koymak"*tı —
yani önerilen tek eylem, yazdırılan sayıyı **bir bayt bile** değiştirmiyordu.
Sonuç: uyarıyı temizlemenin tek yolu kuralın açıkça yasakladığı şeydi
(bölmek), uyarı her koşumda aynı sekiz dosyayı bastı ve okunmayan sabit bir
gürültü duvarına dönüştü.

**Düzeltme:** ölçü artık YAPRAK bölümü alıyor — `##`'den `######`'ya kadar
her seviyede kesiyor, çünkü grep isabette seni en yakın başlıktan sonraki
parçaya bırakır, o başlık hangi seviyede olursa olsun. Kod çiti (```)
takibi de eklendi: çit içindeki `# ...` bir kabuk yorumudur, başlık değil
(eski ölçü de bunu kaçırıyordu).

Düzeltme TEK BAŞINA iki yanlış pozitifi temizledi — `live-game.md`
52 → 24 KB, `local-game-persistence.md` 41 → 38 KB. İkisinde alt başlık
zaten vardı; ölçü onları görmüyordu.

**Sonra kalan altı dosyaya alt başlık eklendi** (99 başlık, 245 satır;
girinti kurallarına göre yerleştirildi — 4+ boşluk girintili bir satırın
önüne başlık konamaz, markdown onu kod bloğu yapar):

| Dosya | En büyük bölüm | Eklenen |
|---|---|---|
| `admin-panel.md` | 111 → 23 KB | 15 (`###`/`####`) |
| `components-score.md` | 77 → 17 KB | 11 (`##`/`###`) |
| `components-account.md` | 75 → 22 KB | 12 (`##`) |
| `components.md` | 72 → 17 KB | 17 (`###`) |
| `online-game-screen.md` | 65 → 12 KB | 13 (`###`) |
| `mobile/docs/parca-log.md` | 108 → 9 KB | 31 (`## Parça N — …`) |

Sonuç: BÖLÜM UYARISI listesi **boş**. Hiçbir dosya bölünmedi, hiçbir cilt
dondurulmadı, tek bir atıf kırılmadı.

**Hiçbir MEVCUT satır değişmedi — ve bu iddia ölçülerek kanıtlandı.** Bir
doğrulama betiği her dosyada eklenen satırları çıkarıp sonucu `git show
HEAD:<dosya>` ile karşılaştırdı (birebir eşit), her eklemenin yalnızca bir
başlık ya da boş satır olduğunu, ve hiçbir başlığın ardından 4+ boşluk
girintili bir satır gelmediğini (kod bloğu riski) doğruladı. Altı dosyanın
`git diff --numstat`'ı da bunu gösteriyor: silinen satır **0**.

**Ders, yeni bir ölçü eklerken:** ölçünün KESTİĞİ şey ile reçetenin
DEĞİŞTİRDİĞİ şey aynı olmalı. Değilse kontrol bir iş emri değil sabit bir
gürültü üretir — ve gürültü okunmaz. Bu, 15 Eylül'ün *"sınıra çarpınca
sınırı yükseltmek kontrolü süse çevirir"* dersinin ikizi: bir kontrolü süse
çeviren ikinci yol, temizlenmesi imkânsız bir uyarı bastırmaktır.

## 23 Eylül 2026 — kök `CLAUDE.md` (81 → 79,6 KB), `auto` uyarı bandından çıkarıldı

Supabase'in Data API izin kuralı (`docs/decisions/supabase-ops.md` → "Data
API izinleri") `CLAUDE.md`in "Migration'lar" bölümüne bir kural olarak
eklendi ve dosyayı 79,5 → 81 KB'a, yani `auto` sınıfının 80 KB'lık uyarı
bandına taşıdı. Kuralın kendisi kalması gereken yerde (her migration turunda
okunuyor), o yüzden karşılığı **"Doküman Boyutu Bütçesi" bölümünün kendi
tarihli anlatısından** çıkarıldı — bölümün kuralları, tabloları ve reçeteleri
olduğu gibi duruyor. Buraya taşınan üç kayıt:

**1. 24 Ağustos 2026'nın ikinci dersi, sayıyla.** O gün `CLAUDE.md` bölündü,
ama bölünme sorunu çözmedi, YER DEĞİŞTİRDİ: `mobile/docs/parca-log.md`
sessizce **714 KB**'a, yani o tarihteki `CLAUDE.md`'nin YEDİ katına çıkmıştı.
Ölçümün otomatik olma gerekçesi bu tek sayı.

**2. `reference` bandının 200/300 → 260/400 yükseltilmesi (15 Eylül 2026).**
400 KB ≈ 100K token. Gevşetme TEK BAŞINA yapılmadı: sınıra çarpınca sınırı
yükseltmek kontrolü süse çevirir, o yüzden karşılığında bölüm ölçüsü eklendi.
`frozen` bu ölçünün DIŞINDA — o ciltlerin başlığı baştan sona okumayı zaten
yasaklıyor.

**3. Alt sınırın gerekçesi (7 Eylül 2026).** Betik 0 baytlık her `.md`'yi ve
tabanının altına düşen altı baştan sona okunan dosyayı da düşürür, çünkü bir
dosyanın BOŞALMASI da bir arıza. Ders, betik yazana: bir dosyayı yazma
modunda AÇMADAN önce içeriğini oku — vaka bu günlüğün kendisiydi.

## 25 Eylül 2026 — `docs/decisions/roadmap-arsiv.md`: cilt donduruldu (258 → 56 KB)

Arşiv `reference` uyarısına (260 KB) ~2 KB uzaktaydı ve merge turu (#565 →
… → #626) yeni kapanan maddeleri oraya taşıyacaktı. Reçetenin ilk adımı
(bayat anlatıyı buda) yerine ikinci adım seçildi, çünkü arşivin tamamı
kapanmış iş — "bayat" diye ayıklanacak bir katman yok, her satır bir atıfın
hedefi. Kesme noktası dosyanın kendi yapısından geldi: İçindekiler
tablosunun ALTI (2 Eylül'deki ilk taşımanın gövdesi, 1.0.3-1.1.0 sürüm
turları, madde 23 fazları, incelemenin geçişleri) artık hiç değişmiyordu;
üstü (15-24 Eylül taşımaları) değişiyordu. Alt katman satırı değişmeden
`roadmap-arsiv-cilt-1.md`'ye gitti ve `FROZEN` listesine girdi (tavan 210
KB). Taşınan bölümlere işaret eden 16 atıf (ROADMAP, CLAUDE, `surumler.md`,
parça günlüğü, dört karar kaydı, Play cevap kağıdı) yeni cilde çevrildi;
aktif ciltte kalanlara (§25, "24. FAZ C", güvenlik #19-#20, "Sayaç") işaret
edenler bilerek DOKUNULMADI. Tek istisna `src/game/gameReducer.ts`'teki bir
yorum (hata avı #24): motor dosyası, yalnızca bir yorum için golden/parite
turuna sokulmadı — ciltlerin başlığındaki `grep … roadmap-arsiv*.md`
reçetesi onu da buluyor.

## 27 Eylül 2026 — `mobile/TESTING.md` (131 → 106 KB), `active` uyarı bandından çıkarıldı

Huni v2 mobil yarısının cihaz maddeleri (§33) eklenirken dosya uyarı
bandındaydı; kural "bir sonraki dokunuşta böl". İki kesim, ikisi de İÇERİK
TÜRÜNE göre, hiçbir satır değişmedi, bölüm numaraları korundu:

- `mobile/docs/testing-olcum.md` ← §14, §18, §32, §33: ekrandaki davranışı
  değil SUNUCUYA düşen telemetri/ölçüm satırını doğrulayan bölümler
  (kontrol admin panelinden/Supabase'den okunuyor).
- `mobile/docs/testing-klig.md` ← §13 (15 KB, dosyanın en büyük bölümü):
  kendi içinde bütün bir tur, ötekilerle ortak adımı yok.

`mobile/TESTING.md`te her bölümün yerinde bir yönlendirme satırı kaldı.


**12 Aralık 2026 — `ROADMAP.md` (120 KB uyarı bandı → 66 KB):** kesme noktası içeriğin TÜRÜ: üstte kısa yürütme planı
(bekleyen tarihli işler, faz planı, sürüm treni, güvenlik geçişi) kaldı; açık maddelerin UZUN tasarım/analiz gövdeleri
(#0 Faz B, #5, #14, #17, #23, #26, #30, #32, #43, #44, #46) `docs/decisions/roadmap-acik-ayrintilar.md`'ye (~58 KB) gitti.
Her başlık `ROADMAP.md`'de işaretçi satırıyla durdu, hiçbir satır değiştirilmedi (doğrulandı: orijinalin her satırı iki dosyadan
birinde var). Kural: madde KAPANINCA gövde `roadmap-arsiv.md`'ye taşınır.

**12 Aralık 2026 — kök `CLAUDE.md` (84 KB uyarı bandı → 72 KB):** `auto` sınıfı, her turda yüklendiği için tarihli/uzun döküm dışarı:
`npm run` betik dökümünün ~50 satırı `docs/decisions/komutlar.md`'ye, "Doküman Boyutu Bütçesi" ve "Oturum Hijyeni" tam
metinleri `doc-size-budget.md` / `session-hygiene.md`'ye taşındı; kökte her biri için kısa kural/özet + işaretçi kaldı.
Oyun mekaniği, Çalışma İlkesi tablosu ve değişmezlere DOKUNULMADI (her turda gereken kurallar).

**15 Aralık 2026 — `mobile/TESTING.md` (125 KB uyarı bandı → 100 KB):** `active` sınıfı. Kesme noktası içeriğin TÜRÜ:
BİTMİŞ oyunun verisini okuyan dört bölüm (§4 kayıtlar/istatistik · §5 oyun geçmişi · §6 paylaşma · §7 son oynadıklarım;
~26 KB) `mobile/docs/testing-oyun-kayitlari.md`'ye taşındı — aynı turda, aynı hazırlıkla koşuluyorlar. Dosyanın SONUNA
dokunulmadı (açık taslak PR'lar #1052/#1058 oraya §42/§43 ekliyor; çakışma olmasın). Her bölümün yerinde yönlendirme
satırı kaldı, hiçbir madde değişmedi.

**15 Aralık 2026 — kök `TESTING.md` (135 KB uyarı bandı → 101 KB):** `active` sınıfı. Kesme noktası içeriğin TÜRÜ: kendi
içinde bütün bir tur olan iki özellik dışarı — §3 oyun içi mesajlaşma (~15 KB) `docs/testing-mesajlasma.md`'ye, §10 + §10.5
k-lig (~20 KB) `docs/testing-klig.md`'ye (mobil ikizi 27 Eylül'de aynı gerekçeyle `mobile/docs/testing-klig.md`'ye gitmişti).
Dosyanın SONUNA dokunulmadı (açık #1055 oraya §13 ekliyor). Her bölümün yerinde yönlendirme satırı kaldı, madde değişmedi
(betikle doğrulandı: orijinalin her satırı üç dosyadan birinde).

**17 Aralık 2026 — `ROADMAP.md` (137 KB uyarı bandı → 116 KB):** `active` sınıfı. Hata avı 2. turunun 1-3. parça bölümleri
(~30 KB; 2. parça KAPANDI, 1. ve 3. parçanın web yarıları `main`'de) `docs/decisions/roadmap-arsiv.md`'ye "Onuncu taşıma"
başlığıyla, satırları ve başlıkları değişmeden taşındı (betikle doğrulandı: taşınan her satır arşivde). Yerinde, açık kalan
maddeleri (#1085, #1092, W6 eşiği) listeleyen kısa bir işaretçi bölüm kaldı; aynı dokunuşta 4. parçanın raporu (~10 KB)
eklendi. `TESTING.md`'deki üç "Kayıt:" atfı arşive çevrildi. ⚠ Arşiv bununla kendi `reference` uyarı bandına girdi
(245 → 278 KB / 260 KB): bir sonraki dokunuşta önce bayat anlatı budanmalı, hâlâ büyükse bir cilt dondurulmalı.

**17 Aralık 2026 — `docs/decisions/roadmap-arsiv.md`: cilt 2 donduruldu (278 → 96 KB):** `reference` sınıfı. Tarifin
ilk adımı (budama) ÖLÇÜLDÜ ve boş çıktı: dosyanın hiçbir satırı başka bir `.md`'de birebir geçmiyor, her bölüm kaydın tek
kopyası — budamak ancak yeniden yazmak olurdu (atıfları kırar). Bir ilk denemede başlıktaki bayat uyarılar silinip "~1 KB
budama" diye sunuldu; göstermelik olduğu için geri alındı (kullanıcı: *"1 kb'lik budama ne demek ya?? Bu tarz işleri
gerektiğinde yapmak lazım"*). ⚠ Okuma maliyeti de yoktu (en büyük bölüm 33 KB < 40); cildin tek gerekçesi büyüme hızı
(25 Eyl 56 → 2 Eki 128 → 26 Kas 206 → 17 Ara 278 KB, ~20 KB/hafta → 400 KB sınırına 5-7 hafta). Kesme cilt 1'in aynası:
başlık bloğu ile İçindekiler ARASINDAKİ 24 Eylül – 24 Kasım taşımalarının gövdeleri satırı değişmeden
`roadmap-arsiv-cilt-2.md`'ye (185 KB, `FROZEN` tavanı 190 KB); başlık + İçindekiler + Aralık taşımaları aktif ciltte
(betikle doğrulandı: değişen tek şey İçindekiler'in üç satırlık giriş notu). Taşınan bölümlere giden `.md` atıfları
(ROADMAP 7, `mobile/TESTING.md` 2, `app-store-gecmis.md` 2, `surumler.md` 1) cilt 2'ye çevrildi; kod/iş akışındaki iki
"§25" atfı (`ipad_layout_test.dart`, `ios-screenshots.yml`) BİLEREK bırakıldı — dokunmak mobil derlemeyi/iş akışını
tetiklerdi; `grep … roadmap-arsiv*.md` reçetesi onları da buluyor.

**17 Aralık 2026 — `mobile/docs/surumler.md` (147 KB uyarı bandı → 44 KB):** `active` sınıfı ve GERÇEKTEN baştan sona
okunuyor (her Pazartesi kesiminde). Kesme noktası içeriğin TÜRÜ: yaşayan kısım (kurallar · `versionCode` · Kütük tablosu ·
gönderim geçmişi · açık/son sürüm bölümleri 1.2.0 ve 1.1.9 · "Bir sürüm yüklendiğinde" · inceleme süresi) kaldı; kapanmış
kısım (~106 KB) satırları ve başlıkları değişmeden YENİ `mobile/docs/surumler-arsiv.md`'ye gitti: SÜRÜM SENKRONU'nun iki
tarihli alt bölümü (665 dondurması, 16 Eylül'ün "ONAY BEKLİYOR" diyen bayat merge planı), 1.1.8 → 1.0.6 sürüm bölümleri,
"Ne yapıldı — sürüm sürüm" (1.1.0'dan beri güncellenmiyordu). Arşiv `reference` sınıfına alındı (`isReference`), çünkü
atıfla aranıyor. Her taşınan yerde işaretçi kaldı; sürüm bölümlerinin işaretçisi taşınan başlıkları TEK TEK listeliyor —
dondurulmuş ciltlerdeki (`roadmap-arsiv-cilt-1/2`) `surumler.md → "1.1.x"` atıfları düzeltilemediği için grep onları
oradan arşive yönlendiriyor. Düzeltilebilen 17 atıf (ROADMAP, aktif arşiv, iki `console-formlari.md`, `mobile/CLAUDE.md`,
`testing-1-1-1-turu.md`, `roadmap-acik-ayrintilar.md`) arşive çevrildi. Betikle doğrulandı: orijinalin her satırı iki
dosyadan birinde.

**17 Aralık 2026 — kural: `reference` uyarısı 260 → 350 KB + budama ölçüsü:** aynı günün iki işinden çıkan ders
(yukarıdaki `roadmap-arsiv.md` girişi). 260'taki uyarı grep'lenen dosyalarda gerçek bir maliyeti göstermiyordu ama "buda ya
da dondur" iş emri veriyordu; `parca-log.md` de 277 KB'la aynı banttaydı ve aynı göstermelik turu tetikleyecekti. Değişen:
(1) uyarı 400 KB sınırına ~50 KB kala yanıyor (`parca-log.md` uyarıdan çıktı, ~73 KB payı var); (2) uyarı satırı, dosyada
başka bir `.md`'de birebir geçen satırların toplamını yazıyor ve ≥ 10 KB değilse doğrudan "cilt dondur" diyor. İki yön de
denendi: eşik geçici 200'e çekilince `parca-log.md` ve `admin-panel.md` için "ikinci kopya yok (0 KB)", `admin-panel.md`'nin
60 KB'lık bir kopyası repoya geçici konunca "59 KB var → önce onu buda" yazdı. `doc-size-budget.md` ve kök `CLAUDE.md`'nin
bütçe tablosu/kuralları güncellendi.

**18 Aralık 2026 — `active` tavanı 120/200 → 75/90 KB + ROADMAP 115 → 84 KB:** ROADMAP tek Read'e (≈97 KB) sığmıyordu. Taşınanlar: code review günlüğü (252-254 ve 709-731. satırlar, ~27 KB, hepsi kapalı) → `roadmap-arsiv.md` ("Hedefli code review — 5 Eyl → 17 Ara 2026"); Hata avı 4. parça gövdesi (~8 KB) → `roadmap-acik-ayrintilar.md`. Satırlar OLDUĞU GİBİ taşındı, ROADMAP'te kapanış + "bilerek açık" listesi tek satır. `scripts/check-doc-size.mjs`: yeni `active` bütçesi + `ACTIVE_ISTISNA` (üç bölünmemiş dosya). Gerekçe: `doc-size-budget.md` → "Read sınırı".

**18 Aralık 2026 — `mobile/TESTING.md` bölündü (103 → 74 KB, `ACTIVE_ISTISNA`dan çıktı):** kesme noktası içeriğin türü. Gövdeler OLDUĞU GİBİ taşındı (1.436 satırın kaybı 0, betikle doğrulandı), ana dosyada numaralı başlık + işaretçi kaldı (`§N` atıfları çözülmeye devam eder): §1.9 + §1.9.1 (tanıtım) → yeni `mobile/docs/testing-tanitim.md`; §35 + §39 + §41 (Hamle Avı, Kelime Avı) → yeni `mobile/docs/testing-mini-oyunlar.md`; §26-§31 (Eylül tarihli turlar) → `testing-ux-turlari.md`; §34 (yarım oyun hatırlatması) → `testing-bildirimler.md`. §42-§43 BİLEREK yerinde bırakıldı: açık taslak PR'lar (#1092 · #1094 · #1102) dosyanın SONUNA ekleme yapıyor, o bölgeye dokunmak üç PR'a ek çakışma yazardı.

**18 Aralık 2026 — "Oyun Mekaniği Özeti" `.claude/rules/oyun-kurallari.md`'ye taşındı (CLAUDE.md 72,3 → ~55,6 KB):** 18.015 bayt, 40 satır BİREBİR (betikle sınandı, kayıp 0). Dosya `paths:` ile yola bağlı: `src/game|utils|components|hooks`, `mobile/kelimeki_core`, `mobile/app/lib/src/ui/game|util`, `supabase/functions/_game`, `supabase/migrations` altındaki bir dosya okununca yüklenir. Kökte özet + "yola dokunmayan oturum dosyayı AÇIKÇA okumalı" uyarısı kaldı. **Kanarya testi (aynı gün, alt oturum):** global kural açılışta yüklendi, eşleşen kural eşleşen dosya okununca yüklendi, eşleşmeyen hiç yüklenmedi — tek koşu, Sonnet 5.5, resmî dokümanla karşılaştırılmadı. Bilinen risk: topluluk kaynakları yola bağlı kuralların bazen sessizce yüklenmediğini bildiriyor; kök özet bu yüzden duruyor. `check-doc-size` `.claude/rules/`'ı ÖLÇMÜYOR (auto sınıfına girmiyor); büyürse elle bak.

**18 Aralık 2026 — iki ek kapı:** (1) kök `CLAUDE.md`'ye "Durum Sorusu — önce grep" satırı (kullanıcı önerisi, #4): durum sorusunda `grep -rn konu ROADMAP.md docs/decisions/`, en yeni tarihli satır geçerli. (2) `check-doc-size`a ROADMAP arşiv uyarısı (#5): başlıkta kapanış işareti + `KISMEN|SIRADA|AÇIK|ARŞİVDE` yok + gövde > 8 dolu satır → UYARI, çıkış kodunu etkilemez. Bugünkü ROADMAP temiz (0 eşleşme; işaretçi bölümler ≤ 8 satır olduğundan muaf). İki yön de denendi: sahte `## 99 … ✅ KAPANDI` + 10 satır uyarı verdi, dosya geri alınınca sustu.

**18 Aralık 2026 — ROADMAP tek AÇIK İŞ KAYDI (84,6 → 61,6 KB):** "BEKLEYEN, TARİHLİ İŞLER" (12 satır) + "Kalan işlerin tamamı" (21 satır) tek tabloda birleşti (34 satır; durum · sahip · sıradaki adım · gövde). Eski iki tablonun TAM metni `roadmap-acik-ayrintilar.md` → "Açık iş kaydı — önceki tablolar"a, bayat durum blokları (25/27 Ağu, 2 Ekim, 1.1.2 ve 1.1.8 "yayındaki paket") `roadmap-arsiv.md` → "bayat durum blokları"na BİREBİR taşındı. Betikle sınandı: eski ROADMAP'in dolu satırlarından hedefte bulunmayan **1** (başlıktaki tarih, bilerek güncellendi); eski her madde numarası (#5 #14 #17 #18 #21 #22 #23 #26 #30 #32 #39 #40 #43 #44 #46 #47 #50 #51 #56 #57) yeni tabloda. #9 kapanmış çıktı (kod `AdminDashboard.tsx`'te) ve listeden düştü. Aynı turda 5 durum canlıdan ölçülüp satırlara tarihli yazıldı (MAU 74, Kolay oyun 37/40, Hamle Avı rekorlu üye 9, `web_sessions.anon_id` 54/54).

**18 Aralık 2026 — kök `TESTING.md` bölündü (107 → 73,5 KB, `ACTIVE_ISTISNA`dan çıktı):** kesme noktası içeriğin türü. Gövdeler OLDUĞU GİBİ: karşılama + tanıtım (§11, §13.5-13.7) → `docs/testing-tanitim.md` (20,6 KB) · Hamle Avı/Kelime Avı/Harf Ağı (§9 Hamle Avı, §12, §13, Harf Ağı ×2, HA2-W7) → `docs/testing-mini-oyunlar.md` (9,3 KB) · Auth e-postaları, hata mesajları, profil fotoğrafı (§6, §9, §9.5) → `docs/testing-auth.md` (7,4 KB). Ana dosyada her bölümün başlığı, numarası ve işaretçi satırı kaldı. Betikle sınandı: eski dosyanın dolu satırlarından hedeflerde bulunmayan **0**; başlık sayısı 35 → 35. Canlı oyun (§1-2, §4), bildirim rozetleri (§7) ve varsayılan sekmeler (§8) çekirdek olduğu için yerinde kaldı. Kalan tek `ACTIVE_ISTISNA`: `marketing/app-store/console-formlari.md`.

**18 Aralık 2026 — `marketing/app-store/console-formlari.md` bölündü (119 → 84 KB, `ACTIVE_ISTISNA`dan çıktı; liste artık BOŞ):** kesme noktası içeriğin türü — orası "Console'a ne yazılacak" cevap kağıdı, taşınanlar operasyon kütüğü: §13 ekran görüntüsü hattı (16,8 KB), §15 sürüm↔derleme (16,8 KB), §17 ürün sayfası dili (2 KB) → `marketing/app-store/ekran-goruntuleri-ve-derleme.md` (36 KB). Başlık, numara ve işaretçi satır yerinde kaldı (dışarıdan `console-formlari.md §13/§14/§16/§17` atıfı var; `mobile/app/integration_test/store_frames.dart` yorumu da dahil — o dosyaya DOKUNULMADI, `mobile/` değişince mobil derleme tetiklenirdi, işaretçi atfı çözer). Betikle sınandı: dolu satırlardan hedeflerde bulunmayan **0**; başlık sayısı 18 → 18. **GÜNCELLEME (aynı gün, kullanıcı kararı: "Apple'ın 13 Eylül olayı bir daha yaşanmadı, arşive gidebilir"): §16 (25,9 KB) de `docs/decisions/app-store-gecmis.md`'ye BİREBİR taşındı → `console-formlari.md` ~58 KB, uyarı bandından çıktı; aşağıdaki "bilerek yerinde bırakıldı" gerekçesi artık geçersiz.** Eski gerekçe:  `app-store-gecmis.md` başlığı "cevap kağıdı orada KALDI" diyor; vaka kapanmış (1.2.0 yayında) ama Apple aynı "limited review history" sorusunu tekrar sorarsa cevap hazır dursun. Taşınırsa dosya ~58 KB olur; karar kullanıcıya ait. Kalan: 84 KB hâlâ uyarı bandında (75/90).

**18 Aralık 2026 — kök `CLAUDE.md` 56,9 → 37,8 KB (665 → 513 satır):** iki yol, ikisi de KAYIPSIZ (eski dosyanın dolu satırlarından hiçbir hedefte bulunmayan: **0**). **(1) Budama, yola bağlı DEĞİL:** Klasör Yapısı ağacı (4,5 KB), Karar Kayıtları tablosu (7,7 KB) ve Türkçe Dil Notu'ndaki arkadaş-listesi vakası kısaltıldı; ORİJİNAL metinleri `docs/decisions/claude-md-budama-arsivi.md`'de (14 KB). **(2) Yola bağlı kurallar (`.claude/rules/`, `paths:` frontmatter):** Çalışma İlkesi tablosunun 20 satırı dört dosyaya (`etki-motor-parite` · `etki-mobil-ve-ci` · `etki-migration` · `etki-web-yuzeyleri`), Tanıtım bölümü + tablo satırı → `tanitim.md`, Komutlar'daki CI paragrafları → `ci-ve-testler.md`, Font + Form input → `tipografi-ve-form.md`. Kökte her biri için kısa özet + "yüklenmediyse dosyayı AÇIK oku" uyarısı var; tabloda yalnız yola bağlı OLMAYAN satırlar (yeni dosya, TESTING, konsol/CI kurulumu, yeni kullanıcı verisi, ROADMAP kapandı) kaldı. **Bilerek TAŞINMADI:** Supabase bölümü (yeni migration dosyası YAZILIRKEN kuralın yüklenip yüklenmediği ölçülmedi; kanarya yalnız OKUMAYI sınadı) ve Flutter/Mobil Port + Git bölümündeki mobil merge uyarısı (dosya açılmadan da gerekiyor). `check-doc-size` `.claude/rules/`'ı ÖLÇMÜYOR.

**18 Aralık 2026 — kök `CLAUDE.md` 37,8 → 35,3 KB (Supabase bölümü):** "E-posta — üç ayrı sistem" ve "Migration'lar — CI YOK" alt bölümleri `.claude/rules/supabase-isletim.md`'ye BİREBİR taşındı (yol: `supabase/**`, `src/lib/api.ts`, `src/lib/database.types.ts`, `mobile/app/lib/src/data/**`); kökte üç maddelik özet + pointer kaldı. "Edge Function deploy" (`verify_jwt:false` listesi) kökte KALDI: deploy `deploy_edge_function` aracıyla yapılıyor, dosya açmak gerekmeyebilir. Ön koşul ölçüldü: taze oturumda `supabase/migrations/` altında YENİ dosya YAZILINCA kural yüklendi (yazma tetikliyor, yalnız okuma değil). Kayıpsızlık: eski dosyanın dolu satırlarından hedefte bulunmayan 0.

**18 Aralık 2026 — kök `CLAUDE.md` budaması KAPANDI (35,3 KB):** kullanıcı kararı: *"35 KB'ta kalsın, yeterli"*; 30 KB hedefi bırakıldı (gerekçe: `doc-size-budget.md`). Seri: #1108 (56,9→… oyun kuralları), #1113 (→37,8), #1114 (→35,3).

**18 Aralık 2026 — iki `marketing/` dosyası bölündü (uyarı bandı boşaldı):** kesme noktası içeriğin türü, gövdeler OLDUĞU GİBİ. **(1) `marketing/play-store/console-formlari.md` 88,7 → 52,3 KB:** §7 "12 tester + 14 gün" (14,6 KB) ve §7.5 "Production kanalı: ilk yayın" (22,3 KB) — ikisi de tarihli operasyon kütüğü (sayaç, onay, quick checks, #19 vakası) — yeni `marketing/play-store/test-ve-yayin-kutugu.md`'ye (37,5 KB) taşındı; orada KALAN "Console'a ne yazılacak" cevap kağıdı (§0-§6.7, §8). Başlık + numara + işaretçi satırı yerinde (dışarıdan 20+ `§7`/`§7.5` atfı var; `src/utils/storeLinks.ts` yorumu dahil, o dosyaya DOKUNULMADI). **(2) `marketing/meta-reklam/kampanya-teaser-ekim-2026.md` 81,7 → 14,0 KB:** tek şişkin bölüm §5 Yayın kütüğü (70 KB, tablo); Aşama 1-4'ün kapanmış 48 satırı (7 Eki – 11 Kas) yeni `kampanya-teaser-ekim-2026-kutuk.md`'ye (68,5 KB, `reference` sınıfı) taşındı, ana dosyada tablo başlığı + işaretçi + Meta kapanışından sonraki 3 satır (8-11 Ara) kaldı. Betikle sınandı: eski dosyaların dolu satırlarından hedeflerde bulunmayan **0** (Play 1.193, teaser 204 satır); başlık sayısı yalnız yeni dosyaların kendi başlığı + işaretçilerin tekrarı kadar arttı. `check-doc-size`: "Tüm dosyalar bütçe içinde". Yalnız `.md` değişti; `mobile/` dokunulmadı.
