-- Harf Ağı + Kelime Avı: rekor HESABA bağlansın (ROADMAP #58, 19 Aralık 2026, kullanıcı isteği)
--
-- NEDEN VAR: iki oyunun rekoru yalnızca cihazdaydı (web localStorage ↔ uygulama SharedPreferences), yani aynı
-- hesabın web ve uygulamadaki rekoru FARKLI çıkıyordu. Hamle Avı kalıbı (`hamle_avi_stats`, 20261103111854):
-- tabloya istemci DOĞRUDAN erişmez, yalnızca security definer RPC'ler; rekor yalnızca İLERİ gider.
--
-- REKOR SIRASI cihazdakiyle AYNI olmak zorunda (yoksa iki taraf birbirini sürekli "daha iyi" sanar):
--   Harf Ağı (boy başına ayrı rekor): puan ↓ → kelime sayısı ↓ → en uzun kelime ↓  (`isBetterRecord`, harfAgi.ts)
--   Kelime Avı: en uzun seri → eşitlikte seri içi ort. tahmin (DÜŞÜK iyi) → toplam süre (DÜŞÜK iyi) (`isBetterRecord`, kelimeAvi.ts)
-- Karşılaştırma tek bir `where` ile upsert içinde: eski satır yalnızca YENİ değer kesin daha iyiyse ezilir
-- (çevrimdışı kuyruktan tekrar/sırasız gelen çağrılar güvenli — idempotent).
--
-- GİZLİLİK: hesaba bağlı olan yalnızca rekor SAYILARI. Bulunan kelimeler/tahta harfleri/cevaplar tutulmaz.
-- Anonim sonuç olayları (`harf_agi_events`, `kelime_avi_events`) DEĞİŞMEZ ve `user_id` taşımaz. Hesap silinince
-- satırlar `on delete cascade` ile gider.
--
-- YAYIN SIRASI: sunucu ÖNCE (bu dosya). Eski istemci bu RPC'leri çağırmaz → hiçbir şey değişmez.

-- ── Harf Ağı: boy (4×4 / 5×5) başına bir satır ──────────────────────────────────────────────────────
create table if not exists public.harf_agi_stats (
  user_id    uuid     not null references auth.users (id) on delete cascade,
  size       smallint not null check (size in (4, 5)),
  score      integer  not null default 0 check (score >= 0 and score <= 20000),
  words      integer  not null default 0 check (words >= 0 and words <= 2000),
  longest    integer  not null default 0 check (longest >= 0 and longest <= 25),
  updated_at timestamptz not null default now(),
  primary key (user_id, size)
);

comment on table public.harf_agi_stats is 'Harf Ağı kişi başı rekor (boy başına). Yalnızca sayılar: bulunan kelimeler/tahta YOK. İstemci erişimi yalnızca harf_agi_get/harf_agi_report RPC''leri.';

alter table public.harf_agi_stats enable row level security;
-- Politika YOK + istemciye grant YOK: erişim yalnızca RPC'lerden (RLS açık = ek güvenlik).
revoke all on public.harf_agi_stats from anon, authenticated;
grant select, insert, update, delete on public.harf_agi_stats to service_role;

create or replace function public.harf_agi_get ()
  returns table (board_size smallint, best_score integer, best_words integer, best_longest integer)
  language sql
  security definer
  set search_path = public
  stable
as $$
  select s.size, s.score, s.words, s.longest
  from public.harf_agi_stats s
  where s.user_id = auth.uid()
  order by s.size;
$$;

-- p_records: {"4": {"score": n, "words": n, "longest": n}, "5": {...}} — olmayan/boş anahtar atlanır.
create or replace function public.harf_agi_report (p_records jsonb)
  returns table (board_size smallint, best_score integer, best_words integer, best_longest integer)
  language plpgsql
  security definer
  set search_path = public
as $$
#variable_conflict use_column
declare
  uid uuid := auth.uid();
  k smallint;
  r jsonb;
  v_score integer;
  v_words integer;
  v_longest integer;
begin
  if uid is null then
    raise exception 'Giriş gerekli' using errcode = '28000';
  end if;
  if p_records is null or jsonb_typeof(p_records) <> 'object' then
    raise exception 'Geçersiz kayıt' using errcode = 'P0001';
  end if;

  foreach k in array array[4, 5]::smallint[] loop
    r := p_records -> (k::text);
    continue when r is null or jsonb_typeof(r) <> 'object';
    v_score   := greatest(0, least(floor(coalesce((r ->> 'score')::numeric, 0)), 20000))::integer;
    v_words   := greatest(0, least(floor(coalesce((r ->> 'words')::numeric, 0)), 2000))::integer;
    v_longest := greatest(0, least(floor(coalesce((r ->> 'longest')::numeric, 0)), 25))::integer;
    -- Rekoru olmayan boy için satır YARATILMAZ.
    continue when v_score = 0 and v_words = 0 and v_longest = 0;

    insert into public.harf_agi_stats as s (user_id, size, score, words, longest)
    values (uid, k, v_score, v_words, v_longest)
    on conflict (user_id, size) do update
      set score = excluded.score,
          words = excluded.words,
          longest = excluded.longest,
          updated_at = now()
      -- Cihazdaki sıranın AYNISI: puan → kelime sayısı → en uzun kelime (satır karşılaştırması sözlük sırasıdır).
      where (excluded.score, excluded.words, excluded.longest) > (s.score, s.words, s.longest);
  end loop;

  return query
    select s.size, s.score, s.words, s.longest
    from public.harf_agi_stats s
    where s.user_id = uid
    order by s.size;
end;
$$;

revoke all on function public.harf_agi_get () from public, anon;
revoke all on function public.harf_agi_report (jsonb) from public, anon;
grant execute on function public.harf_agi_get () to authenticated;
grant execute on function public.harf_agi_report (jsonb) to authenticated;

-- ── Kelime Avı: kişi başı tek satır ─────────────────────────────────────────────────────────────────
-- avg_guesses/seconds `double precision`: cihazdaki Dart/JS double'ıyla BİREBİR karşılaştırılsın
-- (numeric yuvarlaması iki tarafı sürekli "farklı" gösterirdi).
create table if not exists public.kelime_avi_stats (
  user_id     uuid primary key references auth.users (id) on delete cascade,
  streak      integer          not null default 0 check (streak >= 0 and streak <= 5000),
  avg_guesses double precision not null default 0 check (avg_guesses >= 0 and avg_guesses <= 6),
  seconds     double precision not null default 0 check (seconds >= 0 and seconds <= 2000000),
  updated_at  timestamptz not null default now()
);

comment on table public.kelime_avi_stats is 'Kelime Avı kişi başı rekor (en uzun seri, seri içi ort. tahmin, toplam süre). Yalnızca sayılar: cevaplar YOK. İstemci erişimi yalnızca kelime_avi_get/kelime_avi_report RPC''leri.';

alter table public.kelime_avi_stats enable row level security;
revoke all on public.kelime_avi_stats from anon, authenticated;
grant select, insert, update, delete on public.kelime_avi_stats to service_role;

create or replace function public.kelime_avi_get ()
  returns table (best_streak integer, best_avg_guesses double precision, best_seconds double precision)
  language sql
  security definer
  set search_path = public
  stable
as $$
  select s.streak, s.avg_guesses, s.seconds
  from public.kelime_avi_stats s
  where s.user_id = auth.uid();
$$;

create or replace function public.kelime_avi_report (p_streak integer, p_avg_guesses double precision, p_seconds double precision)
  returns table (best_streak integer, best_avg_guesses double precision, best_seconds double precision)
  language plpgsql
  security definer
  set search_path = public
as $$
#variable_conflict use_column
declare
  uid uuid := auth.uid();
  v_streak integer := greatest(0, least(coalesce(p_streak, 0), 5000));
  v_avg double precision := greatest(0, least(coalesce(p_avg_guesses, 0), 6));
  v_sec double precision := greatest(0, least(coalesce(p_seconds, 0), 2000000));
begin
  if uid is null then
    raise exception 'Giriş gerekli' using errcode = '28000';
  end if;

  -- Seri 0 = rekor yok: satır YARATILMAZ (cihazdaki `isBetterRecord` de streak 0'da asla "daha iyi" demez).
  if v_streak > 0 then
    insert into public.kelime_avi_stats as s (user_id, streak, avg_guesses, seconds)
    values (uid, v_streak, v_avg, v_sec)
    on conflict (user_id) do update
      set streak = excluded.streak,
          avg_guesses = excluded.avg_guesses,
          seconds = excluded.seconds,
          updated_at = now()
      -- Cihazdaki sıranın AYNISI: en uzun seri → ort. tahmin (düşük) → süre (düşük).
      where excluded.streak > s.streak
         or (excluded.streak = s.streak and excluded.streak > 0 and (
               excluded.avg_guesses < s.avg_guesses
               or (excluded.avg_guesses = s.avg_guesses and excluded.seconds < s.seconds)));
  end if;

  return query
    select s.streak, s.avg_guesses, s.seconds
    from public.kelime_avi_stats s
    where s.user_id = uid;
end;
$$;

revoke all on function public.kelime_avi_get () from public, anon;
revoke all on function public.kelime_avi_report (integer, double precision, double precision) from public, anon;
grant execute on function public.kelime_avi_get () to authenticated;
grant execute on function public.kelime_avi_report (integer, double precision, double precision) to authenticated;
