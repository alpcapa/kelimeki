---
paths:
  - "supabase/**"
  - "src/lib/api.ts"
  - "src/lib/database.types.ts"
  - "mobile/app/lib/src/data/**"
---

# Supabase — e-posta sistemleri ve migration disiplini (tam metin)

> 18 Aralık 2026'da kök `CLAUDE.md` → "Supabase" bölümünden BİREBİR taşındı (boyut bütçesi; yazarken-yükleme kanarya testi olumlu: `supabase/migrations/` altında yeni dosya yazılınca kural yüklendi). Kökte kalan: Edge Function deploy tuzakları (`verify_jwt:false` listesi) + bu iki başlığın özeti. Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.

### E-posta — üç ayrı sistem, karıştırma

| Ne | Nereden | Yapılandırma nerede |
|---|---|---|
| Auth mailleri (kayıt onayı, şifre sıfırlama) | Brevo **SMTP** | Supabase Dashboard → Authentication → Emails (repoda İZ YOK) |
| Uygulamanın gönderdiği mailler | Brevo **Transactional API** | `BREVO_API_KEY` Edge Function secret'ı (repoda İZ YOK) |
| Gelen mail | **Zoho** (`destek@`) | Zoho paneli + DNS |

Şablonların kaynağı `supabase/email-templates/*.html` ama **otomatik
okunmaz** — her değişiklik Dashboard'a ELLE yapıştırılır. "Mailde branding
yok" denirse ilk bakılacak yer burasıdır.

⚠ **Gönderen seçimi zorunlu:** `noreply@` = makine konuşuyor, `destek@` =
insan konuşuyor (`_shared/email.ts` → `KELIMEKI_SENDER` ↔
`KELIMEKI_SUPPORT_SENDER`). `sendBrevoEmail`'e `sender` verilmezse noreply@
kullanılır. Yeni bir mail gönderen fonksiyon yazarken ikisinden birini SEÇ,
üçüncü bir adres uydurma. Ayrıntı: `docs/decisions/support-email.md`.

⚠ **Kurumsal ad tek: `Kelimeki Destek`** (29 Eylül 2026, kullanıcı:
*"standartımız bu olacak"*). Mail imzası (`Saygılarımızla, Kelimeki Destek`)
ve destek@'in gönderen adı bunu kullanır — "Müşteri Hizmetleri" gibi ikinci
bir ad UYDURMA. Zoho'dan elle
yazılan cevapların görünen adı da aynı (Zoho → Send Mail As, doğrulandı).

### Migration'lar — CI YOK, her migration ELLE uygulanır

Kullanıcı iPad'den çalışıyor; bunu tetikleyecek bir CLI/CI erişimi yok.
**Migration dosyasını repoya eklemek TEK BAŞINA YETMEZ.** Her seferinde:

1. Dosyayı `supabase/migrations/` altına yaz.
2. SQL'i kullanıcıya açıkça göster.
3. Supabase MCP ile canlıya uygula, sonra `execute_sql` ile DOĞRULA.
4. Uyguladığını açıkça söyle — sessizce dosya eklemekle yetinme.
5. **ZORUNLU:** `list_migrations` çağır, gerçek versiyon numarasını dosya
   adındaki zaman damgasıyla karşılaştır; tutmuyorsa `git mv` ile düzelt ve
   commit'e dahil et. (Bu adım atlandığı için 23 Temmuz 2026'da ayrı bir PR
   açmak gerekti.)

⚠ **TABLO YARATAN migration `grant` da yazmak ZORUNDA (30 Ekim 2026'dan
itibaren).** Supabase `public`te yaratılan YENİ tablolara Data API iznini
otomatik vermeyi bırakıyor; izinsiz doğan tablo PostgREST'ten
`permission denied` verir. Bizi ilgilendiriyor çünkü istemciler RPC'lerin
yanında **tabloları doğrudan da okuyor** (`.from('games')` gibi; web 25,
port 22, Edge 15 tablo).

```sql
grant select on public.<tablo> to anon;                              -- misafir okuyacaksa
grant select, insert, update, delete on public.<tablo> to authenticated;
grant select, insert, update, delete on public.<tablo> to service_role;
```

⚠ Bu bir şablon değil ÜST SINIR — **ihtiyaca göre daralt** (canlıda 35
tablonun 6'sında `authenticated` select bile YOK, bilerek). `grant` RLS'in
YERİNE geçmez. **Mevcut tablolar etkilenmiyor, geriye dönük iş yok;** tek
istisna migration'ların sıfırdan oynatıldığı yer (yeni proje, preview
branch, `db reset`) — 28 migration'ın yalnızca 5'inde açık `grant` var.
Duyuru, ölçümler ve o istisnanın bugünkü riski:
`docs/decisions/supabase-ops.md` → "Data API izinleri".
