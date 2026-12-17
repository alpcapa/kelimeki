-- games tablosu iç tutarlılık kontrolü — SALT OKUMA (yalnız select).
-- Neden: `games` INSERT'i istemci beyanına güveniyor (yerel/YZ oyun sonucu
-- istemcide hesaplanır); skor şişirme riski KABUL EDİLDİ (ROADMAP, 17 Ara 2026).
-- Bu kontrol kaba sahteciliği yakalar; tutarlı bir `moves` uyduranı yalnız
-- replay yakalar (yapılmadı). Periyodik koşu: ayda bir (zamanlanmış görev).
-- Şema: games.moves  = [{turn, player, points, words, wordScores}]
--       games.players = [{name, is_ai, score, colorIndex, surrendered}]
-- Çalıştırma: Supabase SQL Editor ya da MCP execute_sql; üç sorgu AYRI koşulur.
-- Beklenen: A'da sert kuralların hepsi 0; resid_max <= 0. Sonuçları
-- ROADMAP'e tek satır yaz (bkz. "games INSERT skor şişirme: KABUL EDİLDİ").

-- ── A) Sert kurallar + dağılım ─────────────────────────────────────────
with g as (
  select id, user_id, created_at, player_score, result, turn_count, move_count,
         player_count, surrendered, online_game_id,
         case when jsonb_typeof(moves)='array'   then moves   end mv,
         case when jsonb_typeof(players)='array' then players end pl
  from public.games),
p as (select g.id, sum((e->>'score')::int) tot,
             bool_or((e->>'score')::int = g.player_score) has_self,
             count(*) filter (where (e->>'score')::int >= g.player_score) n_ge,
             count(*) filter (where (e->>'score')::int >  g.player_score) n_gt
      from g, jsonb_array_elements(g.pl) e group by g.id, g.player_score),
m as (select g.id, sum((e->>'points')::int) pts, count(*) n
      from g, jsonb_array_elements(g.mv) e group by g.id),
j as (select g.*, p.tot, p.has_self, p.n_ge, p.n_gt, m.pts, m.n,
             (p.tot - m.pts) as resid
      from g left join p using(id) left join m using(id))
select
  count(*)                                                   as toplam,
  count(*) filter (where mv is null)                         as moves_yok,
  count(*) filter (where pl is null)                         as players_yok,
  count(*) filter (where has_self is false)                  as player_score_players_icinde_yok,
  count(*) filter (where result='win'  and not surrendered and n_gt > 0)            as win_ama_baskasi_daha_yuksek,
  count(*) filter (where result='lose' and not surrendered and player_count>1 and n_ge = 1) as lose_ama_tek_en_yuksek,
  count(*) filter (where move_count > n)                     as move_count_hamle_sayisindan_fazla,
  count(*) filter (where pts is not null and not surrendered and resid > 0) as skorlar_hamle_toplamini_asiyor,
  max(resid)    filter (where not surrendered)               as resid_max,
  max(player_score)                                          as en_yuksek_player_score,
  percentile_cont(0.99) within group (order by player_score) as player_score_p99
from j;

-- ── B) Hız / hacim sinyalleri (kanıt değil, ipucu) ─────────────────────
with x as (
  select user_id, created_at, turn_count,
         extract(epoch from created_at - lag(created_at) over (partition by user_id order by created_at)) gap_sn
  from public.games where user_id is not null)
select 'hizli_ardisik_20+_tur' as sinyal, count(*) as adet, count(distinct user_id) as kullanici
from x where gap_sn < 90 and turn_count >= 20
union all
select 'ayni_kullanici_gunde_10+_oyun', count(*), count(distinct user_id)
from (select user_id, created_at::date d from public.games where user_id is not null
      group by 1,2 having count(*) >= 10) t;

-- ── C) Sapmalı satırları listele (A/B'de ihlal çıkarsa) ────────────────
-- Σskor > Σhamle puanı = şişirme izi. Teslim olanlar hariç (skoru sıfırlanır).
select g.id, g.user_id, g.created_at, g.player_score, g.result, g.turn_count, g.platform,
       (select sum((e->>'score')::int)  from jsonb_array_elements(g.players) e) as skor_toplam,
       (select sum((e->>'points')::int) from jsonb_array_elements(g.moves)   e) as hamle_toplam
from public.games g
where jsonb_typeof(g.moves)='array' and jsonb_typeof(g.players)='array'
  and not g.surrendered
  and (select sum((e->>'score')::int)  from jsonb_array_elements(g.players) e)
    > (select sum((e->>'points')::int) from jsonb_array_elements(g.moves)   e)
order by g.created_at desc limit 50;
