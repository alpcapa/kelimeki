---
paths:
  - "supabase/**"
  - "src/lib/api.ts"
  - "src/lib/database.types.ts"
  - "mobile/app/lib/src/data/**"
---

# Etki analizi — migration ve RPC

> 18 Aralık 2026'da kök `CLAUDE.md`'den BİREBİR taşındı (boyut bütçesi; kanarya testi: yola bağlı kural, `paths:` listesindeki bir dosya OKUNUNCA yüklenir). Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.

Kök `CLAUDE.md` → "Çalışma İlkesi" tablosunun ilgili satırları (aşağıdaki sütun başlıkları aynı):

| Dokunduğun yer | Aynı PR'da güncellenecek |
|---|---|
| Migration | Canlıya uygula + doğrula + `list_migrations` ile dosya adını eşleştir |
| Migration bir tablo YARATIYOR | Aynı migration'da `grant` (30 Ekim 2026'dan sonra Supabase otomatik vermiyor; istemciler tabloları doğrudan okuyor) |
| Migration bir kolonu **nullable** yapıyor (ya da FK'yi `cascade`→`set null` çeviriyor) | `database.types.ts` **ve** portun `fromJson`'ı — bu bir SÖZLEŞME değişikliği (bkz. `docs/decisions/account-deletion.md` → "SET NULL'ın bedeli") |
| `register_push_token` gibi bir RPC'ye parametre EKLEME | Eski imzayı `drop` et, `create or replace` YETMEZ — iki imza yan yana kalır ve eski istemcinin çağrısı "function is not unique" (42725) verir |
| Bir RPC'nin **dönüş tipini** değiştirme (`returns table`a sütun ekleme) | `create or replace` YETMEZ → `drop` + `create`. ⚠ **Sonra `proacl`i OKU** (`select proacl from pg_proc where proname = …`) ve merge ÖNCESİYLE karşılaştır: Supabase yeni fonksiyona varsayılan olarak **`anon`a da execute veriyor** ve `revoke ... from public` doğrudan verilmiş bir grant'i DÜŞÜRMEZ — 16 Eylül 2026'da `admin_list_members`te canlıda ölçüldü, `anon` geri gelmişti. `security definer` / `search_path` / grant'lerin tamamı da drop ile düşer, ELLE geri kur |
