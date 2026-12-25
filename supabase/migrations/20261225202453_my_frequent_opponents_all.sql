-- Arkadaş şeridi artık TÜM arkadaşları gösteriyor (25 Aralık 2026, kullanıcı:
-- "en çok oynanandan aza, hiç oynanmamışlar alfabetik"). Bu yüzden 90 günlük
-- pencere kalktı ve üst sınır 10 -> 1000. İmza ve dönüş tipi AYNI: eski
-- istemciler p_limit=5 göndermeye devam eder. Hiç oynanmamışlar dönmez;
-- onları istemci alfabetik ekler.
create or replace function public.my_frequent_opponents(p_limit int default 5)
returns table(friend_id uuid, games int, last_played timestamptz)
language sql
security definer
set search_path = public
stable
as $$
  select (s->>'user_id')::uuid as friend_id,
         count(*)::int as games,
         max(g.created_at) as last_played
  from public.online_games g
  cross join lateral jsonb_array_elements(g.slots) s
  where auth.uid() is not null
    and g.status in ('active', 'finished')
    and g.slots @> jsonb_build_array(jsonb_build_object('type', 'human', 'user_id', auth.uid()))
    and s->>'type' = 'human'
    and (s->>'user_id')::uuid <> auth.uid()
    and exists (
      select 1 from public.friend_requests fr
      where fr.status = 'accepted'
        and ((fr.user_id = auth.uid() and fr.friend_id = (s->>'user_id')::uuid)
          or (fr.friend_id = auth.uid() and fr.user_id = (s->>'user_id')::uuid))
    )
  group by 1
  order by 2 desc, 3 desc
  limit least(greatest(coalesce(p_limit, 5), 1), 1000);
$$;

revoke all on function public.my_frequent_opponents(int) from public, anon;
grant execute on function public.my_frequent_opponents(int) to authenticated;
