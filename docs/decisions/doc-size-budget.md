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
| **active** | BAŞTAN SONA okunur ve büyümeye devam eder: `TESTING*`, `README`, `ROADMAP` | 75 KB / **90 KB** (18 Ara 2026'da 120/200'den; ölçüt: Read sınırı, aşağı bkz.) |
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

⚠ **18 Aralık 2026 — `active` tavanı 120/200 → 75/90 KB: ölçüt "Read sınırı".** Kullanıcı sorusu: *"200 KB doğru boyut mu emin olamadım"*. Ölçüt `active` sınıfı için dosya sistemi değil **okuma aracı**: Read çağrısı varsayılan olarak **25.000 token** ile sınırlı (Claude Code, `File content … exceeds maximum allowed tokens (25000)`), Türkçe'de ölçülen oran ~3,9 bayt/token → **tek okumada ≈ 97 KB**. ROADMAP 115 KB'ta (~29.500 token) tek okumaya SIĞMIYORDU ve ajan onu parça parça okuyup bölümleri atlıyordu; bu, "kapanmış iş hâlâ açık görünüyor" hatalarının (code review aşama 4-5, 17 Ara 2026) bir bileşeniydi. Bu yüzden `active` için tavan ≈ 90 KB (Read sınırının altında pay).
`auto` sınıfı (kök `CLAUDE.md`) ayrı bir ölçüt: her tur bağlama girer. Dış öneri (ikincil kaynaklar, Anthropic memory rehberine atfen): CLAUDE.md < ~200 satır, daha sıkı uygulayanlar 60-150 satır; uzun bağlamda talimat uyumu düşüyor. Bizimki 685 satır / 72 KB (~18.500 token/tur) — `auto` tavanı (120 KB) bu yüzden de gevşek; hedef ≤ 30 KB, tarihli anlatılar `docs/decisions/*`'a (devam eden iş, aşağıdaki "Sıradaki" notuna bak). **18 Ara 2026 KARAR (kullanıcı: "35 KB'ta kalsın, yeterli"): kök `CLAUDE.md` ~35 KB'ta KALIR, 30 KB hedefi bırakıldı** — kalan parçalar (Deploy Doğrulaması, Flutter/Mobil Port, Git'teki mobil-merge uyarısı, `verify_jwt:false` listesi) dosya açılmadan da gereken kurallar, yola bağlı kurala taşımak doğruluk riski doğurur. Taşıma ancak yeni bir somut sorun çıkarsa yeniden açılır.
**Bölünmemiş `active` dosyalar** (`ACTIVE_ISTISNA`, scripts/check-doc-size.mjs; tek kural BÜYÜMEMESİ, bölününce listeden çıkar): (`marketing/app-store/console-formlari.md` 18 Ara 2026'da bölündü: 119 → 59 KB, listeden çıktı; §13/§15/§17 → `marketing/app-store/ekran-goruntuleri-ve-derleme.md`, §16 → `docs/decisions/app-store-gecmis.md`; kalan `ACTIVE_ISTISNA` BOŞ.) (`mobile/TESTING.md` 18 Ara 2026'da bölündü: 103 → 74 KB; kök `TESTING.md` aynı gün bölündü: 107 → 73,5 KB; ikisi de listeden çıktı.) `marketing/play-store/console-formlari.md` (89 → 52 KB; §7 + §7.5 → `marketing/play-store/test-ve-yayin-kutugu.md`) ve `marketing/meta-reklam/kampanya-teaser-ekim-2026.md` (82 → 14 KB; §5'in kapanmış 7 Eki–11 Kas satırları → `kampanya-teaser-ekim-2026-kutuk.md`) 18 Ara 2026'da bölündü; uyarı bandında `active` dosya kalmadı.
**ROADMAP kuralı (aynı gün):** her iş için TEK durum; durum değişince satır YERİNDE güncellenir, yeni "güncelleme" satırı eklenmez. Code review günlüğü (aşama 1-5, CRON_SECRET, `notify-your-turn`, Auth OTP; ~27 KB) ve Hata avı 4. parça gövdesi (~8 KB) taşındı: ROADMAP 115 → 84 KB.

