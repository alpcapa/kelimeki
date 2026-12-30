# Seviyeli YZ — Kolay · Normal · Zor (ROADMAP #23)

Bu dosya seviyeli YZ'nin **tasarım kaydı**: nasıl çalışıyor, hangi
algoritma, hangi puan, neden böyle, neyle ölçüldü, neyle kilitli. Faz
kayıtları (ne zaman ne yapıldı) `roadmap-arsiv-cilt-1.md` → "23 · Faz N"de;
açık iş (saha ölçümü) `ROADMAP.md` #23'te. **Bir şey değiştirmeden önce
buradaki "Değişmezler" ve "Kadranlar" bölümlerini oku.**

Tarih: motor Faz 2 (6 Eylül 2026), ürün yüzü Faz 3-4 (6 Eylül), Zor motoru
Faz 5 (7 Eylül 2026, PR #475). Kullanıcı kararları tırnak içinde.

---

## 1. Ürün tanımı

| Seviye | Motor | Hedef (YZ'nin insana karşı kazanma oranı) | k-lig: birinci | 4 kişilikte ikinci |
|---|---|---|---|---|
| **Kolay** | dar arama, havuz 2-5 harf, **en iyi 8 hamleden rastgele biri** (20 Eki 2026'ya kadar 4 / 2-7) | ~%30 | +1 | 0 |
| **Normal** | bugünkü arama, en iyi hamle — DEĞİŞMEZ, sıfır çizgisi | ~%51 (sahada ölçülmüş) | +2 | +1 |
| **Zor** | **geniş arama** (§3), en iyi hamle | ~%70 | +4 | +2 |

- 2 kişilik oyunda ikinci hiçbir seviyede puan almaz; üçüncü/dördüncü
  hiçbir zaman almaz; teslim her seviyede **-2**.
- Seviye yalnızca **yerel YZ oyununda** (2 ve 4 kişilik) seçilir, oyun
  BAŞINDA kilitlenir, 4 kişilikte üç YZ'ye birden uygulanır, oyun içinde
  değiştirilemez (Kolay'da başlayıp son hamlede Zor'a geçmek +4 ederdi —
  puan oyunu). Rövanş seviyeyi taşır.
- **Canlı oyunda seviye YOK**, oradaki YZ hep Normal, puanlar Normal
  tablosuna göre (`play-ai-turn` `findAIMove`'u seviyesiz çağırır).
- Terminoloji TEK: **Zorluk: Kolay · Normal · Zor** ("kolay mod",
  "seviye" gibi üçüncü bir ifade üretme — HelpModal ↔ Landing ↔ portun
  yardım ekranı aynı sözcükleri taşır).
- Kullanıcı kararı (6 Eylül 2026, 23.2 "B"): *"Normal bugünkü gibi
  kalacak. Kolay daha kolay olacak (%30 gibi), zor daha zor olacak (%70
  gibi)."* A seçeneği (bugünkü motoru Zor diye etiketleyip Normal'i
  zayıflatmak) reddedildi: geçmiş kayıtlar ve Canlı YZ tutarsızlaşırdı.
- Kullanıcı kararı (6 Eylül akşamı): *"bilimsel iş yapmıyoruz"* — YZ'nin
  NASIL zayıflatıldığı/güçlendirildiği ürün metnine GİRMEZ; seçicinin
  altındaki açıklama kullanıcıya hitap eden bir cümle + puan cümlesidir.

## 2. Motor — ortak yapı (`src/utils/ai.ts`, üç kopya)

`findAIMove(board, rack, bonuses, owner, corners, isFirstMove, players,
level)` = `pickTopMove(findAIMoves(..., AI_LEVEL_TOP_N[level],
AI_LEVEL_SEARCH[level]))`. Seviye iki kadrana çevrilir:

| Kadran | Sabit (`src/game/constants.ts`) | Kolay | Normal | Zor |
|---|---|---|---|---|
| Liste boyu N ("en iyi N'den rastgele") | `AI_LEVEL_TOP_N` | **4** | 1 | 1 |
| Arama genişliği `{ wide, maxWordLen }` | `AI_LEVEL_SEARCH` | dar, 7 | dar, 7 | **geniş, 8** |

**`findAIMoves` — aday üretimi ve sıralama:**

1. Kelime havuzu: sözlüğün 2..`maxWordLen` harfli kelimeleri, sözlük
   SIRASIYLA (`WORD_SET` iterasyonu = `WORD_LIST` sırası; port
   `WordSource.pool` aynı sırayı korumak ZORUNDA — bkz. §6).
2. İlk hamle (`isFirstMove`): yalnızca rafla hecelenen kelimeler, ev
   karesine (`cornerCell`) kelimenin HANGİ harfinin (`idx`) oturacağı tek
   tek denenerek, iki yönde (17 Ağustos 2026 düzeltmesi — önceden sağ-alt
   köşe 29 puan geride başlıyordu).
3. Sonraki hamleler: tahtadaki her taş çapa; çapa harfi + rafla
   hecelenen kelimeler (`candidatesForAnchor`, harfe göre önbellek) çapa
   üzerinden yatay/dikey `tryPlace` ile denenir. `tryPlace` hattaki mevcut
   taşların kelimeyle eşleşmesini, hattın iki ucunun boş olmasını ve en az
   bir yeni taş konmasını ister.
4. `consider`: oluşan TÜM kelimeler (çapraz dahil) sözlükte olmalı; puan
   `calcScore` (X2 bölgesi / X3 merkez / bingo +25, motorun kuralla aynı
   hesabı). Bölge vergisi: konan taş bir rakip bölgesine giriyor ya da
   sınırına değiyorsa hamle **vergili**dir.
5. İki sınırlı liste: `safe` (vergisiz, ham puanla) ve `any` (hepsi; vergili
   olanlar `score − share·k` ile, `share = round(score·(k+1)/(6k))` —
   `computeInvasionSplit`in AYNI formülü, `territories` önbelleği için elle
   tekrarlanmış). **Vergisiz hamle varsa liste YALNIZCA onlardan oluşur**;
   YZ mecbur kalmadıkça puan paylaşmaz.
6. `insertBounded`: azalan `rank`, **eşitte ilk bulunan önde**, `sort` YOK
   (kararlılık garantisi olmayan sıralama eşit puanlı adayları yer
   değiştirip Dart paritesini sessizce kırar). Döngü SIRASI bu yüzden
   davranışın parçasıdır (§6).

**`pickTopMove` — rastgelelik sözleşmesi:** liste boş → `null`; tek eleman
→ o eleman, `nextRandom()` ÇAĞRILMAZ; birden fazla → TEK `nextRandom()`,
`floor(r·len)`. Sonuç: Normal ve Zor (N=1) hiç rastgele değer tüketmez ve
eski davranışla bayt-eş kalır; Kolay yalnızca gerçekten seçenek varken,
torbayla AYNI enjekte edilebilir kaynaktan (`setRandomSource`) tüketir.

**Hamle yoksa** (`null`): torbada taş varsa tüm raf değiştirilir, torba
boşsa pas — her seviyede aynı (`AI_PLAY`, `gameReducer.ts`).

## 3. Zor = geniş arama (Faz 5)

**Kural baştan beri izin veriyordu, arama üretmiyordu.**
`validatePlacement`in bağlantı şartı "konan taşlardan biri mevcut bir taşa
komşu"dur; Normal'in araması ise yalnızca **tahtadaki tek bir taştan geçen
hattı** dener. İki hamle sınıfı hiç üretilmiyordu:

1. **Paralel diziş:** tüm taşlar yeni, bağlantı yalnızca çapraz
   kelimelerle (bir taşa komşu boş "kanca" hücresinden başlayan hat).
2. **Çok çapalı kelime:** aynı hattaki birden çok tahta taşından geçen
   kelime (tek çapalı aday süzgeci `canSpell(w, raf + 1 çapa)` bunları
   eliyordu).

**Uygulama (`search.wide`):**
- `candidatesForLine(horiz, index)`: hat (satır/sütun) başına aday süzgeci
  — raf + o hattaki TÜM tahta harfleri (kapsayıcı ön eleme; kesin eşleşmeyi
  `tryPlace`/`consider` doğrular). En fazla 26 hat, her biri çağrı başına
  bir kez.
- Döngü: `r`, `c` sırasıyla her hücre. Boş hücre → yalnızca `hasNeighbor`
  ise kanca: `horiz ∈ [true, false]` → hattın adayları → `idx` 0..len-1 →
  `tryPlace` (W[idx] kancaya, yeni taş). Dolu hücre → çapa: aynı yön/aday
  sırası, `idx` çapa harfinin her geçtiği yer.
- Aynı yerleşim birden çok kanca/çapadan yeniden üretilebilir; N=1'de
  zararsız (ilk bulunan kalır). Zor N>1 yapılırsa liste aynı hamleyi iki
  kez taşıyabilir — o gün ayıklama gerekir.
- Havuz 8: çapa + tam raf = 8 harf (bingo yolu). Ölçümde 7→8 tek oyun fark
  etti, 9+ (13'e kadar) HİÇ — 9+ harf yalnızca maliyet.

**Neden bu ve başka bir şey değil — Faz 5 ölçümü (7 Eylül 2026).**
`npm run simulate-ai-levels -- --oyun 200 --motor …`; YZ↔YZ, rakip Normal,
koltuk değişimli (çift oyunlarda aday 2. koltukta), tohum 1, kazanma oranı
beraberlik dışı, GA Wilson %95:

| Aday | Kazanma | Not |
|---|---|---|
| Top1 (sıfır çizgisi — Normal'e karşı Normal) | %52 (45–59) | |
| Havuz 8, tek çapa | %52 | 409 hamlede **0** sekiz harfli — tek çapayla geometrik olarak neredeyse imkânsız |
| Joker cezası 5 / 10 puan | %46 / %43 | zararlı |
| Raf-kalıntı değeri ×0,5 / ×1 / ×2 | %52 / %44 / %32 | nötr → zararlı |
| Bölge farkı 0,5 / 1 puan/hücre | %53 / %52 | nötr |
| Net fark (vergili hamle, rakibe giden payla) | %52 | nötr |
| Gönüllü değişim (en iyi hamle < 6 / 10 / 14) | %52 / %38 / %22 | nötr → çok zararlı |
| Tek katlı ileri bakış, genel raf | %53 | nötr, 8× yavaş |
| Tek katlı ileri bakış, rakibin GERÇEK rafı | %56 (49–63) | yalnızca üst sınır; **hile — SİLİNDİ** |
| **Geniş arama, havuz 7 / 8 / 13** | **%69 / %70 / %70** (63–75) | 8 ve 13 birebir aynı oyunlar |
| Geniş + kalıntı ×0,5 / + joker 5 | %71 / %71 | ayırt edilemez |
| **Geniş arama havuz 8, tohum 1000** | **%72** (66–78) | ikinci tohumda da kapının üstünde |

Ortalama skor Zor 271 ↔ Normal 214; hamle başına 15,1 ↔ 12,1. Geniş arama
hamlelerin ~%65'inde Normal'den farklı bir hamle buluyor. İki ders: hamle
DEĞERLEMESİ (kalıntı, ileri bakış) bu oyunda kazanmıyor — oyun kısa (100
taş), çekiliş varyansı büyük; kazandıran hamle ADAYLARINI çoğaltmak.

**Kullanıcı kararı (7 Eylül 2026):** *"Rakip oyuncunun eline bakmak ve ona
göre oynamak hile kabul edilir; o nedenle, onu yapma."* Rafa bakan ileri
bakış ve (torba boşken çıkarsanabilir raflarla çalışan) oyun sonu çözücü
silindi; motorda rakip rafını okuyan HİÇBİR yol yok. Aynı mesajdaki öneri
(*"7 harfli kelime üretme sınırını açmak"*) geniş aramayı doğurdu.

## 4. Kolay = en iyi 4'ten rastgele (Faz 0) — 20 Ekim 2026'da 8 + 5 harfe çevrildi (§9)

Faz 0 ölçümü (6 Eylül 2026; 200 oyun/N, tohum 1-200, koltuk değişimli;
tablo `product-backlog.md` → "YZ zorluk seviyesi"):

| N | Kazanma (Normal'e karşı) | Ort. skor N ↔ Normal |
|---|---|---|
| 1 | %52 | 216 ↔ 224 |
| 2 | %44 | 207 ↔ 229 |
| 3 | %36 | 196 ↔ 233 |
| **4** | **%33** | 190 ↔ 233 |
| 5 | %22 | 178 ↔ 244 |
| 6 / 8 / 10 | %22 / %20 / %8 | eğri 5-8'de düzleşiyor |

Kullanıcı kararı: **N=4 kalsın**, saha ölçümü konuşsun (kullanıcı iki
Kolay oyununda *"bana pek kolay gelmedi"* dedi; N=8 bir kademe aşağısı
olarak hazır).

## 5. Puan — TEK formül, dokuz kopya

Formül: `leaguePoints(rank, playerCount, surrendered, level)`
(`src/utils/leaguePoints.ts`) — teslim → -2; birinci → Kolay 1 / Normal 2 /
Zor 4; ikinci ve 4 kişilik → Kolay 0 / Normal 1 / Zor 2; başka her şey 0.
`level` `null`/eksik → Normal.

Kopyalar: SQL `league_points_for(rank, player_count, surrendered, ai_level)`
(`immutable`; `player_stats`, `player_stats_overall`, `leaderboard`,
`_award_league_rewards`, `trg_award_league_rewards` — beşi de onu çağırır,
inline `case` YAZMA) · TS · Dart `league_points.dart` · üç kart metni.
Kilit: `npm run verify-league-points` (migration SQL ↔ TS ↔ Dart tablosu,
CI'da). ⚠ `leaguePoints`in `level`ine JS varsayılanı VERME — betik ariteyi
`.length`le okuyor.

## 6. Parite kapıları — üç motor kopyası, aynı davranış

| Kopya | Nerede | Kilit |
|---|---|---|
| Web | `src/utils/ai.ts`, `src/game/constants.ts` | kaynak |
| Dart (port) | `mobile/kelimeki_core/lib/src/ai/find_move.dart`, `constants.dart` (`aiLevelTopN`, `aiLevelSearch`) | golden'lar: `reducer_ai2` (Normal), `reducer_ai2_kolay` (tohumlu Kolay), `reducer_ai2_zor` (geniş arama döngü SIRASI), `ai_level.json` (`topN` + `search` sabitleri) — `dart run test/run_all.dart` |
| Edge | `supabase/functions/_game/ai.ts`, `_game/constants.ts` (`play-ai-turn`) | `npm run verify-edge-engine-parity`: sabit eşitliği + Normal 30 pozisyon + tohumlu Kolay 40 adım + Zor 37 adım (Normal'den sapma sayılır, 0 çıkarsa parametre kayboluyor demektir). Deploy: `verify_jwt` mevcut değerini (true) OKU ve aynen geçir |

⚠ Sürüm turu sırasında `mobile/**` altına (yorum bile olsa) dokunan her
merge `mobile-build`i tetikler ve `mobile-latest`teki paketi üzerine yazar;
Play'e yüklenmemiş bir paket varsa kütükteki koşu numarası/SHA-256 bayatlar.
Portun bayat "Zor Faz 5'e kadar yok" yorumları (`setup_screen.dart` ×2,
`ai_level_parity_test.dart` test adı) bu yüzden 1.0.8 yüklenene kadar
BİLEREK bırakıldı (7 Eylül 2026) — ilk mobil PR'da temizle.

Değişiklik disiplini: web motoru değişirse `npm run generate-golden-vectors`
→ **önce Normal golden'ları git diff boş** (bayt-eşlik kanıtı), sonra yeni
fixture; Dart aynı PR'da; Edge kopyası elle eşitlenir (gövde `diff` ile
birebir olmalı) ve `play-ai-turn` yeniden deploy edilir.

Ürün yüzü paritesi: `mobile/app/test/ai_level_parity_test.dart` web
`aiLevel.ts`i OKUYUP etiketleri, seçilebilir listeyi (`SELECTABLE_AI_LEVELS`
↔ `selectableAiLevels`), hitap cümlelerini, `aiLevelDescription`ın tüm
bileşimlerini ve HelpModal'ın zorluk paragrafını kilitler.

## 7. Değişmezler ve sözleşmeler

- **Normal = bugünkü motor, bayt-eş.** Normal'in davranışını değiştiren
  her şey "seviye işi" değil "motor işi"dir ve golden'ları kırar.
- `GameState.aiLevel?` opsiyonel; **Normal'de JSON'a YAZILMAZ** — eski
  kayıtlar, bulut kayıtları (`local_game_saves.state`), Canlı oyunlar hep
  alansız; port `codec.dart` `as String?` ile okur; `STORAGE_VERSION` bump
  EDİLMEZ. `'normal'` yazmak "aynı şeyi ikinci biçimde söylemek" olur.
- `games.ai_level` nullable (`null` = Normal); `buildGameRecord` yalnızca
  Kolay/Zor'da yazar; kart okuyucuları `aiLevelOf(raw)` ile `null`→Normal.
  Rozet: YZ oyununda her seviyede (Kolay YEŞİL · Normal TURUNCU · Zor
  KIRMIZI, `AI_LEVEL_BADGE_CLASS` ↔ `aiLevelBadgeColor`), Canlı'da HİÇ —
  "YZ oyunu mu" kararı çağıranda (`aiLevelForBadge(raw, isAiGame)`).
- Rastgelelik: N=1 hiç tüketmez; Kolay tek çağrı; yeni bir tüketici
  eklenirse golden replay'in SIRASI değişir (Dart aynı sırayı izlemeli).
- Döngü sırası davranışın parçası (eşitte ilk bulunan) — Dart'ta `sort`
  KULLANMA, sıralı ekleme yap; geniş aramada kanca/çapa → yön → aday → idx
  sırası TS ile birebir.
- Rakip rafına bakan yol YOK (kullanıcı kararı, §3).
- Seçici altı açıklama `aiLevelDescription(level, count, signedIn)`: her
  bileşimde birincilik + ikincilik ("k-lig puanı"; ikincilik 0 ise "puan
  kazandırmaz"), girişsizde puan cümlesinin ARDINDAN ayrı bir not:
  "(Puan takibi üyelik gerektirir)" — nokta CÜMLENİN sonunda, parantezin
  önünde; Zor'un "Bol şans!"ı en sonda (7 Eylül 2026, iki turda). Sayılar
  `leaguePoints`ten türetilir, metin tabloyla ayrışamaz. Tam metinler
  `ai_level_parity_test.dart`te kilitli.

## 8. Performans (Node, hamle başına, 12'şer oyun)

| Seviye | Ortalama | Medyan | p90 | p99 | En kötü |
|---|---|---|---|---|---|
| Normal | 22 ms | 22 | 28 | 51 | 77 ms |
| Kolay | 21 ms | 21 | 27 | 45 | 50 ms |
| Zor | 84 ms | 79 | 111 | 312 | 384 ms |

Tarayıcı/telefonda 2-4 katı beklenir; Zor'un tek hamlesi cihazda bir
saniyeye yaklaşabilir, ortalamada insan ölçeğinde. Smoke testi Zor
oyununa 20 sn tavan koyuyor.

## 9. Saha ölçümü ve kadranlar

**Sıfır çizgisi (7 Eylül 2026, `games` tablosu, `admin_ai_balance` filtresi:
yerel oyun, teslim yok):** 2 kişilik Normal 645 oyun → insan %53 / YZ %47;
4 kişilik Normal 119 oyun → insan %29 birinci, %20 ikinci (dört eşit
oyuncuda beklenti %25/%25 — dengeli). Kolay 1 oyun, Zor henüz canlıda
değil (portta 1.0.8 ile).

**İlk saha okuması (2 Ekim 2026, `games`, girişli yerel YZ oyunları, teslim
yok, 7 Eylül'den beri; misafir oyunları seviye/sonuç taşımadığı için DIŞARIDA):**

| 2 kişilik | Oyun | Kişi | YZ kazanma | Hedef |
|---|---|---|---|---|
| Kolay | 27 | 12 | %41 | ~%30 |
| Normal | 211 | 28 | %48 | ~%51 |
| Zor | 643 | 8 | %58 | ~%70 |

⚠ **Toplam tablo seviyeyi değil OYUNCUYU ölçüyor:** Zor oyunlarının %66'sı
tek kişiden (426), %97'si üç kişiden; Zor'u seçen zaten güçlü oyuncu.
**Doğru ölçü KİŞİ İÇİ fark** (aynı kişi, iki seviye, her birinde ≥7 oyun):
Normal → Zor üç kişide **+14 · +12 · +13 puan** (%29→%43 · %50→%62 ·
%38→%51); tek kişide Kolay %14 → Normal %26 → Zor %75 (Zor 8 oyun).
Sıralama (Kolay < Normal < Zor) her kişide tutuyor. Simülasyonun Zor ↔
Normal %70'i (≈ +19 puan) sahada **~+13**'e iniyor — deneyimli insan
geniş aramanın bulduğu hamlelerin bir kısmını kendisi de buluyor.
4 kişilik okunamaz (Normal 30 oyun/7 kişi, Zor 105/3 kişi).

**Karar (kullanıcı, 2 Ekim 2026): *"Zor şimdilik yeterli"*** — kadran
değişmiyor, yeni hamle sınıfı yazılmıyor. **Kolay** için karar ERTELENDİ:
27 oyunun GA'sı ~%24–60, hedefle de uyumlu; ~100 oyunda yeniden bakılır,
%40'ın üstünde kalırsa tek kadran `AI_LEVEL_TOP_N.kolay` 4 → 5
(simülasyonda %33 → %22). Normal hedefte (%48), kişiler arası yayılım
(%19–%91) oyuncu farkı. **Bir sonraki okumada da kişi içi farkı kullan.**

**İkinci okuma — Kolay (20 Ekim 2026, kullanıcı: *"kolay ile normal arasında çok fark yok"*).**
Saha (`games`, 2 kişilik yerel, teslim yok, 7 Eylül'den beri — paneldeki
Normal satırı kolondan önceki `null` oyunları da sayıyor, burada dışarıda):
Kolay **89 oyun / 23 kişi → YZ %47** · Normal 418 / 38 → %54 · Zor 952 / 12
→ %61. Kolay, 2 Ekim'in %40 eşiğini aştı. Kişi içi (her iki seviyede ≥3
oyun): Kolay→Normal **+7** (%18→%25, 11/24 oyun) ve **+22** (%40→%62,
10/136 oyun); en çok Kolay oynayan kişi (24 oyun, YALNIZCA Kolay) %63
kaybediyor — Kolay'ın asıl hedef kitlesi.

Simülasyon (Normal'e karşı kazanma, 200'er oyun, tohum 1, `--harf` bu turda
eklendi: top-N koltuğunun dar aramasına kelime uzunluğu tavanı):

| En iyi N ↓ / tavan → | 7 harf | 5 harf | 4 harf |
|---|---|---|---|
| **4 (bugün)** | **%34** (GA 28–41) | %18 (13–23) | %6 (3–10) |
| 5 | %22 (16–28) | %20 (15–26) | %10 (7–15) |
| 8 | %19 (14–25) | %13 (9–18) | %3 (1–6) |

Okuma: N ekseni 5'ten sonra doyuyor (Faz 0 ile aynı); **kelime tavanı daha
güçlü kadran**. Sahaya çeviri kaba: Zor'da simülasyonun +19'u sahada ~+13'e
iniyordu (≈0,7 sıkışma). Bu oranla bugünkü Kolay'dan (sim %34, saha YZ %47)
hedefe (~%30) inmek simülasyonda ≈24 puanlık düşüş ister → sim ~%10 civarı:
**Top8/5 harf** (tahmini saha ~%32) · Top5/4 harf (~%30) · Top4/4 harf
(~%27). ⚠ 0,7 Zor'dan ödünç bir varsayım; ölçüm değil.
**KARAR (20 Ekim 2026, kullanıcı: *"Önerin ok"*): Top8 + 5 harf** —
`AI_LEVEL_TOP_N.kolay` 4 → 8, `AI_LEVEL_SEARCH.kolay.maxWordLen` 7 → 5, üç
kopyada. 2 Kasım treninde (taslak PR #886); `play-ai-turn` merge gününde deploy.
**Sonraki okuma:** yayından ~3 hafta sonra, kişi içi farkla; hedef YZ ~%30.
**27 Kasım 2026 okuması (kullanıcı: *"şimdilik bu şekilde kalsın"*):** 2 kişilik yerel
Kolay, teslim yok, `created_at >= 2 Kas`: **12 oyun / 5 kişi → insan %42** (5/12,
GA ~%19-68), ortalama puan 167,1 (insan) ↔ 205,5 (YZ), fark medyanı −12,5 (ortalama
−38,4 tek −261'lik oyunla çarpık; onsuz ≈ −18). Panelin %54'ü tüm zamanların
(116 oyun; 2 Kas öncesi 104 oyun %56). Karar yok, kadran sabit; **sonraki okuma
2 Kas sonrası 40 oyunda** (ayda ~12 oyun geliyor, yavaş). ⚠ `games`'te sürüm
kolonu yok; 2 Kas merge günü, mobil güncelleme geç alınmışsa eski ayar karışmış olabilir.
**2 Kasım 2026, TestFlight 982 turu (kullanıcı):** Kolay YZ en fazla 5 harflik
kelime kuruyor, 6+ görülmedi — ayar sahada doğru çalışıyor. **Hedef netleşti
(kullanıcı): admin "YZ dengesi" kartında Kolay için İNSAN birinciliği ~%65**
(≈ YZ %35; önceki ~%30 YZ hedefiyle uyumlu, panelin diliyle). Okuma 26 Kasım
2026'da (hatırlatma kurulu); yalnızca 1.1.5'ten SONRAKİ oyunlar sayılır,
kişi içi farkla birlikte.

**16 Aralık 2026 okuması (kullanıcı: *"insan kazanma %51 gözüküyor, biraz düzeldi ama hâlâ zor, Normal ile aynı gibi"*).** Hedef insan ~%65. Paneldeki %51 TÜM ZAMANLARIN karışımı (2 Kas öncesi 103 oyun %55 + sonrası). Yalnızca **şu anki ayar (`created_at >= 2 Kas`, 2 kişilik yerel, teslim yok): 34 oyun / 7 kişi → insan %35 (12/34; Wilson GA ≈ %21–52)** — Normal %45 (172 oyun), Zor %35 (514). Yani yön aynı (Kolay yeterince kolay DEĞİL) ama sayı panelden de kötü. ⚠ Örnek zayıf: 17 oyun tek kişiden (4 galibiyet), o kişinin Normal oyunu yok → kişi içi fark okunamıyor; son hafta (7 Ara) 22 oyun %32. Motor tasarlandığı gibi: `simulate-ai-levels --n 8 --harf 5 --oyun 100 --tohum 7` → Top8/5harf Normal'e karşı %13 (GA %8–21) — sim ile saha arasındaki boşluk "Kolay'ı seçen oyuncu zaten zayıf/karma" ve YZ'nin Normal'e karşı değil insana karşı oynaması. Sıradaki kadran (tablo yukarıda): tavan 5 → 4 harf (sim %3). **KARAR (kullanıcı, 16 Aralık 2026): BEKLE** — 34 oyun / 7 kişi az; kadran değişmedi. Panel "Son 30 gün / Tümü" anahtarı aldı (`admin_ai_balance(p_days)`, varsayılan 30 gün) ki eski ayarla karışmasın; **sonraki okuma ~2-3 hafta sonra, 30 gün penceresiyle, kişi içi farkla** (30 günde Kolay ~20 oyun — yüzdeye değil oyun sayısına bak).

**28 Aralık 2026 okuması (karar yok):** 2 kişilik yerel, teslim yok, 2 Kas+: Kolay **38 oyun / 7 kişi → insan %42** (16/38; eşik 40, hedef ~%65) · Normal %42 (83/197, 12 kişi) · Zor %34 (188/550, 8 kişi). Son 30 gün Kolay 11/26. Örnek dar: Kolay'ın 28'i iki kişiden (4/17 ve 8/11). Kişi içi fark okunamıyor (iki seviyede ≥3 oyunu olan tek kişi). Kadran değişmedi.

**Plan (ROADMAP #23 Faz 5, açık):** `admin_ai_balance` seviye kırılımı iki
hafta; hedef Kolay ~%30 · Normal ~%51 · Zor ~%70 YZ kazanma. Sapma varsa
**kadran ayarlanır, motor yeniden yazılmaz:**

| Sorun | Kadran |
|---|---|
| Kolay çok kolay / zor | `AI_LEVEL_TOP_N.kolay` 4 → 3 / 5 (N=8 bir kademe aşağısı) |
| Zor çok zor | `AI_LEVEL_SEARCH.zor.maxWordLen` 8 → 7 (tek oyun fark, ölçüldü) ya da geniş aramayı kısmak (ör. yalnızca kanca ya da yalnızca çok çapa) — ikisi de yeniden ölçülmeli |
| Zor yeterince zor değil | 9+ harf işe YARAMAZ (ölçüldü); kalan kaldıraç yeni bir hamle sınıfı, sezgisel değil |

Her kadran değişikliği üç kopyada birden + golden'lar (`ai_level.json`
sabitleri, `reducer_ai2_kolay`/`_zor` davranışı) + Edge paritesi + deploy.

**Ölçüm aleti:** `scripts/simulate-ai-levels.ts` —
`--n 1,2,3,4,5` (top-N koltuğu), `--motor zor|genis7|genis8|genis13`
(arama genişliği), `--oyun 200`, `--tohum`. Üretimin kendi
`findAIMoves`+`pickTopMove` çiftiyle oynar (kopya YOK); Normal koltuğu
reducer'ın `AI_PLAY`'idir. 200 oyunun altı karar için anlamsız (10 oyunun
GA'sı %31–83). Süre: dar arama ~1 sn/oyun, geniş ~2 sn/oyun.

## Köşe açılışı asimetrisi (17 Ağustos 2026)

> Kök `CLAUDE.md`'nin "Oyun Mekaniği Özeti" bölümünden buraya taşındı
> (8 Eylül 2026, doküman boyutu bütçesi) — tek satırı bile değişmedi.

**17 Ağustos 2026 — YZ bu kuralın YALNIZCA BİR YÖNÜNÜ kullanıyordu; sağ-alttaki YZ her oyuna 29 puan geride başlıyordu (kullanıcı bildirdi: "sağ alttaki YZ genelde hep sonuncu oluyor"):** `tryCornerStart` (`src/utils/ai.ts`) kelimeyi HER ZAMAN ev karesinden BAŞLATIP sağa/aşağı uzatıyordu. Bu, kuralın kendisinden gelen bir kısıt DEĞİL — doğrulama (`validatePlacement`, `src/utils/validator.ts:105`) yalnızca "konan hücrelerden biri ev karesi olsun" diyor, yön ya da "blokta başla" şartı yok; nitekim `tryPlace` (çapalı hamleler) baştan beri `idx` döngüsüyle iki yöne de uzatıyordu, yani tutarsızlık YZ'nin kendi içindeydi. **Sonuç köşeye göre asimetrikti ve ÖLÇÜLDÜ** (üretim `findAIMove`, raf `A B A R T M A`): köşe 0/1/2 → `7 taş "ABARTMA" 35 puan`, köşe 3 → `4 taş "ABAT" 6 puan`. 2 kişilik oyunda YZ HER ZAMAN köşe 3'tedir (`cornersFor`), yani bu her oyunda tekrarlanan bir açılış handikabıydı. **Düzeltme:** `tryCornerStart` artık kelimenin HANGİ harfinin eve denk geleceğini (`idx`) tek tek deniyor, kelime evden geriye ve ileriye uzayabiliyor. Düzeltmeden sonra dört köşe de `7 taş / 35 puan`; köşe 3 `12,6 … 12,12` oynuyor, yani merkeze doğru büyüyor. **Dart portu (`mobile/kelimeki_core/lib/src/ai/find_move.dart`) AYNI PR'da birebir güncellendi — döngü SIRASI da dahil:** `consider` eşit puanda İLK bulunanı tuttuğundan (strict `>`) sıra değişirse iki motor farklı hamle seçer ve parite sessizce kırılır. Golden vector'lar yeniden üretildi (bkz. o dosyanın fixture envanteri).

---

## Kök `CLAUDE.md`'den taşınan ölçümler ve faz anlatısı (11 Eylül 2026)

`CLAUDE.md` `auto` sınıfının uyarı bandına girdiği için "YZ seviyesi"
maddesinin ÖLÇÜM ve TARİHÇE kısmı buraya alındı; orada yalnızca sözleşme/
değişmez kaldı. Metinler birebir.

### Zor motorunun ölçümü (Faz 5, 7 Eylül 2026)

Ölçüm (`npm run simulate-ai-levels -- --oyun 200 --motor zor`, koltuk
değişimli): Zor Normal'i **%70** (tohum 1) / **%72** (tohum 1000) yeniyor;
ROADMAP 23.2'nin dört adayı ve beş ek sezgisel (raf-kalıntı, joker cezası,
bölge, net fark, gönüllü değişim, genel raflı ileri bakış) tek tek ve geniş
aramanın ÜSTÜNE denendi, hiçbiri ölçülebilir katkı vermedi — tablo ROADMAP
23.6'da.

Düşünme süresi: Node'da hamle başına ~100 ms (Normal'in ~2×).

### Ürün yüzeyi — Faz 3 (6 Eylül 2026)

Setup'ın YZ formunda "Oyuncu sayısı"nın altında **Zorluk** radyogrubu
(`SELECTABLE_AI_LEVELS`, `src/utils/aiLevel.ts` — Zor Faz 5'le listeye
girdi), `App.startLocalGame` yalnızca Kolay/Zor'u payload'a koyar, rövanş
`state.aiLevel`i taşır.

Rozet tahtanın alt şeridinde de (`Board.aiLevel`, "Hamleler"in yanı,
Canlı'daki "· Mesajlaşma"nın yeri; dokunulamaz, şeridin beş öğe sayımına
GİRMEZ). Zorluk seçici butonları Arkadaşınla alt-sekmelerinin
(`LiveGamesTab`) sınıf dizesiyle aynı, "Oyuncu sayısı"nın büyük butonu
değil. Rozet renkleri kullanıcı kararı (6 Eylül 2026 gece).

"YZ oyunu mu" kararının çağırana bırakılması: kartlarda `online_game_id`,
paylaşım sayfasında kadroda YZ, oyun ekranında App.tsx ↔ OnlineGameScreen.

### Port ikizi — Faz 4 (6 Eylül 2026)

`mobile/app/lib/src/util/ai_level.dart` + `ui/ai_level_badge.dart`, aynı
sözleşme (Normal yazılmaz; `NewGameRecord.ai_level` yalnızca doluysa).
Zor açılırken iki liste AYNI PR'da.

### Seçici altı açıklama (6 Eylül 2026 akşamı)

Kullanıcı: *"bilimsel iş yapmıyoruz"*. Her seviyede kullanıcıya hitap eden
bir cümle (`AI_LEVEL_PITCH`) + `leaguePoints`ten türetilen puan cümlesi
(4 kişilikte ikincilik dahil) — `aiLevelDescription(level, count)`, port
`aiLevelDescription`; **YZ'nin nasıl zayıflatıldığı ürün metnine GİRMEZ**,
Zor'un metni bugünden hazır.


---

## Seviyeli YZ — motor sözleşmesinin tam dökümü (CLAUDE.md'den taşındı)

⚠ **Bu bölüm 15 Eylül 2026'da kök `CLAUDE.md`'den BİREBİR taşındı**
(Oyun Mekaniği Özeti → "YZ seviyesi" maddesi). Tek satırı değiştirilmedi; `CLAUDE.md`'de yerine kural
çekirdeği + buraya işaret kaldı. Gerekçe: `auto` sınıfı uyarı bandına
girmişti (80/120 KB) ve kuralı "tarihli anlatıyı `docs/decisions/*`'e
taşı, orada yalnızca HER YERDE geçerli kural kalsın" diyor.

- **YZ seviyesi (Kolay / Normal / Zor — ROADMAP #23; TASARIM KAYDI `docs/decisions/ai-levels.md`, bir şey değiştirmeden önce onu oku):** `findAIMove(..., level)` (`src/utils/ai.ts`) = `findAIMoves` (en iyi N hamlenin sıralı listesi; vergisiz hamle varsa yalnızca onlar) + `pickTopMove` (boş → null; tek eleman → o, rastgele değer ÇAĞRILMAZ; birden fazla → TEK `nextRandom()`, `floor(r·len)`); N `AI_LEVEL_TOP_N` (`src/game/constants.ts`: Kolay 8 · Normal 1 · Zor 1). **Zor'un gücü N'den değil ARAMANIN GENİŞLİĞİNDEN gelir** — `AI_LEVEL_SEARCH` (`{ wide, maxWordLen }`; Normal/Kolay dar: tek çapadan geçen hat, havuz Normal 2-7 · Kolay 2-5 (20 Eki 2026); Zor geniş: bir taşa komşu boş "kanca" hücresinden başlayan PARALEL dizişler + aynı hattaki birden çok taştan geçen kelimeler, havuz 2-8). Kural bunlara baştan beri izin veriyordu (`validatePlacement`), Normal'in araması hiç üretmiyordu. **Rakibin rafına bakan hiçbir yol YOK** (kullanıcı kararı, 7 Eylül 2026: hiledir; oyun sonu çözücü de bu yüzden silindi). **Normal hiç rastgele değer tüketmez** (golden'lar bayt-eş kaldı), Zor da tüketmez (N=1); Kolay torbayla AYNI enjekte edilebilir kaynaktan tüketir (`reducer_ai2_kolay.json` kilitler). Döngü SIRASI davranışın parçası — `reducer_ai2_zor.json` Dart'ı, `verify-edge-engine-parity`nin Zor adımı Edge'i kilitler. Seviye `GameState.aiLevel?` (opsiyonel; **Normal JSON'a YAZILMAZ** — `'normal'` yazma, aynı şeyi ikinci biçimde söylemek olur; eski kayıtlar/bulut kayıtları/Canlı oyunlar hep alansız, `STORAGE_VERSION` sabit), `START` payload'ıyla bir kez yazılır, değiştiren action YOK. `buildGameRecord` → `games.ai_level` (Normal → null); `leaguePoints(rank, count, surrendered, level)` dört kartta (`GameOver`/`GameHistoryModal`/`RecentGamesSection`/`SharedGamePage`) seviyeyle hesaplanır — ⚠ `level`ine JS varsayılanı VERME, `verify-league-points` ariteyi `.length`le okuyor. `AiLevelBadge` YZ oyununda HER seviyede çıkar (Kolay YEŞİL · Normal TURUNCU · Zor KIRMIZI — `AI_LEVEL_BADGE_CLASS` ↔ port `aiLevelBadgeColor`), Canlı oyunda hiç çıkmaz — "YZ oyunu mu" kararı ÇAĞIRANDA (`aiLevelForBadge(raw, isAiGame)`). Terminoloji tek: **Zorluk: Kolay · Normal · Zor**. ⚠ **Üç kopya:** Dart `aiLevelTopN`/`aiLevelSearch` (golden `ai_level.json`) + Edge `_game/constants.ts`; `AiLevel` tipinin kaynağı `src/game/types.ts`, `database.types.ts` yeniden dışa aktarır. Port ikizi `util/ai_level.dart` + `ui/ai_level_badge.dart` — `ai_level_parity_test.dart` etiket/seçilebilir liste/seviye açıklamaları/yardım paragrafını kilitler, biri değişirse İKİSİ AYNI PR'da. Ölçümler (Zor ↔ Normal %70/%72, elenen dokuz sezgisel, düşünme süresi), ürün yüzeyinin fazları ve seçici altı açıklama metinlerinin gerekçesi: `docs/decisions/ai-levels.md`.

## `play-ai-turn` BİLEREK yeniden yüklenmedi — canlı ↔ repo farkı (3-4 Kasım 2026)

1.1.5'in Kolay ayarı (en iyi 8 + en fazla 5 harf) 2 Kasım'da kesildi; sunucudaki
YZ fonksiyonu **`play-ai-turn` o sırada yeniden deploy EDİLMEDİ** ve bu bilinçli:
canlıdaki sürüm (v10) ile repodaki `supabase/functions/_game/` arasındaki tek
fark Kolay seviyesinin sabitleri, ve fonksiyon zaten seviye almıyor — Canlı
oyunda sunucu YZ'si HEP Normal oynuyor. Yani deploy etmemek kullanıcıya görünen
bir davranış değiştirmiyor.

⚠ **Sonraki davranış değiştiren `_game/` değişikliğinde `play-ai-turn` o
değişiklikle BİRLİKTE yeniden yüklenmeli.** Aksi hâlde canlı fonksiyon repodaki
motordan ayrışmış kalır (aynı sınıf hata 5 Eylül 2026'da aylarca canlıda kaldı;
bkz. kök `CLAUDE.md` → motorun ÜÇÜNCÜ kopyası). Deploy öncesi `list_edge_functions`
ile `verify_jwt`'nin mevcut değerini oku ve AYNEN geçir (deploy aracı parametre
verilmezse `true` varsayar ve önceki değeri korumaz).

Kaynak: `ROADMAP.md` "Bekleyen, tarihli işler" tablosundaki 3-4 Kasım satırından
(1.1.5 yayınlanınca satır silindi, 16 Kasım 2026).
