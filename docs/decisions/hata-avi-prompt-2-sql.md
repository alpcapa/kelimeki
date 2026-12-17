# Hata avı geçişi — 2. parça (SQL + sunucu): yeni oturum promptu

Hazırlandı: 17 Aralık 2026. Kullanım: Opus ile (`high`–`xhigh` efor) YENİ bir
oturum aç, aşağıdaki bloğu olduğu gibi yapıştır. 1. parçanın raporu:
`ROADMAP.md` → "Hata avı 2. tur — 1. parça" (PR #1084, düzeltmesi taslak #1085).
Sıradaki parçalar: 3) web UI · 4) port UI. Kapsam ölçümü:
`06f7123..origin/main -- supabase/migrations` 111 dosya, +10.853 satır;
`_game/` dışındaki Edge Function'larda 13 dizin değişti (hiçbir parçaya
atanmamıştı, bu parçaya alındı).

```
Görev: Kelimeki'de HATA AVI geçişi — 2. parça: SQL ve SUNUCU. Yalnızca inceleme ve rapor; kod düzeltmesi YAPMA, canlıya YAZMA.

Bağlam: ROADMAP.md → "Güvenlik geçişi" bölümündeki 4 geçişin ikincisini (hata avı), 5 Eylül 2026'dan beri değişen kodda yeniden koşuyoruz. Taban commit: 06f7123. 1. parça (motor ve pariteler) bitti; raporu ROADMAP.md → "Hata avı 2. tur — 1. parça". ÖNCE onu oku: orada ölçülenleri (submit_move/check_turn_timeout kural paritesi, joker −10, maxSwapCount, league_points_for, _km_* gölge aynası — 12.388 hamlede 0 sapma) YENİDEN ölçme, yalnızca yeni bir şüphen varsa dön.

Kapsam:
- `git diff --name-only 06f7123 origin/main -- supabase/migrations` (111 dosya). Sıra önerisi: (a) çok kullanıcılı yazma yolları — random_games_* (create/accept/cancel/leave/timeout + revert), invite_dedupe/invite_block/user_blocks/block_friend_requests, accept_friend_invite_*, online_game_chat_reads, chat_profanity_filter/chat_rules_consent, beyin_ligi, handle_new_user_username_collision/profiles_names_optional, push_badge_count, notify_game_started_* tetikleyicileri, visibility_probe*; (b) istemcinin yazdığı olay tabloları — funnel_events, reminder_events, tutorial_events, hamle_avi/kelime_avi/harf_agi_events, web_sessions*; (c) admin_* okuma fonksiyonları EN SONA (yalnız admin görür, düşük risk).
- `_game/` DIŞINDAKİ Edge Function'lar: `git diff --name-only 06f7123 origin/main -- supabase/functions | grep -v _game/` (notify-*, play-ai-turn, send-random-reminder, admin-send-message, feedback-reply, _shared).

⚠ 1. parçanın dersi — REPO ≠ CANLI: birçok migration fonksiyonu yeniden YAZMIYOR, canlı gövdeyi `pg_get_functiondef` + `replace` ile YAMALIYOR (ör. 20261124120000_joker_end_penalty). Yani bir fonksiyonun gerçek hâli repoda HİÇBİR dosyada yok. İncelemeyi Supabase MCP `execute_sql` ile CANLI gövde üzerinden yap: `select pg_get_functiondef('public.<ad>'::regproc)`. Repodaki son tanım ile canlı gövde ayrışıyorsa bu da bir bulgudur (sıfırdan oynatılan ortamda — preview branch, db reset — farklı davranış).

Yöntem:
1. Envanter (salt okuma): `list_migrations` ↔ repodaki dosya adları (eşleşmeyen var mı); `get_advisors` (security + performance); yeni tablolarda RLS açık mı ve `grant`ler (30 Ekim 2026 kuralı: tablo yaratan migration grant yazmalı); `list_edge_functions` → `verify_jwt` değerleri kök CLAUDE.md'deki SEKİZLİ listeyle birebir mi; deploy edilmiş Edge sürümü repo ile aynı mı (`get_edge_function`).
2. Elle oku (canlı gövde). Aranacaklar:
   - Yarışlar: aynı satıra iki istemci/iki sekme/cron + istemci. `for update` kilidi doğru satırda ve DOĞRU SIRADA mı (iki fonksiyon iki tabloyu ters sırada kilitliyorsa deadlock)? "Kontrol et, sonra yaz" arasında kilit var mı? İdempotentlik (çift tıklama, ağ yeniden denemesi).
   - Zaman aşımı/cron yolları: random_timeout_ends_game + revert'ü sonrası gerçekte hangi davranış canlıda; deadline hesapları; teslim olmuş/ayrılmış koltuk atlanıyor mu.
   - Yetki: SECURITY DEFINER fonksiyonda `auth.uid()` kontrolü, `search_path` sabit mi; `drop`+`create` edilen RPC'lerde `proacl` (anon'a execute geri gelmiş mi — 16 Eylül vakası); `revoke ... from public` doğrudan grant'i DÜŞÜRMEZ.
   - Türkçe: SQL `lower()`/`upper()`/`ilike` veritabanı locale'iyle çalışır — İ/ı (küfür filtresi, takma ad çakışması, kullanıcı arama) ölçülerek denensin: `select lower('İSTANBUL'), upper('ılık')`.
   - Tetikleyiciler: hata atarsa ana yazmayı (oyunu bitirme, kayıt) düşürüyor mu? `net.http_post` hatası yutuluyor mu?
   - Sözleşme: dönüş tipleri ↔ `src/lib/database.types.ts` ve portun `fromJson`'ı (nullable olan alan istemcide zorunlu sanılıyor mu).
   - Edge: hata yolunda sessiz başarı (`ok: true` dönüp iş yapmamak), aynı işi iki kez yapma (bildirim çiftlemesi), `KELIMEKI_SENDER`/`KELIMEKI_SUPPORT_SENDER` seçimi.
3. Her bulguyu YAZMADAN önce ölç: canlı veriyle sorgu (ör. "bu yarış oldu mu?" → yinelenen satır sayısı, yetim satır, imkânsız durum), ya da davranışı TEK `execute_sql` çağrısında `begin; … ; rollback;` içinde dene — gerçek kullanıcı satırlarını DEĞİŞTİREN hiçbir şey commit'lenmesin. 5 Eylül dersi: bulgular ölçünce büyüdü ya da küçüldü, ilk sıralama tersine döndü.

Her bulguyu bulur bulmaz ROADMAP.md'ye yaz, rapor sonunu bekleme (oturum kotası yarıda dolabilir; yazılmayan bulgu kaybolur). Bölüm adı: "Hata avı 2. tur — 2. parça: SQL ve SUNUCU (tarih)", 1. parçanın bölümünün hemen altına.

Çıktı: Her bulgu için dosya:satır (canlı fonksiyon adı + migration dosyası), ölçülmüş ciddiyet (kritik/orta/düşük/yanlış pozitif elendi), tekrar üretme adımı, önerilen düzeltme. Düzeltme kararını bana bırak; veri kaskadına, mevcut veriyi düzelten bir migration'a ya da web+port+DB'yi birlikte değiştiren bir düzeltmeye çıkan bulguyu ayrıca işaretle.

Kurallar: Bu depodaki CLAUDE.md kurallarına uy. Canlıya migration UYGULAMA, Edge Function DEPLOY ETME. Merge etme; PR #1081 ve #1085'e dokunma. Dal PR'sız kalmasın (CLAUDE.md). Sorun çıkmazsa "temiz" de, uydurma bulgu üretme. Bitince kısa devir notu ver (en fazla 5-6 madde): dal, açık PR, bulgu sayısı, sıradaki parça (3: web UI — 1. parçanın devrettiği `OnlineGameScreen` koltuk sarmalayıcısı dahil).
```
