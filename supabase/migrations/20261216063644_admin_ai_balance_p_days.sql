-- YZ Dengesi paneline "Son 30 gün / Tümü" penceresi (16 Aralık 2026,
-- kullanıcı isteği: "hep tüm zamanlar verisi göreceğiz" — 2 Kasım'daki Kolay
-- ayar değişikliği eski oyunlarla karışıyor, panel %55 gösterirken şimdiki
-- ayar %35 idi; bkz. docs/decisions/ai-levels.md §9).
--
-- `p_days` null → tüm zamanlar (eski davranış, bayt-eş); sayı → son N gün.
-- Parametre EKLENDİĞİ için `create or replace` YETMEZ: eski imza yan yana
-- kalır. drop + create; grant'ler elle (anon YOK, öncesiyle aynı:
-- postgres + authenticated + service_role).
drop function if exists public.admin_ai_balance();

create function public.admin_ai_balance(p_days integer default null)
returns table(
  players integer,
  games bigint,
  wins bigint,
  ties bigint,
  losses bigint,
  second_places bigint,
  ai_level text
)
language plpgsql
stable
security definer
set search_path to 'public', 'auth'
as $function$
begin
  if not public.is_admin () then
    raise exception 'Yetkisiz erişim.';
  end if;

  return query
  select
    g.player_count as players,
    count(*) as games,
    count(*) filter (where g.result = 'win') as wins,
    count(*) filter (where g.result = 'tie') as ties,
    count(*) filter (where g.result = 'lose') as losses,
    count(*) filter (where g.rank = 2) as second_places,
    coalesce(g.ai_level, 'normal') as ai_level
  from public.games g
  where g.online_game_id is null
    and not g.surrendered
    and (p_days is null or g.created_at >= now() - make_interval(days => p_days))
  group by g.player_count, coalesce(g.ai_level, 'normal')
  order by g.player_count, coalesce(g.ai_level, 'normal');
end;
$function$;

revoke all on function public.admin_ai_balance(integer) from public, anon;
grant execute on function public.admin_ai_balance(integer) to authenticated, service_role;
