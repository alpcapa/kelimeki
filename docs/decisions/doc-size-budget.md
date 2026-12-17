# Doküman Boyutu Bütçesi — tam metin (12 Ara 2026'da kök `CLAUDE.md`'den taşındı)

> Kök `CLAUDE.md`'de özet kural kaldı. Birebir taşındı.

## Doküman Boyutu Bütçesi — `npm run check-doc-size`

Kullanıcı isteği (24 Ağustos 2026): *"md dosyalarının büyümesinden dolayı
sürekli hata alıyor ve senin işlerin takılıyordu. Dosyaları böldük ve
düzeldi. Bundan sonra tekrar aynı şeyin yaşanmaması için gerekli kontrolleri
koyup ona göre zamanında önlem alalım."*

Ders aynı gün İKİ kez alındı ve ikincisi belirleyici: bölmek sorunu
çözmedi, YER DEĞİŞTİRDİ. Yani "bir gün fark ederiz" işe yaramıyor, ölçüm
otomatik olmak zorunda. Vaka: bölme günlüğü.

`npm run check-doc-size` (bağımlılıksız node betiği) repodaki her `.md`
dosyasını ölçüp üç sınıfa ayırır — çünkü maliyetleri farklı:

| Sınıf | Ne | Uyarı / Sınır |
|---|---|---|
| **auto** | Her turda bağlama YÜKLENİR: `CLAUDE.md`, `mobile/CLAUDE.md` | 80 KB / **120 KB** |
| **active** | BAŞTAN SONA okunur ve büyümeye devam eder: `TESTING*`, `README`, `ROADMAP` | 120 KB / **200 KB** |
| **reference** | Yalnızca GREP'lenir: `docs/decisions/*`, `mobile/docs/parca-log*` | 350 KB / **400 KB** (15 Eyl 2026'da 200/300 → 260/400; 17 Ara 2026'da uyarı 260 → 350 — aşağı bkz.) |
| **frozen** | Dondurulmuş arşiv; okuması opt-in, tek kural BÜYÜMEMESİ | kendi tavanı |

**Sınır aşılınca ne yapılır** (betik zaten yazdırıyor):
- **auto** → tarihli "neden böyle" anlatılarını `docs/decisions/*.md` ya da
  `mobile/docs/*.md`'ye taşı; burada yalnızca HER YERDE geçerli kural/
  değişmez kalsın.
- **active** → bir bölüm sınırından kes. Kesme noktası boyut değil İÇERİĞİN
  TÜRÜ olsun (tek oturum ↔ iki oturum, normal kullanıcı ↔ admin — örnek:
  `TESTING.md` → `docs/testing-admin.md`).
- **reference** → **önce BÖLME.** Bu dosyalar grep'leniyor, baştan sona
  okunmuyor; bölmek çoğu zaman baytı yer değiştirmekten ibaret. Uyarı
  (350 KB) yandığında bir **cilt** dondur (`FROZEN` listesi, örnek
  `mobile/docs/parca-log*.md`). **Budama yalnızca ÖLÇÜLDÜYSE:** uyarı satırı,
  dosyada başka bir `.md`'de birebir geçen satırların toplamını kendisi
  yazar; ≥ 10 KB ise önce onu buda, değilse budanacak şey YOK — göstermelik
  budama yapma.
- **frozen** → arşive yazılmış demektir; girişi AKTİF cilde taşı.

⚠ **Bölme refleksi yalnızca baştan sona OKUNAN dosyalar için** — bir dosya
uyarı bandına girdiğinde ilk soru *"nasıl bölerim"* DEĞİL, ***"bunu baştan
sona okuyan var mı?"*** (`reference` sınıfının 29 Ağustos 2026'da neden
eklendiği, bölmenin bu repoda ödenmiş bedeli: bölme günlüğü).

**CI'da koşuyor:** `.github/workflows/docs-size.yml`, yalnızca `**/*.md`
değiştiğinde. `npm install` ve derleme YOK (saniyeler) — bu repoda
"yalnızca doküman değişikliği ücretsizdir" kuralı bilerek korunuyor.

⚠ **Uyarı bandındaki dosyayı bir sonraki dokunuşunda böl.** Uyarı, sınıra
çarpmadan önce hareket etme fırsatıdır; biriktirilirse kontrolün anlamı
kalmaz.

⚠ **İKİNCİ bir ölçü var: EN BÜYÜK BÖLÜM (15 Eylül 2026).** `reference`
sınıfında dosya boyutu VEKİL bir sayıdır — kimse baştan sona okumaz, grep
bir bölüme düşürür ve okunan o bölümdür. Betik bu yüzden her `reference`
dosyasının en büyük **yaprak bölümünü** de ölçüyor ve **40 KB**'ı aşanı
yazdırıyor. Bu bir UYARI, kapı DEĞİL (CI'ı düşürseydi ilgisiz her PR'ı bir
doküman ameliyatına rehin alırdı) ve **ilacı bölmek değil, bloğa ALT BAŞLIK
koymak** — dosya aynı kalır, grep'in düştüğü parça küçülür.

Bölüm ölçüsü `##`'den `######`'ya kadar HER seviyede kesiyor (kod çiti
içindeki `# ...` başlık sayılmaz) — grep seni en yakın başlıktan sonraki
parçaya bırakır, o başlık hangi seviyede olursa olsun. **Ders, yeni bir ölçü
eklerken: ölçünün kestiği şey ile reçetenin değiştirdiği şey AYNI olmalı;**
değilse kontrol bir iş emri değil sabit bir gürültü üretir ve gürültü
okunmaz.

⚠ **17 Aralık 2026 — `reference` uyarısı 260 → 350 KB** (kullanıcı: *"1
kb'lik budama ne demek ya?? Bu tarz işleri gerektiğinde yapmak lazım."*).
260'taki uyarı gerçek bir maliyeti göstermiyordu (okunan şey bölüm ve o ayrı
ölçülüyor) ama "bir sonraki dokunuşta buda/dondur" diyerek iş üretiyordu:
`roadmap-arsiv.md` 278 KB'ta "budandı" ve budama ~1 KB çıktı, çünkü dosyanın
hiçbir satırı başka bir yerde geçmiyordu. Bu sınıfta tek gerçek olay 400'e
çarpmak (CI düşer); uyarı artık ona ~50 KB kala yanıyor — haftada ~20 KB
büyüyen en hızlı dosyada bile 2-3 haftalık pay. Budama tahmini de kalktı:
betik ikinci kopyayı kendisi ölçüyor (`BUDAMA_ANLAMLI` = 10 KB).

Bandın 260/400'e çıkarılması, ilk (yalnızca `##` kesen) sürümün
sekiz dosyalık gürültü duvarına dönüşmesi ve düzeltmenin ölçümleri: bölme
günlüğü.

⚠ **Alt sınır da var:** betik 0 baytlık her `.md`'yi ve tabanının altına
düşen altı baştan sona okunan dosyayı (`ROADMAP`, iki `CLAUDE`, `README`,
iki `TESTING`) da düşürür — bir dosyanın BOŞALMASI da bir arıza.

**Bölme günlüğü — hangi dosya ne zaman, hangi kuralla bölündü:**
`docs/decisions/doc-size-history.md` (26 Ağustos'ta beş dosyanın birden
boşaltılması, 3 Eylül `mobile/TESTING.md`, 4 Eylül `mobile/CLAUDE.md`,
7 Eylül `TESTING.md`). Örnekler oradan okunur; buradaki kural yeter.

**Her kesme noktası boyut değil, İÇERİĞİN TÜRÜ:** kural ↔ anlatı, tek
oturum ↔ iki oturum, normal kullanıcı ↔ admin. Hiçbir satır
değiştirilmez, bölüm numaraları korunur — atıflar kırılmasın diye.

