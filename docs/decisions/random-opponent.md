# Rastgele Oyuncu — açık ilanla yabancıyla 2/4 kişilik Canlı oyun

**Durum: TASARIM (3 Ekim 2026, kararlar §8) · kod YOK · öneriler (§9) kabul · 
ROADMAP #45.** Kodlama, Takım Ligi gibi 12 Ekim kesiminden SONRA.

## 1. İstek (kullanıcının sözleri)

> *"Takım oyunu gibi, 2/4 kişilik oyunda da rastgele oyun açma olabilir.
> Arkadaşlar listesinin en tepesine bir tane Rasgele Oyuncu (avatarı ? olan)
> koyup seçildiğinde 2 kişilik ve 4 kişilik oyuna ekleyip davet gönder
> yaptığında devam eden oyunlar altında (üst kısımda olabilir) bir scroll
> edilebilir alan çıkabilir. Burada karışık 2 ve 4 kişilik oyunlar kabul et
> butonu ile listelenir. Kabul edince devam eden oyunlara girer veya başka
> kişi bekleniyorsa "bekliyor" yazar. Tek sorun bekleyen oyunların çok aşağıya
> kaymaması. O yüzden bekleyen oyunları 3 küçük kutu yan yana sağa sola
> kayabilir şekilde yapabiliriz. Diğer bekleyen oyunlar hemen altında
> listelenir."*

Okuma (varsayım, yanlışsa tek cümleyle çevrilir): şerit = **BAŞKALARININ
açtığı, kabul edilebilir açık ilanlar**; benim açtığım/kabul edip beklediğim
oyunlar şeridin hemen altında, Devam Edenler listesinde "Bekliyor" etiketiyle.

## 2. Motora DOKUNMAZ — Takım Ligi'nden çok daha az riskli

Kural, bölge, puan, vergi, YZ: hiçbiri değişmez. Oyun dolup `active` olunca
bugünkü 2/4 kişilik Canlı oyunun AYNISIDIR. Yani motorun dört kopyası, golden
vector'lar, `play-ai-turn` etkilenmez. Etki yalnızca **kadro kurma** (sunucu)
ve **liste** (istemci) tarafında. Takım Ligi'nin "açık ilan + atomik kabul"
parçasıyla aynı mekanizma (`team-league.md` §5.2) — **ikisi aynı altyapıyı
paylaşmalı** (`online_games.listing` ayrımı, §6).

## 3. Kurulum ekranı (`LiveGameCreateForm`)

- **Arkadaş listesinin İÇİNDE, ilk satır** (kullanıcı, 4 Ekim 2026: *"diğer arkadaşlar
  gibi listenin en üstüne koyacaksın, ayrı bir bölümde değil"*): **? avatarlı "Rastgele
  Oyuncu"**, alt yazısı *"Açık oyun başlatır. Oyuna herkes katılabilir."* (kullanıcı, 4 Ekim 2026; önce "Bunu seçerseniz rasgele oyun açarsınız." idi, aynı gün bu metne döndü). Arkadaş satırlarıyla AYNI kart
  dili ve AYNI kaydırılan liste; arama kutusunun ve "Arkadaşını davet et" düğmesinin
  ALTINDA, arkadaşlardan ÖNCE. Ayrı bir başlık/bölüm YOK. Aramada süzgeçten MUAF, "Tüm
  oyuncular" görünümünde ve hiç arkadaşı olmayanda da hep görünür. (İlk web sürümü
  satırı listenin ÜSTÜNE ayrı blok olarak koymuştu; 4 Ekim'de listenin içine alındı.)
- **ESNEK KADRO (kullanıcı kararı, 3 Ekim):** Rastgele satırına her dokunuş bir
  boş koltuğu "?" yapar; arkadaşlarla serbestçe karışır. 2 kişilikte 1 koltuk;
  4 kişilikte ortadaki iki koltuk dolmalı (arkadaş ya da rastgele), 2 kişi
  seçilirse 4. koltuk **Yapay Zeka** olur (bugünkü kural). Örnekler: 1 arkadaş +
  1 rastgele + YZ · 3 rastgele · 2 arkadaş + 1 rastgele. Koltuk kartına
  dokunmak seçimi kaldırır; satırda seçilen rastgele sayısı (×2) görünür.
- **Davet Gönder** → ilan açılır. Onay ekranı: *"İlanın yayında. Biri kabul
  edince oyun başlar. 7 gün içinde dolmazsa kendiliğinden kalkar."*
- Misafir: Canlı sekmesi zaten hesap ister; yeni bir kapı gerekmez.

## 4. Liste ekranı (`LiveGamesTab` → Devam Edenler)

```
┌ Rastgele Oyunlar · 5 ─────────────────────┐   ← başlık + sayı; liste BOŞSA tek satır
│ ┌──────┐ ┌──────┐ ┌──────┐ ┌─ ← kaydır    │     "Bekleyen oyun yok. Hemen aç." (§22)
│ │ (A)  │ │ (B)  │ │ (C)  │ │ (D           │
│ │Ayşe  │ │Can   │ │Elif  │ │              │
│ │2 kişi│ │4 kişi│ │2 kişi│ │              │
│ │ ○    │ │ ●○○○ │ │ ○    │ │              │
│ │[Kabul]│ │[Kabul]│ │[Kabul]│ │             │
│ └──────┘ └──────┘ └──────┘ └─             │
├ Devam Eden Oyunlar ───────────────────────┤
│ Zeynep ▲ SIRA SENDE …                      │
│ Mert · Ali · Su · Can  ⏳ Bekliyor 2/4     │   ← kendi açtığım/kabul ettiğim
│ …                                          │
```

- **Şerit:** yatay kaydırma, `scroll-snap`, tek satır sabit yükseklik
  (~108 px) → sayfa ne kadar ilan olursa olsun uzamaz (isteğin asıl derdi).
  Kart ~88 px: 3 tanesi 320 px'te yan yana, dördüncünün kenarı görünür (kaydırma
  ipucu). Kartta: kurucunun avatarı + kısa adı, **2 kişi / 4 kişi** rozeti
  (iki ayrı ton), dolu koltuk noktaları (dolu = yeşil, boş = içi boş halka) ve altında **"N koltuk kaldı"** (kullanıcı, 3 Ekim: saat/gün yaşı yerine; zaman bilgisi karta KONMAZ, 7 günlük süre ilanı kendiliğinden kaldırır), **Kabul** düğmesi (≥32 px yüksek).
- **Şerit başlığının sağında "Rastgele oyun aç" bağlantısı** (kullanıcı, 3 Ekim; "kaydır →" ipucunun yerine): "+ Yeni Canlı Oyun"a basmakla AYNI, kurulum ekranını açar. ⚠ 12 Ekim 2026'dan beri ŞERİT BOŞKEN DE GÖRÜNÜR (§22): başlıktaki bağlantı boşken gizli, yerine tek satırlık "Bekleyen oyun yok. Hemen aç." düğmesi var.
- **Sıra:** en yeni önce; kendi ilanım şeritte YOK (altta "Bekliyor" satırı). ⚠ 4 Ekim: DEĞİŞTİ, bkz. §15.
  Sessize aldığım/şikayet ettiğim kişinin ilanı çıkmaz.
- **Kabul** = tek dokunuş, onay sorulmaz (Takım Ligi Rev. 9 deseni). Toast:
  *"Kabul ettin. Diğer oyuncular bekleniyor."* Oyun doluysa kart Devam Edenler'de
  normal oyun olur; değilse **"Bekliyor 2/4"** etiketiyle orada durur. İki kişi aynı
  anda basarsa ilki kazanır, öteki *"Bu oyun doldu"* görür, şerit tazelenir.
- **Bekleyen rastgele oyunlar Oyun Davetleri sekmesine DEĞİL Devam Edenler'e
  gider** (bugünkü "Rakip Bekleniyor" kovası arkadaş davetleri için kalır).
- **Çıkış yolu:** kurucu ilanı iptal eder; kabul eden dolmadan **"Ayrıl"** der
  (koltuk yeniden açılır, ceza yok). 7 gün bekleyen yabancıyı kilitlemek olmaz.
- Şerit paylaşılan tek Realtime kanalından beslenir (`verify-shared-realtime`);
  kaydırılmış şeride yeni ilan araya girmez, başta küçük bir nokta çıkar.
- **Port:** yatay `SingleChildScrollView` + sabit yükseklik; `mobile/CLAUDE.md`
  `KModal`/iç içe liste dersi uygulama öncesi okunur (okunmadı).

## 5. Sınırlar ve kötüye kullanım

| Konu | Öneri (onay bekler) |
|---|---|
| Kişi başı eşzamanlı rastgele | En çok **3** (açtığım + kabul edip beklediğim); dolunca "Rastgele oyunların dolu" — Takım Ligi'nin 3 devam eden sınırıyla aynı fikir |
| Süre | **7 gün** (davet ve takım ilanıyla aynı, tek kavram); şişerse 48 saat |
| Kendi ilanımı kabul | Yok; sunucu da reddeder (kurucu = koltuk 0) |
| Yabancıyla sohbet | Bugünkü oyun-bazlı sohbet + KİŞİ bazlı sessize alma/şikayet aynen (`chat-moderation.md`); yeni mekanizma yok |
| Puan avcılığı | Aynı çiftin tekrar eşleşmesi k-lig'i şişirebilir (Takım Ligi S9 ile aynı sorun). v1: `online_games.listing` admin süzgeci; kural ikinci adımda |
| Görünürlük | Kurucunun ad+avatarı girişli HERKESE görünür → `TermsModal`/`PrivacyModal` güncellenir |
| Oyun sonu | `FriendSuggestModal` yabancıları zaten önerir (ağ büyür) |
| İstatistik/k-lig | Normal 2/4 kişilik oyun gibi sayılır; yeni mod/kolon yok |

## 6. Sunucu etkisi (kod yok, kapsam haritası)

- `online_games.listing text null check (listing in ('random','team'))` — NULL =
  bugünkü oyunlar. Takım Ligi aynı kolonu kullanır. `slots`ta açık koltuk:
  `{"type":"open"}`.
- Yeni RPC'ler, **mevcutların imzasına DOKUNMADAN**: `create_random_game(p_player_count)`,
  `accept_random_game(p_game_id)` (`for update` kilidi, ilk açık koltuğa yazar),
  `leave_random_game`, `cancel_random_game`, `list_random_games(limit, offset)`,
  `list_my_random_games()` (Devam Edenler "Bekliyor" satırları).
- ⚠ **Boş koltukla başlama tuzağı:** `respond_to_game_invite`, "tüm davetler
  kabul" olunca oyunu `active` yapar. Açık koltuğun davet satırı olmadığından
  koşul BOŞUNA doğru olur. Esnek kadro (karar A) kabul edildiği için bu
  fonksiyona "açık koltuk kalmadı" şartı ZORUNLU eklenir (arkadaş kabul etti
  ama rastgele koltuk boş: oyun başlamaz, ilan açık kalır). Ayrıca `accept_random_game` oyunu
  yalnızca son koltuk dolunca `active` yapıp `init_online_game_state` çağırır.
- ⚠ **Eski istemci koruması** (Takım Ligi S12 deseni): eski `list_my_online_games`
  içinde `open` tipli koşulu görmemeli (bilinmeyen `slots` tipi eski web/Dart
  ayrıştırıcısını bozar; "koltuk indeksi çöktü" dersi). Eski RPC, açık koltuğu
  olan `pending` oyunları DÖNMEZ; yeni RPC'ler döner. Oyun dolup `active` olunca
  her iki RPC de görür — o noktada `slots` tamamen bildik tiplerde.
  ⚠ **Karma kadroda eski istemcideki ARKADAŞ** daveti görüp kabul etmek zorunda
  (yoksa oyun hiç dolmaz). Aday çözüm: eski RPC açık koltuğu geçici olarak
  `{"type":"ai"}` gösterir (eski ayrıştırıcılar bu tipi bilir). Uygulamadan önce
  web `LiveGamesTab` ve Dart `live_games_tab.dart` ayrıştırıcıları okunup
  doğrulanır; olmazsa karma kadro eski sürümdeki arkadaşa sunucuda reddedilir.
- `check_invite_expiry` açık ilanı da süpürmeli (7 gün → `abandoned`). Dört
  kovanın hepsi `status`e bakıyor mu dersi (`live-game.md`, 4 Ağustos 2026)
  uygulanır: yeni kovalar da `status` filtreli.
- Rozet zinciri: açık ilan = haber, **bekleyen iş değil** (sayaçlara, uygulama
  ikonu rozetine, giriş sekmesi kararına GİRMEZ). Bildirim: kurucuya *"ilanın
  kabul edildi"* ve *"oyun başladı"* (`noreply@`/push; `verify_jwt` listesi
  gerekirse güncellenir).
- Yeni tablo gerekmiyor → `grant` işi yok. RLS: ilanı yalnızca girişliler görür.
- `create_online_game` DEĞİŞMEZ (arkadaş şartı orada kalır).

## 7. İstemci etkisi

Web: `LiveGameCreateForm` (Rastgele satırı + "?" koltuk), `LiveGamesTab` (şerit +
"Bekliyor" etiketi + kova kuralı), yeni `RandomGamesStrip`, `api.ts`,
`database.types.ts`. Port ikizi: `live_games_tab.dart`, `devam_eden_govde.dart`
çevresi, form (`live_games_test.dart` kilitleri güncellenir). `TESTING.md` +
`mobile/TESTING.md` (iki gerçek hesap gerektirir, otomatik test edilemez),
ROADMAP "Sıradaki sürüme binecekler" satırı.

⚠ **Rövanş:** `rematchSlots` ilk koltuk çağıran + `create_online_game` ARKADAŞ
şartı → yabancıyla biten oyunda "Tekrar Oyna" sunucudan *"Yalnızca arkadaşlarını
davet edebilirsin"* ile düşer. Kod okunmadı; uygulamadan önce karar: rakip
arkadaş değilse rövanş gizlensin (öneri) ya da yeniden rastgele ilana dönsün.

## 8. Kararlar (3 Ekim 2026, kullanıcı)

| # | Karar |
|---|---|
| A | **Esnek kadro EVET** (arkadaş + rastgele + isteğe YZ karışık). Bedeli §6'da: boş-koltuk başlama koruması ve eski istemci görünümü |
| B | 4. koltuk **Yapay Zeka olabilir** (rastgele kadroda da) |
| C | Şerit = başkalarının açık ilanları (doğru okunmuş). Şeridin ALTINDA bugünkü Devam Eden Oyunlar listesi aynen durur; benim bekleyen rastgele oyunlarım orada "Bekliyor n/N" etiketiyle |
| D | Kişi başı en çok 3 eşzamanlı rastgele, 7 gün |
| E | Şeritte süzgeç yok, 2 ve 4 kişilik karışık akar |
| F | Plan aşaması. Mümkünse aynı trene (19 Ekim); öneriler §9 |

## 9. Öneriler — HEPSİ KABUL (kullanıcı: "1-4 ok", 3 Ekim 2026)

1. **Önce var olan ilana katıl, yoksa aç:** kadro YALNIZCA rastgele koltuklardan
   oluşuyorsa ve aynı boyutta açık ilan varsa "Davet Gönder" yeni ilan açmak
   yerine onu kabul eder (oyun anında başlar). Şerit şişmez, bekleme kısalır.
   Arkadaşlı karma kadroda uygulanmaz (kurucu kendi kadrosunu istiyor).
2. **Karta rütbe mührü** (`RankSeal`): yabancıyı seçerken seviyesini görmek ucuz
   ve adil; süzgeç değil, yalnızca bilgi.
3. **Açma/kabul kapısı:** en az 1 BİTMİŞ oyun (yeni/sahte hesapla şerit spam'ini
   keser). Tek satırlık sunucu şartı.
4. **Sıra:** motor değişmediği için bu iş Takım Ligi'nden bağımsız ve hafif. Web
   yarısı sürüm trenine bağlı DEĞİL (hemen gidebilir); yalnızca port yarısı
   19 Ekim trenine girer. `listing` altyapısı Takım Ligi Faz 2'nin de ön koşulu,
   yani önce bu yapılırsa Takım Ligi ucuzlar. Risk: ikisi aynı ekranlara
   (`LiveGameCreateForm`, `LiveGamesTab`) dokunur; aynı anda iki dal açılırsa
   çakışır, bu yüzden sıralı (önce rastgele web, sonra takım) önerilir.
5. Prototip: https://claude.ai/artifact/8CfANHX7L8N9wJmMHVz1uM (özel bağlantı,
   sahte veri).

### Kapı kararı yeniden teyit edildi + ilk elle test (11 Ekim 2026, kullanıcı)

Önizleme (`ef281fb`, canlı Supabase) üzerinde **T1 = Ironman, T5 (hiç oyunu yok)** ile test edildi: ilan AÇMA reddi ve başkasının ilanını KABUL reddi çalıştı (Türkçe sunucu mesajı, ham hata yok); oyun bitince geçiş çalıştı. Kapının gerekçesi sorgulandı (yeni üyelerin yalnızca ~%24'ü oyun bitiriyor — `funnel-v2.md` 10 Ekim okuması; yani çoğu yeni üye Rastgele'yi kullanamayacak) ve **karar: "bitmiş 1 oyun" kapısı OLDUĞU GİBİ KALIR** (kullanıcı: *"1 kalsın"*). Yumuşatma (örn. "oyun BAŞLATMIŞ") ve kurulum ekranında önceden ipucu satırı (web+port, sunucu aynı) ertelendi: önce spam gerçekten sorun olur ya da yeni üye dönüşümü düşük kalırsa gözden geçirilir; ipucu satırı 19 Ekim treni adayı. ⚠ Test hesabı kuralı: gerçek üyelerin hesabı (ör. Asnmzr) teste KATILMAZ; kapı testi için yeni açılmış, oyunsuz bir hesap kullanılır.

### Elle test bulguları (11 Ekim 2026, önizleme `96a51c4` sonrası)

- **Düzeltildi:** "Ayrıl"/"İlanı iptal et" sonrası şerit listesi hemen tazelenmiyordu (şerit kendi ilan listesini ayrı çekiyor; yalnızca "benim oyunlarım" yeniden yükleniyordu) → `RandomGamesStrip.refreshSignal`.
- **Düzeltildi (davet kartı):** açık koltuk satırı "Rastgele oyuncu bekleniyor" diyordu; kullanıcı: *"sadece Rastgele oyuncu yazmalı, Bekliyor sağ tarafta diğerleri gibi"* → ad "Rastgele oyuncu", sağda `participantLabel`in "yanıtlamamış" dalıyla aynı kırmızı "Bekliyor". ⚠ **Port ikizi #805'te AYNI satır değişmeli** (davet kartının açık koltuk satırı) — #805 12 Ekim'e girerken kontrol et.
- **Sınır tanımı netleşti:** "en çok 3" yalnızca BEKLEYEN (başlamamış) ilanları sayar; başlamış oyunlar sayılmaz (mesaj: "Biri başlayınca ya da iptal edince yenisini açabilirsin"). Elle doğrulandı: 3 açık ilan + 2 aktif oyunda 4. ilan Türkçe sunucu metniyle reddedildi.
- **Elle test edilenler (hepsi geçti):** kurulum ekranı 2/4 kişi, ilan sonuç ekranı, şerit + yoklama, kabul (2 kişi), 4 kişi kabul/ayrıl/iptal, eşzamanlı kabul (tek oyun doğdu), 3 sınırı, mevcut ilana katılma, 7 gün dolumu (`created_at` −8 gün → `check_invite_expiry` → `abandoned`), karma kadro daveti. Kalan: karma kadro kabul/ret, eski istemci maskesi, rozetler, yasal metin, oyun sonu arkadaş önerisi, rövanş.

### Rövanş gözlemi — yabancıyla biten oyunda "Tekrar Oyna" (11 Ekim 2026, elle test, T2 ↔ T3 yabancı)

**Gözlenen davranış (KARAR değil, kayıt):** "Tekrar Oyna" yabancı rakiple biten oyunda GÖRÜNÜYOR; dokunulunca sunucu reddi ya da hata yerine **arkadaşlık daveti** akışı çıkıyor (iki tarafta da aynı). Bir taraf davet gönderince diğer tarafta da aynı çıktı; **ikinci taraf da gönderince otomatik arkadaş olundu** (karşılıklı bekleyen istek = kabul). Yani bugünkü kod rövanşı yabancıya kapatmıyor, önce arkadaşlığa yönlendiriyor — ROADMAP #45-A'daki "yalnızca TÜM rakipler arkadaşsa düğme" kararının uygulanmış bir karşılığı değil, ama kullanıcıyı çıkmaza sokmuyor. A kararının nihai biçimi (düğmeyi gizle mi, arkadaşlığa yönlendir mi) hâlâ ürün kararı.
Aynı oyunda oyun sonu arkadaş önerisi (Vazgeç/Devam, tek seferlik) doğru çalıştı.

**Elle test özeti (11 Ekim 2026, önizleme `8a7edda`, T1 = Ironman, T2, T3):** 12 (eski istemci maskesi) ATLANDI — eski istemci yok; "bilinen bedel" olarak kayıtlı. Geri kalan tüm adımlar geçti; bulunan beş sorun aynı gün düzeltildi (yukarıdaki iki madde + Canlı liste yarışı + yoklama 30 sn + yasal metin tarihi sırası).

## 10. Takvim (kullanıcı isteği, 3 Ekim 2026)

Kullanıcı: *"Rastgeleyi 12 Ekim trenine alabiliriz mümkünse."* (12 Ekim = ilk
kesim günü; port taslak PR'ı o gün merge edilir.) Bu, Takım Ligi notundaki "12
Ekim'den önce kod yok" kararını RASTGELE için değiştirir; Takım Ligi'nin
kendisi için o karar durur. Başlama onayı ayrıca beklenir (sunucu değişikliği
canlıya anında girer). Sıra: (1) sunucu (migration + eski istemci koruması) →
(2) web → (3) port taslak PR'ı → (4) iki gerçek hesapla elle test. Port 12
Ekim'e yetişmezse web+sunucu gider, port 19 Ekim trenine kayar.

## 11. Sunucu migration'ı — CANLIDA (3 Ekim 2026), tek RPC hariç

Ajan (Opus) yazdı; ben okudum, canlıyla karşılaştırdım ve parçalar hâlinde uyguladım.
**Neden parça parça:** Supabase aracı tek parça migration'da 60 sn'de zaman aşımına
uğradı (iki deneme, ikisinde de canlıya HİÇBİR şey yazılmadı: kolon/fonksiyon/kayıt
yoktu, takılı kilit yoktu). Bölünce `delete from` içeren gövde dışındakiler geçti →
**araç `delete` içeren migration'larda onay beklerken kesiliyor** (devir notundaki
uyarı doğrulandı). Obfüske ederek aşılmadı.

Uygulanan (versiyonlar `list_migrations` ile eşleşti, dosyalar yeniden adlandırıldı):
`1_schema` · `2_helpers_guard` · `3a_create` · `3b_accept_cancel` · `4_list_rpcs` ·
`5_existing_rpcs` (`respond_to_game_invite` + `list_my_online_games`).
**Elle uygulandı:** `leave_random_game` (`delete from game_invites` içerdiği için araçtan geçmedi) →
`20261003230300_random_games_3c_leave.sql`; kullanıcı SQL Editor'dan çalıştırdı, canlıda doğrulandı
(ACL temiz). ⚠ SQL Editor `schema_migrations`a satır YAZMAZ → bu parça canlı geçmişte görünmez.
Eski `20261003120000_random_games.sql` (tek parça) silindi; yerine bu parçalar var.

Canlı doğrulama (salt-okunur + geri alınan güncelleme): yeni fonksiyonlarda `anon`
YOK, yalnızca `authenticated` + `service_role` (yardımcılar ve tetikleyici
fonksiyonu yalnızca `service_role`); `online_games_random_guard` tetikleyicisi var;
mevcut bir oyunun no-op güncellemesi tetikleyiciden sorunsuz geçti; `listing`
kolonu 0 satırda dolu. Yazma gerektiren senaryolar (eşzamanlı kabul, ayrıl,
süre dolumu) HENÜZ koşulmadı → iki test hesabı gerekir. Ajanın yerel testi SAHTE
şema/PG16 üzerindeydi; canlı PG17.

Kararlar: kabul eden `game_invites`'ta `accepted` satırı alır + koltuğa `via:"random"`
(ayrılma yalnızca bu koltuğu boşaltır); açık koltuklu oyunu aktif yapmayı bir
TETİKLEYİCİ engeller (`init_online_game_state` açık koltuğu sessizce YZ sayardı)
ve ilan/açık koltuk yalnızca bu RPC'lerden yazılabilir (RLS kurucuya doğrudan
yazım izni veriyordu); bitmiş-oyun kapısı `games` tablosuna bakar (YUMUŞAK fren,
tablo istemciden yazılabilir). `respond_to_game_invite` canlı tanımıyla aynı +
kilit sırası + "açık koltuk kalmadı" şartı; `list_my_online_games` yalnızca
`open`→`{"type":"ai","open":true}` maskesi farkıyla.

**İstemciyi bağlayan sonuçlar:**
- **Şerit Realtime ile BESLENEMEZ:** Realtime RLS'e uyar, yabancının ilanı olay
  olarak gelmez (§4'teki "tek kanal" varsayımı yanlıştı). Şerit sayfa görünürken
  ve öne dönüşte yoklanır (aralık istemci tarafında seçilir, ölçüyle).
- offset sayfalaması kayar → istemci id ile tekilleştirir.
- Sessize alma yalnızca benim yönümde süzülür (v1; iki yönlüye gerek görülürse sonra).
- Karma kadroda arkadaşın reddi tüm ilanı (oturmuş yabancılarla) kapatır
  (bugünkü ret kuralı, değişmedi).
- Eski sürümlü arkadaş açık koltuğu "Yapay Zeka" sanır (bilinen bedel).
- Doğrulanmadı: oyun başlarken `_notify_your_turn` tetiklenir mi.

## 12. Web yarısı — YAZILDI, canlıya alınmadı (3 Ekim 2026)

Sonnet ajanı yazdı, ben okudum ve `lint`, `build`, `verify-hook-order`,
`verify-auth-user-identity`, `verify-error-messages`, `verify-live-games-load`,
`verify-shared-realtime`, `verify-game-list-order`, YENİ `verify-random-games` (59 kontrol)
ve ilgili Flutter parite testlerini (web kaynağını okuyanlar) koştum: hepsi geçti.
Saf kurallar `src/utils/randomGames.ts`'te; bileşenler `RandomGamesStrip.tsx` +
`LiveGamesTab.tsx` + `LiveGameCreateForm.tsx`. **Gerçek Supabase'e karşı hiçbir akış
denenmedi** (yalnızca sahte uç + izole sayfada 320/390 px görsel kontrol) → iki
hesapla `docs/testing-rastgele.md` koşulmadan merge EDİLMEZ.

Kararlar/sapmalar:
- Kova kuralı: yalnızca `my_role` 'creator' ve 'random' Devam Edenler'e gider; 'friend'
  (karma kadrodaki arkadaş) bugünkü davet akışında kalır (yoksa daveti kaybolurdu).
- Şerit yoklaması 30 sn (11 Ekim 2026 elle test kararı: 40 → 30; en az 8 sn aralık), yalnızca sekme görünür+çevrimiçi iken.
- "Rastgele Oyuncu" satırı arkadaş listesinin İÇİNDE ilk satır ve aramadan muaf (§3).
  Rütbe mührü (§9.2) EKLENMEDİ.
- Kart ~173 px yüksek (tasarım notundaki ~108 değil); "N koltuk kaldı" dar kartta iki satıra sarıyor.
- **Yasal metin:** Gizlilik §2'ye ve Koşullar §1'e ilan görünürlüğü maddesi; Koşullar §5'teki
  "mesajlaşma yalnızca arkadaşlar arasında" cümlesi (ZATEN yanlıştı: sohbet oyun bazlı,
  live-game.md 11 Eylül) "aynı Canlı oyundaki oyuncular arasında" olarak düzeltildi.
  ⚠ "Son güncelleme: 25 Eylül 2026" tarihi DEĞİŞMEDİ: mobil `legal_text_test.dart` o tarihi web
  kaynağından okuyor; tarihi değiştirmek mobil dosyayı gerektirir. Tarih ve Dart metni
  PORT PR'ında birlikte güncellenir (YAPILDI: 4 Ekim 2026, bkz. §13).
- Yabancıyla biten oyunda "Tekrar Oyna" (§7) HÂLÂ açık.

## 13. Port (Flutter) ikizi — YAZILDI, taslak PR (4 Ekim 2026)

Dal `claude/random-opponent-port`; 1.1.3 trenine taslak (ROADMAP "1.1.3 treni"
tablosu). Kurallar `src/utils/randomGames.ts`ten BİREBİR → `mobile/app/lib/src/
util/random_games.dart`; `test/random_games_test.dart` web dosyasını OKUYUP
sabitleri/metinleri/RPC adlarını karşılaştırır (web CI `parite` işi), ekran
akışı `test/random_games_ui_test.dart`ta. Cihaz listesi: `mobile/docs/
testing-arkadaslar-canli.md` → "Rastgele Oyuncu" (web belgesi 13.10 aynen
koşulur).

Port kararları/sapmaları:
- `OnlineSlot` artık üç tür: insan / YZ / **açık** (`isOpen`; ham `{type:'open'}` ve
  maske `{type:'ai',open:true}` ikisi de). ⚠ **"İnsan mı" için `!isAi` YETMEZ →
  `isHuman`** (açık koltuk ne YZ ne insan); `mySlotIndex`, `creatorSlot`,
  `rematchSlots`, kartlardaki insan süzgeçleri bu yüzden güncellendi.
- Gateway'e altı RPC (`create/accept/leave/cancel_random_game`, `list_random_games`,
  `list_my_random_games`); ağ hatası ↔ boş liste ayrımı web'deki gibi (`null` =
  bilmiyoruz, son bilinen korunur). `create` arkadaş koltuğu varsa `notify-game-invite`
  (yalnız YENİ ilanda).
- Şerit: yatay `ListView` + **sabit yükseklik** (iç içe dikey liste YOK), kart eni
  `(genişlik-16)/3.4` (min 84), yükseklik 176 × yazı ölçeği. Yoklama 40 sn, alt
  aralık 8 sn, yalnızca uygulama ön plandayken + çevrimiçiyken; Realtime YOK.
- Süresi dolmuş ilan (`expires_at`) `check_invite_expiry` ile süpürülür (web ile aynı).
- Rozet zinciri (`pendingCounts`, `decideInitialMainView`, ikon rozeti) DOKUNULMADI;
  `random_games_test.dart` ilan listesinin sayaç yoluna girmediğini kilitler.
- **Yasal metin + tarih**: web `LegalContent.tsx` ve port `legal_modals.dart` İKİSİ de
  "Son güncelleme: **4 Ekim 2026**"; `legal_text_test.dart` artık yalnız tarihi değil
  üç cümleyi (Gizlilik §2, Koşullar §1, Koşullar §5) iki tarafta da arar.
  ⚠ #779 (taslak) aynı tarihi 12 Ekim'e çekiyor — birleşirken TEK tarih seçilmeli.
- "Tekrar Oyna" (§7) HÂLÂ açık; port da sunucunun Türkçe reddini gösterir.

Gerçek Supabase'e karşı hiçbir akış denenmedi (sahte uç + widget testi).

**§15 port ikizi (4 Ekim 2026) — YAZILDI:** şerit benim bekleyen ilanımı da kart gösterir
(`stripListings`/`myRandomToListing`/`visibleListings(listings, excludeIds)`/`StripListing`
→ `random_games.dart`; kart: `random_games_strip.dart`, "Bekliyor" + "İptal"/"Ayrıl" ≥32 dp,
zemin `kAccent` %5 / kenar %30 = web `border-accent/30 bg-accent/5`; eylem
`LiveGamesTab._handleLeaveRandom` — ikinci kopya yok). Testler: `random_games_test.dart`
(kurallar + web metin/sınıf paritesi), `random_games_ui_test.dart` (benim kart, yalnız-benim
şerit, İptal/Ayrıl, yinelenme yok). Cihaz maddesi: `mobile/docs/testing-arkadaslar-canli.md`.

## 14. Rastgele satırına tekrar dokunuş = GERİ AL (4 Ekim 2026, kullanıcı)

Kullanıcı: *"Rastgele seçildikten sonra tekrar üstüne basınca geri alsın. X3'de 3 kere
basınca."* Uygulanan okuma: her dokunuş bir boş koltuğu "?" yapar; **boş koltuk kalmayınca
ve seçimde "?" varsa bir sonraki dokunuş TÜM "?" koltuklarını geri alır** (2 kişide ikinci
dokunuş; 4 kişide ×3'ten sonraki dokunuş; arkadaşlar korunur). Dolu ve "?" yoksa: 2 kişide
dolu arkadaş koltuğu "?" ile DEĞİŞİR, 4 kişide etkisiz. Tek kaynak `addRandomSeat`
(`randomGames.ts` ↔ `random_games.dart`); tek bir "?" koltuğunu boşaltmak hâlâ koltuk kartına
dokunmakla. ⚠ "×3'de 3 kere" cümlesi iki biçimde okunabilir; yanlışsa değişen yer yalnızca bu
fonksiyon ve `verify-random-games` kontrolleri.

## 15. Şerit benim ilanımı da gösterir (4 Ekim 2026, kullanıcı)

Kullanıcı: *"Bu yanlış: şeritte tüm oyunlar, benimki dahil, görünmeli. Sadece bana kabul et
yerine bekliyor yazsın ki benim ilan ne oldu, gitti mi gitmedi mi kafa karıştırmasın. Bakınca
hemen geldiğini görsün. Ama iptal de edebilsin haliyle."* Gerekçe: ilan açınca şerit
boş/başkalarının ilanlarıyla kalıyor, "benimki yayında mı" belirsiz kalıyordu (§4'ün "kendi
ilanım şeritte YOK" kararını bu değiştirir).

- **Kaynak:** sunucunun `list_random_games`'i (başkaları) + `list_my_random_games`'ten (LiveGamesTab'ın
  zaten çektiği `myRandom`) BEKLEYEN ve `my_role` `creator`/`random` olanlar. Saf: `myWaitingRandomGames`,
  `myRandomToListing`, `stripListings` (`randomGames.ts`).
- **Sıra:** benimkiler ÖNCE (en yeni önce), sonra başkaları. Id ile tekilleştirme: `myRandom`da geçen
  her id başkaları listesinden düşer (benim kartım kazanır; arkadaş/aktif oyun da şeritte çıkmaz).
  `visibleListings` artık `creator_id`'ye bakıp kendi ilanımı ÇIKARMAZ.
- **Kart:** aynı en/boy. "Kabul" YOK; yerine durum satırı + altında küçük kırmızı eylem. ⚠ 12 Ekim 2026: durum satırı artık "N koltuk kaldı" (başkalarınınkiyle AYNI, §22); önceden soluk "Bekliyor" etiketiydi (düğme değil; 320 px'te etiket+eylem yan yana sığmadı, koltuk durumu noktalarda). Eylem:
  `creator` → "İptal" (`cancelRandomGame`), `random` → "Ayrıl" (`leaveRandomGame`); ≥32 px. Ayrışma: `border-accent/30 bg-accent/5`.
  Eylem mantığı/iletileri `LiveGamesTab.handleLeaveRandom`'dan (ikinci kopya yok).
- **Koltuk durumları** (`list_random_games` ile aynı anlam): açık→`open`, gerçek YZ→`ai`, kurucu (`created_by`)→`creator`,
  `invite_status` pending/declined→`invited`, diğer insan→`filled` (`filledSeatCount` ile tutarlı).
- Şerit yalnızca benim ilanım olsa bile görünür; "Rastgele Oyunlar · N" benimkini de sayar.
- **Bilinçli yinelenme:** "Devam Eden Oyunlar"daki "Bekliyor n/N" satırları (`RandomWaitingRow`) ŞİMDİLİK durur;
  aynı ilan iki yerde görünür. Kapı: `verify-random-games`.

## 16. Zaman aşımı: rastgele oyun NORMAL oyunla BİREBİR aynı (4 Ekim 2026, kullanıcı)

Önce *"süre dolunca oyun biter, 4 kişide de; arkadaşın da -2 alacak, takımın da"* denmişti;
`check_turn_timeout` buna göre değiştirildi (`20261004065336_random_timeout_ends_game`) ve ~25
dakika canlıda kaldı. Kullanıcı sonra *"takımla karıştırdım"* dedi ve kuralı netleştirdi:
**rastgele oyunlar zaman aşımında diğer Canlı oyunlarla BİREBİR aynıdır** — teslim yok, yalnızca
48 saat hamle yapmayan otomatik teslim sayılır ve **yalnızca o** -2 alır; 2 kişilikte oyun biter
(teslim olan -2, rakip +2); 4 kişilikte oyun DEVAM EDER. Değişiklik geri alındı
(`20261004070422_revert_random_timeout_ends_game`, canlıda doğrulandı: orijinal koşul, ACL aynı).
`check_turn_timeout` rastgele ilan için ÖZEL bir şey yapmaz; `listing` kolonuna hiç bakmaz.
⚠ "Ortağın/takımın da -2 alır" kuralı, kullanıcı Takım Ligi'ni kastetmiş olabilir: o tasarımda
(`team-league.md` §3 "Teslim / 48 sa zaman aşımı") şu an yazılı olan "teslim olanın köşesi doğal alana
döner, ortağın zinciri sürer" + "bir takımın TÜM üyeleri teslimse biter"dir; ortağın da -2 alması
yazılı DEĞİL — Takım Ligi koduna başlanırken kullanıcıya sorulacak.

## 17. Şerit kartları KARE (4 Ekim 2026, kullanıcı)

Önizlemede (iPad) kullanıcı: *"dikey kartlar mobil ekranda alttaki asıl devam eden oyunları görünmez yapabilir.
Dikey uzun yerine kare yapalım, 4 tane ama 4.sünün sadece 1/4'ü ya da bir kısmı gözüksün ki devamı olduğu belli olsun."*
Uygulama (web `RandomGamesStrip.tsx`): kart `aspect-square`, eni `min(7rem, (şerit − 24px) / 3.25)` (en az 84 px) →
3 tam kart + 4.'nün ~1/4'ü. İçerik tek sıkı düzende: [avatar 22 + ad] · [rozet + koltuk noktaları] · ["N koltuk kaldı" /
"Bekliyor"] · [Kabul / İptal-Ayrıl ≥32 px]. Ölçüldü (derlenmiş CSS, gerçek işaretleme): 390 px → 103×108, 4.
kartın 26 px'i görünür; 820 px → 112×112 (geniş ekranda daha çok kart sığar); 320 px → 84×118 (4 kişilik kartta rozet
ile noktalar sarar, bilinçli) ve 4. kartın ~12 px'i görünür. Yatay taşma yok. **Port ikizi:** Dart şerit kartı aynı
oranlarla (sabit `176 × ölçek` yükseklik ve `(genişlik−16)/3.4` KALKAR).
**Port YAZILDI (4 Ekim 2026, §13'e ek):** `randomCardWidth` = `clamp((şerit−24)/3.25, 84, 112)`; yükseklik
`randomCardHeight` = `max(en, 108 × yazı ölçeği)` (Flutter yatay listesi SONLU yükseklik ister; 108 = web'in 390 px'te
ölçülen içerik yüksekliği — 320/375/390/420 px ve yazı ölçeği 2,0'da taşma YOK, testle). Kart düzeni web ile aynı
(avatar 22 + ad · rozet + noktalar `Wrap` · mesaj ORTALI · Kabul/İptal ≥32). Gölge = `kRaisedShadows` (web `shadow-raised`);
gölge liste kırpmasına girmesin diye şeridin dikey dolgusu 8 px (`kRandomStripShadowPad`). "Rastgele oyun aç" bağlantısı
`trUpper` + 10 px SpaceMono + 1,5 aralık + accent + kalın, altı çizili DEĞİL (artık ekranda büyük harf: `RASTGELE OYUN AÇ`).

**Başlık bağlantısı ve etiketler (4 Ekim 2026, kullanıcı):** "Rastgele oyun aç" bağlantısı başlıkla AYNI boy ve yazı
(10 px mono, büyük harf, aralıklı), mavi + kalın, alt çizgisiz (Arkadaşlar penceresindeki "Tüm oyuncular →" ile aynı
desen). Kartlardaki durum mesajları ("Bekliyor", "N koltuk kaldı") ORTALI. Port ikizi aynı.

## 18. Rastgele kökenli AKTİF oyun işareti (4 Ekim 2026, kullanıcı) — web #804, port #805

Kullanıcı: *"devam eden oyunlarda diğerlerinden ayrışmıyor; takımdaki pembe gibi açık mavi ve rastgele tag'i ile
gösterelim."* Kural (`isRandomOriginGame`, web `randomGames.ts` ↔ Dart `random_games.dart`): `status == 'active'` ve
koltuklardan EN AZ BİRİ insan + `via == 'random'` (ilandan oturan HER koltuk `via:'random'` taşır; kurucunun kendisi
taşımaz — bu yüzden TÜM koltuklara bakılır; karma kadro → true; arkadaş daveti / yalnız YZ → false). Kart: zemin
`#EEF4FF`, solda 3 px accent çizgi, alt satırda "RASTGELE" etiketi SOLDA + kalan süre SAĞDA (süre yoksa etiket tek başına,
sola); etiket 8 px mono kalın büyük harf, accent yazı, beyaz zemin, accent %30 çerçeve, pill. **Kart yüksekliği ARTMAZ**
(etiket kalan-süre satırında; Flutter'da etiket satır yüksekliği 1,0 — 13/8 verince kart 4 px uzuyordu, testle yakalandı).
Port: `DevamEdenGovde(etiket:)` (Setup'ın YZ kartı vermez → etkilenmez) + `_GameRow`; zemin `kRandomOriginBg` tek sabit
`live_games_tab.dart`ta — `#EEF4FF` Tailwind ARBITRARY değer olduğundan `tokens.dart`a GİRMEZ (`color_tokens_test` ↔
`tailwind.config.js` eşitliği bozulmaz). Sol çizgi `Stack` + `Positioned` (`ShapeDecorationWithCssShadows` tek tip
kenarlık destekler). Kilitler: `random_games_test.dart` (kural + web sınıf paritesi), `random_games_ui_test.dart`.

## 19. Web ve mobil BİRLİKTE yayına çıkar (4 Ekim 2026, kullanıcı)

Kullanıcı: *"Yalnız web tarafını yayına alırız dedik ama bu mümkün değil sanırım. Çünkü web'de bunu yapanların mobilde
karşılığı olmayacak, bu durumda işe yaramaz."* Doğru: Rastgele Oyuncu iki taraflı bir PAZAR YERİ — ilanı yalnızca
özelliği olan istemciler görür/kabul eder. Web'de açılan ilanı mobil kullanıcı (çoğunluk) göremez/kabul edemez, ilan 7 gün
bekler, ilk izlenim "çalışmıyor" olur. Bu yüzden kök CLAUDE.md'deki *"Web+port birlikte değişiyorsa iki PR'a böl, web yarısı
hemen gider"* kuralı bu özellik için UYGULANMAZ: **#804 (web) ve #805 (port) AYNI GÜN merge edilir** (12 Ekim kesimi).
Merge öncesi web, Vercel önizlemesinde (canlı veritabanına bağlı) test edilir. Sunucu parçaları ZATEN canlıda ve
zararsız (kullanan istemci yok). ⚠ Kalan boşluk: mobil derleme TestFlight'a gitse bile kullanıcılar mağazadan
güncelleyene kadar eski sürümde kalır; o aralıkta web'de açılan ilanı mobil kullanıcılar göremez. Çözüm adayı olan sunucu
bayrağı (özellik yalnızca test hesaplarında açık, mağaza sürümü yayına çıkınca herkese açılır) KULLANICI KARARIYLA
YAPILMAYACAK (4 Ekim: *"Bence gerek yok. 12 Ekim'de birlikte yayına alırız. Daha 1 hafta var. Bu arada testlerimizi yapabiliriz."*);
kabul edilen bedel: mağaza güncellemesi gelene kadar web'de açılan ilanlar mobil kullanıcılara görünmez.

## 20. #45-A tasarım notu — yabancıyla biten oyunda "Tekrar Oyna" (11 Ekim 2026, 19 Ekim / 1.1.4 treni)

**Durum: TASARIM, kod yok. Karar kullanıcıda (aşağıda iki soru).** Önce bugünkü davranışı yanlış okumamak için üç doğrulanmış gerçek:

1. **Sunucu kısıtı (okundu, `20261004193412_invite_block_and_pair_limit.sql`):** `create_online_game` her insan koltuğunda `friend_requests` ile arkadaşlık arıyor (*"Yalnızca arkadaşlarını davet edebilirsin."*), YZ yalnız **4 kişilik oyunun son koltuğunda** olabiliyor (*"Yapay Zeka yalnızca 4 kişilik oyunun son koltuğunda olabilir."*) → bir kadroda **en çok 1 YZ**, 2 kişilikte hiç yok.
2. **Bugünkü gözlem (11 Ekim, elle test, §"Rövanş gözlemi"):** yabancıyla biten oyunda düğme GÖRÜNÜYOR ve çıkmaza sokmuyor, arkadaşlık daveti akışına yönlendiriyor; karşılıklı bekleyen istek = otomatik arkadaşlık. Yani bu bir hata değil; A'nın "düğmeyi gizle" kararı o çalışan yolu KALDIRIR.
3. **İki çağıran, iki veri kaynağı:** `OnlineGameScreen.tsx` kadroyu `list_my_online_games`ten alıyor (`relation` alanı VAR), `GameHistoryModal.tsx` ise `fetchFinishedGameSlots`tan ham `online_games.slots` okuyor (isim de `relation` da YOK). Süzgeç ikisinde de aynı olmalı → kural `rematchSlots.ts`e girer, geçmişte arkadaş listesi ayrıca verilmeli.

**Kural önerisi (saf fonksiyon, `rematchSlots.ts` ↔ `rematch_slots.dart`):** `rematchAvailability(slots, myUserId, friendIds)` üç sonuç döner:
- `full` — rakip insanların HEPSİ arkadaş → bugünkü gibi aynen kurulur.
- `withAi` — 4 kişilik, `yabancı + mevcut YZ ≤ 1` → tek yabancının yerine son koltuğa YZ konur (onay metni *"X yerine 4. koltuk Yapay Zeka olacak"*).
- `blocked` — 2 kişilikte yabancı, ya da 4 kişilikte `yabancı + YZ ≥ 2` (ikinci YZ sunucuda reddedilir) → düğme gizli, oyun sonu arkadaş önerisi (zaten var) yolu açar.

**Açık sorular (kullanıcı):**
- **S1 — KAPANDI (13 Ekim 2026, kullanıcı):** düğme GİZLENMEZ; engel yoksa bugünkü "arkadaşlığa yönlendir" akışı KALIR, **engel varsa** ayrı kural — aşağıda "Engelli rakip kuralı". (Bu notta `blocked` = "sunucu reddeder" demekti, gerçek engel DEĞİL; karışmasın diye aşağıda `engel` kelimesi yalnız gerçek engel için.)
- **S2 — KAPANDI (13 Ekim 2026, kullanıcı; kod YAZILMADI):** yabancı yerine YZ konmaz; **yabancı koltukları rastgele (açık) koltuğa döner, arkadaşlar davetli kalır, YZ yalnızca eski oyunda zaten varsa son koltukta** — aşağıda "Yabancılı rövanş kuralı".

**Etki analizi (derleyicinin göremeyeceği):** web `OnlineGameScreen.tsx` + `GameHistoryModal.tsx` · port `online_game_screen.dart` + geçmiş ikizi · `rematch_slots.dart` · `npm run verify-rematch-slots` (yeni vakalar: 2 kişi yabancı, 4 kişi 1 yabancı, 4 kişi 1 yabancı + 1 YZ, 2 yabancı) ve `rematch_slots_test.dart` AYNI vakalarla · `TESTING.md` + `mobile/TESTING.md` (iki gerçek hesap) · ROADMAP "Sıradaki sürüme binecekler". Sunucuya DOKUNMAZ.

**Boyut:** küçük (yarım gün). Web hemen yayınlanabilir, port taslak PR olarak 19 Ekim kesimine biner (web+port iki PR'a bölünür).

**Engelli rakip kuralı (13 Ekim 2026, kullanıcı kararı — web YAZILDI, port taslak PR'da):**
kullanıcı: *"Kişi engellediği kişi ile neden arkadaş olsun ki? Engelle normalde arkadaşlık tekliflerini de engellemiyor mu?
Doğal akış nasılsa öyle olmalı"*, sonra: *"sadece engelleyen taraf da tekrar oynaya basabilsin ancak ona xyz kullanıcısını
engellediğiniz için önce engeli kaldırmanız lazım mesajı ile engel ayarlarını getirebiliriz."*

- **Engelleyen taraf:** "Tekrar Oyna" AÇIK; basınca kadrodaki insan rakiplerden biri `list_blocked_users` birleşiminde
  (engel + sohbet engeli + açık şikayet) varsa oyun KURULMAZ, pencere *"<ad> kullanıcısını engellediğiniz için önce engeli
  kaldırmanız gerekiyor."* der (çoğulda "A, B ve C kullanıcılarını") + **Engel Ayarları** (`BlockedUsersModal`) + Vazgeç.
  Engel kaldırılıp modal kapanınca (`changed`) rövanş **kendiliğinden devam eder** (liste yeniden okunur; hâlâ engelli biri
  varsa yine bu pencereye döner). 4 kişilikte tek engelli bile TÜM kadroyu durdurur (kadro sessizce değişmez).
- **Engellenen taraf DEĞİŞMEDİ:** düğme açık, sunucunun *"<ad> kullanıcısı sizi engelledi."* mesajı çıkar (4 Ekim kararı).
  Düğmeyi o taraf için devre dışı bırakmak hem sunucuya yeni sorgu gerektirir hem "beni engelledi" bilgisini sızdırır.
- **Sunucu DEĞİŞMEDİ:** `_assert_invite_allowed` yalnızca "karşı taraf beni engelledi mi" bakıyor, engelleyen kendi
  engellediğine davet atabiliyor (4 Ekim kararı); kural bilinçli olarak İSTEMCİDE, çünkü amaç kullanıcının kendi engelini
  hatırlatmak.
- **Engel listesi okunamazsa akış ENGELLENMEZ** (`fetchRematchBlockedNames` boş döner): bu bir kolaylık denetimi, güvenlik
  kapısı değil; ağ hatasında rövanşı kapatmak kullanıcıyı çıkmaza sokardı.
- **Kod:** saf kural `rematchBlockedOpponents` + `rematchBlockedMessage` (`src/utils/rematchSlots.ts`), iki çağıran
  `OnlineGameScreen.tsx` + `GameHistoryModal.tsx` (`fetchRematchBlockedNames`, `lib/api.ts`). ⚠ Rövanş penceresi `z-[200]`,
  `Modal` `z-[150]`: Engel Ayarları açıkken rövanş penceresi GİZLENİR (yoksa ayarlar arkada kalır). Kapı:
  `npm run verify-rematch-slots` (9 yeni vaka). Port ikizi: `rematch_slots.dart` + iki yüzey + `rematch_slots_test.dart`
  AYNI vakalarla (19 Ekim treni, taslak PR).

**Yabancılı rövanş kuralı (S2, 13 Ekim 2026, kullanıcı kararı — WEB YAZILDI, port taslak PR'da henüz YOK):** kullanıcı: *"mevcut 4 kişilik oyunda olduğu gibi
4. koltuk YZ olsun ama rastgele ve arkadaş eklenebilsin."* Sunucu bunu ZATEN destekliyor: `create_random_game(p_player_count,
p_slots)` arkadaş (insan) + açık koltuk + 4 kişilikte SON koltukta YZ karışımını kabul ediyor, ilk koltuk çağıran, en az bir açık
koltuk şart. Yeni sunucu işi YOK (migration yok).

- **Kural (saf fonksiyon, web `rematchSlots.ts` ↔ Dart ikizi, vakalar iki tarafta aynı):** rakip insanlar arkadaş listesine göre
  ikiye ayrılır. Hepsi arkadaşsa (ya da arkadaş listesi OKUNAMADIYSA) bugünkü akış (`create_online_game`, aynı kadro). Arkadaş
  olmayan varsa: `create_random_game` ile `[ben, arkadaşlar(davet)…, açık × yabancı sayısı, YZ × eski kadrodaki YZ sayısı]`;
  YZ SON koltukta (sunucu kısıtı). Örnekler: `ben+F+S1+S2` → `ben,F,açık,açık`; `ben+F+S+YZ` → `ben,F,açık,YZ`; 2 kişilik
  `ben+S` → `ben,açık`.
- **Yabancı yerine YZ KONMAZ** (S2'nin ilk önerisi elendi: sessiz kadro değişikliği). YZ kendiliğinden eklenmez.
- **Pencere metni açık olmalı:** "<arkadaş adları> davet edilecek, <N> koltuk için rastgele oyuncu aranacak." (arkadaş adları
  arkadaş listesinden gelir; geçmişteki kadro ham `slots` isim taşımaz). 2 kişilikte: "<ad> yerine rastgele bir rakip aranacak."
- ⚠ **`create_random_game` saf rastgele kadroda (arkadaş YOK, YZ YOK) var olan bir ilana KATILABİLİR** (`joined`): `ben+S` →
  `ben,açık` sonucu yeni ilan değil "bir ilana katıldın" olabilir; sonuç metni iki dalı da ayırmalı (`LiveGameCreateForm`un
  sonuç işleyişi emsal).
- **S1 ile etkileşimi (karar: S1 AYNEN KALIR, kullanıcı önerimi onayladı):** engellediğim bir yabancı artık "açık koltuk" olurdu
  (`_random_blocked` eşleşmede onu zaten dışlıyor) ama S1 kadrodaki engelli herkes için "önce engeli kaldırın" diyor; engel
  kontrolü onaydan SONRA, plandan bağımsız çalışır. ⚠ Tuhaf bir sonuç: onay metni "yerine rastgele oyuncu aranacak" dedikten
  sonra engelli yabancı için "önce engeli kaldırın" çıkabilir. Alternatif (engelli yabancıyı sessizce açık koltuğa çevirmek)
  S1'in sözüyle çeliştiği için YAPILMADI; kullanıcı şikâyet ederse yeniden bakılır.
- **Etki analizi:** web `OnlineGameScreen.tsx` + `GameHistoryModal.tsx` (ikisi `fetchFriends` + yeni plan), `api.ts`, `rematchSlots.ts`,
  `verify-rematch-slots` (yeni vakalar); port `rematch_slots.dart` + iki yüzey + testler; `TESTING.md` + `mobile/TESTING.md`
  (iki hesap, bir yabancı). Boyut: orta. Web hemen, port 19 Ekim treni.
- **Uygulama (web, 13 Ekim 2026):** saf kural `buildRematchPlan` + `rematchConfirmText` + `rematchSentNotice`
  (`src/utils/rematchSlots.ts`), arkadaş kaynağı `fetchRematchFriends` (`lib/api.ts`). ⚠ `fetchFriends` hatada SESSİZCE boş
  liste döndürdüğünden kullanılmadı: boş liste "hiç arkadaşım yok" demek, herkesi yabancı yapıp rastgele ilan açtırırdı;
  yeni fonksiyon hatada `null` döner ve `null` bugünkü akışa (`create_online_game`) düşer. Onay penceresi açılırken önce
  "Kadro kontrol ediliyor…" fazı vardır (arkadaş listesi okunur, plan kurulur); metin kimin davet edileceğini ÖNCEDEN
  söyler. 'friends' planının cümlesi bugünküyle BİREBİR aynı. Sonuç metni `createdNotice` (`randomGames.ts`) üzerinden:
  yeni ilan → "İlanın yayında" (+ arkadaş varsa "<ad> davet edildi."), var olan ilana katılma → "Oyuna katıldın".
  "Vazgeç" araya girerse gecikmeli gelen liste pencereyi YENİDEN açmaz. Kapı: `verify-rematch-slots` (S2 için 19 yeni vaka).


## 21. `?rastgele=1` bağlantısı — hatırlatma e-postasının düğmesi (13 Ekim 2026, kullanıcı kararı)

*"Düğme direkt linkle rastgele oyun aç butonunu çalıştırsın."* Hiç oyun bitirmemiş, pazarlama izni veren 28 üyeye
tek seferlik hatırlatma e-postası gidiyor; düğme `kelimeki.com/?rastgele=1`e gider ve şeritteki "Rastgele oyun aç"ın
AYNI eylemini yapar: Canlı sekmesi açılır, kurulum formu Rastgele Oyuncu SEÇİLİ gelir.

- **Üç halka:** (1) `<head>` kapı script'i (`scripts/landing-plugin.js`, madde 2b) parametreyi görünce karşılama katmanını
  ATLAR — oturumu olmayan yeni cihazda da; (2) `App.tsx` parametreyi okur, URL'den temizler (`ref` gibi ötekiler KALIR,
  first-touch etiketi bozulmaz), `setMainView('live')` + `requestRandomGameOpen()`; (3) `LiveGamesTab` isteği YALNIZCA oturum
  varken tüketir (`user?.id`), formu `startRandom` + `creating` ile açar. Girişsiz gelen kişi giriş yapınca formu görür.
- **Kuyruk ayrı** (`utils/liveGameRequest.ts` → `RANDOM_OPEN_EVENT`): arkadaş isteğinin kuyruğu bir `friendId` ister.
- **Yalnızca web.** Mobilde karşılığı YOK; e-postadaki bağlantı tarayıcıda açılır.
- **Ölçüm:** alıcılar `?ref=` ile ölçülemez — etiket FIRST-TOUCH ve bu üyelerin cihazında zaten bir etiket (ya da hiçbiri) var.
  Sonuç alıcı kimlikleriyle okunur: o üyelerin `online_games` içinde `listing='random'` kurucu olması + oyun bitirmesi.
- **Sınır:** gerçek oturumla uçtan uca denenmedi; kapı + parametre temizliği Chromium'da denendi. Kontrol:
  `docs/testing-rastgele.md` → "`?rastgele=1` bağlantısı".
- **GÖNDERİLDİ — 15 Ekim 2026, 20:19 TSİ (kullanıcı, Supabase Dashboard → Edge Functions → Test):** 25 üye, `attempted 25 · sent 25 · skipped 0` (13 Ekim'deki 28'den 3 kişi, bu arada oyun bitirdiği/izni değiştirdiği için eksildi; fonksiyon her alıcıyı gönderimde yeniden doğruluyor). Konu: *Kelimeki'de ilk oyununu açmaya ne dersin?* — gövde "sen" hitabıyla, kapanış "İyi oyunlar, Kelimeki Destek", düğme `?rastgele=1`. Kaynak `supabase/functions/send-random-reminder/index.ts` (anahtar yer tutucu); canlı kopya 410 taslağıyla değiştirildi (sürüm 8). **Dersler:** (1) ajan ortamından Supabase fonksiyon adresine ÇIKIŞ YOK ve `pg_net` kurulu değil → fonksiyon çağrısını kullanıcı Dashboard'daki Test panelinden yapar; (2) fonksiyon kime gönderdiğini KAYDETMEZ — iki kez basılırsa ikinci mail gider; (3) sonuç ölçümü alıcı kimlikleriyle: bu 25 üyenin `online_games` içinde `listing='random'` kurucu olması + oyun bitirmesi (§21 ölçüm maddesi).

- **TAKİP ÖLÇÜMÜ (kullanıcı kararı, 15 Ekim 2026: *"bu 25 kişinin nasıl tepki verdiğine, emaile tıklayıp gelip oyun bitirip bitirmediklerine bakalım"*) — ilk bakış 22 Ekim (1 hafta), kontrol 17-18 Ekim'de ön okuma.** Kohort KAYDI (alıcı kimlikleri, gönderim 15 Ekim 2026 17:19 UTC = 20:19 TSİ; uygunluk kuralı sonradan değiştiği için bu liste başka yoldan yeniden ÜRETİLEMEZ):
  `7f91b487 d1543d74 d521fd94 d3cf0976 c248a414 bec566c5 8292852c b63171b2 bdd442ed f47353b2 f5421dcb 385ff628 e94c4049 d9077570 9acd3924 bcbabae1 d7c0b574 20e99e5e 2de89f6a ea6e722d 007cc19a f9aa3aaa 91f1b2e8 976ee44a b7662ec7` (her biri `…-xxxx-xxxx-xxxx-xxxxxxxxxxxx`: tam UUID'ler Supabase'te `profiles.id`'den `id::text like '<önek>%'` ile bulunur).
  **Ölçülecekler:** (a) e-postadan geldi mi: `web_sessions` içinde gönderimden sonra bu üyelerin oturumu + `?rastgele=1` ile açılış (`ref` etiketi first-touch olduğundan DOLAYLI; üyenin Canlı sekmesini açması + `create_random_game` çağrısı daha güvenilir); (b) `online_games` → `listing='random'`, kurucu bu üye, `created_at > '2026-10-15 17:19+00'`; (c) bu üyenin `games` satırı (oyun BİTİRDİ mi: gönderimden önce 0 idi, `created_at >` damgası); (d) ikinci oyuna geçti mi. **Brevo tarafı** (açıldı/tıklandı sayıları) kullanıcıdan ekran görüntüsüyle: Brevo → Transactional → Logs, konu *"Kelimeki'de ilk oyununu açmaya ne dersin?"*, 15 Ekim 20:19-20:21 TSİ. **Karşılaştırma tabanı:** aynı dönemde bu e-postayı ALMAYAN ama hiç oyun bitirmemiş üyeler (pazarlama izni vermeyenler dahil) — yoksa organik dönüşle e-postanın etkisi ayrılamaz.

## 22. Şerit HEP görünür + tek seferlik tanıtım balonu (12 Ekim 2026, kullanıcı)

Veri (12 Ekim akşamı): özellik yayında 1,5 gün; 32 ilanın 15'i eşleşmiş, eşleşmelerin 13'ünde kurucunun kendi hesabı var,
yabancı iki kişinin birbiriyle eşleştiği oyun YOK. Kullanıcı: *"Çoğu insan bilmiyor … Rastgele oyun yoksa kutu çıkmıyor.
Halbuki hep çıksa, üzerinde "Bekleyen oyun yok. Hemen aç." … Bir de balon çıkartacaksak, koyacak bir yer olmalı."* İki
karar, birbirini çözer: şerit hep görünürse balonun çapası da hep vardır.

- **Boş durum (`randomStripMode`, web `randomGames.ts` ↔ Dart `random_games.dart`):** `cards` (≥1 kart) · `empty`
  (sunucu BAŞARIYLA boş dedi) · `hidden` (ilk çekim sürüyor / ağ hatası). ⚠ `hidden` şart: ağ hatasında "Bekleyen oyun yok"
  demek yalan olurdu (bugünkü kod hatada eldeki listeyi koruyor — `rows !== null`). Boşken tek satır (kare kart DEĞİL —
  alttaki Devam Eden Oyunlar'ı itmesin, §17), tamamı düğme, "Hemen aç." başlıktaki "Rastgele oyun aç" ile AYNI eylem
  (`onOpenCreate`); aynı eylem iki kez görünmesin diye boşken başlık bağlantısı gizli.
- **Balon:** metin kullanıcının üç cümlesi (`RANDOM_HINT_TEXT`) — ⚠ "Rastgele" yazımıyla (kullanıcı mesajında "rasgele"
  geçti; ürünün her yerinde "Rastgele"). BİR kez (`kelimeki:seen-random-hint`, gösterim kararında işaretlenir, "denedi" şartı
  YOK), 7 sn'de kendiliğinden kapanır (`RANDOM_HINT_MS`; genel balon süresi 4 sn üç cümleye yetmez; kalıcı balon oyuncuyu
  bezdirir — 16 Eylül zoom vakası). `HintBubble` şerit BAŞLIĞINA çapalı, **üstte** (`yon: 'ust'`): aşağıda açılınca
  anlattığı şeyin kendisini (boş satır/kartlar) örtüyordu — önizlemede görüldü, düzeltildi. Gösterim kararı ile kapanış ayrı
  effect (mod boş → kartlar değişince sayaç sıfırlanmasın).
- **Ölçüm:** yeni telemetri YOK; başarı ölçütü `online_games` → `listing='random'` ilanlarının günlük sayısı ve FARKLI
  kurucu sayısı (taban: 11 Ekim 22, 12 Ekim 6 ilan; çoğu kurucunun/test hesaplarının). Sorgu `docs/testing-rastgele.md` → "Boş şerit + tanıtım balonu".
- **Kapı:** `verify-random-games` ("Boş şerit + balon" + koltuk sayısı); mobil `random_games_test.dart` (saf kurallar + web parite) ve `random_games_ui_test.dart` (boş satır, balon, karma kadro). Port: Parça 242, `ui/live/random_games_strip.dart` (`RandomStripMode`, `HintAnchor`), `FlagsStore.seenRandomHint`.
- **"N koltuk kaldı" HER YERDE (12 Ekim 2026, kullanıcı: *"kartlarda bekliyor yerine x koltuk kaldı yazması daha etkili"*, sonra
  *"her yerde x koltuk kaldı yazsın"*):** şerit kartında benim ilanım da başkalarınınki gibi "N koltuk kaldı" der; Devam
  Edenler'deki "Bekliyor n/N" satırının etiketi de "N koltuk kaldı" oldu (alt satırlar — "Rastgele oyuncu bekleniyor" /
  "Arkadaş yanıtı bekleniyor" / "Oyun başlıyor" — aynen kalır).
  **Sayı neden `open_seats` değil, `unfilledSeatCount` (açık + yanıtı beklenen/reddeden davetli):** saf rastgele ilanda son
  açık koltuk dolunca oyun HEMEN `active` olur ve ilan şeritten kalkar — "0 koltuk" hiç görünmez. Ama KARMA kadroda
  (arkadaş + rastgele koltuk) sunucu oyunu yalnızca açık koltuk 0 **ve** bekleyen davet 0 olunca başlatır
  (`_random_take_seat`): rastgele koltuğu biri kapsa da arkadaş yanıtlamadıysa oyun `pending` kalır, açık koltuk 0'dır —
  "0 koltuk kaldı" yanlış okunurdu. Dolmamış koltuk sayısı bekleyen oyunda ≥1 olur ve eski "n/N"deki N − dolu ile AYNI.
  Başkasının ilanında sayı `open_seats` kalır (kabul edebileceğim koltuklar; o liste yalnızca açık koltuklu ilanları verir).
  Saf kurallar: web `randomGames.ts` (`unfilledSeatCount`, `cardSeatsLeft`) ↔ Dart `random_games.dart`.
  Kartın "benim ilanım" ayrışması değişmedi: accent tonlu zemin + kırmızı "İptal"/"Ayrıl".
  ⚠ Mobil `random_games_test.dart`ın web kaynağında aradığı `>Bekliyor<` kalıbı bu yüzden o testte `cardSeatsLeft(`e
  çevrildi (web PR'ında; mobil derlemeyi tetikler, port PR'ıyla AYNI GÜN gider).

## 23. Şerit kartında mini tahta (30 Aralık 2026, kullanıcı)

"2/4 kişi" rozeti ve yan yana koltuk noktaları KALKTI; yerine köşelerinde koltukları gösteren mini tahta (36 px) ve
sağında ortalı kalan koltuk sayısı ("1 / koltuk kaldı"). Koltuk `i` oyunda oturacağı köşede (`cornersFor`) ve o
oyuncunun renginde (`PLAYER_COLORS`): dolu = dolu nokta, boş = **ince** halka (mockup turunda "1 · ince halka" seçildi;
"ince ve küçük" elendi, dolu/boş ayrımı zorlaşıyordu). Kart boyu korundu: ölçüm (gerçek bileşen, Chromium) 390 px →
103×107,5 (önce 107,8) · 320 px → 84×107,5 (önce 117,8). **Port ikizi henüz YOK** (sürüm treni, taslak PR).

**Aynı gün, buton turu (kullanıcı):** Kabul 32 → **26 px** (§ başındaki "≥32 px" kuralının yerini alır; 28 px önerisi
elendi). Kendi kartındaki "İptal"/"Ayrıl" altı çizili kırmızı yazı yerine **kırmızı dolu buton**, Kabul ile aynı boy. Kart
boyu korundu (`min-h-[108px]`, tahta satırı dikeyde ortalı); ölçüm 320 ve 390 px'te 108. Devam Edenler'deki "Ayrıl" /
"İlanı iptal et" satır bağlantısı DEĞİŞMEDİ. Portta hâlâ 32 px + yazı bağlantısı.

**Aynı gün, etiketler (kullanıcı):** "Kabul" → **"Katıl"**, "Ayrıl" → **"Vazgeç"** (kart + Devam Edenler satırı). Kurucunun
"İptal" / "İlanı iptal et"i aynı. ⚠ Port parite testi (`random_games_test.dart`) etiketi web kaynağından okuyor: port
güncellenmeden bu değişiklik `main`'e giremez (web CI düşer).

**31 Aralık 2026 (kullanıcı): "Vazgeç" geri alındı → "Ayrıl"** (kart + Devam Edenler satırı; bildirim "Ayrıldın. Koltuk
yeniden açıldı."). "Katıl" / "Katıldın." duruyor. Gerekçe: "Vazgeç" pencerelerde "işlemi yapma" demek; oyundan çıkmak ayrı kelime.

**Port ikizi YAZILDI** (Parça 283, taslak PR, 1.2.2 treni): yukarıdaki "portta henüz yok" notları o PR merge olunca kapanır.

**Saha doğrulaması (30 Aralık 2026, kullanıcı):** canlı web'de (#1157) 2 ve 4 kişilik ilan açılıp yeni kart doğrulandı.

## 24. "Rastgele oyun aç" turuncu (30 Aralık 2026, kullanıcı)

Şeritteki iki bağlantı (başlığın sağı + boş durum satırı) mavi (`text-accent`) yerine turuncu (`text-orange`): "Yeni Oyun
Başlat" düğmesiyle aynı renk, ikisi de oyun açar. "Kabul" butonları mavi kaldı. **Port ikizi YAZILDI** (#1158, 1.2.2 treni; iki bağlantı `kOrange`). Web stilini arayan `random_games_test.dart` satırı web ile birlikte güncellendi;
mobil derleme tetiklenmesin diye merge `[skip ci]` ile yapıldı (kullanıcı onayı).

## 25. 2↔4 geçişinde "?" koltukları korunur (30 Aralık 2026, kullanıcı)

"Rastgele oyun aç"tan (ve `?rastgele=1`den) gelen formda 2↔4 geçişi koltukları boşaltmaz: tüm rakip
koltukları "?" olur (4 kişide 3 × "?", YZ yok). "Yeni Oyun Başlat"tan gelen formda 2 de 4 de BOŞ gelir.
Web önce gider; port ikizi 1.2.2 treninde.

"← Geri" (aynı gün, kullanıcı): kurulum formu açıkken Arkadaşınla listesine döner, ana sayfaya değil
(`LiveGamesTab.backRef`).

Kurulum formunun "Vazgeç"i (aynı gün, kullanıcı: "sönük kalıyor"): beyaz zemin, 2 px koyu (`text`) çerçeve.
Kırmızı ve koyu gri dolgu elendi.

Yapay Zekaya Karşı kurulum formu da aynı (aynı gün, kullanıcı): aynı Vazgeç görünümü, "← Geri" = Vazgeç.
Butonlar Canlı formla aynı oranda: Oyunu Başlat / Vazgeç = 3:2 (aynı gün, kullanıcı).
