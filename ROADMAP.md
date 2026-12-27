# Kelimeki — Sıradaki İşler (18 Aralık 2026)

## ⏰ AÇIK İŞ KAYDI — oturuma başlarken İLK burayı oku (18 Aralık 2026'da yeniden kuruldu)

**Her açık iş TEK satır; durum değişince satır YERİNDE güncellenir, yeni satır eklenmez.** Sütunlar: durum · sahip · sıradaki adım (tarihli) · gövde. Durum sözlüğü: KOD PR'DA · KARAR BEKLİYOR · TARİH BEKLİYOR · KOŞULA BAĞLI · İZLEME · KISMEN · ERTELENDİ · PARKTA. Satır uzunluğu ~350 karakteri aşmaz; fazlası `docs/decisions/roadmap-acik-ayrintilar.md`'de aynı numarayla. **Önceki iki tablonun ("BEKLEYEN, TARİHLİ İŞLER" 12 satır + "Kalan işlerin tamamı" 21 satır) TAM metni birebir oradadır:** "Açık iş kaydı — önceki tablolar (18 Aralık 2026'da taşındı)". Oturum başında bunu ve `git branch -r` ile PR'sız dalları kontrol et. Sayılar (MAU, oyun sayısı) tarihli ve ÖLÇÜLMÜŞTÜR; kullanmadan önce yeniden ölç.

| # | İş | Durum | Sahip | Sıradaki adım (tarih) | Gövde |
|---|---|---|---|---|---|
| 1.2.1 | Mobil sürüm treni: #1081 · #1085 · #1092 · #1094 · #1102 · #1120 · #1124 · #1128 · #1133 · arkadaş şeridi (port) | TARİH BEKLİYOR | kullanıcı (tarih) / ajan (kesim) | Kesim günü sırayla merge (#1085, #1081, #1092, #1094, #1102, #1120, #1124), her birinden sonra rebase + CI (**24 Ara:** #1124 trene eklendi — Harf Ağı 4×4 süresi 4 dk + puan tablosu, web önizlemesinde onaylı; #1120 üzerine kurulu: #1120 girince base `main` + rebase, CI henüz koşmadı; #1120'nin son commit'inde de CI yok); mobil tetik kontrolü. **18 Ara:** doc-size kapandı (#1116); sıradaki ana iş bu. **18 Ara:** dal temizliği kullanıcı arayüzünden yapıldı; uzakta yalnız 5 taslak PR dalı + `main` kaldı. Kesim TestFlight'a build gönderir | CLAUDE.md "Git / Branch" |
| HA2 | Hata avı 2. tur açık kalanlar (HA2-1/2, W1·W2·W6·W7, B3 port) | KOD PR'DA | ajan | 1.2.1 satırına bağlı; kesimden sonra ROADMAP'ten arşive taşı. Ayrıca karar bekleyen: 7+ gün kimsenin uğramadığı Canlı oyunlar için süpürme cron'u | acik-ayrintilar "Hata avı 2. tur" |
| #23 | Kolay YZ saha okuması | KOŞULA BAĞLI | ajan | ≥40 oyun olunca oku (18 Ara ölçüm: **37**; 2 Kas+, 2 kişilik, teslimsiz). Hedef insan ~%65; tutmuyorsa kadran `ai-levels.md` §9. Eski "100 oyun, >%40" ölçütü kaldırıldı (çelişiyordu) | ai-levels §9 |
| #46 | MAU 1.200 (11 Eki 2027) | İZLEME | ajan | Tanım: 28 gün benzersiz `game_starts` cihaz. **24 Ara: 67** (18 Ara 74; 11 Eki 317; reklam kapalı). 24 Ara: elde tutma D1 %15 / D7 %3,7 (uygulama), yatırımcı raporu yazıldı. **25 Ara:** elde tutma planı ÖNERİLDİ (onay bekliyor): 3 kişi izle → iOS sessiz izin (1.2.2) → `move_5` okuması | acik-ayrintilar #46 |
| Meta | Meta reklamı | TARİH BEKLİYOR | kullanıcı | KAPALI; Ocak 2027'de ≤₺500 tek değişkenli test (ölçüt web `move_5`; reklam hep ana sayfaya). Eşik önceden yazılır | `marketing/buyume-yol-haritasi-kasim-2026.md` |
| HA-dönüş | Hamle Avı 2./3. gün dönüş | KARAR BEKLİYOR | ajan okur, kullanıcı karar | Kohort: ilk oyunu 9 Ara+ cihazlar, 15 cihaz + 7 gün, en geç 15 Oca 2027. ≥%30 kanca · %15-30 elde tutma · <%15 harcama yok | yol haritası §3c |
| Kayıt | Misafir→kayıt (oyun sonu çağrısı, 1.1.8+) | İZLEME | ajan | Kohort: 1.1.8+ ilk bitiren 15 cihaz, 7 gün içinde `signup`; en geç 15 Oca 2027. ≥4 işliyor · 2-3 belirsiz · ≤1 önce görülme ölç | acik-ayrintilar |
| #731 | Yarım oyun hatırlatması: izin isteme yeri | KARAR BEKLİYOR | kullanıcı | 8 Ara ölçümü: izin kartı Android %17, iOS %6 kabul. İzin yerine karar | ROADMAP "sürüme binecekler" → acik-ayrintilar |
| P90 | Play bellek (P90) + DEX | TARİH BEKLİYOR | ajan | Ocak sonu Android vitals'a tekrar bak; SON TARİH 15 Şub 2027. DEX muaf (1,09 MB) | acik-ayrintilar |
| #50 | iOS 27 SDK zorunluluğu (ITMS-90725) | TARİH BEKLİYOR | ajan | SON TARİH Nisan 2027. **24 Ara ölçüldü:** `xcode-27` etiketinde VAR, `macos-latest`te YOK; 1.2.1 kesiminden SONRA taslak PR derlemesinde dene, `main`'e kör girmesin | acik-ayrintilar #50 |
| iOS-yayın | iOS yayını: "Automatically release" seç | KARAR UYGULANACAK | kullanıcı | Sonraki iOS gönderiminde işaretle; sonra satırı sil, `console-formlari.md`'ye işle | acik-ayrintilar |
| Admin-RPC | Admin RPC'leri 8 sn timeout sınırında | İZLEME | ajan | Sık görülürse kaynak bölüm adını hata kutusuna ekle + `retention_cohorts_v2` / `active_players_series` iyileştir | acik-ayrintilar |
| #46-1 | Parça 218 `land` kanalı + Play Data safety formu | TARİH BEKLİYOR | kullanıcı | "Daha sonra bakarım" (30 Eki); adımlar `testing-olcum.md` §33 | acik-ayrintilar |
| HA-sil | Hamle Avı hesap silme testi | KARAR BEKLİYOR | kullanıcı | Hesapta rekor varken sil → `hamle_avi_stats` satırı gitti mi | `mobile/TESTING.md` §35 |
| Ziyaretçi | Admin "Hemen çıkan" sütunu | DOĞRULA | ajan | "Birkaç gün sonra bak" (Ekim öncesi, tarihsiz) — bayat görünüyor; bakıp sil | — |
| #30 | `tutorial_events` `anon_id` cihaz paydası | KISMEN | ajan | Yazım sahada (1.1.2); kalan: cihaz paydasına dönüş kararı | acik-ayrintilar #30 |
| #40 | Huni v2 mobil yarısı: Data safety / gizlilik cihaz modeli kontrolü | KARAR BEKLİYOR | kullanıcı | Play Data safety + App Store gizlilik beyanı kontrolü | funnel-v2.md |
| #47 | `web_sessions.anon_id` doğrulaması | KISMEN | ajan | **18 Ara ölçüm:** son 7 günde 54/54 satırda `anon_id` dolu, ilk dolu 18 Eki 15:51. Kalan: admin "Mağaza (cihaz)" > 0 teyidi (`testing-admin.md` §9.23) | funnel-v2.md |
| #26 | Web→mağaza yönlendirme: kalan iki satır | KOŞULA BAĞLI | ajan | Android'de uygulaması yüklü misafir (`asset_statements`) · manifest `related_applications` (ÖLÇMEDEN AÇMA) | acik-ayrintilar #26 |
| #43 | Passkey: web Android Chrome + masaüstü turu; PORT yarısı | KISMEN | ajan / kullanıcı | Web tur `TESTING.md`; port sonraya (ayrı tren) | acik-ayrintilar #43 |
| #51 | k-lig "Hamle Avı" sekmesi + yatay kaydırılır şerit | KOŞULA BAĞLI | ajan | Tetik: rekorlu üye 40-50. **18 Ara: 9** (27 Kas: 8; en yüksek seri 12). Sayaç sunucusu canlı; istemci durumu doğrulanmadı | acik-ayrintilar #51 |
| #56 | Kelime Avı sonuç ölçümü + admin kartı | KISMEN | ajan | Sunucu canlı (15 Ara). Web istemcisi + Gizlilik §6 (12) → port → admin kartı → TESTING. **İstemci durumu doğrulanmadı** | acik-ayrintilar #56 |
| #57 | Harf Ağı sonuç ölçümü/admin kartı | KISMEN | ajan | Web yayında, port `main`'de (1.2.0). Ölçüm #56 kalıbıyla | product-backlog.md |
| #58 | Harf Ağı + Kelime Avı rekoru hesaba bağlansın (web ↔ uygulama aynı rekor) | KOD PR'DA | ajan / kullanıcı (migration onayı) | **19 Ara:** kullanıcı onayı "ikisini de yap"; taslak PR #1120 (sunucu + web + port + Gizlilik ikizi, TEK PR: Gizlilik metni web↔port kilitli). **19 Ara: migration CANLIYA UYGULANDI** (kullanıcı onayı; versiyon `20261219135917`, tablolar RLS açık/istemci grant yok, işlevlerde `anon` yok, geri alınan işlemle sınandı, tablolar boş). Kesimde SON sırada (#1102'den sonra), `mobile/docs/surumler.md` senkronu | acik-ayrintilar #58 |
| #18 | `submit_move` puan hakemliği | İZLEME | ajan | Gölge fazı; `move_shadow_diffs` payda ile oku. **Bu turda ölçülmedi** | acik-ayrintilar #18 |
| #21 | Advisor gürültüsü + Auth ayarları | KISMEN | kullanıcı | Auth ayarları Dashboard'da elle | ROADMAP §21 |
| #22 | `feedback` hız sınırı XFF ile atlanabilir | KARAR BEKLİYOR | ajan | Ölçülmedi; canlıda çalışan kontrol | ROADMAP §22 |
| #14 | Uzun modal listeleri tembel inşa | İZLEME | ajan | Eşiğe bağlı | acik-ayrintilar #14 |
| #32 | E-posta onayı kullanıcı kaybı kapısı | ERTELENDİ | kullanıcı | "Daha sonra bakalım" (20 Eyl) | acik-ayrintilar #32 |
| #39 | Takma isim değişince geçmiş oyunlarda eski isim | ERTELENDİ | kullanıcı | "Sonra bakılacak" (23 Eyl) | ROADMAP "Sonra / bloke" |
| #17 | Google ile giriş/kayıt | ERTELENDİ | kullanıcı | Migration BLOKER; sunucu → web → mobil | acik-ayrintilar #17 |
| #44 | Takım Ligi (2'şer kişilik) | PARKTA | kullanıcı | Tasarım onaylı, ileriki sürümler | team-league.md |
| #5 | k-lig puan grafiği | PARKTA | kullanıcı | İsteğe bağlı | acik-ayrintilar #5 |
| Ölçü | Sonuç | Karşılaştırma |
| #46 MAU (28 gün `game_starts`) | **74** (son olay 18 Ara 07:37 UTC) | 11 Eki: 317 |
| #51 `best_streak > 0` üye | **9**, en yüksek seri 12 | 27 Kas: 8 |
| #47 `web_sessions.anon_id` | son 7 gün **54/54** dolu; ilk dolu 18 Eki 15:51 | admin kartı > 0 ölçülmedi |
| #23 Kolay oyun (2 Kas+, 2 kişilik, teslimsiz) | **37** | eşik 40; toplam kolay 175 |
| #9 | kod mevcut, gövde arşivde | KAPANDI |


**Bu dosya bir FİKİR LİSTESİ DEĞİL, sıralı bir yürütme planı.** Kök
`CLAUDE.md`'deki "Sonraya Bırakılan Ürün Fikirleri" bölümü *ne* yapılacağını
ve *neden* ertelendiğini anlatır; burası *hangi sırayla*, *hangi modelle* ve
*hangi tuzaklara dikkat ederek* yapılacağını anlatır.

**Burada YALNIZCA AÇIK maddeler yaşar, her iş için TEK durum.** Durum değişince satırı YERİNDE güncelle; "güncelleme" satırı EKLEME (18 Ara 2026: code review aynı konuda 4 satırda dağılmış, ajan eski olanı okudu). Sonuç/günlük `docs/decisions/*`'a gider. Bir madde kapandığında (✅ /
YAPILDI / KAPANDI / CANLIDA / SAHADA) **aynı PR'da**
`docs/decisions/roadmap-arsiv.md`'ye taşınır — başlığı, madde numarası ve
tek tek satırları değiştirilmeden, böylece ona yapılan atıflar kırılmaz.
Kalıcı bir ders üretmişse dersin kendisi ayrıca ilgili bölümün tarihli
notuna geçer (projenin genel "değişiklik = tarihli not" disiplini).

⚠ **Aşağıda bir bölüme atıf görüp bulamıyorsan arşive bak** — "Faz 1-7",
"1.0.3/1.0.4 sürüm turu", "madde 1/6/10/11/12/13/16" ve "Sürüm A" 2 Eylül
2026'da oraya taşındı. O gün ölçüldü: dosyanın **%45'i** kapanmış işti ve
118 KB'a bu yüzden çıkmıştı — eşik düşük olduğu için değil, bu kural
uygulanmadığı için.


---

## Faz planı — kalan işlerin YAYIN sırası (29 Ağustos 2026)

Kullanıcı isteği: *"Tüm işleri fazlandırıp plan yapalım. Uygun gördüğün
maddeleri ona göre birleştirip sırayla yayına alalım."*

Bu bölüm aşağıdaki maddelerin YERİNE geçmez — onların **hangi paketle
çıkacağını** söyler. Madde 0 (FAZ B) omurgaydı — 24 Eylül 2026'da
KAPANDI (Play production).

**Fazları belirleyen tek kısıt, bir tercih değil bir ölçüm:**

| Değişiklik türü | Bedeli | Ne zaman canlıda |
|---|---|---|
| İstemci (Flutter) | paket + Play incelemesi + cihaz turu | sürüm turu |
| Sunucu (migration / Edge Function) | yok | **anında**, merge'den bağımsız |
| Web (`src/`) | yok | `main`'e merge → Vercel |

Yani maddeleri "konu"ya göre değil **paketlenebilirliğe** göre grupladım.
Sonuç: kalan HER ŞEY **iki sürüm turuna** sığıyor — bildirim işinin yarısı
sunucu tarafında olduğu için sürüm beklemiyor.

### Kalan işlerin tamamı — tek bakışta (26 Eylül 2026'da yeniden yazıldı)
Bu bölümün iki eski tablosu **yukarıdaki AÇIK İŞ KAYDI'na birleştirildi** (18 Aralık 2026); tam metinleri `docs/decisions/roadmap-acik-ayrintilar.md` → "Açık iş kaydı — önceki tablolar"da. Kapanmış #9 (Admin Üyeler "onaylanmamış" filtresi, kod 16 Eylül 2026'dan beri `AdminDashboard.tsx`'te) artık listede YOK; gövdesi `roadmap-arsiv-cilt-1.md` → "9."da.


**Madde numarası kuralı (26 Eylül 2026):** yeni madde **bir sonraki boş
numarayı** alır — şu an **#58**. Numara hiçbir zaman yeniden kullanılmaz,
kapanmış (arşivdeki) maddelerinki de. 26 Eylül'de iki AKTİF çakışma
bulundu ve sonradan gelen maddeye yeni numara verildi: tahta yükseklik
bütçesi **#26 → #38** (mağaza yönlendirmesi #26 olarak kaldı; kodda ve
dokümanlarda onun atıfı çok daha fazla) ve takma isim geçmişi
**#36 → #39** (#36 Huni v2'nin gizlilik metni, kapalı, arşivde).
⚠ Arşivde eski, KAPALI çakışmalar da var (madde 24 = FAZ C ↔ onboarding;
25 = iPad manzarası ↔ bugünkü #25; hata avı geçişinin #23-#25'i) —
atıflar kırılmasın diye bilerek dokunulmadı; arşivde bir numara ararken
başlığa da bak.

### Sonra / bloke

**#32 — e-posta onayı bir kullanıcı kaybı kapısı** → ⏳ **AÇIK, ERTELENDİ**
(20 Eylül 2026, kullanıcı: *"İnsanlar burada bounce ediyor, bu işi bir daha
düşünmek lazım"* → aynı gün: *"Şu anda mobilde 7 update var. Bu zaten
oldukça fazla. Roadmap'e yaz, daha sonra bakalım."*). İki saha vakası, yedi
alternatif, önerilen sıra ve dondurma uyumluluğu aşağıda, #32'de.

**#39 — Takma isim değişince geçmiş oyunlar ESKİ ismi göstermeye devam
ediyor** (26 Eylül 2026'ya kadar **#36** numarasını taşıyordu — Huni v2'nin
gizlilik metniyle çakışıyordu) → ⏳ **AÇIK, sonra bakılacak** (23 Eylül 2026, kullanıcı: *"Geçmiş
oyunları da yeni isme döndürmek mantıklı gözüküyor ama bu anlık olabilecek
bir değişiklik değil… roadmap'e koyalım"*).

Bugünkü durum (kaynaktan okundu): benzersizlik yalnızca şu anki değerlere
bakan unique index (`profiles_display_name_tr_lower_key`, migration
`20260729141514`). İsim değişince eskisi **anında serbest kalır**; bekleme
süresi ya da isim geçmişi yok. `games.players` jsonb'si ise oyunun bittiği
andaki ismi DONMUŞ saklıyor. Kişi kendi geçmişinde kendi satırını güncel
isimle görüyor (`GameHistoryModal.tsx` → `myCurrentName`; port ikizi
`game_history_modal.dart`), rakipleri ise eski ismi görüyor. ⚠ **Asıl risk:**
biri "A"yı bırakıp başkası "A"yı alırsa, eski geçmişlerdeki "A" artık yeni
sahibine aitmiş gibi okunur.

Neden anlık değil: `GamePlayerSnapshot`ta (`database.types.ts`) **kullanıcı
kimliği YOK**; yalnızca `name` / `score` / `is_ai` / `colorIndex` var. Yani
rakibin satırını bugünkü profiline bağlayacak bir anahtar kayıtta durmuyor.
Olası yollar (karar verilmedi, ölçülmedi):
(a) snapshot'a `user_id` ekle, isimleri okurken `profiles`tan çöz. Eski
kayıtlar için Canlı oyunlarda `online_game_id` + koltuk eşlemesiyle
backfill mümkün olabilir; yerel/YZ oyunlarında zaten tek insan var.
(b) İsim değişikliğinde `games.players`ı yeniden yaz (toplu UPDATE, bir
tetikleyici ya da RPC). Basit ama kimliği isimden tahmin etmek zorunda.
(c) Ucuz ara çözüm: bırakılan ismi bir süre kilitle (karışıklığı önler,
geçmişi düzeltmez).
⚠ **Dokunacağı yerler:** `players`ı okuyan her yüzey (oyun geçmişi,
favoriler/`list_liked_games`, herkese açık `/game/:id`, admin), port ikizi
ve `database.types.ts` ↔ portun `fromJson`'ı (sözleşme değişikliği).
Hesap silme de aynı jsonb'yi İSİMDEN eşleyerek yeniden yazıyor
(`delete_account_cascade` → `name`i "Silinmiş oyuncu" yapar); (a) seçilirse
o da kimliğe geçmeli, (b) onunla aynı kırılganlığı taşır.

## Dondurulmuş port PR'ları — merge turu ✅ TAMAMLANDI (25 Eylül 2026)

✅ **1.1.1 İKİ MAĞAZADA YAYINDA (26 Eylül 2026) → ARŞİVDE** (`docs/decisions/roadmap-arsiv-cilt-2.md`,
aynı başlık; tur kararları ve "Tur sonu TEST PLANI" dahil).

## Sürüm sıralaması, force update ve davetliler (27 Ağustos 2026)

Bu bölümde artık TEK konu var: açık test penceresinin İŞLETİM bilgisi.
Koda yazılamadığı için buraya yazıldı; oturum kapanınca kaybolmasın.

⚠ Başlıktaki öteki iki konu 2 Eylül 2026'da KAPANDI ve arşive taşındı:
"force update" (#2 — kullanıcı kararı, Play'in kendi güncelleme bildirimi
yeterli) ve "davetliler" (#3 — zaten yürüyen bir alışkanlık). Başlık,
atıflar kırılmasın diye değiştirilmedi.

⚠ **Sürüm kapısı silinmedi ve artık KULLANILABİLİR durumda** (#2 kapansa
bile): `config/version_gate.dart` her açılışta `app_config`teki
`mobile_min_supported_version`ı okuyor, düşükse `UpdateRequiredScreen`e
düşürüyor, ulaşılamazsa FAIL-OPEN. #2'nin engel saydığı iki eksik de
bugün YOK (kod okundu): `appVersion` artık sürümü takip ediyor (`1.0.5`,
parite testiyle zorlanıyor) ve ekranda `market://` + web yedeği var. Yani
acil bir fren gerekirse eşiği yükseltmek YETER.

### Sayaç — nerede okunur, 14. gün ne zaman

✅ **KAPANDI 10 Eylül 2026 → ARŞİVDE** (`docs/decisions/roadmap-arsiv-cilt-2.md`,
aynı başlık; 24 Eylül 2026'da taşındı). Sayacın yeri, tester sayısının
nereden okunacağı ve kartın "12" tavanı orada.

## 1.1.3 ve 1.1.4 trenleri — ✅ İKİ MAĞAZADA YAYINDA → ARŞİVDE

1.1.3 (875) 11 Ekim 2026'da, 1.1.4 (933) Play 23 / App Store 24 Ekim 2026'da yayına girdi (`mobile/docs/surumler.md`). Tren tabloları, kesim kayıtları ve "Rastgele Oyuncu (#804/#805) — üç açık karar KAPANDI" bölümü `docs/decisions/roadmap-arsiv-cilt-2.md`'de, başlıkları değişmeden ("Dokuzuncu taşıma", 16 Kasım 2026).

## Sıradaki sürüme binecekler — `main`'de var, MAĞAZADA yok


**Yarım oyun hatırlatması (#731) — kök neden DÜZELTİLDİ (1.1.4), ölçüm OKUNDU (8 Ara 2026), izin isteme yeri KARARI BEKLİYOR** (eski başlık: *"1.1.2'den açık kalan tek saha kontrolü"*; aşağıdaki metin tarihçedir): yarım oyun hatırlatması (#731) cihazda HENÜZ GÖRÜLMEDİ (6 Eki: kullanıcıda gelmedi — izin/sürüm/ayar tamam, uygulamayı 19:00'dan önce yeniden açmış olabilir → bu iptal eder, hata DEĞİL; test geçersiz sayıldı, TESTING.md §34 "Bildirim düşüyor" maddesi uygulamayı hiç açmadan yeniden koşulacak) — **8 Eki 2026: ikinci deneme de GELMEDİ** (iPhone, girişsiz YZ oyunu, 8-10 hamle, "← Geri", uygulama kaydırılıp kapatıldı, bir daha AÇILMADI; bu kez iptal açıklaması YOK). Kodda üç aday: (1) iOS'ta izin `denied` ise kart HATIRLAT dese de `requestPermission()` sessizce no-op → `izinVar` false → hiçbir şey kurulmaz (#757 "Bildirimler kapalı" kartı henüz `main`'de DEĞİL); (2) kurma, route pop'unun ARDINDAN async çalışıyor (`host.end()` → izin kartı → `oyundanAyrildi`) — "Geri"den hemen sonra kaydırıp kapatmak kurmadan önce süreci öldürebilir; (3) zaman: ayrılıştan ≥12 sa sonraki İLK 19:00. Cihaz bilgisi (izin durumu · kart çıktı mı · ayrılış saati) kullanıcıdan bekleniyor. **8 Eki: bildirim ayarı AÇIKTI (kullanıcı) → aday 1 büyük ölçüde elendi.** Üçüncü deneme: oyun ekranındayken uygulamadan çıkış (gerçek kullanıcı yolu, `onHide`), ardından kapatma; beklenen **9 Eki 19:00** — **⚠ 9 Eki: üçüncü deneme GEÇERSİZ** (kullanıcı ayrıldıktan sonra oyuna tekrar girip oynadı → sayaç sıfırlandı, hata DEĞİL; bildirim gelmedi çünkü gelmemesi gerekiyordu). **Dördüncü deneme:** 9 Eki ~10:40'ta oyundan çıkıldı, uygulama bir daha AÇILMAYACAK (Odaklanma kapalı); bugünün 19:00'ı ≥12 sa kuralını sağlamıyor (~8 sa) → beklenen **10 Eki 19:00**, 19:30'a kadar gelmezse sorun var sayılır — **⚠ 12 Eki: dördüncü deneme de GELMEDİ (kullanıcı: *"Görmedim"*) → geçerli koşullarda iki başarısızlık (8 Eki + 10 Eki), artık HATA sayılır; kök neden araştırılacak (aday 2: kurma route pop'unun ardından async, ve iOS'ta zamanlanmış yerel bildirimin gerçekten kurulduğu hiç doğrulanmadı)** — **✅ 12 Eki: KÖK NEDEN BULUNDU** (kullanıcı: dört denemenin hepsi *"aynı oyun"*): "aynı oyun bir kez hatırlatılır" kuralı "saat geçtiyse gösterildi" sayıyordu → ilk denemenin saatinden sonra uygulamayı açmak o oyunu kalıcı kilitledi, sonraki denemelerde hiçbir şey KURULMADI. Düzeltme taslak PR (1.1.4 treni, Parça 241) — ilk bildirim 3 Ekim 19:00 bekleniyor (`mobile/TESTING.md` §34). **Etki ölçümü (3 Eki, kullanıcı kararı): telemetri EKLENMEYECEK** — `reminder_set`/`reminder_open` funnel olayları önerildi, *"gerek yok"*. Etki yalnızca vekille izlenir: `game_finishes` mobil `multi_session` + TSİ 19-22 bitişleri (taban ~0-1/gün, atfa yetmez).

**11 Eki 2026 — KARAR DEĞİŞTİ: ölçüm EKLENDİ (kullanıcı: *"Kart gösterildi / kabul edildi / reddedildi olaylarını koymak lazım"*).** Gerekçe: dört denemenin hiçbiri teslim görmedi ve elde tek bir sayı yoktu. Yeni teşhis (kullanıcı, aynı gün): *"ilk giren bildirim ayarlarını açmamış olacak"* — izin kartı yalnızca LOGOYLA çıkışta çıkıyor, yeni gelenin çoğu telefonu bırakarak ayrılıyor (`onHide`), bu yolda kart YOK ve `izinVar` false → hiçbir şey kurulmuyor. Yani hedef kitle (ilk gelen, oyunu yarım bırakan) için hatırlatma tasarım gereği kurulmuyor. Kullanıcı beklentisi de: *"Daha yeni gelen birine bildirim izni işe yaramaz, kimse kabul etmez"*. **Ne yapıldı:** kimliksiz `reminder_events` tablosu (migration `20261011155133` + `…155203`, canlıda) + istemci olayları `card_shown/accept/decline`, `os_granted/os_denied`, `set`, `skip_no_permission` (taslak PR, 19 Ekim treni). **Okuma:** `skip_no_permission` ÷ (`set` + `skip_no_permission`) = izinsiz düşen uygun ayrılışların oranı; `card_accept` ÷ `card_shown` = kabul. `set` > 0 ama bildirim hâlâ gelmiyorsa sorun artık KURMADA değil TESLİMDE (iOS ucu). ⚠ SAYIM, KİŞİ değil (her arka plana gidiş bir ayrılış). **Karar bekliyor:** veri toplanınca izin isteme yerini (oyun içinde, tur 2-3) ya da izinsiz yolu (iOS geçici izin, e-posta) seç — bkz. #46. Admin kartı YAPILMADI (SQL ile okunur). Tabloda kimlik kolonu yok (`anon_id` ilk sürümde açılıp `20261011170500` ile kaldırıldı).

**8 Ara 2026 — `reminder_events` OKUNDU (ajan, canlı Supabase; 24 Eki–8 Ara):** izin kartı Android 24 gösterildi / 4 kabul (%17) / 20 ret; iOS 18 / 1 (%6) / 16. `set` Android 817 · iOS 70; `skip_no_permission` Android 389 · iOS 529 → **izinsiz düşen uygun ayrılış payı Android %32, iOS %88.** ⚠ SAYIM, KİŞİ değil. **Sonuç:** iOS'ta hatırlatma çoğunlukla KURULAMIYOR (izin yok) ve kart kabulü düşük — yeni gelene izin kartı işe yaramıyor (kullanıcının 11 Eki öngörüsü). **Hâlâ ölçülmeyen:** TESLİM — `set` bildirimin cihaza GELDİĞİNİ kanıtlamaz; düzeltmeden sonra ilk bildirimin cihazda görüldüğü kaydı yok. **Karar bekliyor (kullanıcı):** izin isteme yeri (oyun içinde, tur 2-3) mi, izinsiz yol (iOS geçici izin, e-posta) mu — bkz. #46. Karar verilince bu madde kapanır.

⚠ **`mobile-latest` her mobil derlemede ÜZERİNE yazılır** — sıradaki sürüm
adı Play'e yüklenene kadar `main`'e giren her mobil iş bu paketi de
değiştirir (1.0.4/467 dersi, arşivde). Yüklemeden önce indirdiğin `.aab`nin
derleme sha'sını `main`'in başıyla karşılaştır.

**Yayındaki paket:** **1.2.0 (1081)** = `8db2ca9` iki mağazada yayında (Play ~16 Ara 15:45 TSİ sahada doğrulandı; App Store 16 Ara 21:13). Doğrulama:
`git log --oneline 8db2ca9..origin/main -- mobile/app mobile/kelimeki_core` (önceki: 1.1.9 = #1047 · 1.1.8 (1029) = `43d5817`; eski satır `roadmap-arsiv.md` → "bayat durum blokları")
(önceki: 1.1.7 (1020) = `8a76826`; 1.1.6 (1002) = `24e0101`; 1.1.5 (982) = `46b7570`; 1.1.4 (933) = `bf550a3`)

- ✅ **1.1.9 ve 1.2.0 KESİLDİ → ARŞİVDE** (`docs/decisions/roadmap-arsiv.md` → "1.1.9 / 1.2.0 satırları", 17 Aralık 2026'da taşındı). 1.1.9 = #1047 (14 Ara), 1.2.0 = #1052 … #1077 (16 Ara). **KARAR (16 Ara 2026, kullanıcı): sıradaki sürüm 1.2.1 (1.3.0 DEĞİL); mobil işler taslak PR olarak birikir, kesim tarihi AÇIK (18 Ara 2026, kullanıcı: yeni işler gelebilir, tarih netleşmedi).** Kayıt: `mobile/docs/surumler.md` → "1.2.0 — KESİM".

- **Harf Ağı karşılama penceresinde 4×4 / 5×5 kutuları küçüktü (16 Ara 2026, kullanıcı iPhone TestFlight 1.2.0 ekran görüntüsü; taslak PR #1081, 1.2.1 — tarih ucu açık).** Web `grid-cols-2` (her kutu satırın yarısı), uygulamada kutu yazı genişliğine büzülüyordu: `TapTarget` çocuğu `Align(widthFactor: 1)` ile sardığından `Expanded`in sıkı sınırı yalnız DOKUNMA kutusuna uygulanıyor, çizilen `Container` küçük kalıyor ("Rekor 22" kenara yapışıyordu). Düzeltme `harf_agi_screen.dart` `_sizeOption` `width: double.infinity`; kapı `harf_agi_screen_test` (çizilen kutuyu ölçer). **Tarama (16 Ara 2026): aynı kusur başka yerde YOK** — `lib/src`te 45 `TapTarget` kullanımının her birinin çocuk türü + ebeveyni okundu. Çizilen kutu (Container/NeoButton) taşıyanlar ya bilerek doğal boyutlu (Giriş düğmesi, `KPill`, `_miniButton`, ilan hapı) ya da içi `Row`(max)/`width: double.infinity` ile zaten dolduruyor (mod kartları, Hamle Avı girişi, Rastgele ilan boş durumu, Kelime Avı klavye tuşları). Geri kalan 30'u çıplak metin/ikon/logo bağlantısı. Kural: **`TapTarget` çocuğu tam genişlik OLMALIYSA `width: double.infinity` ver; dokunma kutusunu değil ÇİZİLEN kutuyu ölç.**
- ✅ **Hedefli code review KAPANDI (17 Ara 2026) → ARŞİVDE** (`docs/decisions/roadmap-arsiv.md` → "Hedefli code review — 5 Eyl → 17 Ara 2026", 18 Ara 2026'da taşındı; aşama 1-5, CRON_SECRET, `notify-your-turn`, Auth OTP, `games` INSERT kararı). **Düzeltilen ve canlıda doğrulanan:** `_km_shadow_check` istemci erişimi · `profiles.is_admin` (KRİTİK) · kimlik-çekirdek alan koruması · CRON_SECRET (5 cron) · `notify-your-turn` kapısı · Auth OTP 86400→3600. **Bilerek AÇIK bırakılanlar (kabul edilmiş sınır, bekleyen iş DEĞİL):** `games` INSERT skor şişirme (kabul, 17 Ara) · 5 cron fonksiyonunda fail-closed redeploy (sır silinirse kapı açılır) · telemetri tablolarında anon INSERT hız sınırı · `notify-welcome` / `notify-turn-timeout-surrender` kapısız (bilinçli). ⚠ Bu ikisini yeniden "açık iş" diye listeleme; gerekçe arşivde.
- **1.2.1'e binecek (17 Ara 2026, taslak PR #1092 `[Sonraki sürüm]`, tarih ucu açık): hata avı 2. tur 3. parça port yarıları — HA2-W1 · W2 · W6 · W7 (Parça 275).** `online_game_screen.dart` (`_refresh` başlama sırası kapısı; değiştirme sonrası koşullu mod çıkışı; `decideChatRead`e `gameCreatedAt`) · `util/chat_read.dart` (`kChatReadServerSince` 2 Eki 2026) · `storage/hamle_avi_store.dart` (`owner` + `claimFor`) + `hamle_avi_screen.dart`. Web yarıları ayrı PR'larda (#1090 W1·W2·W6, #1091 W7), hemen gider; aradaki günlerde mobil eski davranışta (testler web kaynağını okumuyor, CI düşmez). Cihazda: `mobile/TESTING.md` §44.
- **iPad'de Setup alt ekranında "← Geri" yazısı ALTTAN KESİK görünüyor (16 Ara 2026, kullanıcı TestFlight 1.2.0 (1081) iPad ekran görüntüsünden bildirdi; iPhone'da SORUNSUZ).** **KARAR (kullanıcı): ACİL DEĞİL, 1.2.0'a yetişmez, bir SONRAKİ sürümde düzeltilir** (= 1.2.1, tarih ucu açık; taslak PR #1081) — gerekçe: iPad kullanıcıları azınlık. **Kök neden (16 Ara 2026, ölçüldü):** `SetupLogo`un `Stack`i varsayılan `hardEdge` kırpıyor ve etiketin satır kutusu kutunun alt sınırında BİTİYOR (testte 69,2 = 69,2; 820×1180, 1194×834, 1376×1032 hepsinde) — gerçek cihazda glif çizimi sınırı alt-piksel aşınca alt kenar kesiliyor. Web ETKİLENMEZ (820×1180'de ölçüldü, etiket akış dışı, kırpan ata yok). **Düzeltme (taslak PR, sonraki sürüm treni):** `setup_mode_cards.dart` `Stack(clipBehavior: Clip.none)`; kapı: `ipad_layout_test` kurulum testi. Cihazda doğrulanacak: iPad TestFlight, YZ + Canlı alt ekranı.
- **1.2.1'e binecek (17 Ara 2026, taslak PR #1094 `[Sonraki sürüm]`, tarih ucu açık): hata avı 2. tur 4. parça düzeltmeleri — HA2-M1 · M2 · M3 (Parça 276).** `setup_screen.dart` (`_onAuthEvent`: ağa çıkan senkron yalnız hesap değişimi + `profileLoading` true→false'ta), `app.dart` (`_pushAuthDegisti`: auth yolu yalnız hesap değişince hizalar, öne dönüş koşulsuz), `push_repo.dart` (`onTokenRefresh` aboneliği hesaba bağlı), `chat_modal.dart` + `chat_settings_modal.dart` (`await` sonrası `mounted`). Yalnız port — web ikizi yok. #1092 ile aynı satırlara yazıyor; kesimde ikisi de korunur. Cihaz: `mobile/TESTING.md` §45.
- **1.2.1'e binecek (17 Ara 2026, taslak PR `[Sonraki sürüm]`, Parça 277): hata avı 2. tur 5. parça port yarısı — HA2-B3 + Hamle Avı zoom dispose.** `harf_agi_screen.dart` (kelimeyi yalnız ilk parmak çizer, `_pointer`) + `hamle_avi_screen.dart` (`_zoom.dispose()`) + `harf_agi_screen_test` (ikinci parmak testi). Web yarısı #1101. Cihaz kontrolü: `mobile/TESTING.md` §46.

- **Sonraki sürüme binecek (15 Ara 2026, taslak PR — 1.2.1, tarih ucu açık):** alt sekme "Son Oynananlar" → **"Bitenler"** (YZ + Arkadaşınla; `live_games_tab.dart`, `setup_screen.dart`). Web yarısı `claude/eager-sagan-1llg8s`te, hemen gider; port yarısı `claude/bitenler-sekme-port`, MERGE EDİLMEZ.
- **Hamle Avı düğmesinden "YENİ" balonu kalktı (16 Ara 2026, kullanıcı; taslak PR — sonraki sürüm treni).** Web yarısı #1072 (`main`'e girer girmez canlı); mobil: `setup_screen.dart` `_AviGirisi.badgeKey` nullable + `setup_screen_test`. Kelime Avı'nın balonu durur. Cihaz kontrolü gerekmez. `mobile/docs/parca-log.md` → Parça 272.
- **Ana sayfa ayırıcı başlıkları ("Kelimeki oyna", "Ya da bir mini oyun dene") 10 → 11 (16 Ara 2026, kullanıcı; taslak PR — sonraki sürüm treni).** Web yarısı #1074; mobil: `setup_mode_cards.dart` `SetupDivider`. Cihaz kontrolü gerekmez. `mobile/docs/parca-log.md` → Parça 273.

- **1.2.1'e binecek (17 Ara 2026, taslak PR #1085 `[Sonraki sürüm]`, tarih ucu açık): swap modunda raf değişmez (hata avı 2. tur HA2-1).** Reducer'da `PLACE_TILE`/`SHUFFLE_RACK` swap modunda no-op, `TOGGLE_SWAP_TILE` rafta olmayan indeksi reddeder — web `gameReducer.ts` + Dart `engine/reducer.dart` AYNI PR (golden `reducer_crafted_swap_guard` yeni, `reducer_crafted_swap_draft` taslağı artık `RESUME_SAVED` ile kuruyor; `verify-swap-invariants` §8). Bugün ekranların `if`i bunu zaten engelliyordu, yani kullanıcıya görünür DEĞİŞİKLİK YOK. + HA2-2'nin Dart yarısı (`types.dart`, `find_move.dart` yorumları).

`main` ile mağazadaki paket bilerek ayrışabilir; bu bölüm o farkı görünür
tutuyor, çünkü fark tam da unutulmaya müsait yerde duruyor — `main` yeşil,
web canlı, CI derlemesi hazır, ama Play'e giden hiçbir otomatik yol YOK
(gönderim elle).

⚠ **Listeye GÜVENME, komutu koş.** Bu tablo DÖRT kez eksik yakalandı: bir kez
bölümü yazan PR kendi diff'ini saymamıştı (4 Eylül), bir kez porta dokunan
iki commit hiç eklenmemişti (5 Eylül — `#452` ve `#457`), bir kez de Faz 2'nin
motor commit'i (6 Eylül). **Dördüncüsü #488** (8 Eylül): PR ROADMAP'e dokundu
(madde 24'ü arşive taşıdı) ama bu tabloyu boş bıraktı — üstelik 14 dosyayla
porta dokunuyordu. Yani "kendi PR'ını da say" uyarısı, o uyarıyı taşıyan
bölümün kendisinde bir kez daha atlandı; tablo aynı gün yayınlanan bir
sürümün ardından "YOK" derken doldu. İkincisinin bedeli
ölçüldü: eksik liste yüzünden sürüm bir gün gecikti, üstelik eksiklerden biri
gerçek bir hata düzeltmesiydi. Refleks:

```
git log --oneline <mağazadaki-paketin-commiti>..origin/main -- mobile/app mobile/kelimeki_core
```

⚠ **Kendi PR'ını da say** — kapanan işi arşive taşırken tabloyu da güncelle.

⚠ **Play Console hakkında bir şey yazmadan ÖNCE SOR.** Bu oturumların Play
Console erişimi YOK. 6 Eylül 2026'da iki yanlış hüküm kuruldu (uydurma bir
"14 gün sayacı sıfırlanır mı" gönderim kapısı ve "12 tavan mı" sorusu için
gerçekleşmesi imkânsız bir ayırt etme yöntemi). Kayıt:
`docs/decisions/roadmap-arsiv-cilt-1.md` → "1.0.7 sürüm turu".

**Test penceresi:** 7 Eylül itibarıyla **12. gün**, 14. gün ≈ 10 Eylül.
"Kalan günlere ne konsun" tartışması KAPANDI: seviyeli YZ (#23 Faz 0-4) aynı
gün bitti ve bu sürüme biniyor. Başvuru için hâlâ açık iki iş kod değil:
`Preview questions`'ı okuyup cevap hazırlamak + tester'lardan YAZILI geri
bildirim (bkz. "Sayaç" bölümü).

**Göndermeden önce, sırayla:**

1. **Sürüm adını artır — İKİ dosya birden:** `mobile/app/pubspec.yaml`
   (`version:`) **ve** `mobile/app/lib/src/config/env.dart` (`appVersion`);
   `app_version_parity_test` ikisini kilitliyor. Derleme numarası
   (`versionCode`) ELLE VERİLMEZ — CI `--build-number` ile
   `github.run_number`ı basıyor, yani her koşu Play için yeni ve artan.
2. **Cihaz turu — yukarıdaki içerik tablosunun kapsadığı maddeler:**
   `mobile/TESTING.md`'nin ilgili bölümleri + o sürüme özgü yeni davranış.
   Sürümler arası geçişte `mobile/docs/testing-bildirimler.md` §7'nin
   "güncelleme VARKEN" dalı da denenebilir (Play In-App Update penceresi) —
   ⚠ bu dal YALNIZCA Play'den kurulmuş pakette çalışır, yan yüklenen APK'da
   sessizce devre dışıdır; 1.0.6→1.0.7 ve 1.0.7→1.0.8 geçişlerinde
   koşulmadı, kayıt hâlâ yok.
3. **Test ettiğin paketin TAZE olduğunu doğrula:** Setup'taki
   `Derleme <sha>` satırı `main`'in başıyla (bu PR'ın merge commit'i) aynı
   olmalı. Appetize'da Android ve iOS AYRI zamanlarda tazeleniyor (bkz.
   `mobile/docs/test-ortamlari.md`), yani iOS'ta eski derlemeyi test etmek
   kolay bir hata. Kullanıcı kuralı: *"apk ile test edip sorunsuz olduğundan
   emin olmadan aab yapılmayacak"* — APK turu geçmeden `.aab` yüklenmez.

## Güvenlik geçişi — açık kalan maddeler (5 Eylül 2026)

Play Store öncesi kapsamlı incelemenin ilk geçişi. **Kapatılan madde
(oturumsuz kimlik sızıntısı) burada DEĞİL** — uygulandı ve
`docs/decisions/supabase-ops.md` → "Play Store öncesi güvenlik geçişi"ne
yazıldı. Aşağıdakiler hâlâ açık.

**İncelemenin dört geçişi de BİTTİ** (kullanıcı isteği,
5 Eylül 2026: *"Play Store öncesi kapsamlı bir code review... Buglar,
temizlik, güvenlik, performans"*). Sıra ve gerekçe:

| # | Geçiş | Durum |
|---|---|---|
| 1 | **Güvenlik** — RLS, grant'ler, RPC yetkileri, Edge Function kapıları | ✅ **BİTTİ** (5 Eylül 2026) |
| 2 | **Hata avı** — reducer/validator değişmezleri, web↔port paritesi, eşzamanlı yazım yarışları, hook sırası | ✅ **BİTTİ** (5 Eylül 2026) |
| 3 | **Performans** — bundle, sıcak sorguların index kapsamı (advisor'ın kendi listesi var), liste render'ı, N+1 RPC | ✅ **BİTTİ** (5 Eylül 2026) |
| 4 | **Temizlik** — ölü kod, erişilemez şubeler, kullanılmayan bağımlılıklar, bayat doküman atıfları | ✅ **BİTTİ** (5 Eylül 2026) |

⚠ **Her geçiş KENDİ oturumunda koşulmalı.** Ölçüldü: web `src/` 38.6K +
port 68.3K + Edge Function 4.1K satır, yani 111 bin satır uygulama kodu tek
bağlam penceresine sığmıyor. Tek turda "hepsini tara" denirse — hangi model
olursa olsun — yüzeysel bir liste ve yanlış pozitif çıkar.

⚠ **Model: Opus 5, efor `high`–`xhigh`.** Fable'a verme: `ROADMAP`in kendi
ölçütü Fable'ı "geri dönüşü OLMAYAN" iş için ayırıyor, inceleme ise rapor
üretir — yanlışsa bedeli bir turu yeniden koşmak. Fable'ın hak ettiği yer
bulguların DÜZELTMESİ: veri kaskadına ya da web+port+DB'yi birlikte
değiştirmeye çıkan bir düzeltme o sınıfa girer.

⚠ **Güvenlik geçişinin en büyük dersi:** dört bulgunun biri ölçünce BÜYÜDÜ
(anon sızıntısı), üçü ölçünce KÜÇÜLDÜ (#19/#20 kabul edildi, #21
sömürülebilir değildi). İlk rapordaki öncelik sırasını ölçümler tersine
çevirdi. Sonraki geçişlerde de bulguyu ciddiyetiyle birlikte YAZMADAN önce
ölç.

Zeminin sağlam olduğunu da kayda geçir, çünkü bir sonraki tur bunu yeniden
ölçmesin: 28 tablonun 28'inde RLS açık, 71 `SECURITY DEFINER` fonksiyonun
71'inde `search_path` sabitlenmiş, yazma politikalarında istisnasız
`auth.uid() = user_id` var, Edge Function `verify_jwt` envanteri kök
`CLAUDE.md`'deki 8'lik listeyle birebir tutuyor, repoda gömülü sır yok.
`notify-turn-timeout-surrender` / `notify-welcome` / `notify-your-turn`
herkese açık POST hedefi olmalarına rağmen doğru yazılmış (atomik iddia,
taze pencere, hedefi gövdeden değil canlı durumdan alma) — bulgu değiller.

### 18. `submit_move` puana değil yalnızca taşa hakem — **GÖLGE FAZINDA**

**Durum (5 Eylül 2026):** ayna yazıldı, canlıya uygulandı, gölge fazı AÇIK.
Karar hâlâ istemcinin değerleriyle veriliyor; sunucu paralelde kendi hesabını
yapıp sapmayı `move_shadow_diffs`e yazıyor. **Zorlama fazına ancak o tablo
gerçek oyunlarda boş kaldıktan sonra geçilecek.**

⚠ **"Tablo boş" TEK BAŞINA KANIT DEĞİL — kapı payda olmadan okunamıyor
(5 Eylül 2026 akşamı ölçüldü).** Boş bir tablonun iki zıt anlamı var: (a)
sunucu istemciyle birebir uyuştu, (b) o koddan hiç hamle geçmedi ya da sensör
öldü. Gölge fazı canlıya alındıktan ~1 saat sonra gerçek durum (b)'ye çok
yakındı: **0 sapma, ama payda yalnızca 10 hamle** (7 oyun, 6 oyuncu) — ve
ROADMAP'in "cihazda ayrıca sına" dediği riskli yolların TAMAMI sıfır
kapsamlıydı (0 vergili hamle, 0 joker bitişi, 0 bingo). Kapı nominal olarak
açıktı, kanıt olarak boştu.

İki şey eklendi:
1. **Sensörün canlı olduğu kanıtlandı** (negatif eş): `_km_shadow_check`e
   kasten yanlış bir istemci base'i verildi → `base_points` sapması YAZILDI;
   geçerli bir hamlede ise sıfır satır. Yani boşluk sensör ölümünden değil.
2. **`move_shadow_coverage` tablosu** (payda) — her gölge kontrolü bir gün
   satırını artırır ve riskli yolları AYRI sayar: `hamle`, `cok_oyunculu`,
   `vergi`, `joker`, `teslim_var`, `blokta_rakip` (sonuncusu 24 Ağustos
   "iletken hücre" kuralının ÖN KOŞULU — kuralın yükte olduğunu kanıtlamaz,
   ama sıfırsa hiç denenmediğini kesinleştirir). Sayaç yapısal erken-return'den
   ÖNCE ve KENDİ exception bloğunda artıyor; ikisi de
   `verify-sql-engine-parity`de kilitli ve negatif eşle sınandı.

**Ölçüm (6 Eylül 2026, 12:25 UTC) — sapma YOK, payda hâlâ kapının ALTINDA.**
`move_shadow_diffs`: **0 satır**. Payda (`move_shadow_coverage`):

| gün | hamle | cok_oyunculu | vergi | joker | teslim_var | blokta_rakip |
|---|---|---|---|---|---|---|
| 6 Eylül | 27 | 0 | 3 | 0 | 0 | 7 |
| 5 Eylül | 23 | 0 | 4 | 1 | 0 | 2 |
| **toplam** | **50** | **0** | **7** | **1** | **0** | **9** |

**Kapsamanın 1:1 olduğu ÖLÇÜLDÜ** — bu, yukarıdaki negatif eşin yanında
sensörün canlı olduğuna dair İKİNCİ ve sürekli kanıt, çünkü tek seferlik
değil her gün yeniden okunabiliyor: bugünkü `online_game_moves` `play`
sayısı **27**, sayaç da **27**; 5 Eylül'de sayaç migration'ından
(18:58 UTC) sonraki play **23**, sayaç da **23**. Yani gerçek hamlelerin
tamamı gölge kontrolünden geçiyor, "0 sapma" gerçekten uyuşma demek.
(5 Eylül 17:51–18:58 arasındaki 10 hamle gölgeden geçti ama sayaç henüz
yoktu — gerçek gölge paydası 60, sayılan 50.)

**Kapının neresindeyiz** (1. maddedeki sayısal ölçüte göre):
- ✅ `vergi` (7) · `joker` (1) · `blokta_rakip` (9) — üçü de sıfırdan çıktı,
  yani 24 Ağustos "iletken hücre" kuralının ön koşulu artık yükte.
- ❌ `hamle` **50**, ölçüt "birkaç yüz". Gerçek trafik ~100 play/gün
  (4 Eylül 91, 5 Eylül 105) → 300'e **~3 gün**.
- ⚠ `cok_oyunculu` ve `teslim_var` hâlâ **0**; gerçek trafikte
  birikmeyebilirler, tek kanıtları 2. maddedeki cihaz turu. Payda beklerken
  o tur PARALEL yürüyebilir — sıralı değiller.

Ayna tarafında drift yok: `npm run verify-sql-engine-parity` yeşil, canlıdaki
`_km_shadow_check` ve `submit_move` repodaki migration'larla tutuyor.

**Sıradaki değerlendirme: 9 Eylül 2026** (kullanıcı isteğiyle hatırlatma
kuruldu). O gün yalnızca iki sorunun cevabı gerekiyor: `move_shadow_diffs`
hâlâ boş mu, ve `hamle` birkaç yüze ulaştı mı. İkisi de evetse zorlama
fazının önündeki tek engel cihaz turu kalır.

**Madde ölçünce BÜYÜDÜ.** İlk yazımda üç eksik sayılıyordu (sözlük yok, harf
puanı yeniden hesaplanmıyor, tavan yok). Fonksiyonun tamamı okununca iki şey
daha çıktı:

- **Yerleştirme MEŞRUİYETİ de denetlenmiyordu.** Bitişiklik, süreklilik,
  "aynı satır/sütun", ilk hamlede ev karesi, kelime oluşması — hiçbiri yoktu.
  Katılımcı 7 taşı tahtaya dağınık serpebiliyordu.
- **`p_lost_shares` bir TRANSFER kanalıydı:** tutar yalnızca `p_base_points`i
  aşmamakla sınırlı, o da sınırsız — yani suç ortağının puanı da istendiği
  kadar yükseltilebiliyordu (iki hesaplı danışıklı senaryo).

**Sömürülmüş mü? Hayır** — 2.641 `play` hamlesi tarandı: max 56 puan, p99 38.

**Çözüm SQL'de, Edge Function'da DEĞİL.** Motorun Deno kopyası zaten vardı
(`_game/`, `play-ai-turn` kullanıyor) ama ölçüm tersini söyledi: Edge yolu her
hamleye bir ağ adımı ekler ve her soğuk isolate'te 63.905 kelimeyi yükler
(~1 MB) — bu maliyet YZ turunda kabul edilmişti, insan hamlesinin kritik
yoluna girmemeli. SQL'de sözlük zaten `public.words` (`word` PRIMARY KEY): bir
hamlenin oluşturabileceği EN FAZLA 8 kelimenin tamamı **1,1 ms**. Üstelik RPC
imzası değişmediğinden **kurulu mobil sürümler kırılmıyor**, EXECUTE revoke
penceresi beklemek gerekmiyor.

**Maliyet ölçüldü:** +7,5-8,6 ms/hamle (bölge hesabı %56'sı). `submit_move`
bugün zaten ortalama 23-42 ms; kullanıcının hissettiği süre ağ gidiş-dönüşü
olduğundan fark %5'in altında.

**Parite kanıtı** (kör test değil, negatif eşleriyle): 2.641 gerçek üretim
hamlesi boş tahtadan yeniden oynatıldı — skorda 0 sapma, yapısal+sözlükte 0
yanlış red. Vergide ham 10 sapmanın 7'si harness'ın kendi varsayımı (teslim
bayrağını oyun sonu snapshot'ından okuyordum), 3'ü 24 Ağustos "iletken hücre"
kural değişikliğinden önceki hamleler — üçünde de ESKİ kural kayıtlı değeri
birebir üretiyor. Açıklanamayan sapma: **0**. Ayrıntı:
`docs/decisions/roadmap-arsiv-cilt-1.md` → "Temizlik geçişi"nin ardındaki bölüm.

**AÇIK KALAN İŞ — zorlama fazı:**
1. `move_shadow_diffs`i **`move_shadow_coverage` ile BİRLİKTE** oku. Boş
   değilse zorlamaya GEÇME, önce sapmayı çöz (tablo `girdi` sütununda
   board+placed+players var, vaka tekrar üretilir). Boşsa da paydaya bak:
   ```sql
   select * from public.move_shadow_coverage order by gun desc;
   ```
   **Sayısal kapı (öneri, kullanıcı onayına tabi):** `hamle` birkaç yüze
   ulaşmadan ve `vergi` · `joker` · `blokta_rakip` sütunlarının her biri
   sıfırdan çıkmadan zorlamaya geçme — bunlar tam da 2. maddedeki riskli
   yollar, ve az geçtikleri için gerçek trafikte kendiliğinden birikmeleri
   zaman alır. `cok_oyunculu` ile `teslim_var` gerçek trafikte hiç
   birikmeyebilir; onlar için 2. maddedeki cihaz turu tek kanıt.
2. Cihazda dört yolu ayrıca sına (mevcut veride az geçiyor): 4 kişilik oyunda
   bölge etkileşimi, joker bitiş bonusu, oyun ortasında teslim, ve iletken
   hücre kuralının kendisi (bu dal golden vector'lara ilk girdiğinde sıfır
   kapsama vermişti — en riskli yer orası).
3. Zorlama migration'ı: `submit_move` `p_base_points`/`p_words`/
   `p_word_scores`/`p_lost_shares`i YOK SAYIP `_km_*` çıktısını kullansın,
   yapısal/sözlük hatasında `raise exception` etsin.
4. ⚠ Zorlamaya geçince istemci ile sunucu arasındaki HER kural farkı
   kullanıcıya hata olarak görünür. `verify-sql-engine-parity` sabitleri ve
   hata metinlerini kilitliyor ama davranışı kilitleyemiyor — o yüzden 1. adım
   atlanamaz.

### 19-20. `anon` telemetri yazımı · `CRON_SECRET` fail-open — ✅ **ÖLÇÜLDÜ, KABUL EDİLDİ → ARŞİVDE**

İkisi de "ölçüldü, risk düşük, bilinçli olarak kabul edildi" diye kapandı;
tam ölçümler (tablo hacimleri, hangi RPC'nin `count(distinct)` kullandığı,
üç cron fonksiyonunun atomik iddia koruması) **arşivde**, başlıkları AYNEN:
`docs/decisions/roadmap-arsiv-cilt-2.md` → *"19. `anon` için sınırsız telemetri
yazımı"* · *"20. `CRON_SECRET` fail-open"*.

⚠ Kabul kararının iki koşulu orada yazılı ve bu geçiş bir daha açılırsa
önce onlar okunmalı: limit gerekirse IP'ye DEĞİL `anon_id`'ye anahtarlanır;
`CRON_SECRET` bir gün tanımlanırsa koddaki `if (CRON_SECRET && ...)`
satırlarına "koruma iddia sütunlarından geliyor" notu düşülmeli.

### 21. Advisor gürültüsü + Auth ayarları — **KISMEN YAPILDI**

**✅ Trigger fonksiyonlarının REST erişimi KAPATILDI** (5 Eylül 2026,
migration `20260905055111_revoke_trigger_function_execute`, canlıya
uygulandı). Dört fonksiyon (`trg_award_league_rewards`,
`handle_friend_request_insert`, `keep_signup_utm_source`,
`_game_finishes_strip_anon_id`) `anon`+`authenticated`e açıktı; ötekiler
zaten yalnızca `service_role`'du, yani sekizin dördü kuruluştaki örtük
grant'i temizlemeyi atlamıştı. Sonra sondalandı: sekiz trigger
fonksiyonunun sekizinde de `anon`/`authenticated` kapalı, `service_role`
açık, her biri bir trigger'a bağlı. Advisor'ın dört uyarısı kapandı.

⚠ Sömürülebilir oldukları GÖSTERİLMEDİ (Postgres trigger fonksiyonunun
doğrudan çağrılmasını reddeder); bu derinlemesine savunmaydı. Trigger'ların
bozulmayacağı ise ölçüldü: aynı işlem `feedback_rate_limit_check` için
22 Temmuz 2026'da yapılmış ve o tarihten sonra `feedback`e 18 satır girmiş
— her biri o BEFORE INSERT trigger'ından geçerek. **EXECUTE izni
`create trigger` anında kontrol edilir, trigger ateşlenirken değil.**

**⬜ Kalan iki kalem — ikisi de Dashboard, kod işi değil:**

- **Authentication → OTP süresi uzun** ve **sızmış-parola koruması kapalı**
  (advisor WARN). İkisi de tek tık.
- **`pg_net` public şemada** (advisor WARN). ⚠ **YAPILMASI ÖNERİLMİYOR:**
  şema taşımak çalışan cron zincirine (`net.http_post` çağıran üç iş)
  dokunur ve kazancı bir uyarı satırını silmekten ibaret. Advisor'ın
  kırmızısını temizlemek için çalışan bir zinciri riske atma.

### 22. `feedback` hız sınırı XFF ile atlanabilir — **AÇIK, ölçülmedi**

#19'u incelerken çıktı ve ondan bağımsız: bu, CANLIDA çalışan bir kontrol.
`feedback_rate_limit_check` kimliği şöyle alıyor:

```sql
split_part(current_setting('request.headers')::json ->> 'x-forwarded-for', ',', 1)
```

Yani `X-Forwarded-For`un **en soldaki** değeri. Vekiller gerçek IP'yi zincirin
**sağına ekler**; en soldaki değer istemcinin kendi gönderdiğidir. Doğruysa
sonuç ters: saldırgan her istekte sahte bir ilk XFF yazıp limiti tamamen
atlar, kendi XFF'i olmayan gerçek kullanıcı ise gerçek IP'siyle sayılıp
limite takılır — yani kontrol yalnızca DÜRÜST trafiği kısıtlıyor olur.

⚠ **ÖLÇÜLMEDİ.** Bu ortam `supabase.co`ya POST atamıyor (ajan vekili
engelliyor), yani Supabase ağ geçidinin XFF'i nasıl birleştirdiği
doğrulanamadı. **İlk iş bunu ölçmek:** `inbound-email` ya da herhangi bir
uçtan `request.headers`ı bir yere yazdırıp, kendi XFF'ini gönderen bir
istekle göndermeyen bir isteğin ne ürettiğini karşılaştır. Ağ geçidi
istemcinin XFF'ini TAMAMEN yok sayıyorsa bulgu düşer.

Doğrulanırsa düzeltme: en soldaki değil **sağdan** sayılan (vekil sayısı
kadar içeriden) değeri al, ya da Supabase'in kendi güvenilir istemci-IP
başlığını kullan. `feedback` limiti dışında bu deseni kopyalayan başka yer
YOK (arandı) — yani düzeltme tek noktada.

**GitHub güvenlik ayarları (16 Ara 2026, kullanıcı yaptı, ekran görüntülerinden OKUNDU):** Secret Protection + Push protection zaten AÇIKTI. Bu tarihte AÇILDI: Private vulnerability reporting (varsayılanlar: CWE zorunlu değil, günlük limit 10), Dependency graph, Dependabot alerts. **Bilerek KAPALI:** Dependabot security/version updates (otomatik PR = Vercel günlük 100 dağıtım kotası + gürültü; önce alert'lere bak), AI Scan (AI kredisi), CodeQL (Actions süresi). Push protection yeni sızıntıyı engeller, yukarıdaki iki ESKİ Firebase uyarısını yakalamaz. **Dependabot ilk tarama (16 Ara 17:48): 38 açık / 15 kapalı uyarı, görülenlerin HEPSİ `Development` kapsamı (vite, sharp, postcss, cross-spawn, fast-uri, launch-editor…; 1 Critical = cross-spawn, Windows'a özgü). `npm audit --omit=dev` = 0 açık → yayına giren pakette açık YOK; derleme Linux'ta koşuyor, vite açıkları yalnız `npm run dev` sunucusunu etkiler. Karar (kullanıcı onayladı): ACİL DEĞİL, uyarıları tek tek kapatma, security updates AÇMA. İsteğe bağlı sakin gün işi: taslak PR'da `npm audit fix` (kırıcı olmayan) + build/lint/test; vite büyük sürüm atlamasını atla.**

**Bağımlılık açıkları — ikinci tur (24 Ara 2026, kullanıcı istedi):** Dependabot'ta 39 açık listelendi, hepsi `Development`; `npm audit --omit=dev` = 0. Kırıcı olmayan `npm audit fix` uygulandı (yalnız `package-lock.json`): 19 → 7 paket (yüksek 7 → 0, kritik 2 → 1); build, lint, 97 Playwright testi geçti. **AÇIK:** kalan 7 (`vite`, `esbuild`, `vite-plugin-pwa`, `workbox-build`, `glob`, `minimatch`, `semver`) `--force`/büyük sürüm istiyor; kritik olan `vite` geliştirme sunucusu (ağa açılırsa RCE — `dev` betiğinde `--host` yok). `vite` büyük sürüm atlaması 1.2.1 kesiminden SONRA, ayrı PR + PWA servis çalışanı testi.

## Hata avı 2. tur — 1-3. parça (17 Ara 2026) → ARŞİVDE · açık kalanlar burada

Üç bölümün tam metni (kapsam, ölçümler, bulgular, elenenler) satırları ve başlıkları DEĞİŞMEDEN `docs/decisions/roadmap-arsiv.md` → "Onuncu taşıma"da: *"Hata avı 2. tur — 1. parça: MOTOR ve PARİTELER"* · *"… 2. parça: SQL ve SUNUCU"* (KAPANDI, ikisi de canlıda) · *"… 3. parça: WEB ARAYÜZÜ"*. Web yarılarının hepsi `main`'de (#1084, #1088, #1089, #1090, #1091). **Açık kalanlar:**

- **HA2-1** (swap modunda raf indeksi, reducer) + **HA2-2'nin Dart yarısı** (YZ seviyesi yorumları) → taslak **#1085** `[Sonraki sürüm]`, 1.2.1 treni (tarih ucu açık).
- **HA2-W1·W2·W6·W7 port yarıları** → taslak **#1092** `[Sonraki sürüm]`, 1.2.1 treni (Parça 275, `mobile/TESTING.md` §44).
- ⚠ **W6 eşiği `2026-10-02`:** `CHAT_READ_SERVER_SINCE` (web) ↔ `kChatReadServerSince` (port) birebir aynı kalmalı. Kabul edilen kalan riskler (W6: 1.1.1 ve öncesinde okunan yeni oyun web'de bir kez okunmamış görünebilir; W7: sahip alanından önce yazılmış depoyu ilk açan hesap sahiplenir) arşivdeki satırlarda.
- Ürün kararı bekleyen (bulgu değil): süresi 7+ gün geçmiş, kimsenin uğramadığı aktif Canlı oyunlar için bir süpürme cron'u (2. parça → "Kilitli kalan aktif oyunlar").

## Hata avı 2. tur — 4. parça: MOBİL PORT UI (17 Ara 2026) — **3 DÜŞÜK bulgu; üçü de DÜZELTİLDİ (kullanıcı kararı 17 Ara: "hepsini düzelt") — taslak PR #1094 `[Sonraki sürüm]`, 1.2.1 treni, Parça 276**

Kapsam: `06f7123..origin/main` (cb06110) — `mobile/app/lib/src/ui` + servis katmanı (`data/`, `game/`, `storage/`, `util/`; 133 dosya, +24.326/−5.750). Öncelik çoklu kullanıcı ve oturum yolları. Yalnızca inceleme; canlıya yalnız `SELECT` (`client_errors`). 3. parçadan devreden ikiz sorular (W4, W8) dahil. #1092'nin port yarıları (W1·W2·W6·W7) taslak dalda, yeniden okunmadı.

> **Ölçümler, küçük not, elenenler ve kapsam dışı kalanlar `docs/decisions/roadmap-acik-ayrintilar.md`'de (boyut bütçesi, 18 Ara 2026).** Aynı başlıkla orada ara. Bulgular ve kararlar burada.

**Bulgular:**

- 🟡 **DÜZELTİLDİ, taslak PR #1094 `[Sonraki sürüm]` (Parça 276, 1.2.1 treni).** **HA2-M1 · DÜŞÜK (port değişmezi `user.id` · gereksiz ağ trafiği) — Setup ve push hizalaması her `AuthService` bildiriminde ağa çıkıyor; saatlik token yenilemesi dahil.** `AuthService._applyUser` aynı kimlikte de `notifyListeners` çağırıyor (`data/auth_service.dart:610-614`; `tokenRefreshed` saatte bir, girişte profil yüklenince ikinci kez, Hesap Ayarları kaydında `refreshProfile` ile bir kez daha). İki dinleyici kimliğe bakmıyor: (a) `ui/setup/setup_screen.dart:666-704` `_onAuthEvent` sıfırlamayı doğru biçimde `id != _lastUserId`e bağlamış, ama `_syncCloud()` (`local_game_saves` listesi + ayna/kuyruk itme + terk süpürmesi) ve `_refreshLiveBadge()` (`pendingCounts`: `listMine` + `turns` + `deadlines` + `unseenFinished`) KOŞULSUZ (`:699`, `:703`); (b) `ui/app.dart:295-315` `_pushHizala` (`:456`'da auth dinleyicisi) her bildirimde `register_push_token` upsert'i. **Web'de doğru:** misafir taşıma `[user?.id, profileLoading]` (`App.tsx:497`), liste ve rozet `user?.id` (`verify-auth-user-identity` CI'da). Zarar: girişli ve Setup açık her cihazda saatte en az ~6 gereksiz istek; veri bozmaz (sıfırlama doğru kapılı, yazımlar sonrası `user.id` kontrolü var), 19 Eylül web vakasının (saniyede ~19 istek) küçük ölçekli ikizi. **Tekrar üretme (ölçüldü):** `AuthService.fake` + Setup → açılışta bulut `list` 1 çağrı; aynı id'li taze `User` ile üç kez `debugSetUser` → **4 çağrı** (her bildirim +1). **Öneri:** Setup'ta üçünü yalnız kimlik değişince VE `profileLoading` true→false geçişinde çağır (web'in iki bağımlılığı — mevcut yorum "profil yüklenince migrasyonu tamamlar" bu geçişe ihtiyaç duyuyor); `_pushHizala`yı auth yolunda `userId == _sonPushUserId` ise erken döndür, öne dönüş çağrısı koşulsuz kalsın. Regresyon testi: aynı id'li taze `User` → 0 ek ağ çağrısı. Not: `auth/account_scope.dart`ın `AccountScope`'u üretimde HİÇ kullanılmıyor (yalnız `invariants_test`), her ekran `_lastUserId`yi elle kopyalıyor — tek kaynağa bağlamak ayrı bir karar. **Web ikizi: gerekmez.**
- 🟡 **DÜZELTİLDİ, taslak PR #1094 `[Sonraki sürüm]` (Parça 276, 1.2.1 treni).** **HA2-M2 · DÜŞÜK (Dart'a özgü — "JS'in bağışladığını Dart affetmez" sınıfı) — sohbet pencerelerinde `await` sonrası `mounted` kontrolsüz `setState`.** `ui/chat/chat_modal.dart:171-175` (`_send`: gönderim düşerse `catch` içinde `setState`); `ui/chat/chat_settings_modal.dart:189-195` (`_withdraw`) ve `:205-214` (`_submitReport`: başarı VE hata dallarında). İkisi de `showDialog` ile açılıyor (arka plana dokunma / Android geri ile kapanır) ve istek sürerken kapatılabiliyor. Release'te unmount sonrası `setState` → `_element!` null kontrolü fırlar → yakalanmamış async hata → `client_errors` gürültüsü (debug'da "setState() called after dispose()" iddiası). React'te aynı çağrı no-op olduğundan web'de karşılığı yok. **Saha:** son 90 günde 78 mobil `client_errors` satırında eşleşen iz 0 (`setState`/`Null check`/`disposed`/sohbet yığını) — bugün teorik. **Tekrar üretme:** zayıf ağda mesaj gönder → yanıt gelmeden pencereyi kapat → gönderim hata verirse fırlar; şikâyet/geri çekmede başarı dalı da fırlar. **Öneri:** üç yerde `await`ten hemen sonra `if (!mounted) return;` (başarı dalındaki `onWithdrawn`/`onReported` geri çağrıları ondan ÖNCE kalsın — ekran durumunu günceller). Widget testi: `onSend` gecikmeli hata + `Navigator.pop` → istisna yok. **Web ikizi: gerekmez.**
- 🟡 **DÜZELTİLDİ, taslak PR #1094 `[Sonraki sürüm]` (Parça 276, 1.2.1 treni).** **HA2-M3 · DÜŞÜK (teorik, gizlilik yönü) — FCM token yenileme aboneliği İLK hesabın kimliğini yakalıyor; araya çıkış girmeden hesap değişirse sonraki token yenilemesi eski hesaba yazılır.** `data/push_repo.dart:152` `_refreshSub ??= messaging.onTokenRefresh().listen(...)` kapanışı ilk `kaydet(userId)`nin `userId`sini tutuyor; abonelik yalnız `temizle()`de iptal (`:191-193`) ve `temizle()` yalnız kullanıcı `null`a düşünce çağrılıyor (`ui/app.dart:300-308`). Uygulama içi giriş penceresi yalnız misafirken açıldığından olağan yol A → null → B'dir (temiz). **Kalan yol:** A girişliyken B hesabının şifre sıfırlama (ya da onay) bağlantısına dokunmak — `supabase_flutter` oturumu doğrudan B'ye çevirir (`auth_service.dart:147-156`, `passwordRecovery`), arada `null` olayı yok. O zaman `kaydet(B)` token satırını B'ye geçirir ama abonelik A'da kalır; FCM token'ı bir gün dönerse yeni token A adına yazılır, B'nin satırı silinir → cihaz B girişliyken **A'nın bildirimlerini** alır, B hiç almaz. İki nadir olayın zinciri; ölçülebilir vaka yok. **Öneri:** `kaydet` aboneliği kurduğu `userId`yi saklasın, farklı bir `userId` gelirse iptal edip yeniden kursun (ya da `_pushHizala` A→B geçişinde önce `temizle()` çağırsın). Test: `push_repo_test` → A ile kaydet, B ile kaydet, token yenilemesi → satır B'nin. **Web ikizi: yok** (web push kullanmıyor).

**Karma (web + port) bulgu YOK** — üçü de yalnız port; migration/Edge gerektiren yok. **Karar (17 Ara, kullanıcı): hepsi düzeltildi**, taslak PR #1094 `[Sonraki sürüm]` (Parça 276); kesimde #1092 ile birlikte gider.

## Hata avı 2. tur — 5. parça: BULMACA · TANITIM · TAHTA (17 Ara 2026) — **3 DÜŞÜK bulgu, düzeltmeler PR'da**

**Durum (17 Ara 2026, kullanıcı onayladı: üçü de düzeltilir):** web yarısı (B1 + B2 + B3 web) **#1101** — `main`'de ve CANLIDA (17 Ara, `a559561`); port yarısı (B3 port + Hamle Avı `_zoom.dispose()`) taslak **#1102** `[Sonraki sürüm]`, 1.2.1 treni (tarih ucu açık; Parça 277). İkisi `main`'e girince bu bölüm `roadmap-arsiv.md`'ye taşınır.

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'de (boyut bütçesi).** Aynı başlıkla orada ara: kapsam, ölçümler, tekrar üretme adımları, küçük notlar, elenenler.

- **HA2-B1 · web:** Kelime Avı süre dolunca `guesses` bayat (hep 0) → #1101.
- **HA2-B2 · web:** profil okunamazsa tanıtım kapısı hesap yaşını kaybediyor (eski hesap tanıtım görür) → #1101.
- **HA2-B3 · web + port:** Harf Ağı'nda ikinci parmak yolu bozuyor / kelimeyi erken gönderiyor → #1101 + #1102.

Küçük notlar ve elenenler (Kelime Avı/Harf Ağı rekoru cihaz kapsamlı → #54'ün sunucu adımı açılırsa önce W7 deseniyle sahip alanı) ayrıntılar dosyasında.

## İncelemenin KAPANMIŞ geçişleri → arşivde

2. geçişin (**hata avı**), 3. geçişin (**performans**) ve 4. geçişin
(**temizlik**) tam anlatıları — bulgular, ölçümler, "zemin sağlam"
listeleri ve dersleri — `docs/decisions/roadmap-arsiv-cilt-1.md`'ye taşındı;
başlıklar ("Hata avı geçişi — KAPANDI", "Performans geçişi — KAPANDI",
"Temizlik geçişi — KAPANDI") değiştirilmedi. Yukarıdaki geçiş tablosu canlı
indeks olarak burada kaldı. **Dört geçiş de kapandı**; incelemeden açık
kalan tek şey güvenlik geçişinin yukarıda duran maddeleri — 15 Eylül
2026'dan beri **18, 21 ve 22** (19 ve 20 ölçülüp kabul edildi, arşive
taşındı).

## Modeller — hangi iş için hangisi

Ölçüt maliyet değil **hata bedeli** ve **ufuk uzunluğu**:

| Model | Ne zaman |
|---|---|
| **Fable 5** (`claude-fable-5`) | Geri dönüşü OLMAYAN ya da çok uzun ufuklu iş: veri silme kaskadı, çok platformlu yapılandırma zincirleri. En yetenekli model; pahalı, o yüzden yalnızca bu iki sınıf için. |
| **Opus 5** (`claude-opus-5`) | Varsayılan. Tasarım kararı gerektiren, çok dosyaya yayılan, ama geri alınabilir işler. |
| **Sonnet 5** (`claude-sonnet-5`) | Spesifikasyonu bu dosyada NET yazılmış, mekanik iş. Takılırsa Opus 5'e yükselt — inatla devam ettirme. |

**Efor:** uzun/agentic işlerde `high`–`xhigh`; mekanik işlerde `low`–`medium`.

---

## Bu projede bir oturumun gerçek maliyeti

19 Ağustos turunda ölçüldü — planlarken bunu hesaba kat:

- **`mobile/**` altına dokunan her PR** şu boru hattını tetikliyor: Analiz +
  testler (~3 dk) → Android APK (~5 dk) → iOS (~5 dk) → `main`'e merge
  sonrası Pages yayını. Tur başına **15-20 dk** ve birkaç mesaj.
- **Yalnızca web** (`src/**` vb.) → yalnız `web-ci.yml`, ~2 dk.
- **Yalnızca doküman** (`*.md`) → **hiç CI koşmaz.** Ücretsiz.
- **Taslak PR deseni işe yarıyor:** Flutter SDK bu ortamda YOK, yani Dart
  testleri yalnızca CI'da koşuyor. Emin olmadığın bir Dart değişikliğini
  önce `draft: true` PR ile CI'a sor, yeşilse merge et. 19 Ağustos'ta bu,
  iki bozuk testin `main`'e girmesini önledi.

---

## 0. FAZ B — Google Play yayını — ✅ **KAPANDI: PLAY PRODUCTION'DA YAYINDA** (24 Eylül 2026)

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 5. k-lig puan grafiği — **İSTEĞE BAĞLI**

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 14. Uzun modal listeleri tembel inşa edilsin — **İZLEME, eşiğe bağlı**

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 30. Port anonim cihaz damgası (`anon_id`) — **KISMEN: `game_starts`/`game_finishes`/`guest_visits` ✅ (#601) · `tutorial_events` AÇIK** (15 Eylül 2026)

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 32. E-posta onayı bir kullanıcı kaybı kapısı — **AÇIK, iki saha vakası** (20 Eylül 2026)

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## Her iş için değişmeyen kurallar

1. **Önce etki analizi** (kök `CLAUDE.md` → "Çalışma İlkesi"): bu kodun
   ikinci okuyucusu/yazarı var mı? bir zincirin halkası mı? derleyicinin
   göremeyeceği hangi değişmeze dokunuyorum?
2. **Bitince `git status` oku** ve dokunduğun her alanın eşini güncelle —
   `CLAUDE.md`/`README.md`/`TESTING.md`/`mobile/*`.
3. **Migration varsa** MCP ile canlıya uygula, `list_migrations` ile dosya
   adını gerçek versiyonla eşleştir, ve **fonksiyonu GERÇEKTEN çağır** —
   "uygulandı" yetmez (bu projede geçerli SQL iki kez ilk çağrıda patladı).
4. **Ölçmeden "ölçüldü" yazma.** Flutter SDK bu ortamda yok; Dart tarafında
   bir sayıyı ancak CI ya da cihaz kanıtlar.
5. **Geometri ölçen bir teste `setUpAll(loadAppFonts)` şart** — yoksa
   Ahem'in düzenini ölçersin, ürünün değil (19 Ağustos'ta iki testi birden
   düşürdü).
6. **Düzen testinin boyu** ürünün göründüğü EN DAR/EN KISA yüzeyi temsil
   etmeli — etmiyorsa yeşil olması hiçbir şey garanti etmez.

---

## 46. MAU hedefi — 11 Ekim 2027'ye kadar 1.200 — **AÇIK, ölçüm ve plan** (11 Ekim 2026, kullanıcı)

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 44. Takım Ligi — 2'şer kişilik takım oyunu — **TASARIM ONAYLANDI · PARKTA · İLERİKİ SÜRÜMLERE KAYDIRILDI (13 Ekim 2026; eski hedef: 19 Ekim treni)**

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 43. Passkey ile giriş (WebAuthn) — **WEB KODU PR'da · PORT sonraya** (2 Ekim 2026)

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 17. Google ile giriş/kayıt — **ERTELENDİ** (2 Eylül 2026) · Play Store'a girdikten SONRA

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 23. Seviyeli YZ (Kolay / Normal / Zor) + seviyeye göre k-lig puanı — **Faz 0-5 kod ✅ · Faz 5 SAHA ÖLÇÜMÜ sırada** (7 Eylül 2026)

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.

## 26. Web'den mağazalara yönlendirme — **APPLE YARISI ✅ (15 Eyl) · ANDROID YARISI ✅ · PWA kutusu KALDIRILDI (24 Eyl 2026) · manifest satırı AÇIK**

> **Gövde `docs/decisions/roadmap-acik-ayrintilar.md`'ye taşındı (12 Ara 2026, boyut bütçesi).** Başlık ve madde numarası burada kaldı; ayrıntı için başlığıyla orada ara.
