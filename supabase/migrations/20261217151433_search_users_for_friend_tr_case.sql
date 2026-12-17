-- Arkadaş araması Türkçe büyük/küçük harf kuralıyla (17 Aralık 2026,
-- hata avı 2. tur HA2-S1, ROADMAP.md).
--
-- Önceki gövde `ilike` kullanıyordu; veritabanı `en_US.UTF-8`, yani `ilike`
-- Türkçe DEĞİL: `lower('İ')` iki karakter (`i` + birleşik nokta), `lower('I')`
-- = `i` (ı değil). Ölçüldü: `'İlker' ilike '%ilk%'` → false,
-- `'IŞIK' ilike '%ışık%'` → false. Canlıda takma adında büyük İ/I olan
-- 6 profilin 6'sı kendi takma adının küçük harfli hâliyle bulunamıyordu.
--
-- Düzeltme: iki taraf da `public.tr_lower` (İ→i, I→ı, sonra lower) ile
-- küçültülüp `like` ile karşılaştırılır — `check_nickname_available` /
-- `nickname_status` ile aynı yardımcı. Sorgudaki `\`, `%`, `_` kaçırılır
-- (önceden `%`/`_` joker gibi davranıyordu).
--
-- İmza ve dönüş tipi AYNI → `create or replace` yeter, grant'ler korunur
-- (authenticated + service_role; anon YOK — öncesi ve sonrası proacl okundu).
-- Web/port/kurulu sürümler etkilenmez.
create or replace function public.search_users_for_friend(p_query text)
 returns table(id uuid, name text, avatar_url text, relation text)
 language plpgsql
 stable security definer
 set search_path to 'public'
as $function$
declare
  v_q text;   -- ham sorgu (önceki davranış: ilk üç alan kırpılmadan aranıyordu)
  v_qt text;  -- kırpılmış sorgu ("ad soyad" birleşimi için)
begin
  if auth.uid() is null then
    raise exception 'Oturum açık değil.';
  end if;
  if length(trim(p_query)) < 2 then
    return;
  end if;

  v_q := replace(replace(replace(public.tr_lower(p_query), '\', '\\'), '%', '\%'), '_', '\_');
  v_qt := replace(replace(replace(public.tr_lower(trim(p_query)), '\', '\\'), '%', '\%'), '_', '\_');

  return query
    select d.id, d.name, d.avatar_url, d.relation
    from (
      select distinct on (p.id)
        p.id,
        coalesce(p.display_name, p.first_name) as name,
        p.avatar_url,
        case
          when fr.status = 'accepted' then 'accepted'
          when fr.user_id = auth.uid() then 'pending_outgoing'
          when fr.friend_id = auth.uid() then 'pending_incoming'
          else null
        end as relation
      from public.profiles p
      left join public.friend_requests fr
        on (fr.user_id = auth.uid() and fr.friend_id = p.id)
        or (fr.user_id = p.id and fr.friend_id = auth.uid())
      where p.id <> auth.uid()
        and (
          public.tr_lower(p.display_name) like '%' || v_q || '%'
          or public.tr_lower(p.first_name) like '%' || v_q || '%'
          or public.tr_lower(p.last_name) like '%' || v_q || '%'
          or public.tr_lower(p.first_name || ' ' || p.last_name) like '%' || v_qt || '%'
        )
      order by p.id, (fr.status = 'accepted') desc nulls last, fr.created_at, fr.user_id
    ) d
    order by d.name, d.id
    limit 20;
end;
$function$;
