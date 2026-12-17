-- notify-your-turn cagrilari: (1) Authorization: Bearer <vault 'cron_secret'> (fonksiyon henuz
-- basliga BAKMIYOR -> davranis ayni; kapi sonraki adimda), (2) net.http_post HATA YAKALAR:
-- bildirim arizasi submit_move'un transaction'ini (hamleyi) ARTIK dusurmez.
-- Govde, onceki surumle BIREBIR ayni; yalniz header + exception blogu eklendi.
-- Geri alma: onceki iki fonksiyon tanimi (20260830194913 ve 20261004101213 migration'lari).

create or replace function public._notify_your_turn()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_slot jsonb;
  v_target uuid;
begin
  -- Oyun bittiyse "sıra" yok. (submit_move bitişte current'ı yine ilerletir
  -- ve online_games.status'u AYNI transaction'da SONRA günceller — o yüzden
  -- karar status'tan değil NEW.is_game_over'dan okunuyor.)
  if new.is_game_over then
    return new;
  end if;
  -- `update of current` kolon listesi değeri DEĞİŞMEDEN de tetiklenir
  -- (Postgres, SET listesine bakar) — check_turn_timeout'un
  -- `v_next := v_current` dalı bu satırla eleniyor.
  if new.current = old.current then
    return new;
  end if;

  select og.slots -> new.current into v_slot
  from public.online_games og
  where og.id = new.online_game_id and og.status = 'active';

  -- Koltuk YZ ise, oyun aktif değilse ya da kurucu hesabını silmişse
  -- (user_id null — account-deletion kaskadı) sessizce çık.
  if v_slot is null or v_slot->>'type' <> 'human' then
    return new;
  end if;
  v_target := nullif(v_slot->>'user_id', '')::uuid;
  if v_target is null then
    return new;
  end if;

  -- Spam bastırması (yukarıdaki tuzak b).
  if exists (
    select 1 from public.online_game_moves m
    where m.online_game_id = new.online_game_id
      and m.player_user_id = v_target
      and m.created_at > now() - interval '10 minutes'
  ) then
    return new;
  end if;

  -- Bildirim hatası HAMLEYİ düşürmemeli (bkz. dosya başlığı).
  begin
    perform net.http_post(
      url := 'https://xvqlizifakkkoqahaxsg.supabase.co/functions/v1/notify-your-turn',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')
      ),
      body := jsonb_build_object('online_game_id', new.online_game_id)
    );
  exception when others then
    null;
  end;

  return new;
end;
$function$;

create or replace function public._notify_game_started()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
begin
  if new.is_game_over then
    return new;
  end if;
  if not exists (
    select 1 from public.online_games og
    where og.id = new.online_game_id and og.status = 'active'
  ) then
    return new;
  end if;

  -- Bildirim hatası oyunun BAŞLAMASINI düşürmemeli (bkz. dosya başlığı).
  begin
    perform net.http_post(
      url := 'https://xvqlizifakkkoqahaxsg.supabase.co/functions/v1/notify-your-turn',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'cron_secret')
      ),
      body := jsonb_build_object('online_game_id', new.online_game_id, 'started', true)
    );
  exception when others then
    null;
  end;
  return new;
end;
$function$;
