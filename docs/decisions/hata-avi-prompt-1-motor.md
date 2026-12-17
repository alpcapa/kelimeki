# Hata avı geçişi — 1. parça (Motor ve pariteler): yeni oturum promptu

Hazırlandı: 17 Aralık 2026. Kullanım: Opus ile (`high`–`xhigh` efor) YENİ bir
oturum aç, aşağıdaki bloğu olduğu gibi yapıştır. Bağlam: `ROADMAP.md` →
"Güvenlik geçişi" bölümündeki dört geçişin ikincisi (hata avı), 5 Eylül
2026'dan beri değişen kodda yeniden koşuluyor. Sıradaki parçalar: 2) SQL
migration'ları · 3) web UI · 4) port UI (`mobile/app/lib`, iki oturuma
bölünebilir). Kapsam ölçümü: 06f7123..origin/main, 477 dosya, +72.387 / −13.203.

```
Görev: Kelimeki'de HATA AVI geçişi — 1. parça: MOTOR ve PARİTELER. Yalnızca inceleme ve rapor; kod düzeltmesi YAPMA.

Bağlam: ROADMAP.md → "Güvenlik geçişi" bölümündeki 4 geçişten (güvenlik, hata avı, performans, temizlik) ikincisini, 5 Eylül 2026'dan beri değişen kodda yeniden koşuyoruz. Taban commit: 06f7123 (5 Eylül öncesi son commit). Bu oturum yalnızca 1. parça. Web UI, SQL migration'ları ve port UI sonraki oturumlarda.

Kapsam (06f7123..origin/main arası değişenler, önce `git diff --name-only 06f7123 origin/main` ile listele):
- src/game/*, src/utils/ içindeki kural dosyaları (validator, ai, board, bag, ranking, leaguePoints, turkish, random, tiles, gameReducer, constants, types, onboarding, tutorialScript)
- mobile/kelimeki_core/lib (Dart motor)
- supabase/functions/_game/ (Edge motor kopyası)
- supabase/migrations içindeki _km_* fonksiyonları (SQL motor kopyası) ve league_points_for

Yöntem:
1. Önce parite doğrulayıcılarını koş ve çıktısını oku: verify-edge-engine-parity, verify-sql-engine-parity, verify-league-points, verify-swap-invariants, verify-tutorial-script, npm run lint, generate-golden-vectors (sonra git diff ile fixture farkı var mı bak) ve Dart testleri (cd mobile/kelimeki_core && dart run test/run_all.dart).
2. Sonra elle oku. Aranacaklar: dört kopya arasında kural ayrışması (joker −10 rackEndTotal, taş değiştirme üst sınırı maxSwapCount, bölge iletken hücre kuralı, vergi formülü, YZ seviyeleri/top-N), trUpper/trLower/trCompare yerine native toUpperCase/localeCompare kullanımı, döngü sırası bağımlı eşit-puan davranışı, reducer değişmezleri, ölü/erişilemez şubeler.
3. Her bulguyu YAZMADAN önce ölç (test, replay, sorgu ya da küçük bir script ile). 5 Eylül dersi: bulgular ölçünce büyüdü ya da küçüldü, ilk sıralama tersine döndü.

Her bulguyu bulur bulmaz ROADMAP.md'ye yaz, rapor sonunu bekleme (oturum kotası yarıda dolabilir; yazılmayan bulgu kaybolur).

Çıktı: Her bulgu için dosya:satır, ölçülmüş ciddiyet (kritik/orta/düşük/yanlış pozitif elendi), tekrar üretme adımı, önerilen düzeltme. Raporu ROADMAP.md'ye tarihli bir bölüm olarak yaz ve kaydet (oturumlar birbirini görmüyor, ortak hafıza repo). Düzeltme kararını bana bırak; veri kaskadına ya da web+port+DB'yi birlikte değiştiren bir düzeltme çıkarsa bunu ayrıca işaretle.

Kurallar: Bu depodaki CLAUDE.md kurallarına uy. Merge etme, PR #1081'e dokunma. Sorun çıkmazsa "temiz" de, uydurma bulgu üretme. Bitince kısa devir notu ver (en fazla 5-6 madde): dal, açık PR, bulgu sayısı, sıradaki parça.
```
