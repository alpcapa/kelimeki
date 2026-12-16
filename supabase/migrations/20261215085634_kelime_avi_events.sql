-- Kelimeki — Kelime Avı sonuç ölçümü (`kelime_avi_events`, ROADMAP #56, 15 Aralık 2026)
--
-- NEDEN VAR: Huni v2'nin `kelime_avi` olayı yalnızca cihaz başına İLK başlatmayı sayar; tur sonuçları
-- (bulundu/kaçtı/pas, tahmin sayısı, süre, seri) hiçbir yerde yoktu. `hamle_avi_events` kalıbı.
--
-- GİZLİLİK (hamle_avi_events/tutorial_events ile AYNI karar): `user_id` YOK ve bilerek eklenmedi —
-- `anon_id` (cihazda üretilen rastgele kod) ile hesap kimliği aynı satırda ASLA bulunmaz (Gizlilik §6).
-- Cevap KELİMESİ de yazılmaz. `is_guest` yalnızca "girişli miydi" bayrağıdır, kimlik değil.
--
-- `result`: 'found' bulundu · 'missed' 6 hamle/süre bitti · 'left' tur sürerken çıkıldı (seriyi bozar) ·
-- 'pass' pas (seriyi BOZMAZ; bulma oranına girmez). `guesses`: o ana kadar yapılan tahmin (found'ta
-- bulunduğu hamle). `streak_before`: sonuçtan ÖNCEKİ seri.
-- `source`: 'prod' yalnızca kelimeki.com + mağaza uygulamaları; preview/yerel 'preview' yazar, admin RPC'si saymaz.
--
-- YAYIN SIRASI: sunucu ÖNCE (bu dosya). Eski istemci bu tabloya yazmaz → hiçbir şey değişmez.

create table if not exists public.kelime_avi_events (
  id            uuid primary key default gen_random_uuid (),
  anon_id       uuid,
  is_guest      boolean not null default (auth.uid() is null),
  result        text not null check (result in ('found', 'missed', 'left', 'pass')),
  guesses       integer not null check (guesses >= 0 and guesses <= 6),
  seconds       integer not null check (seconds >= 0 and seconds <= 300),
  streak_before integer not null check (streak_before >= 0 and streak_before <= 5000),
  source        text not null default 'prod' check (source in ('prod', 'preview')),
  platform      text,
  app_version   text,
  created_at    timestamptz not null default now()
);

comment on table public.kelime_avi_events is 'Kelime Avı tur sonuçlarının anonim ölçümü — admin "Kelime Avı" kartı için. anon_id istemcide üretilen rastgele bir uuid''dir, hiçbir hesapla ilişkilendirilmez; user_id ve cevap kelimesi YOKTUR (hamle_avi_events ile aynı gizlilik kararı).';

create index if not exists kelime_avi_events_created_at_idx on public.kelime_avi_events (created_at desc);

alter table public.kelime_avi_events enable row level security;

-- Yazma iki istemci rolüne açık (misafir de girişli de oynar); OKUMA hiçbirine açık değil.
create policy kelime_avi_events_insert_anon on public.kelime_avi_events
  for insert to anon with check (true);
create policy kelime_avi_events_insert_authenticated on public.kelime_avi_events
  for insert to authenticated with check (true);

revoke all on public.kelime_avi_events from anon, authenticated;
grant insert on public.kelime_avi_events to anon, authenticated;
grant select, insert, update, delete on public.kelime_avi_events to service_role;

-- ── ADMIN: Kelime Avı kartı ─────────────────────────────────────────────────
-- Tek jsonb: kutular + günlük seri. Günler İSTANBUL günü. Kişi sayıları BENZERSİZ CİHAZ (anon_id).
-- Bulma oranı = found / (found+missed+left): PAS paydada YOK (seriyi bozmaz, sonuç değil).
create or replace function public.admin_kelime_avi_stats (p_days integer default 30, p_source text default 'prod')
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
    'players',           count(distinct e.anon_id),
    'players_members',   count(distinct e.anon_id) filter (where not e.is_guest),
    'players_guests',    count(distinct e.anon_id) filter (where e.is_guest),
    'rounds',            count(*) filter (where e.result <> 'pass'),
    'found',             count(*) filter (where e.result = 'found'),
    'missed',            count(*) filter (where e.result = 'missed'),
    'left',              count(*) filter (where e.result = 'left'),
    'passes',            count(*) filter (where e.result = 'pass'),
    'avg_guesses_found', round(avg(e.guesses) filter (where e.result = 'found')::numeric, 2),
    'avg_seconds_found', round(avg(e.seconds) filter (where e.result = 'found')::numeric, 1),
    'avg_streak_lost',   round(avg(e.streak_before) filter (where e.result in ('missed', 'left'))::numeric, 2),
    'max_streak',        coalesce(max(e.streak_before + case when e.result = 'found' then 1 else 0 end), 0),
    'daily', coalesce((
      select jsonb_agg(jsonb_build_object('day', d.day, 'players', d.players, 'rounds', d.rounds, 'found', d.found) order by d.day)
      from (
        select (x.created_at at time zone 'Europe/Istanbul')::date as day,
               count(distinct x.anon_id) as players,
               count(*) filter (where x.result <> 'pass') as rounds,
               count(*) filter (where x.result = 'found') as found
        from public.kelime_avi_events x
        where x.created_at >= v_since and x.source = p_source
        group by 1
      ) d
    ), '[]'::jsonb)
  ) into v_out
  from public.kelime_avi_events e
  where e.created_at >= v_since and e.source = p_source;

  return v_out;
end;
$function$;

revoke all on function public.admin_kelime_avi_stats (integer, text) from public, anon;
grant execute on function public.admin_kelime_avi_stats (integer, text) to authenticated, service_role;
