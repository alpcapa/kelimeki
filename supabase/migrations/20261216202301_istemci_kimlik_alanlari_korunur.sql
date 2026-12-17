-- friend_requests / game_invites / online_games: istemci rolleri (authenticated, anon)
-- kimlik ve cekirdek alanlari UPDATE ile degistiremez. SECURITY INVOKER; definer RPC'ler
-- (current_user = postgres) ve service_role etkilenmez.
-- Geri alma:
--   drop trigger trg_keep_friend_request_identity on public.friend_requests;
--   drop trigger trg_keep_game_invite_identity on public.game_invites;
--   drop trigger trg_keep_online_game_core on public.online_games;

create or replace function public.keep_friend_request_identity() returns trigger language plpgsql set search_path = public as $f$
begin
  if current_user in ('authenticated','anon') then
    new.user_id := old.user_id; new.friend_id := old.friend_id; new.created_at := old.created_at;
  end if;
  return new;
end $f$;
create trigger trg_keep_friend_request_identity before update on public.friend_requests for each row execute function public.keep_friend_request_identity();

create or replace function public.keep_game_invite_identity() returns trigger language plpgsql set search_path = public as $f$
begin
  if current_user in ('authenticated','anon') then
    new.id := old.id; new.online_game_id := old.online_game_id; new.invitee_id := old.invitee_id; new.created_at := old.created_at;
  end if;
  return new;
end $f$;
create trigger trg_keep_game_invite_identity before update on public.game_invites for each row execute function public.keep_game_invite_identity();

create or replace function public.keep_online_game_core() returns trigger language plpgsql set search_path = public as $f$
begin
  if current_user in ('authenticated','anon') then
    new.status := old.status; new.slots := old.slots; new.player_count := old.player_count;
    new.created_by := old.created_by; new.listing := old.listing;
  end if;
  return new;
end $f$;
create trigger trg_keep_online_game_core before update on public.online_games for each row execute function public.keep_online_game_core();
