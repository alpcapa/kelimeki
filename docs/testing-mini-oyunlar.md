# Elle Test — mini oyunlar (web): Hamle Avı · Kelime Avı · Harf Ağı

> `TESTING.md`'den 18 Aralık 2026'da BİREBİR taşındı (boyut bütçesi). Başlıklar ve numaralar korundu; `TESTING.md`'de her birinin yerinde işaretçi satır var. Mobil karşılığı: `mobile/docs/testing-mini-oyunlar.md`.

## 9. Hamle Avı (3 Kasım 2026, ROADMAP #48 — web yarısı)

> Mobil port ikizi (Parça 256) cihaz kontrolleri: `mobile/TESTING.md` §35.

Otomatik kapsam: `npm run verify-hamle-avi` (mantık + banka tazeliği + **görüldü ≠ çözüldü: çözülmemişler geri gelir, "Hepsini çözdün" yalnızca hepsi ÇÖZÜLÜNCE**). Aşağısı elle:

- [ ] Setup (her görünümde: misafir formu, girişli liste, misafirin devam eden oyunu, Arkadaşınla sekmesi): en üstte geniş "Hamle Avı" satırı (🎯, "3 dk · en iyi hamleyi bul"; "YENİ" balonu YOK — 16 Ara 2026'da kaldırıldı) + "Ya da bir oyun kur" ayırıcısı; Zorluk seçicisinin yanında DEĞİL.
- [ ] "Bir daha gösterme" işaretliyken Hamle Avı'na girince oyun KENDİLİĞİNDEN başlamaz: tek cümle + Vazgeç/Başla kutusu çıkar, süre 3:00'da durur (7 Ara 2026).
- [ ] Süre bitince doğru hamle tahtada SİLİK taşlarla görünür (sonuç penceresinin arkasında ve Kapat'tan sonra), dokunuşlar hücreye geçer, raf bozulmaz.
- [ ] Hamle Avı satırında "YENİ" balonu YOK (16 Ara 2026'da kaldırıldı); Kelime Avı satırındaki durur.
- [ ] İlk giriş: pozisyon tahtanın ÜSTÜNDE tanıtım balonu, süre 3:00'da DURUR; "Başla" ile sayım başlar. "Bir daha gösterme" işaretliyse sonraki girişte balon çıkmaz.
- [ ] Doğru (en yüksek net puanlı) hamle → "Tebrikler", Seri +1; daha düşük geçerli hamle → "N puan aldın — daha iyisi var", pozisyon sıfırlanır, süre SÜRER.
- [ ] Süre bitince "Üzgünüz — en yüksek hamle puanı X (kelime) idi", seri 0, rekor korunur. Son 30 sn geri sayım kırmızı. "Kapat" → doğru hamle TAHTADA taslak taşlarla yerleşik görünür (mesaj: "Doğru hamle: KELİME — N puan"), üstte ÇIK'ın yanında SONRAKİ; tahta kilitli (Oyna/Geri Al pasif).
- [ ] Seri > 0 iken ÇIK → "Serin sıfırlanır" uyarısı.
- [ ] Deneme kelimesi GEÇERSİZSE mesaj şeridi nedeni yazar (kırmızı; ör. "Kelime mevcut harflere bağlanmalı."), GEÇERLİYSE "Oyna tuşuyla kelimeyi onayla." (yeşil).
- [ ] Üye: rekor ve görülenler başka cihazda/tarayıcıda da gelir (`hamle_avi_stats`); çevrimdışı oynayıp bağlanınca eşitlenir; aynı bulmaca ikinci kez ÇIKMAZ. Misafir: yalnızca cihazda. (Bayrak `HAMLE_AVI_SERVER_ENABLED = true`; Gizlilik metni 1.1.6'da.)
- [ ] Tahtadaki oynanmış kelimeye dokununca anlam penceresi açılır; oyun sırasında taslak taş varken AÇILMAZ. Süre bitip "Kapat"tan sonra doğru hamlenin kelimesine (ve eski kelimelere) dokununca anlam açılır, modal kendiliğinden kapanmaz.
- [ ] Ölçüm: her bulmaca için TEK anonim olay (bulundu/süre bitti/çıktı) `hamle_avi_events`e düşer (devtools → Network; yalnızca kelimeki.com `source='prod'` sayılır, preview 'preview'); admin kartı için bkz. `docs/testing-admin.md` §9.17.
- [ ] Uçak modu: banka bir kez indiyse oynanır; ilk açılışta çevrimdışıysa "Bulmacalar yüklenemedi" mesajı çıkar (banka parçasının SW önbelleğine girdiği ayrıca doğrulanmalı).

## 12. Hamle Avı çözülen bulmaca sayacı (27 Kasım 2026, ROADMAP #51 ön adımı — 1.1.8 taslak PR)

> Mobil port ikizi: `mobile/TESTING.md` §39. Sunucu migration'ı CANLI (`20261127094405`).

- [ ] Girişli hesapla Hamle Avı: 2 bulmacayı çöz, 1'ini kaçır → `select cardinality(solved_ids), cardinality(seen_ids) from hamle_avi_stats where user_id = …` = `2` / `3`.
- [ ] Aynı bulmaca ikinci kez "bulundu" sayılmaz (sayfayı yenile, devtools → Network `hamle_avi_report` gövdesinde `p_solved_ids` tekrarsız).
- [ ] Misafir çöz → giriş yap: cihazdaki çözülenler sunucuya birleşir.
- [ ] `/gizlilik/` sayfası ve uygulama içi Gizlilik penceresi §2: "çözdüğünüz bulmaca sayısı" cümlesi, tarih 27 Kasım 2026.
- [ ] Eski önbellekli sayfa (1.1.7-öncesi JS) Hamle Avı'nı hâlâ açabilir, rekor kaydı çalışır (eski 2 argümanlı RPC imzası).

## 13. Kelime Avı sonuç ölçümü — web (15 Aralık 2026, ROADMAP #56, 1.2.0 treni)

Sunucu canlı (`20261215085634_kelime_avi_events.sql`); istemci + Gizlilik §6 (12) mobil porta bağlı olduğundan kesim gününde birlikte yayınlanır. Kontrol: `select result, guesses, seconds, streak_before, source, platform from kelime_avi_events order by created_at desc limit 20;`

- [ ] kelimeki.com'da bir kelimeyi bul → `found` (guesses = hamle, `streak_before` = önceki seri, `source = 'prod'`, `platform = 'web'`).
- [ ] 6 yanlış / süre bitişi → `missed`; süre bitişinde `seconds` 300.
- [ ] Pas → `pass`; sonraki sonuç AYRI satır, pas bulma oranına girmez.
- [ ] ÇIK: serisizken onaysız `left`; seri varken onayla `left`, DEVAM satır doğurmaz; tanıtımdan Vazgeç satır YOK.
- [ ] Bir tur = en fazla BİR satır (bulduktan sonra çıkış ikinci satır doğurmaz).
- [ ] Preview adresinde `source = 'preview'`; admin kartı saymaz.
- [ ] `/gizlilik/` ve uygulama içi Gizlilik: "on iki durumda", (12) maddesi, "Son güncelleme: 15 Aralık 2026".
- [ ] Admin → Büyüme → **Oyun**: Hamle Avı ve Kelime Avı kartları (bkz. `docs/testing-admin.md` §9.17/§9.18).

## Harf Ağı (15 Aralık 2026, ROADMAP #57 — web)

Otomatik kapsam: `npm run verify-harf-agi` (kurallar, çözücü, üretici) + `smoke.spec.ts` "Harf Ağı"
(açılış → boy → sürükleyerek kelime → tekrar → BİTİR → sonuç → anlam → rekor). Aşağıdakiler cihazda elle:

- [ ] **Dokunmatik sürükleme (iPhone + Android):** çapraz kayarken yandaki taş yakalanmıyor; bir önceki taşa
      geri dönünce son harf çıkıyor; sürüklerken sayfa kaymıyor, tahtada çift dokunuş yakınlaştırmıyor.
- [ ] Hızlı sürüklemede harf atlanmıyor (parmak bir taşın merkez dairesine hiç girmeden geçerse o taş SAYILMAZ —
      bu bilinçli; çok sık oluyorsa isabet dairesi (`cellAt`, %72) genişletilecek).
- [ ] 320 px genişlikte 5×5 tahta + kelime kutusu sığıyor; yatay telefonda / iPad'de tahta ekrandan taşmıyor.
- [ ] Kelime kutusu (2 Oca 2027, web) harf sayısına göre gruplu, uzun üstte; oyunda satır ancak o uzunlukta ilk
      kelime bulununca çıkıyor, adet yazmıyor; sığmayan kelimeler alt satıra iniyor; kutu dolunca içinde kayıyor
      ve yeni kelime (satırının başında) görünüyor. Oyunda da sonuçta da bulunan MAVİ; sonuçta kaçırılanların
      tamamı GRİ ve linkli; kelime yanında puan YOK.
- [ ] Süre 4×4'te 4:00, 5×5'te 5:00 başlıyor; açılış penceresinde boy değişince "… dakikada" cümlesi de değişiyor (web'de sayaç da).
- [ ] Süre son 30 sn'de kırmızı; 0:00'da "Süre doldu!", tahta soluk, kelimeler linkli; bir kelimeye dokun →
      anlam penceresi (çevrimdışıyken yerel sözlük).
- [ ] ÇIK: kelime bulduysan onay sorar ("bu tur sayılmaz"), rekor değişmez. BİTİR: onay → puan sayılır, rekorsa
      "YENİ REKOR". 4×4 ve 5×5 rekoru AYRI; açılış penceresinde ikisi de görünüyor, son boy hatırlanıyor.
- [ ] "Bir daha gösterme" → sonraki açılışta kural maddeleri yok, boy seçici ve Başla/Vazgeç VAR. İki pencerede de kutuların altında seçili boyun puan tablosu (4×4: 3…8+, 5×5: 4…8+).
- [ ] Tur sürerken site güncellemesi sayfayı yeniden yüklemiyor (`setActivelyPlaying`).

## Harf Ağı sonuç ölçümü — web (15 Aralık 2026, ROADMAP #57, 1.2.0 treni)

Sunucu canlı (`20261215165236_harf_agi_events.sql`). Kontrol: `select size, result, words, score, longest, total_words, seconds, new_record, source, platform from harf_agi_events order by created_at desc limit 20;`

- [ ] kelimeki.com'da süreyi bitir → `time` (`seconds` 4×4'te 240, 5×5'te 300; `words`/`score` ekrandakiyle aynı, `total_words` tahtadaki çözüm sayısı, `source='prod'`, `platform='web'`).
- [ ] BİTİR (onaylı) → `finish`; rekor kırdıysa `new_record = true`.
- [ ] Kelime bulup ÇIK (onaylı) → `left`, `new_record = false`; kelime YOKKEN ÇIK (onaysız) → `left`; açılış penceresinden çıkış satır YAZMAZ.
- [ ] Bir tur = en fazla BİR satır (süre dolunca ya da BİTİR sonrası çıkış ikinci satır doğurmaz).
- [ ] Preview adresinde `source = 'preview'`; admin kartı saymaz.
- [ ] `/gizlilik/` ve uygulama içi Gizlilik: "on üç durumda", (13) maddesi.
- [ ] Admin → Büyüme → **Oyun**: Harf Ağı kartı (bkz. `docs/testing-admin.md` §9.19).

## Harf Ağı + Kelime Avı rekoru hesaba bağlı — web ↔ uygulama (19 Aralık 2026, ROADMAP #58, 1.2.1 treni)

Otomatik kapsam: `npm run verify-rekor-hesap` (sahip kuralı + birleştirme + SQL sırası) ve `mobile/app/test/rekor_hesap_test.dart`.
**Elle koşulan kısım iki gerçek oturum ister** (aynı hesapla web + uygulama; ikinci bir test hesabı). Sunucu: `20261219135917_harf_agi_kelime_avi_rekor.sql`.

- [ ] **Aynı hesap, iki yüzey:** web'de Harf Ağı 4×4 oyna (rekor N). Uygulamada AYNI hesapla Harf Ağı aç → açılış penceresinde 4×4 "Rekor N" (≤ 2,5 sn içinde). Tersi: uygulamada daha yüksek rekor yap → web'de aç → yükselmiş. Kelime Avı için aynısı (seri).
- [ ] **Sunucu satırı:** `select * from harf_agi_stats` / `kelime_avi_stats` (service_role) → yalnızca senin `user_id`n, boy başına ayrı satır; kelime/cevap sütunu YOK.
- [ ] **Düşük sonuç rekoru ezmez:** daha düşük puanlı tur → rekor ve sunucu satırı aynı kalır.
- [ ] **Misafir → giriş:** çıkış yapıp misafir olarak rekor yap (yalnızca cihazda), sonra giriş yap → rekor hesaba taşınır (sunucu satırı oluşur).
- [ ] **İki hesap, tek cihaz (HA2-W7 dersi):** A ile rekor yap → çıkış → B ile gir → B'nin rekoru SIFIR (A'nınki görünmez), `harf_agi_stats`te B için satır YOK; A'ya geri dön → rekor geri gelir.
- [ ] **Çevrimdışı:** uçak modunda rekor kır → bağlanınca (ekranı yeniden aç) sunucuya gider; sunucu satırı güncellenir.
- [ ] **Hesap silme:** rekorlu test hesabını sil → iki tabloda satır kalmaz (`on delete cascade`; `HA-sil` testiyle aynı adım).
- [ ] `/gizlilik/` ve uygulama içi Gizlilik: "Harf Ağı ve Kelime Avı'nda ulaştığınız rekorlar…" maddesi, §5 silme listesinde "Harf Ağı ve Kelime Avı rekorlarınız", tarih **19 Aralık 2026**.

## Hata avı 2. tur — 3. parça: Hamle Avı deposunun sahibi — web (17 Aralık 2026, HA2-W7)

Kayıt: `docs/decisions/roadmap-arsiv.md` → "Hata avı 2. tur — 3. parça" (HA2-W7). Port yarısı sürüm treniyle ayrı gelir. Sunucu kontrolü (yalnız SELECT): `select user_id, best_streak, cardinality(seen_ids), cardinality(solved_ids) from hamle_avi_stats where user_id in ('<A>','<B>');`

- [ ] **Hesap değişince ilerleme geçmiyor.** A hesabıyla Hamle Avı'nda rekor kır (ör. seri 3) → çıkış yap → başka bir B hesabıyla gir → Hamle Avı'nı aç: rekor B'nin KENDİ rekoru (yeni hesapsa 0), A'nın çözdüğü bulmacalar B'de "görülmüş" değil. Sunucuda B'nin `best_streak`i A'nınkine çıkmamış olmalı.
- [ ] **Geri dönüş kayıpsız.** B'den çık → A ile gir → Hamle Avı: A'nın rekoru sunucudan geri gelir.
- [ ] **Misafir → giriş.** Çıkış yapmış cihazda (misafir) Hamle Avı'nda seri yap → yeni bir hesapla gir → Hamle Avı: misafir rekoru hesaba geçmiş olmalı (eski davranış korunur).
- [ ] **Tanıtım tercihi.** "Bir daha gösterme" işaretli cihazda hesap değiştirince tanıtım metni yine çıkmaz.

## Kelime Avı klavyesi — web (25 Aralık 2026)

- [ ] Dar telefonda (375-393 pt): alt sıradaki harf tuşları orta sırayla aynı genişlikte; Sil ve Gönder birbirine eşit.
- [ ] Sil ikonu dolu kırmızı şekil + beyaz ×; "GÖNDER" yazısı tuşun içinde kalıyor.
