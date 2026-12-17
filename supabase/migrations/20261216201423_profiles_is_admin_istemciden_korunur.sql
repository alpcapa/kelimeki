-- Code review (16 Ara 2026): profiles.is_admin istemci rolleri (authenticated/anon) için UPDATE'e
-- açıktı ve profiles_update_self politikası kolona bakmıyordu → kullanıcı kendini yönetici yapabilirdi.
-- İstemci rolleri bu kolonu DEĞİŞTİREMEZ (UPDATE'te eski değer korunur, INSERT'te false).
-- postgres / service_role / SECURITY DEFINER fonksiyonlar (current_user = sahip) etkilenmez.
-- Geri alma: drop trigger trg_keep_profile_is_admin on public.profiles;
create or replace function public.keep_profile_is_admin() returns trigger
language plpgsql set search_path = public as $f$
begin
  if current_user in ('authenticated','anon') then
    if tg_op = 'INSERT' then
      new.is_admin := false;
    else
      new.is_admin := old.is_admin;
    end if;
  end if;
  return new;
end $f$;

drop trigger if exists trg_keep_profile_is_admin on public.profiles;
create trigger trg_keep_profile_is_admin before insert or update on public.profiles
  for each row execute function public.keep_profile_is_admin();
