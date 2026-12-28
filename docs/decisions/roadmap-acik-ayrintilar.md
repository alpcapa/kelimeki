# ROADMAP — açık maddelerin ayrıntılı gövdeleri (12 Ara 2026'da `ROADMAP.md`'den bölündü)

> **Sınıfı `reference`:** baştan sona okunmaz, GREP'lenir. `ROADMAP.md` yalnızca kısa yürütme planını tutar;
> aşağıdaki maddelerin uzun tasarım/analiz gövdeleri buraya taşındı. **Başlıklar ve gövdeler birebir, tek satır
> değiştirilmeden taşındı; madde numaraları korundu** — "ROADMAP #26" gibi atıflar bu dosyada karşılığını bulur.
> Bir madde KAPANINCA buradan `roadmap-arsiv.md`'ye taşınır (bkz. kök `CLAUDE.md`).

## 0. FAZ B — Google Play yayını — ✅ **KAPANDI: PLAY PRODUCTION'DA YAYINDA** (24 Eylül 2026)

`1.1.0 (665)` Play production gönderimi #19 ile 24 Eylül 2026'da yayına
girdi (künye: `mobile/docs/surumler-arsiv.md` → "1.1.0 (665)"). Bölümün tamamı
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

### 24 Aralık 2026 — pazarlama/yatırımcı raporu, pazar tahmini ve elde tutma ölçümü

**Rapor:** <https://claude.ai/artifact/7ZvGYrB8DZywA2QVzAvEoL> (kampanyalar, TAM/SAM/SOM,
elde tutma, rakipler, bütçe senaryoları; PDF sohbette verildi, repoda DEĞİL). ⚠ Rapordaki
ara hedefler (Mar 150 · Haz 350 · Eyl 800), elde tutma hedefleri (D1 %20→%25) ve gelir modeli
(ödüllü video + reklamsız üyelik) **ajan ÖNERİSİ, onaylanmış karar DEĞİL**.

**Pazar tahmini (varsayım):** mobil oyuncu ≈47 M · TAM ≈25–28 M (%54–59 oranının asıl
kaynağı doğrulanmadı) · SAM ≈1–3 M · SOM ≈10–30 bin (3 yıl). SAM dayanağı kullanıcının
gözlemi: Kelimelik'te aynı anda ortalama 12–13 bin çevrim içi oyuncu; günde 30–60 dk ve
DAU/MAU %25–40 varsayımıyla ≈0,75–2,4 M aylık. Dış rakamlar arama özetlerinden.

**Elde tutma (canlı `funnel_events`; `land` 2 Eki–23 Kas, `mevcut` hariç; tam gün N'de
`visit`/`game_start`/`game_finish`; test cihazları ayıklanmadı):**

| Platform | Cihaz | D1 | D7 | D30 |
|---|---|---|---|---|
| Android | 299 | %13,7 | %3,3 | %1,0 |
| iOS | 157 | %16,6 | %4,5 | %3,2 |

İlk gün oyun başlatmayan 148 (ertesi gün dönen %11) · başlatıp bitirmeyen 227 (%13) ·
bitiren 81 (%27); üye olan 65 (%37). Birlikte görülme, neden-sonuç kanıtı değil.
Kıyas (bulmaca, Android, AppsFlyer 2022, ikincil kaynak): D1 %28–32 · D7 %9–12.

### 25 Aralık 2026 — elde tutma planı (ajan ÖNERİSİ, kullanıcı ONAYLAMADI)

**Ölçüm (canlı `funnel_events`, `land` 2 Eki–16 Ara, `mevcut` hariç, yalnız iOS+Android, 517 cihaz; test cihazları
ayıklanmadı; dönüş = ilk günden sonraki 7 günde `visit`/`game_start`/`game_finish`):**

| İlk gün | Cihaz | Ertesi gün | 7 gün içinde |
|---|---|---|---|
| Oyun başlatmadı | 168 | %10 | %15 |
| Başlattı, bitirmedi | 259 | %12 | %19 |
| 1 oyun bitirdi | 44 | %23 | %34 |
| 2+ oyun bitirdi | 46 | %35 | %61 |

Başlatan 349 cihazın 259'u (%74) ilk gün hiç oyun bitirmiyor. ⚠ Birlikte görülme: istekli olan hem bitiriyor hem
dönüyor olabilir. Biten 2 kişilik oyunun (mobil, tek oturum, teslimsiz, 1 Kas+) medyanı 9,9 dk (p25 6,0 · p75 19,5).
`move_5` (14 Ara+): 23 yeni cihaz · 11 başlatan · 4 beşinci hamle · 1 bitiren — karar için ÇOK küçük.

**Hatırlatma izni (`reminder_events`, Aralık, SAYIM — kişi değil):** izinsiz düşen uygun ayrılış iOS 272 / 279 (%97),
Android 342 / 407 (%84). İzin kartı Aralık'ta 11 kez çıktı, 1 kabul.

**Hacim sınırı:** son haftalarda yeni uygulama cihazı ≈ 9-25 (tipik ~15). A/B testi YAPILAMAZ. Okuma = 8 haftalık
birikimli kohort, taban 7 gün dönüşü ~%22; ~120 cihazda belirsizlik ±7 puan, yani yalnız ~10+ puanlık sıçrama görülür.

**Sıra:**
1. **Kod yok, hemen:** Kelimeki'yi hiç oynamamış 3 kişi ilk oyununu oynarken izlenir (kullanıcı); nerede takıldığı
   ve neden bıraktığı not edilir.
2. **1.2.2 treni — iOS sessiz (provisional) bildirim izni:** diyalogsuz; yarım oyun hatırlatması Bildirim
   Merkezi'ne sessiz düşer (afiş/ses yok, etkisi küçük olabilir). ⚠ `izinDurumu` provisional'ı `granted` sayıyor:
   ayrıştırılmazsa Canlı ve yarım oyun izin kartları bu kullanıcılara bir daha HİÇ sorulmaz — tam izin yolu açık
   kalmalı. Android'de sessiz yol yok. 1.2.1'in kapsamına EKLENMEZ.
3. **Ocak sonu:** `move_5` ~50 başlatana ulaşınca oku; kayıp 5. hamleden önceyse ilk hamleler (YZ bekleme, ilk
   hamle kuralı, ipucu), sonraysa oyunun uzunluğu ele alınır. "Daha kısa ilk oyun" 1 Eki'de ertelendi
   (`product-backlog.md`); yeniden açmak bu okumaya bağlı.
4. **15 Oca:** Hamle Avı dönüş kohortu (ROADMAP HA-dönüş) günlük geri dönüş nedeni olup olmadığını söyler.
5. **Sonra:** arkadaş daveti; ücretli trafik yukarıdakiler ölçülmeden açılmaz.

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


## Hata avı 2. tur — 5. parça: BULMACA · TANITIM · TAHTA (17 Ara 2026) — tam rapor

> **Durum:** düzeltmeler #1101 (web) ve #1102 (port, taslak) PR'larında. Önce/sonra kanıtı PR açıklamalarında: B1 `guesses` 0 → 3; B2 profil 500 dönerken eski hesaba tanıtım açılıyor → açılmıyor; B3 ikinci parmak yolu `[15]`e çeviriyordu → `[0,1]` korunuyor.

> `ROADMAP.md`'deki aynı başlıklı bölümün gövdesi (boyut bütçesi: ROADMAP 117,5 KB, `active` uyarısı 120 KB).
> Madde kapanınca `roadmap-arsiv.md`'ye taşınır.

Kapsam: 4. parçanın "kapsam dışı" bıraktığı üç alan, `origin/main` (03ee203). (A) bulmaca modları — Hamle Avı ·
Kelime Avı · Harf Ağı (port `ui/{hamle_avi,kelime_avi,harf_agi}/` + `util/` + `storage/*_store.dart` +
`data/*_api.dart` ↔ web `HamleAvi/KelimeAvi/HarfAgi.tsx` + `utils/*` + `lib/*Api.ts`); (B) tanıtım + karşılama
(`ui/tutorial/*`, `ui/intro/*`, `util/onboarding.dart` ↔ `TutorialGame.tsx`, `utils/tutorialScript.ts`,
`utils/onboarding.ts`, `Setup.tsx`in kapı çağrısı); (C) tahta/raf/sürükleme (`game_screen` ↔ `online_game_screen`
↔ `tutorial_game` ↔ `hamle_avi_screen`, `board_zoom.dart`, `App.tsx` ↔ `OnlineGameScreen.tsx` ↔ `HamleAvi.tsx`).
Yalnız inceleme; kod değişmedi. Canlıya yalnız `SELECT` + bir `begin…rollback` (aşağıda). W7'nin Hamle Avı port
yarısı #1092'de — yeniden yazılmadı.

**Ölçümler:** `dart analyze lib` 0 hata / 0 uyarı (yalnız 4. parçadaki `account_settings_modal.dart:324` stil notu
+ `material.dart` kullanımdan kalkma bilgileri) · `flutter test` (Flutter 3.50.3) **1.437 test, hepsi geçti** ·
`npm run lint` temiz · `npm run test` KOŞULMADI (bulguların hiçbiri duman testinin yolunda değil, kod değişmedi).
Canlı (yalnız okuma): `kelime_avi_events` 69 satır / `harf_agi_events` 33 satır, **hepsi mobil** (16-17 Ara);
`hamle_avi_events` tüm zamanlarda web 34 · android 2.398 · iOS 49. Web satırının sunucuda reddedilmediği
`begin; set local role anon; insert …; rollback` ile iki tabloda sınandı (ikisi de kabul etti, geri alındı) — yani
web satırı yokluğu bir arıza değil, web'deki az trafik.

### Bulgular

- **HA2-B1 · DÜŞÜK (web · telemetri doğruluğu) — Kelime Avı'nda süre dolunca yazılan `missed` olayının `guesses`
  alanı BAYAT.** `src/components/KelimeAvi.tsx:211-226`: geri sayım effect'i yalnız `[running]`a bağlı
  (`eslint-disable`), aralık geri çağrısı `finish(false, guesses.length)` diyor — `guesses` effect'in kurulduğu
  andaki değer. Tahmin girmek `running`i değiştirmediğinden effect yeniden kurulmaz. Sonuç: süre dolan turda
  `guesses` = süre başladığı (ya da çıkış/pas penceresinin son kapandığı) andaki sayı, pratikte hep **0**.
  **Tekrar üretme:** Kelime Avı → BAŞLA → 2-3 geçerli tahmin gir → süreyi bitir (`page.clock` ya da 5 dk bekle) →
  `kelime_avi_events` satırında `guesses = 0`. **Kardeş ekranlar bu dersi zaten almış:** `HarfAgi.tsx:209`
  ("Bulunanlar ref'ten okunur: geri sayım aralığı bu fonksiyonu tur başında yakalıyor") ve Hamle Avı'nın
  `logResult`u ref kullanıyor; Kelime Avı'da ref'e geçilmemiş. **Port doğru** (`kelime_avi_screen.dart:201`
  `_finish(false, _guesses.length)` canlı alanı okuyor). **Etki:** admin kartı `avg_guesses_found`ı yalnız `found`
  satırlarından hesaplıyor (`20261215085634_kelime_avi_events.sql:74`) → bugün kart bozulmuyor; bozuk olan ham
  `missed` satırı (süre dolan turda kaç tahmin yapıldı sorusu). Bugün canlıda web satırı 0, yani bozuk satır da 0.
  **Öneri:** `guessesRef` (HarfAgi'deki `foundRef` deseni) ya da `finish(false, guessesRef.current.length)`.
  **Port ikizi: gerekmez.**
- **HA2-B2 · DÜŞÜK (web · tanıtım kapısının 4. sinyali) — girişli kullanıcıda profil okunamazsa hesap yaşı
  sinyali DÜŞÜYOR, kapı onu misafir sanıyor.** `src/components/Setup.tsx:577-582`:
  `accountCreatedAt: profile?.created_at ?? null`. `fetchMyProfile` sorgu hatasında `null` döner
  (`api.ts:1211-1213`), `profileLoading` false olur, `accountName` e-posta önekine düşer (`Setup.tsx:326-337`) →
  OYUNU BAŞLAT açılır; o anda `cloudSaves` de gelmemişse (`null` → `hasPlayed` false) ve cihaz bayrakları boşsa
  (yeni cihaz / temizlenmiş tarayıcı) **tanıtımdan ESKİ bir hesap tanıtıma sokulur** — kapının yazılı varsayılanı
  ("GÖSTERME tarafında", kök `CLAUDE.md` → "İlk Oyun") deliniyor. Aynı `isFirstGame` zorluk varsayılanını da
  besliyor (`defaultAiLevel`). Yükleme penceresi KAPALI (buton `accountPending`le kilitli); açık kalan yol yalnız
  profil okumasının HATA dönmesi. **Port doğru:** `setup_screen.dart:1043` `user?.createdAt` — oturumun kendisinden,
  ağa bağlı değil. **Tekrar üretme:** tanıtımdan önce açılmış bir hesapla, temiz bir tarayıcıda giriş yap; devtools'ta
  `profiles` isteğini engelle; OYUNU BAŞLAT → tanıtım açılır (beklenen: açılmaz). **Öneri:**
  `profile?.created_at ?? user?.created_at ?? null` (Supabase `User.created_at` her oturumda dolu; port ile aynı
  kaynak). `verify-tutorial-script` kapıyı saf fonksiyonda sınıyor, çağıranın sinyal seçimini görmüyor.
  **Port ikizi: gerekmez.**
- **HA2-B3 · DÜŞÜK (web + port · Harf Ağı jesti) — çoklu dokunuş kelimeyi bozuyor; işaretçi kimliği
  süzülmüyor.** Web `HarfAgi.tsx:268-293`: `onDown` sürükleme sürerken de çalışıyor (`dragging` kontrolü yok) —
  ikinci parmak tahtaya değince yol `[yeni hücre]`ye SIFIRLANIR; `onMove`/`onUp` `pointerId` bakmadığından iki
  parmağın hareketi aynı yola karışır, herhangi birinin kalkması kelimeyi gönderir. Port
  `harf_agi_screen.dart:270-293` `_onDown`u `_dragging` ile koruyor (sıfırlama yok) ama `onPointerMove`/`Up`
  (`:728-731`) yine işaretçi süzmüyor: ikinci parmağın komşu hücreye kayması yola eklenir, ikinci parmağın
  kalkması kelimeyi erken gönderir. **Tekrar üretme:** iPad/telefonda bir parmakla kelime çizerken ikinci parmağı
  tahtaya koy-kaldır. **Saha:** ölçülebilir iz yok (olay tablosu jest tutmuyor); bugün teorik. **Öneri:** iki
  tarafta da ilk işaretçinin kimliğini sakla, ötekileri yok say (web `e.pointerId`, port `PointerEvent.pointer`);
  web `onDown`a `if (dragging.current) return;`. **İkisi birlikte** — aynı PR'da web + port ikizi (port yarısı
  `[Sonraki sürüm]` treni).

### Küçük notlar (bulgu sayılmadı)

- *Hamle Avı port `BoardZoomController` dispose edilmiyor* — `hamle_avi_screen.dart:184` kuruluyor,
  `dispose()` (`:218-226`) onu atlıyor; `game_screen.dart:332` ve `online_game_screen.dart:521` dispose ediyor.
  Zamanlayıcı/abonelik tutmayan bir `ChangeNotifier`, dinleyicisi `BoardWidget` ile birlikte sökülüyor → sızıntı
  değil, tutarlılık. Bir sonraki dokunuşta tek satır.
- *Kelime Avı / Harf Ağı rekoru hesaba bağlı DEĞİL (web + port, bilinçli tasarım)* — iki depo da "yalnızca cihazda"
  (`kelimeAviStore.ts`, `harfAgiStore.ts`, port ikizleri); aynı cihazda A çıkıp B girince B, A'nın rekorunu kendi
  rekoru gibi görür. Sunucuya hiçbir şey gitmediğinden (olaylar anonim, `anon_id` cihazın) veri bozulmuyor. ⚠
  **Gelecek kapı:** ROADMAP #54'ün "sıralama/sunucu kaydı" adımı açılırsa W7'nin dersi aynen geçerli — cihaz deposu
  SUNUCUYA birleştirilmeden önce sahip alanı (`claimHamleAviFor` deseni) eklenmeli, yoksa A'nın rekoru B'nin
  satırına geri alınamaz biçimde yazılır.
- *Hamle Avı `_logged` / `loggedRef` oturum ömürlü küme* (web + port aynı) — banka tükenip çözülmemiş bir bulmaca
  AYNI oturumda yeniden gelirse ikinci denemenin sonucu yazılmaz. 1.000 pozisyonluk bankada pratikte erişilmez;
  parite tam.

### Elenenler (okundu ya da ölçüldü, bulgu DEĞİL)

- *(A1) Gün sınırı / UTC ↔ yerel:* üç modun hiçbiri GÜNLÜK değil — Hamle Avı banka + oturum serisi, Kelime Avı
  oturum serisi, Harf Ağı tur başına rekor. Bulmaca kodunda tarih hesabı yok (port `DateTime.now()` yalnız
  `startedAt` gösterimi, `util/hamle_avi.dart`). İstanbul günü yalnız admin grafiğinde (`dailySeries.ts`).
- *(A2) Puan/kural paritesi:* Harf Ağı 8+ → **10** iki tarafta (`harfAgi.ts` `wordPoints` ↔ `harf_agi.dart`
  `harfAgiWordPoints`), tanıtım maddesi sayıyı ikisinde de fonksiyondan türetiyor (#1071 porta inmiş). En kısa
  kelime, kelime aralığı, süreler, Kelime Avı pas/son-50/klavye, Hamle Avı `pickNext`/`isCorrect`/`mergeSeen`
  birebir; parite testleri web kaynağını okuyor.
- *(A3) Olay çift/eksik yazımı:* her ekranda tek-sefer bayrağı (`_loggedRound`/`_logged` ↔ ref) yeni tur/kelimede
  sıfırlanıyor; süre dolması ile son tahmin aynı karede yarışsa da bayrak tek satır bırakıyor. Çıkış yolları
  (logo, Android geri `PopScope`, onaylı çıkış) iki tarafta aynı olayı yazıyor; intro/sonuç ekranından çıkış iki
  tarafta da ölçülmüyor (bilinçli). Çevrimdışı: olay atılır, kuyruk YOK (iki tarafta da "telemetri akışı bozmaz") —
  eksik satır kabul edilmiş. Hesap değişimi: olaylar hesap kimliği taşımıyor (`anon_id` + sunucu `is_guest`).
  Sütun sınırları (`clamp`) ↔ canlı `check` kısıtları birebir (canlıdan okundu).
- *(A4) Depo hesap kapsamı:* Hamle Avı → W7 (#1092). Kelime Avı/Harf Ağı → yukarıdaki not (tasarım).
- *(A5) Türkçe harf + sözlük:* web `trUpper`/`trLower` ↔ port aynı yardımcılar; port sözlüğü `words_tr.txt`
  (`generate-golden-vectors` üretir, web `WORD_LIST`in aynısı), `SetWordSource.contains` `trLower` uyguluyor.
  Harf Ağı ağacı iki tarafta 3-25 harf, uzunluk ölçüsü BMP'de eş (`.length` ↔ `runes`).
- *(B) Dört değişmez:* (1) motora dokunmama — `src/game/` ve `kelimeki_core`'da tanıtıma özgü alan/action yok;
  tanıtım yalnız `PLACE_TILE`/`PLAY`/`RECALL_CELL`/`SELECT_TILE` (port `PlaceTileAction`/`PlayAction`/
  `RecallCellAction`/`SelectTileAction`). (2) "oyun değil" — tanıtım kendi reducer'ı/`GameController`ı ile
  koşuyor, yalnız `logTutorial` (`tutorial_events`) yazıyor; kayıt/bulut/`logGameStart`/k-lig çağrısı yok.
  (3) kapı — `shouldShowTutorial` iki tarafta aynı dört sinyal, okunamayan tarihte GÖSTERMEZ; "görüldü" işareti
  açılışta + gerçek oyun başlarken + Canlı oyun açılırken iki tarafta da konuyor. (Tek delik HA2-B2, web çağıranında.)
  (4) port ikizi — `tutorial_parity_test`/`tutorial_script_test` yeşil. Tanıtımın `_bekle` zamanlayıcıları
  `dispose`ta iptal, her `await` sonrası `_alive` kapısı var.
- *(B) Karşılama:* `intro_screen.dart` ↔ `Landing.tsx` metin + kesit verisi `intro_screen_test` ile kilitli;
  derin okunmadı (statik).
- *(C) Negatif indeks:* `.players[`/`indexWhere` taraması — canlı ekranın `_mySlot` kullanımlarının hepsi
  `_mySlot >= 0` ya da `< 0` erken dönüşüyle korunuyor (`online_game_screen.dart:271,293,572,995`); yerel ekranın
  `_rackIndex`i `indexWhere` -1'e düşerse `current`a dönüyor; tanıtım `indexWhere` -1'de tanıtımı kapatıyor;
  `move_history_modal` `myIndex` alt sınırı korunuyor. Temiz.
- *(C) AnimationController/Ticker:* `online_game_screen` `_pulse` dispose ediliyor (ve `late final` tuzağı yorumla
  kilitli); bulmaca ekranlarının `Timer`ları `dispose`ta iptal.
- *(C) Çift dokunuş tek dokunuşu GECİKTİRMİYOR:* `board_zoom.dart` `onDoubleTap` kullanmıyor; ilk dokunuş işini
  anında yapıyor, ikincisi `tryCompletePair` ile yutuluyor. Dört ekranın (yerel/Canlı/Hamle Avı + tanıtım zoom'suz)
  çağrı sözleşmesi aynı: boş kare → `registerPairableTap`, taşa/rafa dokunuş → `markUnpairableTap`, taslak taşa
  dokunuş önce `_registerZoomTap`.
- *(C) Joker düzenleme yolu:* üç port ekranında aynı (`editing: true` → `SetWildLetterAction` / `RecallCellAction`);
  web'de `App.tsx` ↔ `OnlineGameScreen.tsx` `swallowNextClick` + `pendingWild.editing` birebir, `HamleAvi.tsx`
  her işaretçi yolunda yutuyor.

**Karma (web + port) bulgu:** yalnız HA2-B3. Migration/Edge gerektiren yok.

## Hata avı 2. tur — 4. parça: MOBİL PORT UI (17 Ara 2026) — tam metin (gövde `ROADMAP.md`'den 18 Ara 2026'da taşındı)

**Ölçümler:** `dart analyze lib` 0 hata / 0 uyarı (1 stil notu: `account_settings_modal.dart:324` süslü parantezsiz `if`; geri kalanı `material.dart` kullanımdan kalkma bilgisi) · `flutter test` (Flutter 3.50.3; CI 3.50.0) **1.437 test, hepsi geçti** · `mobile/CLAUDE.md` Etki Analizi taramaları (Türkçe harf, `.sort`) temiz · HA2-M1 geçici bir widget testiyle ÖLÇÜLDÜ (aşağıda; test commit edilmedi).

**Küçük not (bulgu sayılmadı):** Setup'ın `_liveActionCount`unun iki yazarı var — Canlı sekmesinin `onActionCount`u (taze liste) ve `_refreshLiveBadge` (`pendingCounts`); ikincisinin sıra numarası yok, üst üste binen iki çağrıdan geç döneni bir an bayat sayı yazabilir. Bir sonraki olay (Realtime/öne dönüş/bağlantı) düzeltiyor; web'in Setup rozeti de aynı yapıda.

**Elenenler (ölçüldü ya da okundu, bulgu DEĞİL):**
- *`live_games_tab` yükleme sırası (HA2-W4'ün ikizi):* `_reload` (`ui/live/live_games_tab.dart:327-414`) `_loadSeq` + hesap kimliğini birlikte kontrol eden `bayat()` kapısını İLK `await`ten (`:342`), süpürmeden (`:361`) ve ikinci turdan (`:364`) sonra uyguluyor; sıra/son tarih ayrı bir aşama değil, `load()`un içinde. Temiz.
- *`friends_modal` araması (HA2-W8'in ikizi):* `PlayerDirectory.setQuery` (`ui/friends/player_directory.dart:48-67`) her sorguda `_searchGen` artırıyor, geç dönen eski sonuç yazılmıyor; `loadMore` kilidi eşzamanlı bir alan (web'deki güncelleyici sorunu yok). Rehber pencere ömürlü. Temiz.
- *Öteki auth dinleyicileri:* `account_button`, `live_games_tab`, `live_game_create_form`, `league_rewards_host`, `game_session_host` (`_syncSessionTarget`) `user.id` karşılaştırıyor; `auth_modal` (oturum açıldı mı geçişi) ve `account_settings_modal` (tek seferlik form doldurma) bayrakla korunuyor; `_oyunLinkiniIsle` bekleyen link yoksa erken dönüyor; `ListenableBuilder(auth)` yalnız çizim.
- *Dispose/abonelik:* `ui`+`data`+`game` taramasında `addListener`↔`removeListener`, `Timer`/`listen`↔`cancel`, `addObserver`↔`removeObserver` farkı çıkan 7 dosyanın hepsinde fark, sahiplenilen nesnenin (`TextEditingController`, `ScrollController`, `PlayerDirectory`, `RankScores`, `GameController`) kendi `dispose`u — sızıntı yok. Realtime `subscribe` iptali `removeChannel`.
- *Ham hata metni:* `ui` altında 45 `catch`; kullanıcıya metin yazan her yol `friendlyErrorMessage` / `friendErrorText` / `_errorText` ya da sabit Türkçe metin. Giriş ve Hesap Ayarları'ndaki `FormatException` dalı (`auth_modal.dart:255`, `account_settings_modal.dart:213`) `trDateToIso` için; gotrue 2.27.1 başarı gövdesini çözemezse `AuthRetryableFetchException`e çeviriyor (`fetch.dart:206-208`), ağdan ham `FormatException` gelmiyor.
- *Türkçe harf/sıralama:* `toUpperCase`/`toLowerCase` yalnız ASCII bağlamda (hata metni kalıbı, dosya uzantısı); `.sort` çağrıları sayı/tarih/hash anahtarlı ya da `trCompare` (`player_directory`, `harf_agi`).
- *Setup ↔ Canlı devam eden oyun kartı:* ikisi de `ui/devam_eden_govde.dart`taki `DevamEdenGovde`yi kullanıyor (`setup_screen.dart:2561`, `live_games_tab.dart:1085`) — ayrışma yapısal olarak imkânsız.
- *Rozet zinciri (HA2-W3'ün ikizi):* Setup `didChangeAppLifecycleState` öne dönüşte rozeti ve bulut senkronunu tazeliyor, bağlantı dönüşü de; `null` = bilinmiyor doktrini korunuyor. Web'deki kayıp dinleyici hatasının karşılığı yok.
- *Hesaba bağlı önbellekler:* `_liveGamesCache`/`_myRandomCache` ve Rastgele şerit önbelleği `user.id` anahtarlı (şerit `ValueKey('rastgele-serit-${user.id}')` ile hesap başına yeniden kuruluyor); sohbet kuralları önbelleği `userId` anahtarlı; canlı taslak ve bulut aynası tabloları `user_id` sütunlu. Sohbet okundu damgası oyun anahtarlı — web'in `localStorage` anahtarıyla aynı (parite).
- *Realtime kanalı:* filtresiz, RLS kapsamlı — web ile aynı.

**Kapsam dışı / derin okunmadı:** bulmaca ekranları (Hamle Avı — W7'nin port yarısı #1092'de —, Kelime Avı, Harf Ağı), tanıtım/karşılama ekranları, tahta/raf çizimi ve sürükleme katmanı (çoklu kullanıcı yolu değil). Bunlar ayrı bir parçada okunabilir.

## Açık iş kaydı — önceki tablolar (18 Aralık 2026'da `ROADMAP.md`'den taşındı)

> İki tablo OLDUĞU GİBİ (tek satır değiştirilmedi); `ROADMAP.md`'deki tek "AÇIK İŞ KAYDI" bunların yerini aldı. Çelişki varsa kayıttaki ölçümlü/tarihli satır geçerlidir (örn. #23 Kolay okuma: bu dosyadaki "~100 oyun" ölçütü bayat, güncel ölçüt ≥40 oyun).

### Önceki "BEKLEYEN, TARİHLİ İŞLER" bölümü (15 Ekim 2026'da eklenmişti)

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
| **Bir sonraki iOS sürümü gönderilirken** (kullanıcı kararı, 16 Ara 2026) | **iOS sürüm yayını: "Automatically release this version" SEÇ** (ASC → sürüm sayfası → Version Release). Neden: 1.2.0'da onay e-postayla geldi ama ASC arayüzü hâlâ "In Review" gösterdi, `Release This Version` düğmesi geç çıktı (1.1.0'da da aynıydı); elle yayın bu bekleyişi ve kullanıcıya bağımlılığı doğuruyor | Gönderim formunda seçeneği işaretle. ⚠ Auto'da iOS onay ANINDA yayına girer, saati seçilemez: Play ile aynı gün/saat isteniyorsa Play'i ÖNCE yayına al (Play 1.2.0 ~29 dk, iOS 8-9 sa sürdü), iOS gönderimini ona göre zamanla. Karar uygulanınca bu satırı sil ve `marketing/app-store/console-formlari.md`'ye gönderim adımı olarak işle |
| **1.2.1 kesim günü belli olunca** (kullanıcı, 18 Ara 2026: *tarih kesin değil, daha yeni işler gelebilir*) | **1.2.1 treni: beş taslak PR (#1081, #1085, #1092, #1094, #1102) + sonradan gelenler.** Sabit tarih/sıra YOK | Kesim günü, **sırayla** (her merge'den sonra sıradakini `origin/main` üzerine rebase et + CI'yı oku): motor/web yarısı olan (#1085) önce, sonra mobil. ⚠ `mobile/TESTING.md` ve `mobile/docs/parca-log.md` aynı yerde ekleme yaptığı için mobil PR'lar BİRBİRİYLE çakışır (#1092·#1094·#1102 ikişer ikişer ölçüldü) — önceden hazırlama, kesimde çöz. Yeni bir mobil iş gelirse yine taslak PR (`[Sonraki sürüm]`), tabloya satır + `mobile/TESTING.md` bölümü. Merge öncesi CLAUDE.md'deki iki aşamalı mobil `git diff \| grep` kontrolünü koş ve sonucu söyle |

### Önceki "Kalan işlerin tamamı — tek bakışta" tablosu (26 Eylül 2026'da yeniden yazılmıştı)


Bu tablo bir İNDEKS: yalnızca AÇIK maddeler, gövdeleri aşağıda (ya da
belirtilen dosyada). Bir madde kapanınca satırı buradan, gövdesi de
arşive gider. Önceki sürüm (2 Eylül 2026; 1.0.4-1.0.6 turları, Play
sayacı, Console kovaları — hepsi kapanmıştı):
`docs/decisions/roadmap-arsiv-cilt-2.md` → "Kalan işlerin tamamı — tek bakışta
(2 Eylül 2026 sürümü)".

| Kova | # | Ne | Durum |
|---|---|---|---|
| **1.1.2 sahada — açık kalan iş** | #30 | `tutorial_events` `anon_id` — cihaz paydası | Yazım 1.1.2 (831) ile sahada (#651, migration `20261001104454`). Kalan: cihaz paydasına dönüş kararı, sahadaki pay ölçülünce |
| | #40 · Huni v2 PR 2 | Cihaz kartları + Huni v2'nin mobil yarısı + Play Install Referrer | 1.1.2 (831) ile sahada (#659 + #709). ✅ Admin'deki "Web" etiketleri kalktı (2 Eki). Kalan: Play Data safety / App Store gizlilik beyanını cihaz modeli için kontrol et |
| **Sıradaki mobil işler** | #26 | Web → mağaza yönlendirmesi: kalan iki satır | Android'de uygulaması yüklü misafir (`asset_statements`, mobil) · manifest `related_applications` (ÖLÇMEDEN AÇMA) |
| | #43 | Passkey ile giriş — PORT yarısı | **Sonraya** (kullanıcı, 2 Eki): web yarısı sahada denendikten sonra ayrı bir trene. Yerel passkey arayüzü + iOS Associated Domains (`webcredentials:`) + Android `assetlinks.json` (`get_login_creds`). §43 |
| | #50 | **Apple: iOS 27 SDK zorunluluğu (ITMS-90725)** | **26 Kas 2026, Apple e-postası (App Store Connect, 1.1.7 build 1020 için):** *"This app was built with the iOS 26.5 SDK. Starting April 2027, iOS and iPadOS apps must be built with the iOS 27 SDK or later, included in Xcode 27 or later, in order to be uploaded to App Store Connect or submitted for distribution."* **UYARI, ENGEL DEĞİL:** teslimat başarılı, 1.1.7 incelemede kalır. **Son tarih: Nisan 2027** (gün belirtilmemiş); sonrasında hem TestFlight yüklemesi hem App Store gönderimi reddedilir. **Bugün:** `mobile-build.yml` ve `ios-screenshots.yml` `macos-latest` kullanıyor, Xcode SABİTLENMEMİŞ → SDK runner imajının varsayılan Xcode'una bağlı (şu an 26.5). **Plan (kod YOK):** (1) Runner imajında Xcode 27 ne zaman ve hangi adla var: ÖLÇÜLMEDİ. (2) Varsa Xcode'u açıkça seç (`xcode-select` ya da `setup-xcode`) ve **önce PR derlemesinde dene** (PR'daki iOS işi imzasız derler, TestFlight'a YÜKLEMEZ); Flutter 3.50.0 + pod'ların Xcode 27 ile derlendiği doğrulanmadı, yükseltme `main`'e kör girmesin. (3) 1.1.8 trenine al, Nisan'a bırakma: yoksa `main` kırmızıya döner ve gönderim kapısı kapanır. İlgili: CI'da Flutter 3.50.0 sabit (#979). **24 Ara 2026 — (1) ÖLÇÜLDÜ** (`actions/runner-images` README + imaj dökümleri; bu, "1.1.8 trenine al" satırını BAYAT yapar): Xcode 27 ayrı imajda, etiket **`xcode-27`** (macOS 27.0.1; varsayılan 27.1, ayrıca 27.0 · 27.2 · 27.3 RC). `macos-latest` = macOS 26, varsayılan Xcode 26.6, listede 27 YOK → `xcode-select` yetmez, iş akışında `runs-on: xcode-27` gerekir (`mobile-build.yml` iOS işi; `ios-screenshots.yml` de bakılacak). UIScene yaşam döngüsü uygulamada zaten var (`Info.plist` `UIApplicationSceneManifest`, `AppDelegate.swift`). ÖLÇÜLMEDİ: Flutter 3.50.0 + pod'lar Xcode 27 ile derleniyor mu. **Sıra:** 1.2.1 kesiminden sonra taslak PR derlemesinde dene. **28 Ara 2026 — DENENDİ, GEÇTİ** (taslak PR #1143, koşu 52276044234; yukarıdaki ÖLÇÜLMEDİ satırı BAYAT): `runs-on: xcode-27` → Xcode 27.1 (27A9275), iOS SDK 27.1; Flutter 3.50.0 ile imzasız release ve simülatör derlemesi başarılı. **Ölçülmedi:** imzalı arşiv/TestFlight yüklemesi (PR'da atlanır) ve uygulamanın iOS 27'de çalışması. `ios-screenshots.yml` hâlâ `macos-latest`. |
| | #51 | **k-lig'e "Hamle Avı" sekmesi + sekme şeridi YATAY KAYDIRILABİLİR olacak** | **KOŞULA BAĞLI — KOD YOK (27 Kas 2026, kullanıcı kararı).** **Tetik:** Hamle Avı'nda rekoru (en iyi seri > 0) olan üye sayısı **40-50**'ye gelince. **Bugün: 8** (27 Kas 2026, `hamle_avi_stats`, 20 satırın 8'inde `best_streak > 0`; en yüksek seri 12, ortalama 5,0) — tetiğe uzak. **Sayım:** `select count(*) from hamle_avi_stats where best_streak > 0` (admin Hamle Avı kartında `members_with_record`). **Kapsam (kullanıcı sözleri):** *"Bundan sonra gelen sekmeleri üst kısımdaki Puan Ligi, Beyin Ligi yanına sağa-sola scroll edilebilir şekilde konumlayacağız. Beyin Ligi'nin yanındakinin birazı gözükürse kaydırılabilir olduğu anlaşılır."* **Tasarım kuralı:** sekme şeridi yatay kaydırılır (`KLIG_TABS`in üçüncü satırı); şerit içeriği sığdığında bile **bir sonraki sekmenin birazı KESİK görünür** (taşma ipucu — kaydırılabilir olduğunu gösteren tek işaret, ayrı ok/gölge YOK); aktif sekme görünür alana kaydırılır; pencere yine hep Puan Ligi ile açılır (mevcut kural). **Dokunulacak:** `Leaderboard.tsx` (`KLIG_TABS` + şerit) ↔ port ikizi `leaderboard_modal.dart` (`kKLigTabs`; etiket/ikon BİREBİR) — web yarısı hemen, port `[Sonraki sürüm]` taslak; liste/sıralama için sunucu (Hamle Avı rekoru `hamle_avi_stats.best_streak`, tablo istemciye kapalı → yeni RPC + `grant` + `verify-*` kapısı, Beyin Ligi'nin `beyin_ligi_siralama` deseni); mühür/ödül kararı Beyin Ligi'ndeki gibi AYRI verilecek. **SIRALAMA KARARI (27 Kas 2026, kullanıcı; AYNI GÜN İKİ KEZ DEĞİŞTİ — son hâl geçerli):** **birincil ölçüt = REKOR (en iyi seri, `best_streak`)**; **beraberlikte = ÇÖZÜLEN BULMACA SAYISI (yüksek olan üstte)**, sonra `user_id` (sayfalama kararlı kalsın — Beyin Ligi'nin `beyin_ligi_siralama` deseni). Kullanıcı sözü: *"hamle avı rekoru (seriyi) baz alacak. İkincil (beraberlik) çözülen bulmaca sayısı yüksek olana göre"*. (Önce "sayıyı birincil yap" denmişti; aynı gün bu cümleyle tersine çevrildi.) **Neden beraberlik sayacı önemli:** 40-50 kişide seri değerleri çakışır (bugün ortalama 5, en yüksek 12) → ikincil ölçüt sık devreye girecek. **Elenen alternatif: ortalama çözme hızı** — süre yalnızca `hamle_avi_events`te var ve orada `user_id` YOK (anonim, Gizlilik §6 kararı), üyeye bağlamak o kararı bozar; ayrıca bulmaca zorluğu eşit değil (hızlı çözen kolayları seçmiş sayılabilir). **⚠ SAYAÇ VERİSİ BUGÜN YOK:** `hamle_avi_stats` yalnızca `best_streak` + `seen_ids` (GÖRÜLEN — çözülen ve kaçırılan karışık) tutuyor; **çözülen sayısı hiçbir yerde yok ve geçmişe dönük kurtarılamaz** (rekor ise zaten var → sıralamanın ANA ölçütü sayaca BAĞIMLI DEĞİL, yalnızca beraberlik için). **ÖN ADIM — 1.1.8'E ALINDI (kullanıcı: *"Sayacı 1.1.8'e alalım"*), tetiği BEKLEMEDEN. DURUM (27 Kas 2026): ✅ SUNUCU CANLIDA** (migration `20261127094405_hamle_avi_solved`: `solved_ids integer[]` + `hamle_avi_get`/`hamle_avi_report` yeni dönüş/imza, `proacl` ölçüldü = öncekiyle aynı, anon YOK; geri alınan işlemde doğrulandı: çözülen ⊆ görülen, tekrar çağrı sayıyı şişirmiyor, ESKİ 2 argümanlı imza çalışıyor → eski istemciler kırılmaz); **istemci (web + port + Gizlilik metni) 1.1.8 dalında, TEK taslak PR.** ⚠ **Web yarısı TEK BAŞINA `main`'e GİDEMEZ:** Gizlilik §2/§5 metni + "Son güncelleme" tarihi değişiyor ve `legal_text_test.dart` web tarihini okuyor → port metni aynı PR'da değişmeli, yoksa web CI `parite` işi düşer. ⚠ **SEKME gelince (kod bu madde):** Gizlilik §2'deki *"Bu bilgi yalnızca size görünür; k-lig'e ya da lider tablosuna yansımaz"* cümlesi DOĞRU OLMAKTAN ÇIKAR → metin (web + port) sekmeyle aynı PR'da değişmeli. Tasarım: `hamle_avi_stats`'a `solved_count integer not null default 0` kolonu + `hamle_avi_report`a artış parametresi (RPC idempotent ve çevrimdışı kuyruktan tekrar/sırasız çağrılabiliyor → artışı `greatest`/birleşimle değil, **bulmaca kimliği başına bir kez** sayacak biçimde tasarla; aksi halde kuyruk tekrarı sayacı şişirir), web + port ikizi, `grant`/`proacl` kontrolü (RPC imzası değişirse eski imzayı `drop` et). Sayaç açıldığı günden başlar; sekme açıldığında beraberlikler boş sayaçla çözülmesin diye ön adım 40-50 eşiğinden ÖNCE yayına çıkmalı. **AÇIK:** yalnızca ÜYE sayacı var (misafirin sayacı cihazda kalır, listede olamaz). Beyin Ligi kaydı: `docs/decisions/league-system.md` |
| | #56 | **Kelime Avı sonuç ölçümü + admin kartı (Hamle Avı kalıbı) — KALICI ÜRÜN** | **KARAR VERİLDİ: YAPILACAK — SUNUCU CANLIDA (15 Ara 2026: `20261215085634_kelime_avi_events.sql` — tablo `kelime_avi_events` [result found/missed/left/pass, guesses, seconds, streak_before; user_id ve cevap kelimesi YOK] + `admin_kelime_avi_stats`; grant/proacl doğrulandı, kısıtlar rollback'li testle sınandı; pas ölçülür, bulma oranına GİRMEZ). SIRADAKİ: web istemcisi + gizlilik §6 (12) → port ikizi → admin kartı → TESTING/testing-olcum. Tetik gerçekleşti: iOS 1.1.9 yayında (14 Ara 2026, kullanıcı: *"Kelime Avı artık kalıcı bir ürün olarak girdi. Herhalükarda rakamları takip etmek zorundayız. Yapılmayacak diye bir durum yok, sadece App Store yayına çıkmasını bekliyoruz. Sonra kesin yapacağız."*).** (Önceki "ölçüm sonrası karar" çerçevesi KALDIRILDI: yapılıp yapılmayacağı artık açık değil, yalnızca ne zaman.) **Bugün:** Kelime Avı için admin'de yalnızca Huni v2'nin `kelime_avi` sütunu var (cihaz başına İLK başlatma; `20261212104835_funnel_kelime_avi.sql`); oyun SONUÇLARI (çözülen kelime, tahmin sayısı, seri, süre) hiçbir yere kaydedilmiyor, rekor yalnızca cihazda (#54 kararı: *"sunucu kaydı/sıralama YOK → ilk ölçümden sonra karar"*). Hamle Avı'nın ise ayrı kartı var (`HamleAviCard` ↔ `admin_hamle_avi_stats`, `hamle_avi_events`; bkz. `docs/decisions/admin-panel.md` → "Hamle Avı kartı"). **Tetik:** iOS 1.1.9 App Store'da YAYINA çıkınca (Play 14 Ara 11:15'te yayında; iOS onayı bekleniyor) → etki analizi → uygulama. `kelime_avi` sütunu bu arada ilk talebi gösterir ama başlama kararını ETKİLEMEZ. **Kapsam (hepsi ayrı etki analizi ister):** sunucu (olay tablosu + RPC + admin RPC, `grant`/`revoke` disiplini) → web istemcisi → port ikizi (`mobile/app/lib/src/`) → admin kartı → gizlilik metni (yeni kullanıcı verisi: `TermsModal`/`PrivacyModal` + `legal_text_test`) → `TESTING.md`/`testing-olcum.md`. ⚠ Sunucu önce, istemci sonra; port ikizi AYNI PR kuralı. **Bağ:** #54 (Kelime Avı, arşivde), #48 Hamle Avı kartı. Madde kapanınca `docs/decisions/roadmap-arsiv.md`'ye taşınır. |
| | #57 | **Harf tahtasında kelime bulma (Boggle tarzı) — **Harf Ağı**, üçüncü mini oyun + Hamle Avı "Kelimeki oyna" bölümüne** | **WEB YAYINDA (15 Ara 2026, #1056 + #1057); PORT `main`'DE (16 Ara 2026, #1058, Parça 271 — 1.2.0 kesimi, erkene alındı).** SONUÇ ÖLÇÜMÜ (15 Ara, kullanıcı: *"Kelime Avı kalıbıyla yap"*): sunucu CANLIDA (`harf_agi_events` + `admin_harf_agi_stats`), admin kart görünümü preview'da teyit edildi (15 Ara 2026), web istemcisi + admin kartı + Gizlilik §6 (13) taslak PR'da, port ikizi ayrı taslak PR — bkz. `docs/decisions/admin-panel.md` → "Harf Ağı kartı".** 4×4 (en az 3 harf) / 5×5 (en az 4 harf), 5 dk, boy başına rekor, sonuçta bulunan + kaçırılan kelimeler linkli. Önce web, port sonra. Ad **Harf Ağı** 🔠, tahta aralığı 4×4 40–80 / 5×5 50–100. Hamle Avı taşıma: web PR #1056, port ikizi trene. Kelimenin yanında puan parantezde. **Port KARARI (15 Ara 2026, kullanıcı):** web sahada sorunsuz çıkarsa Harf Ağı port ikizi (+ Yardım bölümü, web+port aynı PR) ve Hamle Avı'nın ana sayfa taşınmasının port ikizi (`setup_screen.dart`) **1.2.0'a** biner — kesim tarihi **açık** (1.2.0 erkene alındı; sonraki kesim için bkz. 1.2.1 satırı). Ölçüm #56 kalıbıyla sonra. Ayrıntı: `docs/decisions/product-backlog.md` → "Harf tahtasında kelime bulma". |
| | #58 | **Harf Ağı + Kelime Avı rekoru hesaba bağlansın — web ve uygulamada AYNI rekor** | **KOD PR'DA — taslak PR #1120 (19 Ara 2026, kullanıcı: "ikisini de yap"; Kelime Avı DA aynı turda). Migration `20261219135917_harf_agi_kelime_avi_rekor.sql` geçici Postgres'te sınandı ve 19 Ara 2026'da CANLIYA UYGULANDI (kullanıcı onayı; Supabase MCP, `list_migrations` ile eşlendi, canlıda geri alınan işlemle sınandı — tablolar boş).** Aşağıdaki "Taslak plan" uygulandı; tek fark: web+port+Gizlilik TEK PR (Gizlilik metni web↔port `legal_text_test`le kilitli). **Tetik:** kullanıcı Harf Ağı rekorunun web ve uygulamada farklı çıktığını bildirdi ("her yerde aynı olması gerekmiyor mu?"); "1.2.1 trenine al" dedi. **Bugün:** rekor yalnızca cihazda (`harfAgiStore.ts` `localStorage` `kelimeki:harf-agi:v1` ↔ `harf_agi_store.dart` `SharedPreferences` `harf_agi_v1`, aynı JSON); Kelime Avı aynı (`kelimeAviStore.ts`). Sunucuya yalnız anonim olay gidiyor (`harf_agi_events`, `user_id` YOK). Hamle Avı ise hesaba bağlı (`hamle_avi_stats`) — kalıp o. **Taslak plan (onaylanmadı):** (1) sunucu önce: kullanıcı başına rekor tablosu (boy 4/5 × skor/kelime/en uzun; Kelime Avı için seri/ort. tahmin/süre) + RLS + `grant` + RPC (rekor = en iyisinin BİRLEŞİMİ, idempotent); (2) web: cihaz deposuna SAHİP ALANI (`claimHamleAviFor` deseni, HA2-W7) + girişte sunucuyla birleştirme; (3) port aynı kalıp, AYNI PR çifti, `[Sonraki sürüm]` taslağı. ⚠ **Sahip alanı olmadan birleştirme YAZILMAZ:** aynı cihazda A çıkıp B girerse A'nın rekoru B'nin satırına geri alınamaz biçimde yazılır. ⚠ Gizlilik §6 / `TermsModal`-`PrivacyModal` (yeni kullanıcı verisi: hesaba bağlı rekor) + hesap silme (FK cascade; `HA-sil` testi gibi) + `TESTING.md`/`docs/testing-mini-oyunlar.md` aynı PR'da. Misafir rekoru cihazda kalır, girişte birleşir. **Karar bekleyen:** Kelime Avı da aynı turda mı, yalnız Harf Ağı mı; tren kesimine yetişme (sunucu→web→port sırası 1.2.1 kesiminden önce tamamlanmalı). |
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
