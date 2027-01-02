# Sonraya Bırakılan Ürün Fikirleri — Karar Kaydı

> docs/decisions/'e taşındı (context split, 24 Ağustos 2026). Sıralı yürütme planı ayrı: ROADMAP.md.

## Sonraya Bırakılan Ürün Fikirleri (karar verildi, henüz yapılmadı)

> **Sıralı yürütme planı ayrı bir dosyada: `ROADMAP.md`.** Burası *ne* ve
> *neden ertelendi*; orası *hangi sırayla, hangi modelle, hangi tuzaklarla*.
> Yeni bir oturum işe başlarken önce onu okusun — bir madde bitince oradan
> silinip kaydı buraya/ilgili bölüme taşınır.

Bir alt bölümden farkı: orası mobil porttan gelen "web geride kaldı"
maddeleri, burası İKİ platformu birden ilgilendiren ve bilinçli olarak
ertelenmiş ürün fikirleri. Bir madde yapılınca buradan silinip ilgili
bölümün kendi tarihli notuna taşınır.

- **YZ zorluk seviyesi (Kolay/Normal/Zor) + seviyeye göre k-lig puanı
  (5 Eylül 2026, kullanıcı fikri — ÖLÇÜLDÜ, bilinçli ertelendi):**
  Kullanıcı: *"İleride belki seviye seçtirebiliriz. Kolay, Normal, Zor gibi.
  Kazandığı puanları da ona göre veririz. Kolay 1, Normal 2, Zor 3 puan
  gibi."* Aynı turda "şimdilik böyle kalsın" denildi.

  **Kadran zaten ölçüldü — uygulayan yeniden ölçmesin.** Mekanizma:
  `findAIMove` en iyi hamle yerine **en iyi N hamleden birini** rastgele
  seçsin (tüm hamleler arasından düzgün rastgele DEĞİL — o YZ'yi rakip
  olmaktan çıkarıyor). 24'er oyun, oyuncu 0 mevcut YZ (N=1), oyuncu 1 top-N:

  | N | P1 kazanma | Ort. P0 | Ort. P1 | P1 ort. hamle puanı |
  |---|---|---|---|---|
  | 1 (bugünkü) | %54 | 221 | 223 | 12,3 |
  | 3 | %25 | 247 | 194 | 10,5 |
  | 5 | %21 | 249 | 182 | 9,7 |
  | 10 | %8 | 252 | 168 | 8,9 |
  | 25 | %0 | 275 | 130 | 7,0 |
  | hepsi | %0 | 295 | 116 | 6,1 |

  ⚠ **Bu tablo YZ↔YZ'dir, insan oranı DEĞİL.** N=1 satırındaki %54 iki AYNI
  motorun birbirine karşı oynaması, yani yapısı gereği ~%50 — bilgi taşımaz,
  yalnızca sıfır çizgisi. Gerçek insan oranı ayrı ölçüldü: yerel 2 kişilik
  oyunlarda **%48,7** (17 Ağustos sonrası, 429 oyun; Eylül'de %41,4).
  Erteleme kararı bu ikinci sayıya dayanıyor — YZ kabaca başa baş.

  Kadranın en verimli adımı N=1→3 (kazanma %54→%25); sonrası azalan getiri.
  Seviye eşlemesi için makul başlangıç: Zor=1, Normal=3, Kolay=10.

  **Bedeli küçük değil, üç kalem:**
  1. **Determinizm.** `findAIMove` bugün deterministik ve golden vector'lar
     "aynı girdi → aynı hamle" varsayımına dayanıyor. Rastgelelik girdinin
     PARÇASI olmalı: web ile port AYNI sırada AYNI sayıda rastgele değer
     tüketmeli (torba/karıştırma için depo bunu zaten yapıyor, desen var).
     `npm run verify-edge-engine-parity` de rastgeleliği enjekte edilebilir
     hâle getirmeden çalışamaz.
  2. **Motorun ÜÇ kopyası** (`src/utils/ai.ts`, portun `find_move.dart`'ı,
     `supabase/functions/_game/ai.ts`) + golden vector'lar + parite kapısı
     birlikte değişir. Edge kopyası ayrıca `play-ai-turn` yeniden deploy
     ister.
  3. **k-lig puanı ÜÇ yerde yaşıyor:** `src/utils/leaguePoints.ts`
     (rank 1 → +2, rank 2 → +1 yalnızca 2 kişilik değilse, teslim → -2),
     portun karşılığı, VE `leaderboard`/`player_stats` SQL view'ları — o
     yorumun kendisi "view'larla aynı formül" diyor. Seviyeye göre puan
     vermek üçünü birden değiştirmek demek, yani bir migration da gerekir.

  **KAPSAM (5 Eylül 2026, kullanıcı kararı — aynı turda bir kez düzeltildi):**

  | Oyun türü | Seviye seçimi | Puan |
  |---|---|---|
  | **Yerel YZ oyunu, 2 kişilik** | VAR | seviyeye göre |
  | **Yerel YZ oyunu, 4 kişilik** | VAR | seviyeye göre |
  | **Canlı oyun, 4 kişilik (4. koltuk YZ)** | YOK — her zaman Normal | bugünkü formül |
  | **Canlı oyun, 2 kişilik** | — (masaya YZ konamıyor) | bugünkü formül |

  ⚠ İlk ifade *"sadece 2 kişilik"* idi; kullanıcı düzeltti: *"4 kişilik
  oyunda default normal olacak dedim ama CANLI oyunları kastettim. YZ oyun
  açmada 2 veya 4 farketmez seviye seçimi olacak ve aynı puan mantığı
  geçerli olacak."* Yani ayrım oyuncu sayısında DEĞİL, **yerel ↔ Canlı**
  ayrımında. Sebebi de doğal: Canlı oyundaki YZ hamlesi sunucuda
  (`play-ai-turn`) hesaplanıyor, orada oyuncunun seçtiği bir seviye kavramı
  yok.

  Ölçüldü, kapsam tutarlı: yerel oyunların **758'inin 758'inde** YZ var ve
  kadro istisnasız — 2 kişilikte 1 insan + **1 YZ** (649 oyun), 4 kişilikte
  1 insan + **3 YZ** (109 oyun); saf-insan yerel oyun SIFIR. Yani 4
  kişilikte seçilen seviye ÜÇ YZ'ye birden uygulanır.

  **PUAN TABLOSU (5 Eylül 2026, kullanıcı revizyonu — KESİN):**

  | Oyun | 1. sıra | 2. sıra |
  |---|---|---|
  | Canlı 4 kişilik (YZ'li), seviye YOK → Normal | **+2** | **+1** |
  | Yerel YZ 2 kişilik — Kolay / Normal / Zor | **1 / 2 / 4** | yok (bugün de yok) |
  | Yerel YZ 4 kişilik — Kolay / Normal / Zor | **1 / 2 / 4** | **0 / 1 / 2** |

  ⚠ **Zor = 4, 3 değil.** Bilinçli: zoru yenmek orantısız ödüllendiriliyor.
  Sonradan "1/2/3 daha simetrik" diye düzeltilmesin.

  ✅ **Normal, HER hücrede bugünkü değere eşit** (2 kişilik galibiyet +2;
  4 kişilik +2/+1; Canlı +2/+1). Bunun büyük bir pratik sonucu var:
  **geçmiş satırlar için veri taşıma GEREKMİYOR** — seviyesiz kayıtlar
  (bugüne kadarki her şey + tüm Canlı oyunlar) doğal olarak Normal dalına
  düşer ve puanları değişmez. Yani migration "kolon ekle + `case` yaz"dan
  ibaret, geriye dönük yeniden hesaplama yok.

  ⚠ Yine de migration ŞART: puan `leaderboard`/`player_stats` SQL
  view'larında hesaplanıyor, yani view o oyunun seviyesini görmek zorunda →
  `games`e bir seviye alanı gerekiyor.

  ⚠ **Tabloda karşılığı olmayan tek hücre: TESLİM OLMA.** Bugün her koşulda
  -2 ve revizyonda konuşulmadı. Varsayılan davranış "-2 olarak kalsın"
  olmalı; seviyeye göre ölçeklenmesi istenirse ayrıca sorulmalı.

  **➜ Fazlı uygulama planı ve etki haritası: `ROADMAP.md` → madde 23 (6 Eylül
  2026).** Karar verildi (aynı gün, kullanıcı): **Normal = bugünkü motor,
  dokunulmuyor; Kolay'da YZ ~%30, Zor'da YZ ~%70 kazanacak** (YZ'nin insana
  karşı oranı — bugünkü ~%51 sıfır çizgisi). Yani yukarıdaki "Zor=1,
  Normal=3, Kolay=10" başlangıç eşlemesi GEÇERSİZ: bugünkü motor Zor değil
  Normal; Zor için daha güçlü bir motor gerekiyor (plan Faz 5 — 7 Eylül
  2026'da geldi: GENİŞ arama, ölçüm tablosu ROADMAP 23.6'da). Bu madde
  plan kapanana kadar burada kalır.

  **Zorluk algoritmasının kendisi (hangi seviye = hangi N) BİLEREK
  ertelendi** — kullanıcı: *"Zorluk algoritmasını yaptığımız zaman
  değerlendiririz."* Yukarıdaki ölçüm tablosu o değerlendirmenin girdisi.

  **✅ FAZ 0 KOŞUMU (6 Eylül 2026) — alet repoda, yukarıdaki 24 oyunluk
  tablo ARTIK GEÇERSİZ, bunu oku.** `npm run simulate-ai-levels` (ROADMAP
  23.3 → Faz 0). N başına **200 oyun**, tohum 1-200 (her N aynı tohumlarla,
  yani eşli karşılaştırma), **koltuk değişimli** (çift oyunlarda top-N 2.
  koltukta/köşe 3, teklerde 1. koltukta/köşe 0). Üretim tarafı reducer'ın
  kendi `AI_PLAY`'iyle oynadı; top-N tarafı betikteki kopya (her N'in ilk 5
  oyununun HER hamlesinde liste başı ↔ üretim `findAIMove` birebir doğrulandı).

  | N | Top-N kazanma | %95 GA | Ort. Normal | Ort. Top-N | Top-N ort. hamle puanı |
  |---|---|---|---|---|---|
  | 1 (bugünkü) | %52 | %45–%59 | 224 | 216 | 12,1 |
  | 2 | %44 | %37–%51 | 229 | 207 | 11,3 |
  | 3 | %36 | %29–%42 | 233 | 196 | 10,8 |
  | **4** | **%33** | %27–%40 | 233 | 190 | 10,4 |
  | 5 | %22 | %17–%28 | 244 | 178 | 9,7 |
  | 6 | %22 | %16–%28 | 247 | 178 | 9,6 |
  | 8 | %20 | %15–%26 | 250 | 167 | 8,9 |

  (N=1'de 2 berabere, kazanma oranı beraberlik dışı.) **N=6 ve N=8
  satırları 6 Eylül 2026 gecesi eklendi** — kullanıcı Preview'da iki Kolay
  oyun oynayıp *"bana pek kolay gelmedi"* dedi (skorlar 237-210 ve 50-47);
  eğri 5-8 arasında %20-22'de düzleşiyor, N=10'da %8'e düşüyor. Kullanıcı
  kararı: **N=4 kalsın**, saha ölçümü (`admin_ai_balance`) konuşsun; N=8
  bir kademe aşağısı olarak hazır. İki bulgu:

  1. **24 oyunluk eski tablo N=3'ü fazla zayıf göstermişti:** %25 değil
     **%36** (GA %29-42). 24 oyunun güven aralığı ±%17'ydi, yani fark
     gürültü — ama "N=3 hedefin tam üstünde" hükmü buna dayanıyordu ve
     YANLIŞTI. Hedef YZ ~%30 için (bugünkü motor sahada ~%51 → YZ↔YZ
     sıfır çizgisi %52 ile ÇAKIŞIYOR, vekil doğrudan okunabilir) tabloda en
     yakın değer **N=4 (%33)**; N=3 (%36) üstünde, N=5 (%22) altında.
     **Kolay için başlangıç N=4** (kullanıcı 6 Eylül 2026, önce *"36 ok"*
     deyip N=3'e döndü, sonra *"Senin önerin 4 daha mantıklı"* — nihai
     karar N=4). N=3 ile N=4'ün aralıkları örtüşüyor —
     son sözü saha (`admin_ai_balance` seviye kırılımı) söyler: Kolay'da YZ
     %30'un belirgin üstünde kalırsa N=5, altına düşerse N=3.
  2. **İlk koltuk avantajı ÖLÇÜLDÜ ve büyük:** N=1'de (iki aynı motor) ilk
     koltuk **64/100**, ikinci koltuk **39/100** kazandı — ~12 puanlık fark,
     dört N'in hepsinde aynı yönde. Yerel 2 kişilik oyunda insan HER ZAMAN
     1. koltuktadır (köşe 0), YZ 2. (köşe 3); yani sahadaki %48,7 insan
     oranı bu avantajı zaten İÇERİYOR. Bu yüzden Kolay'ın N'i seçilirken
     koltuk-ortalamalı sütun okundu (delta oradan), yalnızca 2. koltuk
     sütunu değil. Eski tabloda top-N hep 2. koltuktaydı — %25'in bir
     bölümü koltuktan geliyordu, N'den değil.

  ⚠ **Sorgu tuzağı — bu maddeyi uygulayan mutlaka okusun:** `games.players`
  jsonb'si KOLTUK sırasına değil **SIRALAMAYA (rank) göre** saklanıyor.
  "Rakip YZ mi?" diye 2. elemana bakan bir analiz sorgusu yanlış sonuç
  verir (5 Eylül 2026'da tam olarak bu oldu: yerel oyunların yarısı
  "insan rakip" gibi göründü). Doğrusu dizinin TAMAMINA bakmak:
  `players @> '[{"is_ai": true}]'`.

  ⚠ **Ürün tarafında bir kırılma:** yerel oyun skorları k-lig puanına
  akıyor. YZ zayıflarsa bundan sonraki skorlar geçmişle kıyaslanabilir
  olmaktan çıkar — lider tablosunda eski/yeni dönem karışır. Ya bilerek
  kabul edilmeli ya da bir sürüm sınırına denk getirilmeli. Seviyeye göre
  puan vermek (Kolay 1 / Normal 2 / Zor 3) bu sorunu ZATEN hafifletiyor;
  ikisi bu yüzden birlikte düşünülmeli, ayrı ayrı değil.

- **Hayalet taş tahtayla birlikte küçülmeli (24 Ağustos 2026, ölçüldü —
  ertelendi):** Sürüklenen taşın hayaleti SABİT 46 px (`App.tsx`'te
  `width/height: 46` + `scale(1.1)` = 50,6 px; portta `_buildGhost`'ta aynı
  sayı). Masaüstünde tahta hücresi de 46,2 px olduğundan tam oturuyor —
  sayı oradan geliyor. **Telefonda hücre 23,9 px'e iniyor ama hayalet 46'da
  kalıyor**, yani hedefin İKİ KATI (390 px'te ölçüldü: 50,6 / 23,9 = 2,13×).
  İki sonucu var: (1) bırakma hedefinin kesikli yeşil/kırmızı çerçevesi
  hayaletin ALTINDA kalıp hiç görünmüyor — kullanıcı bunu bizzat bildirdi
  (*"genellikle o pek gözükmüyor"*); (2) sürüklenen taş komşu hücreleri de
  örttüğünden nereye düşeceği gözle kestirilemiyor.
  - **Denenip ELENEN iki ucuz çözüm (ikisi de ekranda üretilip bakıldı,
    ikisi de mevcut hâlden KÖTÜ):** çerçeveyi hayaletin üstüne almak →
    kesikli kutu harfin üstüne binip taşı okunmaz yapıyor; hayaleti yarı
    saydam yapmak (`opacity: .72`) → harf soluyor, çerçeve yine zar zor
    seçiliyor. Kayıt bu yüzden burada: **"çerçeveyi görünür yap" yanlış
    çerçeveleme**, sorun çerçevede değil hayaletin ÖLÇÜSÜNDE.
  - **Doğru düzeltme:** hayaletin ölçüsünü tahta hücresine bağlamak (sabit
    46 yerine ölçülen hücre boyu). Masaüstünde davranış pratikte
    değişmez (46 ≈ 46,2), telefonda hayalet hedefiyle aynı boya iner ve
    çerçeve kendiliğinden görünür olur. İKİ platformda birden yapılmalı.
  - **Neden ertelendi:** gerçek bir tasarım değişikliği ve "parmağın
    altındaki taş ne kadar küçük olabilir" sorusu cihazda bakılmadan
    yanıtlanamaz; Play Store yükleme akışını bölmemek için sonraya bırakıldı.

- **Web'de sürükleme hedefi hâlâ `<Board>`'un PROP'u (24 Ağustos 2026,
  portun 8 Ağustos düzeltmesi geri taşınmadı):** `App.tsx` her pointer
  hareketinde `setGhost({... overKey, overValid})` çağırıyor ve bu ikisi
  `<Board>`'a prop olarak geçiyor (`App.tsx:1546-1547`), yani **169 hücre +
  territory hesabı her harekette yeniden render ediliyor**. Port bunu
  8 Ağustos'ta bırakmıştı (Parça 23): orada gösterge artık `BoardWidget`'ın
  DEĞİL, ekran katmanının kendi küçük overlay'inin işi
  (`game_screen.dart` → `_hoverHighlight`), `BoardWidget` sürükleme
  sırasında hiç yeniden inşa edilmiyor. Aynı deseni web'e taşımak gerekiyor.
  - **Maliyeti ÖLÇÜLEMEDİ, iddia edilmiyor:** bu oturumdaki harness'te
    sürükleme başlatılamadığı için kare süresi karşılaştırması yapılamadı
    (engel sonradan bulundu — ilk oyunda `HelpModal` kendiliğinden açılıp
    dokunuşu yutuyor; `smoke.spec.ts`'teki gibi ✕ ile kapatmak gerekiyor).
    Yani bu madde "kanıtlanmış yavaşlık" değil, **kanıtlanmış yapısal borç**.

- **k-lig puan grafiği (14 Ağustos 2026, kullanıcı fikri — "sonra yaparız"):**
  Skor Kartı'nda "Oyuncu İstatistikleri" başlığının EN SAĞINA bir link;
  basınca kişinin k-lig puanının zaman içindeki seyrini gösteren bir grafik
  açılır. Ödül/rütbe olayları grafiğin üstünde etiket olarak işaretlenir.
  - **YALNIZCA AKTİF HAREKETLER ÇİZİLİR (kullanıcı kararı):** puan
    getirmeyen oyunlar (2 kişilikte ikincilik = 0) grafiğe HİÇ girmez.
    Gerekçe ölçümle sabit: aktif oyuncularda oyunların **~%40'ı 0 puan**,
    yani ham "oyun sırası" ekseni uzun düz platolar üretiyordu. Eksen bu
    yüzden "kaçıncı oyun" DEĞİL, olay bazlı olmalı. **Atmak güvenli, çünkü
    o oyunlar toplama sıfır katkı veriyor** — grafiğin son noktası yine
    `total_score` ile birebir kalır.
  - **Veri ZATEN var, yeni yazma/kişisel veri YOK** (Terms/Privacy'ye
    dokunmaz): seri `games`ten `player_stats`ın ifadesiyle
    (`surrendered → -2`, `rank=1 → 2`, `rank=2 && player_count<>2 → 1`,
    diğer → 0) kümülatif olarak kurulur, üstüne `league_rewards`'ın
    `points_reward` satırları binlenir. **14 Ağustos 2026'da canlıda
    doğrulandı: bu yeniden hesap 15/15 kullanıcıda
    `player_stats_overall.total_score` ile TAM eşleşti** — yani grafik
    Skor Kartı'ndaki sayıyla çelişemez. Etiketlerin kaynağı da hazır:
    `league_rewards`'ın `rank_up`/`rank_down`/`points_milestone` satırları.
  - **NEDEN ERTELENDİ — ve ertelemenin maliyeti SIFIR:** `games.created_at`
    durduğu sürece seri her zaman GERİYE DÖNÜK, tam geçmişle kurulabilir
    (platform kolonunun tam tersi — o doldurulamadığı için lansman öncesi
    yapılmak zorundaydı). Bugün fikri zayıflatan iki şey de kendiliğinden
    düzeliyor: (a) 15 kullanıcının yalnızca 4'ünde dolu bir grafik çıkacak
    kadar oyun var (101/63/55/47; kalan 11'inin 11 ya da daha az oyunu var,
    6'sında ≤3); (b) etiketler bugün neredeyse boş — `league_rewards`'ta
    TOPLAM 6 satır var (3 kişide birer Meraklı/50 `rank_up` + ödülü),
    **sıfır** kilometre taşı (kimse 100'e ulaşmadı) ve **sıfır** rütbe
    düşüşü. Ironman 91'de; 100 geçilir geçilmez ilk kilometre taşı + Oyuncu
    rütbesi doğacak ve etiketler anlam kazanmaya başlayacak.
  - **Yapılırken iki not:** (1) web + port AYNI PR'da — ikisi de aynı Skor
    Kartı'nı taşıyor, tek taraflı yapmak bu projenin en sık hatasını
    (sessiz ayrışma) üretir; (2) `PlayerScoreCard` aynı bölümü kullandığından
    grafik BAŞKASININ kartında da görünür — yeni bir sızıntı değil (o veri
    girişli herkese zaten açık) ama bilerek karar verilmeli.


- **Miras isimler: `sharedxp_pending_profile` ve kalan `harfik` izleri (2
  Eylül 2026, ölçüldü — ertelendi):** Projenin soyağacı **SharedXP →
  Harfik → Kelimeki** ve iki ad hâlâ canlı kodda duruyor. Kullanıcı
  kayıt akışını okurken bunu bizzat yakaladı (*"biz sharedXP değil Kelimeki
  projesinde çalışıyoruz"*) — yani bu bir kozmetik borç değil, okuyanı
  yanlış projeye götüren bir işaret.
  - **`sharedxp_pending_profile`** — kayıt metadata'sının anahtar adı.
    Nereden geldiği yazılı: `20260629000300_profile_name_fields.sql`
    başlığı *"Harfik signUp, meta_data içinde `sharedxp_pending_profile`"*
    diyor. Bugün **üç yerde birden** sözleşme: `src/lib/api.ts` (`signUp`),
    `mobile/app/lib/src/data/auth_service.dart` (`signUp`) ve
    `handle_new_user`'ın DÖRT sürümü (`20260629000300`, `20260729113942`,
    `20260816073403`, `20260821094121`).
  - **Neden tek satırlık bir rename DEĞİL:** anahtar, istemci ile trigger
    arasındaki sözleşme. Play'de yayında olan eski istemci (1.0.5) eski
    anahtarla yazmaya devam eder; trigger tek anahtara çevrilirse o
    kayıtlarda ad/soyad boşalır. Doğru sıra: (1) trigger **iki anahtarı
    birden** okusun (`coalesce(yeni, eski)`), (2) web + port yeni anahtara
    geçsin, (3) eski istemciler tükendiğinde eski dal silinsin. 3. adım
    ancak `mobile_min_supported_version` eski sürümü kestikten sonra.
  - **Ne zaman:** `handle_new_user`'a zaten dokunulacak ilk PR'da — en
    güçlü aday **Google ile giriş** (o iş trigger'ı değiştirmek zorunda,
    bkz. `ROADMAP.md` → madde 17). Ayrı bir PR açmak bedelini iki
    katına çıkarır.
  - **`harfik` izlerinin ÖLÇÜLEN durumu (2 Eylül 2026):**
    - **Canlı veritabanı TEMİZ.** `pg_proc`/`information_schema`/
      `storage.buckets` taraması `harfik` içeren tek bir ad döndürmedi —
      son kalan `harfik_points` fonksiyonu `20260721203236` ile
      `kelimeki_points`e çevrilmişti.
    - **Eski migration dosyaları `public.harfik_points(...)` çağırıyor**
      (`20260628090300_seed_dictionary.sql` içinde 92 bin kez, tarihsel
      sözlük tohumlaması). Bunlar **DEĞİŞTİRİLMEMELİ**: uygulanmış geçmişi
      yeniden yazmak, tekrar oynatıldığında bugün var olmayan bir isme
      dayanmaya çalışmak demek. Tarama yapan bir sonraki oturum bu 92 bin
      eşleşmeyi "yapılacak iş" sanmasın.
    - **Kodda tek canlı iz:** `src/utils/gameSync.ts` → `LEGACY_PENDING_KEY
      = 'harfik:pending-games'` — 20 Temmuz rebrand'inde mahsur kalan
      kuyruğu kurtaran `migrateLegacyQueue`. **Bilerek kalmalı**: adı eski
      OLDUĞU İÇİN işe yarıyor.
    - **`harfik.vercel.app` HÂLÂ YAYINDA ve canlı uygulamayı sunuyor** —
      1 Ocak 2027'de yeniden ölçüldü: `kelimeki.com` ile aynı sha
      (`63d53f4`), yönlendirme yok. SEO tarafı korunuyor: sayfa
      `canonical`/`og:url` olarak `https://kelimeki.com/` veriyor.
    - ⚠ **DÜZELTME (1 Ocak 2027, Vercel'den okundu):** Vercel projesinin adı
      `harfik` DEĞİL, **zaten `kelimeki`** (`prj_TXKBTIeQeeBD4otrumhsmKqj0JaR`).
      2 Eylül'de ad, alan adına bakılarak yanlış çıkarılmıştı. Yeniden
      adlandırma planı bu yüzden DÜŞTÜ; kalan tek iz bu alan adı.
      Projedeki alan adları: `kelimeki.com` · `www.kelimeki.com` (308) ·
      `sifre.kelimeki.com` · `harfik.vercel.app`.
  - **`harfik.vercel.app` planı** (14 Ocak 2027 mağaza gönderimlerinden
    SONRA, her adım kullanıcı onayıyla): (1) Vercel'de alan adını SİLME,
    `kelimeki.com`'a yönlendir (önce 307); (2) `curl` ile üç adresi ve
    derleme sha'sını ölç; (3) EN SON kullanıcı Supabase → URL
    Configuration → Redirect URLs'ten `https://harfik.vercel.app/**`
    satırını siler — alan adı elden çıkarsa o satır, adresi alan birine
    giriş bağlantısı yönlendirme yolu açar. Bilinen bedel: eski adresi
    kullanan biri yeniden giriş yapar, o tarayıcıdaki misafir oyunları
    taşınmaz (kullanan var mı ÖLÇÜLMEDİ).

### Bu listeden çıkanlar (yeniden açılmasın)

- **Hesap silme (KVKK "unutulma hakkı")** — ✅ yapıldı 25 Ağustos 2026.
  Hesap Ayarları › "Hesabımı Sil" + `delete-my-account`, web ve port.
  Kaydı: `docs/decisions/account-deletion.md`. Bir sonraki oturum bunu
  "hukuki eksik" ya da "mağaza blokeri" diye YENİDEN AÇMASIN — hukuken
  zaten zorunlu değildi, mağaza şartı da karşılandı.
- **Taranabilir `/nasil-oynanir` sayfası** — ✅ yapıldı 31 Ağustos 2026
  (#386), build-time statik üretim; içerik `HelpModal`'dan İTHAL ediliyor,
  kopyalanmıyor. Kaydı: `ROADMAP.md` madde 6.
- **`game_finishes.anon_id`** — ✅ yapıldı 31 Ağustos 2026. Huniye "Bitiren
  Cihaz" (`finishers`) eklendi; `anon_id` YALNIZCA `user_id` null iken
  yazılıyor (trigger + CHECK), yani gizlilik taahhüdü ayakta. Kaydı:
  `docs/decisions/admin-panel.md` → "Bitiren Cihaz".
  ⚠ Geriye dönük doldurulamayan kolonların listesi hâlâ geçerli: bir sonraki
  ölçüm boşluğu da reklam harcamasından ÖNCE kapatılmalı.


## İlk oyun deneyimi — ERTELENEN fikirler (1 Ekim 2026, ELENMEDİ)

Kullanıcı: *"Karar dışı kalanları tamamen elemedik, daha sonra bakarız
dedik."* Yani aşağıdakiler REDDEDİLMEDİ; tekrar önerilebilir, ama önce bu
kaydı ve o günün verisini oku.

**Tetik — Meta kampanyası kalite okuması** (`marketing/meta-reklam/
kampanya-ekim-2026.md` → 1 Eki ~01:00 satırı): huninin üstü ucuz, zayıf
halka DERİNLİK. Kampanya boyunca yeni mobil cihaz 57 → 2+ oyun başlatan 18 ·
oyun bitiren 10 · ertesi gün oyuna dönen ~%11 (3/28). 56 cihaz 98 oyun
başlattı, 20'si bitti (%20); biten oyunun medyanı ~13 dk. Mobil tanıtım
sağlıklı (62 başlangıç → 39 bitiş, 10 atlama). Yeni üyelerin ilk oyunu
Normal'de 3/10 galibiyet (~50 puan farkla kayıp), Kolay'da 3/5.

**O gün alınan kararlar (kayıt için):**
- İlk oyunda Kolay — ZATEN VAR: web #662 (27 Eyl, ROADMAP #41 karar 7,
  `defaultAiLevel`); portu #41'in Setup yarısıyla trende. Ajan bunu
  hatırlamadan yeniden önerdi — önermeden önce `defaultAiLevel`'e bak.
- Mobil tanıtım olaylarına cihaz kodu — ZATEN TASLAKTA: #651 (26 Eyl, ROADMAP #30; ajanın açtığı #721 tekrar çıktı, kapatıldı).

**Ertelenenler:**

1. **Yarım kalan oyun için yerel hatırlatma bildirimi (yalnız mobil).**
   → **1 Eki 2026 KARAR: yapılıyor** (kullanıcı: *"sonraki trene taslak PR
   olarak hazırla"*, aynı gün *"5 Ekim trenine ekle"*). Taslak PR #731 `[Sonraki sürüm]` — ROADMAP "Sıradaki sürüme
   binecekler". Mevcut `notify-deadline-warnings`'ten farkı: o yalnız üyeye ve
   7 günlük sürenin SON gününde; bu misafire de, ertesi akşam. Uygulanan
   ayrıntılar aşağıdakinden iki noktada ayrıldı: saat "ayrılıştan ≥12 sa
   sonraki ilk 19:00"; izin kartının sayacı Canlı kartıyla ORTAK.
   Kullanıcı: *"Enteresan ama akışı tam anlamadım"* → akış anlatıldı, karar
   verilmedi. Akış: oyun yarım bırakılınca telefona TEK yerel bildirim
   kurulur (ör. ertesi gün 19:00, "Oyunun yarım kaldı, sıra sende");
   uygulama o arada açılırsa iptal; yarım oyun başına en fazla bir kez;
   izin tanıtımda DEĞİL, ilk oyundan çıkarken sorulur. Sunucu yok
   (`flutter_local_notifications` zamanlaması; bugün yalnızca
   `notification_shade.dart` kullanıyor). Hedef: ertesi gün dönüş (~%11).
   Web karşılığı yok. ⚠ Ölçüm #651 sahaya inmeden temiz okunamaz.
2. **Daha kısa ilk oyun.** Kullanıcı: *"Şimdilik zor ve riskli."*
   (a) ilk oyuna özel daha az taşlı "hızlı oyun" — MOTOR işi (torba/bitiş
   kuralı, dört motor kopyası + golden); önce `game-rules.md` → "Torba
   neden 100" okunmalı. (b) kural değişmeden oyun ekranında kalan taş/tur
   göstergesini belirginleştirmek — ucuz, "sonun ne kadar yakın olduğunu
   bilmek" bırakmayı azaltabilir.
3. **İlk galibiyet/bitiş anını güçlendirmek** (oyun sonu kutlamasına
   "yarın yeni oyun?" çağrısı ya da bildirim izni). Kullanıcı: *"Hayır"* —
   ama genel not gereği ELENMİŞ değil, ertelenmiş sayılır. 1. maddeyle
   birleşebilir (izin anı).
4. **Faz 2'ye kalite kapısı** (Meta kararı): kurulum başının yanına
   "ertesi gün dönüş" eşiği — öneri olarak kampanya kütüğünde, karar 3
   Ekim'de kullanıcının.

**Yeniden açarken:** önce #651 sahada mı bak (tanıtım → ilk oyun bağı
ölçülebilir mi), sonra aynı kohort sorgusunu (`game_starts` ilk görülen
cihaz × `game_finishes` × ertesi gün dönüş) tekrar koş ve 1 Ekim
rakamlarıyla karşılaştır — mobil Kolay varsayılanı sahaya inince ilk
oyun galibiyeti değişmiş olmalı.

## Gerçek cihaz modeli — uygulamadan (11 Eylül 2026, Aşama 2)

Kullanıcı *"iPhone 17, 14, Samsung"* kırılımı istedi. **Aşama 1 yapıldı**
(admin panelinde Marka/Model/İşletim Sistemi tabloları — bkz.
`docs/decisions/admin-panel.md`), ama Apple tarafı orada eksik kalıyor ve
bu bir eksiklik değil bir SINIR: **Safari'nin User-Agent'ı yalnızca
`iPhone` diyor**, model numarasını hiç vermiyor. Yani iPhone 17 ↔ 14 ayrımı
web verisinden ÇIKMAZ.

Çıktığı tek yer kurulu uygulama: `device_info_plus` → iOS'ta
`utsname.machine` (`iPhoneNN,M`), Android'de `manufacturer` + `model`.

**Neden bugün yapılmadı (zamanlama):** App Store gönderimi kapıdaydı ve bu
YENİ bir veri sınıfı toplamak demek — App Privacy (§10) ve Play Data safety
cevapları yeniden açılır, `TermsModal`/`PrivacyModal` güncellenmek zorunda
kalır (deponun yazılı kuralı), gönderim gecikirdi. Kullanıcı kararı: Aşama 1
şimdi, Aşama 2 yayından sonra.

**Yapılırken bilinmesi gerekenler:**

- ⚠ **`iPhoneNN,M` okunabilir DEĞİL ve numara pazarlama adıyla
  ÖRTÜŞMÜYOR** — nesil numarası kayıyor. Yani ham kodu göstermek "iPhone 17"
  sorusunu cevaplamaz; elle bakımı gereken bir eşleme tablosu gerekir ve o
  tablo her yeni cihazla bayatlar. Aşama 1'de Android kodları için tam bu
  sebeple çeviri YAPILMADI (yalnızca marka önekten okundu) — aynı karar
  burada da verilmeli, yoksa bakım borcu doğar.
- İstemci değişikliği olduğundan veri ancak bir sonraki paket mağazaya
  çıkıp KURULDUKTAN sonra akmaya başlar; ilk haftalar kısmi kalır.
- Sunucu tarafı hazır: `device_visits` şeması zaten `device_model` taşıyor,
  yeni bir sütun/tablo gerekmiyor. Ama portun bugün `device_visits`e HİÇ
  yazmadığı unutulmamalı — yazan tek yer web (`src/main.tsx` + `App.tsx`).

## ✅ KAPANDI — Tahta çiziminin önbelleğe alınması (26 Ağustos 2026)

Bu madde **yapıldı** ve tam da burada tarif edilen çözümle: her ayırt edici
hücre deseni bir kez rasterleştirilip `drawImageRect` ile basılıyor.
Ölçülen sonuç: ekranın bir boyaması **~340 blur → 26**, ikinci boyaması
**3** (yalnızca önbelleğe alınmayan tahta kartı, o da analitik hızlı yolda),
30 adımlık sürüklemede **0**.

Madde "mağaza turundan sonraya" bırakılmıştı; kapalı testin ilk
kullanıcıları *"ekran donuyor / taşları sürerken ağır çekim"* deyince
öne alındı — yani erteleme kararı sahada çürüdü. Kaydı:
`mobile/docs/parca-log.md` → **Parça 144**.

Buradaki "riski görsel, piksel golden'ı yok" endişesi de çözüldü: görsel
regresyon riski bir testle DEĞİL, yapıyla kapatıldı — rasterleştirmede eski
çizim kodunun ta kendisi koşuyor, yani "eski yol / yeni yol" diye iki çizim
kodu yok.

---

## ✅ YAPILDI — Tahtada çift dokunuşla yakınlaştırma (26 Ağustos 2026, testçi isteği → 1 Eylül 2026'da yapıldı)

1 Eylül 2026'da önce PORTA uygulandı (1.0.5, `ui/game/board_zoom.dart`),
AYNI GÜN kullanıcı kararıyla WEB'e de taşındı (*"web'e de uygulama kararı
aldım. Her yerde aynı deneyim olsun."*) — yani buradaki "web'de mi, yoksa
bilinçli port farkı mı" sorusunun cevabı: **iki yüzeyde de var.**
Web kaynağı `src/utils/boardZoom.ts` + `src/hooks/useBoardZoom.ts`;
"dikkat edilecekler" listesinin tek tek nasıl karşılandığı ve portun
ölçümleri: `mobile/docs/parca-log.md` → Parça 175. Cihaz kontrol listesi:
`mobile/TESTING.md` § 24; web tarafının kapıları `tests/smoke.spec.ts` →
"tahta zoom" (6 test).

## (arşiv) Tahta çiziminin önbelleğe alınması — özgün kayıt (24 Ağustos 2026)

Kullanıcı Android'de bildirdi: *"YZ ile oyun açtığında board'un ekrana
gelmesi takılarak oluyor"* — girişli açılışta da, ama Canlı bekleyen oyunda
olmuyor (orada ekran geçiş sırasında "Yükleniyor…" gösterip tahtayı SONRA
çiziyor).

**Ölçülen sebep (koddan):** tahtanın tek seferlik ilk çizimi pahalı — 169
hücrenin her biri `MaskFilter.blur`lu **iki** iç gölge + bir kırpma katmanı
(`NeoBox` → `_InsetShadowPainter`), kartın kendisi de blur **20/14/60**'lık
üç gölge boyuyor. Toplam ~340 bulanıklaştırma, hepsi route geçiş
animasyonunun ortasında.

**Bugün yapılan (yeterli ama kök çözüm DEĞİL):** geçiş animasyonu sürerken
`GameScreen` yalnızca "Yükleniyor…" gösteriyor (Canlı oyun ekranıyla aynı
görünüm — kullanıcı isteği: *"her yerde aynı deneyim"*), tahta animasyon
bitince çiziliyor. Maliyet ortadan kalkmıyor, hareketli karelerin dışına
taşınıyor.

**Kök çözüm:** hücre çizimi ÖNBELLEĞE alınmalı. Boş hücrenin görünümü
yalnızca ~7 çeşit (tarafsız, dört oyuncu bölgesi, altın bölge, merkez) ve
hepsi aynı boyutta — her çeşidi bir kez `ui.Image`'a çizip 169 kez
`drawImageRect` ile basmak, 340 blur'u 7'ye indirir. Riski görsel (parite
testlerinde piksel golden'ı YOK, yani regresyonu yalnızca göz yakalar), o
yüzden mağaza turundan sonraya bırakıldı.

## Takım Ligi: devam eden açık oyunları izleme (seyirci) — SONRAYA (3 Ekim 2026)

Kullanıcı: kabul edilen takım oyunu açık oyunlar listesinde "Devam ediyor"
olarak kalsın, *"ileride başkalarının da tıklayıp izleyebilmesini
düşünüyorum"*. Bu tasarımın kapsamında DEĞİL (`docs/decisions/team-league.md`,
S20): yalnızca satır listede kalır, dokunulmaz. İzleme eklenirken karar
gerekenler: seyirci rakip rafını ASLA görmez (sunucu yalnızca
`online_game_states`, raf içermeyen durum), gecikme/yayın şekli (Realtime
aboneliği maliyeti), katılımcıların görünürlük rızası (Koşullar/Gizlilik),
arkadaş olmayanlara sohbet görünmez.


## "En iyi hamleyi bul" bulmaca modu = HAMLE AVI (ROADMAP #48) — YAZILIYOR (3 Kasım 2026; 30 Ekim'de parkta)

**Durum: PARKTA, kod yok** (kullanıcı: *"Takım ligi gibi backlog'da yazalım. Zamanı gelince yapacağız."*). Aşağıdaki karar ve ölçümler hazır; başlarken yeniden analiz gerekmez. Başlangıç sırası: pozisyon üretici + banka → oyun ekranı (`TutorialGame` kalıbı) → Tebrikler/Üzgünüz pencereleri → tanıtım modalı → port ikizi (ayrı PR, tren).

Kullanıcı fikri: satrançtaki bulmacalar gibi rastgele pozisyonlar, süreli (örn. 5 dk),
puanlı: en yüksek puanlı hamle 3, ikinci 2, üçüncü 1. İsim ve UI konumu açık.

**Bulgular (koddan okundu, ölçülmedi):**
- Çekirdek hazır: `findAIMoves(..., n, search)` zaten sıralı en iyi N hamleyi veriyor (= cevap anahtarı);
  oyuncunun hamlesi mevcut validator + `wordPoints` ile puanlanır. **Motora dokunulmaz** → golden vector,
  Edge/SQL kopyaları etkilenmez (anahtar çevrimdışı üretilir).
- Anahtar ≠ gerçek en iyi: `ai.ts` havuzu 2-7 harf, Normal tek çapa, Zor geniş. Oyuncu anahtarda olmayan
  daha yüksek hamle bulabilir → puan SIRAYLA değil EŞİKLE (net puan ≥ en iyi → 3, ≥ ikinci seviye → 2 …;
  eşit puanlar tek seviye). Anahtar Zor (wide) ile üretilmeli.
- Vergi: `findAIMoves` vergisiz hamle varsa listeyi YALNIZCA onlardan kurar; vergili ama net puanı yüksek
  hamle anahtarda görünmez. Seçenekler: pozisyon seçerken ayrıca doğrula · bu modda vergili hamle geçersiz.
- Hile: sözlük istemcide, çözücü konsolda koşar. Liderlik tablosu yoksa önemsiz; varsa sunucu doğrulaması
  (`_km_*` SQL motoru hamle puanlıyor) + sunucu damgalı süre.
- Pozisyon: YZ↔YZ oyunundan (`simulate-ai-levels` altyapısı, `setRandomSource` ile tohumlu) rastgele tur
  kesiti; önceden üretilmiş BANKA (istemci çözücü çalıştırmaz). Kalite filtresi: en iyi ile 3. arasında açıklık,
  en iyi kelime sözlükte anlamlı.
- UI: ana görünüm iki parçalı (`'local'|'live'`, rozet zinciri + `decideInitialMainView`); üçüncü sekme tüm
  zincire dokunur. `TutorialGame` (kendi reducer'ı, "oyun DEĞİLDİR" yalıtımı) hazır şablon.
- İsim: "bulmaca" Türkçede çapraz bulmaca → karışır. "Hamle" projenin kendi terimi. Adaylar: Hamle Avı ·
  En İyi Hamle · Günün Hamlesi (günlük formatsa) · Hamle Bul.

**Açık kararlar:** 5 dk toplam mı bulmaca başına mı (öneri: 5 bulmaca / 5 dk ortak havuz, azami 15) ·
v1'de liderlik tablosu (öneri: yok, kişisel rekor) · vergi · günlük mü sınırsız mı · isim · ürün sırası
(13 Ekim ilkesi: Takım Ligi parkta, arka arkaya yeni mod kafa karıştırır) · k-lig puanına KARIŞMAZ (formül 5 kopya).
**İlk adım önerisi:** 50 pozisyonluk üretici betik → 1.-3. açıklığı ve Zor aramanın süresini ölç.

**KARARLAR (30 Ekim 2026, kullanıcı):** isim **Hamle Avı** · k-lig puanı/ödülü YOK · doğru hamleyi bulunca
"Tebrikler" penceresi (Sonraki / İptal), istediği kadar devam · süre **her bulmaca için 5 dk** · süre bitip
bulamazsa "Üzgünüz bulamadınız — en yüksek hamle puanı X (kelime) idi" penceresi · **bölge vergisi DAHİL**
(gerçek oyunla uyumlu; ham puanı yüksek vergili hamle vergisizden değersiz olabilir — oyuncunun bunu hesaba
katması hedef) · ilk girişte kısa tanıtım penceresi, "bir daha gösterme" işaretlenene kadar HER girişte.
⚠ Belirsiz kaldı: 3/2/1 kademeli puan hâlâ geçerli mi, yoksa yalnızca "en iyiyi buldu/bulamadı" mı (kullanıcının
son tarifi ikili) — ölçüm (aşağıda) kademeli puanın seviyeleri çok yakın olduğunu gösteriyor.

**ÖLÇÜM (`npm run measure-hamle-avi`, 50 pozisyon, tohum 1, Zor arama, vergi dahil):**
- Motora dokunmadan vergi dahil sıralama: rakipler "teslim olmuş" kopyalanır (bölgeleri boş → `findAIMoves`
  ham puana göre n=300 listeler), sonra her aday `computeInvasionSplit` ile net puana çevrilir. **50/50 pozisyonda
  en iyi hamle gerçek reducer'da oynatıldı, skor farkı = net puan.** Liste yetersizliği 0/50.
- Vergi gerçek bir boyut: en iyi net hamle vergili **15/50**, "en yüksek HAM puanlı hamle net en iyi değil"
  (tuzak) **24/50**. Vergisiz-only anahtar 3 pozisyondan birinde yanlış olurdu.
- Açıklık (net, TEKİL puan seviyeleri): 1.→2. medyan **2**, ≥3 olan 17/50, ≥5 olan 5/50; 1.→3. medyan 4,
  ≥10 olan 1/50. Yani 3/2/1 seviyeleri çoğu pozisyonda 1-2 puan arayla — 20/19/18 gibi. Kalite filtresi şart
  (öneri: 1.→2. ≥3), filtre sonrası havuz ~%34 → 50 pozisyonun ~17'si; ~500'lük banka için ~1.500 aday.
- En iyi kelime **2 harfli 11/50** (US, İĞ, AŞ, NÜ, Tİ…), medyan 4 harf, ≥8 harf yalnızca 2/50 — bonus/çapraz
  kelime hamleleri; "cevap NÜ idi" hayal kırıklığı riski → filtre adayı: tek kelimelik/anlamı bilinen cevap.
- Süre (Node): medyan 111 ms, p90 160, en çok 384 → üretim çevrimdışı banka için sorun değil; istemcide canlı
  çözüm gerekmez (mobil ölçülmedi).

**KARAR (30 Ekim 2026, kullanıcı: *"Sadece en iyi olsun. Gerekirse süresi 3 dk gibi kısaltabiliriz"*):** 3/2/1
kademeli puan YOK — bulmaca ikili: net puanı anahtarın en iyi seviyesine ulaşan her hamle doğru ("Tebrikler"),
aksi hâlde süre bitince "Üzgünüz". Eşit net puanlı tüm hamleler doğru sayılır; anahtardan YÜKSEK bir hamle
(çözücü ≤8 harf) de doğru. Süre bir SABİT olmalı (başlangıç 5 dk, saha denemesinde 3 dk'ya inebilir).
Etki: ölçümdeki "1.→2. açıklık" artık adalet ölçüsü değil zorluk ölçüsü; asıl kalite filtresi "en iyi
seviyeye ulaşan hamle sayısı" ve cevabın tanınır bir kelime olması.

**UYGULAMA KARARLARI (3 Kasım 2026, kullanıcı — "başla"):**
- **Giriş (3 Kas, ikinci tur — kullanıcı: *"her yerde aynı şekilde olsun"*):** Setup'ta HER görünümde en üstte geniş "Hamle Avı" satırı (🎯 + "3 dk · en iyi hamleyi bul" + "YENİ" balonu; bir kez açılınca balon kalkar, cihazda) ve "Ya da bir oyun kur" ayırıcısı. İlk tasarım ("Yeni Oyun" 2/3 + Hamle Avı 1/3, misafirde "Oyunu Başlat"ın yanında) ELENDİ: Zorluk seçicisinin yanında durunca Kolay/Normal/Zor'a bağlıymış gibi okunuyordu (Hamle Avı'nda rakip yok). Seviye (Kolay/Normal/Zor) eklenmedi: "Zorluk" bu projede YZ gücü demek, banka 3'e bölünür; önce bulma/bulamama ölçümü (açık).
- **Süre 3 dk** (sabit `HAMLE_AVI_SECONDS`), geri sayım üstteki puan satırında büyük (son 30 sn kırmızı); sağda avatar, solda **Seri**, rekor da satırda.
- **Tanıtım:** pozisyon kurulu tahtanın ÜSTÜNDE balon; süre balon açıkken DURUR, "Başla" ile sayım başlar. "Bir daha gösterme" işaretliyse balon çıkmaz. Metin (3 Kas, ikinci tur): standart `Modal` kabuğu (360 px, standart başlık), "3 dakika içinde … en yüksek puanlı hamleyi bul" + üç madde (vergi dahil, istediğin kadar devam, k-lig’e karışmaz); "Tahtada hazır bir pozisyon göreceksin" cümlesi KALDIRILDI; vergi maddesi KISALTILDI ("Bölge vergisi puana dahildir." — "ham puanı yüksek hamle her zaman en iyisi değildir" eki silindi, madde KALIR). Üst şeritte Kelimeki logosu (çıkış düğmesi) + "🎯 HAMLE AVI" etiketi. Vazgeç/✕ bulmacayı yakmaz.
- **Seri/rekor:** bulununca +1; bulunamazsa ya da çıkış/vazgeçmede 0 (çıkışta "Seri N sıfırlanır" UYARISI). Seri her girişte 0'dan başlar, kalıcı olan yalnızca REKOR. Hesapta `hamle_avi_stats` (RPC `hamle_avi_get`/`hamle_avi_report`, `greatest()` ile birleşir, üst sınır 5000), misafirde localStorage; üye olunca büyüğü alınır. Hile sınırı: rakam istemciden gelir — k-lig/ödül/liderlik'e karışmadığı için kabul; liderlik istenirse bulmaca sunucuda doğrulanmalı.
- **Çözülen sayacı (27 Kas 2026, ROADMAP #51 ön adımı, 1.1.8):** hesapta `hamle_avi_stats.solved_ids integer[]` (cihazda `solved`); sayı = küme boyutu. **SAYI değil KİMLİK KÜMESİ** çünkü `hamle_avi_report` çevrimdışı kuyruktan tekrar çağrılabiliyor — "+1" şişerdi, küme birleşimi idempotent. Sunucu **çözülen ⊆ görülen** zorlar. Geçmişe dönük KURTARILAMAZ (`seen_ids` çözülen+kaçırılanı ayırmıyordu). Amaç: k-lig Hamle Avı sekmesinde beraberlik ölçütü (birincil rekor). RPC imzası: `hamle_avi_report(p_best_streak, p_seen_ids, p_solved_ids default '{}')`, dönüş `(best_streak, seen_ids, solved_ids)`; eski 2 argümanlı çağrı çalışır. Gizlilik §2/§5 metni güncellendi (web+port ikizi).
- **Banka büyütme: ŞİMDİLİK YAPILMAYACAK (4 Ara 2026, kullanıcı: *"Bankayı şimdilik büyütmeyelim"*).** Ölçüm (sunucu `hamle_avi_stats`, 23 hesap): medyan görülen 1, ≥100 görülen 2 hesap, 1000'e ulaşan TEK hesap (çözülen 0 görünüyor: `solved` 1.1.8'le başlıyor, o hesabın gerçekte kaç çözdüğü bilinmiyor). **Tetikleyici:** herhangi bir hesabın ÇÖZÜLEN sayısı 500'ü geçince (bankanın yarısı) yeniden bak — **kontrol sıklığı AYLIK, her ayın SON GÜNÜ** (kullanıcı, 4 Ara 2026) — zamanlanmış görev `trig_01MdxjSMrJfqohNxeK4gevoZ` ("Hamle Avı banka kontrolü"; cron ayın 28-31'i 11:38 TSİ, son gün olmayanlar atlanır; yeni oturum, yalnızca okur/raporlar, push açık). ⚠ **Bağlayıcısız kuruldu** (kuruluş `connectors` parametresine izin vermiyor): tetiklenen oturum Supabase aracına erişemeyebilir — ilk gerçek koşu 31 Ara 2026'da raporda 'erişim yok' çıkarsa görevi claude.ai arayüzünden Supabase bağlayıcısıyla yeniden kur (kullanıcı, 4 Ara 2026: *"Aylık kontrol yeterli bu trafikte"*; ilk kontrol **Ocak 2027 başı**, 1.1.8 sonrası ilk ay verisiyle); sorgu `max(cardinality(solved_ids))` + `count(*) filter (where cardinality(seen_ids) >= 500)`. **Yapılırsa:** `npm run generate-hamle-avi-bank -- --n 1000 --tohum 2` ile İKİNCİ bin üretilip mevcut bankaya EKLENİR (kimlik = `tohum*100000 + deneme` → 200000+, eski `seen`/`solved` kayıtları geçerli kalır; `--n 2000` ile baştan üretme: kural değiştiyse eski bulmacalar değişir). Maliyet: ~50 dk üretim, banka 718 KB (gzip 154 KB) → ~1,4 MB (~310 KB), web ve mobil kopyası birebir aynı olmalı, mobil yeni bankayı yalnızca yeni sürümle alır, her sonuçta tüm `seen`/`solved` dizileri sunucuya gidiyor (ölçülmedi).
- **Tekrar yok:** "görülenler" (bulmaca `id`leri) cihazda + hesapta; bulmaca ekrana geldiği an görülmüş sayılır. Banka bitince "Hepsini çözdün" mesajı. ⚠ **2 Ara 2026 düzeltmesi:** "bitti" = hepsi GÖRÜLDÜ DEĞİL, hepsi ÇÖZÜLDÜ. Bir oyuncu 1000 bulmacayı görüp rekor 12 ile "Hepsini çözdün!" aldı; artık önce görülmemişler, onlar bitince ÇÖZÜLMEMİŞler geri gelir (`pickNext`, az önceki bulmaca başka aday varken seçilmez), mesaj yalnızca `solved` bankayı kapsayınca çıkar. Sınır: `solved` 1.1.8'de başladı (#1003), öncesinde görüp çözenler "çözülmemiş" sayılır ve bir tur daha görür.
- **Çevrimdışı:** banka lazy chunk (web, SW önbelleği) / asset (mobil); rekor önce cihaza yazılır, bağlanınca RPC (birleşim idempotent).
- **Doğru/yanlış:** net puan >= anahtar (`isCorrect`); çözücü ≤8 harf, oyuncu daha iyisini bulabilir. Banka filtresi: en iyi kelime ≥3 harf + sözlükte anlamı var, anahtar ≥10, 1.→2. açıklık ≥2, tam raf, reducer doğrulamalı.
- **Daha düşük puanlı geçerli hamle (3 Kas 2026, kullanıcı onayı: *"Doğru karar vermişsin. Sıfırlanmamalı"*):** "N puan aldın — daha iyisi var" notu, pozisyon başa döner, **süre SIFIRLANMAZ**, seri bozulmaz (yalnızca süre bitimi/çıkış bozar).
- **Tuzak (üretimde yakalandı):** `positionToState`te rakibin rafı/torba BOŞ bırakılırsa bingo'lu bir hamle oyunu bitirir ve `endGame` raf düşümü net puanı bozar → dolgu raf + 20 taşlık dolgu torba. `verify-hamle-avi` bankadan örnekleri motorla YENİDEN çözer (banka bayatlığı kapısı).
- **Banka ölçümü (3 Kas 2026):** 1000 pozisyon, `--tohum 1`, 2310 denemeden (~45 dk); elenenler: kısa kelime/anlamsız ve açıklık<2 ≈ 503, anahtar<10: 176, tam raf yok: 326, ölü oyun: 54. **692 KB ham / ~139 KB gzip** (öngörü 300 KB'ydı, 2× çıktı). Anahtar: en az 10 · medyan 21 · en çok 76. ⚠ Workbox varsayılanı JS parçalarını PRECACHE ediyor → banka her PWA kurulumunda iner (~139 KB gz); sorun olursa `globIgnores` + `runtimeCaching` ile ilk Hamle Avı girişine ertele.
- **Oyuncu rengi (3 Kas 2026, kullanıcı):** bankada oyuncu bazen sol-üst (camgöbeği `#0891B2` → "MAVİ"), bazen sağ-alt (kırmızı `#DC2626` → "KIRMIZI") köşede; kodda/tanıtımda bu renk hep "kırmızı", ekranda açık tonu pembe görünür — kullanıcı "Sadece Mavi/Kırmızı, anlaşılır" dedi. Skor kartının sağında, sürenin yanında "● MAVİ / KIRMIZI" rozeti (önce "SEN · MAVİ/PEMBE", sonra "MAVİSİN/PEMBESİN"di) (altında Çık) + kartın SOLUNDA oyuncu renginde 5 px çizgi. Raf etiketi eski hâlinde (adı gösterir) — "Sen - Mavi/Pembe" raf etiketi önce yanlış anlaşılarak yapıldı ve geri alındı. Elenen ek işaretler: raf çerçevesi, köşe vurgusu. Açık alternatif: pozisyonu 180° döndürüp oyuncuyu hep aynı renk yapmak (banka yeniden doğrulaması gerekir).
- **Süre bitince doğru hamleyi göster (3 Kas 2026, kullanıcı):** "Üzgünüz" penceresinde "Sonraki" + "Kapat"; Kapat → doğru hamle tahtaya taslak taşlar olarak yerleşir (`phase='review'`), tahta kilitli, üst kartta ÇIK'ın yanında SONRAKİ. Hamleyi bankada TUTMADIK (yeniden üretim ~45 dk + ~2× boyut); cihazda `utils/hamleAviSolve.ts` (YZ çözücüsü, ~0,1-0,5 sn) pencere açılırken arka planda bulur. `verify-hamle-avi` cihaz çözücüsünün bankayla AYNI anahtarı verdiğini kilitler. Tahtadaki "+N" ham puan, mesaj net puanı yazar.
  - **İnce ayar (3 Kas, kullanıcı):** "Kapat'a basınca…" ek metni KALDIRILDI; mesaj "Doğru hamle: KELİME — vergi dahil toplam N puan" (N = NET); SONRAKİ/ÇIK düğmeleri dar (px-2, 10 px, tracking 0.5) — 320-390 px genişlikte üst kart taşmıyor (ölçüldü).
- **iOS'ta sürüklerken tahta titriyor (3 Kas 2026, kullanıcı):** sebep, `App.tsx`'teki "sürüklerken `touchmove`u engelle" yedeğinin (ve takılı sürüklemeyi temizleyen visibility/blur yedeğinin) Hamle Avı'na taşınmamasıydı — iOS sürükleme sırasında sayfayı (`#root`) kaydırıp esnetiyordu. İkisi eklendi; `touch-action: none` TEK BAŞINA yetmez. Yeni bir sürükleme ekranı yazılırken bu iki yedek de KOPYALANMALI. Chromium'da doğrulanan: sürüklerken `touchmove` iptal ediliyor, bırakınca serbest; gerçek iOS'ta etkisi preview'da kullanıcıdan teyit edilecek.

- **Gizlilik metni TASLAĞI — Hamle Avı (3 Kas 2026; ONAY BEKLİYOR, `LegalContent.tsx`e HENÜZ işlenmedi):** kaynak tek (`src/legal/LegalContent.tsx` → hem `PrivacyModal` hem statik `/gizlilik/`). Yeni kullanıcı verisi: `hamle_avi_stats` (en yüksek seri + görülen bulmaca kimlikleri; hesapta sunucuda, misafirde yalnızca cihazda). Önerilen değişiklikler:
  1. **§2 Toplanan Veriler** — "Oyun istatistikleri" maddesinden sonra yeni madde: *"Hamle Avı bulmacalarında ulaştığınız en yüksek seri (rekor) ve daha önce karşınıza çıkan bulmacaların numaraları — aynı bulmacayı size tekrar göstermemek ve rekorunuzu cihazlarınız arasında taşımak için. Bu bilgi yalnızca size görünür; k-lig'e ya da lider tablosuna yansımaz. Üye değilseniz yalnızca cihazınızda tutulur, sunucuya gönderilmez."*
  2. **§5 Veri Saklama Süresi** — silme kapsamı listesine "k-lig puanınız," sonrasına *"Hamle Avı rekorunuz ve görülen bulmaca listeniz,"* (FK `on delete cascade`; uçtan uca silme testi YAPILMADI, test hesabıyla doğrulanmalı).
  3. **"Son güncelleme: 18 Ekim 2026"** → yeni tarih.
  4. §3 (kullanım amacı) için ayrı madde GEREKMEZ: "Oyun deneyiminin kişiselleştirilmesi" zaten kapsıyor.
  Terms'e dokunulmaz. Mağaza formları (Play Data safety / App Store gizlilik cevapları) için: bu veri mevcut "oyun istatistikleri" kategorisine girer, ayrı satır beklenmiyor — `marketing/*/console-formlari.md` ile teyit edilmeli.
- **Kelime anlamı (3 Kas 2026, kullanıcı: tahtadaki kelimeler zaten ortada, oyuna fark etmemeli):** tahtadaki oynanmış kelimeye dokununca `MeaningModal` açılır; **taslak taş varken AÇILMAZ** (App.tsx ile aynı kural, ıskalama kurtarma o dalda). Süre anlam penceresi açıkken de akar. Doğru hamlenin kendi kelimesi (review'daki taslak taşlar) anlam açmaz.
  - **Asıl kullanım (3 Kas, kullanıcı):** anlam en çok süre bitince doğru hamle tahtada görünürken işe yarar ("kişinin bilmediği kelime"). Review'da (`phase='review'`) tahta kilitli olsa da dokunuş anlam açar ve **taslak kuralı geçersiz** — taslak orada cevabın kendisi; hem doğru hamlenin kelimesi hem tahtada önceden duran kelimeler. Pencere `pointerup`'ta açılır + `swallowNextClick` (yoksa compat click modalı kapatırdı; fare ve dokunmatikte doğrulandı). Mesaj: "… · Anlamı için kelimeye dokun".
- **Gizlilik metni İŞLENDİ (3 Kas 2026, kullanıcı: *"Ok, işle"*):** `src/legal/LegalContent.tsx` — §2'ye Hamle Avı rekoru/görülen bulmacalar maddesi, §5 silme listesine eklendi, "Son güncelleme: 3 Kasım 2026". Metin tek kaynaktan hem `PrivacyModal`'a hem `/gizlilik/` statik sayfasına gider (legal smoke testleri 7/7 geçti). AÇIK: (1) hesap silme akışının test hesabıyla uçtan uca doğrulanması, (2) mağaza formlarının (`marketing/*/console-formlari.md`) teyidi.
- **Gizlilik metni — açık iki madde KAPANDI (3 Kas 2026, kullanıcı):** (1) hesap silme akışını web yayına girince KENDİSİ test hesabıyla deneyecek (yayın öncesi şart değil); (2) mağaza formları (Play Data safety / App Store gizlilik) etkilenmiyor — değişiklik YOK.
- **Canlı mesaj hatası (3 Kas 2026, kullanıcı):** geçersiz bir deneme kelimesinde de "Oyna tuşuyla kelimeyi onayla." yazıyordu — çünkü yalnızca reducer'ın `PLACE_TILE` mesajı (`state.message`) gösteriliyordu, o geçerliliğe bakmaz. `App.tsx`'in `liveMessage` kuralı (taslak GEÇERSİZSE `moveStatus.reason` kırmızı; GEÇERLİYSE "Oyna tuşuyla…" yeşil) Hamle Avı'na taşındı. Ders: bir ekranı `App.tsx`'ten kopyalarken yalnızca etkileşimi değil MESAJ/durum şeridi mantığını da karşılaştır.
  - **İpucu metni KALDIRILDI (3 Kas, kullanıcı):** "· Anlamı için kelimeye dokun" 2-3 kelimeli bir hamlede mesajı 3 satıra uzatabilirdi; özellik duruyor, yalnızca açıklayan metin yok.
- **Durum/mesaj akışı denetimi (3 Kas 2026, `App.tsx` Oyna akışı ↔ Hamle Avı) — dört bulgu, dördü düzeltildi:** (1) doğru hamle `PLAY` ile oynanınca reducer sırayı RAKİBE geçirir; `state.current`e bakan rafı/rozeti/çizgiyi "Tebrikler" penceresinin arkasında rakibin dolgu taşlarına (EEEEEEE) ve rengine çeviriyordu → oyuncu `initialRef.current.current` (pozisyon sahibi) ile sabitlendi; (2) "N puan aldın — daha iyisi var" notu bir sonraki Oyna'ya kadar canlı mesajı (geçersizlik nedeni) örtüyordu → yeni taş konunca/alınınca kalkar; (3) süre dolarken açık kalan joker penceresi review'da kilitli tahtaya taş koyabilirdi → `finish`te kapanır; (4) parmak tahtadayken süre bitince bırakma sonuç aşamasında iş yapabilirdi → `endDrag` `canAct` kontrolü. Üçü kodda eski sürümle karşılaştırmalı test edildi (eski kodda düşüyor, yenide geçiyor). Bilerek FARKLI: Oyna'da "Sınır İhlali" vergi onayı YOK (vergi bulmacanın parçası), sunucu kelime doğrulaması YOK (yerel sözlük).
- **Üst şerit başlığı (3 Kas, kullanıcı):** "🎯 HAMLE AVI" büyük + kalın (`clamp(11px, 10vw − 21px, 13px)` (önce 15 px'ti, "bir tık küçültelim" dendi), `font-bold`, koyu metin rengi); header yüksekliği değişmedi (tahta üst kenarı 128 px, ölçüldü). 320 px'te 15 px logoya yapışıyordu → ekrana göre ölçeklenir.
- **"Nasıl Oynanır → Detaylı Kurallar"a Hamle Avı bölümü (3 Kas 2026, soru; KARAR BEKLİYOR):** `HelpModal.tsx` hem uygulamadaki pencereyi hem SEO sayfası `/nasil-oynanir/`'ı besliyor ve **mobil `help_text_parity_test.dart` web'deki HER `<Section title>`'ın `help_modal.dart`ta da olmasını zorluyor** (web CI `parite` işi koşuyor). Yani web'e bölüm eklemek, Dart ikizi olmadan `main`'i KIRMIZIYA çevirir; Dart ikizi ise `mobile/` dosyası = mobil derleme + iOS onayı donması. Öneri: bölümü web + port İKİZİ birlikte, mobil PR'ıyla ekle; o zamana kadar açıklama Hamle Avı'nın kendi tanıtım penceresinde. Taslak metin hazır (bkz. sohbet; ~4 cümle).
  - **KARAR (3 Kas 2026, kullanıcı: *"Tamam, o zaman mobil PR'ında ekleriz"*):** "Detaylı Kurallar"a Hamle Avı bölümü MOBİL PR'ıyla birlikte, web (`HelpModal.tsx`) + port (`help_modal.dart`) İKİZİ aynı anda eklenir; web yarısı bölümsüz yayına çıkar. Taslak metin yukarıdaki sohbet metni (vergi dahil · 3 dk · seri/rekor · süre bitince doğru hamle · k-lig'e karışmaz). `help_text_parity_test.dart` bölüm başlığını ("Hamle Avı") ve alt sınırı (şimdi ≥11 → 12) birlikte kilitler.
- **Admin ölçümü + gizlilik (3 Kas 2026, kullanıcı):** kapsam = üye + misafir ANONİM; kutular = oynayan kişi/toplam oyun · bulma oranı · süre/seri · günlük trend. `hamle_avi_events` + `admin_hamle_avi_stats` canlıda, istemci kaydı + admin kartı yazıldı. Gizlilik §6 "sekiz → DOKUZ durum" (9) + mobil ikiz (`legal_modals.dart`, Parça 256) AYNI PR'da (web CI parite işi kırmızıydı: web tarihi 3 Kasım, port 18 Ekim). Ayrıntı: `docs/decisions/admin-panel.md` → "Hamle Avı kartı". **Merge bir mobil derlemeyi tetikler.**
- **KARAR (3 Kas 2026, kullanıcı: *"gizlilik metnini web'de güncelleme o zaman. Mobil çıkacağı zaman 2 tarafı da birlikte yaparız"*; iOS 1.1.5 hâlâ In Review):** Gizlilik metni web yayınında GÜNCELLENMEZ — `LegalContent.tsx` + `legal_modals.dart` + `legal_text_test.dart` `main`'in hâline döndürüldü, PR'da `mobile/` dosyası YOK (merge mobil derlemeyi TETİKLEMEZ, iOS onay durumundan bağımsız). **Sonuç: metin yayınlanmadan sunucuya yeni veri gitmez** → `HAMLE_AVI_SERVER_ENABLED = false` (`src/lib/hamleAviApi.ts`): hesapta rekor/görülenler senkronu ve anonim sonuç ölçümü KAPALI; rekor ve görülenler yalnızca CİHAZDA (localStorage). Admin kartı "Ölçüm KAPALI" der. Sunucu tarafı (tablolar `hamle_avi_stats`/`hamle_avi_events`, RPC'ler, admin kartı) CANLIDA ve hazır. **Mobil PR'ında yapılacaklar (web+port ikizi BİRLİKTE):** (1) §2 rekor maddesi, §5 silme listesi, §6 "sekiz → dokuz" (9) + tarih — taslak yukarıda, Dart ikizi + `legal_text_test.dart` dizeleri ("sekiz"→"dokuz", Hamle Avı cümleleri); (2) `HAMLE_AVI_SERVER_ENABLED = true`; (3) "Detaylı Kurallar" Hamle Avı bölümü (`HelpModal` + `help_modal.dart`); (4) hesap silme akışının test hesabıyla doğrulanması. Bu turun denenmiş Dart ikizi git geçmişinde (commit `af027be`, `mobile/app/lib/src/ui/auth/legal_modals.dart` + `test/legal_text_test.dart`; tam paket 1281/1281 geçmişti).
- **KARAR (3 Kas 2026) — gizlilik GECİKMELİ, veri AÇIK (kullanıcı: *"Bu bütün kurguyu bozuyor. Benim dediğimi yap. 1 hafta 1.1.6 gelene kadar, gizlilik metnini güncellemeden verileri (hepsini) daha önce kurguladığımız gibi gönder… Yeni sürümde hem mobil, hem web gizlilik güncellensin."*):** önceki "sunucu verisi KAPALI" kararı (yukarıdaki KARAR 3 Kas) GEÇERSİZ. `HAMLE_AVI_SERVER_ENABLED = true` — hesapta rekor/görülenler senkronu + anonim sonuç ölçümü + admin kartı çalışır. **Bilinen, bilerek kabul edilen sapma:** Gizlilik Politikası bu verileri 1.1.6'ya kadar (~1 hafta) ANLATMIYOR; ben (ajan) riski açıkça yazdım (aydınlatma yükümlülüğü, metin ↔ davranış ayrışması, mağaza beyanları) ve kullanıcı yine de bu yolu seçti. Hafifleten: anonim olayda hesap kimliği YOK; hesaba bağlı olan yalnızca rekor sayısı + görülen bulmaca numaraları. **ZORUNLU takip (1.1.6, hedef kesim 9 Kasım):** gizlilik metni WEB + PORT İKİZİ birlikte (§2 rekor maddesi · §5 silme listesi · §6 "sekiz → dokuz" (9) · tarih; Dart ikizi + `legal_text_test.dart` dizeleri — taslak ve denenmiş ikiz git geçmişinde `af027be`). ⚠ **1.1.6 kayarsa istisna UZAMAZ:** metin web'de tek başına yayınlanır (parite testini mobil dosyayla birlikte) ya da bayrak kapatılır. PR'da `mobile/` dosyası YOK → merge mobil derlemeyi tetiklemez.
  - **DOĞRULANDI (5 Kas 2026, kullanıcı): GECİKMELİ karar GEÇERLİ, hepsi 9 Kasım treninde.** Gizlilik metni + Yardım "Hamle Avı" bölümü web ÖNCE yayınlanmak istendi ve vazgeçildi: web tek başına merge edilirse `help_text_parity_test` (web'deki her bölüm portta olmalı) ve `legal_text_test` ("dokuz durum" iki tarafta aranır) web CI'ın `parite` işinde düşer ve `main` 4 gün kırmızı kalır; testleri gevşetmek `mobile/app/test`'e dokunup mobil derlemeyi tetikler, CI'dan hariç tutmak ise engellendi. Yani: #924 (gizlilik + Yardım bölümü, web+port TEK PR) 1.1.6 YAYINA çıkınca/9 Kasım treniyle gider; "Son güncelleme" tarihi o gün web+port birlikte yazılır. Yardım bölümünün ikinci kopyası (#937) kapatıldı (#924'teki daha eksiksiz). Hamle Avı'nın web'deki canlı hâli yardımsız/eski gizlilik metniyle kalıyor, bu bilinçli.
  - **Süre netleşti (3 Kas 2026, kullanıcı: *"1.1.6 ne zaman yayına çıkarsa diyelim"*):** istisnanın bitişi TAKVİM değil **1.1.6'nın yayına çıkması** ("~1 hafta / 9 Kasım" yaklaşık öngörüydü; kesim 9 Kasım ama mağaza yayını günler sonra olabilir, kayarsa istisna da uzar — kullanıcı bunu bilerek kabul etti, yukarıdaki "kayarsa uzamaz" şartı KALDIRILDI). Gizlilik metni web+port TEK PR'da gelir; web yarısı o PR'ın merge'ünde (kesim günü), uygulamadaki yarısı mağaza yayınında canlı olur — web'in metni uygulamadan önce güncel olması doğru yön. **Hatırlatma:** 1.1.6 yayına çıkınca bu madde KAPANMALI (metin yayında mı kontrolü) — ROADMAP #48 satırı bunun tek takip yeri.

- **Süre biterken asılı kalan hayalet taş (4 Kas 2026, kullanıcı canlıda gördü, web):** `Rack.tsx` taşın `onPointerUp`/`onPointerCancel` dinleyicilerini `draggable` false olunca SÖKÜYOR (`draggable={canAct}`); süre biterken parmak raf taşının üzerindeyse bırakma olayını kimse yakalamıyor, `setGhost(null)` çalışmıyordu. Düzeltme `HamleAvi.tsx`: evre `play` dışına çıkınca sürükleme zorla temizlenir. Kapı: `tests/smoke.spec.ts` → "Hamle Avı: süre biterken sürüklenen taş ASILI KALMAZ" (`page.clock` ile; düzeltme geri alınınca düşüyor — duyarlılığı ölçüldü). **Ders:** bir elementin olay dinleyicisi koşula bağlıysa (`cond ? handler : undefined`), koşul düştüğünde o dinleyiciye bağlı jest durumu da temizlenmeli. Port (`hamle_avi_screen.dart`) dinleyicileri koşula bağlamıyor; onun ayrı düzeltmesi #924'te (Parça 256). Normal oyun ekranı (`App.tsx`) aynı `Rack` desenini kullanıyor: orada `draggable={canAct}` süre-bitişi yerine sıra/oyun-sonu ile düşüyor, aynı kalıp bir gün tekrar bakılabilir.

- **MOBİL PORT (3 Kas 2026, taslak PR `claude/hamle-avi-mobil`, 9 Kasım treni):** yazıldı — `mobile/docs/parca-log.md` → Parça 256. Gizlilik metni (§2 rekor maddesi, §5 silme listesi, §6 "dokuz durum" + (9) ölçüm cümlesi, "Son güncelleme: 3 Kasım 2026") ve "Detaylı Kurallar › Hamle Avı" bölümü BU PR'da web+port birlikte; **gizlilik metni tarihi merge gününe çekilmeli** (3 Kasım yazıldı; yayın 9 Kasım+ ise `LegalContent.tsx` + `legal_modals.dart` tarihi ve `legal_text_test` tek yerden eşit kalır — tarihi iki tarafta birlikte değiştir). (9) maddesi `is_guest` bayrağını (girişli olup olmadığı) açıkça sayıyor — sunucu koyuyor, kimlik değil. 375 pt × 1,3 yazı ölçeğinde `OYUNU BAŞLAT` ilk kareden düştü (Hamle Avı satırı ~126 px, kullanıcının "her yerde en üstte" kararının bedeli) — muafiyet `setup_screen_test`te yazılı.


## Oyun geçmişi: skor kutusuna dokununca skor kartı — ERTELENDİ, kod YOK (10 Kasım 2026)

**İstek (kullanıcı):** Oyun geçmişinde bir oyun açılınca üstte çıkan kişi/puan
kutularına dokunulunca o kişinin skor kartı açılsın; tahtaya dokunulunca
Paylaş / Tekrar Oyna / Kapat çıksın. **Karar (aynı gün, kullanıcı):** *"Bu
konudan vazgeçtim şimdilik."* Hiçbir şey yazılmadı; bu kayıt, ileride
konuşulanların referansı.

**Bulgular (koddan, ölçüm değil okuma):**
- **Tahtaya dokununca menü ZATEN VAR**, iki platformda: web `GameHistoryModal.tsx`
  (`ActionSheet`: Paylaş · Tekrar Oyna · Kapat) ↔ port `score/game_history_modal.dart`
  (`showActionSheet`, `_openBoardSheet`); 4 Eylül 2026'da kullanıcı isteğiyle
  eklendi. **"Tekrar Oyna" yalnızca kendi geçmişindeki CANLI oyunlarda** çıkar
  (`online_game_id` dolu + `userId` boş); YZ'ye karşı yerel oyunda yalnızca
  Paylaş/Kapat. İstek bunu bilmeden gelmişti; kullanıcı bir ekranda
  görmüyorsa ayrı bir hata olarak bakılır.
- **Skor kutuları tıklanabilir DEĞİL:** web `ScoreBoxRow` (`GameHistoryModal.tsx`)
  ↔ port `score/score_box_row.dart`. Canlı oyun ekranının üst kutuları ise
  zaten skor kartı açıyor (`OnlineGameScreen.tsx` → `handlePlayerBoxClick`).
- **Engel = kimlik:** geçmiş kaydındaki oyuncu satırı (`GamePlayerSnapshot`,
  `database.types.ts`) yalnızca `name, score, is_ai, surrendered?, colorIndex?`
  taşır — **`user_id` YOK**, yani kutu hangi kişiyi temsil ediyor bilinmiyor.

**Tasarım seçenekleri (hangisi yapılırsa):**
1. **Dokununca sorgula (önerilen):** Canlı oyunun koltuk listesi (kimliklerle)
   çekilir, dokunulan kutu koltukla eşleşir, mevcut `PlayerScoreCard` /
   `showPlayerScoreCard` açılır. Veri tabanı ve gizlilik metni DEĞİŞMEZ; eski
   kayıtlarda da çalışır. Oyun başına bir kez çekilip saklanır.
2. **Kayda `user_id` yaz:** yeni kayıtlarda çalışır, eskilerde çalışmaz; veri
   sözleşmesi + gizlilik metni etkilenir. Önerilmedi.
- **YZ'ye karşı yerel oyun:** yalnızca KENDİ kutun anlamlı; YZ kutuları
  tıklanmaz (kartları yok).

**Asıl risk — YANLIŞ KİŞİNİN KARTI** (hiç göstermemekten kötü): kutu ↔ koltuk
eşleştirmesi SIRA numarasıyla yapılırsa eski kayıtlarda kayabilir
(`20260729081244_fix_online_finish_players_order.sql` bir kez oyun bitiş kaydının
oyuncu sırasını düzeltmişti). Eşleştirme **renk numarası + ad** birlikte
olmalı; emin olunamayan kutu tıklanabilir yapılmaz.

**Yapılmadan ÖNCE doğrulanacak iki şey (yapılmadı):**
- Biten Canlı oyunun koltuk listesi, katılımcı olarak sorgulanabiliyor mu (yetki)?
- `colorIndex` eski kayıtlarda dolu mu (sonradan eklenmiş; eskilerde yok →
  o kayıtlarda kutular tıklanamaz kalır).

**Kapsam kuralları (yapılırsa):** web + port ikizi AYNI PR'larda; mobil yarısı
taslak PR olarak sürüm trenini bekler (`mobile/docs/surumler.md` → "SÜRÜM TRENİ").

## Wordiki — Kelimeki'nin İngilizce sürümü: AYRI UYGULAMA, ŞİMDİ DEĞİL (8 Aralık 2026)

**Karar (kullanıcı + ajan önerisi, 8 Ara 2026):** İngilizce sürüm **ayrı bir uygulama olarak, "Wordiki" adıyla** yapılır; Kelimeki'ye dil seçeneği EKLENMEZ. **Wordiki.com kullanıcıda (alan adı alınmış).** Hiçbir yerde kayıt yoktu (ROADMAP/backlog/yol haritası taranıp doğrulandı); kod ve takvim YOK.

**Neden ayrı uygulama:** İngilizce kitle Kelimeki'yi mağazada bulamaz (arama, marka, ekran görüntüsü ve açıklama Türkçe) — dil seçeneği o kitleye ulaşmak için hiçbir şey yapmaz. Ayrı uygulama kendi mağaza sayfasını, ölçümünü ve markasını alır; Türkçe uygulamanın ölçümleri kirlenmez.

**Neden ŞİMDİ DEĞİL:**
1. **Kelimeki'nin kendi sinyali henüz yok** — haftalık yeni cihaz 168 → 30, Hamle Avı dönüşü ve misafir→kayıt oranı zayıf (8 Ara okumaları: `marketing/buyume-yol-haritasi-kasim-2026.md` §3c, ROADMAP "Reklam kesik" satırı). Ürün tutmadan ikinci ürünü bakmak erken.
2. **İngilizce pazar çok daha rekabetçi** (Wordle, Words with Friends, Scrabble GO); ayda ≈₺6.000 bütçeyle yarışılmaz. Avantaj Türkçe'de.
3. **Motor Türkçe'ye bağlı:** motorun dört kopyası (web `src/`, Dart `kelimeki_core`, Edge `_game/`, SQL `_km_*`), `trUpper`/`trLower`/`trCompare`, harf dağılımı ve puanları (`src/data/tiles.ts`), ~63 bin kelimelik sözlük, anlamlar (GTS kaynaklı), joker harf seti. Köşe bölgesi mekaniği dilden BAĞIMSIZ (taşınabilir olan oyunun özgün yanı).

**Bugün ucuz yapılabilecekler (maliyet ≈ 0, kullanıcıda):** mağaza adı / Play paket kimliği / sosyal hesap adlarını rezerve et, "Wordiki" markasını kontrol et; Wordiki.com'u şimdilik tek sayfa / bekleme listesi aç (İngilizce ilgiyi ölçmenin en ucuz yolu).

**İleride sıra (karar tetikleri):**
1. Kelimeki'de eşikler tutarsa (Hamle Avı dönüşü ≥%30, 1.1.8 kayıt çağrısı ≥4/15; ROADMAP satırları) → ürün çalışıyor demektir.
2. **Önce Hamle Avı'nı İngilizce yap, tam oyunu DEĞİL** — tek kural, küçük bulmaca bankası; reklam kancası olarak zaten test ediliyor (ROADMAP #53 — 11 Ara 2026'da kapandı: doğrudan giriş yok, reklam ana sayfaya gider). İngilizce ilgi varsa tam oyuna geç.
3. Tam oyun için motor **"dil paketi"** olarak parametreleştirilir (alfabe, taş dağılımı, sözlük, karşılaştırma) — ÖNCE Kelimeki içinde, golden vector'lar regresyonu yakalar. Dört kopya + port ikizi AYNI işte.

**İngilizce SÖZLÜK LİSANSI — web aramasıyla DOĞRULANDI (8 Ara 2026, ajan; birincil lisans dosyaları ÜRETİMDEN ÖNCE yeniden okunacak, hukuki görüş DEĞİL):**

| Amaç | Kaynak | Lisans (bulunan) | Üretimden önce |
|---|---|---|---|
| Geçerli kelime | **ENABLE** (WORD.LST) | **Kamu malı** — SCOWL'un `Copyright` dosyası: *"The ENABLE master word list, WORD.LST, is herewith formally released into the Public Domain"* ([kaynak](https://sources.debian.org/src/scowl/7.1-1/Copyright/)) | ⚠ Derleyici adı kaynaklarda ÇELİŞİYOR (Grady Ward ↔ Mendel Cooper); kelime sayısı sürüme göre 172.8xx–173.5xx — kullanılacak dosyanın TAM sürümünü ve sayısını kaydet. TWL ile AYNI değil |
| Sıklık/katman | **SCOWL** | Serbest, BSD/MIT benzeri; telif bildirimi korunmak şartıyla kullan/değiştir/sat ([Debian copyright](https://metadata.ftp-master.debian.org/changelogs/main/s/scowl/stable_copyright)) | ⚠ Parçalı: bazı bölümler kendi lisansında (Ispell ek dosyası, WordNet'ten gelen çekim verisi); kaynaklar 2002-2004 tarihli — SON sürümün `Copyright` dosyasını oku |
| Anlamlar | **Open English WordNet** | **CC BY 4.0** (2019-2022 sürümlerinin hepsinde; Oxford Text Archive kayıtları) ([kaynak](https://llds.ling-phil.ox.ac.uk/llds/xmlui/handle/20.500.14106/2571-2022?show=full)) | Atıf uygulamada GÖRÜNÜR olmalı (Hakkında/Koşullar); sürüm seç (2022 doğrulandı, 2024 var ama tarihi doğrulanmadı) |
| Anlamlar (yedek) | **Wiktionary / kaikki.org** | **DOĞRULANAMADI.** Wiktionary'nin CC BY-SA 3.0 + GFDL ikili lisansı bir İKİNCİL kaynakta geçti (4.0 mı, güncel mi belli değil); kaikki.org'un kendi lisans metni bulunamadı | kaikki.org + Wikimedia kullanım şartlarını OKU; CC BY-SA "share-alike" TÜRETİLMİŞ VERİYE (anlam veritabanına) geçer — uygulama koduna geçip geçmediği ayrıca düşünülmeli |
| — | **Princeton WordNet** | **DOĞRULANMADI** (arandı, bulunmadı) | Open English WordNet zaten onun türevi; doğrudan kullanılacaksa lisansı oku |

**KAÇIN:** **Collins Scrabble Words** — HarperCollins'in lisans koşulları bulunamadı, ticari kullanım için doğrudan izin gerekir; **TWL/NASPA** — NASPA kendi listeleri için kademeli lisans yayınlıyor (ticari kademe vaka bazlı) ([kaynak](https://scrabbleplayers.org/w/Licensing)). ⚠ **"SCRABBLE" kelimesi Mattel markası** (Collins kitaplarındaki marka bildirimi) — uygulama adında/mağaza metninde KULLANMA. Wordle'ın kendi listesinin kaynağı belirsiz, dayanak yapılmaz.

**Kalan açık iş:** ENABLE + SCOWL + Open English WordNet üçlüsünün lisans dosyaları indirilip sürüm/sayı ile bu tabloya işlenecek; Wiktionary yedeği kullanılacaksa share-alike kararı verilecek. Kullanıcı verisi/gizlilik: ayrı uygulama = ayrı Gizlilik/Koşullar.

## Kelime Avı — süreli kelime tahmin modu, Hamle Avı kardeşi — KARARLAR VERİLDİ, WEB İLK SÜRÜM YAZILDI (11 Aralık 2026, ROADMAP #54)

**Kullanıcı fikri (11 Ara 2026):** *"Bunu hamle avı gibi süreli yapmak ve rekor tutmak. Mesela 5 dk içinde
çözmek, sonrakine geçmek. Herkese aynı bulmaca değil, hamle avı gibi her seferinde random farklı kelimeler
olabilir."* **Ad kararı (aynı gün, kullanıcı): "Kelime Avı".**

**Neden günlük Wordle DEĞİL:** Türkçe Wordle 2022'den beri var ve büyük (Bundle bünyesinde, 2,5 milyon
kişiye ulaştı; Techolay gibi yeni kopyalar da çıkıyor) — "herkese aynı günlük kelime" bir edinme kancası
olarak zayıf. Süreli + sınırsız + seri piyasada yok, ve Kelimeki'nin Hamle Avı kalıbına oturuyor.

**Fikri mülkiyet:** NYT, Wordle kopyalarına DMCA bildirimleri gönderdi (2024); gerekçe Wordle ADI ve
görünüşü (düzen + yeşil/gri/sarı kareler). Oyun kuralı korunmuyor. → "Wordle" kelimesi uygulamada/mağaza
metninde GEÇMEZ, renkler Kelimeki paletinden.

**Veri (11 Ara 2026, `src/data/words.ts` sayımı):** 5 harfli 5.745 kelime, hepsinin anlamı var →
tahmin doğrulama listesi HAZIR. Cevap listesi DEĞİL: sözlükte bilinmeyen kelimeler çok ("süluk",
"efsus", "çekçe"); seri modunda oturum başına 20-30 kelime harcanır → **≥1.500 seçilmiş yaygın kelime**.
Sözlükte sıklık verisi yok: ajan aday çıkarır, kullanıcı ayıklar. Sözlük yalnızca madde başı → çekimli
biçim ("evler") geçersiz; kural metninde yazılmalı. Fark: çözünce TDK anlamı gösterilir.

**Cevap havuzu — KARAR (11 Ara 2026, aynı gün üç adımda değişti):** önce "≥2.500 seçilmiş kelime, iki kademe
(~1.500 ile çık, sonra ekle)" denildi. Kullanıcı sorunu gördü: *"1500 kolay kelime ile başlayıp sonra daha
zorları eklediğimizde rekor avantajı sonradan gelenler için aynı olmayacak."* Tüm 5.745'i düz rastgele
çekmek de elendi: rastgele örnekte ~%25-30 bilinmeyen kelime ("süluk", "ardak", "çekçe", "efsus") → 10'luk
seriye bilinmeyene denk gelmeden ulaşma şansı ~%3-6, rekor şansa döner. **Son karar (kullanıcı):** *"Tüm
kelimeler olsun ama kolaydan zora doğru çıkartalım."* →
- **Havuz = 5 harflilerin TAMAMI (5.745), hiçbir kelime çıkarılmaz.** Kaba/argo/özel ad ayrımı da YOK
  (kullanıcı: *"Kelimeki'de varsa orada da olabilir."*). Not: Kelimeki'de kelimeyi oyuncu seçiyor, burada
  oyun seçip anlamını gösteriyor — kaynak yine TDK, risk düşük kabul edildi.
- **Zorluk seriye bağlı:** her kelimeye 1-5 seviye; seri uzadıkça seviye artar (örn. 1-5. kelime seviye 1,
  6-10. seviye 2…; eşikler ilk sürümde sabit). Herkes aynı eğriyle oynar → rekor = ne kadar ileri gittin.
  Absürt kelimeler yalnız çok uzun serilerde çıkar, oyunun tavanı olur. Liste hiç büyümez → sezon gerekmez.
- **Seviye nasıl verilir:** sözlükte sıklık verisi YOK (`meanings.json` yalnız `pos` + anlam; eskimiş/argo/
  yöresel etiketi de yok, metin araması çok gürültülü — "argo" araması "kabak/soğuk"u yakalıyor). Ajan 5.745
  kelimeyi anlamıyla okuyup "ortalama yetişkin tanır mı" ölçüsüyle seviye verir; + harf düzeltmesi (aynı
  harf tekrarı ve ğ/j/f gibi seyrek harf → bir seviye yukarı; Wordle'ın en zor kelimelerinin çoğu tekrar
  harfli). Kaynak sözlükte (GitHub `ogun/guncel-turkce-sozluk`) etiket varsa ilk ayrımda kullanılabilir —
  denenmedi. Kullanıcı YALNIZ seviye 1'i inceler. **Sıra yayından önce DONDURULUR**; seviye/eşik değişirse
  eski rekorlar karşılaştırılamaz.
- ⚠ **Kolay seviye en hızlı tükenir** (her yeni seri oradan başlar; yoğun oyuncu birkaç haftada bitirir →
  kolay kelimeler tekrar gelir). Kabul: rekoru üst seviyeler belirler. Seviye 1 geniş tutulmalı; liste
  bitince yalnız çözülemeyenler döner, tekrar gelen kelime rekora sayılmaz (ilk sürümde).

**Kullanım dayanağı — Hamle Avı canlı verisi (3 Kas – 11 Ara 2026, `hamle_avi_events`, `source='prod'`):**
34 cihaz, 2.273 bulmaca. En çok oynayan 945'lik cihaz = `asnmzr` (üye, en iyi seri 12 = hesabındaki rekor;
kullanıcı: istisna, HARİÇ). Onsuz: 33 cihaz, 1.328 bulmaca, cihaz başına medyan 2, p90 39; yoğun oyuncu
yine var — 886'lık MİSAFİR cihaz (25 farklı gün, günde ~35, 4 hafta) + bir üye 5 günde 157 (günde ~31).
Kelime 1-2 dk'da çözülür (Hamle Avı 3 dk) → yoğun oyuncu günde 50+ kelime harcayabilir.

**Hamle Avı'ndan yeniden kullanılacak:** seri/rekor + "görülenler" (`pickNext`), Başla/Vazgeç kutusu,
sayaç + son 30 sn uyarısı, `hamle_avi_stats`/`hamle_avi_events` deseni, admin kartı, Setup düğmesi.
Motor YOK; yeni iş ekran + 29 harfli Türkçe klavye (I/İ ayrı, `trUpper`).

**Kararlar (11 Ara 2026, kullanıcı):** yalnız **5 harf** · rekor = **en uzun seri → eşitlikte seri
içi tahmin ortalaması (az olan önde) → o da eşitse toplam süre** (ilk karar "eşitlikte süre" idi;
aynı gün değişti, kullanıcı: *"Eşitlikte süre yerine hamle tahmin ortalaması mı daha mantıklı
sanki."* Gerekçe: süre zaten sayaçla sınırlı, tahmin sayısı beceriyi ölçer, yazma hızına/cihaza
bağlı değil ve Wordle'ın bilinen ölçüsü. Ortalama SERİ İÇİ hesaplanır — seriyi bitiren
çözülemeyen kelime dahil değil; aynı seri uzunluğunda ortalama = toplam tahmin / seri, yani ikisi
aynı sıralamayı verir. Tahmin sayısı tam sayı olduğundan eşitlik sık → süre İKİNCİ eşitlik
bozucu) · süre tahminle DEĞİL, **gerçek çözüm sürelerinden** belirlenecek (kullanıcı: *"Süreyi tahmin
etmek yerine gerçek ortalama süreleri öğrenmek mümkün mü? Ona göre belirleyelim."*).
**Neden kendi ölçümümüz:** Wordle'da tahmin sayısı iyi biliniyor (ortalama ≈3,8-4), süre bilinmiyor —
elde yalnızca anketler var ("çoğu 10 dk'nın altında", "günde 12 dk") ve onlar da ekranda kalma
süresi. Türkçe + bizim cevap listemiz farklı zorlukta. **Yöntem:** ilk sürüm **5 dk tavanla** çıkar
(kullanıcının ilk önerisi; tavanın altındaki süreler kesilmeden ölçülür), her bulmacada çözüm süresi +
tahmin sayısı olaya yazılır (`hamle_avi_events` deseni). Yeterli veri (öneri: ~200 çözüm, ≥30 cihaz)
gelince süre dağılıma göre daraltılır (öneri: çözenlerin ~%80'inin bittiği süre). ⚠ Süre değişirse
eski rekorlar karşılaştırılamaz: ölçüm turunda rekor tablosu tutulmaz YA DA süre değişince sıfırlanır
— karar daraltma anında.

**Önerilen sıra:** kararlar → cevap listesi → YALNIZCA web (sürüm treni dışı; ölçüt Hamle Avı ile aynı:
oynayan cihaz + başka güne dönüş) → tutarsa port ikizi. ⚠ Yeni olay kaydı = gizlilik metni (web + port
birlikte, `legal_text_test` kilidi).

**KARAR DEĞİŞTİ — SEVİYE SİSTEMİ İPTAL (11 Ara 2026, kullanıcı: *"Tüm kelimeler ve random getirelim"*; ardından "rastgele + 2 pas").**
Yukarıdaki "Zorluk seriye bağlı / seviye 1-5 / ajan seviye verir / kullanıcı seviye 1'i inceler / sıra dondurulur" maddeleri GEÇERSİZ.
- **Havuz = 5 harflilerin TAMAMI (5.745), düz rastgele, seviye YOK.** Görülenler tekrar gelmez (`pickNext`).
- **Pas hakkı: her seride 2.** Çözemediğin kelime pas ile geçilir, SERİYİ BİTİRMEZ ama seriye de SAYILMAZ. Gerekçe:
  düz rastgele örnekte ~%25-30 bilinmeyen kelime çıkar (10'luk seriye bilinmeyensiz ulaşma ~%3-6, rekor şansa döner); pas bunu
  seviye listesi yazmadan dengeler. Pas kalmayınca çözülemeyen kelime seriyi bitirir. Pas sayısı (2) ilk sürüm değeri, ölçümle gözden geçirilebilir.
- ⚠ Rekor sıralaması (en uzun seri → tahmin ortalaması → süre) pas kullanımını AYRIŞTIRMAZ; pasın rekora etkisi ilk ölçümde bakılacak.
- **Neden seviye verilmedi (kayıt):** ajan taslağı çıkarıldı (5.745 kelime; taban 1: 1.645 · 2: 1.046 · 3: 507 · 4: 2.547; harf
  düzeltmesiyle seviye 1 851'e düşüyordu) ve ~2.500 kelime "bilinmeyen" kovasına girdi — sistemin bakım yükü kazancından fazla bulundu;
  taslak dosyalar repodan silindi (geçmişte `git log -- docs/decisions/kelime-avi-seviye-taslak.tsv`).
- **Kaynak sözlük etiketleri:** `ogun/guncel-turkce-sozluk` depo bu oturumdan ve kullanıcının tarayıcısından 404 → etiket (eskimiş/argo/yöresel)
  kontrolü yapılamadı; seviye iptal olduğu için artık gerekmiyor. İleride sözlük yeniden üretilecekse GTS kaynağının yeni adresi bulunmalı
  (`scripts/build-dictionary.mjs` ve `README.md` eski adrese bağlı).

**UYGULAMA — WEB İLK SÜRÜM (11 Ara 2026, kullanıcı: *"web ekranını yazmaya başla"*).** Maket onaylanarak yazıldı:
- **Üst kısım Hamle Avı ile AYNI** (logo=çıkış, ortada 🎯 KELİME AVI, hesap menüsü; kartta Seri/Rekor · 34 punto Kalan süre · PAS (n) + ÇIK ✕). Pas ayrı rozet DEĞİL, ÇIK'ın yanında buton (Hamle Avı'ndaki SONRAKİ'nin yeri); basınca onay sorulur, hak 0'da pasifleşir.
- **Kurallar (kullanıcı):** *"5 dakika, 6 hamlede kelimeyi bul."* — 5 dk KELİME başına (Hamle Avı gibi bulmaca başına), 6 tahmin, seri başına 2 pas (seri bitince yenilenir), cevap = 5 harflilerin tamamı, düz rastgele, son 50 cevap tekrar etmez. Geçersiz tahmin (sözlükte yok) hak YAKMAZ.
- **Renkler Wordle'ınkiler DEĞİL:** mavi = doğru yer, turuncu = başka yerde, gri = yok (Hamle Avı/oyun paleti). ⚠ Yalnızca renkle ayrılıyor; erişilebilirlik işareti AÇIK (renk körlüğü).
- **Klavye ekranda sanal, sistem klavyesi hiç açılmaz** (i/İ-ı/I, tahtayı itme, iOS zoom). 29 harf Türkçe Q: 10+11+8, alt satırda Sil/Gönder. Masaüstünde fiziksel klavye `keyToLetter` ile (i→İ, ı→I) aynı yoldan girer.
- **Açılış penceresi:** ilk seferde kural maddeleri + "Bir daha gösterme"; işaretleyenlere KISA pencere (metin + Vazgeç/Başla) — oyun kendiliğinden BAŞLAMAZ (Hamle Avı'ndaki 7 Ara 2026 kararı).
- **Yalıtım (Hamle Avı/tanıtımla aynı):** kayıt, `games`, k-lig, istatistik, `funnel_events`, sunucu YOK. Rekor + son cevaplar + "bir daha gösterme" yalnızca `localStorage` (`kelimeki:kelime-avi:v1`). Rekor sırası kodda (`isBetterRecord`): seri → seri içi tahmin ortalaması → toplam süre.
- **Düzeltmeler (11 Ara 2026, kullanıcı, tasarım görselleriyle):** (1) **Simge 🔎** (🔤 ve 🧩 elendi; 🎯 Hamle Avı'nda KALDI) — ana sayfa kutusu, ekran başlığı, açılış penceresi. (2) **Ana sayfada iki buton ALT ALTA** (yan yana yarım genişlik denendi, *"yan yana iyi olmadı"*). (3) **Sonuç penceresi KALKTI:** tahta ile klavye arasında *"Tebrikler! n. hamlede buldun 🎯"* / *"Bulamadın — serin sıfırlandı"* satırı + sağında **SONRAKİ ›** + altında cevabın **TDK anlam kartı** (3 satır, "Tümünü gör ›" → `MeaningModal`); klavye soluk/pasif, üstte PAS pasif. (4) **Sil tuşu:** ⌫ simgesi koyu, tuşun zemini+çerçevesi KIRMIZI (*"sil pek belli olmuyor"*).
- **Giriş metni/pas/Yardım (11 Ara 2026):** giriş cümlesi "5 dakikada ve 6 hamlede kelimeyi bul." (kalın değil); madde listesinde "Mavi" mavi+kalın, "Turuncu" turuncu+kalın; pas onayı yalnızca "Kalan pas hakkın: n". **Yardım:** Kelime Avı açıklaması AYRI `<Section>` DEĞİL, "Hamle Avı" bölümünün içinde iki paragraf — çünkü `help_text_parity_test.dart` web'deki her `<Section title>`ı portta arar ve port henüz Kelime Avı'na sahip değil. Port yazılınca ayrı "Kelime Avı" bölümü açılıp `help_modal.dart` aynı PR'da güncellenmeli. **✅ 12 Ara 2026: yapıldı** — port PR'ı web'de de ayrı `<Section title="Kelime Avı">` açtı, `help_modal.dart` aynı bölümü taşıyor (`help_text_parity_test` başlığı kilitliyor).
- **Yapılmadı (bilerek):** sunucu rekoru/sıralama, ölçüm, mobil port, HelpModal bölümü, gizlilik metni (sunucuya veri gitmediği için gerekmedi — sunucu kaydı eklenirse TermsModal/PrivacyModal GEREKİR).
- **Elle kontrol (otomatik testi yok):** dokunmatikte klavye çift dokunuşla yakınlaşmıyor mu (`touch-manipulation`), küçük ekranda (320 px) 11 tuşlu satır sığıyor mu, süre dolunca "missed", ÇIK onayı (seri>0), servis çalışanı güncellemesi kelime sürerken yeniden yüklemiyor (`setActivelyPlaying`). Tarayıcıda (Playwright, 390×844) doğrulananlar: giriş → açılış → tahmin → sözlükte yok → fiziksel klavye → pas → 6 yanlış → "missed" → Sonraki (pas 2'ye döner) → kısa pencere.

## Harf tahtasında kelime bulma (Boggle tarzı) — üçüncü mini oyun — KARARLAR VERİLDİ, WEB YAYINDA, PORT TASLAK PR'DA (15 Aralık 2026, ROADMAP #57)

**Kullanıcı fikri (15 Ara 2026):** *"Hamle avı, kelime avı gibi yeni bir oyun fikrim var: Boggle. 4X4 ve 5X5 tahtada
kelimeleri bulma. … Diğer oyunların benzer formatında olacak. 4x4 ve 5x5 seçmeli opsiyon. 5 dk süre. Rekor tutma.
Kelime anlamı alanına bulunan kelimeler yanyana virgül ile yazılabilir (linkli tıklanınca anlamı açılır)."*
Maketler ve akışlar: ajanın analiz sayfası (claude.ai artifact, "Harf Ağı — analiz ve maketler", sahibine özel).

**Puan (kullanıcının verdiği tablo; 8+ 11→10 yapıldı, 16 Ara 2026, kullanıcı kararı: orijinal oyunun tablosundan ayrışsın):** 3 harf 1 (yalnız 4×4) · 4 harf 1 · 5 harf 2 ·
6 harf 3 · 7 harf 5 · 8+ harf 10. **En kısa kelime: 4×4'te 3, 5×5'te 4 harf** (kullanıcı onayladı).

**Ölçüm (15 Ara 2026, ajan; tek seferlik simülasyon, repoya girmedi):** `words.ts` (63.857 uygun kelime) +
`tiles.ts` torbası (jokersiz 98 taş, yerine konmadan çekiliş), her boyda 400 rastgele tahta. 4×4: tahta başına
kelime p10 19 · ortanca 46 · p90 93, tahta tavan puanı ortanca 57. 5×5 (4+ harf): p10 18 · ortanca 60 · p90 122,
tavan puanı ortanca 93. 15 kelimenin altında kalan tahta ~%6-7. → Tahtalar arası fark büyük; rekor şansa dönmesin
diye tahta, kelime sayısı bir ARALIĞA düşene kadar yeniden çekilir (karar 5, açık).

**Fikri mülkiyet:** "Boggle" Hasbro markası → uygulamada ve mağaza metninde GEÇMEZ (Wordle dersi); kural korunmuyor.

**Kararlar (15 Ara 2026, kullanıcı):**
1. **Ad: "Harf Ağı" 🔠** (kullanıcı onayladı). "Kelime Bulmaca" soruldu ve elendi: "Kelime Bulmaca"
   Kelimeki'nin KENDİ SEO tanımında geçiyor (`Setup.tsx` ve `Landing.tsx` `<h1>`: *"Ücretsiz Online Türkçe
   Stratejik Kelime Bulmaca Oyunu"*) ve Türkçede çengel bulmacayı çağrıştırıyor.
2. **Rekor:** puan → eşitlikte kelime sayısı → o da eşitse en uzun kelime. Her tahta boyunun rekoru AYRI.
3. **Sonuçta kaçırılan kelimeler:** en uzun 10 tanesi, soluk ve linkli.
4. **BİTİR düğmesi var:** turu bitirir, puan sayılır, rekora girer. ÇIK onay sorar, turu SAYMAZ.
5. **Tahta kelime aralığı: 4×4 40–80, 5×5 50–100** (kullanıcı onayladı). Tahta, kelime sayısı aralığa düşene
   kadar tarayıcıda yeniden çekilir; amaç rekorun şansa dönmemesi. Yayından önce DONDURULUR, sonradan değişirse
   eski rekorlar karşılaştırılamaz.
6. **"YENİ" balonu:** şimdilik tüm mini oyun kutularında kalır.
7. **Önce web** (Kelime Avı gibi yalnızca cihazda, sunucu/ölçüm YOK), mobil port sonra.
8. **Hamle Avı ana sayfada "Kelimeki oyna" bölümüne, "Arkadaşınla Canlı" kartının ALTINA taşınır** (kullanıcı:
   *"o kelimeki oyun formatında, diğerleri farklı"*). "Ya da bir mini oyun dene" altında Kelime Avı + yeni oyun
   kalır. Web PR #1056 (15 Ara 2026). Port ikizi (`setup_screen.dart`) sürüm trenine, ayrı taslak PR.
9. **Bulunan kelimeler kutusu** (kullanıcı onayladı): oyunda sabit yükseklik (~3 satır), içinde kaydırma, yeni
   kelimede sona kayar; sonuçta kalan boşluğu doldurur, bulunan + kaçırılan içinde kaydırılır, her kelime linkli.
10. **Kelimenin yanında puanı parantezde** (kullanıcı onayladı): `İNANÇ (2)`, puan soluk ve küçük, oyunda ve
   sonuçta, kaçırılanlarda da.

**Bilinen tuzaklar:** sözlük yalnız madde başı ("evler" geçmez → kural metninde yaz) · I/İ ayrı taş (`trUpper`) ·
Yardım bölümü port gelince (`help_text_parity_test.dart` web'in her `<Section>`ını portta arar) · sürükleme yeni
dokunmatik etkileşim (`touch-ux-bugs.md`; çapraz için dar isabet dairesi, tahtada `touch-action:none`).

**UYGULAMA — WEB İLK SÜRÜM (15 Ara 2026, kullanıcı: *"web ekranına başla"*):**
- Dosyalar: `utils/harfAgi.ts` (saf: puan, komşuluk/`extendPath`, sözlük ağacıyla `solveBoard`, `generateBoard`,
  `judgeWord`, `missedWords`, rekor) · `utils/harfAgiStore.ts` (`kelimeki:harf-agi:v1`: boy başına rekor, son boy,
  "bir daha gösterme") · `components/HarfAgi.tsx` · `HarfAgiButton` (`HamleAviButton.tsx`, Kelime Avı'nın altında).
- **Ölçüm (`verify-harf-agi`, Node):** aralığa düşen tahta ortalama ~2 çekilişte bulunuyor (en çok 8), tahta başına
  <1 ms (ağaç kurulumu ilk tahtada). Tarayıcıda ayrıca ölçülmedi; aynı kod.
- **Sürükleme:** pointer olayları tahta kabında, taşlarda `onClick` YOK; hücreler arası `gap` yerine hücre dolgusu
  (merkezler tam (sütun+0,5)/boy → isabet ve çizgi ölçümsüz); isabet = hücre merkezindeki %72 çaplı daire.
- **Akış:** açılış penceresi (kısa hâlinde de boy seçici) → Başla'da tahta üretilir → 5:00 → süre/BİTİR (onaylı) →
  sonuç satırı + YENİ TUR (açılışsız, aynı boy). ÇIK yalnız kelime bulunmuşsa onay sorar, turu saymaz.
- **Yapılmadı (bilerek):** sunucu/ölçüm/`funnel_events`, mobil port, Yardım bölümü (`help_text_parity_test`
  web'in her `<Section>`ını portta arar → port PR'ı ekler), fiziksel klavyeyle yazma, gizlilik metni (veri
  sunucuya gitmiyor).
- **Süre boya göre (24 Ara 2026, kullanıcı):** 4×4 → **4 dk**, 5×5 → 5 dk (önce ikisi de 5 dk). Eski 4×4
  rekorları SIFIRLANMADI (kullanıcı onayı: oyuncu sayısı az). Ana ekran düğmesi "4-5 dakikada". 1.2.1 treni.
- **Port kararı (15 Ara 2026, kullanıcı):** *"Eğer web ok olursa mobili 1.2.0'a dahil ederiz. 21.12.26 Pazartesi
  muhtemelen."* → Harf Ağı port ikizi + Yardım bölümü (web `<Section>` ile AYNI PR) + Hamle Avı ana sayfa
  taşınmasının port ikizi, `[Sonraki sürüm]` taslak PR olarak 1.2.0 trenine. Koşul: web cihaz testleri (TESTING.md
  → "Harf Ağı") sorunsuz.
- **Kelime kutusu harf sayısına göre gruplu (2 Oca 2027, kullanıcı; WEB) — karar 3, 9 ve 10'un yerine geçer.**
  Önce tahtadaki kelimelerin uzunluk başına KALAN adedini gösteren tablo istendi (üç maket), sonra vazgeçildi:
  *"kaç harfli kelimelerin olduğunu göstermenin doğru olmadığını anladım … bunu bilmeden denemeler yapması olayı
  daha heyecanlı yapar."* → Adet YOK; satır ancak o uzunlukta ilk kelime bulununca çıkar (boş satır da ele
  verirdi). Uzun üstte, satırda en yeni başta, sığmayan alt satıra iner (*"tek satır (...) olmasına gerek yok"*),
  bulunan oyunda da MAVİ. Sonuçta aynı gruplar: mavi bulunan, gri kaçırılan (başlıkta ikisinin de adedi); kaçırılanların TAMAMI (10 sınırı
  web'de kalktı, `HARF_AGI_MISSED_SHOWN` port için duruyor). Kelime yanındaki puan kalktı (satırda hep aynı).
  Kutu oyunda sabit 76 px yerine boşluğu doldurur (en çok 220 px); tahta boyu değişmedi. Ölçüm (600 tahta/boy):
  8+ harfli kelime 4×4 tahtaların ~%95'inde, 5×5'lerin ~%74'ünde YOK. Rekor etiketi açık sarı "YENİ REKOR! 🎉"
  (turuncu YENİ TUR düğmesiyle aynı renkteydi; kırmızıda 🎉 kayboluyordu, altı renkten kullanıcı seçti). **Port ikizi YAZILDI:** kullanıcı aynı gün
  1.2.2'ye aldı (*"taslak PR ile 1.2.2'ye koyalım"*): #1179, Parça 285 (Yardım'daki "kaçırdığın en uzun kelimelere" →
  "kaçırdığın kelimelere", iki tarafta birden).
- **Port YAZILDI (15 Ara 2026, taslak PR, Parça 271):** ekran/util/depo + Setup yerleşimi + Yardım bölümü (web+port).
  Port farkı: sayfa kaymaz, sürükleme `Listener`la (jest arenası yok). Ayrıntı: `mobile/docs/parca-log.md` → Parça 271.

## Poki.com'da yayın — ŞARTLAR SORULUYOR, kod YOK (25 Aralık 2026)

Kullanıcı 25 Ara 2026'da `destek@` adresinden `hello@poki.com`'a tanıtım + şart sorusu e-postasını gönderdiğini bildirdi
(web münhasırlığı · yalnız Türkçe oyun · gelir paylaşımı · teknik şartlar). **Cevap bekleniyor.**

- **Şartlar okunmadı:** `sdk.poki.com` oturumdan açılamıyor; arama özetine göre Poki açık web'de münhasırlık TERCİH ediyor.
- **Ajan görüşü (kullanıcı kararı DEĞİL):** öncelik değil; münhasır olmayan teklif gelmeden kod yazılmaz. Denenirse ana
  oyun yerine kısa bir mini oyun (Kelime Avı / Harf Ağı) daha uygun. Yalnız YZ'li ayrı derleme teknik olarak mümkün.
