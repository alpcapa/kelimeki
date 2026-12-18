# ROADMAP — AÇIK İŞ KAYDI (TASLAK, 18 Aralık 2026 — commit'lenmedi)

Bu tablo ROADMAP'teki iki tabloyu ("BEKLEYEN, TARİHLİ İŞLER" 12 satır + "Kalan işlerin tamamı — tek bakışta" 21 satır) TEK kayıtta birleştirir.
Kural: her iş TEK satır; durum değişince satır YERİNDE güncellenir; satır 350 karakteri aşmaz, fazlası `docs/decisions/roadmap-acik-ayrintilar.md`'de aynı numarayla.
Durum sözlüğü: KOD PR'DA · KARAR BEKLİYOR · TARİH BEKLİYOR · KOŞULA BAĞLI · İZLEME · KISMEN · ERTELENDİ · PARKTA.

| # | İş | Durum | Sahip | Sıradaki adım (tarih) | Gövde |
|---|---|---|---|---|---|
| 1.2.1 | Mobil sürüm treni: #1081 · #1085 · #1092 · #1094 · #1102 | TARİH BEKLİYOR | kullanıcı (tarih) / ajan (kesim) | Kesim günü sırayla merge (#1085, #1081, #1092, #1094, #1102), her birinden sonra rebase + CI; mobil tetik kontrolü | CLAUDE.md "Git / Branch" |
| HA2 | Hata avı 2. tur açık kalanlar (HA2-1/2, W1·W2·W6·W7, B3 port) | KOD PR'DA | ajan | 1.2.1 satırına bağlı; kesimden sonra ROADMAP'ten arşive taşı. Ayrıca karar bekleyen: 7+ gün kimsenin uğramadığı Canlı oyunlar için süpürme cron'u | acik-ayrintilar "Hata avı 2. tur" |
| #23 | Kolay YZ saha okuması | KOŞULA BAĞLI | ajan | ≥40 oyun olunca oku (18 Ara ölçüm: **37**; 2 Kas+, 2 kişilik, teslimsiz). Hedef insan ~%65; tutmuyorsa kadran `ai-levels.md` §9. Eski "100 oyun, >%40" ölçütü kaldırıldı (çelişiyordu) | ai-levels §9 |
| #46 | MAU 1.200 (11 Eki 2027) | İZLEME | ajan | Tanım: 28 gün benzersiz `game_starts` cihaz. **18 Ara: 74** (11 Eki 2026: 317; reklam kapalı). Önce atıf + geri dönüş + davet | acik-ayrintilar #46 |
| Meta | Meta reklamı | TARİH BEKLİYOR | kullanıcı | KAPALI; Ocak 2027'de ≤₺500 tek değişkenli test (ölçüt web `move_5`; reklam hep ana sayfaya). Eşik önceden yazılır | `marketing/buyume-yol-haritasi-kasim-2026.md` |
| HA-dönüş | Hamle Avı 2./3. gün dönüş | KARAR BEKLİYOR | ajan okur, kullanıcı karar | Kohort: ilk oyunu 9 Ara+ cihazlar, 15 cihaz + 7 gün, en geç 15 Oca 2027. ≥%30 kanca · %15-30 elde tutma · <%15 harcama yok | yol haritası §3c |
| Kayıt | Misafir→kayıt (oyun sonu çağrısı, 1.1.8+) | İZLEME | ajan | Kohort: 1.1.8+ ilk bitiren 15 cihaz, 7 gün içinde `signup`; en geç 15 Oca 2027. ≥4 işliyor · 2-3 belirsiz · ≤1 önce görülme ölç | acik-ayrintilar |
| #731 | Yarım oyun hatırlatması: izin isteme yeri | KARAR BEKLİYOR | kullanıcı | 8 Ara ölçümü: izin kartı Android %17, iOS %6 kabul. İzin yerine karar | ROADMAP "sürüme binecekler" → acik-ayrintilar |
| P90 | Play bellek (P90) + DEX | TARİH BEKLİYOR | ajan | Ocak sonu Android vitals'a tekrar bak; SON TARİH 15 Şub 2027. DEX muaf (1,09 MB) | acik-ayrintilar |
| #50 | iOS 27 SDK zorunluluğu (ITMS-90725) | TARİH BEKLİYOR | ajan | SON TARİH Nisan 2027. Runner'da Xcode 27 var mı ÖLÇ; PR derlemesinde dene, `main`'e kör girmesin | acik-ayrintilar #50 |
| Firebase | Firebase API anahtarı kısıtlaması (2 GitHub uyarısı) | KARAR BEKLİYOR | kullanıcı | iOS 1.2.0 yayınına bağlıydı ("bu hafta"); **doğrula: iOS 1.2.0 yayında mı**. Anahtarı YENİLEME, kısıtla | acik-ayrintilar |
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
| #18 | `submit_move` puan hakemliği | İZLEME | ajan | Gölge fazı; `move_shadow_diffs` payda ile oku. **Bu turda ölçülmedi** | acik-ayrintilar #18 |
| #21 | Advisor gürültüsü + Auth ayarları | KISMEN | kullanıcı | Auth ayarları Dashboard'da elle | ROADMAP §21 |
| #22 | `feedback` hız sınırı XFF ile atlanabilir | KARAR BEKLİYOR | ajan | Ölçülmedi; canlıda çalışan kontrol | ROADMAP §22 |
| #14 | Uzun modal listeleri tembel inşa | İZLEME | ajan | Eşiğe bağlı | acik-ayrintilar #14 |
| #32 | E-posta onayı kullanıcı kaybı kapısı | ERTELENDİ | kullanıcı | "Daha sonra bakalım" (20 Eyl) | acik-ayrintilar #32 |
| #39 | Takma isim değişince geçmiş oyunlarda eski isim | ERTELENDİ | kullanıcı | "Sonra bakılacak" (23 Eyl) | ROADMAP "Sonra / bloke" |
| #17 | Google ile giriş/kayıt | ERTELENDİ | kullanıcı | Migration BLOKER; sunucu → web → mobil | acik-ayrintilar #17 |
| #44 | Takım Ligi (2'şer kişilik) | PARKTA | kullanıcı | Tasarım onaylı, ileriki sürümler | team-league.md |
| #5 | k-lig puan grafiği | PARKTA | kullanıcı | İsteğe bağlı | acik-ayrintilar #5 |

## Bu turda tablodan ÇIKAN / arşive gidecek satırlar
- **#9** (Admin Üyeler "onaylanmamış" filtresi): kod `AdminDashboard.tsx`'te (16 Eyl 2026), gövde arşivde — satır KAPANDI, B tablosundan düşer.
- **B tablosu #23 satırı** ("~100 oyunda yeniden bak"): A satırıyla çelişiyordu, yenisi geçerli.
- **Bayat başlıklar:** satır 1 "(22 Ağustos 2026)", 47–79 Ağustos durum blokları, 112–117 "Durum (2 Ekim)", 230–232 "1.1.2 yayında", 306 "Yayındaki paket: 1.1.8".

## 5 belirsiz durumun ölçümü (18 Aralık 2026, canlı Supabase, yalnızca SELECT)
| Ölçü | Sonuç | Karşılaştırma |
|---|---|---|
| #46 MAU (28 gün `game_starts`) | **74** (son olay 18 Ara 07:37 UTC) | 11 Eki: 317 |
| #51 `best_streak > 0` üye | **9**, en yüksek seri 12 | 27 Kas: 8 |
| #47 `web_sessions.anon_id` | son 7 gün **54/54** dolu; ilk dolu 18 Eki 15:51 | admin kartı > 0 ölçülmedi |
| #23 Kolay oyun (2 Kas+, 2 kişilik, teslimsiz) | **37** | eşik 40; toplam kolay 175 |
| #9 | kod mevcut, gövde arşivde | KAPANDI |
