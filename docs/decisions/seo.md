# SEO — Karar Kaydı

> docs/decisions/'e taşındı (context split, 24 Ağustos 2026).

## SEO

**Google Search Console** kurulu (mülk doğrulanmış, kullanıcı hesabında) — bu, Supabase Dashboard/Brevo ayarları gibi repoda hiçbir iz bırakmıyor, bu yüzden bu not burada duruyor. `public/sitemap.xml` (tek URL, `https://kelimeki.com/`) ve `public/robots.txt` (`Sitemap: https://kelimeki.com/sitemap.xml` satırıyla ona işaret ediyor) GSC'ye gönderilmiş durumda. **Bing Webmaster Tools** da aynı gün kuruldu, aynı `sitemap.xml`/`robots.txt` orada da gönderildi — GSC ile ilgili aşağıdaki tüm notlar (statik `lastmod`, Claude'un erişimi olmaması, PR deploy olmadan tetiklemenin işe yaramaması) Bing için de birebir geçerli; tek fark Bing'in kendi paneli (bing.com/webmasters) — "URL Denetleme"nin karşılığı orada **"URL Gönder" (Submit URL)**.

**`sitemap.xml`'in `lastmod`'u statik/elle — deploy'larla OTOMATİK güncellenmiyor.** İlk fark edildiği an (1 Ağustos 2026): kullanıcı `index.html`'in meta description'ını rakip bir oyunun adına yapılan atıftan arındırmıştı ama Google'ın SERP'te gösterdiği snippet hâlâ eskiydi. Kök sebep incelenirken iki ayrı boşluk bulundu — (1) `vite.config.ts`'teki PWA manifest `description`'ı (`dist/manifest.webmanifest`'e işleniyor, gerçekten kullanıcıya/crawler'a servis ediliyor) o güncellemede atlanmış, hâlâ aynı atfı taşıyordu; (2) `sitemap.xml`'in `lastmod`'u 12 gündür aynıydı — Google'a "bu sayfa değişti, yeniden tara" sinyali hiç gitmemişti. Anlamlı bir meta/açıklama/başlık değişikliği yapıldığında **ÜÇÜ de** (`vite.config.ts`'teki manifest `description`'ı, `public/og-image.png`'in İÇİNDEKİ metin — `npm run generate-og-image` — VE `sitemap.xml`'in `lastmod`'u, o günün tarihine) kontrol edilip güncellenmeli — `CLAUDE.md`/`README.md` senkron kontrolüyle aynı refleks. (Marka/telif hassasiyeti nedeniyle bu notta da rakip oyunun adı bilerek kullanılmıyor — bkz. 2 Ağustos 2026'daki genel temizlik.)

**17 Ağustos 2026 — ÜÇÜNCÜ yer (og-image) tam da bu listede olmadığı için bayat kaldı, kullanıcı fark etti:** `index.html` ve PWA manifest'i bir noktada "yapay zekaya **ve arkadaşlarına** karşı" olarak güncellenmişti (Canlı oyun eklendiğinden beri doğrusu bu), ama `public/og-image.png` hâlâ "yapay zekaya karşı oynanan" diyordu — yani WhatsApp/X/LinkedIn'de paylaşılan HER linkin görselinde ürün eksik tarif ediliyordu. **Kök sebep bir doküman hatasıydı:** yukarıdaki komut tablosu `npm run generate-icons`in og-image'ı da ürettiğini söylüyordu, oysa `generate-icons.mjs` ona HİÇ dokunmuyor (`grep -n "toFile" scripts/generate-icons.mjs` ile doğrulandı) — og-image'ın kendi script'i var ve o gün `package.json`'da bir npm girdisi bile YOKTU, yani açıklamayı güncelleyen biri dokümana uyup `generate-icons` koşuyor ve og-image'a hiç değmiyordu. Aynı düzeltmede `npm run generate-og-image` girdisi eklendi ve tablo düzeltildi. **Ders: "şu komut şunu da üretir" diyen bir doküman satırı, komutu koşmadan/kaynağını okumadan doğru sayılamaz** — bu proje aynı sınıf hatayı `mobile/CLAUDE.md`'de bir kez daha yaşamıştı (var olmayan bir `npm run generate-klig-paths` komutu yazılmıştı).

**Yeniden indekslemeyi hızlandırma — Claude'un GSC'ye erişimi YOK, bu adımlar kullanıcı tarafından yapılmalı:**
1. Meta/sitemap değişikliği içeren PR merge edilip **deploy olduktan SONRA** (sırası önemli — deploy olmadan tetiklemek eski içeriği yeniden tazeler).
2. GSC → **URL Denetleme (URL Inspection)** → `https://kelimeki.com/` → **"Dizine Eklenmesini İste"** — en etkili tekil adım, öncelikli yeniden tarama kuyruğuna alır (saatler-birkaç gün, garantisi yok).
3. GSC → **Sitemaps** raporunda mevcut `sitemap.xml` girdisini yeniden gönder (resubmit) — dosyanın kendisi zaten sabit URL'de olduğundan ayrıca "yüklemek" gerekmez, Google onu zaten periyodik çekiyor; resubmit yalnızca bu çekimi hemen tetikler.
4. Marka karışıklığı (ör. Google AI Overview'ın "kelimeki"yi başka bir uygulamayla — "Kelimelik" gibi — karıştırması) reindex ile alakasız, ayrı ve daha yavaş çözülen bir marka-tanınırlık sorunu (daha fazla organik arama/backlink zamanla düzeltir) — "Dizine Eklenmesini İste" bunu çözmez.

## `/nasil-oynanir/` — taranabilir kurallar sayfası (31 Ağustos 2026)

**Tetikleyici somut bir olaydı, genel bir "SEO iyileştirmesi" değil.** 17
Ağustos 2026'da Google AI Mode, Kelimeki'yi *"kelime bulucu ve sözlük
platformu"* diye TAMAMEN uydurdu (üç ekran görüntüsüyle kaydedildi). Sebep:
oyunu gerçekten anlatan tek zengin içerik `HelpModal`'daydı ve o YALNIZCA
pencere açılınca render oluyordu — taranabilir HTML'de hiç yoktu. Makineler
boşluğu kendileri doldurdu.

⚠ **CLIENT-RENDER BU İŞİ GÖRMEZDİ ve bu maddenin can alıcı noktası bu.**
Googlebot JS çalıştırıyor, ama **AI/LLM crawler'ları çalıştırmıyor** — yani
sorunu DOĞURAN tarafı tam olarak ıskalardı. Sayfa bu yüzden derleme
zamanında üretiliyor (`scripts/legal-plugin.js` → `STATIC_PAGES`), tıpkı
`/gizlilik/` ailesi gibi: 35 KB HTML, **sıfır `<script>`**, ~7,9 KB metin.

**İçerik tek kaynakta.** `HelpModal.tsx` `QuickStart` ve `DetailedRules`'ü
dışa açıyor; sayfa onları ithal ediyor. Kopya yazmak iki şeyi birden
bozardı: (a) bu projenin en sık hata sınıfı olan "iki kopya sessizce
ayrışır", (b) `mobile/app/test/help_text_parity_test.dart` O DOSYAYI
tarıyor, yani mobil parite de yalanlanırdı.

**Öksüz sayfa sorunu.** Yalnızca `sitemap.xml`de duran bir URL zayıf
keşfedilir. Karşılama katmanındaki "Nasıl oynanır?" bölümünün sonuna GERÇEK
bir `<a href="/nasil-oynanir/">` kondu — footer'daki hukuki bağlantıların
`<button>` olması (SPA penceresi açıyorlar) tam da bu boşluğu yaratıyordu.
Duman testi o bağlantının `<a>` kalmasını zorluyor.

**Bağlantı YENİ SEKMEDE açılıyor** (31 Ağustos 2026). İlk hâli aynı sekmede
geziniyordu ve bunun savunması "iç bağlantıda `target="_blank"` kullanıcıyı
şaşırtır, geri tuşunu işlevsizleştirir" idi. Kullanıcı kararı bunu tersine
çevirdi ve gerekçesi daha güçlü: *"ilk defa gelen kişiyi başka yere
göndermek yanlış"* — karşılama katmanı bir içerik sayfası değil, ilk
ziyaretçinin DÖNÜŞÜM sayfası; oradan çıkarmanın bedeli sekme sürprizinden
ağır. Genel kural hâlâ geçerli, bu bilinçli bir istisna.

**Robot tarafı etkilenmiyor** — `target`, `href`in izlenmesini değiştirmiyor;
öksüzlük çözümü aynen duruyor. Duman testi artık attribute'a değil DAVRANIŞA
bakıyor: bağlantıya tıklanınca gerçekten yeni bir sekme açılıyor mu, o sekme
`/nasil-oynanir/`e mi düşüyor ve **katman açık mı kalıyor** (asıl gerekçe bu).
`aria-label` yeni sekmeyi duyuruyor ve görünen metni de içeriyor (WCAG
"Label in Name").

⚠ **Yapılırken bir hata yapıldı ve testler yakaladı — tekrarlanmasın.**
`HelpModal.tsx`e eklenen uyarı yorumunda parite testinin regex'i ÖRNEK
OLARAK yazıldı. Tarama yorum/kod ayrımı yapmıyor: örnek, GERÇEK bir başlık
gibi sayıldı ve Dart parite testi düştü. Yani "bu kalıbı taşıma" diyen
uyarının kendisi kalıbı taşıdı. **Kaynak taraması yapan bir testin
konusunda, o test neyi arıyorsa onu yorumda örneklemekten kaçın.**

**Kalan SEO borcu:** footer'daki hukuki bağlantılar hâlâ `<button>` — o üç
sayfa yalnızca sitemap üzerinden keşfediliyor. Bu maddede bilerek
dokunulmadı (SPA penceresini açma davranışı ayrı bir karar).

## 31 Ağustos 2026 — Statik sayfaların paylaşım kartı (OG) yoktu

Sayfa canlıya çıkıp GSC/Bing'e gönderildikten sonra Bing Webmaster Tools'un
markup raporu okundu. `/` için **"2 Markup types found: JSON-LD,
OpenGraph"** yazıyordu — bu bir uyarı değil, bilgi satırı; ikisinin de
bulunması istenen durum (`index.html`'de schema.org `WebApplication` bloğu
+ `og:*` etiketleri). **Asıl bulgu raporun DEMEDİĞİ şeydi:** aynı rapor
`/nasil-oynanir/` için hiçbir markup göstermiyordu, çünkü
`renderLegalPage` (`src/legal/render.tsx`) `<head>`e yalnızca
charset/viewport/title/description/canonical/robots yazıyordu.

Hukuki sayfalar için bu boşluk zararsızdı — kimse gizlilik politikasını
paylaşmıyor. Ama `/nasil-oynanir/` **paylaşılmak için var**: karşılama
katmanı ona link veriyor ve tanıtım yaparken doğrudan atılacak adres o.
OG'siz hâlde WhatsApp/X'te çıplak URL olarak çıkıyordu. Dört statik sayfaya
birden `og:*` + `twitter:*` eklendi; görsel kök sayfayla ORTAK
(`/og-image.png`), başlık/açıklama zaten sayfaya özel.

**JSON-LD bilerek EKLENMEDİ.** Doğal aday `HowTo` şemasıydı, ama Google
2023'te `HowTo` zengin sonuçlarını tamamen kaldırdı; `FAQPage` de artık
yalnızca resmi/sağlık sitelerinde gösteriliyor. Yani bakım maliyeti
karşılığında görünür bir kazanç beklenmiyor. Beklenti değişirse burası
yeniden değerlendirilsin.

**`sitemap.xml`'in `lastmod` kuralı GENİŞLEDİ.** Bu dosyanın yukarısındaki
kural "anlamlı bir meta/açıklama/başlık değişikliği" diyordu. Yeni sayfayı
ekleyen PR `/`'ın `lastmod`'una dokunmamıştı — oysa `/` DEĞİŞMİŞTİ (yeni
sayfaya giden bağlantı oraya eklendi). Sonuç çelişkili bir sinyaldi:
panelden "şu sayfayı yeniden tara" derken sitemap "o sayfa değişmedi"
diyordu. Kural artık şu: **bir sayfanın ÇIKAN BAĞLANTILARI değiştiyse o
sayfanın da `lastmod`'u güncellenir** — özellikle yeni bir sayfanın tek
keşif yolu o bağlantıysa.

**Bir hata daha, aynı sınıftan (açıklama yorumu kodu bozdu).** OG bloğunu
anlatan yorum HTML yorumu olarak **template literal'in İÇİNE** yazıldı ve
içindeki backtick'ler dizeyi erken kapattı → `TS1005`, derleme düştü.
Üstelik yorum üretilen dört sayfanın da HTML'ine giriyordu. Açıklama
fonksiyonun üstündeki TS yorumuna taşındı. Bu, bir gün önceki parite-testi
olayının kardeşi: **açıklama metni, açıkladığı mekanizmanın içine
yazılmaz.**

**Regresyon:** duman testi 44 → **46**. Yeni test İKİ sayfayı birden
okuyor (`/nasil-oynanir/` + `/gizlilik/`) — tek sayfa yeterli olsaydı
sabit yazılmış bir başlık/URL de testi geçerdi; değerlerin sayfaya GÖRE
değiştiği kanıtlanmalı. Ayrıca `og:description` sayfanın kendi
`description`'ıyla KARŞILAŞTIRILIYOR, sabitle değil. Negatif eşler: `og:url`
satırı silinince 2 test düşüyor, `og:description` genel bir metne
çevrilince 2 test düşüyor.

## `/nasil-oynanir/` GSC takibi — "Crawled, currently not indexed" (1 Eylül 2026)

Sayfa 31 Ağustos'ta çıktı (#386), aynı gece Google **taradı** (20:11,
Googlebot smartphone) ama URL denetimi hâlâ *"URL is not on Google —
Crawled, currently not indexed"* diyor. **Bu bir arıza değil**, yeni bir
sayfa için normal ara durum: tarama ile indeksleme kararı ayrı adımlar ve
ikincisi günler–haftalar sürebiliyor. Zorlayacak bir kol YOK; "Request
indexing"e tekrar basmak hızlandırmıyor.

**Panik ettirebilecek İKİ satır ve gerçekleri — sonraki oturum bunları
sıfırdan araştırmasın:**

| Denetimdeki satır | Gerçek |
|---|---|
| `Sitemaps: Temporary processing error` | **Geçici, sitemap sağlam.** Aynı anda GSC'nin **Indexing → Sitemaps** sayfası `Success · 5 URL` diyordu (kullanıcı doğruladı). URL denetimi panelindeki bu satır o anki sitemap EŞLEŞTİRMESİNİ gösteriyor; sitemap'in gerçek durumu Sitemaps sayfasındadır. **Kural: bu satırı tek başına kanıt sayma, Sitemaps sayfasına bak.** |
| `Referring page: None detected` | Bağlantı YAYINDA. `/` sayfasında gerçek bir `<a href="/nasil-oynanir/">Kuralların tamamı →</a>` var (#389, duman testiyle kilitli). Google'ın kendi notu da hedgeliyor: *"URL might be known from other sources that are currently not reported."* Bu alan geç güncelleniyor. |

**Yayındaki dört şey ölçüldü (WebFetch ile, 1 Eylül 2026) ve dördü de
doğru** — yani takıldığı yer bizim tarafımızda değil:

- `sitemap.xml` → 5 URL, `/nasil-oynanir/` içinde, `lastmod 2026-08-31`
- `robots.txt` → `Allow: /` + `Sitemap:` satırı, engel yok
- sayfa → ~2.200+ kelime gerçek metin, `robots: index,follow`, canonical +
  description yerinde
- `/` → gerçek (JS'siz HTML'de duran) bağlantı

⚠ **WebFetch sayfayı markdown'a çeviriyor, `<head>` etiketlerini DÜŞÜRÜYOR.**
İlk okumada canonical/description "yok" görünüyor — bu bir ÖLÇÜM DEĞİL.
Doğrusu üretilmiş dosyaya bakmak (`dist/nasil-oynanir/index.html`) ya da
üreticiyi okumak (`src/legal/render.tsx`). Aynı tuzağa düşme.

**Aksiyon: beklemek.** Birkaç gün sonra aynı denetim tekrarlanır; "Referring
page" satırının `kelimeki.com/` olması ya da sayfanın indekslenmesi
beklenen sonuç.

## GSC okuması + Google arama reklamı sorusu (30 Eylül 2026)

**Ölçüm** (GSC → Performance, Web, son 3 ay, kullanıcının ekran görüntüsü):
sorgu tablosunda TEK satır var — `kelimeki` · 26 tık · 30 gösterim.
Toplamlar: **50 tık · 72 gösterim · CTR %69,4 · ortalama konum 1,1** —
yani 24 tık / 42 gösterim GSC'nin gizlediği düşük hacimli sorgulardan geliyor,
ama ortalama konum 1,1 olduğu için onlar da neredeyse kesin marka varyantları
(tür aramalarında gösterim olsaydı ortalama konum aşağı çekilirdi). Sonuç:
site Google'da yalnızca KENDİ ADIYLA bulunuyor.

**İndeks:** Pages → Indexed pages = **1 sayfa** (`https://kelimeki.com/`,
son tarama 21 Eyl), Temmuz sonundan beri sabit. Sitemap'te 5 URL var;
`/nasil-oynanir/` (tür aramaları için yazılan sayfa) 1 Eylül'deki "Crawled,
currently not indexed" durumundan **bir ayda çıkmadı** — "birkaç gün bekle"
notu (yukarıdaki bölüm) artık geçerli değil; bu Google'ın bir kalite/otorite
kararı. Kod tarafında bilinen bir eksik yok (1 Eylül denetimi); kaldıraç
dış bağlantılar (mağaza sayfaları, Meta sayfası vb.).

**Soru:** Apple Ads'in benzeri Google arama reklamı mantıklı mı?
**Karar: şimdilik HAYIR, ~14 Ekim'de yeniden bak** (Apple Ads ilk okuması +
Meta Faz 1 sonucu). Gerekçe: (1) tür aramalarının hacmi düşük — App Store'da
dört genel kelime 1/5 (`marketing/app-store/apple-ads.md`); (2) Google trafiği
web karşılamasına iner, orada ziyaretçinin %63'ü ayrılıyor (#701'in etkisi
henüz ölçülmedi); (3) üçüncü ücretli kanal atfı karıştırır. Organik yoldan
tür aramalarına çıkmak uzun vadeli; kısa vadede o aramalarda görünmenin tek
yolu ücretli. Denenirse: Search kampanyası, Exact, ~$2/gün, `?ref=` etiketli
link — App kampanyası DEĞİL (anahtar kelime seçtirmiyor).

**Yeniden deneme (30 Eylül 2026):** `/nasil-oynanir/` için URL denetimi →
"Test live URL" → "Request indexing" **yapıldı (13:00)**: canlı test "URL is
available to Google · Page can be indexed" — teknik engel YOK, karar
tamamen Google'ın. Sonuç ~14 Ekim'de Pages → Indexed pages'tan okunacak.
(Aynı turda URL yanlışlıkla "Add a new sitemap" kutusuna girildi → GSC
"Sitemap is HTML" hatası verdi; zararsız, ⋮ → Remove sitemap ile silinir.) Bir kez basılır;
tekrar basmak hızlandırmıyor (yukarı bkz.). Aynı turda `sitemap.xml`'de `/`
için `lastmod` 2026-08-31 → 2026-09-30 düzeltildi (karşılama 27-30 Eyl'de
değişti, #661/#668/#701). ⚠ `sitemap.xml` ELLE yazılıyor, üretici yok —
karşılama ya da `/nasil-oynanir/` içeriği değişince `lastmod`u da güncelle.
**13:04:** #704 yayında (`5b66704`), `sitemap.xml` GSC'ye yeniden gönderildi →
Submitted/Last read 30 Eyl · Success · 5 sayfa. Hatalı `nasil-oynanir`
sitemap kaydı silindi (listede yalnızca `sitemap.xml` var). Açık iş yok;
sıradaki adım ~14 Ekim okuması.

## GSC okuması — 6 Kasım 2026 (kullanıcının ekran görüntüleri)

**Ölçüm** (Performance, Web, son 3 ay): **59 tık · 98 gösterim · CTR %60,2 ·
ortalama konum 1,6.** Sorgu tablosunda TEK satır: `kelimeki` (37 tık · 45
gösterim); kalan 22 tık gizlenen düşük hacimli sorgular. 30 Eylül okumasıyla
(50 tık / 72 gösterim) aynı tablo: site yalnızca kendi adıyla bulunuyor, tür
aramalarında ("kelime oyunu") hiç gösterim YOK — kullanıcı da Google'da 10
sayfa gezip bulamadı.

**İndeks:** Indexed **2** (`/` son tarama 17 Eki, `/nasil-oynanir/` 30 Eyl;
30 Eylül'deki 1'den bir artış — `/nasil-oynanir/` sonunda girdi). Not indexed
**6**: *Page with redirect* 3 (http/www varyantları, normal) + *Discovered -
currently not indexed* 3 (büyük olasılıkla `/gizlilik/`, `/kullanim-kosullari/`,
`/hesap-silme/` — sitemap'teki 5 URL'in 2+3'ü; URL'ler satıra tıklanıp
doğrulanmadı) + *Crawled - currently not indexed* 0. Teknik engel yok.

**Karar/sonuç:** reklam sıralamayı etkilemez; asıl eksik (a) tür aramalarına
hizmet eden içerik sayfası sayısı (1) ve (b) dış bağlantı. Google arama
reklamı kararı 30 Eylül'deki gibi duruyor (şimdilik hayır).
**Önerilen sıra:** `/nasil-oynanir/` başlığına "kelime oyunu" eklemek →
dış bağlantılar → ancak o zaman 3-4 özgün içerik sayfası (ince içerik
`Crawled - not indexed`'e düşme riski taşır; `/nasil-oynanir/` bir ay orada
kaldı).

**6 Kasım 2026 — uygulanan düzeltmeler:** `/nasil-oynanir/` başlığı "Nasıl
Oynanır" → **"Kelime Oyunu Nasıl Oynanır? Kurallar ve Puanlama"** (h1, `<title>`
ve OG başlığı aynı kaynaktan; duman testleri alt dize eşleştiriyor, değişmedi);
ana sayfa meta açıklamasına "Türkçe" eklendi; `sitemap.xml` `lastmod` `/` ve
`/nasil-oynanir/` için 2026-11-06. Deploy sonrası GSC'de `/nasil-oynanir/` için
bir kez "Request indexing" gerekir.

## Karar — kelime bulucu / "kopya" araçlarına link verilmez (7 Kasım 2026)

**Vaka:** Kelimelodi.com (bir "Kelime Bulucu" sitesi, çok sayıda indeksli
sayfası var) 6-7 Kasım'da işbirliği teklif etti: tanıtım yazısı + "2027'nin en
popüler kelime oyunları" listesi, **karşılığında Kelimeki sitesinden kendisine
link**. Kullanıcı (Alp) reddetti.

**Karar:** Kelimeki'nin hiçbir yüzeyinden (site, `/nasil-oynanir/`, karşılama,
altbilgi, uygulama, mağaza metni) kelime bulucu, anagram çözücü ya da benzeri
"kopya" araçlarına link verilmez. Gerekçe (kullanıcı): Kelimeki puanlı ve
rekabetçi bir oyun; oyuncuyu kopya araçlarına yönlendirmek adil oyunla
çelişir. Karşılıklı link şartı olan teklifler bu yüzden otomatik olarak elenir.

**Gizlenmiş link ASLA:** Google gizli bağlantıyı spam sayar (manuel ceza riski;
indekste zaten güçsüz bir site için ağır), karşı tarafa karşı da dürüst
değildir. Karşılıklı link gerekiyorsa görünür ve `rel="nofollow"` olmalı —
ama bu kararla kelime bulucular için hiç gerekmez.

**Karşı teklif (gönderildi):** karşılıksız kısa haber/tanıtım; metin, görsel ve
mağaza bağlantılarını biz hazırlarız. Kabul edilmezse kapanır, ısrar yok.
**Not:** bu tür sitelerin "çok indeksli sayfası" çoğu zaman otomatik üretilmiş
harf kombinasyonu sayfalarıdır; bağlantı değeri göründüğünden düşüktür.

**10 Kasım 2026 — durum:** karşı teklif Kelimelodi'ye iletildi (kullanıcı
bildirdi), henüz cevap gelmedi. Bekleyen iş YOK: ısrar edilmez, kabul gelirse
metin/görsel/mağaza bağlantılarını biz hazırlarız, gelmezse konu kapanır.

## GSC okuması — 11 Aralık 2026 (kullanıcının ekran görüntüleri)

Tetik: GSC e-postası *"New reason preventing your pages from being indexed:
Alternate page with proper canonical tag"*. **Sonuç: düzeltilecek bir şey
YOK, kod değişmedi.** Rapor (son güncelleme 7 Ara): 2 indexed · 7 not indexed.

| Neden | Sayfa | Hangi URL'ler | Durum |
|---|---|---|---|
| Page with redirect | 3 | `http://kelimeki.com/`, `http://www.kelimeki.com/`, `https://www.kelimeki.com/` | Doğru — hepsi `https://kelimeki.com/`a yönleniyor |
| Alternate page with proper canonical tag | 1 | `https://kelimeki.com/?ref=li-hakkinda` (LinkedIn "Hakkında" bağlantısı) | Doğru — canonical ana sayfa |
| Discovered – currently not indexed | 3 | `/gizlilik/`, `/hesap-silme/`, `/kullanim-kosullari/` | Henüz taranmadı; kullanıcı üçü için **Request indexing** yaptı (11 Ara) |

Sitemap (`/sitemap.xml`, gönderim 30 Eyl, son okuma 7 Ara): **Success, 5
URL**, hepsi sondaki `/` ile — son adreslerle birebir aynı, yönlendirme
çakışması yok. Indexed 2 = büyük ihtimalle `/` + `/nasil-oynanir/`.
URL Inspection hukuki sayfalarda "Referring page: None detected" diyor; bu
henüz taranmamış sayfa için beklenen, footer linkinin yokluğunu KANITLAMAZ.
**Sıradaki bakış: ~25 Ara 2026** — üç hukuki sayfa Pages raporunda Indexed'e
geçti mi. Mağazalar bu sayfaların açılabilir olmasını ister, dizinde olmasını
istemez; geçmezse acil değil.

