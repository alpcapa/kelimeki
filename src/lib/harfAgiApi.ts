// Kelimeki — Harf Ağı tur sonucu ölçümü (15 Aralık 2026, ROADMAP #57). Tablo `harf_agi_events`
// (migration 20261215165236), admin kartı `admin_harf_agi_stats`. Kalıp: `kelimeAviApi.ts`.
// Port ikizi: `mobile/app/lib/src/data/harf_agi_api.dart`.
import { supabase } from './supabase';
import { CLIENT_PLATFORM } from '../utils/platform';
import { getOrCreateAnonId } from '../utils/visitTracking';

/** `time` süre doldu · `finish` BİTİR · `left` tur sürerken ÇIKILDI (puan sayılmaz). */
export type HarfAgiResult = 'time' | 'finish' | 'left';

export interface HarfAgiEventInput {
  result: HarfAgiResult;
  size: 4 | 5;
  words: number;
  score: number;
  longest: number;
  totalWords: number;
  seconds: number;
  newRecord: boolean;
}

const clamp = (n: number, max: number) => Math.max(0, Math.min(max, Math.round(n)));

/**
 * Harf Ağı tur sonucunun ANONİM ölçümü. ⚠ Hesap kimliği, bulunan KELİMELER ve tahta harfleri YAZILMAZ
 * (Gizlilik §6 (13)); "girişli miydi" bayrağını sunucu koyar (`is_guest` varsayılanı). Sınırlar sunucu
 * kısıtlarıyla aynı. `source`: yalnızca kelimeki.com 'prod'. Telemetri asla akışı bozmaz.
 */
export async function logHarfAgiEvent(e: HarfAgiEventInput): Promise<void> {
  if (!supabase) return;
  const host = typeof location !== 'undefined' ? location.hostname : '';
  const source = host === 'kelimeki.com' || host === 'www.kelimeki.com' ? 'prod' : 'preview';
  try {
    const { error } = await supabase.from('harf_agi_events').insert({
      anon_id: getOrCreateAnonId(),
      size: e.size,
      result: e.result,
      words: clamp(e.words, 2000),
      score: clamp(e.score, 20000),
      longest: clamp(e.longest, 25),
      total_words: clamp(e.totalWords, 5000),
      seconds: clamp(e.seconds, 300),
      new_record: e.newRecord,
      source,
      platform: CLIENT_PLATFORM,
      app_version: null,
    });
    if (error) console.error('[Kelimeki] logHarfAgiEvent hatası:', error.message);
  } catch (err) {
    console.error('[Kelimeki] logHarfAgiEvent hatası:', err);
  }
}
