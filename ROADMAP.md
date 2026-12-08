# Kelimeki — Sıradaki İşler (22 Ağustos 2026)

## ⏰ BEKLEYEN, TARİHLİ İŞLER — oturuma başlarken İLK burayı oku (15 Ekim 2026'da eklendi)

Neden var: 15 Ekim'de bir oturum "Rastgele Oyun" hatırlatma e-postasının BUGÜN
gönderileceğini bilmiyordu. Karar `random-opponent.md` §21'de yazılıydı ama
yalnızca *niyet* olarak ("gidiyor"), **tarih ve sahibi yoktu**; fonksiyon PR'sız
bir dalda duruyordu; devir notunda geçmiyordu. Belgeler *ne olduğunu* tutuyordu,
*bugün ne bekliyor* sorusunun tek bir yeri yoktu. Bu kutu o yer: **en fazla ~10
satır, her satırda tarih + sahip + sıradaki adım. Biten satır silinir (arşive
gerek yok), yeni karar/iş doğunca buraya BİR SATIR eklenir.** Oturum başında bunu
ve `git branch -r` ile PR'sız dalları kontrol et.

| Ne zaman | İş | Sıradaki adım |
|---|---|---|
| **Tarihsiz — 2 Kas sonrası Kolay oyunu 40'a ulaşınca** (27 Kas'ta 12; kullanıcı kararı) | Kolay YZ saha okuması (1.1.5'in Kolay ayarı: en iyi 8 + en fazla 5 harf) | **27 Kas okuması:** 12 oyun / 5 kişi → insan %42 (GA ~%19-68), puan farkı medyan −12,5. Yetersiz, kadran DEĞİŞMEDİ (kullanıcı: *"şimdilik bu şekilde kalsın"*). Panelin %54'ü TÜM zamanlar (116 oyun, çoğu eski ayar). Sonraki okuma: `games` `ai_level='kolay'`, 2 kişilik yerel, teslim yok, `created_at >= '2026-11-02'` ≥40 oyun olunca; hedef insan **~%65**; kişi içi fark da bak. ⚠ `games`'te sürüm kolonu yok, 2 Kas = merge günü (mobil kullanıcı güncellemeyi geç aldıysa eski ayar karışabilir). Tutmuyorsa kadran `docs/decisions/ai-levels.md` §9 |
| birkaç gün sonra | Admin → Ziyaretçi Yolculuğu "Hemen çıkan" sütunu | eski 32 sn yığılmasıyla karışık; birkaç gün sonra bak |
| **3 Kas** | Meta Kare3 BİTİYOR — kapanış okuması yapıldı (kampanya kütüğü, 3 Kas satırı) | Kare3: ₺13,5/mağaza oturumu ama ≈₺44/Android kurulum (h3 ≈₺17, Kare2 ≈₺32), hemen çıkış %61. **KARAR (4 Kas): Kare3 uzatılmadı; Aşama 4 kuruldu (hesap limiti ₺6.500; **G dört kez kurulamadı → yalnız K koşuyor**: `meta-k4`, ₺100/gün, manuel hedef kitle 25-65+, 4-10 Kas; K Aşama 1 h3'ünün tekrarı olarak okunur; plan + kurulum tuzakları kütükte, 4 Kas satırları). İlk okuma 6 Kas ~16:00.** **10-11 Kas KAPANIŞ (KESİN, 11 Kas): K dört ölçütü de kaçırdı (harcama ₺644,14 · ≤3 sn çıkış %68 · ₺37,9/mağaza oturumu · ₺107/Android kurulum · mağaza 17 <40); h3 üstünlüğü TEKRARLANMADI — kütük, 10 Kas satırı; sıradaki Meta kararı kullanıcıda; yol haritası TASLAĞI (araştırma + 4 fazlı öneri, onay bekliyor): `marketing/buyume-yol-haritasi-kasim-2026.md`.** ⚠ Çalışan reklamı mobil Ads Manager'da DÜZENLEME (Messenger'a dönüyor); yeni tur kampanya KOPYASI yoluyla |
| Tarihsiz (kullanıcı: *"daha sonra bakarım"*, 30 Eki) | #46-1 açık iki doğrulama: **Parça 218** `land` kanalı etiketi (Play'den kurulumla `?ref=test-referrer`) · **Play Data safety** formu ↔ ürün karşılaştırması | Adımlar `mobile/docs/testing-olcum.md` §33 ve `console-formlari.md` §3.8. Sonucu kullanıcı bildirince kütüğe işle; bitince bu satırı sil |
| Tarihsiz (**İZLEME**, 5 Kas 2026) | **Admin paneli RPC'leri 8 sn `statement_timeout` sınırına yaklaşıyor.** 5 Kas 09:44 TSİ'de panel açılırken tek kırmızı `canceling statement due to statement timeout` çıktı, sonra çıkmadı; `admin_list_members` 14,8 ms (suçlu DEĞİL). Panel açılınca 7 RPC paralel koşuyor ve TEK `error` durumunu paylaşıyor (`AdminDashboard.tsx:2985-3015`), yani hata Üyeler tabında görünse de başka bölümden gelebilir; günlük sorgu metni vermiyor, hangisi olduğu BİLİNMİYOR. `pg_stat_statements` en uzun süreler: `admin_retention_cohorts_v2` **7,7 sn**, `admin_active_players_series` 7,0 sn (ort. 0,7), `admin_funnel` 4,8 sn, `admin_engagement_totals` 4,7 sn; `authenticated` sınırı 8 sn | Sık görülürse (saat + hangi tabdayken yazılır): (1) hata kutusuna kaynak bölüm adı, (2) `retention_cohorts_v2` ve `active_players_series` iyileştirmesi (migration + canlıya uygula). Rol zaman aşımını ARTIRMA (her sorguyu etkiler). Sahip: ajan, kullanıcı gözlemi bildirir |
| Tarihsiz (**KARAR BEKLİYOR**, 27 Kas 2026) | Hamle Avı 2./3. gün dönüş: reklam kancası mı, önce elde tutma mı | 17 Kas: 22 cihaz, başka güne dönen 9/22, D+1 2/21, D+2 6/20. **27 Kas (okuma YAPILDI): 28 cihaz, başka güne 11/28, D+1 3/28 (%11), D+2 7/28 (%25), 17 Kas'tan beri yalnızca 6 yeni cihaz;** tek cihaz 828 oyun (toplamın %57'si, test olabilir). Dönüş de giriş de zayıf. Tekrar okuma gerekirse aynı sorgu (`hamle_avi_events`, `source='prod'`, cihaz başına farklı gün) + o cihazı ayrı say; sonuç `marketing/buyume-yol-haritasi-kasim-2026.md` karar noktasının altında (iki okuma da orada). Karar kullanıcıda |
| Tarihsiz (**İZLEME + KARAR BEKLİYOR**, 16 Kas 2026) | **Reklam kesik; yeni üye geliyor ama oyun bitirmiyor (kullanıcı gözlemi, ajan canlıdan doğruladı).** Son 14 günde 15 kayıt: 5'i oyun bitirmiş, **hepsi 4-7 Kas'ta kaydolanlar; 8 Kas sonrası 10 kayıttan 0**. 8 Kas sonrası `app` kaynaklı ilk açılış 37 cihaz (13 Android · 24 iOS): tanıtım başlatan 22 (bitiren 7 · atlayan 7, Android'de 8'in 5'i, 4'ü 1. adımda) · oyun başlatan 19 · oyun bitiren 5 · kayıt olan 7 · **hiçbir şey başlatmayan 12**. `funnel_events.game_finish` ↔ `game_finishes` birebir örtüşüyor (11 olay = 11 satır): bitiren 5 cihazın hepsi **misafir ve hiçbiri kaydolmamış**; kaydolan 7 cihazın hiçbiri oyun bitirmemiş. 7 kaydın 7'si ilk açılışla AYNI GÜN, 4'ü tanıtım/oyun başlatmadan kaydolmuş. Kodda ilk oyun öncesi kayıt kapısı YOK; kayıt `MembershipPerksBox`/menü/Canlı sayfasından isteğe bağlı. Oyun sonu çağrısı dar: misafir + k-lig puanı kazandı + cihazda ilk kez (`pickFirstWinCelebration`) — kaybeden/puansız misafire çıkmaz. Örnek ÇOK küçük; hipotez, kanıt değil. **Medyan süre (9-10 dk) sorusu ayrı: gerçek düşüş yok** — yerel medyan haftalar arası 7,6-10,8 dk dalgalanıyor, Hamle Avı süreye hiç girmiyor (`admin_game_duration_summary` yalnız `game_finishes` + canlı `games`) | Önerilen sıra: (1) **ölç** — kutlamanın görüldüğü/tıklandığı + kayıt olayına yüzey (ana ekran/menü/kutlama/Canlı) alanı; `funnel_events` listesi + migration + port ikizi + `verify-funnel-events`, mobil taraf sürüm trenine biner; (2) 12 "hiçbir şey yapmayan" cihaz için açılış ekranı ölçümü; (3) ölçüme göre karar: oyun sonu çağrısını kaybeden/puansız misafire de aç, `MembershipPerksBox`'a somut sebep ("her cihazdan devam", "puanın k-lig'e girsin"); **ilk oyun öncesi zorunlu kayıt ÖNERİLMEZ** (bitiren 5 misafir kapıda kaybolurdu); (4) Android tanıtım atlamasını yalnız izle. **27 Kas 2026 KARAR (kullanıcı: *"3. adımı ölçümsüz doğrudan yapalım"*): 1-2. adımlar (ölçüm) YAPILMAYACAK; 3. adım KOD YAZILDI, taslak PR / 1.1.8 treni:** kaybeden/puansız misafire de oyun sonunda kayıt çağrısı (`misafirOyun`, cihaza ömür boyu BİR çağrı — `docs/decisions/onboarding.md`), `MembershipPerksBox` iki madde somutlaştı. Zorunlu kayıt yine YOK. Etki okunacaksa: yeni misafir→kayıt oranı, aynı sorgular. Örnek büyüyünce (reklam/organik giriş artınca) aynı sorgular yeniden koşulur |

**Bu dosya bir FİKİR LİSTESİ DEĞİL, sıralı bir yürütme planı.** Kök
`CLAUDE.md`'deki "Sonraya Bırakılan Ürün Fikirleri" bölümü *ne* yapılacağını
ve *neden* ertelendiğini anlatır; burası *hangi sırayla*, *hangi modelle* ve
*hangi tuzaklara dikkat ederek* yapılacağını anlatır.

**Burada YALNIZCA AÇIK maddeler yaşar.** Bir madde kapandığında (✅ /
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

**Durum (25 Ağustos 2026):** `main` yeşil. FAZ A1 cihaz turu Bölüm 6
(Paylaşma, iPad popover) hariç kapalı. Web + port paritesi güncel.
**24-25 Ağustos Android cihaz turu TEMİZ geldi** (dokunma hedefleri, "← Geri",
Paylaş, tahta açılışı, k-lig/Skor Kartı yükleme — yani #324 ve #325'in
cihazdaki karşılığı doğrulandı). **Madde 8 bundan ETKİLENMEDİ:** oradaki iş
iPad'in popover ankrajı, bu tur Android'de koşuldu.
**Google Play Console hesabı açıldı** (22 Ağustos) — bu, listenin sırasını
değiştirdi: artık omurga aşağıdaki **madde 0 (FAZ B)**, çünkü kişisel
hesaplarda production'a çıkmanın önünde **daha başlamamış 14 günlük bir
tester sayacı** var. Maddeler 1, 2 ve 4 o fazın içinde yaşıyor.

**Durum eki (27 Ağustos 2026):** Sürüm A merge edildi (`f9c3846`, paket
`1.0.0 (403)`) ve cihaz testinde. Dal Sürüm B için yeniden birikmeye
başladı; ayrıntı aşağıdaki "Yalnızca sohbette kalmış üç karar" bölümünde.

**21 Ağustos'ta kapanan ÜÇ madde** (kalan maddelerin numaraları DEĞİŞMEDİ):
- eski **#3** (istemci hata telemetrisi) — `client_errors` tablosu + web/port
  raporlayıcıları + admin panelinde "Hatalar" sekmesi. Kaydı kök
  `CLAUDE.md` → "İstemci Hata Telemetrisi" bölümünde.
  **Ders (bu turda çıktı):** dördüncü admin sekmesi tek sıraya SIĞMIYORDU —
  320px'te kabı 77px aşıp `overflow-hidden` tarafından sessizce kırpılıyordu.
  Bir sekme/buton eklemek "tek satır" değil bir DÜZEN değişikliğidir; ölç.

Aşağıdaki ikisinin kaydı kök `CLAUDE.md` → Kaynak Hunisi bölümünde:
- eski **#9** ("Oyun başladı" olayı) — `game_starts` tablosu + huniye
  "Başlayan" sütunu, web + port. Bir sonraki reklam harcaması artık
  ölçülebilir.
- eski **#7** (davet linkine `?ref=arkadas`) — "tek satır" sanılıyordu,
  ÖLÇÜNCE tek başına no-op olacağı çıktı: `/davet/:token` ve `/game/:id`
  `?ref=` etiketini HİÇ yakalamıyordu (`captureUtmSource` `App.tsx`'teydi,
  o iki route `App`'i mount etmiyor). Yakalama `boot.tsx`e taşındı.
  **Ders:** bu dosyadaki efor tahminleri (`low`/`medium`) bir SÖZ değil —
  işin gerçekten tek satır olduğunu ölçmeden varsayma.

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

Bu tablo bir İNDEKS: yalnızca AÇIK maddeler, gövdeleri aşağıda (ya da
belirtilen dosyada). Bir madde kapanınca satırı buradan, gövdesi de
arşive gider. Önceki sürüm (2 Eylül 2026; 1.0.4-1.0.6 turları, Play
sayacı, Console kovaları — hepsi kapanmıştı):
`docs/decisions/roadmap-arsiv.md` → "Kalan işlerin tamamı — tek bakışta
(2 Eylül 2026 sürümü)".
**Durum (2 Ekim 2026):** **1.1.2 (831) = `05f1c1f` İKİ MAĞAZADA YAYINDA** (Play 2 Eki
00:56 TSİ, App Store 2 Eki akşamı — `mobile/docs/surumler.md` → "1.1.2 (831)").
Tren HER PAZARTESİ, sonraki kesim **12 Ekim 2026** = 1.1.3 ("SÜRÜM TRENİ"); o güne
kadar mobil işler taslak PR. 2 Ekim'de kapanıp arşive taşınanlar: #25, #34, #35
(`docs/decisions/roadmap-arsiv.md` → "Yedinci taşıma"); 1 Ekim'dekiler: #37, #38,
#41 ("Altıncı taşıma").

| Kova | # | Ne | Durum |
|---|---|---|---|
| **1.1.2 sahada — açık kalan iş** | #30 | `tutorial_events` `anon_id` — cihaz paydası | Yazım 1.1.2 (831) ile sahada (#651, migration `20261001104454`). Kalan: cihaz paydasına dönüş kararı, sahadaki pay ölçülünce |
| | #40 · Huni v2 PR 2 | Cihaz kartları + Huni v2'nin mobil yarısı + Play Install Referrer | 1.1.2 (831) ile sahada (#659 + #709). ✅ Admin'deki "Web" etiketleri kalktı (2 Eki). Kalan: Play Data safety / App Store gizlilik beyanını cihaz modeli için kontrol et |
| **Sıradaki mobil işler** | #26 | Web → mağaza yönlendirmesi: kalan iki satır | Android'de uygulaması yüklü misafir (`asset_statements`, mobil) · manifest `related_applications` (ÖLÇMEDEN AÇMA) |
| | #42 | Uygulama içi puan isteği (App Store + Play) | **20 Kas 2026: KOD YAZILDI, taslak PR — 1.1.7 treni (Parça 258).** Kural: galibiyet + ≥3 biten oyun + kutlama yok + toplam ≤3 istek, arası ≥120 gün. **30 Eyl 2026, kullanıcı kararı: #41 (tasarım) yayına girdikten SONRAKİ bir trene.** App Store'da hiç yorum yok. Kendi uygulamana yorum yazmak YASAK (Review Guidelines 5.6, geliştirici hesabı riski), bu yüzden ilk yorumların yolu işletim sisteminin kendi penceresi: `in_app_review` paketi (iOS `SKStoreReviewController` — yılda en fazla 3 gösterim, Apple kısıtı; Android In-App Review API). Tetik bir KAZANÇ anında (ör. 3.-5. biten oyun ya da bir galibiyet sonrası), tanıtımda/ilk oyunda ASLA. Karar `utils/onboarding.ts` desenindeki gibi saf fonksiyonda. Web'de karşılığı yok (yalnızca port). Gelen yorumlara ASC'de `Kelimeki Destek` adıyla cevap verilebilir |
| | #43 | Passkey ile giriş — PORT yarısı | **Sonraya** (kullanıcı, 2 Eki): web yarısı sahada denendikten sonra ayrı bir trene. Yerel passkey arayüzü + iOS Associated Domains (`webcredentials:`) + Android `assetlinks.json` (`get_login_creds`). §43 |
| | #50 | **Apple: iOS 27 SDK zorunluluğu (ITMS-90725)** | **26 Kas 2026, Apple e-postası (App Store Connect, 1.1.7 build 1020 için):** *"This app was built with the iOS 26.5 SDK. Starting April 2027, iOS and iPadOS apps must be built with the iOS 27 SDK or later, included in Xcode 27 or later, in order to be uploaded to App Store Connect or submitted for distribution."* **UYARI, ENGEL DEĞİL:** teslimat başarılı, 1.1.7 incelemede kalır. **Son tarih: Nisan 2027** (gün belirtilmemiş); sonrasında hem TestFlight yüklemesi hem App Store gönderimi reddedilir. **Bugün:** `mobile-build.yml` ve `ios-screenshots.yml` `macos-latest` kullanıyor, Xcode SABİTLENMEMİŞ → SDK runner imajının varsayılan Xcode'una bağlı (şu an 26.5). **Plan (kod YOK):** (1) Runner imajında Xcode 27 ne zaman ve hangi adla var: ÖLÇÜLMEDİ. (2) Varsa Xcode'u açıkça seç (`xcode-select` ya da `setup-xcode`) ve **önce PR derlemesinde dene** (PR'daki iOS işi imzasız derler, TestFlight'a YÜKLEMEZ); Flutter 3.50.0 + pod'ların Xcode 27 ile derlendiği doğrulanmadı, yükseltme `main`'e kör girmesin. (3) 1.1.8 trenine al, Nisan'a bırakma: yoksa `main` kırmızıya döner ve gönderim kapısı kapanır. İlgili: CI'da Flutter 3.50.0 sabit (#979). |
| | #51 | **k-lig'e "Hamle Avı" sekmesi + sekme şeridi YATAY KAYDIRILABİLİR olacak** | **KOŞULA BAĞLI — KOD YOK (27 Kas 2026, kullanıcı kararı).** **Tetik:** Hamle Avı'nda rekoru (en iyi seri > 0) olan üye sayısı **40-50**'ye gelince. **Bugün: 8** (27 Kas 2026, `hamle_avi_stats`, 20 satırın 8'inde `best_streak > 0`; en yüksek seri 12, ortalama 5,0) — tetiğe uzak. **Sayım:** `select count(*) from hamle_avi_stats where best_streak > 0` (admin Hamle Avı kartında `members_with_record`). **Kapsam (kullanıcı sözleri):** *"Bundan sonra gelen sekmeleri üst kısımdaki Puan Ligi, Beyin Ligi yanına sağa-sola scroll edilebilir şekilde konumlayacağız. Beyin Ligi'nin yanındakinin birazı gözükürse kaydırılabilir olduğu anlaşılır."* **Tasarım kuralı:** sekme şeridi yatay kaydırılır (`KLIG_TABS`in üçüncü satırı); şerit içeriği sığdığında bile **bir sonraki sekmenin birazı KESİK görünür** (taşma ipucu — kaydırılabilir olduğunu gösteren tek işaret, ayrı ok/gölge YOK); aktif sekme görünür alana kaydırılır; pencere yine hep Puan Ligi ile açılır (mevcut kural). **Dokunulacak:** `Leaderboard.tsx` (`KLIG_TABS` + şerit) ↔ port ikizi `leaderboard_modal.dart` (`kKLigTabs`; etiket/ikon BİREBİR) — web yarısı hemen, port `[Sonraki sürüm]` taslak; liste/sıralama için sunucu (Hamle Avı rekoru `hamle_avi_stats.best_streak`, tablo istemciye kapalı → yeni RPC + `grant` + `verify-*` kapısı, Beyin Ligi'nin `beyin_ligi_siralama` deseni); mühür/ödül kararı Beyin Ligi'ndeki gibi AYRI verilecek. **SIRALAMA KARARI (27 Kas 2026, kullanıcı; AYNI GÜN İKİ KEZ DEĞİŞTİ — son hâl geçerli):** **birincil ölçüt = REKOR (en iyi seri, `best_streak`)**; **beraberlikte = ÇÖZÜLEN BULMACA SAYISI (yüksek olan üstte)**, sonra `user_id` (sayfalama kararlı kalsın — Beyin Ligi'nin `beyin_ligi_siralama` deseni). Kullanıcı sözü: *"hamle avı rekoru (seriyi) baz alacak. İkincil (beraberlik) çözülen bulmaca sayısı yüksek olana göre"*. (Önce "sayıyı birincil yap" denmişti; aynı gün bu cümleyle tersine çevrildi.) **Neden beraberlik sayacı önemli:** 40-50 kişide seri değerleri çakışır (bugün ortalama 5, en yüksek 12) → ikincil ölçüt sık devreye girecek. **Elenen alternatif: ortalama çözme hızı** — süre yalnızca `hamle_avi_events`te var ve orada `user_id` YOK (anonim, Gizlilik §6 kararı), üyeye bağlamak o kararı bozar; ayrıca bulmaca zorluğu eşit değil (hızlı çözen kolayları seçmiş sayılabilir). **⚠ SAYAÇ VERİSİ BUGÜN YOK:** `hamle_avi_stats` yalnızca `best_streak` + `seen_ids` (GÖRÜLEN — çözülen ve kaçırılan karışık) tutuyor; **çözülen sayısı hiçbir yerde yok ve geçmişe dönük kurtarılamaz** (rekor ise zaten var → sıralamanın ANA ölçütü sayaca BAĞIMLI DEĞİL, yalnızca beraberlik için). **ÖN ADIM — 1.1.8'E ALINDI (kullanıcı: *"Sayacı 1.1.8'e alalım"*), tetiği BEKLEMEDEN. DURUM (27 Kas 2026): ✅ SUNUCU CANLIDA** (migration `20261127094405_hamle_avi_solved`: `solved_ids integer[]` + `hamle_avi_get`/`hamle_avi_report` yeni dönüş/imza, `proacl` ölçüldü = öncekiyle aynı, anon YOK; geri alınan işlemde doğrulandı: çözülen ⊆ görülen, tekrar çağrı sayıyı şişirmiyor, ESKİ 2 argümanlı imza çalışıyor → eski istemciler kırılmaz); **istemci (web + port + Gizlilik metni) 1.1.8 dalında, TEK taslak PR.** ⚠ **Web yarısı TEK BAŞINA `main`'e GİDEMEZ:** Gizlilik §2/§5 metni + "Son güncelleme" tarihi değişiyor ve `legal_text_test.dart` web tarihini okuyor → port metni aynı PR'da değişmeli, yoksa web CI `parite` işi düşer. ⚠ **SEKME gelince (kod bu madde):** Gizlilik §2'deki *"Bu bilgi yalnızca size görünür; k-lig'e ya da lider tablosuna yansımaz"* cümlesi DOĞRU OLMAKTAN ÇIKAR → metin (web + port) sekmeyle aynı PR'da değişmeli. Tasarım: `hamle_avi_stats`'a `solved_count integer not null default 0` kolonu + `hamle_avi_report`a artış parametresi (RPC idempotent ve çevrimdışı kuyruktan tekrar/sırasız çağrılabiliyor → artışı `greatest`/birleşimle değil, **bulmaca kimliği başına bir kez** sayacak biçimde tasarla; aksi halde kuyruk tekrarı sayacı şişirir), web + port ikizi, `grant`/`proacl` kontrolü (RPC imzası değişirse eski imzayı `drop` et). Sayaç açıldığı günden başlar; sekme açıldığında beraberlikler boş sayaçla çözülmesin diye ön adım 40-50 eşiğinden ÖNCE yayına çıkmalı. **AÇIK:** yalnızca ÜYE sayacı var (misafirin sayacı cihazda kalır, listede olamaz). Beyin Ligi kaydı: `docs/decisions/league-system.md` |
| **Sıradaki web işi** | #43 | Passkey ile giriş — WEB yarısı | **2 Eki 2026:** sunucu açık (RP ID `kelimeki.com`), web kodu PR'da (giriş düğmesi + Hesap Ayarları bölümü). Gizlilik satırları web'de 2 Eki'de eklendi, **tarih 25 Eylül'de BIRAKILDI** (kullanıcı kararı: `legal_text_test` web↔port tarih eşliği `main`'i 10 gün kırmızı yapardı) — #779 12 Eki'de iki tarafın tarihini birlikte 12 Ekim yapar; merge'ünde `LegalContent.tsx` çakışması beklenir, #779'un hâli alınır. **Kullanıcı canlıda denedi (2 Eki): çalışıyor**; passkey'siz cihazda OS penceresi yerine açıklama gösteren düzeltme ayrı PR. Kalan: Android Chrome + masaüstü Chrome turu (`TESTING.md`) |
| | #47 | Admin Huni v2 "Mağaza (cihaz)": `web_sessions`e anonim cihaz kodu (`anon_id`) | **KOD+SUNUCU CANLIDA, DOĞRULAMA AÇIK.** Migration `20261018190000` canlıda (18 Eki akşamı: sütun+indeks MCP'den; iki fonksiyon MCP `drop function` zaman aşımına düştüğü için kullanıcı SQL Editor'den çalıştırdı; imzalar ve `proacl` kontrol edildi). Web+sunucu #878 (`a45f1d6`) ve Dart gizlilik kopyası #879 (19 Eki 05:47 UTC) `main`de; gizlilik metni sekiz durum, Son güncelleme 18 Eki. **Açık:** `record_web_session` canlı smoke testi MCP zaman aşımına düştü (yerel PostgreSQL'de denendi) → gerçek kanıt: web'den yeni ziyaret sonrası `web_sessions.anon_id` dolu mu + admin "Mağaza (cihaz)" > 0 (`docs/testing-admin.md` §9.23). Neden/okuma: `funnel-v2.md` → "Okuma: Instagram satırı 18 land / 41 mağaza". Kapanınca `roadmap-arsiv.md`'ye taşı. Boyut: orta |
| **Ölçüm / izleme** | #23 | Seviyeli YZ — Faz 5 SAHA ölçümü | Kod ✅. **İlk okuma 2 Eki:** Normal hedefte (%48), Zor kişi içi Normal'den ~+13 puan güçlü → kullanıcı: *"Zor şimdilik yeterli"*. **Açık kalan yalnızca Kolay** (27 oyun %41, ~100 oyunda yeniden bak; >%40 ise top-N 4→5). `docs/decisions/ai-levels.md` §9 |
| | #46 | **MAU hedefi: 11 Eki 2027'ye kadar 1.200** | **11 Eki 2026, kullanıcı hedefi.** Tanım: oyun başlatan benzersiz cihaz, 28 gün (`game_starts`) — bugün **317**. Önce atıf (kurulum sonrası `app`e düşen kaynak) + geri dönüş + arkadaş daveti; ücretli trafik sonra. Gövde aşağıda |
| | #18 | `submit_move` puan hakemliği | GÖLGE FAZINDA (`move_shadow_diffs`) |
| | #14 | Uzun modal listeleri tembel inşa | Eşiğe bağlı izleme |
| **Güvenlik** | #21 | Advisor gürültüsü + Auth ayarları | Kısmen yapıldı |
| | #22 | `feedback` hız sınırı XFF ile atlanabilir | Açık, ölçülmedi |
| **Ertelendi (kullanıcı kararı)** | #32 | E-posta onayı bir kullanıcı kaybı kapısı | "Daha sonra bakalım" (20 Eyl) |
| | #39 | Takma isim değişince geçmiş oyunlarda eski isim | "Sonra bakılacak" (23 Eyl) |
| | #49 | **Başkasının skor kartına bakınca OYUN GEÇMİŞİ O KİŞİNİN gözünden görünsün** (hamle penceresi kutuları dahil) | **27 Kas 2026: KARAR = (a), WEB YARISI CANLIDA + KULLANICI DOĞRULADI** (PR #999, sha `a884f57`; port taslak PR #1000) (kullanıcı: *"Bence a yeterli, b ve c yapmaya gerek sanırım."*): "sahip" = `userId ?? user.id` (`GameHistoryModal.tsx`: `ownerId`/`isSelfView`); başkasının kartında hedefin KENDİ oyunlarında satır vurgusu + hamle penceresinde 4 kutu + hedefin güncel adı; Favoriler'de sahibi başkası olan oyunda koltuk −1 KALIR (bilinçli, b/c yapılmayacak). `fallbackPlayers` artık başkasının oyununda hedefin adını yapıştırmıyor (nötr "Oyuncu"). Port ikizi: taslak PR, 1.1.8 treni. ⚠ Aşağıdaki "Bugün/Plan/AÇIK SORU" metni KARAR ÖNCESİ kayıttır. | **25 Kas 2026, kullanıcı: *"Bunu beklet, roadmap'e yaz. 1.1.7 gittikten sonra 1.1.8'e başlayınca ele alırız."* Kapsam (aynı gün, kullanıcı sözleri): *"Hangi kişinin kartına bakıyorsak o kişinin detayları çıkmalı. Favoriler de o kişinin favorileri olmalı, oyun detayındaki diğer şeyler de. Sadece chat diğer kişiye gözükmemeli, o kadar (şu andaki gibi)."*** **Bugün:** `GameHistoryModal`ın "bu satır benim" kararı (`isMyRow = entry.user_id === user.id`, ~767 + hamle penceresi ~1114) oturumdaki kullanıcıya bağlı; başkasının kartında hep false → `meIndex` −1: hamle penceresi yalnızca TOPLAM kutusu çiziyor (`MoveHistoryModal` 4 kutuyu zaten çizebiliyor), hedef kişinin satırı kalın/altın vurgulanmıyor, güncel takma ad ikamesi yok. **Zaten doğru olanlar:** Favoriler sekmesi hedef kişinin beğendiklerini çekiyor (`list_liked_games`, `p_user_id`), sohbet ve "Tekrar Oyna" `!userId` ile gizli (kalmalı). **Plan:** web'de "sahip" = `userId ?? user.id`; berabere kalan puanda `findMeIndex`e `targetName`; hamle penceresi, satır vurgusu, tahta önizlemesinin `meIndex`i, `fallbackPlayers` hep bu karardan beslensin. **AÇIK SORU:** Favoriler'deki satır hedef kişinin KENDİ oyunu değilse (`entry.user_id` ≠ hedef) onun koltuğunu bulmanın güvenilir yolu yok — `GamePlayerSnapshot`ta kullanıcı kimliği yok, yalnızca ad (`database.types.ts`); isimle eşleme takma ad değişince/aynı adda kırılır. Seçenekler: (a) yalnızca kendi oyunlarında vurgula, başkasınınkinde −1 bırak; (b) isimle eşle, belirsizse vurgulama; (c) `players`a `user_id` yazan sunucu değişikliği (eski kayıtlar yine boş). Karar 1.1.8'de verilecek. **Port ikizi:** `game_history_modal.dart` `_showMoves` (`widget.isMe && …`) + satır vurgusu — AYNI düzeltme, `[Sonraki sürüm]` taslak PR + "Sıradaki sürüme binecekler" satırı; web yarısı `main` tabanlı ayrı PR. Web kodu 27 Kas'ta yazıldı (yukarı bak); port henüz YOK |
| | #48 | **Hamle Avı** — süreli "en iyi hamleyi bul" bulmaca modu | **YAZILIYOR (3 Kas 2026, kullanıcı: *"Tamam, başla"*; hedef 1.1.6 / 9 Kasım treni).** Dal `claude/hamle-avi-web` (web yarısı, taslak PR; mobil port ikizi AYRI PR, taslak). Kararlar + ölçüm: `docs/decisions/product-backlog.md` → "En iyi hamleyi bul" → "UYGULAMA KARARLARI (3 Kas 2026)". Yazılanlar: `utils/hamleAvi.ts`, `scripts/generate-hamle-avi-bank.ts` + `lib/hamle-avi-solver.ts`, `verify-hamle-avi`, migration `hamle_avi_stats` (canlıya UYGULANMADI — SQL kullanıcıya gösterilecek); UI + gizlilik metni YAZILDI (PR #923, taslak; web yarısı kullanıcı onayını bekliyor, mobil port onaydan SONRA). Açık: yayın sonrası hesap silme testi (kullanıcı yapacak) · MOBİL PR'ına (web+port ikizi): "Nasıl Oynanır → Detaylı Kurallar" Hamle Avı bölümü (`HelpModal.tsx` + `help_modal.dart`, parite testi) · **3 Kas: web yayına hazır, sunucu verisi AÇIK, Gizlilik metni GECİKMELİ** (kullanıcı kararı; metin web+port 1.1.6 YAYINA ÇIKINCA (sabit tarih yok); 1.1.6 yayınlanınca bu satır kapanmadan metin yayında mı KONTROL ET — bkz. product-backlog.md → "gizlilik GECİKMELİ"; mobil PR'ında: gizlilik ikizi + help bölümü + hesap silme testi) · **MOBİL PORT YAZILDI (3 Kas 2026, dal `claude/hamle-avi-mobil`, taslak PR, 9 Kasım treni — MERGE EDİLMEZ, kesim gününe kadar):** Parça 256 — ekran + Dart çözücü + depo/RPC + Setup girişi + **Gizlilik ikizi (§2/§5/§6 dokuz durum, web+port TEK PR) + Detaylı Kurallar bölümü (web+port)**; testler yeşil, cihazda ÖLÇÜLMEDİ (çözücü donma süresi, sürükleme, ölçüm satırları → `mobile/TESTING.md` §35). ⚠ Merge hem web gizlilik metnini yayınlar hem mobil derlemeyi tetikler (`mobile-latest` ezilir, TestFlight'a build gider). Açık: hesap silme testi (kullanıcı) · 375 pt×1,3'te OYUNU BAŞLAT ilk kareden düştü (bilinçli takas, Parça 256) · 1.1.6 yayınlanınca gizlilik metni mağazada canlı mı KONTROL ET, sonra bu madde kapanır |
| | #17 | Google ile giriş/kayıt | Sunucu → web → mobil; migration BLOKER |
| **İsteğe bağlı** | #5 | k-lig puan grafiği | — |
| | #9 | Admin Üyeler'e "onaylanmamış" filtresi | Gövdesi dondurulmuş arşivde (`roadmap-arsiv-cilt-1.md` → "9.") |

**Madde numarası kuralı (26 Eylül 2026):** yeni madde **bir sonraki boş
numarayı** alır — şu an **#52**. Numara hiçbir zaman yeniden kullanılmaz,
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

✅ **1.1.1 İKİ MAĞAZADA YAYINDA (26 Eylül 2026) → ARŞİVDE** (`docs/decisions/roadmap-arsiv.md`,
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

✅ **KAPANDI 10 Eylül 2026 → ARŞİVDE** (`docs/decisions/roadmap-arsiv.md`,
aynı başlık; 24 Eylül 2026'da taşındı). Sayacın yeri, tester sayısının
nereden okunacağı ve kartın "12" tavanı orada.

## 1.1.3 ve 1.1.4 trenleri — ✅ İKİ MAĞAZADA YAYINDA → ARŞİVDE

1.1.3 (875) 11 Ekim 2026'da, 1.1.4 (933) Play 23 / App Store 24 Ekim 2026'da yayına girdi (`mobile/docs/surumler.md`). Tren tabloları, kesim kayıtları ve "Rastgele Oyuncu (#804/#805) — üç açık karar KAPANDI" bölümü `docs/decisions/roadmap-arsiv.md`'de, başlıkları değişmeden ("Dokuzuncu taşıma", 16 Kasım 2026).

## Sıradaki sürüme binecekler — `main`'de var, MAĞAZADA yok

**1.1.7 KESİLDİ (26 Kasım 2026): `8a76826` (PR #990, squash)** — on bir `[Sonraki sürüm]` taslağın TEK dalda birleşimi: #979 · #977 · #980 · #968 · #970 · #973 · #976 · #978 · #955 · #983 · #986 (eski ön-birleşik #982 yerine geçti). Taslakların hepsi "#990'a alındı" notuyla kapatıldı ve dalları silindi (dal temizliği, 26 Kas; yalnızca açık #974'ün dalı kaldı). `appVersion`/`pubspec` **1.1.7+1**. Parça numaraları: 257 (#955, TestFlight turu) · 258 puan isteği · 259 Beyin Ligi (#973'ün kendi "257"si çakıştığı için 259'a çevrildi) · 260 joker −10 · 261 joker balonu. Kesim sırası dahil eski satırlar: `docs/decisions/roadmap-arsiv.md` → "1.1.7 kesimine binen satırlar (26 Kasım 2026'da taşındı)". Sürüm kütüğü: `mobile/docs/surumler.md` → "1.1.7 — KESİM".
- **Ölçüldü:** PR #990'ın beş CI işi yeşil; `main` koşusu #1020'de Android APK (`.aab` dahil), Analiz + testler, iOS yeşil ve TestFlight yükleme adımı başarılı (06:08 UTC = 09:08 TSİ), `90186` ÇIKMADI. Web `kelimeki.com` canlı sha `8a76826`. Yerelde: Dart core 6926 kontrol, `flutter test` 1331/1331, golden vector'larda fark yok.
- **SQL (#983) canlıya uygulandı:** `joker_end_penalty` — `submit_move` ve `check_turn_timeout`'ta yeni raf-düşümü ifadesi tam birer kez, eskisi yok, `proacl` aynı. ⚠ `list_migrations`'ta iki satır var (`20261124120000` — repodaki dosya adıyla eşleşen, büyük olasılıkla merge anında Supabase GitHub entegrasyonunun açtığı — ve MCP'den uyguladığım `20261126054252`); migration idempotent olduğundan zararsızdı; fazladan `20261126054252` satırı kullanıcı isteğiyle 26 Kas 2026'da SİLİNDİ (`schema_migrations`'ta yalnızca `20261124120000` kaldı, iki fonksiyon hâlâ yeni ifadeyi taşıyor — doğrulandı).
- ⚠ **Pages test ortamı 1.1.7'yi GÖSTERMİYOR:** `main` koşusunda `deploy-pages` düştü. İlk deneme: "0 artefakt" (artefakt yüklenmişti, GitHub tarafı tutarsız); yalnızca başarısız işi yeniden çalıştırınca aynı koşuya İKİNCİ `github-pages` artefaktı yüklendi ve `deploy-pages` "birden çok artefakt" diye reddetti — **aynı koşuda başarısız Pages işini yeniden denemek bu yüzden işe yaramaz**. Tüm koşuyu yeniden çalıştırmak da yanlış (TestFlight'a aynı build numarasını ikinci kez yüklemeye çalışır). Etki yalnızca `alpcapa.github.io/kelimeki`; üretim ve mağazalar etkilenmiyor. Düzelir: `main`'e bir sonraki mobil push'ta ya da eski artefaktı silip işi yeniden çalıştırınca.
- **iOS YAYINDA (26 Kas 20:58 TSİ; gönderim 09:19, In Review 20:10, Apple onayı 20:57, elle yayın 20:58, Red yok):** 1.1.7 (1020), Submission ID `4b58d8e5-a91d-4920-a575-c6120e6dd766` (ASC ekran görüntüsü). **Play YAYINDA (26 Kas 09:59 TSİ):** Submission 29, Production, Start full rollout, gönderimden 28 dk (Console ekran görüntüleri: paket "1.1.7 (1020)"; `.aab` manifest'i de 1020 / 1.1.7). **Sıradaki (kullanıcıda):** TestFlight cihaz turu (yayındaki paketin doğrulaması, sürümü bekletmez): joker −10 ve son-raf balonu (`mobile/TESTING.md` §36-37; Canlı oyun maddeleri migration sonrası geçerli), puan isteği yalnızca mağaza kurulumunda görünür.
- **1.1.8 KESİLDİ VE İKİ MAĞAZADA YAYINDA (7 Ara 2026: Play 12:31 · iOS 23:41): `43d5817` (PR #1008, squash; #1000·#1003·#1005 kapatıldı).** Koşu #1029: Android APK ✅, **iOS TestFlight'a YÜKLENDİ** (2. deneme; 1. deneme `xcodebuild` zaman aşımı), Pages ❌ (1.1.7'deki aynı çift-artefakt tuzağı, yalnızca test ortamı). **BEKLEYEN:** ASC'de build 1029 + App Store gönderimi, Play'e `.aab` + gönderim (iki mağaza aynı gün), web canlı sha doğrulaması. Ayrıntı: `mobile/docs/surumler.md` → "1.1.8 — KESİM". Parça numaraları: #1000 → **266** / §40 (262/§38 çakışması).
- **1.1.8 KESİM TARİHİ: 7 Aralık 2026 Pazartesi (kullanıcı kararı, 3 Ara 2026: *"1.1.8'i 7/12 Pazartesi çıkarız"*).** Kesimde birlikte merge: #1000 · #1003 · #1005 · #1008 (#1008 #1003'ün üstüne istifli: önce #1003, sonra #1008'in tabanı `main`'e çevrilir). Kesimden ÖNCE: `appVersion` + `pubspec` 1.1.8, `parca-log.md`/`TESTING.md` çakışmasında iki taraf korunur, TestFlight cihaz turu (`mobile/TESTING.md` §37·§38) bitmiş olmalı. Merge `mobile-latest`'i ezer ve TestFlight'a build gönderir.
- **1.1.8 — Hamle Avı: "Hepsini çözdün" yalnızca hepsi ÇÖZÜLÜNCE (3 Ara 2026, kullanıcı):** web + port `pickNext` (önce görülmemişler, sonra çözülmemişler, `avoidId`), #1003'ün (çözülen sayacı) ÜSTÜNE istifli; Parça 265. Web yarısı #1003'e bağlı olduğundan `main`'e tek başına GİRMEZ (aynı kesim).
- **1.1.8 — Hamle Avı çökmesi (2 Ara 2026):** Android 1.1.7'de `Invalid argument(s): 0` (`_me`'de `clamp(0, -1)`, banka tükenince oyuncusuz kontrolcü); düzeltme + regresyon testi `mobile/app` (Parça 264), taslak PR `[Sonraki sürüm]` — #1000 · #1003 · #1005 ile aynı kesimde.
- **1.1.9'a binecek (7 Ara 2026, taslak PR #1019, **1.1.9 kesim tarihi BELİRSİZ** — kullanıcı, 8 Ara 2026: *"Biriken düzeltme/geliştirmelere göre bakacağız. Şu anda kesin bir tarih yok."*) — Hamle Avı: bilinemeyen bulmacada doğru hamle SİLİK taşlarla + "Bir daha gösterme" işaretliyken oyun kendiliğinden başlamaz (kullanıcı):** web `Board.hintTiles` + `HamleAvi` (`introCompact`), port `board_widget.dart` `hintTiles` + `hamle_avi_screen.dart` (Parça 267). Doğru hamle artık taslak taş olarak YERLEŞTİRİLMİYOR (rafı/tahtayı kirletmiyor, dokunulamaz). `appVersion` + `pubspec` 1.1.9'a yükseltildi (Apple 1.1.8'i onayladı, o numaraya build alınmaz). Cihazda: `mobile/TESTING.md` §35.
- **1.1.8 adayları:** #49 (başkasının skor kartında oyun geçmişi o kişinin gözünden), #43 passkey port yarısı vb. — kesim takvimi kullanıcıyla netleşir.
- **1.1.8 — kaybeden misafire kayıt çağrısı + üyelik kutusu maddeleri + Hamle Avı kartında oynat üçgeni (27-28 Kas 2026):** WEB YARISI AYRI PR'la `main`'e girdi (kullanıcı kararı: *"Web'i ve portu ayırıp webi merge edelim"*) — web'de canlı, APP'TE HENÜZ YOK (web misafiri çağrıyı görür, app görmez; bilinçli, port 1.1.8'le gelir). Port yarısı taslak PR #1005 (1.1.8 treni): `misafirOyun` Dart ikizi + `TurnTriangleBox` + `MEMBERSHIP_PERKS` ikizi. Port PR'ı web kaynağını OKUYAN testler taşıyor (`tutorial_parity_test`) — web `main`'de olmadan merge edilemez, şimdi olduğundan sorun yok. `mobile/TESTING.md` §38.
- **1.1.8'e binecek (taslak PR, 27 Kas 2026): #49 port yarısı** (Parça 266 — `game_history_modal.dart` `_isOwnerRow`; web yarısı `main`'de). Öteki adaylar: #43 passkey port yarısı vb. — kesim takvimi kullanıcıyla netleşir.

⚠ **DURUM (2 Ekim 2026): 1.1.2 (831) İKİ MAĞAZADA YAYINDA** — Play 2 Eki 00:56 TSİ, App Store 2 Eki akşamı (kullanıcı: *"Apple released"*). Mağazadaki paket = `05f1c1f` (koşu #831). Sıradaki sürüm **1.1.3**, kesim **Pazartesi 12 Ekim** (yukarıdaki "1.1.3 treni" tablosu); mobil işler taslak PR olarak bekler. 1.1.2'nin içerik tablosu, kesim kaydı ve gönderim kararları arşivde: `docs/decisions/roadmap-arsiv.md` → "Yedinci taşıma". Kayıt: `surumler.md` → "1.1.2 (831)".

**1.1.2'den açık kalan tek saha kontrolü:** yarım oyun hatırlatması (#731) cihazda HENÜZ GÖRÜLMEDİ (6 Eki: kullanıcıda gelmedi — izin/sürüm/ayar tamam, uygulamayı 19:00'dan önce yeniden açmış olabilir → bu iptal eder, hata DEĞİL; test geçersiz sayıldı, TESTING.md §34 "Bildirim düşüyor" maddesi uygulamayı hiç açmadan yeniden koşulacak) — **8 Eki 2026: ikinci deneme de GELMEDİ** (iPhone, girişsiz YZ oyunu, 8-10 hamle, "← Geri", uygulama kaydırılıp kapatıldı, bir daha AÇILMADI; bu kez iptal açıklaması YOK). Kodda üç aday: (1) iOS'ta izin `denied` ise kart HATIRLAT dese de `requestPermission()` sessizce no-op → `izinVar` false → hiçbir şey kurulmaz (#757 "Bildirimler kapalı" kartı henüz `main`'de DEĞİL); (2) kurma, route pop'unun ARDINDAN async çalışıyor (`host.end()` → izin kartı → `oyundanAyrildi`) — "Geri"den hemen sonra kaydırıp kapatmak kurmadan önce süreci öldürebilir; (3) zaman: ayrılıştan ≥12 sa sonraki İLK 19:00. Cihaz bilgisi (izin durumu · kart çıktı mı · ayrılış saati) kullanıcıdan bekleniyor. **8 Eki: bildirim ayarı AÇIKTI (kullanıcı) → aday 1 büyük ölçüde elendi.** Üçüncü deneme: oyun ekranındayken uygulamadan çıkış (gerçek kullanıcı yolu, `onHide`), ardından kapatma; beklenen **9 Eki 19:00** — **⚠ 9 Eki: üçüncü deneme GEÇERSİZ** (kullanıcı ayrıldıktan sonra oyuna tekrar girip oynadı → sayaç sıfırlandı, hata DEĞİL; bildirim gelmedi çünkü gelmemesi gerekiyordu). **Dördüncü deneme:** 9 Eki ~10:40'ta oyundan çıkıldı, uygulama bir daha AÇILMAYACAK (Odaklanma kapalı); bugünün 19:00'ı ≥12 sa kuralını sağlamıyor (~8 sa) → beklenen **10 Eki 19:00**, 19:30'a kadar gelmezse sorun var sayılır — **⚠ 12 Eki: dördüncü deneme de GELMEDİ (kullanıcı: *"Görmedim"*) → geçerli koşullarda iki başarısızlık (8 Eki + 10 Eki), artık HATA sayılır; kök neden araştırılacak (aday 2: kurma route pop'unun ardından async, ve iOS'ta zamanlanmış yerel bildirimin gerçekten kurulduğu hiç doğrulanmadı)** — **✅ 12 Eki: KÖK NEDEN BULUNDU** (kullanıcı: dört denemenin hepsi *"aynı oyun"*): "aynı oyun bir kez hatırlatılır" kuralı "saat geçtiyse gösterildi" sayıyordu → ilk denemenin saatinden sonra uygulamayı açmak o oyunu kalıcı kilitledi, sonraki denemelerde hiçbir şey KURULMADI. Düzeltme taslak PR (1.1.4 treni, Parça 241) — ilk bildirim 3 Ekim 19:00 bekleniyor (`mobile/TESTING.md` §34). **Etki ölçümü (3 Eki, kullanıcı kararı): telemetri EKLENMEYECEK** — `reminder_set`/`reminder_open` funnel olayları önerildi, *"gerek yok"*. Etki yalnızca vekille izlenir: `game_finishes` mobil `multi_session` + TSİ 19-22 bitişleri (taban ~0-1/gün, atfa yetmez).

**11 Eki 2026 — KARAR DEĞİŞTİ: ölçüm EKLENDİ (kullanıcı: *"Kart gösterildi / kabul edildi / reddedildi olaylarını koymak lazım"*).** Gerekçe: dört denemenin hiçbiri teslim görmedi ve elde tek bir sayı yoktu. Yeni teşhis (kullanıcı, aynı gün): *"ilk giren bildirim ayarlarını açmamış olacak"* — izin kartı yalnızca LOGOYLA çıkışta çıkıyor, yeni gelenin çoğu telefonu bırakarak ayrılıyor (`onHide`), bu yolda kart YOK ve `izinVar` false → hiçbir şey kurulmuyor. Yani hedef kitle (ilk gelen, oyunu yarım bırakan) için hatırlatma tasarım gereği kurulmuyor. Kullanıcı beklentisi de: *"Daha yeni gelen birine bildirim izni işe yaramaz, kimse kabul etmez"*. **Ne yapıldı:** kimliksiz `reminder_events` tablosu (migration `20261011155133` + `…155203`, canlıda) + istemci olayları `card_shown/accept/decline`, `os_granted/os_denied`, `set`, `skip_no_permission` (taslak PR, 19 Ekim treni). **Okuma:** `skip_no_permission` ÷ (`set` + `skip_no_permission`) = izinsiz düşen uygun ayrılışların oranı; `card_accept` ÷ `card_shown` = kabul. `set` > 0 ama bildirim hâlâ gelmiyorsa sorun artık KURMADA değil TESLİMDE (iOS ucu). ⚠ SAYIM, KİŞİ değil (her arka plana gidiş bir ayrılış). **Karar bekliyor:** veri toplanınca izin isteme yerini (oyun içinde, tur 2-3) ya da izinsiz yolu (iOS geçici izin, e-posta) seç — bkz. #46. Admin kartı YAPILMADI (SQL ile okunur). Tabloda kimlik kolonu yok (`anon_id` ilk sürümde açılıp `20261011170500` ile kaldırıldı).

⚠ **`mobile-latest` her mobil derlemede ÜZERİNE yazılır** — sıradaki sürüm
adı Play'e yüklenene kadar `main`'e giren her mobil iş bu paketi de
değiştirir (1.0.4/467 dersi, arşivde). Yüklemeden önce indirdiğin `.aab`nin
derleme sha'sını `main`'in başıyla karşılaştır.

**Yayındaki paket:** **Play: 1.1.7 (1020)** = `8a76826` (Published 26 Kas 09:59 TSİ). **App Store: 1.1.7 (1020)** = `8a76826` (Ready for Distribution 26 Kas 20:58 ASC). TestFlight: 1.1.7 (1020). İki mağazada da aynı paket yayında. Doğrulama:
`git log --oneline 8a76826..origin/main -- mobile/app mobile/kelimeki_core` (iki mağazada da 1.1.7 = `8a76826`)
(önceki: 1.1.5 (982) = `46b7570`; 1.1.4 (933) = `bf550a3`)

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

**31 Ekim 2026 — "Database error saving new user" (kayıt/giriş ekranında ham 500).** `client_errors`: 11-12 Ekim Android 1.1.3 ×3, 30 Ekim iOS 1.1.4 ×1. GoTrue `handle_new_user` trigger hatasının metnini YUTUYOR (P0001 Türkçe mesajı kullanıcıya ulaşmaz), asıl neden Postgres logundan OKUNAMADI (`query_logs` bu oturumda çalışmadı) — güçlü şüphe: `profiles_display_name_tr_lower_key` çakışması (trigger yalnızca `profiles_username_key`'de yeniden deniyor; 12 Ekim düzeltmesi yalnız onu kapatmıştı). Kayıt formu "Bu takma isim kullanımda." uyarısını ZATEN veriyordu (web+mobil, canlı `nickname_status` RPC'si); açık kalan yol: kontrol `error` ile bitince gönderim engellenmiyordu (eski "DB unique kısıt doğruluk kaynağı" kararı — trigger yolunda mesaj yutulduğu için yanlış çıktı), ya da isim arada alınıyordu. **Kullanıcı kararı (31 Eki): hepsi yapılsın.** Yapılan: (1) gönderimde taze kontrol, yapılamazsa kayıt gönderilmez, (2) `friendlyAuthMessage`: ham metin → "Yeni kullanıcı kayıt hatası oluştu." PR'lar: web #906, mobil #907 (taslak, 2 Kasım treni). **Yapılmadı (bilinçli):** `handle_new_user`'da sessiz sonek — kullanıcının seçtiği adı sessizce değiştirirdi. Açık: neden doğrulanmadı; hata yeniden gelirse Postgres logu (`unique_violation` mı, `check` mi, engelli ad mı) okunmalı. Kök neden başka çıkarsa bu madde güncellenir.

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
`docs/decisions/roadmap-arsiv.md` → *"19. `anon` için sınırsız telemetri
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

`1.1.0 (665)` Play production gönderimi #19 ile 24 Eylül 2026'da yayına
girdi (künye: `mobile/docs/surumler.md` → "1.1.0 (665)"). Bölümün tamamı
(0.A sayacı başlatan minimum · 0.B 14 gün işlerken paralelde · 0.C Console
formları · 0.D vitrin varlıkları) başlıkları değişmeden arşivde:
`docs/decisions/roadmap-arsiv.md`. İşletim kaynağı
`marketing/play-store/console-formlari.md`.

## 5. k-lig puan grafiği — **İSTEĞE BAĞLI**

**Model: Sonnet 5, efor `medium`.** Spesifikasyon kök `CLAUDE.md`'de eksiksiz
yazılı (seri nasıl kurulur, hangi oyunlar atlanır, hangi etiketler). Takılırsa
Opus 5'e yükselt.

**Ertelemenin maliyeti SIFIR** — `games.created_at` durduğu sürece seri her
zaman geriye dönük kurulabilir. Bugün 15 kullanıcının yalnızca 4'ünde dolu
bir grafik çıkıyor ve `league_rewards`'ta toplam 6 satır var, yani etiketler
neredeyse boş. Ironman 100 puanı geçtiğinde anlam kazanmaya başlar.

**Değişmez:** son nokta `player_stats_overall.total_score` ile BİREBİR
eşleşmeli (14 Ağustos'ta canlıda 15/15 kullanıcıda doğrulandı). Web + port
AYNI PR'da.

---

## 14. Uzun modal listeleri tembel inşa edilsin — **İZLEME, eşiğe bağlı**

27 Ağustos 2026, kullanıcı sordu: *"Arkadaşlar ara&ekle lazy yükleniyor
değil mi?"* İki ayrı "lazy" var ve cevap ikisinde farklı:

- **Veri yüklemesi: EVET, lazy.** 20'şerlik sayfalar
  (`kAllUsersPageSize` → `list_users_for_friend(offset, limit)`), gövdenin
  sonuna 80 px kala sonraki sayfa isteniyor; liste kaydırılamayacak kadar
  kısaysa `_autoLoadIfNotScrollable` elle tetikliyor. Bu değişmedi.
- **Widget inşası: HAYIR, artık değil.** Aynı gün kaydırma hatası
  düzeltilirken (Parça 146) iç içe `ListView` kaldırıldı ve yerine düz bir
  `Column` kondu — yani yüklenmiş TÜM satırlar inşa ediliyor. Tembelliğin
  kaybı o kararın bilinçli ama İKİNCİL bir bedeliydi; amaç iç içe
  kaydırılabiliri kaldırmaktı (Flutter zincirlemiyor, listenin alt 128 px'i
  erişilemiyordu).

**Bugün bedeli YOK ve sayı bu:** canlıda 47 profil var, yani en fazla ~46
satır. Ayrıca aynı modaldeki öteki iki sekme ("Arkadaşlarım", "İstekler")
BAŞTAN BERİ düz `Column`, ve web de tüm satırları DOM'a basıyor
(sanallaştırma yok) — yani parite de bozulmadı.

**Karar tetikleyicisi:** üye sayısı ~300'ü geçtiğinde, ya da liste gözle
görülür yavaşladığında. Muhtemelen ondan ÖNCE bir tasarım sorunu gelir
("kullanıcı 15 sayfa kaydırıyor") — o zaman doğru cevap sanallaştırma değil
arama/filtre olabilir; ikisini birlikte değerlendir.

⚠ **Çözüm iç içe `ListView`'a DÖNMEK DEĞİL** — düzeltilen hata aynen geri
gelir (bkz. `mobile/CLAUDE.md` → "`KModal`'ın gövdesi ZATEN
kaydırılabilir"). Doğru yol `KModal`'ın gövdesini `SingleChildScrollView`
yerine `CustomScrollView` + `SliverList` yapmak: kaydırılabilir yine TEK
kalır (zincirleme sorunu doğmaz) ama satırlar tembel inşa edilir.
`KModal`'a `bodyController`'ın yanına bir `slivers` yolu eklenir.

**Etki alanı geniş:** `KModal`'ı 15 modal kullanıyor, yani bu değişiklik
hepsine dokunur — küçük bir iş değil, kendi test turunu ister. Aynı
gerekçeyle 27 Ağustos'ta Sürüm A'ya alınmadı.

---

> **2 Ekim 2026:** `tutorial_events` `anon_id` yazımı 1.1.2 (831) ile iki mağazada SAHADA. Madde AÇIK kalıyor: cihaz paydasına dönüş kararı sahadaki pay ölçülünce.

## 30. Port anonim cihaz damgası (`anon_id`) — **KISMEN: `game_starts`/`game_finishes`/`guest_visits` ✅ (#601) · `tutorial_events` AÇIK** (15 Eylül 2026)

🚆 **Durum (26 Eylül 2026): son halka TRENDE** — `tutorial_events` da
`anon_id` yazıyor (`SupabaseGamesGateway._damga()`, taslak PR, #35 ile
birlikte; Parça 217). Cihaz paydasına dönüş BİLEREK ertelendi, karar
1.1.2'nin sahadaki payı ölçülünce (`docs/decisions/admin-panel.md` →
"Tanıtım Turu kartı" → Güncelleme). Sahaya inince madde arşive.

⚠ **Durum (25 Eylül 2026):** #601 `main`'e girdi — port artık cihaz kodunu
(`FlagsStore.anonId()`, uygulama dizini; Keychain DEĞİL) `game_starts`,
misafir `game_finishes` ve `guest_visits`e yazıyor (sahaya bir sonraki
paketle iner). **`tutorial_events` hâlâ `'anon_id': null`**
(`games_api.dart`) — Tanıtım Turu kartının cihaz paydası için kalan tek
halka. `_damga()` hazır; gizlilik metninin (5) maddesi tanıtım turunu zaten
sayıyor, yani yeni bir veri durumu açmıyor.

Kullanıcı admin panelindeki Tanıtım Turu kartına bakıp sordu: *"Sanki
sadece parantez içindeki rakamlar artıyor"*. Doğruydu ve sebebi tek satır:
port `anon_id` YAZMIYOR (`mobile/app/lib/src/data/games_api.dart` →
`tutorial_events` ve `game_starts` insert'lerinde `'anon_id': null`).
`count(distinct anon_id)` NULL saymaz, yani BENZERSİZ CİHAZ sayan her
sütun yalnızca web'i görüyor. Canlıdan ölçüldü (son 30 gün):

| Tablo | Uygulamadan gelen satır (`anon_id` NULL) | Web |
|---|---|---|
| `tutorial_events` | 24 (hepsi iOS) | 7 |
| `game_starts` | **618** (`android` 587 · `ios` 16 · `app-web` 15) | 993 |

**Yarısı 15 Eylül'de kapatıldı (web tarafı):** Tanıtım Turu kartının oranı
CİHAZ paydasından ADET paydasına çevrildi — kart %85 yerine %50 yazıyordu.
Ayrıntı: `docs/decisions/admin-panel.md` → "Tanıtım Turu kartı". Bu bir
yama; ölçümün kendisi hâlâ eksik.

**Kalan iş (port):** web'in `src/utils/visitTracking.ts` damgasının ikizi —
cihazda saklanan rastgele bir uuid üretilip `tutorial_events` ve
`game_starts` satırlarına yazılsın.

- **Gizlilik kapsamı ZATEN var:** `PrivacyModal` bölüm 6 anonim cihaz kodunu
  tarif ediyor (*"hesabınızla ASLA eşleştirilmez"*), yani yeni bir veri
  TÜRÜ değil — web'de var olanın portta da yazılması. ⚠ `user_id` ile aynı
  satıra KOYMA; tabloların ikisinde de böyle bir kolon yok ve olmayacak.
- **Nerede saklanacağı bir karar:** uygulama silinip yeniden kurulunca
  sıfırlanan bir yer (uygulama dizini) mi, yoksa kalıcı (Keychain) mi?
  Web'de `localStorage`, yani "tarayıcı verisi silinene kadar" — porta en
  yakın karşılığı uygulama dizinidir. Keychain iOS'ta kurulumlar arası
  YAŞAR ve bu, gizlilik metninin vaat ettiğinden daha kalıcı bir kimlik
  üretir; bilerek seçilmediyse ALMA.
- ⚠ **`mobile/app/**` değiştirir → merge mobil derlemeyi TETİKLER**
  (`mobile-latest` ezilir, TestFlight'a build gider). Sürüm dondurması
  bitmeden başlama.
- **Kapandığında geri alınacak yama:** Tanıtım Turu kartının oranı cihaz
  paydasına dönebilir (adet paydası, aynı cihazda iki kez açıp bir kez
  bitireni oranı düşürerek cezalandırıyor). Dönülürse
  `docs/decisions/admin-panel.md`, `docs/decisions/onboarding.md` ve
  `docs/testing-admin.md`'deki üç not birlikte güncellenmeli.

**Saha kanıtı (20 Eylül 2026) — eksiklik bir vakada ISPATLANDI.** Bir
oyuncunun "misafir oynadı → üye olmayı denedi" hunisi elle, zaman damgası
eşleştirerek kurulmak zorunda kaldı: iOS'ta 01:02 `tutorial start`
(`src=auto`, yani sıfırdan kurulum) · 01:05 `game_starts`
(`is_guest=true`) · 01:24 ve 01:27 iki kayıt denemesi. Dört satırı bağlayan
tek şey ZAMANDI — `anon_id` dördünde de NULL olduğu için sorgu kurulamadı,
çıkarım elle yapıldı ve KANIT değil KARİNE. Vakanın tamamı #32'de.

---

## 32. E-posta onayı bir kullanıcı kaybı kapısı — **AÇIK, iki saha vakası** (20 Eylül 2026)

Kullanıcı: *"İnsanlar burada bounce ediyor, bu işi bir daha düşünmek
lazım."*

**İki vaka, ikisi de aynı gün konuşuldu:**

1. Kullanıcının bir arkadaşı kaydolup onay beklemede kalmış; şahsen
   hatırlatılınca *"Aa onay mı gerekiyordu"* demiş. Yani mail kutuya DÜŞTÜ,
   kişi ne yapması gerektiğini bilmedi.
2. 20 Eylül gecesi bir oyuncu (iOS, `1.1.0`) üç dakika arayla **İKİ** hesap
   açtı, ikisi de onaysız kaldı. İkincisinin adresi `…@icloid.com` —
   `icloud.com`un yazım hatası, yani o hesaba onay maili de 20. saatteki
   hatırlatma da **hiç ulaşmayacak**, hesap 48. saatte sessizce silinecek.
   Zaman çizgisi: 01:02 `tutorial start` (`src=auto`, sıfırdan kurulum) ·
   01:05 misafir oyun · 01:24 ve 01:27 iki kayıt · 02:19 yine misafir oyun.
   **Kişi uygulamayı bırakmadı, HESABI bırakamadı.**

**30 Ekim 2026 — repo dışı müdahale (Supabase SQL Editor, elle):** bir üyenin
iki onaysız kaydı (`smart95`, `smart95.`) silindi; onaylı `Samrt95` hesabı yerinde.
Elle silme geçici bir çare; yapısal çözüm bu maddenin açık kısmı.

### Ölçüm — ve ölçümün kör noktası

| | |
|---|---|
| Toplam hesap (28 Haziran 2026'dan beri) | 64 |
| Onaylamış | 62 — **60'ı ilk 5 DAKİKA içinde** |
| 1 saatten sonra onaylamış | 1 |
| Şu an onaysız | 2 (yukarıdaki vaka) |

İlk satırın dersi: onay ya **hemen** oluyor ya hiç. "Sonra hallederim" diye
bir davranış YOK; pencere dakikalarla ölçülüyor. Metni büyütmek bu yüzden
tek başına yetmiyor — kullanıcı o dakikaların içinde kayboluyor.

⚠ **Gerçek kayıp oranı BİLİNMİYOR ve bugünkü şemayla BİLİNEMEZ:**
`sweep-unconfirmed-accounts` 48. saatte hesabı SİLİYOR, yani "kaydoldu, hiç
onaylamadı" nüfusu kanıtıyla birlikte yok oluyor. 64 sayısı hayatta
kalanlar; ölenler hiçbir yerde sayılmıyor. **Hiçbir alternatifin işe
yarayıp yaramadığı, A yapılmadan ölçülemez.**

### Bugün ne var

Web'de kalın+BÜYÜK uyarı (#561, canlıda) · portta hâlâ eski sessiz satır
(#562, dondurulmuş PR) · 20. saatte tek seferlik hatırlatma · 48. saatte
silme. İlk ikisi METİN: vaka 1 metnin yetmediğini gösteriyor (kişi maili
gördü, yine de bilmedi), vaka 2 ise metnin hiç okunamadığı bir yol.

### Alternatifler

| # | Ne | Kazanç | Bedel / risk |
|---|---|---|---|
| **A** | **Ölçümü aç** — `sweep` silmeden ÖNCE anonim bir sayaç satırı yazsın (kayıt anı, platform, hatırlatma gitti mi) | Kayıp oranı nihayet SAYIYLA bilinir; sonraki her kararın öncesi/sonrası olur | Küçük migration + Edge; `mobile/` DIŞI → **dondurmayı beklemeden bugün yapılabilir** |
| **B** | **Yazım hatası denetimi** — `icloid→icloud`, `gmial→gmail`, `hotmial→hotmail`…; "Bunu mu demek istediniz?" tek dokunuşla düzeltme | Vaka 2'yi tamamen keser; sessiz bounce sınıfını kapatır | Saf istemci, sunucu DEĞİŞMEZ. Web + port ikizi |
| **C** | **Kayıt sonrası "bekleme odası"** — pencere kapanıp kullanıcıyı yalnız bırakmasın: adresi EKRANDA göster + "Maili aç" + "Yanlış adres mi? Değiştir" + "Tekrar gönder" (60 sn sayaç) + spam uyarısı | Vaka 1'in tam ilacı: ne yapılacağı, kullanıcı kapatana kadar ekranda DURUR. Adres ekranda olduğu için vaka 2'yi de yakalar | Orta: akış değişikliği, web + port |
| **D** | **Link yerine 6 haneli KOD** (Supabase email OTP) | En büyük kazanç: kullanıcı UYGULAMADAN ÇIKMIYOR. Mobilde link→tarayıcı→uygulama dönüşü zaten kırılgan (#562'nin ikinci hatası tam buydu). Kod gelmezse kişi hâlâ orada ve adresi düzeltebilir | Kayıt akışının yeniden yazımı (web + port) + Supabase şablonuna `{{ .Token }}`. **Doğrulama KORUNUR** |
| **E** | **Onaysız direkt üyelik** (`Confirm email` KAPALI) — kullanıcının önerisi | Kapı tamamen kalkar, bu kayıp sıfırlanır | ⚠ Aşağıda ayrı |
| **F** | **Yumuşak onay** — hesap hemen açılır, ama onaylanana kadar **hiçbir bildirim maili gönderilmez** ve uygulamada küçük kalıcı bir "E-postanı doğrula" şeridi durur | E'nin kazancını verir, E'nin en pahalı riskini (bounce) ALMAZ | Mail gönderen HER yola bir kapı; `sweep` yeniden yazılır (artık silme yok) |
| **G** | **#17 Google ile giriş** (zaten ertelenmiş) | Onay adımını tamamen atlar — Google adresi doğrulanmış verir | Ayrı ve büyük iş; bu vaka onun ÖNCELİĞİNİ yükseltiyor |

### E'nin (onaysız direkt üyelik) bedeli — seçilecekse BİLEREK seçilsin

- **Yanlış adres = kurtarılamayan hesap.** Parola sıfırlama tek kanal;
  `icloid.com` yazan kişi cihaz değiştirdiğinde hesabını SONSUZA DEK
  kaybeder. Bugün o hesap 48 saatte siliniyor ve kişi yeniden kaydolabiliyor
  — yani bugünkü "sertlik" aynı zamanda bir emniyet kemeri.
- **Bounce itibarı.** Proje çok mail atıyor (sıra bildirimi, arkadaşlık,
  süre uyarısı, k-lig). Doğrulanmamış adreslere gönderim Brevo'da sert
  bounce üretir ve bu **GERÇEK adreslere teslimatı da bozar** — teslimat bu
  projede bir kez zaten kırıldı (`docs/decisions/supabase-ops.md`).
  **F bu riski kapatıyor, saf E kapatmıyor.**
- **Başkasının adresiyle kayıt** mümkün hale gelir: lider tablosunda görünen
  bir takma ad + o adrese giden bildirimler.
- **`sweep-unconfirmed-accounts` anlamını yitirir** — takma ad ve e-posta
  serbest bırakma mekanizması baştan tasarlanmalı.

### Öneri (sıra)

1. **A + B önce.** İkisi de ucuz ve geri alınabilir; A olmadan sonraki
   adımların işe yarayıp yaramadığı ölçülemez. A tamamen `mobile/` dışında,
   yani **dondurma sürerken bile yapılabilir**; B'nin port ikizi dondurma
   sonrasına kalır.
2. **Sonra C** — akışın omurgasını değiştirmeden en çok kazandıran adım.
3. **D ya da F bir SEÇİM, ikisi birden gerekmiyor:** doğrulamayı KORUMAK
   istiyorsan D, kapıyı KALDIRMAK istiyorsan F. Saf E (F'siz) önerilmiyor —
   yukarıdaki bounce zinciri yüzünden.
4. **G** kendi sırasında; bu madde onun gerekçesine bir satır ekliyor.

### Dondurma uyumluluğu — `mobile/` dosyası ≠ sahadaki davranış

⚠ **"Mobile dokunuyor mu" sorusunun İKİ ayrı cevabı var** (20 Eylül 2026,
kullanıcı sordu ve ilk cevap eksikti):

1. `mobile/` altında **dosya** değiştirmek → merge `mobile-build.yml`'i
   tetikler (`mobile-latest` ezilir, TestFlight'a build gider).
2. Sahadaki paketin **DAVRANIŞINI** değiştirmek → tek satır mobil kod
   değişmeden de olur, çünkü **Supabase Auth ayarları anında canlıdır**
   (bkz. "Deploy Doğrulaması", üçüncü satırın tersine tuzağı).

| | `mobile/` dosyası | Sahadaki paketi etkiler | Dondurma sırasında |
|---|---|---|---|
| **A** ölçüm | yok (migration + Edge) | hayır | ✅ serbest |
| **B** yazım hatası denetimi | **web yarısı yok** | hayır | ✅ web yarısı serbest |
| **C** bekleme odası | **web yarısı yok** | hayır | ✅ web yarısı serbest |
| **D** 6 haneli kod | web yarısı yok; şablon ORTAK | 🟡 kuruluşa bağlı | 🟡 koşullu |
| **E** onaysız üyelik | **yok** | ⛔ **EVET, anında** | ⛔ |
| **F** yumuşak onay | **yok** | ⛔ **EVET, anında** | ⛔ |
| **G** Google girişi | var (SDK) | — | ⛔ |

⚠ **Ters sürpriz: E ve F `mobile/` altında HİÇBİR dosyaya dokunmuyor ama en
riskli olanlar.** `Confirm email` anahtarı global; kapatıldığı anda App
Store'daki `1.1.0` paketi de etkilenir ve o paket buna hazır DEĞİL:
`signUp` artık oturum döndürür (kullanıcı anında girmiş olur), ama sahadaki
uygulama ekrana hâlâ *"Hesap oluşturuldu. E-postanı doğrulayıp giriş yap."*
yazar **ve pencere kendini kapatmaz — çünkü onu kapatan düzeltme #562'de,
yani hâlâ dondurulmuş.** Sonuç: giriş yapmış kullanıcı, "e-postanı doğrula"
diyen açık bir pencereye bakar. **E/F, #562 SAHAYA İNMEDEN açılmaz.**

⚠ **D'nin koşulu daha yumuşak:** Supabase şablonu `{{ .ConfirmationURL }}`
ile `{{ .Token }}`'ı BİRLİKTE taşıyabilir. Şablona kod eklenirse link
çalışmaya devam eder → sahadaki paket eski yolundan (link) gider, web yeni
kod kutusunu kullanır; kademeli ve geriye uyumlu. **Şablondan link
KALDIRILIRSA sahadaki paketin onay yolu kopar.**

### Karar: ERTELENDİ (20 Eylül 2026)

Kullanıcı: *"Şu anda mobilde 7 update var. Bu zaten oldukça fazla. Roadmap'e
yaz, daha sonra bakalım."* — yani A/B/C dondurma sırasında teknik olarak
mümkün olsa da **açılmıyor**: bekleyen yedi port PR'ı (#547, #554, #557,
#562, #565, #576, #579) zaten bir merge turu ve bir sürüm borcu demek,
üstüne yeni bir akış işi eklemek kuyruğu uzatır. **Tetikleyici:** yedi PR'ın
merge turu kapanıp sürüm sahaya indikten sonra bu madde yeniden açılır ve
sıra A → B → C olarak yürür. O turun ölçülmüş merge SIRASI yukarıda:
"Dondurulmuş port PR'ları — merge turu SIRASI".

⚠ **Hepsi kayıt akışına dokunuyor** → `TESTING.md` ve `mobile/TESTING.md`'nin
kayıt onayı maddeleri aynı PR'da güncellenir. ⚠ **C/D/F portu değiştirir →
merge mobil derlemeyi TETİKLER** (`mobile-latest` ezilir, TestFlight'a build
gider); sürüm dondurması bitmeden başlama.

---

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

**Hedef (kullanıcı, 11 Eki 2026):** *"seneye bu gün 1200 MAU"* ve buna göre en etkili
kampanyayı bulmak.

**Tanım (kullanıcı onayı, 11 Eki):** MAU = son 28 günde `game_starts`ta en az bir
yerel oyun başlatan benzersiz `anon_id`. ⚠ Projede bilerek "MAU" yok
(`docs/decisions/admin-panel.md` → "Bu bilerek MAU DEĞİL"); bu tanım yalnızca bu
hedef içindir. Eksiği: yalnızca-Canlı oynayan girişli oyuncu sayılmaz. Alternatifler
ölçüldü: `device_visits` 28 gün **2.283** (karşılamada çıkıp gidenleri de sayar, şişkin);
Play Console "aylık aktif" **20** (30 Eyl).

**Başlangıç (11 Eki 2026, canlı SQL):** 28 gün **317** (önceki 28 gün 194, +%63 —
28 Eyl'deki Meta kampanyasının etkisi) · 7 gün 126 · üye 101 (28 günde +49).
Hedef 317 → 1.200 = ×3,8 → yaklaşık **ayda %12** büyüme, 12 ay boyunca.

**Kaynağa göre kalite (28 gün, `game_starts.utm_source`):** `app` 220 oyuncu, %15 geri
dönen, kişi başı 4,0 oyun · `direkt` 23, %39, 16 · `arkadas` 5, %60, 3,4 ·
`meta-karusel` 23, **%0**, 1,1 · `instagram` 21, %10, 2,6 · `li-profil` 17, %0, 1,1 ·
`meta-h1/h2/h3` toplam 5 oyuncu. ⚠ Küçük örneklem (`arkadas` 5, `direkt` 23) — yön
gösterir, kanıt değil. ⚠ **Atıf kopuk:** reklamdan mağazaya gidip kuranlar kurulumdan
sonra `app` olarak görünür; reklamın gerçek getirisi bu tablodan OKUNAMAZ.

**Sonuç / sıra:** cold trafik oyuncuya dönse bile geri dönüş %0-15; geri dönenler
direkt girenler ve arkadaşla gelenler. En etkili kampanya = önce geri dönüş + arkadaş
daveti, ücretli trafik ikinci.
1. **Atıf:** ilk kurulum kaynağını uygulamaya taşı (Play Install Referrer zaten var,
   #40; iOS tarafı `pt`/`ct` + ASC 5-kurulum eşiği yüzünden zayıf) — `game_starts`
   `utm_source`u kurulum kaynağıyla dolsun.
2. **Geri dönüş:** arkadaş daveti ve bildirimle ikinci oyuna dönüş.
3. **Ücretli trafik** ancak 1-2'nin ölçümü çalışınca ölçeklenir; karar ölçütü
   "mağaza oturumu başı maliyet" yerine **geri dönen oyuncu başı maliyet**.

**Tasarım notları (11 Eki):** #46-1 (atıf) → `docs/decisions/funnel-v2.md` → "#46-1 tasarım notu"; #45-A (Tekrar Oyna) → `docs/decisions/random-opponent.md` §20. İkisi 19 Ekim (1.1.4) treni, kod henüz YOK, kullanıcı kararı bekleyen sorular notlarda. ⚠ **13 Ekim 2026 (kullanıcı kararı):** Takım Ligi (#44) kaydırılırken bu ikisi sorulup **19 Ekim'de KALDI** (#45-A: Rastgele'nin düzeltmesi, oyuncuya yeni kavram öğretmiyor; #46-1: oyuncuya görünmez). **Güncel durum (13 Ekim akşamı):** **#45-A: S1 ve S2 KAPANDI** (S1: engellediğin rakiple oyun kurulmaz, önce engeli kaldırırsın; S2: arkadaş olmayan rakibin koltuğu rastgele/açık koltuğa döner, arkadaşlar davetli kalır, YZ yalnızca eski oyunda varsa son koltukta — kararlar `random-opponent.md` §20) → **web YAZILDI (#858, merge bekliyor), port taslak PR'da (#859, Parça 243) → 19 Ekim kesimine GİRİYOR.** **#46-1: KOD YAZILDI, taslak PR (Parça 244, 19 Ekim treni) — `stampInstallSource`;** iki açık soru KAPANDI (13 Ekim 2026: yarış → açılışta başlat, beklemeden damgala; eski cihazlar → damga için bir kez oku, `land` kanalına dokunmadan; `funnel-v2.md` → "#46-1 tasarım notu"), kod hâlâ YOK** → ~1 günlük iş, kesime YETİŞMEYEBİLİR; yetişmezse bir sonraki trene kayar, kullanıcıya sorulmadan başka karar alınmaz. **Açık:** 1-3 için ayrı maddeler/PR'lar henüz AÇILMADI; Meta teaser Aşama 1 kararı
(`marketing/meta-reklam/kampanya-teaser-ekim-2026.md`) bu ölçütle yeniden bakılacak.

## 45. Rastgele Oyuncu — açık ilanla yabancıyla 2/4 kişilik oyun — **SUNUCU CANLIDA · WEB (#804) + PORT (#805) YAZILDI, taslak PR'da · 12 Ekim treni, İKİSİ BİRLİKTE MERGE** (3-4 Ekim 2026)
## 45. Rastgele Oyuncu — açık ilanla yabancıyla 2/4 kişilik oyun — **SUNUCU CANLIDA · WEB YAZILDI (PR'da, test bekliyor) · PORT YAZILDI (taslak PR, cihaz testi bekliyor) · hedef 12 Ekim treni** (3 Ekim 2026)

Kullanıcı (3 Ekim): arkadaş listesinin tepesine "?" avatarlı **Rastgele Oyuncu**;
ilan Devam Edenler'in üstünde **3 kutu yan yana, yatay kayan şeritte** kabul
edilir, kabul edilen oyun "Bekliyor" ile Devam Edenler'e girer. Motora dokunmaz.
Kayıt, kararlar (A-F kapandı) ve öneriler: `docs/decisions/random-opponent.md`. Kullanıcı: 12 Ekim trenine alınabilirse alınsın (port yetişmezse 19 Ekim);
Takım Ligi (#44) ile aynı `online_games.listing` altyapısı.
⚠ **4 Ekim (kullanıcı): web (#804) ve port (#805) AYNI GÜN merge edilir** (iki taraflı pazar yeri; web tek başına işe yaramaz) — `random-opponent.md` §19.

## 44. Takım Ligi — 2'şer kişilik takım oyunu — **TASARIM ONAYLANDI · PARKTA · İLERİKİ SÜRÜMLERE KAYDIRILDI (13 Ekim 2026; eski hedef: 19 Ekim treni)**

⚠ **13 Ekim 2026 (kullanıcı kararı):** *"Bence takım ligi olayını ileriki sürümlere kaydıralım. Daha yeni rastgele başladı. İnsanlar önce onu özümsesin, sonra yeni bir şey gelsin. Arka arkaya kafalar karışabilir."* **Gerekçe ürün sırası, teknik değil:** Rastgele Oyuncu (#45) yeni yayında, oyuncular onu özümsemeden ikinci bir yeni oyun türü getirilmesin. **Yeni hedef sürüm YOK** — Rastgele'nin kullanımı (günlük ilan/farklı kurucu, bkz. #45 ölçümü) oturunca kullanıcı yeniden karar verir. 19 Ekim (1.1.4) kesimine Takım Ligi kodu GİRMEZ; aşağıdaki "19 Ekim" ve "12 Ekim kesiminden sonra" ifadeleri TARİHÇEDİR. Tasarım (`docs/decisions/team-league.md`) olduğu gibi geçerli. `listing` altyapısı Rastgele ile paylaşıldığından ön koşul zaten canlıda.


Kullanıcı (3 Ekim): *"Bence bu ok. Bunu 19 Ekim trenine düşünüyorum. Şimdilik
roadmap'e park edelim, kodlama vb. işleri 12 treninden sonra yaparız."*
**Kodlama 12 Ekim kesiminden SONRA başlar**; o güne kadar yalnızca tasarım. Daha önemli bir iş çıkarsa bu madde kayar (kullanıcı, 3 Ekim).

- **Ne:** 4'lü Canlı oyunda 2'şer kişilik takımlar (üçüncü oyun türü: Yeni
  Canlı Oyun → 2 · 4 · Takım), herkese açık ilanla rakip bulma, k-lig'de
  üçüncü alt lig (takım puanı, eşitlikte takım OHP'si). Galibiyet takıma +2,
  kazanan iki oyuncuya da +2.
- **Kayıt:** `docs/decisions/team-league.md` (16 revizyon, kurallar, akışlar,
  sunucu/istemci etkisi, Faz 0-5). **Görsel taslak** (akışlar + ekranlar):
  https://claude.ai/artifact/GQcCRXeb8xmAfrEWQLXXed (özel bağlantı).
  **Tıklanabilir prototip** (sahte veri, kod değil; takım kur, oyun aç, kabul
  et, takımsız yol): https://claude.ai/artifact/2NGiuSvkcduFJkdQLVtXGd
- **Revizyon 17 (4 Ekim 2026, kullanıcı):** bir üyenin teslimi (48 saat dahil) TÜM TAKIMI teslim yapar, oyun hemen biter (4 kişide de); teslim olan takımın iki oyuncusu −2, takım −2; kazanan iki oyuncu +2, takım +2. Ayrıntı: `team-league.md` §3, §8, "Revizyon 17".
- **Kullanıcı kararları (3 Ekim 2026, kapandı):** S12 eski sürüm: sunucu
  takım oyununda eski hamle çağrısını reddeder, mesaj *"Telefonunuz takım
  oyununu desteklemiyor"* · S13 takımın vergi payı iki ortağa yarı yarıya yazılır
  (tek puan düşük koltuğa; oyun içinde yalnızca takım toplamı görünür) · S14 beraberlik = 2 kişilik oyundaki gibi (iki taraf 1., herkes +2) · S15 ortak
  bölge motor değişikliği KABUL, *"mevcut çalışan sistemin bozulmaması çok
  önemli"* (regresyon güvencesi `team-league.md` §3) · S16 istatistik: takım
  oyunu `player_count=2`, 2 kişilik istatistiğe yazılır, Skor Kartı altında
  *"Takım oyun istatistikleri dahildir."* · S19 takım başına en çok 3 devam
  eden oyun.
S17 takım kutusuna dokununca şimdilik hiçbir şey açılmaz.
- **S4/S5 KAPANDI (kullanıcı onayı, 3 Ekim 2026):** ilan 7 gün, takım başına
  1 BEKLEYEN ilan, kullanıcı başına 5 takım. Tasarımda açık karar kalmadı.
- **Sıra:** Faz 0 motor (ortak bölge, golden/SQL kapıları) → 1 takım kur →
  2 açık ilan + kabul → 3 oyun içi/geçmiş/bitiş → 4 Takım Ligi sıralaması →
  5 port ikizi + Koşullar/Gizlilik + TESTING. Web+sunucu bayrak arkasında
  önce, açılış port ile birlikte.
- **Pilot ölçümü (3 Ekim 2026, canlı veritabanından, yalnızca toplamlar):**
  son 30 günde **Canlı oyun oynayan 26 oyuncu** (toplam 222 satır; son 7
  günde 20 oyuncu / 77 satır). Platform kanıtı = `games.platform` ∪
  `game_finishes.platform` ∪ `push_tokens` (60 gün). **11 yalnız uygulama ·
  11 hem uygulama hem web · 3 yalnız web · 1 kanıtsız.** En çok Canlı
  oynayan ilk 10: 4 · 3 · 3 · 0. Yani **web'e bağlı Canlı oyuncu ≈ 3**
  (yalnız web), 14 kişi web'i de kullanıyor ama çoğu uygulama kullanıcısı.
  **Sonuç: web'de kamuya açık pilot olmaz** (takım oyunu için en az 4 kişi
  gerekir, yalnız-web 3 kişi). Gerçekçi pilot: kullanıcının test hesapları
  (T1, T2, Ironman, AlpTEST…) ve elle seçilen birkaç kişi, sunucu bayrağı
  arkasında; ya da 19 Ekim trenine kadar bayraklı kapalı deneme.
  ⚠ Sınır: Canlı oyun satırlarını SUNUCU yazar, `games.platform` orada hep
  boş; bu yüzden "hem uygulama hem web" olan 11 kişinin Canlı'yı HANGİ
  yüzeyde oynadığı bu veriyle görünmez. Eski mağaza sürümleri (1.1.0) platform
  damgası yazmıyor, o kişiler yalnızca push tokenı ile tanındı.

---

## 43. Passkey ile giriş (WebAuthn) — **WEB KODU PR'da · PORT sonraya** (2 Ekim 2026)

Kullanıcı Supabase Dashboard → Authentication → **Passkeys (BETA)** ekranını
gösterip sordu: *"Bunu açarsak direkt açılıyor mu? … Şifre girmesine vb gerek
kalmaz."* Cevap: **anahtar yalnızca sunucuyu açar**, istemcide passkey kodu
yoktu. Kullanıcı: *"Web için planı çıkar, anahtarı açıyorum. Port tarafını
roadmap'e ekle sonrası için."*

**Beklenti:** passkey kaydın YERİNE geçmez — ilk hesap yine e-postayla açılır
(e-posta onayı dahil), passkey sonradan eklenir ve sonraki girişleri şifresiz
yapar. Şifre yedek olarak kalır (yeni cihaz / passkey kaybı).

### Web planı (tek PR, `main`'e hemen)

**SDK hazır, yükseltme gerekmez:** `@supabase/auth-js` 2.108.2'de
`auth.registerPasskey()`, `auth.signInWithPasskey()` ve `auth.passkey.list/
update/delete` var; ama `createClient(..., { auth: { experimental: { passkey:
true } } })` bayrağı olmadan hepsi hata fırlatıyor (`src/lib/supabase.ts`).

1. **Ön koşul (kullanıcı, Dashboard):** Passkeys anahtarı açık + Relying
   Party ID `kelimeki.com`, izinli origin `https://kelimeki.com` (ekran açılınca
   bu alanlar çıkıyorsa; ekran görüntüsüyle teyit). ⚠ RP ID `kelimeki.com`
   olursa Vercel önizleme adresleri (`*.vercel.app`) passkey'i KULLANAMAZ —
   test yalnızca canlıda (kelimeki.com) yapılabilir.
2. **İstemci bayrağı** (`src/lib/supabase.ts`): `experimental.passkey: true`.
3. **`src/lib/api.ts` sarmalayıcıları:** `registerPasskey`, `signInWithPasskey`,
   `listPasskeys`, `deletePasskey` — hata metinleri `friendlyAuthMessage`/
   `friendlyErrorMessage`ten geçer; kullanıcının iptal ettiği tören
   (`NotAllowedError`) hata DEĞİL, sessiz dönüş.
4. **Hesap Ayarları → "Passkey'ler" bölümü** (formun altında, hesap silmenin
   üstünde): kayıtlı passkey listesi (ad · eklenme tarihi · Sil), "Passkey
   ekle" düğmesi. Tarayıcı WebAuthn desteklemiyorsa
   (`window.PublicKeyCredential` yok) bölüm hiç çizilmez.
5. **Giriş penceresi:** "Passkey ile giriş" düğmesi (e-posta/şifrenin
   altında, ikincil). Kayıt modunda YOK. Başarıda giriş yolu aynı:
   `journeyStep('login')` + `refreshProfile()` + kapanış.
6. **Ölçüm:** huni/telemetriye yeni olay EKLENMEZ ilk turda; Supabase Auth
   loglarından sayılır. Gerekirse sonra.
7. **Hukuki metin:** Gizlilik "Toplanan Veriler"e *"Passkey kullanırsanız
   cihazınızın açık anahtarı (biyometrik veriniz cihazınızdan çıkmaz)"*
   satırı. ⚠ Tarih değişirse `legal_text_test.dart` web↔port tarih eşliği
   ister → metin değişikliği **port PR'ıyla birlikte** gider (kayıt formu
   #779'daki desen) ya da port metni de aynı PR'da güncellenir ve PR trene
   biner. Karar web PR'ı açılırken.
8. **Belgeler:** `docs/decisions/components-account.md` (AuthModal +
   AccountSettingsModal notu), `TESTING.md` (elle: Safari/iCloud Keychain,
   Chrome/Google Password Manager, Android Chrome; ekle → çıkış → passkey ile
   giriş → sil), `supabase-ops.md` → "Auth ayarları" tablosuna Passkeys satırı.

**Doğrulanamayan:** WebAuthn töreni bu ortamda koşulamaz (gerçek doğrulayıcı
gerekir) — `npm run lint` + bileşen render + elle `TESTING.md` maddesi.

### Port yarısı — SONRAYA (kullanıcı kararı)

Web sahada denendikten sonra ayrı bir trene. Gereken: Flutter passkey paketi
(Android Credential Manager · iOS AuthenticationServices), iOS Associated
Domains `webcredentials:kelimeki.com` + `apple-app-site-association`'a
`webcredentials` bloğu, Android `assetlinks.json`'a
`delegate_permission/common.get_login_creds`. `supabase_flutter`'ın passkey
API'si o gün kontrol edilmeli (bugün `passkeys_platform_interface` yalnızca
geçişli bağımlılık olarak `pubspec.lock`ta).

## 17. Google ile giriş/kayıt — **ERTELENDİ** (2 Eylül 2026) · Play Store'a girdikten SONRA

Kullanıcı sordu: *"Google ve Apple signup/signin özelliği eklemek zor mu?
Belki şimdilik sadece Google ile başlanabilir"* ve *"test sürecinde yapmak
mantıklı mı?"*. Cevap: Google tek başına makul, **ama sıraya girdi.**

### Neden ertelendi — kullanıcı kararı, 2 Eylül 2026

> *"Google signin olayını erteledik çünkü bu dönemde bu işi yapmanın
> acelesi yok. Çalışan düzene çomak sokmak olur boşuna. O nedenle önce
> Play Store'a girelim, sonra yaparız dedik. O kadar."*

Gerekçe bu: **öncelik sıralaması.** Yeni bir giriş yolu bugün hiçbir şeyi
açmıyor — kimse "Google ile giremiyorum" diye şikayet etmedi — ve çalışan
bir kimlik akışına dokunmanın karşılığı yok. Play Store'a girildikten
sonra yapılır.

⚠ **BU MADDE SAYAÇLA İLİŞKİLİ DEĞİL — 2 Eylül 2026'da AYRILDI.** Burada
*"kapalı test sayacı bitmeden BAŞLAMA"* diye dört maddelik bir risk
analizi vardı: özü, bozuk bir girişin tester'ı kaybettirip 12/14 sayacını
sıfırlayabileceğiydi. Kullanıcı sordu (*"17 Google sign-in işi değil mi?
Test süreciyle ne alakası var?"*) ve zincir açılınca ÜÇ yerden koptu:

- **Uygulamayı silmek testerlıktan çıkmak değil** — deponun kendi tester
  mesajı bunu söylüyor (*"uygulamayı silsen bile testerlıktan çıkma"*) ve
  kaldırmanın opt-in'i düşürüp düşürmediği zaten ÖLÇÜLMEMİŞ.
- **Mevcut tester'lar çoktan kayıtlı.** Google girişi EK bir yol; e-posta/
  şifreyle girenler yeni bir butondan etkilenmez. "Giriş yapamıyorum"
  asıl olarak YENİ kayıt olanı vurur.
- **Sayacın "tam 12" olduğu da artık kesin değil** (yukarıdaki açık soru).

**Ders:** bir erteleme kararının gerekçesi, kararın KENDİSİNDEN daha
karmaşık yazılmışsa muhtemelen sonradan uydurulmuştur. Gerçek sebep bir
öncelik tercihiydi; yerine bir risk zinciri yazılınca hem yanlış hem de
sahte bir takvim bağı ("~10 Eylül") doğdu.

### İşin KENDİ riski — takvimden bağımsız, ne zaman yapılırsa yapılsın

Yukarıdaki zincir düştü ama şu ikisi düşmedi; ikisi de "ne zaman"la değil
"nasıl"la ilgili:

1. **`handle_new_user` web ile portun ORTAK trigger'ı.** "Yalnızca web'de
   yaparım" diye bir kaçış YOK — hatalı bir migration mobil tarafta da yeni
   kayıt açılmasını bozar. Migration adımı (aşağıda "0.") bu yüzden BLOKER.
2. **Hesap birleştirme ölçülmedi** — aynı e-postayla önce şifreyle kayıt
   olup sonra Google ile girmek. Bu, MEVCUT bir kullanıcıyı da vurabilir
   (bkz. aşağıda "Ölçülmesi gereken, varsayılmayacak iki şey").

### Sıra: sunucu → web → mobil

Web'de oturmuş bir profil-tamamlama akışını porta taşımak, tersinden yapmaktan
belirgin biçimde ucuz.

**0. Migration — BLOKER, ilk iş.** Bugün Google girişi açılsa ilk denemede
patlar (ölçülmedi ama kaynak kesin): OAuth'ta `sharedxp_pending_profile`
metadata'sı HİÇ gelmez → `handle_new_user` ad/soyadı `coalesce(..., '')` ile
boşa düşürür → `profiles_first_name_not_blank` (`20260717164244`) ihlal edilir
→ trigger patlar, `auth.users` insert'i geri alınır, kullanıcı *"Database error
saving new user"* görür. Yapılacaklar:
- Ad/soyadı Google'ın `raw_user_meta_data`'sından türet (`full_name` /
  `given_name` / `family_name`), yoksa kısıtı sağlayan geçici bir değer.
- `display_name` **not null + `profiles_display_name_tr_lower_key` (Türkçe
  duyarsız UNIQUE)** — `split_part(email,'@',1)` fallback'i iki Gmail
  kullanıcısında çakışır; benzersiz geçici bir ad üret.
- **"Profili tamamla" bayrağı** (yeni kolon); `agreed_to_terms` OAuth'ta false
  doğar, modalda yazılır. `signup_channel`/`signup_utm_source` damgalanmaya
  devam etmeli.
- ⚠ **Aynı migration'da `sharedxp_pending_profile` borcunu da kapat** — trigger
  İKİ anahtarı birden okusun (`docs/decisions/product-backlog.md` → "Miras
  isimler"). Bu iş zaten trigger'a dokunuyor; ayrı PR bedeli ikiye katlar.
- Proje kuralı: uygula → `execute_sql` ile DOĞRULA → `list_migrations` ile
  dosya adını eşleştir.

**1. Konsol (kod değil, panelden).**
- Google Cloud: OAuth consent screen — yalnızca `email` + `profile` kapsamı
  (Google doğrulaması gerekmez); gizlilik + kullanım koşulları URL'leri zaten
  yayında (`/gizlilik/`, `/kullanim-kosullari/`).
- Web client ID + secret → Supabase → Authentication → Providers → Google.
- Supabase → URL Configuration → Redirect URLs (`kelimeki.com`, preview
  adresleri, `harfik.vercel.app` durduğu sürece o da — bkz. backlog'daki
  Vercel rename planı, ikisi çakışıyor).
- Android: **upload anahtarının VE Play App Signing anahtarının SHA-1'i**
  Firebase'e girilecek (Firebase Android OAuth istemcisini kendisi üretir).
  SHA-256 zaten `assetlinks.json` için çıkarılmıştı — `console-formlari.md` §6.6,
  aynı sayfa.

**2. Web (`src/`).** `signInWithGoogle()` (`api.ts`) · `AuthModal`'a buton ·
işin AĞIRLIĞI olan **profil tamamlama modalı** (takma isim — mevcut
`useNicknameAvailability`/`check_nickname_available` yeniden kullanılır —,
ad/soyad, şartlar, isteğe bağlı pazarlama izni) · OAuth-only hesapta şifre
yollarının gizlenmesi (`ResetPasswordModal`, `AccountSettingsModal`) ·
`useAuth`'un "profil eksik" durumunu yayması.

**3. Mobil (`mobile/app`).** `google_sign_in` + `signInWithIdToken` (web'in
redirect akışı DEĞİL, native akış; `supabase_flutter ^2.10.2` destekliyor) ·
aynı modalın portu · sürüm artışı (`pubspec.yaml` + `env.dart`, ikisi birlikte) ·
yeni `.aab` + Play incelemesi.

**4. Beyan ve doküman.** `TermsModal`/`PrivacyModal` + statik `/gizlilik/`
(Google'a giden veri) · Play **Data safety** formunun yeniden okunması ·
`TESTING.md` + `mobile/TESTING.md` — **gerçek bir Google hesabı gerektirdiği
için otomatik test EDİLEMEZ**, elle koşulan listeye girer · `CLAUDE.md`/`README`.

### Ölçülmesi gereken, varsayılmayacak iki şey

- **Hesap birleştirme:** aynı e-postayla önce şifreyle kayıt olup sonra Google
  ile girmek. Supabase'in kimlik birleştirme davranışı ayara bağlı; iki hesap
  mı bir hesap mı olduğu kullanıcının puanını ve k-lig geçmişini etkiler.
- **Hoş geldiniz e-postası:** `on_auth_user_welcome` `after insert or update of
  email_confirmed_at` — OAuth kullanıcısı DOĞRULANMIŞ doğduğundan bugüne kadar
  "ulaşılamaz" sayılan INSERT dalı devreye girer. Beklenen davranış doğru (mail
  gider), ama migration'ın yorumundaki "bugün ulaşılamaz" cümlesi o PR'da
  güncellenmeli.

### Apple neden bu maddede YOK

Apple Developer üyeliği alınmadı ve iOS yayında değil. Ayrıca **App Store 4.8:**
iOS uygulaması üçüncü taraf girişi (Google) sunuyorsa eşdeğer bir gizlilik
odaklı seçenek de sunmak zorunda — yani **iOS'a Google girişi koyulan gün Apple
girişi de zorunlu olur**; ikisi orada birlikte gider. Web ve Android'de böyle bir
kural YOK. Günü gelince iki tuzak: kullanıcı e-postasını gizleyebilir
(`@privaterelay.appleid.com`) ve **ad/soyad yalnızca ilk yetkilendirmede bir kez**
döner — o an kaydedilmezse bir daha alınamaz.


---

## 23. Seviyeli YZ (Kolay / Normal / Zor) + seviyeye göre k-lig puanı — **Faz 0-5 kod ✅ · Faz 5 SAHA ÖLÇÜMÜ sırada** (7 Eylül 2026)

Kaynak: `docs/decisions/product-backlog.md` → "YZ zorluk seviyesi" (5 Eylül
2026; kadran ölçümü, kapsam ve KESİN puan tablosu orada — burada
TEKRARLANMIYOR, yalnızca plana giren kısımları özetleniyor). Kullanıcı isteği
(6 Eylül): *"Analizini yapıp fazlı planı çıkart."* Bu bölüm o analiz. **Kod
yazılmadı.** Aşağıdaki her satır kaynak okunarak çıkarıldı (dosya:satır
verilen yerler ölçüm, "tahmin" yazanlar tahmin).

### 23.0 Neyin sabit olduğu (backlog'dan, değişmez)

| Oyun | 1. sıra | 2. sıra | Teslim |
|---|---|---|---|
| Canlı 4 kişilik (YZ'li) — seviye YOK, Normal sayılır | +2 | +1 | -2 |
| Yerel 2 kişilik — Kolay / Normal / Zor | 1 / **2** / 4 | yok | -2 |
| Yerel 4 kişilik — Kolay / Normal / Zor | 1 / **2** / 4 | 0 / **1** / 2 | -2 |

- **Normal = bugünkü değer, her hücrede.** Seviyesiz kayıt (bugüne kadarki
  her şey + tüm Canlı oyunlar) `null` → Normal dalı; **veri taşıma YOK.**
- Teslim her seviyede -2 (backlog: "varsayılan böyle kalsın; ölçeklenmesi
  istenirse ayrıca sorulur").
- Seviye seçimi yalnızca yerel YZ oyununda (2 ve 4 kişilik), 4 kişilikte
  ÜÇ YZ'ye birden uygulanır. Canlı'ya dokunulmaz.
- **HEDEF ORANLAR (6 Eylül 2026, kullanıcı kararı — 23.2'yi kapattı):**
  *"Normal bugünkü gibi kalacak. Kolay daha kolay olacak (%30 gibi), zor
  daha zor olacak (%70 gibi)."* Sayılar **YZ'nin insana karşı kazanma
  oranı** olarak okundu — Normal bugün ~%51 (insan %48,7), yani ölçek
  tutarlı:

  | Seviye | Motor | YZ kazanma hedefi (insana karşı) | Nasıl ölçülür |
  |---|---|---|---|
  | Kolay | bugünkü motor, en iyi N'den rastgele — **N=4** (Faz 0 ölçtü, kullanıcı onayladı, 6 Eylül) | **~%30** | `admin_ai_balance` seviye kırılımı (Faz 1'de geliyor) |
  | Normal | bugünkü motor, N=1 — DEĞİŞMEZ | ~%51 (bugünkü, 429 oyun) | aynı — sıfır çizgisi |
  | Zor | YENİ, daha güçlü motor (Faz 5) | **~%70** | aynı |

  Hedef bir SAHA ölçümü; YZ↔YZ koşumu yalnızca ön eleme (aşağı, Faz 0).
- **Bu planın eklediği kural:** seviye oyun BAŞINDA kilitlenir, oyun içinde
  değiştirilemez (aksi hâlde Kolay'da başlayıp son hamlede Zor'a geçmek +4
  eder — puan oyunu). `GameState`'e bir kez yazılır, değiştiren action YOK.

### 23.1-23.4 ve 23.6 → **ARŞİVDE** (8 Eylül 2026)

Etki haritası, karar noktası (B), Faz 0-5 özetleri, tuzaklar ve Faz 5
başlangıç kiti `docs/decisions/roadmap-arsiv-cilt-1.md` → *"23 · Plan gövdesi"*ne
taşındı. Hepsi kapandı: karar verildi, kod yazıldı, canlıya çıktı.
Tasarım kaydı: `docs/decisions/ai-levels.md`.

**ROADMAP'te kalan TEK açık iş aşağıda.**

### AÇIK İŞ — Faz 5 SAHA ölçümü

**Kod bitti, ölçüm bitmedi.** Zor motoru 7 Eylül 2026'da canlıya çıktı
(web) ve 1.0.8 ile porta girdi; YZ↔YZ ön elemesi Zor'un Normal'i %70/%72
yendiğini gösterdi. Ama ön eleme SAHA değil.

**Ölçülecek:** `admin_ai_balance` seviye kırılımı, **iki hafta**.

| Seviye | Beklenen YZ kazanma oranı |
|---|---|
| Kolay | ~%30 |
| Normal | ~%51 |
| Zor | ~%70 |

**Sapma çıkarsa kadran ayarlanır, motor yeniden yazılmaz** — `AI_LEVEL_TOP_N`
(Kolay'ın N'i) ve `AI_LEVEL_SEARCH` bu iş için var. Üç kopya birlikte
değişir (web · Dart · Edge) ve `verify-edge-engine-parity` ayrışmayı yakalar.

### 23.5 Kapanış ölçütü

| Faz | "Bitti" kanıtı |
|---|---|
| 0 | ✅ `simulate-ai-levels` repoda, 200 oyunluk koşum tablosu backlog notunda, Kolay **N=4** seçildi (6 Eylül 2026) |
| 1 | ✅ migration canlıda (`20260906114252`), altı view/tablo karması öncesi/sonrası bayt-eş (953 oyun), `verify-league-points` CI'da yeşil (6 Eylül 2026) |
| 2 | ✅ golden'lar yeni motorla yeniden üretildi → **git diff boş** (N=1 bayt-eş); `reducer_ai2_kolay` + `ai_level.json` Dart'ta yeşil (6871 kontrol); `verify-edge-engine-parity` `AI_LEVEL_TOP_N` kilidi + tohumlu Kolay adımıyla yeşil (32 pozisyon, 24'ünde Normal'den sapıyor); `play-ai-turn` deploy edildi, `verify_jwt=true` korundu (6 Eylül 2026) |
| 3 | ✅ kod (6 Eylül 2026): Zorluk seçici + 4 kartta seviyeli puan/rozet, `list_liked_games` canlıda, `verify-league-points` 3 seviye yeşil, golden sıfır fark, smoke Kolay/Normal testleri. **Yayın kanıtı merge sonrası:** `curl kelimeki.com \| grep kelimeki-build` = `main` başı; Kolay'da biten oyunun kartı +1 gösteriyor ve `k_lig_siralama` aynı sayıyı veriyor |
| 4 | ✅ kod (6 Eylül 2026): ZORLUK seçici + üç kartta seviyeli puan/rozet + devam eden kartı rozeti, `ai_level` kayıt/liste/Favoriler, `ai_level_parity_test` (web etiket/liste/açıklama/yardım paragrafı ↔ port), `flutter analyze` temiz. **Cihaz kanıtı sürüm turunda:** portta Kolay seçilip bitirilen oyun web'de aynı puanla görünüyor ve tersi (aynı hesap, iki cihaz) — `mobile/TESTING.md` §13 |
| 5 | ✅ kod (7 Eylül 2026, PR #475): Zor = geniş arama, YZ↔YZ Normal'e karşı **%70** (tohum 1, GA %63-75) ve **%72** (tohum 1000, GA %66-78); Normal golden'ları git diff boş; `reducer_ai2_zor` + `ai_level.json` Dart'ta yeşil (6883 kontrol); `verify-edge-engine-parity` `AI_LEVEL_SEARCH` kilidi + Zor adımıyla yeşil; `play-ai-turn` yeniden deploy edildi (`verify_jwt=true` korundu); seçici web+portta açık, `ai_level_parity_test` + smoke Zor testi yeşil; web canlıda `dd55ae0`. **KALAN:** sahada iki hafta — Kolay ~%30 / Zor ~%70 YZ kazanma bandında |

---

## 26. Web'den mağazalara yönlendirme — **APPLE YARISI ✅ (15 Eyl) · ANDROID YARISI ✅ · PWA kutusu KALDIRILDI (24 Eyl 2026) · manifest satırı AÇIK**

Kullanıcı isteği: *"web'de çıkan 'Add to homescreen' sadece web'de kalmalı.
Android ve iOS'dan gelenleri Store'lara yönlendirmek gerekecek. Bir de
Setup'ın alt kısmına App Store ve Google Play butonları koymamız lazım."*

**Tamamı WEB işi** (`src/`) — mobil pakete binmez, `main`'e merge olur olmaz
Vercel'den canlıya çıkar. Yani bir sürüm turu BEKLEMEZ.

### Neden bugün yapılmadı — bilinçli erteleme

İki mağaza linkinin **ikisi de bugün 404**: Play'in production başvurusu
10 Eylül 15:26'da gönderildi (inceleme ≤7 gün) ve production sürümü olmadan
vitrin adresi 404 veriyor (`marketing/play-store/console-formlari.md` §7'nin
ölçümü); App Store ise henüz gönderilmedi (24.6 açık). Rozetleri şimdi
koymak kullanıcıyı 404'e göndermek olurdu.

⚠ **13 Eylül 2026, 00:14 — Play production ERİŞİMİ onaylandı, ama bu
maddeyi AÇMADI.** Onay, production kanalını kullanma hakkı; vitrin adresi
o kanala bir sürüm yayınlanıp incelemesi bitene kadar 404 kalmaya devam
ediyor. Android yarısının tetikleyicisi bu yüzden aşağıda düzeltildi.

**Ama madde artık YAKIN:** aynı gün kullanıcı 665'i **doğrudan
production'a** yüklemeye karar verdi (`console-formlari.md` §7.5). Yani
Android yarısının kapısı bir sürüm incelemesi kadar uzakta — Apple yarısı
da 1.1.0'ın ASC incelemesini bekliyor. **İki yarı aynı hafta içinde
açılabilir**, o yüzden §26'yı tek turda yapmaya hazır ol.

⚠ **İKİ TUR OLACAK, tek seferde bitmez** — **ama sıra tersine dönebilir**
(12 Eylül 2026): App Store'a 1.1.0 (665) o gün gönderildi (inceleme ≤48
saat) ve kullanıcı kararı *"Apple önce gelirse direkt yayına alırız"*;
Play'in production ERİŞİM başvurusu ise hâlâ Google'da (10 Eyl, ≤7 gün) ve
onay gelse bile production sürümünün kendi incelemesi var. Yani ilk turun
Apple yarısı olması artık daha olası — hangisi önce açılırsa o yarısı
yapılır.

### Tetikleyici

**Yayınlanmış** bir Play production sürümü (vitrin adresi 404 vermeyi
bıraktığında — ÖLÇ, varsayma) → Android yarısı. App Store yayını → Apple
yarısı.

✅ **15 Eylül 2026 — APPLE YARISI YAPILDI.** 1.1.0 (665) onaylandı, yayın
başlatıldı ve rozet siteye kondu. **Vitrinin açıldığının kanıtı:** Apple'ın
Marketing Tools akışı bu uygulama için ilerledi ve rozeti/linki üretti —
10 Eylül'de aynı akış yayında olmayan uygulamada DURUYORDU, yani ilerlemesi
ölçümün kendisi. (⚠ Ajan doğrudan ölçemez: `apps.apple.com`,
`itunes.apple.com` ve `tools.applemediaservices.com` agent proxy'den **403**
dönüyor; yalnız `developer.apple.com` erişilebilir.)

Girilenler: `public/app-store-badge.svg` (Türkçe SİYAH, künye
`..._Badge_TR_blk_...`) + `storeLinks.ts`'te ülkesiz adres. ⚠ Bu tur
**dokümante edilmiş bir kuralın çiğnendiğini ortaya çıkardı** — eşit
yükseklik hizalaması Google'ın "same size or larger"ını bozuyordu, çünkü
Apple'ın oranı `~3.0` diye VARSAYILMIŞTI ama Türkçe rozet **3.78:1**.
Hizalama genişliğe çevrildi, kapı iki dosyayı da okuyacak şekilde yeniden
yazıldı. Ayrıntı: `src/utils/storeLinks.ts`.

**✅ ANDROID YARISI YAPILDI (24 Eylül 2026)** — Play production #19
(1.1.0/665) 17:44'te yayında; vitrin gizli sekmede açıldı, *Erken Erişim*
etiketi yok (kullanıcı ölçtü, bu ortamın vekili Play'i engelliyor).
`googlePlay.url` dolduruldu: rozet App Store'un yanına geldi, Android'de
üstteki mağaza şeridi çıkıyor ve aşağıdaki `AddToHomeScreen` satırının
Android yarısı AYNI PR'da yapıldı (`decideAppPromo`). Pixel 7
emülasyonunda ölçüldü: şerit 1, PWA kutusu 0, iki rozet 166 px genişlikte
(Apple 44 · Play 49 px yükseklik). Kayıt:
`mobile/docs/surumler/gonderimler-ios.csv` satır 12-13.

⚠ **Ve ölçümü KENDİ Play hesabınla yapma** (13 Eyl 2026, yaşandı): geliştirici
`Kelimeki Testers` listesinde olduğundan Play ona her hâlükârda bir liste
gösteriyor — *(Erken Erişim)* etiketiyle, arama sonucunda, yüklü rozetiyle.
#19 incelemedeyken tam bu görüldü ve "yayınlandı" sanıldı. Doğru ölçüm
OTURUM AÇMADAN: gizli sekme, ya da testçi olmayan biri. Vaka:
`marketing/play-store/console-formlari.md` §7.5.

⚠ **Ajan İKİ vitrini de ölçemez** (13 Eyl 2026): oturumun ağ politikası
`play.google.com`'a **ve** `apps.apple.com`'a `CONNECT` 403 veriyor,
`kelimeki.com` ise 200 — yani engel siteye özel, ağ genel olarak açık.
Yani maddenin HER İKİ yarısını da açan bilgi KULLANICIDAN gelir; "curl
ile bakarım" diye söz verme. (Apple yarısı ayrıca `id6809809788` ile
denendi, aynı 403.)

⚠ Bu satır 13 Eylül 2026'da düzeltildi; önce *"Play production onayı
(e-posta `destek@kelimeki.com`'a düşecek) → Android yarısı"* diyordu.
E-posta 13 Eyl 00:14'te geldi ve tetikleyici sanılıp madde açılabilirdi —
ama onay ERİŞİM verir, vitrin açmaz. Doğru kapı yayınlanmış sürümdür.

### ✅ İSKELET KURULDU (14 Eylül 2026)

İlk iki parça YAPILDI ve `main`'de; bugün ekranda hiçbir değişiklik YOK
(iki URL de `null`, `StoreBadges` `null` dönüyor). Rozeti GÖSTERMEK için
yapılacak tek şey `src/utils/storeLinks.ts`teki `null`u gerçek adresle
değiştirmek.

⚠ **Ama "tek satır" maddeyi KAPATMAZ.** Aynı gün yapılan ölçüm (aşağıda,
`AddToHomeScreen` satırı) rozetin tek başına yayınlanmasının çelişkili bir
ekran ürettiğini gösterdi: "ana ekrana ekle" şeridi footer'ın üstüne binen
bir katman ve Android'de rozetle aynı anda görünüyor. Yani URL'yi doldurmak
ile maddeyi kapatmak AYNI ŞEY DEĞİL — ikisi birlikte gitmeli.

**Yerleşim ÖLÇÜLDÜ** (14 Eylül 2026, 390×844, üretim derlemesi, URL geçici
doldurulup gerçek Setup ekranında): rozet **44 × 148,4 px** · rozet altı →
hukuki satırın kutusu **12 px** · rozet altı → **görünür metin 28,5 px** ·
şart (yükseklik/4) **11 px**. İkisi de şartın üstünde; aradaki fark
hukuki butonların `min-h-[48px]` dokunma hedefinden geliyor (kutu erken
başlıyor, yazı aşağıda).

⚠ **Play rozeti ELDE** (`public/google-play-badge.svg`, kullanıcı indirdi):
Türkçe · siyah · gri kenarlık yerinde · `<text>` yok (path'e çevrilmiş) ·
5.480 bayt · oran 3.37:1. Render edilip gözle doğrulandı.
**Apple rozeti HÂLÂ YOK** — Marketing Tools yayında olmayan uygulamada
ilerlemiyor (10 Eylül ölçümü); o yarı yayını bekliyor.

⚠ **Yerleşim kuralları artık İKİ KAYNAKTAN da doğrulandı** (14 Eylül 2026):

| Kural | Kaynak |
|---|---|
| App Store **ilk** (solda) | Apple, yazılı: *"Place the App Store badge first in the lineup of badges."* |
| Play rozeti **aynı boy ya da daha büyük** | Google, yazılı: *"make sure the Google Play badge is the same size or larger"*. ⚠ 24 Eyl 2026: iki rozet **eşit YÜKSEKLİKTE** (kullanıcı: *"Aynı boy olmaları gerekmiyor mu?"*); "size" yükseklik olarak okunuyor, genişlikte Play ~%11 dar. 15-24 Eyl arası eşit genişlikti. Gerekçe `storeLinks.ts` |
| Clear space = yüksekliğin **1/4**'ü | İKİSİ DE aynı sayıyı veriyor |
| Ekranda min **40 px** | Apple |

⚠ **Görünürdeki çelişki GERÇEK DEĞİL:** Google'ın kılavuzundaki örnek
görselde Play SOLDA duruyor, ama o bir ÖRNEK — Google'ın metni sıra
hakkında hiçbir şey söylemiyor. Apple'ınki açık bir kural, sıra ona göre.
Bu tuzağa düşülmesin diye `npm run verify-store-badges` sırayı KİLİTLİYOR
(duyarlılığı kanıtlandı: sıra ters çevrildiğinde 3 kontrol düşüyor).

⚠ **Rozet SVG'leri DOM'a INLINE EDİLMEZ, `<img>` ile çizilir.** Illustrator
ihracatları `<style>` içinde `.st0`/`.st1` gibi jenerik sınıflar taşıyor
(elimizdeki Play dosyasında da var) ve inline SVG'nin CSS'i sayfa geneline
sızıyor — Apple'ın dosyası da aynı adları taşıyacağından ikisi inline
edilirse renkleri birbirini ezer.

### Kalan yapılacaklar
| ✅ ~~**Yayın gelince: `storeLinks.ts`'te `null` → URL**~~ (App Store 15 Eyl · Play 24 Eyl) | ⚠ Ölçüt "onay geldi" ya da Console'un "Active"i DEĞİL, vitrinin 404 vermeyi bırakması — ve ölçüm OTURUM AÇMADAN (gizli sekme). `verify-store-badges`in "bugün hiçbir rozet çizilmiyor" satırı o an bilerek DÜŞER, bakanı uyarır |
| Apple rozet dosyası (`public/app-store-badge.svg`) | Yayından sonra Marketing Tools'tan; yedek yol 336 MB arşivden yalnızca Türkçe SİYAH dosya |
| `AddToHomeScreen.tsx` platforma göre dallansın | ✅ **ANDROID YAPILDI (24 Eyl 2026):** karar tek saf fonksiyonda (`decideAppPromo`, `storeLinks.ts`) — Android tarayıcıda Play yayındaysa PWA kutusu ÇEKİLİR, yerine üstteki mağaza şeridi çıkar; kapı `verify-store-badges`. ✅ **iOS DE YAPILDI, üstelik kutu TAMAMEN kaldırıldı (24 Eyl 2026 akşam, kullanıcı: *"Ios'da da çıkmamalı, sadece app store çıkmalı… tamamen kaldırmak gerekir"*):** `AddToHomeScreen.tsx` silindi, masaüstü dahil; telefonda (tarayıcı + standalone) tek çağrı `AppStoreStrip`, `decideAppPromo` da gereksiz kaldığı için silindi. Eski açık soru: App Store yayında olduğu hâlde iOS tarayıcısında PWA kutusu hâlâ çıkıyor (Safari'nin Smart App Banner'ı üstte, yani iki zıt çağrı); bilerek dokunulmadı, çünkü Smart App Banner uygulama-içi tarayıcılarda (WhatsApp/Instagram) çizilmiyor ve orada şerit mi kutu mu sorusu ayrı. Eski metin: **Asıl iş burada.** Bugün `detectPlatform()` zaten `ios`/`android`/`other` ayırıyor ama üçü de aynı PWA talimatına düşüyor. Mağaza yayındaysa o platform mağazaya, değilse bugünkü PWA şeridine düşmeli — hiçbir aşamada boş ekran olmamalı. ⚠ **14 Eylül 2026'da ÖLÇÜLDÜ ve gerekçe somutlaştı:** şerit `fixed bottom-4 … z-[60]`, yani sayfa akışında DEĞİL — footer'ın üstüne biniyor ve hukuki satır ile `© Kelimeki`yi ÖRTÜYOR (390×844'te üretim derlemesinde görüldü). Bu bugün de böyle, rozetten bağımsız; ama rozet çıkınca Android kullanıcısı aynı anda **hem** *"ana ekrana ekle"* şeridini **hem** Play rozetini görecek — biri PWA'ya, öteki mağazaya, üstelik üst üste. Yani bu madde rozetlerle birlikte açılmalı, sonraya bırakılırsa çelişkili bir ekran doğar |
| iOS Smart App Banner | ✅ **YAPILDI (19 Eyl 2026)** — `index.html`e eklendi. Koşulu (App Store'da yayında olmak) 15 Eylül'de §24 kapanınca sağlanmıştı ama madde dört gün açık kaldı; tetikleyen şey davetle gelen gerçek bir oyuncunun web'de oynayıp ayrılması oldu (`platform='web'`, push token yok). ⚠ Yalnızca iOS **Safari**'de çıkar — WhatsApp/Instagram'ın uygulama-içi tarayıcılarında ÇİZİLMEZ ve davet linkleri tam da oradan açılıyor; bu yüzden `/davet/:token` sayfasına AYRICA mağaza rozeti kondu (aynı PR), üstelik footer'a değil davet kartının hemen ALTINA — footer ölçümü 1153 px vermişti, kart altı 378 px (390×844, geçerli davet ekranı). ⚠ Statik SEO/hukuki sayfalar (`src/legal/render.tsx`) kendi `<head>`ini üretiyor, etiket oraya GİRMEDİ — `/nasil-oynanir/` bir kazanım sayfası, istenirse tek satır. Önceki not: `<meta name="apple-itunes-app" content="app-id=6809809788">`, App ID `marketing/app-store/console-formlari.md` §1'den. ⚠ Bu etiket bugünkü Universal Links bandının yerine geçmez, onu KAPSAR: uygulama yoksa *GET* (mağazaya), varsa *OPEN* — bugünkü bant yalnızca ikinci hâli yapıyor (bkz. 24.4) |
| ⏳ **Android misafirde "uygulama yüklü mü"** (24 Eyl 2026, kullanıcı: *"app yüklü insanlara çıkartmama şansımız var mı?"*) | Mağaza şeridi bugün iOS Safari'de (Apple'ınki var) ve `push_tokens`ı olan üyede susuyor (`shouldShowStoreStrip`). Kalan boşluk: uygulaması yüklü **misafir**. iOS'ta web'den sormanın yolu YOK. Android'de Chrome'un `navigator.getInstalledRelatedApps()`i var: web manifestine `related_applications` (Play kimliği `com.kelimeki.kelimeki`, `prefer_related_applications` AÇILMADAN — alttaki satır) + Android uygulamasının `AndroidManifest.xml`ine `asset_statements` meta-data'sı. İkincisi `mobile/app/` → mobil derleme → **merge turundan sonra**, sıradaki mobil PR'a binebilir. Etkisi küçük: uygulaması yüklü olan kelimeki.com linkinde zaten App Links ile uygulamaya düşüyor |
| Manifest `related_applications` + `prefer_related_applications` | ⚠ **ÖLÇMEDEN AÇMA.** Chrome'un PWA kurulumunu Play'e yönlendirmesinin standart yolu, ama masaüstü kurulumunu da bastırıp bastırmadığı bu depoda ÖLÇÜLMEDİ — açılırsa masaüstündeki çalışan davranış sessizce kaybedilebilir |
| Doküman senkronu | `docs/decisions/components.md` → `AddToHomeScreen` notu |

### Rozet görselleri — ÇİZİLMEZ, resmî dosya indirilir

Apple ve Google rozetleri **tescilli marka**; ikisi de yeniden çizmeyi,
rengini/oranını değiştirmeyi yasaklıyor. Bu depo logosunu SVG path'e
çeviriyor diye bunlar da öyle sanılmasın.

- Apple → `https://developer.apple.com/app-store/marketing/guidelines/`
  (10 Eylül 2026'da doğrulandı, `200`)
- Google → Play badge generator, `https://play.google.com/intl/en_us/badges/`
  ⚠ bu adres oturumun ağ politikası yüzünden DOĞRULANAMADI

**Türkçe sürümlerini al** (uygulama Türkçe-only), ikisini **aynı yükseklikte
yan yana** göster, her rozetin kendi "clear space" kuralına uy; minimum
ölçüleri ezberden değil kendi güncel kılavuz sayfalarından oku.

⚠ **ÖLÇÜLDÜ (10 Eylül 2026, kullanıcı denedi): Apple rozeti yayına
girmeden ALINAMIYOR.** Kılavuz sayfasındaki hafif yol olan **App Store
Marketing Tools**, rozeti vermeden önce uygulamayı **arattırıyor**;
Kelimeki App Store'da olmadığı için o akış ilerlemiyor. Yani bu madde
yalnızca "link 404" yüzünden değil, **rozet dosyası da elde edilemediği
için** bekliyor. Aynı sayfadaki `Download (All Versions)` bağlantısı
çalışıyor ama **336 MB** (her dil × her stil × her boyut) — yayın
gecikirse yedek yol budur, arşivden yalnızca Türkçe siyah dosya alınır,
gerisi repoya GİRMEZ.

⚠ **Apple'ın "Preferred Badges" kuralları — yerleşimi BAĞLAR** (aynı
sayfadan, 10 Eylül 2026):

| Kural | Bizde karşılığı |
|---|---|
| Başka platform rozetleriyle aynı düzendeyse **siyah** rozet kullanılır | Play rozetiyle yan yana duracağımız için siyah şart |
| Rozeti çevreleyen **gri kenarlık artwork'ün parçasıdır**, değiştirilmez | Kırpma/yeniden çerçeveleme yok |
| *"Place the App Store badge first in the lineup"* | **App Store SOLDA, Google Play SAĞDA** — bu, ilk önerilen sıralamayı tersine çevirdi |

### Efor

Yarım gün (testler + doküman senkronu dahil). Hiçbir şeye bağımlı değil —
onay geldiği gün oturulup bitirilir. ⚠ Bu tahmin bir SÖZ değil: bu dosyanın
kendi dersi, eski #7'nin *"tek satır"* sanılıp ölçünce no-op çıkmasıydı.
