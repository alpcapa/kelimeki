-- Kelimeki — Harf Ağı tur sonucu ölçümü (`harf_agi_events`, ROADMAP #57, 15 Aralık 2026)
--
-- NEDEN VAR: Harf Ağı'nın rekorları yalnızca cihazda (localStorage) duruyor; kaç kişinin oynadığı, turun
-- nasıl bittiği ve tahtaların ne kadar doldurulduğu hiçbir yerde ölçülmüyordu. `kelime_avi_events` kalıbı.
--
-- GİZLİLİK (kelime_avi_events/hamle_avi_events ile AYNI karar): `user_id` YOK ve bilerek eklenmedi —
-- `anon_id` (cihazda üretilen rastgele kod) ile hesap kimliği aynı satırda ASLA bulunmaz (Gizlilik §6).
-- Bulunan KELİMELER ve tahta harfleri yazılmaz; yalnızca sayılar. `is_guest` "girişli miydi" bayrağıdır, kimlik değil.
--
-- `size`: tahta boyu 4 (4×4) · 5 (5×5). `result`: 'time' süre doldu · 'finish' BİTİR ile erken bitirildi ·
-- 'left' tur sürerken ÇIKILDI (puan sayılmaz, rekor yazılmaz). `words`: o ana kadar bulunan kelime sayısı,
-- `score`: o ana kadarki puan, `longest`: en uzun bulunan kelimenin harf sayısı, `total_words`: tahtadaki
-- TOPLAM çözülebilir kelime (doluluk oranı = words / total_words), `seconds`: geçen süre, `new_record`: bu tur
-- cihazdaki rekoru geçti mi (yalnızca time/finish'te true olabilir).
-- `source`: 'prod' yalnızca kelimeki.com + mağaza uygulamaları; preview/yerel 'preview' yazar, admin RPC'si saymaz.
--
-- YAYIN SIRASI: sunucu ÖNCE (bu dosya). Eski istemci bu tabloya yazmaz → hiçbir şey değişmez.

create table if not exists public.harf_agi_events (
  id          uuid primary key default gen_random_uuid (),
  anon_id     uuid,
  is_guest    boolean not null default (auth.uid() is null),
  size        smallint not null check (size in (4, 5)),
  result      text not null check (result in ('time', 'finish', 'left')),
  words       integer not null check (words >= 0 and words <= 2000),
  score       integer not null check (score >= 0 and score <= 20000),
  longest     integer not null check (longest >= 0 and longest <= 25),
  total_words integer not null check (total_words >= 0 and total_words <= 5000),
  seconds     integer not null check (seconds >= 0 and seconds <= 300),
  new_record  boolean not null default false,
  source      text not null default 'prod' check (source in ('prod', 'preview')),
  platform    text,
  app_version text,
  created_at  timestamptz not null default now()
);

comment on table public.harf_agi_events is 'Harf Ağı tur sonuçlarının anonim ölçümü — admin "Harf Ağı" kartı için. anon_id istemcide üretilen rastgele bir uuid''dir, hiçbir hesapla ilişkilendirilmez; user_id ve bulunan kelimeler YOKTUR (kelime_avi_events ile aynı gizlilik kararı).';

create index if not exists harf_agi_events_created_at_idx on public.harf_agi_events (created_at desc);

alter table public.harf_agi_events enable row level security;

-- Yazma iki istemci rolüne açık (misafir de girişli de oynar); OKUMA hiçbirine açık değil.
create policy harf_agi_events_insert_anon on public.harf_agi_events
  for insert to anon with check (true);
create policy harf_agi_events_insert_authenticated on public.harf_agi_events
  for insert to authenticated with check (true);

revoke all on public.harf_agi_events from anon, authenticated;
grant insert on public.harf_agi_events to anon, authenticated;
grant select, insert, update, delete on public.harf_agi_events to service_role;

-- ── ADMIN: Harf Ağı kartı ───────────────────────────────────────────────────
-- Tek jsonb: kutular + günlük seri. Günler İSTANBUL günü. Kişi sayıları BENZERSİZ CİHAZ (anon_id).
-- Tamamlanan tur = time + finish; 'left' (çıkış) ayrı sayılır ve ortalamalara GİRMEZ (puan sayılmadı).
-- Doluluk = tamamlanan turlarda bulunan / tahtadaki toplam kelime (total_words = 0 olan satır paydadan düşer).
create or replace function public.admin_harf_agi_stats (p_days integer default 30, p_source text default 'prod')
  returns jsonb
  language plpgsql
  stable
  security definer
  set search_path to 'public'
  as $function$
declare
  v_since timestamptz := now() - (greatest(p_days, 1) || ' days')::interval;
  v_out jsonb;
begin
  if not public.is_admin() then
    raise exception 'Yetkisiz erişim.';
  end if;

  select jsonb_build_object(
    'players',         count(distinct e.anon_id),
    'players_members', count(distinct e.anon_id) filter (where not e.is_guest),
    'players_guests',  count(distinct e.anon_id) filter (where e.is_guest),
    'rounds',          count(*),
    'rounds_4',        count(*) filter (where e.size = 4),
    'rounds_5',        count(*) filter (where e.size = 5),
    'completed',       count(*) filter (where e.result in ('time', 'finish')),
    'by_time',         count(*) filter (where e.result = 'time'),
    'by_finish',       count(*) filter (where e.result = 'finish'),
    'left',            count(*) filter (where e.result = 'left'),
    'new_records',     count(*) filter (where e.new_record),
    'avg_words',       round(avg(e.words) filter (where e.result in ('time', 'finish'))::numeric, 1),
    'avg_score',       round(avg(e.score) filter (where e.result in ('time', 'finish'))::numeric, 1),
    'avg_score_4',     round(avg(e.score) filter (where e.result in ('time', 'finish') and e.size = 4)::numeric, 1),
    'avg_score_5',     round(avg(e.score) filter (where e.result in ('time', 'finish') and e.size = 5)::numeric, 1),
    'avg_fill',        round((avg(e.words::numeric / e.total_words) filter (where e.result in ('time', 'finish') and e.total_words > 0))::numeric, 3),
    'avg_longest',     round(avg(e.longest) filter (where e.result in ('time', 'finish') and e.words > 0)::numeric, 1),
    'avg_seconds',     round(avg(e.seconds) filter (where e.result in ('time', 'finish'))::numeric, 0),
    'max_score',       coalesce(max(e.score) filter (where e.result in ('time', 'finish')), 0),
    'daily', coalesce((
      select jsonb_agg(jsonb_build_object('day', d.day, 'players', d.players, 'rounds', d.rounds, 'completed', d.completed) order by d.day)
      from (
        select (x.created_at at time zone 'Europe/Istanbul')::date as day,
               count(distinct x.anon_id) as players,
               count(*) as rounds,
               count(*) filter (where x.result in ('time', 'finish')) as completed
        from public.harf_agi_events x
        where x.created_at >= v_since and x.source = p_source
        group by 1
      ) d
    ), '[]'::jsonb)
  ) into v_out
  from public.harf_agi_events e
  where e.created_at >= v_since and e.source = p_source;

  return v_out;
end;
$function$;

revoke all on function public.admin_harf_agi_stats (integer, text) from public, anon;
grant execute on function public.admin_harf_agi_stats (integer, text) to authenticated, service_role;
