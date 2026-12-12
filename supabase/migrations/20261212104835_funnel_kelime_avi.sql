-- Huni v2'ye `kelime_avi` olayı — ROADMAP #54 (12 Aralık 2026, kullanıcı: "Ölçümü ekle, funnel_events ile").
--
-- Sözleşme: `kelime_avi` = bu cihazda ilk Kelime Avı turunun BAŞLATILMASI (intro'daki
-- "Başla"). CİHAZ BAŞINA BİR KEZ (kısmi unique index; ikinci çağrı `on conflict do nothing`
-- ile no-op). Sonuç (bulundu/kaçtı) ve tur sayısı bu tabloda YOK — `funnel_events` günlük
-- cihaz olaylarını tutar; tur ölçümü gerekirse `hamle_avi_events` gibi ayrı bir tablo (ayrı karar).
--
-- YAYIN SIRASI: sunucu ÖNCE (bu dosya). Eski istemci bu adı göndermez → hiçbir şey değişmez.
-- İstemciler (web + port) gizlilik metni (Gizlilik §6) maddesiyle BİRLİKTE 1.1.9 treninde gider
-- (`move_5` istemci PR'ı #1034 ile aynı tren).
--
-- ⚠ OLAY LİSTESİ ÜÇ YERDE: CHECK + `v_events` ↔ `src/utils/funnelEvents.ts` ↔ portun
-- `kFunnelEvents`. İstemci listesi sunucununkinin ÖN EKİ olmak zorunda (`verify-funnel-events`):
-- sunucu sırası `..., 'move_5', 'kelime_avi'`.

-- ── Tablo kısıtı ───────────────────────────────────────────────────────────
alter table public.funnel_events drop constraint funnel_events_event_check;
alter table public.funnel_events
  add constraint funnel_events_event_check
  check (event in ('land', 'visit', 'signup', 'game_start', 'game_finish', 'move_5', 'kelime_avi'));

create unique index if not exists funnel_events_kelime_avi_uq
  on public.funnel_events (anon_id) where event = 'kelime_avi';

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
  v_events constant text[] := array['land', 'visit', 'signup', 'game_start', 'game_finish', 'move_5', 'kelime_avi'];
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

-- ── ADMIN: Huni v2'ye `kelime_avi` sütunu (moved5 korunur) ──────────────────────────────────────
-- `kelime_avi` = kohortta Kelime Avı'nı en az bir kez BAŞLATAN CİHAZ (≤ land). Dönüş tipi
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
    moved5         bigint,
    kelime_avi     bigint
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
           coalesce(bool_or(f.event = 'kelime_avi'), false)                as ka,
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
         count(*) filter (where e.m5)::bigint,
         count(*) filter (where e.ka)::bigint
  from c
  join e on e.anon_id = c.anon_id
  left join m on c.platform = 'web' and m.ch = c.channel
  group by c.platform, c.channel
  order by count(*) desc, c.platform, c.channel;
end;
$function$;

revoke all on function public.admin_funnel (integer, text) from public, anon;
grant execute on function public.admin_funnel (integer, text) to authenticated, service_role;
