-- Huni v2'ye `hamle_avi` + `harf_agi` sütunları (30 Aralık 2026, kullanıcı: "Hamle Avı ve Harf Ağı
-- kolonlarını ekle"). `admin_funnel` yalnızca OKUMA tarafında değişir: yeni olay/istemci YOK.
-- Kaynak, iki oyunun zaten yazılan anonim tur tabloları (`hamle_avi_events` 3 Kas,
-- `harf_agi_events` 16 Aralık 2026'dan beri) — kohorta `anon_id` ile bağlanır, geçmişe dönük dolar.
-- Sayım: kohortta SONUCU KAYDEDİLEN en az bir turu olan cihaz (≤ land), yalnızca `source='prod'`.
-- ⚠ `kelime_avi` sütunu FARKLI ölçer (`funnel_events`, ilk BAŞLATMA).
-- Dönüş tipi değişti → DROP + CREATE; grant'ler öncesiyle aynı (anon YOK).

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
    kelime_avi     bigint,
    hamle_avi      bigint,
    harf_agi       bigint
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
  -- Mini oyunu oynayan CİHAZLAR (anonim tur tabloları, aynı `anon_id`).
  ha as (
    select distinct h.anon_id from public.hamle_avi_events h where h.source = 'prod'
  ),
  hg as (
    select distinct g.anon_id from public.harf_agi_events g where g.source = 'prod'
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
         count(*) filter (where e.ka)::bigint,
         count(ha.anon_id)::bigint,
         count(hg.anon_id)::bigint
  from c
  join e on e.anon_id = c.anon_id
  left join ha on ha.anon_id = c.anon_id
  left join hg on hg.anon_id = c.anon_id
  left join m on c.platform = 'web' and m.ch = c.channel
  group by c.platform, c.channel
  order by count(*) desc, c.platform, c.channel;
end;
$function$;

revoke all on function public.admin_funnel (integer, text) from public, anon;
grant execute on function public.admin_funnel (integer, text) to authenticated, service_role;
