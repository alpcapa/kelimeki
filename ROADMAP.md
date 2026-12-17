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
| **3 Kas** | Meta Kare3 BİTİYOR — kapanış okuması yapıldı (kampanya kütüğü, 3 Kas satırı) | Kare3: ₺13,5/mağaza oturumu ama ≈₺44/Android kurulum (h3 ≈₺17, Kare2 ≈₺32), hemen çıkış %61. **KARAR (4 Kas): Kare3 uzatılmadı; Aşama 4 kuruldu (hesap limiti ₺6.500; **G dört kez kurulamadı → yalnız K koşuyor**: `meta-k4`, ₺100/gün, manuel hedef kitle 25-65+, 4-10 Kas; K Aşama 1 h3'ünün tekrarı olarak okunur; plan + kurulum tuzakları kütükte, 4 Kas satırları). İlk okuma 6 Kas ~16:00.** **10-11 Kas KAPANIŞ (KESİN, 11 Kas): K dört ölçütü de kaçırdı (harcama ₺644,14 · ≤3 sn çıkış %68 · ₺37,9/mağaza oturumu · ₺107/Android kurulum · mağaza 17 <40); h3 üstünlüğü TEKRARLANMADI — kütük, 10 Kas satırı; **sıradaki Meta kararı VERİLDİ (8 Ara 2026, kullanıcı): Meta KAPALI, Ocak'a kadar harcama yok; `meta-ana1` "ana ekran" reklamı KURULMADI, Ocak testine ertelendi.** Ocak testi: ≤₺500, tek değişken, eşik önceden yazılır; ÖNCE kullanıcıdan iki karar gerekir: başarı ölçütü (2+ oyun mu 5. hamle mi, yol haritası §5/1) ve Hamle Avı'na doğrudan giriş (kod işi) — kütük 8 Ara satırı; **11 Ara 2026: ikisi de KAPANDI — ölçüt web `move_5` (8 Ara); doğrudan giriş YAPILMAYACAK, reklam her zaman ana sayfaya gider (kullanıcı; #53 arşivde)**; yol haritası TASLAĞI (araştırma + 4 fazlı öneri, onay bekliyor): `marketing/buyume-yol-haritasi-kasim-2026.md`.** ⚠ Çalışan reklamı mobil Ads Manager'da DÜZENLEME (Messenger'a dönüyor); yeni tur kampanya KOPYASI yoluyla |
| Tarihsiz (kullanıcı: *"daha sonra bakarım"*, 30 Eki) | #46-1 açık iki doğrulama: **Parça 218** `land` kanalı etiketi (Play'den kurulumla `?ref=test-referrer`) · **Play Data safety** formu ↔ ürün karşılaştırması | Adımlar `mobile/docs/testing-olcum.md` §33 ve `console-formlari.md` §3.8. Sonucu kullanıcı bildirince kütüğe işle; bitince bu satırı sil |
| Tarihsiz (**İZLEME**, 5 Kas 2026) | **Admin paneli RPC'leri 8 sn `statement_timeout` sınırına yaklaşıyor.** 5 Kas 09:44 TSİ'de panel açılırken tek kırmızı `canceling statement due to statement timeout` çıktı, sonra çıkmadı; `admin_list_members` 14,8 ms (suçlu DEĞİL). Panel açılınca 7 RPC paralel koşuyor ve TEK `error` durumunu paylaşıyor (`AdminDashboard.tsx:2985-3015`), yani hata Üyeler tabında görünse de başka bölümden gelebilir; günlük sorgu metni vermiyor, hangisi olduğu BİLİNMİYOR. `pg_stat_statements` en uzun süreler: `admin_retention_cohorts_v2` **7,7 sn**, `admin_active_players_series` 7,0 sn (ort. 0,7), `admin_funnel` 4,8 sn, `admin_engagement_totals` 4,7 sn; `authenticated` sınırı 8 sn | Sık görülürse (saat + hangi tabdayken yazılır): (1) hata kutusuna kaynak bölüm adı, (2) `retention_cohorts_v2` ve `active_players_series` iyileştirmesi (migration + canlıya uygula). Rol zaman aşımını ARTIRMA (her sorguyu etkiler). Sahip: ajan, kullanıcı gözlemi bildirir |
| Tarihsiz (**KARAR BEKLİYOR**, 27 Kas 2026) | Hamle Avı 2./3. gün dönüş: reklam kancası mı, önce elde tutma mı | 17 Kas: 22 cihaz, başka güne dönen 9/22, D+1 2/21, D+2 6/20. **27 Kas (okuma YAPILDI): 28 cihaz, başka güne 11/28, D+1 3/28 (%11), D+2 7/28 (%25), 17 Kas'tan beri yalnızca 6 yeni cihaz;** **8 Ara (üçüncü okuma): 34 cihaz, başka güne 12/34 (%35), 3+ gün 9, 27 Kas'tan beri 6 yeni cihaz ve 0'ı döndü;** tek cihaz 828 oyun (toplamın %57'si, test olabilir). Dönüş de giriş de zayıf. Tekrar okuma gerekirse aynı sorgu (`hamle_avi_events`, `source='prod'`, cihaz başına farklı gün) + o cihazı ayrı say; sonuç `marketing/buyume-yol-haritasi-kasim-2026.md` karar noktasının altında (iki okuma da orada). **EŞİK YAZILDI (8 Ara 2026):** kohort = ilk oyunu 9 Ara+ olan cihazlar, 15 cihaz + 7 gün dolunca (en geç 15 Oca 2027); döndü oranı **≥%30 kanca denenir · %15-30 elde tutma düzeltip yeniden oku · <%15 kancaya harcama yok** (tam kural `marketing/buyume-yol-haritasi-kasim-2026.md` §3c). Kohort dolmazsa karar kullanıcıya geri gelir |
| Tarihsiz (**İZLEME + KARAR BEKLİYOR**, 16 Kas 2026) | **Reklam kesik; yeni üye geliyor ama oyun bitirmiyor (kullanıcı gözlemi, ajan canlıdan doğruladı).** Son 14 günde 15 kayıt: 5'i oyun bitirmiş, **hepsi 4-7 Kas'ta kaydolanlar; 8 Kas sonrası 10 kayıttan 0**. 8 Kas sonrası `app` kaynaklı ilk açılış 37 cihaz (13 Android · 24 iOS): tanıtım başlatan 22 (bitiren 7 · atlayan 7, Android'de 8'in 5'i, 4'ü 1. adımda) · oyun başlatan 19 · oyun bitiren 5 · kayıt olan 7 · **hiçbir şey başlatmayan 12**. `funnel_events.game_finish` ↔ `game_finishes` birebir örtüşüyor (11 olay = 11 satır): bitiren 5 cihazın hepsi **misafir ve hiçbiri kaydolmamış**; kaydolan 7 cihazın hiçbiri oyun bitirmemiş. 7 kaydın 7'si ilk açılışla AYNI GÜN, 4'ü tanıtım/oyun başlatmadan kaydolmuş. Kodda ilk oyun öncesi kayıt kapısı YOK; kayıt `MembershipPerksBox`/menü/Canlı sayfasından isteğe bağlı. Oyun sonu çağrısı dar: misafir + k-lig puanı kazandı + cihazda ilk kez (`pickFirstWinCelebration`) — kaybeden/puansız misafire çıkmaz. Örnek ÇOK küçük; hipotez, kanıt değil. **Medyan süre (9-10 dk) sorusu ayrı: gerçek düşüş yok** — yerel medyan haftalar arası 7,6-10,8 dk dalgalanıyor, Hamle Avı süreye hiç girmiyor (`admin_game_duration_summary` yalnız `game_finishes` + canlı `games`) | Önerilen sıra: (1) **ölç** — kutlamanın görüldüğü/tıklandığı + kayıt olayına yüzey (ana ekran/menü/kutlama/Canlı) alanı; `funnel_events` listesi + migration + port ikizi + `verify-funnel-events`, mobil taraf sürüm trenine biner; (2) 12 "hiçbir şey yapmayan" cihaz için açılış ekranı ölçümü; (3) ölçüme göre karar: oyun sonu çağrısını kaybeden/puansız misafire de aç, `MembershipPerksBox`'a somut sebep ("her cihazdan devam", "puanın k-lig'e girsin"); **ilk oyun öncesi zorunlu kayıt ÖNERİLMEZ** (bitiren 5 misafir kapıda kaybolurdu); (4) Android tanıtım atlamasını yalnız izle. **27 Kas 2026 KARAR (kullanıcı: *"3. adımı ölçümsüz doğrudan yapalım"*): 1-2. adımlar (ölçüm) YAPILMAYACAK; 3. adım KOD YAZILDI, taslak PR / 1.1.8 treni:** kaybeden/puansız misafire de oyun sonunda kayıt çağrısı (`misafirOyun`, cihaza ömür boyu BİR çağrı — `docs/decisions/onboarding.md`), `MembershipPerksBox` iki madde somutlaştı. Zorunlu kayıt yine YOK. Etki okunacaksa: yeni misafir→kayıt oranı, aynı sorgular. **8 Ara 2026 OKUMA (ajan, `funnel_events`, 8 Kas+ yeni cihaz kohortları):** haftalık yeni cihaz 168→41→54→30→10 (reklam kesik, giriş çöktü); **kayıt olan 21 cihazın yalnızca 1'i oyun bitirmiş**, oyun bitiren 13 cihazdan kayıt olan **1 (%8)** — bulgu değişmedi. 1.1.8 (7 Ara'da çıktı) yalnız 12 cihaz, 3 bitiren, 0 kayıt: etki OKUNAMAZ. **EŞİK YAZILDI (8 Ara 2026, kullanıcı isteğiyle; eşiğin önerisi ajanın):** kohort = **1.1.8+ sürümde ilk oyununu bitiren cihazlar** (`funnel_events`: `game_finish` + `app_version` ≥ 1.1.8, ilk bitiş günü ≥ 7 Ara); ölçü = ilk bitişten itibaren **7 gün içinde aynı `anon_id`de `signup`**; okuma = **15 bitiren cihaz + hepsinin 7 günü dolunca, en geç 15 Oca 2027** (15'in altında 1 cihaz ≥%7). Taban: eski sürümlerde 1/13 (%8). **Karar:** 15 cihazdan **≥4 kayıt (≥%25) → çağrı işliyor, dokunma** · **2-3 kayıt → belirsiz, metin/yerleşim iyileştir, yeni kohortla tekrar oku** · **≤1 kayıt (tabandan ayırt edilemez) → çağrı işe yaramıyor; yeni metin denemeden ÖNCE çağrının GÖRÜLÜP görülmediğini ölç** (1-2. adım ölçümleri 27 Kas'ta bilerek yapılmadı: <%10 hem 'görünmedi' hem 'görüldü, ilgilenmedi' olabilir). Kohort 15 Oca'ya kadar dolmazsa karar kullanıcıya geri gelir. Örnek büyüyünce (reklam/organik giriş artınca) aynı sorgular yeniden koşulur |
| Tarihsiz (kullanıcı yapacak; #48 kapanırken buraya alındı, 8 Ara 2026) | **Hamle Avı hesap silme testi** — hesapta Hamle Avı rekoru varken sil → `hamle_avi_stats` satırı gitti mi (FK cascade) | Test hesabıyla kullanıcı; adım `mobile/TESTING.md` §35 son madde + kök `TESTING.md` §9. Sonucu bu satıra yaz, sonra satırı sil |
| **Ocak sonu 2027 kontrol; SON TARİH 15 Şub 2027** (Google Play e-postası, 10 Ara 2026) | **Play Product Requirements: bellek (P90) + DEX.** Aşılırsa 15 Şub 2027'den itibaren görünürlük düşer / güncelleme sınırı / yeni kurulum duraklatma. Ayrıca "Deceptive Behavior" politikası devlet mührünü örnek olarak ekledi (hemen geçerli) | **DEX: MUAF** — kural yalnızca >10 MB DEX'e uygulanıyor; 1.1.8 (1029) Code/DEX **1,09 MB** (indirme boyutu, Play Console → Release → App size report; 1.1.4-1.1.8 hep ≈1,1 MB), yerel kütüphane 8,63 MB, varlık 2,85 MB. **Kod değişikliği YOK** (`app/build.gradle.kts` release bloğunda `isMinifyEnabled` açıkça yok; gerek de yok). **Devlet mührü:** ilgisiz (kod/görsel/mağaza metni tarandı; k-lig "rütbe mührü" oyun içi kendi tasarımımız). **Bellek (anonim RSS + swap, bitmap) P90: VERİ YOK** (Android vitals → Overview; 1.1.8 yalnız ~71 kullanıcı, "Data unavailable") → Ocak sonunda tekrar bak; eşik aşılıyorsa profil + bitmap kullanımı (şüpheli: tahta çizim önbelleği). Sonuç bu satıra yazılır, bitince satır silinir |
| **iOS 1.2.0 yayına çıkınca, bu hafta içinde** (kullanıcı kararı: acil DEĞİL, 16 Ara 2026) | **Firebase API anahtarı kısıtlaması.** GitHub Secret scanning 2 açık uyarı ("Public leak"): #1 `mobile/app/android/app/google-services.json:18` (28 Ağu) · #2 `mobile/app/ios/Runner/GoogleService-Info.plist:6` (8 Eyl). İkisi de Firebase İSTEMCİ anahtarı (pakete gömülü, dosyalar repoda olmak zorunda); risk sızıntı değil, anahtarın Google Cloud'da KISITSIZ olması (kota kötüye kullanımı). Şimdiye kadar olay yok | Google Cloud Console → APIs & Services → Credentials: önce Metrics'ten kullanılan API'lere bak; Android anahtarı → Android apps kısıtı (paket adı + **Play App Signing** SHA-1, yükleme anahtarınınki DEĞİL); iOS anahtarı → iOS apps (bundle ID); API kısıtı yalnız FCM/Installations. ⚠ Anahtarı YENİLEME/silme — mağazadaki 1.2.0'da push kopar; kısıtla. Sonra bir cihazda push dene, GitHub'da iki uyarıyı "Used in tests / Won't fix" ile kapat |
| Tarihsiz (iOS 1.2.0 yayını + Firebase anahtar kısıtlaması BİTTİKTEN sonra; kullanıcı onayladı, 16 Ara 2026) | **Hedefli code review.** Son kapsamlı review **5 Eylül 2026** (dört geçiş, `roadmap-arsiv-cilt-1.md`; açık kalan: güvenlik 18/21/22). Aradan beri: seviyeli YZ, Canlı oyun, Rastgele Oyuncu, Hamle Avı/Kelime Avı/Harf Ağı, `submit_move` gölge fazı, mobil 1.1.0→1.2.0. `/code-review` ile koşulmuş bir geçiş git geçmişinde YOK | 3,5 aylık her şeyi baştan taramak yerine **5 Eylül sonrası fark**: yeni sunucu tarafı (RPC `grant`/`proacl`, RLS, Edge `verify_jwt` envanteri), motorun dört kopyası paritesi, web↔port ikizleri. ⚠ Her geçiş KENDİ oturumunda (111 bin satır tek pencereye sığmaz); önce kapsamı kullanıcıyla netleştir |
| **Bir sonraki iOS sürümü gönderilirken** (kullanıcı kararı, 16 Ara 2026) | **iOS sürüm yayını: "Automatically release this version" SEÇ** (ASC → sürüm sayfası → Version Release). Neden: 1.2.0'da onay e-postayla geldi ama ASC arayüzü hâlâ "In Review" gösterdi, `Release This Version` düğmesi geç çıktı (1.1.0'da da aynıydı); elle yayın bu bekleyişi ve kullanıcıya bağımlılığı doğuruyor | Gönderim formunda seçeneği işaretle. ⚠ Auto'da iOS onay ANINDA yayına girer, saati seçilemez: Play ile aynı gün/saat isteniyorsa Play'i ÖNCE yayına al (Play 1.2.0 ~29 dk, iOS 8-9 sa sürdü), iOS gönderimini ona göre zamanla. Karar uygulanınca bu satırı sil ve `marketing/app-store/console-formlari.md`'ye gönderim adımı olarak işle |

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
  raporlayıcıları + admin panelinde "Hatalar" sekmesi. Kaydı
  `docs/decisions/telemetry.md`te.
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
| | #43 | Passkey ile giriş — PORT yarısı | **Sonraya** (kullanıcı, 2 Eki): web yarısı sahada denendikten sonra ayrı bir trene. Yerel passkey arayüzü + iOS Associated Domains (`webcredentials:`) + Android `assetlinks.json` (`get_login_creds`). §43 |
| | #50 | **Apple: iOS 27 SDK zorunluluğu (ITMS-90725)** | **26 Kas 2026, Apple e-postası (App Store Connect, 1.1.7 build 1020 için):** *"This app was built with the iOS 26.5 SDK. Starting April 2027, iOS and iPadOS apps must be built with the iOS 27 SDK or later, included in Xcode 27 or later, in order to be uploaded to App Store Connect or submitted for distribution."* **UYARI, ENGEL DEĞİL:** teslimat başarılı, 1.1.7 incelemede kalır. **Son tarih: Nisan 2027** (gün belirtilmemiş); sonrasında hem TestFlight yüklemesi hem App Store gönderimi reddedilir. **Bugün:** `mobile-build.yml` ve `ios-screenshots.yml` `macos-latest` kullanıyor, Xcode SABİTLENMEMİŞ → SDK runner imajının varsayılan Xcode'una bağlı (şu an 26.5). **Plan (kod YOK):** (1) Runner imajında Xcode 27 ne zaman ve hangi adla var: ÖLÇÜLMEDİ. (2) Varsa Xcode'u açıkça seç (`xcode-select` ya da `setup-xcode`) ve **önce PR derlemesinde dene** (PR'daki iOS işi imzasız derler, TestFlight'a YÜKLEMEZ); Flutter 3.50.0 + pod'ların Xcode 27 ile derlendiği doğrulanmadı, yükseltme `main`'e kör girmesin. (3) 1.1.8 trenine al, Nisan'a bırakma: yoksa `main` kırmızıya döner ve gönderim kapısı kapanır. İlgili: CI'da Flutter 3.50.0 sabit (#979). |
| | #51 | **k-lig'e "Hamle Avı" sekmesi + sekme şeridi YATAY KAYDIRILABİLİR olacak** | **KOŞULA BAĞLI — KOD YOK (27 Kas 2026, kullanıcı kararı).** **Tetik:** Hamle Avı'nda rekoru (en iyi seri > 0) olan üye sayısı **40-50**'ye gelince. **Bugün: 8** (27 Kas 2026, `hamle_avi_stats`, 20 satırın 8'inde `best_streak > 0`; en yüksek seri 12, ortalama 5,0) — tetiğe uzak. **Sayım:** `select count(*) from hamle_avi_stats where best_streak > 0` (admin Hamle Avı kartında `members_with_record`). **Kapsam (kullanıcı sözleri):** *"Bundan sonra gelen sekmeleri üst kısımdaki Puan Ligi, Beyin Ligi yanına sağa-sola scroll edilebilir şekilde konumlayacağız. Beyin Ligi'nin yanındakinin birazı gözükürse kaydırılabilir olduğu anlaşılır."* **Tasarım kuralı:** sekme şeridi yatay kaydırılır (`KLIG_TABS`in üçüncü satırı); şerit içeriği sığdığında bile **bir sonraki sekmenin birazı KESİK görünür** (taşma ipucu — kaydırılabilir olduğunu gösteren tek işaret, ayrı ok/gölge YOK); aktif sekme görünür alana kaydırılır; pencere yine hep Puan Ligi ile açılır (mevcut kural). **Dokunulacak:** `Leaderboard.tsx` (`KLIG_TABS` + şerit) ↔ port ikizi `leaderboard_modal.dart` (`kKLigTabs`; etiket/ikon BİREBİR) — web yarısı hemen, port `[Sonraki sürüm]` taslak; liste/sıralama için sunucu (Hamle Avı rekoru `hamle_avi_stats.best_streak`, tablo istemciye kapalı → yeni RPC + `grant` + `verify-*` kapısı, Beyin Ligi'nin `beyin_ligi_siralama` deseni); mühür/ödül kararı Beyin Ligi'ndeki gibi AYRI verilecek. **SIRALAMA KARARI (27 Kas 2026, kullanıcı; AYNI GÜN İKİ KEZ DEĞİŞTİ — son hâl geçerli):** **birincil ölçüt = REKOR (en iyi seri, `best_streak`)**; **beraberlikte = ÇÖZÜLEN BULMACA SAYISI (yüksek olan üstte)**, sonra `user_id` (sayfalama kararlı kalsın — Beyin Ligi'nin `beyin_ligi_siralama` deseni). Kullanıcı sözü: *"hamle avı rekoru (seriyi) baz alacak. İkincil (beraberlik) çözülen bulmaca sayısı yüksek olana göre"*. (Önce "sayıyı birincil yap" denmişti; aynı gün bu cümleyle tersine çevrildi.) **Neden beraberlik sayacı önemli:** 40-50 kişide seri değerleri çakışır (bugün ortalama 5, en yüksek 12) → ikincil ölçüt sık devreye girecek. **Elenen alternatif: ortalama çözme hızı** — süre yalnızca `hamle_avi_events`te var ve orada `user_id` YOK (anonim, Gizlilik §6 kararı), üyeye bağlamak o kararı bozar; ayrıca bulmaca zorluğu eşit değil (hızlı çözen kolayları seçmiş sayılabilir). **⚠ SAYAÇ VERİSİ BUGÜN YOK:** `hamle_avi_stats` yalnızca `best_streak` + `seen_ids` (GÖRÜLEN — çözülen ve kaçırılan karışık) tutuyor; **çözülen sayısı hiçbir yerde yok ve geçmişe dönük kurtarılamaz** (rekor ise zaten var → sıralamanın ANA ölçütü sayaca BAĞIMLI DEĞİL, yalnızca beraberlik için). **ÖN ADIM — 1.1.8'E ALINDI (kullanıcı: *"Sayacı 1.1.8'e alalım"*), tetiği BEKLEMEDEN. DURUM (27 Kas 2026): ✅ SUNUCU CANLIDA** (migration `20261127094405_hamle_avi_solved`: `solved_ids integer[]` + `hamle_avi_get`/`hamle_avi_report` yeni dönüş/imza, `proacl` ölçüldü = öncekiyle aynı, anon YOK; geri alınan işlemde doğrulandı: çözülen ⊆ görülen, tekrar çağrı sayıyı şişirmiyor, ESKİ 2 argümanlı imza çalışıyor → eski istemciler kırılmaz); **istemci (web + port + Gizlilik metni) 1.1.8 dalında, TEK taslak PR.** ⚠ **Web yarısı TEK BAŞINA `main`'e GİDEMEZ:** Gizlilik §2/§5 metni + "Son güncelleme" tarihi değişiyor ve `legal_text_test.dart` web tarihini okuyor → port metni aynı PR'da değişmeli, yoksa web CI `parite` işi düşer. ⚠ **SEKME gelince (kod bu madde):** Gizlilik §2'deki *"Bu bilgi yalnızca size görünür; k-lig'e ya da lider tablosuna yansımaz"* cümlesi DOĞRU OLMAKTAN ÇIKAR → metin (web + port) sekmeyle aynı PR'da değişmeli. Tasarım: `hamle_avi_stats`'a `solved_count integer not null default 0` kolonu + `hamle_avi_report`a artış parametresi (RPC idempotent ve çevrimdışı kuyruktan tekrar/sırasız çağrılabiliyor → artışı `greatest`/birleşimle değil, **bulmaca kimliği başına bir kez** sayacak biçimde tasarla; aksi halde kuyruk tekrarı sayacı şişirir), web + port ikizi, `grant`/`proacl` kontrolü (RPC imzası değişirse eski imzayı `drop` et). Sayaç açıldığı günden başlar; sekme açıldığında beraberlikler boş sayaçla çözülmesin diye ön adım 40-50 eşiğinden ÖNCE yayına çıkmalı. **AÇIK:** yalnızca ÜYE sayacı var (misafirin sayacı cihazda kalır, listede olamaz). Beyin Ligi kaydı: `docs/decisions/league-system.md` |
| | #56 | **Kelime Avı sonuç ölçümü + admin kartı (Hamle Avı kalıbı) — KALICI ÜRÜN** | **KARAR VERİLDİ: YAPILACAK — SUNUCU CANLIDA (15 Ara 2026: `20261215085634_kelime_avi_events.sql` — tablo `kelime_avi_events` [result found/missed/left/pass, guesses, seconds, streak_before; user_id ve cevap kelimesi YOK] + `admin_kelime_avi_stats`; grant/proacl doğrulandı, kısıtlar rollback'li testle sınandı; pas ölçülür, bulma oranına GİRMEZ). SIRADAKİ: web istemcisi + gizlilik §6 (12) → port ikizi → admin kartı → TESTING/testing-olcum. Tetik gerçekleşti: iOS 1.1.9 yayında (14 Ara 2026, kullanıcı: *"Kelime Avı artık kalıcı bir ürün olarak girdi. Herhalükarda rakamları takip etmek zorundayız. Yapılmayacak diye bir durum yok, sadece App Store yayına çıkmasını bekliyoruz. Sonra kesin yapacağız."*).** (Önceki "ölçüm sonrası karar" çerçevesi KALDIRILDI: yapılıp yapılmayacağı artık açık değil, yalnızca ne zaman.) **Bugün:** Kelime Avı için admin'de yalnızca Huni v2'nin `kelime_avi` sütunu var (cihaz başına İLK başlatma; `20261212104835_funnel_kelime_avi.sql`); oyun SONUÇLARI (çözülen kelime, tahmin sayısı, seri, süre) hiçbir yere kaydedilmiyor, rekor yalnızca cihazda (#54 kararı: *"sunucu kaydı/sıralama YOK → ilk ölçümden sonra karar"*). Hamle Avı'nın ise ayrı kartı var (`HamleAviCard` ↔ `admin_hamle_avi_stats`, `hamle_avi_events`; bkz. `docs/decisions/admin-panel.md` → "Hamle Avı kartı"). **Tetik:** iOS 1.1.9 App Store'da YAYINA çıkınca (Play 14 Ara 11:15'te yayında; iOS onayı bekleniyor) → etki analizi → uygulama. `kelime_avi` sütunu bu arada ilk talebi gösterir ama başlama kararını ETKİLEMEZ. **Kapsam (hepsi ayrı etki analizi ister):** sunucu (olay tablosu + RPC + admin RPC, `grant`/`revoke` disiplini) → web istemcisi → port ikizi (`mobile/app/lib/src/`) → admin kartı → gizlilik metni (yeni kullanıcı verisi: `TermsModal`/`PrivacyModal` + `legal_text_test`) → `TESTING.md`/`testing-olcum.md`. ⚠ Sunucu önce, istemci sonra; port ikizi AYNI PR kuralı. **Bağ:** #54 (Kelime Avı, arşivde), #48 Hamle Avı kartı. Madde kapanınca `docs/decisions/roadmap-arsiv.md`'ye taşınır. |
| | #57 | **Harf tahtasında kelime bulma (Boggle tarzı) — **Harf Ağı**, üçüncü mini oyun + Hamle Avı "Kelimeki oyna" bölümüne** | **WEB YAYINDA (15 Ara 2026, #1056 + #1057); PORT `main`'DE (16 Ara 2026, #1058, Parça 271 — 1.2.0 kesimi, erkene alındı).** SONUÇ ÖLÇÜMÜ (15 Ara, kullanıcı: *"Kelime Avı kalıbıyla yap"*): sunucu CANLIDA (`harf_agi_events` + `admin_harf_agi_stats`), admin kart görünümü preview'da teyit edildi (15 Ara 2026), web istemcisi + admin kartı + Gizlilik §6 (13) taslak PR'da, port ikizi ayrı taslak PR — bkz. `docs/decisions/admin-panel.md` → "Harf Ağı kartı".** 4×4 (en az 3 harf) / 5×5 (en az 4 harf), 5 dk, boy başına rekor, sonuçta bulunan + kaçırılan kelimeler linkli. Önce web, port sonra. Ad **Harf Ağı** 🔠, tahta aralığı 4×4 40–80 / 5×5 50–100. Hamle Avı taşıma: web PR #1056, port ikizi trene. Kelimenin yanında puan parantezde. **Port KARARI (15 Ara 2026, kullanıcı):** web sahada sorunsuz çıkarsa Harf Ağı port ikizi (+ Yardım bölümü, web+port aynı PR) ve Hamle Avı'nın ana sayfa taşınmasının port ikizi (`setup_screen.dart`) **1.2.0'a** biner — kesim muhtemelen **Pazartesi 21 Aralık 2026**. Ölçüm #56 kalıbıyla sonra. Ayrıntı: `docs/decisions/product-backlog.md` → "Harf tahtasında kelime bulma". |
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
| | #17 | Google ile giriş/kayıt | Sunucu → web → mobil; migration BLOKER |
| **İsteğe bağlı** | #5 | k-lig puan grafiği | — |
| | #9 | Admin Üyeler'e "onaylanmamış" filtresi | Gövdesi dondurulmuş arşivde (`roadmap-arsiv-cilt-1.md` → "9.") |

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

⚠ **DURUM (2 Ekim 2026): 1.1.2 (831) İKİ MAĞAZADA YAYINDA** — Play 2 Eki 00:56 TSİ, App Store 2 Eki akşamı (kullanıcı: *"Apple released"*). Mağazadaki paket = `05f1c1f` (koşu #831). Sıradaki sürüm **1.1.3**, kesim **Pazartesi 12 Ekim** (yukarıdaki "1.1.3 treni" tablosu); mobil işler taslak PR olarak bekler. 1.1.2'nin içerik tablosu, kesim kaydı ve gönderim kararları arşivde: `docs/decisions/roadmap-arsiv.md` → "Yedinci taşıma". Kayıt: `surumler.md` → "1.1.2 (831)".

**Yarım oyun hatırlatması (#731) — kök neden DÜZELTİLDİ (1.1.4), ölçüm OKUNDU (8 Ara 2026), izin isteme yeri KARARI BEKLİYOR** (eski başlık: *"1.1.2'den açık kalan tek saha kontrolü"*; aşağıdaki metin tarihçedir): yarım oyun hatırlatması (#731) cihazda HENÜZ GÖRÜLMEDİ (6 Eki: kullanıcıda gelmedi — izin/sürüm/ayar tamam, uygulamayı 19:00'dan önce yeniden açmış olabilir → bu iptal eder, hata DEĞİL; test geçersiz sayıldı, TESTING.md §34 "Bildirim düşüyor" maddesi uygulamayı hiç açmadan yeniden koşulacak) — **8 Eki 2026: ikinci deneme de GELMEDİ** (iPhone, girişsiz YZ oyunu, 8-10 hamle, "← Geri", uygulama kaydırılıp kapatıldı, bir daha AÇILMADI; bu kez iptal açıklaması YOK). Kodda üç aday: (1) iOS'ta izin `denied` ise kart HATIRLAT dese de `requestPermission()` sessizce no-op → `izinVar` false → hiçbir şey kurulmaz (#757 "Bildirimler kapalı" kartı henüz `main`'de DEĞİL); (2) kurma, route pop'unun ARDINDAN async çalışıyor (`host.end()` → izin kartı → `oyundanAyrildi`) — "Geri"den hemen sonra kaydırıp kapatmak kurmadan önce süreci öldürebilir; (3) zaman: ayrılıştan ≥12 sa sonraki İLK 19:00. Cihaz bilgisi (izin durumu · kart çıktı mı · ayrılış saati) kullanıcıdan bekleniyor. **8 Eki: bildirim ayarı AÇIKTI (kullanıcı) → aday 1 büyük ölçüde elendi.** Üçüncü deneme: oyun ekranındayken uygulamadan çıkış (gerçek kullanıcı yolu, `onHide`), ardından kapatma; beklenen **9 Eki 19:00** — **⚠ 9 Eki: üçüncü deneme GEÇERSİZ** (kullanıcı ayrıldıktan sonra oyuna tekrar girip oynadı → sayaç sıfırlandı, hata DEĞİL; bildirim gelmedi çünkü gelmemesi gerekiyordu). **Dördüncü deneme:** 9 Eki ~10:40'ta oyundan çıkıldı, uygulama bir daha AÇILMAYACAK (Odaklanma kapalı); bugünün 19:00'ı ≥12 sa kuralını sağlamıyor (~8 sa) → beklenen **10 Eki 19:00**, 19:30'a kadar gelmezse sorun var sayılır — **⚠ 12 Eki: dördüncü deneme de GELMEDİ (kullanıcı: *"Görmedim"*) → geçerli koşullarda iki başarısızlık (8 Eki + 10 Eki), artık HATA sayılır; kök neden araştırılacak (aday 2: kurma route pop'unun ardından async, ve iOS'ta zamanlanmış yerel bildirimin gerçekten kurulduğu hiç doğrulanmadı)** — **✅ 12 Eki: KÖK NEDEN BULUNDU** (kullanıcı: dört denemenin hepsi *"aynı oyun"*): "aynı oyun bir kez hatırlatılır" kuralı "saat geçtiyse gösterildi" sayıyordu → ilk denemenin saatinden sonra uygulamayı açmak o oyunu kalıcı kilitledi, sonraki denemelerde hiçbir şey KURULMADI. Düzeltme taslak PR (1.1.4 treni, Parça 241) — ilk bildirim 3 Ekim 19:00 bekleniyor (`mobile/TESTING.md` §34). **Etki ölçümü (3 Eki, kullanıcı kararı): telemetri EKLENMEYECEK** — `reminder_set`/`reminder_open` funnel olayları önerildi, *"gerek yok"*. Etki yalnızca vekille izlenir: `game_finishes` mobil `multi_session` + TSİ 19-22 bitişleri (taban ~0-1/gün, atfa yetmez).

**11 Eki 2026 — KARAR DEĞİŞTİ: ölçüm EKLENDİ (kullanıcı: *"Kart gösterildi / kabul edildi / reddedildi olaylarını koymak lazım"*).** Gerekçe: dört denemenin hiçbiri teslim görmedi ve elde tek bir sayı yoktu. Yeni teşhis (kullanıcı, aynı gün): *"ilk giren bildirim ayarlarını açmamış olacak"* — izin kartı yalnızca LOGOYLA çıkışta çıkıyor, yeni gelenin çoğu telefonu bırakarak ayrılıyor (`onHide`), bu yolda kart YOK ve `izinVar` false → hiçbir şey kurulmuyor. Yani hedef kitle (ilk gelen, oyunu yarım bırakan) için hatırlatma tasarım gereği kurulmuyor. Kullanıcı beklentisi de: *"Daha yeni gelen birine bildirim izni işe yaramaz, kimse kabul etmez"*. **Ne yapıldı:** kimliksiz `reminder_events` tablosu (migration `20261011155133` + `…155203`, canlıda) + istemci olayları `card_shown/accept/decline`, `os_granted/os_denied`, `set`, `skip_no_permission` (taslak PR, 19 Ekim treni). **Okuma:** `skip_no_permission` ÷ (`set` + `skip_no_permission`) = izinsiz düşen uygun ayrılışların oranı; `card_accept` ÷ `card_shown` = kabul. `set` > 0 ama bildirim hâlâ gelmiyorsa sorun artık KURMADA değil TESLİMDE (iOS ucu). ⚠ SAYIM, KİŞİ değil (her arka plana gidiş bir ayrılış). **Karar bekliyor:** veri toplanınca izin isteme yerini (oyun içinde, tur 2-3) ya da izinsiz yolu (iOS geçici izin, e-posta) seç — bkz. #46. Admin kartı YAPILMADI (SQL ile okunur). Tabloda kimlik kolonu yok (`anon_id` ilk sürümde açılıp `20261011170500` ile kaldırıldı).

**8 Ara 2026 — `reminder_events` OKUNDU (ajan, canlı Supabase; 24 Eki–8 Ara):** izin kartı Android 24 gösterildi / 4 kabul (%17) / 20 ret; iOS 18 / 1 (%6) / 16. `set` Android 817 · iOS 70; `skip_no_permission` Android 389 · iOS 529 → **izinsiz düşen uygun ayrılış payı Android %32, iOS %88.** ⚠ SAYIM, KİŞİ değil. **Sonuç:** iOS'ta hatırlatma çoğunlukla KURULAMIYOR (izin yok) ve kart kabulü düşük — yeni gelene izin kartı işe yaramıyor (kullanıcının 11 Eki öngörüsü). **Hâlâ ölçülmeyen:** TESLİM — `set` bildirimin cihaza GELDİĞİNİ kanıtlamaz; düzeltmeden sonra ilk bildirimin cihazda görüldüğü kaydı yok. **Karar bekliyor (kullanıcı):** izin isteme yeri (oyun içinde, tur 2-3) mi, izinsiz yol (iOS geçici izin, e-posta) mu — bkz. #46. Karar verilince bu madde kapanır.

⚠ **`mobile-latest` her mobil derlemede ÜZERİNE yazılır** — sıradaki sürüm
adı Play'e yüklenene kadar `main`'e giren her mobil iş bu paketi de
değiştirir (1.0.4/467 dersi, arşivde). Yüklemeden önce indirdiğin `.aab`nin
derleme sha'sını `main`'in başıyla karşılaştır.

**Yayındaki paket:** **Play: 1.1.8 (1029)** = `43d5817` (Published 7 Ara 12:31 TSİ). **App Store: 1.1.8 (1029)** = `43d5817` (7 Ara 23:41 TSİ). İki mağazada da aynı paket yayında. Doğrulama:
`git log --oneline 43d5817..origin/main -- mobile/app mobile/kelimeki_core` (iki mağazada da 1.1.8 = `43d5817`)
(önceki: 1.1.7 (1020) = `8a76826`; 1.1.6 (1002) = `24e0101`; 1.1.5 (982) = `46b7570`; 1.1.4 (933) = `bf550a3`)

**Şu an `main`'de olup mağazada OLMAYAN mobil iş: 1.1.9** (14 Ara 2026). **KESİLDİ — Pazartesi 14 Aralık 2026:** #1019 + #1034 + #1040 + #1042 tek squash'te **#1047** olarak `main`'e girdi (`00b1aae`; art arda squash #1042'de çakıştığı için yığılı birleşim, dördü "#1047 içinde" notuyla kapatıldı; `appVersion`/`pubspec` 1.1.9+1). İçerik: Hamle Avı port ikizi · `move_5` ve `kelime_avi` istemcisi + gizlilik (10)/(11) · Kelime Avı mobil port · Setup ana sayfa mobil ikizi (#55) · YZ seviye metinleri. **Mobil derleme tetiklendi** (`mobile-latest` ezilir, TestFlight'a build gider) — yükleme/versionCode doğrulaması ve iki mağazaya gönderim `mobile/docs/surumler.md` → "1.1.9 — KESİM". Kullanıcının cihazda koşacağı: `mobile/TESTING.md` §1.8 + §41, `mobile/docs/testing-olcum.md` §36 (move_5) + §37 (kelime_avi). Kapanan maddeler (#52 · #54 · #55) `docs/decisions/roadmap-arsiv.md`'ye taşındı.

- **Harf Ağı karşılama penceresinde 4×4 / 5×5 kutuları küçüktü (16 Ara 2026, kullanıcı iPhone TestFlight 1.2.0 ekran görüntüsü; taslak PR #1081, 1.2.1 — tarih ucu açık).** Web `grid-cols-2` (her kutu satırın yarısı), uygulamada kutu yazı genişliğine büzülüyordu: `TapTarget` çocuğu `Align(widthFactor: 1)` ile sardığından `Expanded`in sıkı sınırı yalnız DOKUNMA kutusuna uygulanıyor, çizilen `Container` küçük kalıyor ("Rekor 22" kenara yapışıyordu). Düzeltme `harf_agi_screen.dart` `_sizeOption` `width: double.infinity`; kapı `harf_agi_screen_test` (çizilen kutuyu ölçer). **Tarama (16 Ara 2026): aynı kusur başka yerde YOK** — `lib/src`te 45 `TapTarget` kullanımının her birinin çocuk türü + ebeveyni okundu. Çizilen kutu (Container/NeoButton) taşıyanlar ya bilerek doğal boyutlu (Giriş düğmesi, `KPill`, `_miniButton`, ilan hapı) ya da içi `Row`(max)/`width: double.infinity` ile zaten dolduruyor (mod kartları, Hamle Avı girişi, Rastgele ilan boş durumu, Kelime Avı klavye tuşları). Geri kalan 30'u çıplak metin/ikon/logo bağlantısı. Kural: **`TapTarget` çocuğu tam genişlik OLMALIYSA `width: double.infinity` ver; dokunma kutusunu değil ÇİZİLEN kutuyu ölç.**
- **Hedefli code review — 5 Eyl 2026 → 16 Ara 2026 (kapsam: HEPSİ, kullanıcı kararı 16 Ara; 552 commit, ~70 bin satır; AŞAMALI).** Sıra: (1) `supabase/` güvenlik — **YAPILIYOR**, (2) `supabase/functions`, (3) web `src/` veri akışı, (4) `mobile/` + web↔port parite, (5) `scripts/` + CI. **Aşama 1 bulguları (canlı Supabase, salt okuma):** (a) `_km_shadow_check` SECURITY DEFINER ve `anon` + `authenticated` EXECUTE'u AÇIK, gövdede yetki kontrolü YOK → herkes `move_shadow_coverage`/`move_shadow_diffs` ölçüm tablolarına satır yazabilir (parite ölçümünü zehirler/şişirir). `submit_move` da definer (owner postgres) olduğundan istemci EXECUTE'unu kaldırmak güvenli. **✅ UYGULANDI (16 Ara 2026, kullanıcı onayıyla): migration `20261216195802_km_golge_yardimcisi_istemci_yetkisi_kapat` canlıda; önce işlem-içi deneme + ROLLBACK (anon/authenticated reddedildi), sonra uygulandı; ACL artık yalnız `postgres` + `service_role`; `verify-sql-engine-parity` geçti. Geri alma: `grant execute on function public._km_shadow_check(uuid,integer,integer,jsonb,jsonb,jsonb,integer,jsonb,jsonb,jsonb) to anon, authenticated;`. Cihazda doğrulandı: canlı oyunda hamle normal çalıştı (16 Ara 2026, kullanıcı).** (b) `admin_game_activity_series` / `admin_game_duration_summary` / `admin_push_version_breakdown` `anon`a EXECUTE açık ama gövde `is_admin()` ile korunuyor → açık YOK, yalnız derinlik savunması (revoke önerilir). (c) 9 telemetri tablosunda (`tutorial_events`, `signup_events`, `game_starts`, `guest_visits`, `device_visits`, `hamle_avi_events`, `harf_agi_events`, `kelime_avi_events`, `reminder_events`) `anon` INSERT politikası `with check (true)` — hız sınırı yok; ölçüm zehirleme/şişme riski (tasarım kararı: kimliksiz tablolar; kısıt/uzunluk denetimi ölçülmedi). (d) Advisor: 3 `SECURITY DEFINER` view (`leaderboard`, `player_stats`, `player_stats_overall` — bilinen/ölçülmedi), 17 fonksiyonda mutable `search_path` (çoğu saf `_km_*`), `pg_net` public şemada, Auth: OTP süresi >1 sa ve sızmış-parola koruması KAPALI (panel ayarı, kod değil). Anon'a tam tablo yetkisi (select/insert/update/delete) eski tablolarda duruyor ama hepsinde RLS AÇIK ve politikalar `auth.uid()`/`is_admin()` ile sınırlı → açık yok (ek olarak `online_game_secrets`: yetki var, politika SIFIR = fiilen kapalı).
- **Code review aşama 2 — `supabase/functions` (16 Ara 2026, salt okuma; hiçbir şey değiştirilmedi).** ✅ `verify_jwt:false` envanteri canlıyla BİREBİR (8/8: inbound-email, notify-turn-timeout-surrender, notify-deadline-warnings, notify-friend-request-reminders, notify-welcome, notify-admin-alerts, notify-your-turn, sweep-unconfirmed-accounts). ✅ JWT'li fonksiyonlar kendi içinde de yetkiliyor (admin-send-message/feedback-reply/notify-account-(un)banned `is_admin()`; notify-game-invite kurucu kontrolü; notify-friend-request satırın `pending` olması; play-ai-turn katılımcı kontrolü; delete-my-account çağıranın kendi JWT'si). **Bulgular:** (1) **`CRON_SECRET` kapısı fail-OPEN ve fiilen KAPALI:** beş fonksiyonda `if (CRON_SECRET && Authorization !== …)` — sır tanımsızsa kontrol yok; canlı `cron.job` kayıtları (5 iş) HİÇ `Authorization` başlığı göndermiyor, dolayısıyla sır tanımlı olsaydı işler 401 alırdı → sır büyük olasılıkla TANIMSIZ ve `notify-deadline-warnings` / `notify-friend-request-reminders` / `notify-admin-alerts` / `sweep-unconfirmed-accounts` URL'yi bilen herkesçe tetiklenebilir. Etki düşük-orta: hepsi DB durumundan iddia/pencere ile idempotent (çift e-posta beklenmiyor, ölçülmedi), ama admin uyarı e-postası ve süpürme zamanlaması dışarıdan tetiklenebilir. ⚠ **DOĞRU SIRA (yanlış sırada TÜM cron'lar kırılır):** önce Vault'a sır + cron komutlarına `Authorization: Bearer` ekle ve doğrula, SONRA fonksiyonları fail-closed yap (`if (!CRON_SECRET || …) 401`) ve redeploy (verify_jwt: false KORU). Şu an YAPILMADI, kullanıcı kararı bekliyor. (2) `notify-your-turn` (+ muhtemelen `notify-turn-timeout-surrender`) kapısız: bir oyunun UUID'sini bilen (yani katılımcı) herkes sırası gelene sınırsız "Sıra sende!" push'u yollatabilir (hedef canlı durumdan, `tag` bildirimleri birbirinin yerine geçirir → rahatsızlık, veri sızıntısı YOK). Düzeltme DB tetikleyicisi + fonksiyon birlikte değişir (paylaşılan sır). (3) `send-random-reminder` anahtarı kaynakta `KEY_PLACEHOLDER`; canlıda gerçek anahtarla deploy edildiği varsayımı DOĞRULANMADI (sırrı konuşmaya düşürmemek için canlı kaynak çekilmedi). Güvenli doğrulama: kullanıcı kendi makinesinden `x-reminder-key: KEY_PLACEHOLDER` ile çağırıp 401 almalı. (4) Karşılaştırmalar `!==` (sabit-zamanlı değil) — düşük; `inbound-email` zaten `secretMatches` kullanıyor.
- **🔴 Code review aşama 3 — KRİTİK BULGU: herkes kendini yönetici yapabilir (16 Ara 2026, canlıda ÖLÇÜLDÜ, geri alınan işlemle; yönetici sayısı hâlâ 1/160, kötüye kullanım izi YOK).** `profiles.is_admin` kolonu `authenticated`'a UPDATE'e açık, `profiles_update_self` politikası yalnız `auth.uid() = id` kontrol ediyor (kolona bakmıyor), tabloda `is_admin`i koruyan TRIGGER YOK (korumalı olanlar: `signup_utm_source`, `chat_rules_*`, `marketing_consent_at`) ve `is_admin()` doğrudan bu kolonu okuyor. Giriş yapmış herhangi bir kullanıcı `PATCH /rest/v1/profiles?id=eq.<kendi id>` ile `{"is_admin": true}` yazınca yönetici olur → üye e-postaları (`admin_list_members`), geri bildirim/destek kutusu, ban/unban, admin mesajı, sohbet raporları. Migration geçmişinde bu kolon HİÇBİR zaman korunmamış (5 Eylül güvenlik geçişi kaçırdı). **Önerilen düzeltme (istemci davranışı DEĞİŞMEZ):** `BEFORE INSERT OR UPDATE` trigger'ı (SECURITY INVOKER) — `current_user in ('authenticated','anon')` ise `new.is_admin := old.is_admin` (INSERT'te `false`); `postgres`/`service_role`/definer RPC'ler etkilenmez. İstemciler `is_admin` yazmıyor (`updateProfile` alan listesinde yok). Önce işlem-içi deneme + ROLLBACK, sonra uygula. **✅ KAPATILDI (16 Ara 2026, kullanıcı onayıyla): migration `20261216201423_profiles_is_admin_istemciden_korunur` canlıda (`trg_keep_profile_is_admin`, SECURITY INVOKER); önce işlem-içi deneme + ROLLBACK, uygulamadan sonra aynı istemci denemesi tekrarlandı → `is_admin()` false kaldı, normal profil güncellemesi çalışıyor, yönetici sayısı 1 (kullanıcı: tek yönetici kendisi → kötüye kullanım YOK). Geri alma: `drop trigger trg_keep_profile_is_admin on public.profiles;`. Cihazda profil alanı kaydı doğrulanacak.** Ek şüphe (ÖLÇÜLMEDİ, sıradaki): `online_games_update_creator` (kurucu kendi oyununun TÜM kolonlarını güncelleyebiliyor mu), `games_insert_self` (skor şişirme; `games_score_integrity_checks` var), `push_tokens_update_own`.
- **iPad'de Setup alt ekranında "← Geri" yazısı ALTTAN KESİK görünüyor (16 Ara 2026, kullanıcı TestFlight 1.2.0 (1081) iPad ekran görüntüsünden bildirdi; iPhone'da SORUNSUZ).** **KARAR (kullanıcı): ACİL DEĞİL, 1.2.0'a yetişmez, bir SONRAKİ sürümde düzeltilir** (= 1.2.1, tarih ucu açık; taslak PR #1081) — gerekçe: iPad kullanıcıları azınlık. **Kök neden (16 Ara 2026, ölçüldü):** `SetupLogo`un `Stack`i varsayılan `hardEdge` kırpıyor ve etiketin satır kutusu kutunun alt sınırında BİTİYOR (testte 69,2 = 69,2; 820×1180, 1194×834, 1376×1032 hepsinde) — gerçek cihazda glif çizimi sınırı alt-piksel aşınca alt kenar kesiliyor. Web ETKİLENMEZ (820×1180'de ölçüldü, etiket akış dışı, kırpan ata yok). **Düzeltme (taslak PR, sonraki sürüm treni):** `setup_mode_cards.dart` `Stack(clipBehavior: Clip.none)`; kapı: `ipad_layout_test` kurulum testi. Cihazda doğrulanacak: iPad TestFlight, YZ + Canlı alt ekranı.

- ✅ **[KESİLDİ 16 Ara 2026 — 1.2.0, 21 Ara'dan ERKENE ALINDI (kullanıcı); aşağıdaki 1.2.0 maddelerinin HEPSİ `main`'de, tarihsel]** #1052 (`09bc765`, sürüm 1.2.0+1) · #1055 (`52beb04`) · #1058 (`68faacb`) · #1061 (`79be478`) · #1076 (`8557c9e`: #1065 #1068 #1070 #1073 #1075) · #1077 (`8db2ca9`: #1062 + #1063, Gizlilik §6 (13) birlikte). Mağazada 1.2.0 henüz YOK (TestFlight build'i + Play `.aab` bekleniyor); kayıt: `mobile/docs/surumler.md` → "1.2.0 — KESİM". **Bir sonraki mobil iş taslak PR olarak 1.2.1 trenini bekler.** **KARAR (16 Ara 2026, kullanıcı): sıradaki sürüm 1.2.1 (1.3.0 DEĞİL); yayın tarihi BELİRLİ DEĞİL, ucu açık — iki güncelleme 2 gün arayla geçti, ACİL bir şey çıkmazsa bir süre yeni sürüm gönderilmeyecek. Haftalık Pazartesi kesimi bu süre için BEKLETİLİR; mobil işler taslak PR olarak birikir, merge edilmez.**

- **1.2.0'a binecek (15 Ara 2026, taslak PR, kesim Pazartesi): Kelime Avı sonuç ölçümü — port yarısı (ROADMAP #56).** `data/kelime_avi_api.dart` (`KelimeAviGateway` + `kelimeAviEventRow`) + `kelime_avi_screen.dart` çağrıları (found/missed/left/pass) + Gizlilik §6 (12) (`legal_modals.dart`, `legal_text_test.dart`; "on iki durumda", son güncelleme 15 Aralık 2026). Web yarısı AYNI dalda (`kelimeAviApi.ts` + `LegalContent.tsx`) — metin web↔port aynı olmak zorunda, ayrı yayınlanamaz. Sunucu 15 Ara'dan beri canlı (`20261215085634_kelime_avi_events.sql`). Not: #1052 ([Sonraki sürüm], Setup başlığı/Geri/ana sayfa başlık rengi) de aynı trende biner.

- **Sonraki sürüme binecek (15 Ara 2026, taslak PR — kesim 21 Ara):** alt sekme "Son Oynananlar" → **"Bitenler"** (YZ + Arkadaşınla; `live_games_tab.dart`, `setup_screen.dart`). Web yarısı `claude/eager-sagan-1llg8s`te, hemen gider; port yarısı `claude/bitenler-sekme-port`, MERGE EDİLMEZ.
- **Hamle Avı düğmesinden "YENİ" balonu kalktı (16 Ara 2026, kullanıcı; taslak PR — sonraki sürüm treni).** Web yarısı #1072 (`main`'e girer girmez canlı); mobil: `setup_screen.dart` `_AviGirisi.badgeKey` nullable + `setup_screen_test`. Kelime Avı'nın balonu durur. Cihaz kontrolü gerekmez. `mobile/docs/parca-log.md` → Parça 272.
- **Ana sayfa ayırıcı başlıkları ("Kelimeki oyna", "Ya da bir mini oyun dene") 10 → 11 (16 Ara 2026, kullanıcı; taslak PR — sonraki sürüm treni).** Web yarısı #1074; mobil: `setup_mode_cards.dart` `SetupDivider`. Cihaz kontrolü gerekmez. `mobile/docs/parca-log.md` → Parça 273.

- ✅ **[KESİLDİ 14 Ara 2026 — #1047 içinde, yukarıya bak; aşağısı tarihsel]** **1.1.9'a binecek (7 Ara 2026, taslak PR #1019, **1.1.9 kesim tarihi BELİRSİZ** — kullanıcı, 8 Ara 2026: *"Biriken düzeltme/geliştirmelere göre bakacağız. Şu anda kesin bir tarih yok."*) — Hamle Avı: bilinemeyen bulmacada doğru hamle SİLİK taşlarla + "Bir daha gösterme" işaretliyken oyun kendiliğinden başlamaz (kullanıcı):** web `Board.hintTiles` + `HamleAvi` (`introCompact`), port `board_widget.dart` `hintTiles` + `hamle_avi_screen.dart` (Parça 267). Doğru hamle artık taslak taş olarak YERLEŞTİRİLMİYOR (rafı/tahtayı kirletmiyor, dokunulamaz). `appVersion` + `pubspec` 1.1.9'a yükseltildi (Apple 1.1.8'i onayladı, o numaraya build alınmaz). Cihazda: `mobile/TESTING.md` §35.

- **1.2.0'a binecek (15 Ara 2026, taslak PR `[Sonraki sürüm]`, kesim muhtemelen Pazartesi 21 Ara): Harf Ağı mobil portu + Hamle Avı "Kelimeki oyna" bölümüne (ROADMAP #57, Parça 271).** `util/harf_agi.dart` + `storage/harf_agi_store.dart` + `ui/harf_agi/harf_agi_screen.dart`; Setup'ta `setupModeCards(hamleAvi:)` + `_MiniOyunlar` (Kelime Avı + Harf Ağı); Yardım "Harf Ağı" bölümü web `HelpModal.tsx` + port `help_modal.dart` AYNI PR'da (web yarısı da bu PR'la gider). **Koşullu:** kullanıcı kararı — web sahada sorunsuzsa. #1052 ve #1055 ile `setup_screen.dart`'ta çakışma beklenir (Parça 271 → "Birleşme notu"). Cihazda: `mobile/TESTING.md` §43.
- **1.2.0'a binecek (16 Ara 2026, taslak PR, kesim 21 Ara):** Setup mobil — Zorluk butonlarının (Kolay/Normal/Zor) yazısı 11 → 12 (`setup_screen.dart` `_zorlukBtn`; web ikizi aynı gün `main`'de, `Setup.tsx` `text-[12px]`).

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


- **1.2.0'a binecek (16 Ara 2026, taslak PR, kesim 21 Ara):** Canlı oyun formu — "Aşağıdan bir arkadaşını seç"e basınca arkadaş listesi kutusunun ALTI ekranın altına oturur (`live_game_create_form.dart` `_scrollToList` alignment 0.02 → 0.98), "Davet Gönder / Vazgeç" görüşte kalır. Web ikizi aynı gün (`LiveGameCreateForm.tsx` `block: 'end'`).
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

**GitHub güvenlik ayarları (16 Ara 2026, kullanıcı yaptı, ekran görüntülerinden OKUNDU):** Secret Protection + Push protection zaten AÇIKTI. Bu tarihte AÇILDI: Private vulnerability reporting (varsayılanlar: CWE zorunlu değil, günlük limit 10), Dependency graph, Dependabot alerts. **Bilerek KAPALI:** Dependabot security/version updates (otomatik PR = Vercel günlük 100 dağıtım kotası + gürültü; önce alert'lere bak), AI Scan (AI kredisi), CodeQL (Actions süresi). Push protection yeni sızıntıyı engeller, yukarıdaki iki ESKİ Firebase uyarısını yakalamaz. **Dependabot ilk tarama (16 Ara 17:48): 38 açık / 15 kapalı uyarı, görülenlerin HEPSİ `Development` kapsamı (vite, sharp, postcss, cross-spawn, fast-uri, launch-editor…; 1 Critical = cross-spawn, Windows'a özgü). `npm audit --omit=dev` = 0 açık → yayına giren pakette açık YOK; derleme Linux'ta koşuyor, vite açıkları yalnız `npm run dev` sunucusunu etkiler. Karar (kullanıcı onayladı): ACİL DEĞİL, uyarıları tek tek kapatma, security updates AÇMA. İsteğe bağlı sakin gün işi: taslak PR'da `npm audit fix` (kırıcı olmayan) + build/lint/test; vite büyük sürüm atlamasını atla.**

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
- **Code review aşama 3 (devam) — üç "kimlik alanı" açığı KAPATILDI (16 Ara 2026, kullanıcı onayıyla).** Migration `20261216202301_istemci_kimlik_alanlari_korunur` canlıda: `trg_keep_friend_request_identity` (`friend_requests`: `user_id`/`friend_id`/`created_at`), `trg_keep_game_invite_identity` (`game_invites`: `id`/`online_game_id`/`invitee_id`/`created_at`), `trg_keep_online_game_core` (`online_games`: `status`/`slots`/`player_count`/`created_by`/`listing`). Üçü `BEFORE UPDATE`, SECURITY INVOKER; yalnız `current_user in ('authenticated','anon')` için eski değeri korur (definer RPC'ler, `postgres`, `service_role` etkilenmez). Önce işlem-içi deneme + ROLLBACK, uygulamadan sonra aynı istemci denemeleri tekrarlandı: meşru kabul (`status`) çalışıyor, kimlik/çekirdek alanlar değişmiyor. Yönetici sayısı 1. Geri alma: `drop trigger trg_keep_friend_request_identity on public.friend_requests; drop trigger trg_keep_game_invite_identity on public.game_invites; drop trigger trg_keep_online_game_core on public.online_games;`. **Cihazda doğrulanacak:** arkadaşlık isteği kabulü + canlı oyunda hamle. Kalan: `games` INSERT self (skor şişirme), `push_tokens`.
- **Code review aşama 3 (kapanış, 16 Ara 2026, salt okuma).** ✅ `push_tokens`: dört politikanın hepsi `auth.uid() = user_id` (UPDATE'te `with check` de var), `platform` CHECK'li → açık YOK. ⚠ `games` INSERT (tasarım sınırı, düzeltme ÖNERİLMİYOR): `games_insert_self` yalnız `auth.uid() = user_id` istiyor; CHECK'ler yalnız aralık (`>= 0`, `rank` 1..player_count, `result` listesi), satırın gerçek bir oyundan geldiğini kanıtlayan bir şey yok. Yerel/YZ oyun sonucu istemcide hesaplandığı için giriş yapmış biri kendi adına uydurma galibiyet/skor yazıp k-lig puanı (`games_award_league_rewards` AFTER INSERT) ve lider tablosunu şişirebilir. Etki yalnız kendi sıralaması + lider tablosu görünürlüğü (başkasının verisine dokunmaz). Gerçek çözüm sunucu tarafı oyun doğrulaması (yerel oyunu sunucuda yeniden oynatmak) = büyük iş; Canlı oyunlar zaten `submit_move` ile sunucuda doğrulanıyor. Karar bekliyor: kabul et (önerilen) ya da lider tablosuna yalnız Canlı oyunları say.
- **Code review aşama 4 — mobil + web↔port parite (16 Ara 2026, salt okuma, BULGU YOK).** `kelimeki_core` Dart testleri: 6.926 kontrol, 0 hata. `generate-golden-vectors` yeniden üretildi → `git status` TEMİZ (fixture'lar web motoruyla birebir). `mobile/app` tam test paketi: 1.437 test, hepsi geçti (parite testleri dahil). `mobile/app/lib` + `kelimeki_core/lib` + `src/` içinde gömülü sır/`service_role`/özel anahtar/düz `http://` taraması: eşleşme YOK. Not: bu taramada tarayıcı tarafı sunucu davranışı (RLS, trigger) Aşama 1-3'te ölçüldü; cihaz-içi doğrulama (iPad "← Geri", Harf Ağı) TestFlight derlemesi bekliyor.
- **Code review aşama 5 — scripts + CI (16 Ara 2026, salt okuma, BULGU YOK; tek düşük not).** 5 iş akışı tarandı. `pull_request_target` YOK (fork PR'ı gizli bilgiye erişemez); `mobile-build.yml`in yayın/yükleme adımlarının hepsi `github.event_name != 'pull_request'` ile kapılı; `permissions` yalnız gereken işlerde ve `contents: write`. Sırlar yalnız `secrets.*` üzerinden (düz metin yok). Düşük not: eylemler `@v<N>` etiketine sabit, commit SHA'ya DEĞİL (etiket taşınırsa tedarik zinciri riski; Dependabot GitHub Actions güncellemesi açıksa kabul edilebilir). Önceki aşamalardaki 9 doğrulayıcı betik (lint, auth-user-identity, error-messages, chunk-reload, sw-update-loop, tutorial-script, swap-invariants, edge-engine-parity, league-points) geçti.
- **Hedefli code review KAPANDI (16 Ara 2026).** Düzeltilen: `_km_shadow_check` istemci erişimi · `profiles.is_admin` kendini yönetici yapma (KRİTİK) · üç kimlik-alanı açığı. Karar bekleyen: CRON_SECRET fail-open (sıra: Vault sırrı + cron başlığı → sonra fail-closed), `notify-your-turn` kapısı, `send-random-reminder` anahtar kontrolü, `games` INSERT skor şişirme (kabul önerilir), panel ayarları (OTP süresi, sızmış-parola koruması).
- **CRON_SECRET ön ölçümü (16 Ara 2026, salt okuma; hiçbir şey değiştirilmedi).** 5 cron işi aktif, son 3 günde `cron.job_run_details` hepsi `succeeded` (not: bu yalnız `net.http_post`un SIRAYA alındığını gösterir, fonksiyonun sonucunu DEĞİL). `net._http_response` (son ~6 sa): 78 × HTTP **200**, **0 × 401** → sır canlıda gerçekten TANIMSIZ (tanımlı olsaydı başlıksız cron 401 alırdı); fail-closed'a geçmeden önce Vault sırrı + `Authorization: Bearer` şart. ⚠ Yan bulgu: 15 yanıt `Timeout of 5000 ms` (`status_code` null; çoğu :00/:15/:30 dilimleri → 15 dk'lık işler). `net.http_post` varsayılan zaman aşımı 5 sn; fonksiyon sunucuda çalışmaya devam eder ama yanıt görünmez. Sıra gelince cron komutlarına `timeout_milliseconds := 60000` eklenmeli (sweep'te zaten var). Hangi işin zaman aşımına düştüğü henüz ayrıştırılmadı.
- **CRON_SECRET adım 1-2 UYGULANDI (16 Ara 2026, kullanıcı onayıyla): Vault sırrı `cron_secret` oluşturuldu (64 hane, değer HİÇBİR yere yazılmadı/gösterilmedi) + 5 cron komutu `Authorization: Bearer <vault>` ve `timeout_milliseconds := 60000` ile güncellendi** (migration `20261216203555_cron_authorization_basligi_ve_zaman_asimi`). Fonksiyonlar henüz başlığa bakmıyor → davranış aynı olmalı; sonraki 15 dk'lık koşudan sonra `net._http_response`ta 200 görülmeli. **SIRADAKİ (ayrı onay):** (a) Edge Function secret'ı `CRON_SECRET`i AYNI değerle tanımla (değer Vault'tan okunup panelden elle girilmeli — sohbete düşürme), (b) 5 fonksiyonu fail-closed yap + redeploy (`verify_jwt:false` KORU), (c) başlıksız çağrı 401 / başlıklı 200 doğrula. Geri alma: cron komutlarını eski hâle `cron.alter_job` ile döndür; fonksiyon için önceki sürümü yeniden deploy et.
- **CRON_SECRET adım 1-2 DOĞRULANDI (16 Ara 2026 20:45 UTC):** yeni komutlarla ilk 15 dk'lık koşu (`notify-deadline-warnings`, `notify-admin-alerts` scan) ikisi de HTTP 200 döndü, zaman aşımı yok. Vault başlığı çalışıyor.
- **CRON_SECRET KAPATILDI (16 Ara 2026 ~21:00 UTC, kullanıcı panelden `CRON_SECRET`i Vault değeriyle girdi; `create_edge_function_secret` aracı Supabase tarafından geçici KAPALIydı).** Doğrulama: başlıksız `notify-admin-alerts` çağrısı → **401 "Yetkisiz"**; 21:00 cron koşuları (`notify-deadline-warnings`, `notify-admin-alerts` scan) Vault başlığıyla → **200**. Kod `if (CRON_SECRET && …)` olduğundan sır tanımlanınca kapı kendiliğinden zorunlu oldu. **Henüz koşmayan işler doğrulanacak:** `sweep-unconfirmed-accounts` (:25), `notify-admin-alerts-daily` (06:00 UTC), `notify-friend-request-reminders` (08:00 UTC) — ertesi sabah `net._http_response`ta 401 olmamalı. **Açık kalan (düşük):** fail-closed redeploy (sır SİLİNİRSE kapı sessizce açılır) ve `notify-your-turn` / `notify-turn-timeout-surrender` kapısı. ⚠ `CRON_SECRET`i döndürürken (rotasyon) Vault `cron_secret` AYNI anda güncellenmeli, yoksa 5 cron 401 alır.
- **Cihaz doğrulaması TAMAM (17 Ara 2026, kullanıcı: "üç cihaz kontrolünü yaptım, sorun yok"):** arkadaşlık isteği kabulü, canlı oyunda hamle, profil alanı kaydı — dört yeni trigger (`trg_keep_profile_is_admin`, `trg_keep_friend_request_identity`, `trg_keep_game_invite_identity`, `trg_keep_online_game_core`) ve cron başlığı değişikliği sonrası normal çalışıyor. CRON_SECRET ön koşuları: 17 Ara 04:48 UTC'ye kadar 57 yanıtın hepsi 200 (sweep 8/8, 15 dk'lık işler 31/31); 06:00 ve 08:00 UTC günlük işleri henüz koşmadı, doğrulanacak.
- **`send-random-reminder` anahtar kontrolü TAMAM (17 Ara 2026) — AÇIK YOK.** Canlıda `dry_run:true` + boş `user_ids` ile, DB'den (`net.http_post`) iki deneme: JWT'siz → gateway 401 (`verify_jwt` açık); herkese açık anon JWT + `x-reminder-key: KEY_PLACEHOLDER` → **HTTP 410 "Bu tek seferlik fonksiyon kullanıldı ve kapatıldı."** Yani canlı sürüm KAPATILMIŞ tek seferlik bir sürüm, repodaki kaynakla (`KEY_PLACEHOLDER`) aynı değil, ve hiçbir şey göndermez. Repodaki dosya yalnız bir şablon. İstenirse fonksiyon canlıdan silinebilir (zorunlu değil).
- **Auth OTP süresi 86400 → 3600 sn (17 Ara 2026, kullanıcı panelden yaptı).** Karar verisi: son 90 günde onaylanan 100 hesabın 98'i onay e-postasını ≤15 dk'da, 2'si 6-24 sa arasında açmış (1-6 sa arası 0) → 1 saat %98'i etkilemiyor; 2 geç onaylayan "süresi doldu" görürse e-postayı yeniden ister. Mevcut 24 sa pencerenin riski değerlendirildi: DÜŞÜK (linkler tek kullanımlık, saldırgan önce gelen kutusuna erişmeli). Yalnız YENİ gönderilen e-postaları etkiler. **Sızmış-parola koruması:** proje FREE planda; özellik Pro+ olabilir → panelde yoksa yapılacak bir şey yok (karar: Pro'ya geçme gerekçesi değil).
- **Sızmış-parola koruması KAPANDI (17 Ara 2026, kullanıcı panelde doğruladı): yalnız Pro+ planda var, proje FREE → yapılmayacak.** Pro'ya geçiş gerekçesi değil. Yeniden açılma koşulu: plan zaten Pro'ya geçerse anahtarı aç.
- **`notify-your-turn` incelemesi (17 Ara 2026, salt okuma; hiçbir şey değiştirilmedi).** Çağıranlar (canlı `pg_proc`): `_notify_your_turn` (trigger `online_game_states_notify_turn`, `AFTER UPDATE OF current`), `_notify_game_started` (`started:true`), ve aynı sınıftan `_notify_welcome_email` → `notify-welcome`, `check_turn_timeout` → `notify-turn-timeout-surrender`. Hepsi `verify_jwt:false` uçlarına `net.http_post` ile BAŞLIKSIZ (yalnız Content-Type) çağırıyor. **Risk:** fonksiyonda kapı YOK; `online_game_id` (UUID) bilen herkes, sırası gelen insan oyuncuya sınırsız "Sıra sende!" push'u yollatabilir. Hedef/metin gövdeden DEĞİL canlı durumdan geldiği için veri sızıntısı ve keyfi içerik YOK; `tag: sira:<oyun>` aynı oyunun bildirimini ÜSTÜNE yazar (birikmez) ama her çağrı yine titretir/ses çıkarır. Düşük etki. Trigger'daki 10 dk bastırması YALNIZ trigger yolunu korur, doğrudan HTTP çağrısını korumaz. **Ayrı ve daha önemli bulgu:** `_notify_your_turn` ve `_notify_game_started` `net.http_post`u HATA YAKALAMADAN çağırıyor (`exception` bloğu YOK) → pg_net/Vault arızası `submit_move`un transaction'ını (HAMLEYİ) düşürebilir. `check_turn_timeout` zaten yakalıyor. **Önerilen düzeltme (sıra şart):** (1) iki trigger fonksiyonuna `Authorization: Bearer <vault cron_secret>` + `exception when others then null` ekle (fonksiyon henüz başlığa bakmıyor → davranış aynı; hata artık hamleyi düşürmez); (2) canlıda bir hamle ile doğrula; (3) `notify-your-turn`e `CRON_SECRET` kapısı ekle + redeploy (`verify_jwt:false` KORU); (4) başlıksız 401 / hamlede push gelir. Aynı desen sonra `notify-welcome` ve `notify-turn-timeout-surrender` için. Kullanıcı kararı bekliyor.
- **notify-your-turn adım 1 UYGULANDI (17 Ara 2026, kullanıcı onayıyla): migration `20261217052134_notify_your_turn_baslik_ve_hata_yakala`.** `_notify_your_turn` ve `_notify_game_started` artık `Authorization: Bearer <vault cron_secret>` gönderiyor ve `net.http_post`u `begin … exception when others then null` içinde çağırıyor → bildirim arızası hamleyi/oyun başlangıcını DÜŞÜRMEZ. Gövde önceki sürümle birebir aynı; `security definer`, `search_path=public`, ACL (`postgres`+`service_role`) korundu. Önce işlem-içi deneme + ROLLBACK: tetikleyici çalıştı, `net.http_request_queue` 0→1, kalıcı değişiklik yok. Fonksiyon henüz başlığa BAKMIYOR → davranış aynı. **Sıradaki:** (2) canlıda gerçek bir hamleyle push geldiğini doğrula; (3) `notify-your-turn`e `CRON_SECRET` kapısı + redeploy (`verify_jwt:false` KORU). Geri alma: 20260830194913 ve 20261004101213 migration'larındaki eski fonksiyon tanımları.
- **notify-your-turn adım 2 DOĞRULANDI (17 Ara 2026 05:27 UTC, kullanıcı iki test hesabıyla gerçek canlı oyun açtı).** Yeni başlıklı tetikleyicilerle: oyun başlangıcı (`_notify_game_started`) → HTTP 200 `{"ok":true,"pushed":1,"reason":"started"}`; ilk hamle (`_notify_your_turn`) → HTTP 200 `{"ok":true,"pushed":2}`. Hamleler normal kaydedildi (05:27:35, 05:28:53). İkinci hamlede yanıt satırı YOK — beklenen: trigger'ın 10 dk spam bastırması (hedef az önce hamle yapmış). **Sıradaki (ayrı onay):** adım 3 — `notify-your-turn`e `CRON_SECRET` kapısı + redeploy (`verify_jwt:false` KORU, deploy öncesi `list_edge_functions` ile oku); sonra başlıksız çağrı 401, yeni hamlede push gelir.
- **"Sıra sende" push CİHAZDA DOĞRULANDI (17 Ara 2026 05:40 UTC, kullanıcı).** Ironman uygulaması arka plandayken T2 hamle yaptı → sunucu HTTP 200 `{"ok":true,"pushed":2}`, bildirim **hem iOS hem Android'de** kilit ekranına düştü. İlk denemede (05:27) uygulama AÇIKKEN bildirim görünmemişti: bu hata değil, uygulamada ön plan gösterimi yok (`mobile/app/lib/src/data/push_gateways.dart` yalnız `onMessageOpenedApp`/`getInitialMessage` dinliyor; iOS/Android ön planda sistem bildirimi göstermez) — durum oyun ekranında canlı güncellendiği için bilinçli olabilir; değişiklik istenirse ayrı iş. Başlıklı tetikleyici (adım 1) cihazda onaylandı → adım 3 (kapı) için ön koşul tamam.
- **notify-your-turn adım 3 UYGULANDI VE DOĞRULANDI (17 Ara 2026, kullanıcı onayıyla): Edge Function v7, `verify_jwt:false` KORUNDU (deploy öncesi `list_edge_functions`la okundu), `CRON_SECRET` kapısı FAIL-CLOSED** (sır tanımsızsa da 401). Doğrulama (var olmayan oyun UUID'siyle, kimseye push gitmedi): başlıksız → **401**, yanlış başlık → **401**, Vault başlığı → **200** `not_active`. Canlı kaynak repodakinin yorumları kısaltılmış hâliydi; deploy canlı dosyalar + yalnız kapı eklenerek yapıldı, repo dosyası aynı kapıyla eşitlendi (yorumlar tam). ⚠ Bundan sonra `notify-your-turn` yalnız başlık taşıyan tetikleyicilerle çalışır: Vault `cron_secret` ile Edge `CRON_SECRET` AYNI kalmalı (rotasyonda üçü birden). **Hâlâ açık (aynı sınıf, düşük):** `notify-welcome` (`_notify_welcome_email`) ve `notify-turn-timeout-surrender` (`check_turn_timeout`) kapısız. **Kalan doğrulama:** gerçek bir hamlede "Sıra sende" push'u hâlâ geliyor mu (kapı sonrası).
- **notify-your-turn KAPI SONRASI cihazda DOĞRULANDI (17 Ara 2026 06:11 UTC, kullanıcı):** Ironman hamlesi → T2 (iOS, arka plan) kilit ekranına "Sıra sende!" düştü; sunucu HTTP 200 `{"ok":true,"pushed":1}`. Kapı (v7) bildirim hattını bozmadı. İki yanlış-başlık denemesi 401 (05:43, bilerek). **CRON_SECRET doğrulama (kısmi):** 17 Ara 06:00 UTC günlük `notify-admin-alerts-daily` → 200 `{"daily":"gönderildi","mail":1}` (günlük e-posta gitti), aynı koşuda 15 dk'lık iki iş 200. Sır tanımlı olduktan sonra 3 günlük/saatlik iş de 200 aldı (sweep :25'ler dahil). **(Bu ölçüm 17 Ara 08:00 UTC koşusuyla kapandı, bir alttaki satıra bak.)**
- **`notify-welcome` ve `notify-turn-timeout-surrender` kapısız BIRAKILDI — BİLİNÇLİ KARAR (17 Ara 2026, kullanıcı onayıyla).** Gerekçe (kaynak okundu): ikisi de gövdeden yalnız bir kimlik alıyor (`user_id` / `online_game_id`); gönderme kararı canlı durumdan veriliyor ve **atomik iddia** korumalı → `notify-welcome`: hesap onaylı + e-posta bildirimi açık + `welcome_email_sent_at` trigger tarafından YAKIN zamanda damgalı olmalı (`stale_claim` aksi hâlde); `notify-turn-timeout-surrender`: oyun gerçekten `end_reason='surrender'` ile bitmiş + `timeout_notified_at` hâlâ NULL olmalı, `.is(null)` filtreli UPDATE ile en fazla BİR kez (`already_notified`). Keyfi alıcı/içerik YOK, tekrar gönderim YOK; saldırgan en fazla meşru e-postayı erkene çekebilir. Kapı eklemenin bedeli: iki Edge deploy'u + `_notify_welcome_email` (kayıt onayı) ve `check_turn_timeout` (oyun zaman aşımı) değişikliği; ikisi de gerçek kullanıcı akışında, testi zor (yeni hesap onayı / 24 sa zaman aşımı) ve yanlış kurulursa e-postalar SESSİZCE durur. **Yeniden açılma koşulu:** bu iki fonksiyona gövdeden alıcı/içerik alan bir alan eklenirse ya da iddia mantığı gevşetilirse kapı ŞART. Yapılırsa `notify-your-turn` deseni: tetikleyiciye Vault başlığı + `exception when others then null` → doğrula → fonksiyona fail-closed `CRON_SECRET` kapısı.
- **CRON_SECRET doğrulaması TAMAM (17 Ara 2026, 08:00 UTC):** `notify-friend-request-reminders` koşusu HTTP **200** `{"ok":true,"sent":0,"pushed":0}`, 401 YOK. Aynı dakikada `notify-deadline-warnings` (200) ve `notify-admin-alerts` scan (200). Not: yanıt gövdesinde işlev adı yok, üç satırın eşlemesi cron zamanlarından ELEMEYLE çıkarıldı (08:00'de yalnız bu üç iş çakışıyor). `sent:0` beklenen sonuç (onaysız hesap 2, hatırlatılacak yok). Vault `cron_secret` ↔ Edge `CRON_SECRET` eşleşmesi 5 cron'da çalışıyor; bekleyen ölçüm kalmadı.
- **`games` INSERT skor şişirme: KABUL EDİLDİ + iç tutarlılık ölçümü TEMİZ (17 Ara 2026, kullanıcı: küçük ve tanıdık kitle).** Kod/DB değişikliği YOK. Ölçüm (salt okuma, 4.834 satır): `player_score` oyuncu listesinde · "win"da başkası daha yüksek değil · `move_count` ≤ hamle sayısı · Σ`players.score` ≤ Σ`moves.points` (fark hep ≤ 0; şişirilmiş skor pozitif fark bırakırdı) → hepsinde 0 ihlal. Açıklanan sinyaller: 24 uçta negatif fark = canlı 2 kişilik oyunda rakip teslim (skor sıfırlanır), şişirme değil; 57 hızlı ardışık oyunun 29'u <5 sn aralıkla toplu yazım (offline kuyruk `gameSync` olası), ort. skor 119, en yüksek 346 (genel max 434, p99 337); kalan 28'i (5-90 sn) ayrıştırılmadı, şişirilmiş görünmüyor. Kapsam dışı: `moves` boş 231 + `players` boş 7 satır. ⚠ Sınır: kaba sahteciliği yakalar, tutarlı bir `moves` listesi uyduran biri ancak REPLAY (Edge `_game/` motoruyla yeniden oynatma) ile yakalanır — yapılmadı. **Periyodik tekrar** (kullanıcı isteği, aralık ~ayda bir ya da yeni kullanıcı dalgasından sonra): aynı beş kuralı + `p99 player_score` ve 'gün içinde ≥10 oyun' sayısını yeniden koş; ihlal 0'dan büyükse ya da `player_score` p99'u belirgin sıçrarsa karar yeniden açılır (sıra: replay taraması → k-lig puanı geri alma). Sorgu repoda: `supabase/checks/games-tutarlilik.sql` (üç AYRI sorgu: A sert kurallar, B hız/hacim, C sapmalı satırlar; salt okuma; 17 Ara'da canlıda aynı sonucu verdiği doğrulandı). Ayda bir zamanlanmış görev koşar.
- **HEDEFLİ CODE REVIEW KAPANDI (17 Ara 2026).** 5 aşamanın hepsi tamam. Düzeltilen ve canlıda/cihazda doğrulanan: `_km_shadow_check` istemci erişimi · `profiles.is_admin` kendini yönetici yapma (KRİTİK) · `friend_requests`/`game_invites`/`online_games` kimlik-çekirdek alan koruması · `CRON_SECRET` (5 cron: Vault + başlık + sır tanımlı; 06:00 günlük koşu 200) · `notify-your-turn` (Vault başlığı + hata yakalama + fail-closed kapı, v7; iOS+Android push doğrulandı) · Auth OTP 86400→3600. Kapanan/kabul edilen: `send-random-reminder` (canlıda 410, açık yok), `push_tokens` (sorun yok), sızmış-parola koruması (Pro+ gerekli, yapılmayacak). **Bilerek açık bırakılanlar:** `games` INSERT skor şişirme (tasarım sınırı; KABUL EDİLDİ 17 Ara, bir üstteki satıra bak), 5 cron fonksiyonunda fail-closed redeploy (sır silinirse kapı açılır), telemetri tablolarında anon INSERT hız sınırı, yukarıdaki iki kapısız fonksiyon. **Bekleyen tek ölçüm:** `notify-friend-request-reminders` 08:00 UTC koşusunun 200 alması. **Sınırlama (dürüst not):** hedefli inceleme, satır satır denetim DEĞİL; 552 commit / ~70 bin satırın tamamı okunmadı, risk alanları (yetki, veri akışı, sırlar, CI) + otomatik doğrulayıcılar tarandı. **PR #1081 taslak, merge EDİLMEDİ** (mobil derleme tetikler; iPad "← Geri" ve Harf Ağı düzeltmeleri cihazda henüz doğrulanmadı; sürüm 1.2.1, tarih açık).
