-- Huni v2'ye `move_5` (5. hamle) olayı — ROADMAP #52 (11 Aralık 2026).
--
-- Neden: uygulamada `game_start` ile `game_finish` arası KÖR. Oyuna girip
-- bırakan ile oynamayı sürdüren ayırt edilemiyor; bitirme kötü ölçüt (oyun
-- uzun). Web'de aynı ad zaten Ziyaretçi Yolculuğu'nda (`web_sessions`) var,
-- ama o yalnızca web misafirini görüyor.
--
-- Sözleşme: `move_5` = bir yerel oyunda insan oyuncunun 5. hamlesi; kayıttan
-- devam ettirilen oyun da sayılır ama yalnızca o açılışta YENİ bir insan
-- hamlesi yapılınca. CİHAZ BAŞINA BİR KEZ (aşağıdaki kısmi unique index;
-- ikinci çağrı `on conflict do nothing` ile no-op). Ayrıntı: funnel-v2.md.
--
-- YAYIN SIRASI: sunucu ÖNCE (bu dosya). Eski istemci bu adı hiç
-- göndermediği için hiçbir şey değişmez. İstemciler (web + port) gizlilik
-- metninin (10) numaralı maddesiyle BİRLİKTE 1.1.9 treninde gider:
-- `legal_text_test.dart` web↔port metnini birebir kilitliyor, yani metin
-- iki tarafta aynı PR'da değişmek zorunda.
--
-- ⚠ OLAY LİSTESİ ÜÇ YERDE: aşağıdaki CHECK + `v_events` ↔
-- `src/utils/funnelEvents.ts` (`FUNNEL_EVENTS`) ↔ portun `kFunnelEvents`.
-- `npm run verify-funnel-events` ve `funnel_events_parity_test.dart` artık
-- BU dosyayı okuyor (ilk migration'ı değil).

-- ── Tablo kısıtı ───────────────────────────────────────────────────────────
alter table public.funnel_events drop constraint funnel_events_event_check;
alter table public.funnel_events
  add constraint funnel_events_event_check
  check (event in ('land', 'visit', 'signup', 'game_start', 'game_finish', 'move_5'));

create unique index if not exists funnel_events_move5_uq
  on public.funnel_events (anon_id) where event = 'move_5';

-- ── İSTEMCİ: olay yaz (imza AYNI → create or replace yeter, grant'ler kalır) ─
create or replace function public.log_funnel_event (
  p_anon_id     uuid,
  p_platform    text,
  p_event       text,
  p_channel     text default null,
  p_app_version text default null
)
  returns void
  language plpgsql
  security definer
  set search_path to 'public'
  as $function$
declare
  v_day constant date := (now() at time zone 'Europe/Istanbul')::date;
  v_events constant text[] := array['land', 'visit', 'signup', 'game_start', 'game_finish', 'move_5'];
  v_platforms constant text[] := array['web', 'ios', 'android'];
  v_channel text;
begin
  if p_anon_id is null
     or not coalesce(p_event = any (v_events), false)
     or not coalesce(p_platform = any (v_platforms), false) then
    return;
  end if;

  if (select count(*) from public.funnel_events f
       where f.anon_id = p_anon_id and f.day = v_day) >= 200 then
    return;
  end if;

  if p_event = 'land' then
    v_channel := coalesce(nullif(left(lower(btrim(p_channel)), 40), ''), 'bilinmiyor');
  end if;

  insert into public.funnel_events (anon_id, platform, event, channel, day, app_version)
  values (p_anon_id, p_platform, p_event, v_channel, v_day, nullif(left(btrim(p_app_version), 32), ''))
  on conflict do nothing;
end;
$function$;

revoke all on function public.log_funnel_event (uuid, text, text, text, text) from public;
grant execute on function public.log_funnel_event (uuid, text, text, text, text) to anon, authenticated, service_role;

-- ── ADMIN: Huni v2'ye `moved5` sütunu ──────────────────────────────────────
-- = kohortta en az bir oyunda 5. hamleye ulaşan CİHAZ (≤ started). Dönüş tipi
-- değişti → DROP + CREATE; grant'ler öncesiyle aynı (authenticated +
-- service_role, anon YOK — uygulandıktan sonra `proacl` okundu).
drop function if exists public.admin_funnel (integer, text);

create function public.admin_funnel (p_days integer default 30, p_platform text default null)
  returns table (
    platform       text,
    channel        text,
    land           bigint,
    returned       bigint,
    signed_up      bigint,
    started        bigint,
    finished       bigint,
    games_started  bigint,
    games_finished bigint,
    store          bigint,
    store_devices  bigint,
    moved5         bigint
  )
  language plpgsql
  stable
  security definer
  set search_path to 'public'
  as $function$
#variable_conflict use_column
declare
  v_since constant date :=
    (now() at time zone 'Europe/Istanbul')::date - (greatest(coalesce(p_days, 30), 1) - 1);
begin
  if not public.is_admin() then
    raise exception 'Yetkisiz erişim.';
  end if;

  return query
  with c as (
    select l.anon_id, l.platform, l.channel, l.day
    from public.funnel_events l
    where l.event = 'land'
      and l.day >= v_since
      and (p_platform is null or l.platform = p_platform)
  ),
  -- Mağazaya giden CİHAZLAR: `anon_id`li oturumlar (18 Ekim 2026'dan beri).
  sd as (
    select distinct ws.anon_id
    from public.web_sessions ws
    where ws.anon_id is not null
      and ws.created_at >= (v_since::timestamp at time zone 'Europe/Istanbul')
      and 'store' = any (ws.steps)
  ),
  e as (
    select c.anon_id,
           coalesce(bool_or(f.event = 'visit' and f.day > c.day), false) as ret,
           coalesce(bool_or(f.event = 'signup'), false)                    as su,
           count(f.anon_id) filter (where f.event = 'game_start')          as gs,
           count(f.anon_id) filter (where f.event = 'game_finish')         as gf,
           coalesce(bool_or(f.event = 'move_5'), false)                    as m5,
           (c.anon_id in (select s.anon_id from sd s))                     as st
    from c
    left join public.funnel_events f
      on f.anon_id = c.anon_id and f.event <> 'land'
    group by c.anon_id
  ),
  m as (
    select coalesce(nullif(lower(btrim(ws.utm_source)), ''), 'direkt') as ch,
           count(*)::bigint as n
    from public.web_sessions ws
    where ws.created_at >= (v_since::timestamp at time zone 'Europe/Istanbul')
      and 'store' = any (ws.steps)
    group by 1
  )
  select c.platform,
         c.channel,
         count(*)::bigint,
         count(*) filter (where e.ret)::bigint,
         count(*) filter (where e.su)::bigint,
         count(*) filter (where e.gs > 0)::bigint,
         count(*) filter (where e.gf > 0)::bigint,
         coalesce(sum(e.gs), 0)::bigint,
         coalesce(sum(e.gf), 0)::bigint,
         coalesce(max(m.n), 0)::bigint,
         count(*) filter (where e.st)::bigint,
         count(*) filter (where e.m5)::bigint
  from c
  join e on e.anon_id = c.anon_id
  left join m on c.platform = 'web' and m.ch = c.channel
  group by c.platform, c.channel
  order by count(*) desc, c.platform, c.channel;
end;
$function$;

revoke all on function public.admin_funnel (integer, text) from public, anon;
grant execute on function public.admin_funnel (integer, text) to authenticated, service_role;
