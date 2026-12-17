-- Code review (16 Ara 2026): _km_shadow_check SECURITY DEFINER idi ve anon + authenticated
-- EXECUTE'a sahipti; gövdede yetki kontrolü yok → herkes parite ölçüm tablolarına
-- (move_shadow_coverage / move_shadow_diffs) satır yazabilirdi. Tek çağıran submit_move
-- (SECURITY DEFINER, owner postgres) — sahibin yetkisi etkilenmez. Emsal: _finish_online_game_records.
revoke execute on function public._km_shadow_check(uuid,integer,integer,jsonb,jsonb,jsonb,integer,jsonb,jsonb,jsonb)
  from public, anon, authenticated;
