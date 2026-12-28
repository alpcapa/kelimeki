-- `reminder_events.card`: oyun sonu izin kartı için 'son' değeri (ROADMAP #46).
--
-- ⚠ Kart listesi İKİ YERDE: aşağıdaki check ↔
-- `mobile/app/lib/src/data/reminder_events.dart` → `kReminderCards`
-- (`test/reminder_events_parity_test.dart` karşılaştırır). Yalnızca GENİŞLETİR;
-- sahadaki sürümler etkilenmez.
alter table public.reminder_events drop constraint reminder_events_card_check;
alter table public.reminder_events add constraint reminder_events_card_check
  check (card is null or card in ('izin','ayar','son'));
