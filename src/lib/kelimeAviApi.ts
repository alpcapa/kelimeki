// Kelimeki — Kelime Avı sonuç ölçümü (15 Aralık 2026, ROADMAP #56). Tablo `kelime_avi_events`
// (migration 20261215085634), admin kartı `admin_kelime_avi_stats`. Port ikizi:
// `mobile/app/lib/src/data/kelime_avi_api.dart`.
import { supabase } from './supabase';
import { CLIENT_PLATFORM } from '../utils/platform';
import { getOrCreateAnonId } from '../utils/visitTracking';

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
