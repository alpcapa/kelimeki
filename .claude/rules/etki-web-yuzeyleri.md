---
paths:
  - "src/App.tsx"
  - "src/components/**"
  - "src/hooks/**"
  - "src/lib/**"
  - "src/boot.tsx"
  - "src/utils/chunkReload.ts"
  - "src/utils/swUpdate.ts"
  - "src/utils/errorMessage.ts"
  - "src/utils/pendingLiveGames.ts"
---

# Etki analizi — web yüzeyleri (rozet, PWA, useEffect, catch, logGameFinish, ikiz kartlar)

> 18 Aralık 2026'da kök `CLAUDE.md`'den BİREBİR taşındı (boyut bütçesi; kanarya testi: yola bağlı kural, `paths:` listesindeki bir dosya OKUNUNCA yüklenir). Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.

Kök `CLAUDE.md` → "Çalışma İlkesi" tablosunun ilgili satırları (aşağıdaki sütun başlıkları aynı):

| Dokunduğun yer | Aynı PR'da güncellenecek |
|---|---|
| Bir sayacı/rozeti besleyen alan (`PendingLiveGameCounts` gibi) | Rozet zincirinin HER seviyesi: alt sekme → ana sayfa kartı (`SetupModeCards`; 12 Ara 2026'ya kadar "üst sekme") → uygulama ikonu (`useAppIconBadge`) → giriş varsayılanı (`decideInitialMainView` — **WEB'DE KAPALI** 12 Ara 2026, ana sayfa hep açılır; mobil port hâlâ çağırıyor). Yeni alan bunlara GİRMELİ Mİ, ayrıca karar ver — "bekleyen iş" ile "haber" aynı şey değil (3 Eylül 2026) |
| `src/lib/pwa.ts` — güncelleme/yeniden yükleme yolu | `npm run verify-sw-update-loop` (CI'da). ⚠ **Sayfayı yeniden yükleyen her kod, yüklemeler ARASINDA bir sınır taşımak zorunda:** modül içindeki bir bayrak (`applyUpdate = null` gibi) yalnızca tek bir sayfa ömrü içinde çalışır, `reload` o ömrü bitirdiği için döngüyü HİÇ görmez. 19 Eylül 2026'da ana ekrandan açılan iOS PWA'sı sonsuz döngüye girdi ve arıza ÜÇ tur boyunca auth katmanında arandı. Sınır `sessionStorage` + derleme kimliğinde (`utils/swUpdate.ts`) |
| `src/utils/chunkReload.ts` / `ErrorBoundary` / `boot.tsx`in `vite:preloadError` dinleyicisi — silinmiş JS parçasında yeniden yükleme | `npm run verify-chunk-reload` (CI'da). ⚠ **`swUpdate.ts` ile AYNI sözleşme:** yeniden yükleme yapan her yol sınırını yüklemeler ARASINDA (`localStorage` + derleme kimliği) taşımak zorunda; yeniden yükleme tetiklenirse hata raporlanMAZ (gürültü), bastırılırsa raporlanır. Vaka (10 Ara 2026, canlı `client_errors`): `App-DejT__Az.js` silinmişti, Vercel `200 text/html` dönüyordu. Ayrıntı: `docs/decisions/pwa-and-android.md` |
| Oturuma bağlı YENİ bir `useEffect` | Bağımlılık **`user?.id`** olmalı, `user` NESNESİ ASLA — port'un yazılı değişmezi (`mobile/app/lib/src/auth/account_scope.dart`, PORT_BRIEF §7). Supabase her auth olayında taze bir `User` nesnesi verir; nesneye bağlanan effect bir olayı tam bir veri turuna çevirir. 19 Eylül 2026'da 20 effect birden ihlal ediyordu ve uygulama saniyede ~19 istek atıyordu. Kapı: `npm run verify-auth-user-identity` (kaynak taraması, CI'da) |
| Kullanıcıya hata metni gösteren YENİ bir `catch` | `friendlyErrorMessage` (`utils/errorMessage.ts` ↔ `util/error_message.dart`) — ham `err.message` EKRANA BASMA. 13 Eylül 2026'da ham bir 504 gövdesi (`{"message":"Gateway Timeout"}`) giriş penceresinde göründü, üstelik App Store ekran kaydı çekilirken. Kapılar: `npm run verify-error-messages` (CI'da) + `error_message_parity_test.dart`. ⚠ Supabase hatasını yeniden fırlatırken `code`'u DÜŞÜRME (`rethrowSupabase`, `api.ts`) — "sunucunun Türkçe reddi" (P0001) ile "makine hatası" ayrımı ona dayanıyor. Admin paneli bilerek dışarıda |
| `logGameFinish` (`src/lib/api.ts`) | Port ikizi `mobile/app/lib/src/data/games_api.dart` — iki istemci AYNI tabloya (`game_finishes`) yazıyor, biri bir alanı atlarsa admin panelinde o platform sessizce "Diğer"e düşer. Port yarısı (`platform` alanı) 25 Eylül 2026'da `main`'e girdi (#565); mağazadaki 1.1.0 (665) paketinde YOK, sahaya bir sonraki paketle iner |
| `App.tsx`'teki joker/mesaj/raf desenleri | `OnlineGameScreen.tsx` (ikisi deseni paylaşıyor) |
| `Setup.tsx`'in "devam eden oyun" kartı | `LiveGamesTab.tsx`'in aktif oyun kartı — ikisi AYNI düzeni paylaşıyor ve kullanıcı onları iki sekmede yan yana görüyor (2 Eylül 2026: biri düzeltilip öteki unutuldu, kart ayrıştı; port ikizi `ui/devam_eden_govde.dart`) |
