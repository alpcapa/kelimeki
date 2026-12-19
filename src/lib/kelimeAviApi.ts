// Kelimeki — Kelime Avı sonuç ölçümü (15 Aralık 2026, ROADMAP #56). Tablo `kelime_avi_events`
// (migration 20261215085634), admin kartı `admin_kelime_avi_stats`. Port ikizi:
// `mobile/app/lib/src/data/kelime_avi_api.dart`.
import { supabase } from './supabase';
import { CLIENT_PLATFORM } from '../utils/platform';
import { getOrCreateAnonId } from '../utils/visitTracking';
import type { BestRecord } from '../utils/kelimeAvi';

export type KelimeAviResult = 'found' | 'missed' | 'left' | 'pass';

/**
 * Kelime Avı tur sonucunun ANONİM ölçümü. ⚠ Hesap kimliği ve CEVAP KELİMESİ YAZILMAZ
 * (Gizlilik §6 (12)); "girişli miydi" bayrağını sunucu koyar (`is_guest` varsayılanı).
 * `source`: yalnızca kelimeki.com 'prod'. Telemetri asla akışı bozmaz.
 */
export async function logKelimeAviEvent(
  result: KelimeAviResult,
  guesses: number,
  seconds: number,
  streakBefore: number,
): Promise<void> {
  if (!supabase) return;
  const host = typeof location !== 'undefined' ? location.hostname : '';
  const source = host === 'kelimeki.com' || host === 'www.kelimeki.com' ? 'prod' : 'preview';
  try {
    const { error } = await supabase.from('kelime_avi_events').insert({
      anon_id: getOrCreateAnonId(),
      result,
      guesses: Math.max(0, Math.min(6, Math.round(guesses))),
      seconds: Math.max(0, Math.min(300, Math.round(seconds))),
      streak_before: Math.max(0, Math.min(5000, Math.round(streakBefore))),
      source,
      platform: CLIENT_PLATFORM,
      app_version: null,
    });
    if (error) console.error('[Kelimeki] logKelimeAviEvent hatası:', error.message);
  } catch (err) {
    console.error('[Kelimeki] logKelimeAviEvent hatası:', err);
  }
}

// ── Rekor senkronu (ROADMAP #58, 19 Aralık 2026) ─────────────────────────────────────────────────
// Tablo `kelime_avi_stats` (migration 20261219093000); istemci ona DOĞRUDAN erişmez, yalnızca iki RPC.
// Sunucu rekoru yalnızca İLERİ götürür (cihazdaki `isBetterRecord` sırasıyla: seri → ort. tahmin ↓ → süre ↓).
// Hata yutulur (`null`): rekor cihazda zaten duruyor, bir sonraki başarılı çağrı birleştirir (idempotent).
// Port ikizi: `mobile/app/lib/src/data/kelime_avi_api.dart` (`fetchRecord`/`reportRecord`).
interface RecordRow {
  best_streak: number;
  best_avg_guesses: number;
  best_seconds: number;
}

const toBest = (rows: RecordRow[] | null | undefined): BestRecord | null => {
  const r = rows?.[0];
  return r ? { streak: r.best_streak ?? 0, avgGuesses: r.best_avg_guesses ?? 0, seconds: r.best_seconds ?? 0 } : null;
};

/** Hesapta rekor yoksa (satır yok) `null` döner — "ağ hatası" ile aynı sonuç: cihaz değeri geçerli kalır. */
export async function fetchKelimeAviRecord(): Promise<BestRecord | null> {
  if (!supabase) return null;
  try {
    const { data, error } = await supabase.rpc('kelime_avi_get');
    if (error) return null;
    return toBest(data as RecordRow[] | null);
  } catch {
    return null;
  }
}

export async function reportKelimeAviRecord(best: BestRecord): Promise<BestRecord | null> {
  if (!supabase || best.streak <= 0) return null;
  try {
    const { data, error } = await supabase.rpc('kelime_avi_report', {
      p_streak: best.streak,
      p_avg_guesses: best.avgGuesses,
      p_seconds: best.seconds,
    });
    if (error) return null;
    return toBest(data as RecordRow[] | null);
  } catch {
    return null;
  }
}
