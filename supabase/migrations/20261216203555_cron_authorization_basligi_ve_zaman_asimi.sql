-- 5 cron isi: Authorization: Bearer <vault 'cron_secret'> + 60 sn zaman asimi.
-- Fonksiyonlar bu asamada basliga HENUZ bakmiyor (CRON_SECRET tanimsiz) -> davranis ayni.
-- Sir degeri bu dosyada YOK; vault.secrets icinde 'cron_secret' adiyla duruyor
-- (vault.create_secret ile elle olusturuldu; deger kimseye gosterilmedi).
-- Geri alma: her isin command'ini eski haline (headers yalniz Content-Type, timeout yok) cron.alter_job ile dondur.
do $$
declare
  r record;
  v_hdr constant text := $h$jsonb_build_object('Content-Type','application/json','Authorization','Bearer '||(select decrypted_secret from vault.decrypted_secrets where name='cron_secret'))$h$;
begin
  for r in select * from (values
    (1, 'notify-deadline-warnings', '{}'),
    (2, 'notify-friend-request-reminders', '{}'),
    (3, 'sweep-unconfirmed-accounts', '{}'),
    (4, 'notify-admin-alerts', '{"mode": "scan"}'),
    (5, 'notify-admin-alerts', '{"mode": "daily"}')
  ) as t(jobid, fn, body)
  loop
    perform cron.alter_job(
      job_id := r.jobid,
      command := format($c$
  select net.http_post(
    url := 'https://xvqlizifakkkoqahaxsg.supabase.co/functions/v1/%s',
    headers := %s,
    body := '%s'::jsonb,
    timeout_milliseconds := 60000
  );
  $c$, r.fn, v_hdr, r.body)
    );
  end loop;
end $$;
