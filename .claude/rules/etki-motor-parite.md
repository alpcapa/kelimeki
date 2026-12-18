---
paths:
  - "src/game/**"
  - "src/utils/**"
  - "src/data/**"
  - "supabase/functions/_game/**"
  - "supabase/migrations/**"
  - "mobile/kelimeki_core/**"
  - "scripts/generate-*"
  - "scripts/verify-*"
---

# Etki analizi — motor kopyaları, parite, üretilmiş dosyalar

> 18 Aralık 2026'da kök `CLAUDE.md`'den BİREBİR taşındı (boyut bütçesi; kanarya testi: yola bağlı kural, `paths:` listesindeki bir dosya OKUNUNCA yüklenir). Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.

Kök `CLAUDE.md` → "Çalışma İlkesi" tablosunun ilgili satırları (aşağıdaki sütun başlıkları aynı):

| Dokunduğun yer | Aynı PR'da güncellenecek |
|---|---|
| `src/game/`, `src/utils/` motor dosyaları | `npm run generate-golden-vectors` + Dart core testleri |
| Motorun **DÖRDÜNCÜ** kopyası: `supabase/migrations/`'deki `_km_*` fonksiyonları (`submit_move` hamleyi kendi hesaplıyor) | `src/`'deki kural değişirse SQL aynası da ELLE güncellenmeli. **`npm run verify-sql-engine-parity` sabitleri ve hata metinlerini kilitler** (CI'da); davranış paritesi ayrı kanıtlandı (2.641 gerçek hamle yeniden oynatıldı) ve `move_shadow_diffs` tablosu sürekli ölçüyor |
| Motorun **ÜÇÜNCÜ** kopyası: `supabase/functions/_game/` (`ai.ts`/`validator.ts`/`board.ts`/`constants.ts`/`types.ts`/`turkish.ts`/`tiles.ts`/`random.ts`) | `src/`'deki eşi değişirse ELLE kopyala **ve** `play-ai-turn`'ü yeniden deploy et. **`npm run verify-edge-engine-parity` bu ayrışmayı yakalar** (CI'da koşuyor) — golden vector'lar GÖREMEZ (yalnızca web↔port'u kanıtlar), derleyici de göremez (`tsconfig.json` yalnızca `src`'i içeriyor). Kapı 5 Eylül 2026'da, iki motor değişikliği (YZ köşe açılışı · bölge "iletken hücre" kuralı) buraya hiç işlenmediği ve aylarca CANLIDA kaldığı için eklendi |
| `src/data/meanings.json` | `npm run generate-meanings-db` |
| k-lig PUAN formülü (`league_points_for` SQL · `leaguePoints.ts` · `league_points.dart`) | Üçü birlikte + `npm run verify-league-points` (CI'da). Sunucuda formülü ASLA inline `case` olarak yeniden yazma — 6 Eylül 2026'ya kadar BEŞ kopyaydı (biri yalnızca canlıdan görülebiliyordu), betik altıncısını yakalar |
| `LogoMark`/`KLigMark` | `npm run generate-logo-paths` / `generate-klig-paths` (ikisi de web+Dart yazar) |
