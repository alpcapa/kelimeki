// Kelimeki — admin paneli: üyeler ve oyun istatistikleri
import { Fragment, useEffect, useMemo, useRef, useState, type ReactNode } from 'react';
import { createPortal } from 'react-dom';
import {
  fetchAdminMembers,
  fetchAdminUserActivitySeries,
  fetchAdminGameActivitySeries,
  fetchAdminGameDurationSummary,
  fetchAdminGameMix,
  fetchAdminEngagementTotals,
  fetchAdminAiBalance,
  fetchAdminFriendTotals,
  fetchAdminActivePlayersSeries,
  fetchAdminRetentionCohorts,
  fetchAdminActivationStats,
  fetchAdminActiveHours,
  fetchAdminActiveDays,
  fetchAdminMemberQuality,
  fetchAdminFunnel,
  fetchAdminSignupFunnel,
  fetchAdminWebJourney,
  fetchAdminTutorialFunnel,
  fetchAdminHamleAviStats,
  fetchAdminKelimeAviStats,
  fetchAdminHarfAgiStats,
  fetchAdminDeviceBreakdown,
  fetchAdminDeviceModelBreakdown,
  fetchAdminDeviceModelOsBreakdown,
  fetchAdminOsVersionBreakdown,
  fetchAdminAppVersionBreakdown,
  fetchAdminPushVersionBreakdown,
  fetchAdminClientErrors,
  fetchAdminFeedback,
  fetchSupportInboxUnseenCount,
  markSupportInboxSeen,
  markFeedbackHandled,
  deleteFeedback,
  sendFeedbackReply,
  fetchAdminChatReports,
  markChatReportHandled,
  setUserBanned,
} from '../lib/api';
import { HAMLE_AVI_SERVER_ENABLED } from '../lib/hamleAviApi';
import type {
  AdminMember,
  AdminUserActivityPoint,
  AdminGameActivityPoint,
  AdminGameDurationSummary,
  AdminGameScope,
  AdminGameSourceType,
  AdminEngagementTotals,
  AdminAiBalanceRow,
  AdminFriendTotals,
  AdminActivePlayersPoint,
  AdminRetentionCell,
  AdminActivationStats,
  AdminActiveHoursRow,
  AdminActiveDaysRow,
  AdminGameMix,
  AdminMemberQualityRow,
  AdminFunnelRow,
  AdminSignupFunnelRow,
  AdminWebJourneyRow,
  AdminTutorialFunnelRow,
  AdminHamleAviStats,
  AdminKelimeAviStats,
  AdminHarfAgiStats,
  AdminAppVersionRow,
  AdminPushVersionRow,
  AdminDeviceBreakdownRow,
  AdminDeviceModelRow,
  AdminOsVersionRow,
  AdminDeviceModelOsRow,
  AdminActivityGranularity,
  AdminFeedbackRow,
  AdminChatReportRow,
  AdminClientErrorRow,
  ClientPlatform,
} from '../lib/database.types';
import { PlayerScoreCard } from './PlayerScoreCard';
import { MemberMessageModal } from './MemberMessageModal';
import { AdminChatTranscriptModal } from './AdminChatTranscriptModal';
import { AdminBlockedWordsModal } from './AdminBlockedWordsModal';
import { CountBadge } from './CountBadge';
import { GrowthChart, type ChartSeriesDef } from './GrowthChart';
import { fillDailyGaps, istanbulToday } from '../utils/dailySeries';
import { SplitPieChart } from './SplitPieChart';
import {
  StackedBucketChart,
  hourBucketLabel,
  hourAxisLabel,
  dayBucketLabel,
  dayAxisLabel,
} from './StackedBucketChart';
import { trCompare, trLower } from '../utils/turkish';
import type { AiLevel } from '../game/types';
import {
  deviceTree,
  osVersionLabel,
  platformLabel,
  type DeviceTreePlatform,
} from '../utils/deviceLabels';
import {
  clientPlatformLabel,
  compareVersionDesc,
  groupPlatformVersions,
  groupMemberQuality,
  groupFunnelV2,
  type FunnelV2Totals,
  type PlatformVersionGroup,
  type MemberQualityTotals,
} from '../utils/adminGroups';
import { GENDER_OPTIONS, isoToTrDate } from '../utils/profileFields';
import { useModalA11y } from '../hooks/useModalA11y';
import { downloadCsv } from '../utils/csvExport';
import { FUNNEL_EXISTING_CHANNEL, FUNNEL_MEMBER_EVENTS_ENABLED } from '../utils/funnelEvents';

interface AdminDashboardProps {
  onClose: () => void;
  /**
   * Açılış sekmesi — verilirse "bekleyen iş varsa Geri Bildirim'e geç"
   * varsayılanı UYGULANMAZ (kullanıcı bir yere gitmek için geldi). Tek
   * kullanıcısı kritik hata uyarısı mailindeki `?admin=hatalar` bağlantısı
   * (`UserMenu`, 30 Eylül 2026).
   */
  initialTab?: AdminTab;
}

export type AdminTab = 'members' | 'growth' | 'feedback' | 'errors';
type Tab = AdminTab;

/**
 * `destek@kelimeki.com` gelen kutusu — "Zoho" rozeti buraya götürür.
 *
 * ⚠ `.eu` bilerek: kutu Zoho'nun AVRUPA veri merkezinde açıldı (25 Ağustos
 * 2026, bkz. marketing/play-store/console-formlari.md → "destek@kelimeki.com
 * — kurulum"). `.com`'a giden bir link boş bir hesapla karşılar.
 */
const ZOHO_INBOX_URL = 'https://mail.zoho.eu/zm/#mail/folder/inbox';
type GameSubTab = 'total' | 2 | 4;
type GrowthSubTab = 'user' | 'game';
type FeedbackSubTab = 'inbox' | 'flags';
type MemberSortKey =
  | 'name'
  | 'nickname'
  | 'email'
  | 'created_at'
  | 'last_sign_in_at'
  | 'is_admin'
  | 'signup_channel';
type SortDir = 'asc' | 'desc';

const PERIOD_OPTIONS: Record<AdminActivityGranularity, readonly number[]> = {
  day: [7, 30, 90],
  week: [8, 12, 26],
  month: [6, 12, 24],
  year: [2, 3, 5],
};

const PERIOD_UNIT_LABEL: Record<AdminActivityGranularity, string> = {
  day: 'Gün',
  week: 'Hafta',
  month: 'Ay',
  year: 'Yıl',
};

/** Ziyaretçi Kaynağı tablosunu Kullanıcı grafiğiyle aynı aralığa bağlamak için — grafiğin
 * granülerlik + periyodunu (ör. "Son 12 Hafta") admin_guest_source_breakdown'ın beklediği
 * gün sayısına çevirir. Hafta/ay/yıl için takvimsel değil yaklaşık bir gün karşılığı kullanılır. */
const GRANULARITY_TO_DAYS: Record<AdminActivityGranularity, number> = {
  day: 1,
  week: 7,
  month: 30,
  year: 365,
};

const USER_SERIES: ChartSeriesDef[] = [
  { key: 'signups', label: 'Yeni Üye', color: '#2a78d6' },
  // "M." = misafir. `guest_visits` satırı YALNIZCA oturum kapalıyken yazılıyor
  // (`App.tsx`: `if (... || authLoading || user) return;` + RLS insert'i yalnız
  // `anon` rolünde), yani bu seri tanımı gereği çıkış yapmış ziyaretçiyi
  // sayıyor. Etiket 16 Ağustos 2026'da bu yüzden netleştirildi: kullanıcı
  // "ziyaretler kayıtlı mı misafir mi belli olmuyor" diye sordu ve Kayıtlı/
  // Misafir filtresi eklemek YANILTICI olurdu — "Kayıtlı" her zaman 0
  // çıkardı, çünkü girişli kullanıcının "uygulamayı açtı" sinyali bu şemada
  // HİÇ YOK (bkz. kök CLAUDE.md, "Bu bilerek MAU DEĞİL").
  { key: 'guest_visits', label: 'M. Ziyaret', color: '#D97706' },
];
// Aynı Oturum / Çok Oturumlu kırılımı buradan 16 Ağustos 2026'da KALDIRILDI
// (kullanıcı sordu: "çok oturumlu tam olarak ne demek?"). Ölçüldü: bayrak
// (`GameState.multiSession`) yalnızca `loadGameState()` içinde işaretleniyor,
// yani uygulama GERÇEKTEN kapanıp localStorage'dan devam edildiğinde —
// Setup'a çıkıp hemen dönmek saymaz (o yol belleği kullanır). Girişli
// kullanıcıda ise 31 Temmuz'daki bulut kayıtlarından beri localStorage hiç
// kullanılmıyor, dolayısıyla bayrak fiilen ölü: canlıda son "girişli + çok
// oturumlu" kayıt 2 Ağustos, 9 Ağustos'tan beri hiçbir türden yok.
// `admin_game_activity_series` ayrıca TÜM Canlı oyunları koşulsuz "çok
// oturumlu" tarafına yazıyor (`+ o.cnt_done`) — sonuçta bu iki seri, hemen
// üstteki Toplam/Canlı/Yapay Zeka filtresinin YAPTIĞI ayrımı yanlış bir
// etiketle tekrarlıyordu. Sunucu üç sütunu döndürmeye devam ediyor; burada
// yalnızca okunmuyor.
// Platform kırılımı 16 Eylül 2026'da eklendi (kullanıcı isteği: *"Oyun
// sayısına genel, ios, android, web kırılımı ekleyebilir miyiz? Terk genel
// olarak kalsın."*).
//
// ⚠ Dört platform serisi HER ZAMAN "Bitirilen"e TAM olarak toplanır — bu
// sunucunun değişmezi (`admin_game_activity_series`) ve "Diğer" tam da bunun
// için var. "Teslim" bilerek KIRILMADI: terk bir platformun değil, 7 günlük/
// 48 saatlik pencerenin sonucu.
//
// Varsayılan yalnızca "Bitirilen" — altı çizgi birden açık gelseydi grafiğin
// normal okuması kalabalıklaşırdı (`DURATION_SERIES`in p90 kararıyla aynı).
//
// Renkler: mavi+MOR çifti deutan'da ΔE 5.2 ile ayırt edilemediğinden (bu
// dosyadaki ACTIVE_PLAYER_SERIES notu) iOS moru değil macentayı alıyor.
const GAME_COUNT_SERIES: ChartSeriesDef[] = [
  { key: 'games_finished', label: 'Bitirilen', color: '#008300' },
  { key: 'games_surrendered', label: 'Teslim', color: '#D97706' },
  { key: 'games_finished_web', label: 'Web', color: '#2a78d6' },
  { key: 'games_finished_ios', label: 'iOS', color: '#DB2777' },
  { key: 'games_finished_android', label: 'Android', color: '#0891B2' },
  { key: 'games_finished_other', label: 'Diğer', color: '#8A93A2' },
];

// "Aktif Saatler" VE "Aktif Günler" yığılmış çubuklarının segment sırası —
// dizinin İLK öğesi en ALTTA çizilir (18 Eylül 2026; 20 Eylül'de ikinci
// grafik eklenince paylaşıldı).
//
// ⚠ TEK sabit, iki grafik: ikisi de aynı RPC kolonlarını (`finished_*`) aynı
// renklerle çiziyor. İkiye ayrılsaydı "Web" iki grafikte iki renge kayabilir
// ve aynı sekmede yan yana duran iki çubuk okunamaz hale gelirdi.
//
// Renkler GAME_COUNT_SERIES'in platform üçlüsüyle BİREBİR aynı: iki grafik
// aynı sekmede yan yana duruyor ve "Web" iki yerde iki renk olsaydı okuma
// bozulurdu — iOS'un macenta (mor değil) seçimi de oradaki deutan notuna
// dayanıyor, burada yeniden karar verilmiyor.
//
// Sıra bilinçli: bilinen platformlar altta, "Diğer" en üstte. "Diğer" 1.1.1
// öncesi uygulama paketlerinin platformsuz bitişleri yüzünden şişkindi (port
// damgası 1.1.1'den beri yazılıyor; 2 Ekim 2026'da son 2 günde 2 satır);
// en üste konunca çubuğun TABANI kararlı kalıyor ve o boşluk kapandıkça
// grafik alttan değil üstten inceliyor.
const FINISH_PLATFORM_SERIES: ChartSeriesDef[] = [
  { key: 'finished_web', label: 'Web', color: '#2a78d6' },
  { key: 'finished_ios', label: 'iOS', color: '#DB2777' },
  { key: 'finished_android', label: 'Android', color: '#0891B2' },
  { key: 'finished_other', label: 'Diğer', color: '#8A93A2' },
];
// Süre kırılımı KALIYOR ve gerçek iş yapıyor: Canlı oyunlar 48 saatlik sıra
// penceresi yüzünden günlere yayılıyor, tek bir sayıya katılırlarsa "bir oyun
// ne kadar sürer" anlamsızlaşıyor. Etiketler "oturum" değil, sürenin günlere
// yayılıp yayılmadığını anlatıyor.
//
// ORTALAMA → MEDYAN (16 Ağustos 2026, `admin_game_duration_median`):
// dağılım aşırı çarpık olduğundan ortalama bilgi taşımıyordu — "tek
// oturumda" biten 200 yerel oyunda ortalama 246,6 dk, medyan 18,1 dk.
//
// GRAFİK → KUTULAR (16 Eylül 2026, kullanıcı isteği). Değişen yalnızca
// sunum değil KAYNAK da: kutular pencerenin TAMAMININ medyanını gösterir ve
// bu seriden hesaplanamaz (medyanlar toplanamaz) — `durationSummary`,
// `admin_game_duration_summary` RPC'sinden gelir. p90 artık varsayılan
// kapalı bir seri değil, dördüncü kutu: dört sayı bir grafiği
// kalabalıklaştırmıyor.
const DURATION_CARDS: {
  key: keyof Omit<AdminGameDurationSummary, 'finished_games'>;
  label: string;
}[] = [
  { key: 'med_duration_seconds', label: 'Genel' },
  { key: 'med_duration_same_session_seconds', label: 'Tek Oturumda' },
  { key: 'med_duration_multi_session_seconds', label: 'Günlere Yayılan' },
  { key: 'p90_duration_seconds', label: 'Uzun kuyruk (p90)' },
];
// ⚠ `ENGAGEMENT_SERIES` ve `FRIEND_SERIES` 16 Eylül 2026'da SİLİNDİ — o iki
// grafik kullanıcı kararıyla kaldırıldı, geriye kutuları kaldı. Sunucu
// RPC'leri (`admin_engagement_activity_series`,
// `admin_friend_activity_series`) ve `api.ts`teki sarmalayıcıları DURUYOR
// (`fetchAdminPlatformBreakdown` ile aynı "bilinçli bekleme" deseni), yani
// grafiği geri getirmek tek bileşenlik iş.
// Mavi+amber çifti ölçülerek seçildi (renk körlüğü ayrım testi): mavi+mor
// deutan'da ΔE 5.2 ile AYIRT EDİLEMİYOR, bu çift ise protan 27.0 / tritan 28.8 /
// normal 32.9 ile altı kontrolün hepsinden geçiyor. USER_SERIES ile aynı çift.
// Hamle Avı günlük çizgi grafiği (11 Kasım 2026, kullanıcı isteği: "oyun/üye gibi line graph").
// `kişi` = benzersiz CİHAZ (anon_id), insan değil — bkz. `admin_hamle_avi_stats`.
const HAMLE_AVI_SERIES: ChartSeriesDef[] = [
  { key: 'plays', label: 'Oyun', color: '#2a78d6' },
  { key: 'players', label: 'Kişi (cihaz)', color: '#D97706' },
  { key: 'found', label: 'Bulunan', color: '#008300' },
];

const KELIME_AVI_SERIES: ChartSeriesDef[] = [
  { key: 'rounds', label: 'Tur', color: '#2a78d6' },
  { key: 'players', label: 'Kişi (cihaz)', color: '#D97706' },
  { key: 'found', label: 'Bulunan', color: '#008300' },
];

const HARF_AGI_SERIES: ChartSeriesDef[] = [
  { key: 'rounds', label: 'Tur', color: '#2a78d6' },
  { key: 'players', label: 'Kişi (cihaz)', color: '#D97706' },
  { key: 'completed', label: 'Tamamlanan', color: '#008300' },
];

const ACTIVE_PLAYER_SERIES: ChartSeriesDef[] = [
  { key: 'active_28d', label: 'Aktif Oyuncu (28 gün)', color: '#2a78d6' },
  { key: 'active_in_bucket', label: 'Dönem İçi Aktif', color: '#D97706' },
];

/**
 * Filtre kombosu — `tabBtn` (Kullanıcı/Oyun) ile AYNI 11px görsel boyutta.
 * Gerçek `<select>` (iOS zoom-önleme kuralı gereği hep ≥16px olmak zorunda
 * — `input,textarea,select{font-size:16px!important}`, `src/index.css`)
 * görünmez (`opacity-0`) ama tıklama/klavye/native picker'ı hâlâ o veriyor;
 * üstündeki görsel etiket kutusu tamamen ayrı, küçük punto ile render
 * ediliyor. `appearance-none`/sabit yükseklik gibi önceki denemeler (31
 * Temmuz 2026) kutunun DIŞ boyutunu küçültüyordu ama METNİN kendisi hâlâ
 * 16px kaldığından `tabBtn`'in 11px'ine göre göze hâlâ "büyük" batıyordu —
 * bu, punto farkını da ortadan kaldıran asıl çözüm.
 */
function AdminSelect({
  value,
  onChange,
  options,
  disabled,
}: {
  value: string;
  onChange: (value: string) => void;
  options: { value: string; label: string }[];
  disabled?: boolean;
}) {
  const current = options.find((o) => o.value === value);
  return (
    <div className="relative inline-block shrink-0">
      <select
        value={value}
        onChange={(e) => onChange(e.target.value)}
        disabled={disabled}
        className={`absolute inset-0 w-full h-full opacity-0 ${disabled ? 'cursor-default' : 'cursor-pointer'}`}
      >
        {options.map((o) => (
          <option key={o.value} value={o.value}>
            {o.label}
          </option>
        ))}
      </select>
      <div
        aria-hidden="true"
        className={`pointer-events-none flex items-center gap-1 py-1.5 px-2 rounded-md font-sans text-[11px] font-bold uppercase tracking-[1px] bg-panel text-text border border-border whitespace-nowrap ${
          disabled ? 'opacity-50' : ''
        }`}
      >
        <span>{current?.label ?? ''}</span>
        <svg width="9" height="6" viewBox="0 0 10 6" fill="none" className="shrink-0">
          <path d="M1 1l4 4 4-4" stroke="#5A6673" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
      </div>
    </div>
  );
}

/** GrowthChart'ın `controls` satırına konan bölüm başlığı — Tablo Görünümü linkiyle aynı hizada. */
const sectionTitleCls = 'text-[10px] font-mono font-bold uppercase tracking-[1px] text-accent';

/**
 * Tek platformdan beslenen kartların başlık etiketi (27 Eylül 2026, kullanıcı
 * isteği: *"sadece web olanlara Web yazalım, belli olsun"* + aynı gün
 * *"sadece uygulama olanlara etiket koy"*).
 * - **Web:** kaynak tabloya port hiç yazmıyor (ya da bilerek başka yere —
 *   Firebase — yazıyor); kart iOS/Android kullanıcısını GÖRMEZ. Etiket
 *   olmadan "uygulamada kimse X yapmıyor" diye yanlış okunuyordu.
 * - **Uygulama:** kaynak yalnızca uygulamada dolu (sürüm numarası, push token).
 * ⚠ Port bir gün bir "Web" kartının tablosuna yazmaya başlarsa etiketi
 * KALDIR. Huni v2 ve iki Cihaz kartı 2 Ekim 2026'da kaldırıldı (1.1.2 sahada,
 * uygulama satırları canlıda görüldü); "Web" yalnızca Ziyaretçi Yolculuğu'nda
 * kaldı — o kart tanım gereği tarayıcı sekmesi sayıyor.
 * Kapsam denetimi: `docs/decisions/admin-panel.md` → "Web etiketi".
 */
function PlatformTag({ kind }: { kind: 'web' | 'app' }) {
  const web = kind === 'web';
  return (
    <span
      className="ml-1.5 inline-block align-middle normal-case rounded border border-accent/50 px-1 py-px text-[9px] leading-none tracking-[0.5px]"
      title={
        web
          ? 'Bu kart yalnızca web verisi gösteriyor — iOS/Android uygulaması bu tabloya yazmıyor.'
          : 'Bu kart yalnızca iOS/Android uygulamasının verisini gösteriyor — web bu tabloya yazmıyor.'
      }
    >
      {web ? 'Web' : 'Uygulama'}
    </span>
  );
}

/**
 * Metrik tanımları — 16 Ağustos 2026'ya kadar grafiklerin ALTINDA paragraf
 * olarak duruyordu. Tanımın ekranın kendisinde yaşaması hâlâ doğru (dokümanda
 * kalsa ilk yanlış yorum kaçınılmaz olurdu) ama beş uzun paragraf paneli
 * "hikaye" gibi gösteriyordu (kullanıcı isteği) — metinler buraya taşındı,
 * ekranda yalnızca bir `?` duruyor.
 *
 * **Kapsam kararı:** `?` her CSV'nin yanında — yani tanımı olmayan altı yere
 * de yazıldı, panel tek tip olsun diye. CSV'si OLMAYAN iki panelde
 * (Aktivasyon, YZ Dengesi) `?` bölüm başlığının yanında: o ikisinin açıklaması
 * yalnızca CSV'lere bakılsaydı hiçbir yere düşmeden kaybolurdu.
 */
const HINTS: Record<string, { title: string; body: ReactNode }> = {
  'yeni-uye-ziyaret': {
    title: 'Yeni Üye / Ziyaret',
    body: (
      <>
        <b>Kayıtlı</b> = o kovada açılan hesap sayısı. <b>M. Ziyaret</b> = o kovadaki benzersiz
        MİSAFİR ziyaretçi (girişsizken üretilen anonim bir cihaz kimliği; aynı kişi farklı
        cihaz/tarayıcıda ayrı sayılır). Girişli kullanıcının "uygulamayı açtı" sinyali şemada
        olmadığından bu iki seri Kayıtlı/Misafir diye bölünemez — ziyaret satırı tanımı gereği
        yalnızca misafirdir.
      </>
    ),
  },
  'aktif-oyuncu': {
    title: 'Aktif Oyuncu',
    body: (
      <>
        <b>Aktif</b> = oyun bitirme, Canlı hamle, sohbet mesajı, beğeni, arkadaşlık isteği ya da
        Canlı oyun kurma. <b>Kova içi</b> o dönemde aktif olanı, <b>28 günlük</b> kovanın sonunda
        biten 28 günlük pencereyi sayar (dört tam hafta — hafta içi/sonu dalgalanması pencereye
        eşit dağılsın diye 30 değil).
        <br />
        <br />
        Bu sayı bilerek <b>MAU değil</b>: girişli kullanıcı için "uygulamayı açtı" sinyali şemada
        yok, yani uygulamayı açıp hiçbir şey yapmadan çıkan sayılmaz.
      </>
    ),
  },
  aktivasyon: {
    title: 'Aktivasyon',
    body: (
      <>
        <b>Aktive</b> = en az bir oyunu BİTİRMİŞ üye. Aktif Oyuncu'dan farklı bir soru: yalnızca
        arkadaşlık isteği gönderen biri aktif oyuncu SAYILIR ama aktive SAYILMAZ.
        <br />
        <br />
        <b>İlk Saatte / 24 Saatte</b> kutuları kayıttan sonra geçen süreyi ölçer, takvim gününü
        değil, ve iç içedir (ilk saatte aktive olan 24 saatte de sayılır). Alttaki dağılım satırı
        ise ayrık: üçünün toplamı aktive üye sayısını verir.
        <br />
        <br />
        <b>Medyan neden kutuda değil:</b> dağılım çift tepeli — insanlar ya kaydolur olmaz oynuyor
        ya da günler sonra dönüyor. Ortada gerçek gözlem olmadığından medyan aradaki boşluğa
        düşüyor ve kimsenin yaşamadığı bir süreyi gösterebiliyor; asıl sinyal ilk saatteki sayı.
        <br />
        <br />
        Süre negatif çıkabilir ve bu bir hata değil: misafirken bitirilen bir oyun kişi sonradan
        üye olunca hesabına işleniyor ve oyunun gerçek bitiş anı hesaptan eski olabiliyor — sıfıra
        kırpılıyor.
      </>
    ),
  },
  retention: {
    title: 'Retention (Kayıt Haftasına Göre)',
    body: (
      <>
        <b>Satır</b> = kayıt haftası · <b>Sütun</b> = kayıttan sonraki hafta (H0 = kayıt
        haftasının kendisi) · <b>Hücre</b> = o kohorttan o hafta aktif olan üye oranı. "Aktif"in
        tanımı Aktif Oyuncu panelindekiyle AYNI kaynaktan geliyor.
        <br />
        <br />
        Süren hafta SOLUK, italik ve kesikli çerçeveyle gösterilir: henüz bitmedi, yani sayı
        şu ana kadarki aktiflik — yarım bir hafta her zaman yapay olarak düşük görünür ve
        tablonun son köşegenini yalancı bir düşüş gibi gösterirdi. Soluk hücreler CSV'ye
        girmez.
        <br />
        <br />
        Hücre tonu yalnızca ikincil bir işaret; oran her hücrede sayıyla da yazıyor. CSV yüzde
        değil HAM SAYI indirir (yuvarlama kaybı olmasın diye — payda "Üye" sütununda).
      </>
    ),
  },
  'kayit-hunisi': {
    title: 'Kayıt Hunisi',
    body: (
      <>
        Kayıt formunu AÇAN ile hesabı OLUŞTURAN sayısı, platform başına.{' '}
        <b>Oran</b> = Tamamlama / Açılış. Sayaç 21 Eylül 2026'da başladı; pencere
        ondan erkene gitmez (iki satır aynı günleri sayar).
        <br />
        <b>Web:</b> ikisi de kimliksiz sayaçtan (<code>signup_events</code>; ne{' '}
        <code>anon_id</code> ne <code>user_id</code> var, gizlilik metnine yeni bir durum
        eklememek için). Kart <b>ADET</b> sayar: formu iki kez açan iki kez sayılır.
        <br />
        <b>Uygulama:</b> Açılış ve Tamamlama AYNI kimliksiz sayaçtan (
        <code>signup_events</code>, iOS/Android satırları) — pay ve payda aynı
        kitleden gelsin, oran sahte çıkmasın. Uygulama bu tabloya{' '}
        <b>1.1.2'den beri</b> yazıyor (ROADMAP #35); 1.1.1 ve öncesi yalnızca
        Firebase'e yazdığı için güncellemeyen cihazların kaydı bu satırda YOK.
        Açılış 0 ise satır "—" gösterir (ölçülmüyor, "hiç" değil). 5 Ekim'e kadar
        bu satırın Tamamlaması <code>profiles</code>tan (uygulamadan açılan TÜM
        hesaplar) okunuyordu; 1.1.2 yaygınlaşana kadar yeni satır o sayıdan DÜŞÜK
        görünür, bu bir kayıp değil kapsam farkı.
        Toplamın oranı yalnızca açılışı ölçülen satırlardan.
        <br />
        ⚠ "Tamamladı" = hesap oluştu demek, <b>e-postasını onayladı demek
        DEĞİL</b>. Onay kaybı ayrı bir soru (ROADMAP #32).
      </>
    ),
  },
  'ziyaretci-yolculugu': {
    title: 'Ziyaretçi Yolculuğu',
    body: (
      <>
        Web'deki MİSAFİR ziyaretçinin <b>nerede ayrıldığı</b>. Her satır bir adım;{' '}
        <b>Ulaşan</b> = o adıma gelen oturum, <b>Ayrılan</b> = EN İLERİ adımı o olan oturum (kayıt sırası değil: oyunu bitirenin geç gelen
        "5. hamle" kaydı onu oyun bitişinden geri çekmez),{' '}
        <b>Ayrılma</b> = Ayrılan / Ulaşan. Bounce'un yeri, Ayrılma yüzdesinin en yüksek
        olduğu satırdır. <b>Süre</b> = orada ayrılanların oturumda kaldığı süre (medyan).{' '}
        <b>Tanıtımı atladı</b> bir adım değil: tanıtımı açıp BİTİRMEDEN oyuna geçen oturum
        (Tanıtımı bitirdi + Tanıtımı atladı = tanıtımdan oyuna gelen). Oyuna devam ettikleri için
        orada ayrılan yok. Tanıtım uygulama açılınca değil, Setup'ta "Oyna"ya basınca açılır.
        <br />
        <br />
        Bu kart <b>OTURUM</b> sayar, kişi değil: sekme başına bir satır, kimliksiz (ne{' '}
        <code>anon_id</code> ne <code>user_id</code>, gizlilik metnine dokunmamak için).
        Ertesi gün dönen ziyaretçi yeni bir oturumdur.
        <br />
        <br />
        <b>Yeni / Dönen:</b> karşılama sayfası yalnızca ilk kez gelene gösterilir, ayrım
        buna dayanır. <b>Yeni</b> = oturum karşılamayla başladı (varsayılan, bounce
        sorusunun kitlesi). <b>Dönen</b> = karşılama atlandı. ⚠ Bu grup "dönen" ile
        birebir aynı DEĞİL: paylaşılan oyun (<code>/game/…</code>) ve davet linkiyle
        gelen YENİ ziyaretçi ile ana ekrana eklenmiş uygulama da buraya düşer. Hesapsız
        düzenli oynayan misafirler (Android uygulaması Play'e çıkana kadar web'den
        oynayanlar) da burada.
        <br />
        <br />
        ⚠ Adımlar bir sıra DEĞİL, bir küme: tanıtımı açmadan oyuna başlayan da, oyun
        oynamadan kayıt formunu açan da olur. Yani Ulaşan sayıları yukarıdan aşağı
        azalmak zorunda değil.
        <br />
        ⚠ <b>Kapsam:</b> yalnızca web ve yalnızca misafir. Girişli açılan oturum hiç
        yazılmaz; <b>Oyun bitti</b>/<b>Kayıt oldu</b>/<b>Giriş yaptı</b>/<b>Mağazaya
        gitti</b> satırları ayrılma değil BAŞARI (✓). Giriş yapan misafirin oturumu
        orada kapanır, sonrası üye olarak oynanır ve SAYILMAZ; bu yüzden ara adımlar
        arasındaki fark "Ayrılan" toplamından büyük görünebilir, farkı Giriş yaptı
        satırı taşır. <b>Dönen</b> görünümünde karşılama satırları gizlenir. Karşılama sayfası yalnızca ilk kez gelenlere
        gösterildiği için dönen misafir <b>Uygulama açıldı</b>'dan başlar (<b>Yeni</b>
        süzgecinde o satır "karşılamadan geçenler"i gösterir). Otomasyon
        tarayıcıları (<code>navigator.webdriver</code>) sayılmaz. Mobil Safari sekmeyi
        bazen son pingi göndermeden kapatıyor, bu yüzden Süre biraz eksik ölçülebilir.
        Adımlar bundan etkilenmez.
        <br />
        <br />
        <b>Etkileşimsiz</b> oturumlar tablodan DÜŞÜLÜR, sayıları altta ayrıca yazar: sayfa
        açılmış ama ikinci hiçbir ping (sekme kapanışı, arka plana alma, adım) gelmemiş
        — süre 0, kaydırma yok. Bunların çoğu kendini otomasyon olarak bildirmeyen
        önizleme/tarama botları (27 Eylül 2026'da ölçüldü: "Yeni" 20 oturumun 14'ü böyleydi,
        çoğu ikişer ikişer aynı milisaniyede açılmış). ⚠ Kapanış pingini kaybeden gerçek
        bir ziyaretçi de buraya düşebilir.
      </>
    ),
  },
  'hamle-avi': {
    title: 'Hamle Avı',
    body: (
      <>
        <b>Hamle Avı</b> bulmaca modunun ölçümü (ROADMAP #48). Olay tablosu <b>ANONİM</b>:
        hesap kimliği yok, yalnızca cihazın rastgele kodu; yalnızca <b>kelimeki.com</b>
        sayılır (preview/yerel denemeler hariç). <b>Oynayan kişi</b> = BENZERSİZ CİHAZ (bir kişi
        iki cihazdan oynarsa iki sayılır). <b>Bulma oranı</b> = bulunan / (bulundu + süre bitti +
        çıktı). <b>Ort. seri</b> = seri BOZULURKEN (süre bitti/çıkıldı) ulaşılan seri.{' '}
        <b>Üye rekoru</b> kutuları hesaba bağlı rekor tablosundan gelir ve zaman penceresinden
        BAĞIMSIZDIR (tüm zamanlar).
        <br />
        <br />
        ⚠ Ölçüm 3 Kasım 2026'dan itibaren birikir; geçmiş veri yok. Kart Oyun sekmesinin dönem
        seçicisini izler (kombolar — kaynak/kapsam/oyuncu sayısı — bu karta UYGULANMAZ).
      </>
    ),
  },
  'harf-agi': {
    title: 'Harf Ağı',
    body: (
      <>
        <b>Harf Ağı</b> harf tahtasında kelime bulma modunun tur sonuçları (ROADMAP #57). Olay tablosu{' '}
        <b>ANONİM</b>: hesap kimliği, bulunan kelimeler ve tahta harfleri yok, yalnızca cihazın rastgele
        kodu ve sayılar; yalnızca <b>kelimeki.com</b> ve mağaza uygulamaları sayılır (preview/yerel
        denemeler hariç). <b>Oynayan kişi</b> = BENZERSİZ CİHAZ. <b>Tamamlanan</b> = süresi dolan +
        BİTİR ile bitirilen tur; <b>çıktı</b> (tur sürerken çıkış) puan sayılmadığından ortalamalara{' '}
        <b>girmez</b>. <b>Doluluk</b> = bulunan kelime / tahtadaki toplam kelime. 4×4 ve 5×5 ayrı
        sayılır. Rekor sunucuda tutulmaz; <b>rekor kıran</b> tur sayısı cihaz rekoruna göredir.
        Kart Oyun sekmesinin dönem seçicisini izler (kombolar bu karta UYGULANMAZ).
        <br />
        <br />
        ⚠ Ölçüm 15 Aralık 2026'da sunucuya eklendi; istemciler (web + port) gizlilik maddesiyle
        (§6 (13)) birlikte yayınlanınca veri akmaya başlar. Port 1.2.0 trenindedir.
      </>
    ),
  },
  'kelime-avi': {
    title: 'Kelime Avı',
    body: (
      <>
        <b>Kelime Avı</b> kelime bulmaca modunun tur sonuçları (ROADMAP #56). Olay tablosu{' '}
        <b>ANONİM</b>: hesap kimliği ve cevap kelimesi yok, yalnızca cihazın rastgele kodu;
        yalnızca <b>kelimeki.com</b> ve mağaza uygulamaları sayılır (preview/yerel denemeler
        hariç). <b>Oynayan kişi</b> = BENZERSİZ CİHAZ. <b>Bulma oranı</b> = bulunan / (bulundu +
        bulamadı + çıktı); <b>pas</b> seriyi bozmaz ve oranın paydasına <b>girmez</b>, ayrı kutuda
        sayılır. <b>Ort. seri</b> = seri BOZULURKEN (bulamadı/çıktı) ulaşılan seri. Sunucuda
        rekor tutulmadığından üye rekoru kutusu yok. Kart Oyun sekmesinin dönem seçicisini
        izler (kombolar bu karta UYGULANMAZ).
        <br />
        <br />
        ⚠ Ölçüm 15 Aralık 2026'da sunucuya eklendi; istemciler (web + port) 1.2.0 trenindeki
        gizlilik maddesiyle (§6 (12)) birlikte yayınlanınca veri akmaya başlar. İlk ölçüm yalnızca
        cihaz başına BAŞLATMA sayan Huni v2 <b>Kelime Avı</b> sütunundadır.
      </>
    ),
  },
  'tanitim-turu': {
    title: 'Tanıtım Turu',
    body: (
      <>
        <b>Oynayarak öğren</b> tanıtımının hunisi (Onboarding Faz 5).{' '}
        <b>Başlatma</b>/<b>Bitirme</b> = tanıtımı açan/dört sahneyi tamamlayan{' '}
        <b>ADET</b>; parantezdeki soluk sayı BENZERSİZ CİHAZDIR (bir cihaz tanıtımı iki
        kez açabilir). <b>Oran</b> = Bitirme / Başlatma, yani ADET üzerinden.{' '}
        <b>Atlayan</b> = "ATLA →" ile çıkan hamle sayısı, altındaki döküm hangi sahnede
        bırakıldığını söyler.
        <br />
        <br />
        ⚠ <b>Parantezdeki cihaz sayısı yalnızca WEB'i görür:</b> port{' '}
        <code>anon_id</code> yazmıyor ve benzersiz sayım NULL'ları saymaz — uygulamadan
        gelen her satır yalnızca ADET'i büyütür. Oran bu yüzden 15 Eylül 2026'da cihazdan
        ADET'e çevrildi: o gün kart son 30 gün için %50 diyordu (payda 2 web cihazı),
        oysa 13 başlangıcın 11'i iOS'tandı ve gerçek bitirme %85'ti. Adet paydasının
        bedeli bilinir — aynı cihazda iki kez açıp bir kez bitirmek oranı biraz düşürür —
        ama kitlenin yalnızca %15'ini ölçmeye yeğlendi. Port damgalamayı eklerse cihaz
        paydasına dönülebilir.
        <br />
        <br />
        <b>İki kaynak neden ayrı:</b> <b>otomatik</b> = ilk oyunda kapı açtı;{' '}
        <b>tekrar</b> = kullanıcı "Nasıl oynanır?" penceresinden kendi başlattı. Kendi
        isteğiyle izleyen tanım gereği daha meraklıdır — tek satırda toplansalar otomatik
        kitlesinin gerçek terk oranı yukarı çekilirdi.
        <br />
        <br />
        <b>Neden ayrı bir tablo:</b> tanıtım bilerek bir "oyun" SAYILMIYOR (huniye girmez,
        istatistik/k-lig kirletmez), yani Huni v2'nin hiçbir adımında görünmez.
        <b>Sahne dökümü</b> asıl soruyu cevaplar: tanıtım BAŞTA mı kaybediyor (metin/hız)
        yoksa SONDA mı (uzun geliyor).
      </>
    ),
  },
  'huni-v2': {
    title: 'Huni v2',
    body: (
      <>
        <b>Bu tablo bir KOHORT'tur:</b> pencerede <b>ilk kez</b> gelen cihazları alır ve bütün
        sütunlar <b>aynı cihazları</b> sayar. Bu yüzden hiçbir oran %100'ü aşmaz ve kişi ile oyun
        adetleri yan yana gelmez. Olaylar bugüne kadar izlenir: 29 gün önce gelip dün oynayan
        cihaz sayılır.
        <br />
        <br />
        <b>Land</b> = pencerede ilk kez gelen cihaz (web: ilk sayfa, karşılama ya da uygulama;
        mobil: ilk açılış). <b>2+ Gün</b> = geldiği günden SONRA en az bir başka gün yeniden
        açan. <b>Üye</b> = bu cihazdan hesap açılan. <b>Başlatan</b> = en az bir yerel (YZ) oyun
        başlatan (misafir ya da üye fark etmez). Bu üç sütunun yüzdesi <b>Land</b>'e göredir.{' '}
        <b>Bitiren</b> = en az bir oyun bitiren; yüzdesi <b>Başlatan</b>'a göredir
        ("başlayanların yüzde kaçı bitirdi"). <b>5. Hamle</b> = en az bir oyunda 5. hamlesini
        yapan (cihaz başına bir kez); yüzdesi de <b>Başlatan</b>'a göredir ("başlayanların yüzde
        kaçı oyuna gerçekten girdi"). <b>Bu sütun 1.1.9 sürümüyle (web dahil) dolmaya başlar</b>;
        öncesi 0'dır. <b>Kelime Avı</b> = Kelime Avı'nı en az bir kez başlatan (cihaz başına bir
        kez; oyundan bağımsız bir yüzey olduğundan yüzdesi <b>Land</b>'e göredir). Aynı şekilde
        istemci sürümüyle dolmaya başlar; öncesi 0'dır. <b>Hamle Avı</b> ve <b>Harf Ağı</b> = o oyunda
        sonucu kaydedilen en az bir turu olan (buldu, süre doldu ya da çıktı; yüzdesi{' '}
        <b>Land</b>'e göre). Başlatıp sonuç yazmadan kapatan sayılmaz, yani <b>Kelime Avı</b> ile
        birebir aynı ölçü değildir. Kayıtlar Hamle Avı'nda 3 Kasım, Harf Ağı'nda 16 Aralık 2026'da
        başlar. <b>Oyun</b> görünümü aynı cihazların oyun
        ADETLERİNİ gösterir.
        <br />
        <br />
        <b>Mağaza (cihaz)</b> = Land'e giren cihazlardan mağaza rozetine / şeridine dokunanlar
        (yüzdesi <b>Land</b>'e göre, hep ≤ %100). Ziyaretçi Yolculuğu kaydını cihaz koduyla
        kohorta bağlar; <b>18 Ekim 2026'dan ÖNCEKİ oturumlarda cihaz kodu yoktur</b>, onlar
        bu sütunda sayılmaz. <b>Mağaza (oturum)</b> = aynı dokunuşun OTURUM sayısı: kohortun
        DIŞINDAN gelir, kanala <code>?ref=</code> etiketiyle bağlanır, aynı kişi birden çok
        oturum açabilir ve yüzde VERİLMEZ (Land ile aynı birim değil, oran okunmamalı).
        Yalnızca web satırlarında doludur. Reklamdan gelen telefon ziyaretçisi sitede
        oynamaz, mağazaya gider; öteki sütunlar bu trafiği hiç görmez (29 Eylül 2026).
        <br />
        <br />
        <b>"Kişi" = anonim cihaz kodu</b>, hesap değil: aynı insan web'de ve uygulamada iki
        cihaz sayılır (hesaba bağlanmadığı için birleştirilemez, bilinçli karar). Günler
        İstanbul saatine göredir.
        <br />
        <br />
        <b>Eski cihaz (kohort dışı)</b> = ölçüm v2 yayına girmeden önce de bu cihazda iz vardı.
        Yayından sonraki ilk açılışta her cihaz "ilk geliş" yazar; bunlar ayrılmasaydı eski
        kullanıcılar ilk haftalarda yeni gelen gibi görünürdü.
        <br />
        <br />
        <b>Üye</b> sütunu ve üyelerin oyun bitişleri, gizlilik metninin 24 Eylül 2026
        güncellemesi yayına girdiği günden itibaren yazılıyor. O günden ÖNCE hesap açan ya da
        girişliyken oyun bitiren cihazlar bu sütunlarda eksik kalır (o dönemde <b>Bitiren</b>
        yalnızca misafir bitişlerini sayıyordu). <b>Mobil uygulama 1.1.2'den itibaren</b> bu
        tabloya yazıyor (Android 2 Ekim 2026, iOS App Store onayıyla); öncesinde yalnızca web
        vardı. Uygulamayı yeni kuran cihaz <b>Mobil Uygulama</b> kanalına, güncelleyen eski
        kullanıcı <b>Eski cihaz</b>'a düşer. Android'de sitedeki mağaza rozetinden kurulan
        cihaz reklam etiketini taşır (<code>meta-karusel</code> gibi).
        Kendini bot olarak tanıtan tarayıcılar ve otomasyon araçları sayılmaz.
        <br />
        <br />
        Satırlar platform → kanal gruplu; <b>kanala tıkla, ham <code>?ref=</code> etiketleri
        açılır</b> (Üye Kalitesi ile aynı gruplama kuralı). <b>Meta</b> = ücretli reklam
        kampanyası (<code>meta-kare</code>, <code>meta-karusel</code>, <code>meta-reel</code>…);
        Instagram ve Facebook satırları ORGANİK paylaşımların (bio, sayfa, profil). CSV her
        zaman ham sayı indirir.
      </>
    ),
  },
  'uye-kalitesi': {
    title: 'Kanal → Üye Kalitesi',
    body: (
      <>
        <b>"Hangi kanal DEĞERLİ üye getiriyor?"</b> sorusunun tablosu. Pencerede hesap açan
        üyeleri, kayıt anında hesaba yazılan kaynak etiketine göre gruplar ve o üyelerin
        oyunlarını bugüne kadar izler (KOHORT). Her yüzde o satırın <b>Üye</b>'sine göredir, yani
        %100'ü aşamaz.
        <br />
        <br />
        <b>Oynayan</b> = en az bir oyun bitiren. <b>7 Günde</b> = kayıttan sonraki 7 gün içinde
        oyun bitiren (aktivasyon hızı). <b>2+ Gün</b> = en az iki farklı günde oyun bitiren (geri
        dönüş — Huni v2'deki "2+ Gün"ün hesap karşılığı). <b>Oyun / Üye</b> = bu üyelerin
        bitirdiği oyun sayısının üye sayısına oranı. Yerel (YZ) ve Canlı oyunlar birlikte sayılır;
        yarım bırakılan oyun sayılmaz.
        <br />
        <br />
        <b>Neden güvenilir:</b> etiket kayıt anında hesaba TEK SEFER yazılır ve sonra değişmez,
        oyunlar da hesaba bağlıdır — anonim cihaz kodu, tahmin ya da eşleştirme yok. Geçmiş
        de tutarlı: bu tablo geriye dönük okunabilir.
        <br />
        <br />
        <b>Misafir sütunları neden yok:</b> 24 Eylül 2026'ya kadar bu tablo "Kaynak Hunisi"ydi ve
        Gelen / Başlatan / Bitiren sütunları vardı. Onlar farklı tarihlerde başlamış üç ayrı
        anonim tablodan besleniyordu ve güvenilmezdi. Üye olmadan gelenlerin hunisi artık{' '}
        <b>Huni v2</b>'de.
        <br />
        <br />
        <b>Instagram, Facebook, LinkedIn, Arkadaş Daveti, Mobil Uygulama ve Direkt her zaman
        görünür</b> — pencerede hiç üye getirmediyse 0 ile. Satırın yokluğu "ölçülmedi" gibi
        okunurdu; 0 ise bir bulgu. Gelen ziyaretçisi olup üye getirmeyen bir kanalın ziyaret
        tarafı Huni v2'de.
        <br />
        <br />
        <b>Mobil Uygulama</b> = uygulamadan açılan hesaplar (etiket <code>app</code>).{' '}
        <b>Bilinmiyor</b> = etiketsiz hesap (etiketleme 16 Ağustos 2026'da başladı). Satıra
        tıkla, ham <code>?ref=</code> etiketleri açılır. CSV her zaman ham sayı indirir.
      </>
    ),
  },

  'surum-dagilimi': {
    title: 'Sürüm Dağılımı',
    body: (
      <>
        Son N günde <b>hangi istemci sürümünden kaç YEREL (YZ) oyun açıldığı</b>. Zorunlu
        güncelleme eşiğini (<code>mobile_min_supported_version</code>) yükseltmenin güvenli
        olup olmadığını gösteren tek veri: eşiği erken yükseltmek eski sürümdeki kullanıcıları
        uygulamadan kilitler, geç yükseltmek düzeltilmiş bir hatayı sahada yaşatır.
        <br />
        <b>Kullanıcı DEĞİL oyun açılışı sayar.</b> Port anonim cihaz kodu göndermediğinden app
        satırlarında cihaz sayılamıyor. Web'in sürümü yok ve bu doğru — orada aynı anda tek bir
        canlı derleme var, sürüm yerine <b>—</b> yazılır. Kapsam yalnızca YZ oyunları: yalnız
        Canlı oynayan biri burada hiç görünmez.
        <br />
        <br />
        <b>Satıra tıkla, o istemcinin sürüm kırılımı açılır</b> (16 Eylül 2026) — canlıda 17
        satır yan yana duruyordu ve eşik kararı "Android'de kaç kişi eski sürümde" düzeyinde
        veriliyor. Burada üst satır alt satırların TOPLAMIDIR (ölçü oyun açılışı, yani
        toplanabilir) — bildirim izni tablosunda durum farklı, orada üç düzey de ayrı ayrı
        sayılıyor. Yüzdeler açılan satırlarda da GENEL toplamın payı, platformun değil.
      </>
    ),
  },
  'kurulu-surum': {
    title: 'Bildirim İzni Verenler',
    body: (
      <>
        Son N günde uygulamayı açan ve <b>bildirim izni vermiş</b> kişilerin sürüm dökümü.
        Kaynak <code>push_tokens</code>: satır hesaba bağlı ve token her açılışta yeniden
        hizalanıyor, yani <b>oyun oynanması gerekmiyor</b>.
        <br />
        <br />
        <b>Başlık 16 Eylül 2026'da değişti</b> (eskiden "Kurulu Sürümler — Kişi") ve sebebi
        şu: eski başlık "kaç kişide hangi sürüm KURULU" vaat ediyordu, oysa tablo{' '}
        <b>yalnızca giriş yapmış VE bildirim izni vermiş</b> kişileri görüyor. Canlıda
        ölçüldü — tablo 8 kişi derken aynı pencerede tek başına android 1.1.0'dan{' '}
        <b>134 oyun açılışı</b> vardı. Aradaki fark bir arıza değil KAPSAM, ve artık
        başlıkta yazıyor. Kapsam aynı zamanda "kaça bildirim gidiyor" kapsamının aynısı,
        yani tablo bu soruyu tam olarak cevaplıyor.
        <br />
        <br />
        <b>Satıra tıkla, sürüm kırılımı açılır</b> — "Cihaz" ağacındaki
        desenin aynısı. <b>Platform satırı ve TOPLAM, alt satırların toplamı DEĞİL:</b> üçü
        de sunucuda ayrı ayrı benzersiz KİŞİ sayılıyor (<code>grouping sets</code>). İki
        telefonu olan biri iki satırda birden görünür ve toplansaydı iki kez sayılırdı.
        <br />
        <br />
        <b>"Sürüm Dağılımı" tablosunun kopyası değil</b> — o tablo <code>game_starts</code>tan
        beslendiği için OYUN AÇILIŞI sayar ve yalnızca YZ oyunlarını görür.
        <br />
        Sürüm damgası <b>31 Ağustos 2026'da doğdu</b> ve geriye dönük doldurulamaz: bir cihaz
        1.0.4 ya da sonrasıyla açılana kadar <b>—</b> görünür. Bu bir arıza değil, kolonun
        doğum tarihi.
      </>
    ),
  },
  cihaz: {
    title: 'Cihaz',
    body: (
      <>
        Gelen TÜM ziyaretçilerin (girişli VEYA girişsiz) cihazı — tek ağaç:{' '}
        <b>Platform → Marka → Model → İşletim sistemi sürümü</b>. <b>Kaynak Hunisi'nden
        BAĞIMSIZ</b> — huni bilinçli olarak yalnızca misafir trafiğini izole ediyor, bu tablo ise
        o ayrımı hiç yapmadan herkesi sayıyor; girişli bir ziyaret hiçbir hesap kimliğiyle
        eşleştirilmeden, tamamen anonim (<code>device_visits</code>, <code>user_id</code> taşımaz)
        kaydediliyor. <b>"App mi web mi" DEĞİL</b> — iOS/Android satırları o cihazlardaki
        TARAYICIYI da içeriyor ("Sürüm Dağılımı" tablosu o soruyu yanıtlıyor). Kurulu uygulama da
        1.1.2'den beri (Android 2 Ekim 2026, iOS App Store onayıyla) günde bir kez, girişliyken de
        yazıyor; aynı telefondaki uygulama ve tarayıcı ayrı ziyaretçi sayılır.
        <br />
        <br />
        <b>Satıra tıkla, kırılım açılır.</b> Platform satırı iki dal verir: <b>markalar</b> (her
        biri model → o modelin işletim sistemi sürümleri; "Samsung'da kaç kişi Android 13'te?"
        buradan okunur) ve <b>Sürümler</b> (platformun TÜM sürümleri, markadan bağımsız — "kaç
        kişi hâlâ eski Android'de?"). Marka, tarayıcının ya da uygulamanın bildirdiği model
        KODUNDAN önekle okunur (<code>SM-</code> → Samsung); tanınmayan kod <b>Diğer</b>'e düşer,
        uydurma marka atanmaz. Model satırı ham üretici kodudur (<code>SM-A176B</code>): kod →
        pazarlama adı çevirisi ("Galaxy A17") bilerek YAPILMIYOR, elle bakımı gereken bir tablo
        olurdu. <b>Apple her zaman "iPhone/iPad" düzeyinde</b>: Safari gerçek modeli (17 ↔ 14) hiç
        vermiyor. <b>Masaüstünde marka yok</b> (hiçbir tarayıcı model vermiyor), yalnızca sürümler.
        <b>Bilinmiyor</b> markası = modeli gizleyen Android tarayıcıları.
        <br />
        <br />
        <b>Masaüstü sürümlerinin başında işletim sistemi yazıyor</b> (<code>macOS</code>,{' '}
        <code>Windows</code>). ⚠ Oradaki sayı gerçek sürüm DEĞİL: tarayıcılar bütün Mac'lerde{' '}
        <code>10.15.7</code> gönderiyor, Windows 11 de kendini Windows 10 gibi bildiriyor (bu yüzden{' '}
        <b>Windows 10/11</b> tek satır). <b>Masaüstü "bilinmiyor"</b> = işletim sistemi tanınmadı
        (<b>Linux</b> / <b>ChromeOS</b> 23 Eylül 2026'dan beri adıyla yazılıyor).{' '}
        <b>Botlar sayılmıyor (30 Eylül 2026'dan beri):</b> tarayıcı kimliğinde Googlebot, bingbot,
        Meta'nın reklam inceleme botu gibi bir bot adı geçen ziyaretler dışarıda; kendini
        tanıtmayan botlar ayırt edilemediği için sayılmaya devam ediyor.{' '}
        <b>iPad "sürüm yok":</b> iPad Safari varsayılan olarak "masaüstü sitesi" kipinde açılıp
        kendini Mac gibi tanıtıyor ve gerçek sürümünü göndermiyor.
        <br />
        <br />
        <b>Üst satırın sayısı alt satırların toplamı olmayabilir:</b> platform, marka/model ve
        model-sürüm sayıları üç ayrı sorgudan geliyor, her biri kendi BENZERSİZ ziyaretçisini
        sayıyor. Aynı ziyaretçi aralık içinde işletim sistemini güncellerse iki sürüm satırında
        birden görünür (canlıda 30 gün: çapraz toplam 1655, gerçek benzersiz 1648). Üstteki sayı
        ve TOPLAM her zaman benzersiz ziyaretçidir; yüzdeler açılan satırlarda da GENEL toplamın
        payı. CSV ağacı düz verir, her satırın <b>Seviye</b>'si yazılı.
      </>
    ),
  },
  arkadaslik: {
    title: 'Arkadaşlık',
    body: (
      <>
        <b>Toplam Arkadaşlık</b> = kabul edilmiş karşılıklı bağ sayısı. <b>Bekleyen İstek</b> =
        henüz yanıtlanmamış istek. <b>Oluşturulan Davet Linki</b> / <b>Davetle Katılan Üye</b>{' '}
        davet akışının iki ucu — ikincisi birincisinin dönüşümüdür.
        <br />
        <br />
        Dört sayı da TÜM zamanlar; üstteki periyot kombosuna bağlı DEĞİL.
        <br />
        <br />
        <b>Zaman serisi grafiği 16 Eylül 2026'da kullanıcı kararıyla kaldırıldı</b>; sunucu
        serisi (<code>admin_friend_activity_series</code>) duruyor, yalnızca çizilmiyor.
      </>
    ),
  },
  'oyun-sayisi': {
    title: 'Oyun Sayısı',
    body: (
      <>
        <b>Bitirilen</b> = torba+raf boşalarak ya da pas turuyla gerçekten sonuna kadar oynanmış
        oyunlar. <b>Teslim</b> = süre aşımıyla biten oyunlar (yerelde 7 gün, Canlı'da 48 saatlik
        sıra penceresi) — gerçek bir oyun süresi yansıtmadıklarından "Bitirilen"e karışmaz ve süre
        grafiğine hiç girmezler.
        <br />
        <br />
        Üstteki kombolar birlikte çalışır: kaynak (Toplam/Canlı/Yapay Zeka), kapsam
        (Toplam/Kayıtlı/Misafir) ve oyuncu sayısı. Canlı ile Misafir birlikte seçilemez — Canlı
        oyunda tüm katılımcılar girişlidir.
        <br />
        <br />
        <b>Platform kırılımı</b> (16 Eylül 2026): <b>Web · iOS · Android · Diğer</b> serileri
        açılabilir ve dördü HER ZAMAN <b>Bitirilen</b>'e tam olarak toplanır. <b>Teslim</b>{' '}
        bilerek kırılmadı — terk bir platformun değil, 7 günlük/48 saatlik pencerenin sonucu.
        <br />
        <b>Diğer</b> DÖRT şeyi toplar: <b>misafir</b> yerel oyunlar (hesap satırı hiç
        açılmadığından platformu bilinemez), <b>17 Ağustos 2026 öncesi</b> oyunlar (kolon
        yoktu — o tarihe kadarki kayıtların %71'i <code>games</code> tablosundan geriye
        DOLDURULDU, kalanı bilinemez), <b>karma Canlı oyunlar</b> (canlıda ölçüldü: Canlı
        oyunların %40'ında katılımcılar farklı platformlarda, o oyun tek bir platforma
        yazılamaz) — ve şimdilik <b>MOBİL UYGULAMADAN biten oyunlar</b>.
        <br />
        ⚠ <b>Sonuncusu geçici ve kapanıyor:</b> damgayı yazan istemci kodu 16 Eylül 2026'da
        web'e, 1.1.1 sürümüyle uygulamaya girdi. Uygulamanın <b>1.1.1 öncesi</b> paketlerinden
        biten YZ oyunları hâlâ "Diğer"e düşer; kullanıcılar güncelledikçe azalır (2 Ekim
        2026'da ölçüldü: son 30 günde 533 platformsuz bitiş, son 2 günde yalnızca 2).
        Pencere 30 gün olduğundan eski satırlar grafikten ancak o sürede çıkar. Web tarafı
        ilk günden doğru sayıyor.
      </>
    ),
  },
  'aktif-saatler': {
    title: 'Aktif Saatler',
    body: (
      <>
        Oyun <b>bitişlerinin</b> günün hangi saatinde olduğu — <b>2 saatlik</b> dilimler,{' '}
        <b>son 30 gün</b>, saat dilimi <b>Europe/Istanbul</b>. Dilimin etiketi başlangıç
        saatidir: <code>22–24</code> = akşam 22:00 ile gece yarısı arası.
        <br />
        <br />
        <b>Neden bitiş:</b> başlangıç anı bir niyeti ölçer, bitiş anı gerçekten oynanmış bir
        oyunu. Kaynak <code>game_finishes</code> — misafir oyunlarını da kapsayan tek bitiş
        tablosu (<code>games</code> satırı yalnızca girişli kullanıcı için açılır).
        <br />
        <br />
        ⚠ <b>Teslim satırları bu grafiğe GİRMEZ.</b> Teslim, 7 günlük/48 saatlik zaman
        aşımının <b>dolduğu</b> anı taşır — bir insanın oyun bitirdiği anı değil. İçeri
        alınsaydı dağılıma insan davranışıyla ilgisi olmayan bir saat deseni karışırdı (son
        30 günde 152 teslim / 1199 bitirilen).
        <br />
        <br />
        <b>Bu grafik üstteki kombolara bağlı değil</b> (kaynak / kapsam / oyuncu sayısı) —
        kendi başına duran, sabit pencereli bir günlük ritim dağılımı.
        <br />
        <br />
        <b>Platform kırılımı:</b> <b>Web · iOS · Android · Diğer</b> segmentleri HER ZAMAN
        toplam bitişe tam olarak toplanır. <b>Diğer</b>'in tanımı "Oyun Sayısı" grafiğiyle
        birebir aynı.
        <br />
        ⚠ <b>"Diğer" = platformu kaydedilmemiş bitişler, neredeyse tamamı uygulamanın{' '}
        1.1.1 öncesi sürümlerinden.</b> <code>game_finishes.platform</code> damgasını web baştan
        beri, uygulama 1.1.1'den beri yazıyor; eski paketle biten oyunlar platformsuz düşer.
        Kullanıcılar güncelledikçe kapanıyor (2 Ekim 2026'da ölçüldü: son 30 günde 533
        platformsuz bitiş, son 2 günde yalnızca 2) ama pencere 30 gün olduğundan eski satırlar
        grafikten ancak o sürede çıkar — o zamana kadar "Diğer"in çoğu aslında iOS/Android.{' '}
        <b>Toplam çubuk yüksekliği bundan etkilenmez</b> — yalnızca rengin dağılımı eksik.
      </>
    ),
  },
  'aktif-gunler': {
    title: 'Aktif Günler',
    body: (
      <>
        Oyun <b>bitişlerinin</b> haftanın hangi gününde olduğu — <b>son 30 gün</b>, saat
        dilimi <b>Europe/Istanbul</b>. Hafta <b>Pazartesi</b> başlar, böylece Cumartesi ve
        Pazar yan yana, sağ uçta durur.
        <br />
        <br />
        <b>"Aktif Saatler"in ikizi</b> ve bu bir benzetme değil: aynı kaynak
        (<code>game_finishes</code>), aynı pencere, aynı platform kovaları, aynı teslim
        kuralı — tek fark kovanın kendisi. <b>İki grafiğin toplamı birbirini tutmak
        zorundadır</b> (20 Eylül 2026'da canlıda ölçüldü: ikisi de 1279). Tutmuyorsa biri
        değişmiş, öteki güncellenmemiştir.
        <br />
        <br />
        ⚠ <b>Teslim satırları bu grafiğe GİRMEZ</b> ve gerekçe burada saat grafiğindekinden
        <b> daha güçlü</b>: teslim, 7 günlük terk-edilme ya da 48 saatlik sıra zaman
        aşımının <b>dolduğu</b> anı taşır — ve yedi günlük bir gecikme haftanın gününü
        <b> korur</b>. Dahil edilseydi her teslim, terk edildiği günün kovasına düşüp
        dağılıma insan davranışıyla ilgisi olmayan ikinci bir desen bindirirdi.
        <br />
        <br />
        <b>Bu grafik üstteki kombolara bağlı değil</b> (kaynak / kapsam / oyuncu sayısı).
        <br />
        <br />
        <b>Platform kırılımı:</b> <b>Web · iOS · Android · Diğer</b> segmentleri HER ZAMAN
        toplam bitişe tam olarak toplanır; <b>Diğer</b>'in tanımı "Oyun Sayısı" ve "Aktif
        Saatler" ile birebir aynı. ⚠ <b>"Diğer" geçici olarak şişkin</b> — sebep "Aktif
        Saatler"dekiyle aynı: uygulamanın 1.1.1 öncesi paketleri <code>platform</code>{' '}
        damgasını yazmıyordu; güncellendikçe ve 30 günlük pencere kaydıkça kapanıyor.
      </>
    ),
  },
  'oyun-suresi': {
    title: 'Oyun Süresi (Medyan)',
    body: (
      <>
        <b>Medyan</b> — yarısı bundan kısa, yarısı uzun. Ortalama BİLEREK kullanılmıyor: dağılım
        çarpık (açık unutulan oyunlar) ve ortalamayı tipik oyunun kat kat üstüne çekiyor —
        ölçüldüğünde ortalama 246,6 dk iken medyan 18,1 dk çıkmıştı.
        <br />
        <br />
        <b>Uzun kuyruk (p90)</b> kutusu en uzun %10'un nerede başladığını söyler.
        <br />
        <br />
        <b>16 Eylül 2026'da grafikten kutulara geçti</b> ve değişen yalnızca sunum değil:
        kutular <b>pencerenin TAMAMININ</b> medyanını gösterir. Bu, grafikteki kova
        medyanlarından hesaplanamaz (medyanlar toplanamaz), o yüzden kendi sorgusu var —
        filtreler grafikle birebir aynı.
        <br />
        <br />
        <b>Günlere Yayılan</b> = Canlı oyunlar (48 saatlik sıra penceresi nedeniyle her zaman bu
        tarafta) + uygulama kapatılıp devam edilen yerel oyunlar. <b>Tek Oturumda</b> yalnızca
        uygulama hiç kapatılmadan bitirilen Yapay Zeka oyunlarını kapsar.
        <br />
        <br />
        Hiç biten oyunu olmayan kovada değer 0 değil BOŞ döner — 0 dakika "çok hızlı bitmiş oyun"
        gibi okunurdu.
      </>
    ),
  },
  'begeni-paylasma': {
    title: 'Beğeni / Paylaşma',
    body: (
      <>
        <b>Toplam Beğeni</b> = basılan kalp sayısı. <b>Toplam Paylaşılan Oyun</b> = en az bir
        kez paylaşılmış oyun sayısı. İkisi de TÜM zamanlar — üstteki periyot kombosuna bağlı
        DEĞİL.
        <br />
        <br />
        <b>Zaman serisi grafiği 16 Eylül 2026'da kullanıcı kararıyla kaldırıldı</b>; sunucu
        serisi (<code>admin_engagement_activity_series</code>) duruyor, yalnızca çizilmiyor.
      </>
    ),
  },
  'oyun-dagilimi': {
    title: 'Oyun Dağılımı',
    body: (
      <>
        Pencerede <b>biten</b> oyunların iki kırılımı — ikisi de AYNI kümeyi böler, yani iki
        pastanın toplamı birbirini tutmak zorundadır. <b>Teslimle biten oyun sayılmaz</b>
        ("Oyun Sayısı" grafiğindeki <b>Bitirilen</b> serisiyle birebir aynı tanım).
        <br />
        <br />
        <b>Soldaki: oyun tipi.</b> <b>Yapay Zeka</b> (Setup'taki "Yapay Zeka ile" sekmesi)
        = yerel/aynı-cihaz oyunlar, misafirler dahil; <b>Arkadaşınla</b> = Canlı oyunlar
        (oyun başına tek kez sayılır, her oyuncu için ayrı değil).{' '}
        <b>⚠ Bu bir OYUN TİPİ ayrımı, "rakip insandı" ayrımı DEĞİL</b> — Canlı bir oyunun
        boş koltuğu YZ ile doldurulabiliyor (22 Eylül 2026'da canlıda ölçüldü: 4 kişilik 8
        Canlı oyunun 5'inde bir YZ koltuğu vardı). Ayrım, oyunun Setup'ta hangi sekmeden
        başlatıldığıdır.
        <br />
        <br />
        <b>Sağdaki: masa büyüklüğü.</b> Aynı biten oyunlar, bu kez 2 ve 4 kişilik olarak.
        Altındaki satır toplamı yazar; <b>iki pastanın toplamı tutmuyorsa</b> kırılımda
        beklenmeyen bir oyuncu sayısı var demektir (satır bunu açıkça söyler).
        <br />
        <br />
        <b>Pencere sabit ve üstteki kombolara BAĞLI DEĞİL</b> ("Aktif Saatler"/"Aktif
        Günler" ile aynı karar) — bağlansaydı filtreler grafiğin ölçtüğü şeyi yok ederdi:
        kaynak "Canlı" seçiliyken soldaki pasta tek dilime, "2 kişilik" seçiliyken sağdaki
        pasta tek dilime düşerdi.
      </>
    ),
  },
  'yz-dengesi': {
    title: 'YZ Dengesi',
    body: (
      <>
        Yapay Zeka'ya karşı oynanan, teslimle bitmemiş oyunlarda İNSANIN derece oranı. Teslim
        satırları hariç — onlar bir beceri sonucu değil, 7 günlük terk-edilme cezasının kaydı;
        dahil edilseler YZ olduğundan güçlü görünürdü. Canlı oyunlar hiç sayılmaz.
        <br />
        <br />
        Sayıyı kutudaki <b>"rastgele"</b> değerine göre oku: insan oranı onun belirgin ALTINDAysa
        YZ fazla güçlü, çok ÜSTÜNDEyse fazla zayıf demektir. Bu, YZ algoritmasına dokunan bir
        değişikliğin regresyonunu yakalayan tek sayı.
        <br />
        <br />
        <b>İkincilik yalnızca 4 kişilikte var</b>, çünkü k-lig puanı orada ikinciliğe de veriliyor
        (2 kişilikte ikinci olmak kaybetmekle aynı şey, puan getirmez). Dengeyi asıl anlatan sayı
        bu ikisinin TOPLAMI: insan "puan alan" ilk iki dereceye ne sıklıkla giriyor? Rastgele bir
        sonuçta bu %50 olurdu — birincilik ve ikincilik yüzdelerini toplayıp o değerle karşılaştır.
        <br />
        <br />
        <b>Pencere (16 Aralık 2026):</b> varsayılan <b>Son 30 gün</b>; <b>Tümü</b> eski davranış.
        Tüm zamanlar, YZ ayarı değiştiği için eski oyunlarla karışır (Kolay 2 Kasım'da
        değişti: tümü %55 gösterirken sonrası %35 idi) — kadran kararı için 30 günü oku, ama
        kutudaki oyun sayısına bak: Kolay'da 30 günde ~20 oyun gelir, yüzde çok oynar.
        <br />
        <br />
        <b>Düzen (7 Ekim 2026):</b> sabit 3 × 3 ızgara, sütunlar YZ seviyesi (Kolay · Normal · Zor).
        Üst satır 2 kişilik birincilik, ortadaki 4 kişilik birincilik, alttaki 4 kişilik ikincilik.
        O seviyede henüz oyun yoksa kutu <b>—</b> gösterir. Seviyesiz (eski) kayıtlar Normal'dir. Hedefler YZ'nin kazanma oranı olarak Kolay ~%30, Normal ~%51, Zor ~%70 —
        yani insan birinciliği Kolay'da ~%70, Zor'da ~%30 bandında olmalı.
      </>
    ),
  },
  uyeler: {
    title: 'Üyeler',
    body: (
      <>
        Tüm kayıtlı kullanıcılar ve kayıt sırasında doldurdukları her alan — izinler dahil.
        Değerler CANLI: üye Hesap Ayarları'ndan bir alanı sonradan değiştirirse panel yeni
        değeri gösterir. Girilmemiş alanlar <b>—</b> ile yazılır. Tablo yana kaydırılır.
        <br />
        <br />
        <b>Onay</b> = e-postanın doğrulanıp doğrulanmadığı (<code>auth.users</code>). <b>Onaylı</b>{' '}
        satırında üstüne gelince onay TARİHİ çıkar; <b>Bekliyor</b> turuncudur çünkü geçici bir
        durumdur: onay maili 24 saat geçerli, ~20. saatte taze linkle bir hatırlatma gider ve{' '}
        <b>48. saatte hesap SİLİNİR</b> (saatlik süpürme). Yani buradaki "Bekliyor" satırları her
        zaman son iki günün kaydıdır — ölçüldü, 56 hesabın 4'ü onaysız ve dördü de 1 günden
        yeniydi. <b>Eskimiş bir "Bekliyor" görürsen bu bir arıza işaretidir</b> (süpürme durmuş
        demektir). Üstteki <b>"Yalnızca onaylanmamışlar"</b> düğmesi listeyi bunlara daraltır ve
        aramayla BİRLİKTE çalışır; onaysız hesap yoksa düğme hiç çizilmez.
        <br />
        <br />
        <b>Koşullar</b> = Kullanım Koşulları/Gizlilik onayı; kayıt formunda ZORUNLUDUR, yani
        "Hayır" pratikte yalnızca onayın kayda hiç geçmediği çok eski hesaplarda görünür.
        <b> Pazarlama</b> isteğe bağlıdır ve sonradan geri çekilebilir — "Hayır" bir eksik
        değil, kullanıcının tercihidir. <b>E-posta Bildirimi</b> ise tersi yönde çalışır
        (varsayılanı Açık, kullanıcı kapatabilir).
        <br />
        <br />
        <b>Kanal</b> kaydın hangi formdan geldiğini söyler (Direkt/Form); <b>Kaynak</b> ise
        kayıt anındaki `?ref=` etiketidir (Kaynak Hunisi'yle aynı alan). İkisi BAĞIMSIZ,
        karıştırılmamalı.
        <br />
        <br />
        CSV ekranda görüneni indirir: arama ve sıralama uygulanmış hâli.
      </>
    ),
  },
  hatalar: {
    title: 'Hatalar',
    body: (
      <>
        İstemcide (tarayıcı/uygulama) oluşup <b>hiçbir sunucu logunda iz bırakmayan</b> hatalar.
        Satırlar tek tek değil <b>gruplanmış</b> gelir: aynı tür + aynı mesaj imzası (ilk 160
        karakter) tek satırdır.
        <br />
        <br />
        <b>Kez</b> toplam kayıt sayısı, <b>Cihaz</b> ise kaç FARKLI cihazda olduğu —
        karıştırılmamalı: 40 kez / 1 cihaz bir kişinin döngüsü, 3 kez / 3 cihaz gerçek bir
        yaygın hatadır. <b>Derleme</b> sütunu hatanın hangi sürümde görüldüğünü söyler; düzeltme
        sonrası yalnızca ESKİ derlemede kalması "düzeldi" demektir.
        <br />
        <br />
        Beklenen durumlar (çevrimdışılık, sunucunun kendi reddi) <b>bilerek kaydedilmez</b> —
        buradaki her satır "birinin bakması gereken bir şey" olmalı. Yol (route) kimliklerden
        arındırılır (<code>/game/:id</code>), bir istemciden <b>saatte</b> en fazla 10 kayıt
        gönderilir.
        <br />
        <br />
        <b>Platform filtresi sayıları da daraltır:</b> eleme gruplamadan ÖNCE yapıldığı için
        "Android" seçiliyken <b>Kez</b> ve <b>Cihaz</b> yalnızca Android'i sayar. CSV ekranda
        görüneni indirir.
      </>
    ),
  },
  'geri-bildirim': {
    title: 'Geri Bildirim',
    body: (
      <>
        <b>Gelen</b> = kullanıcıların gönderdiği görüşler. <b>Gönderilen</b> = admin'in "Mesaj
        Gönder" ile yolladıkları (kayıt olarak burada durur, yanıtlanmaz).
        <br />
        <br />
        CSV ekranda görüneni indirir: seçili filtre uygulanmış hâli.
      </>
    ),
  },
};

type HintId = keyof typeof HINTS;

/**
 * Grafik/tablo altındaki tek satırlık VERİ notu. Artık açıklama için
 * kullanılmıyor (o metinler `HINTS`e taşındı) — geriye yalnızca kutulara
 * sığmayan aktivasyon dağılımı kaldı.
 */
const captionCls = 'text-[9px] font-mono text-muted leading-relaxed';

/**
 * Saati okunaklı bir etiketе çevirir (ilk oyuna kadar geçen medyan süre).
 * `formatDuration` BİLEREK kullanılmıyor: o, bir saatin altını "48:00" gibi
 * saat:dakika biçiminde yazıyor ve "48 saat" diye okunabiliyor — burada
 * ölçülen şey zaten çoğunlukla dakikalar mertebesinde.
 */
function formatHours(hours: number | null): string {
  if (hours === null) return '—';
  if (hours < 1) return `${Math.round(hours * 60)} dk`;
  if (hours < 48) return `${hours.toFixed(1).replace('.', ',')} sa`;
  return `${(hours / 24).toFixed(1).replace('.', ',')} gün`;
}

/**
 * Hata türünün okunabilir adı. Ham değerler (`uncaught`/`promise`/`boundary`/
 * `manual`) `src/utils/errorReporting.ts`'teki `ClientErrorKind` ile birebir —
 * biri değişirse burası da değişmeli. Tanınmayan bir tür OLDUĞU GİBİ gösterilir
 * (portun ileride ekleyeceği bir tür sessizce "—" olmasın diye).
 */
function errorKindLabel(kind: string): string {
  switch (kind) {
    case 'uncaught':
      return 'Yakalanmamış';
    case 'promise':
      return 'Promise';
    case 'boundary':
      return 'Çökme';
    case 'manual':
      return 'Bildirilen';
    default:
      return kind;
  }
}

/** "CSV İndir"/"Tablo Görünümü" gibi küçük alt çizgili aksiyon linkleri için ortak stil. */
const csvLinkCls =
  'text-[9px] font-mono uppercase tracking-[0.5px] text-muted underline underline-offset-2 active:opacity-70 transition-opacity shrink-0';

/**
 * Metrik tanımını açan `?` rozeti — her CSV'nin yanında, CSV'si olmayan iki
 * panelde bölüm başlığının yanında.
 *
 * Görsel dil `ScoreCard`/`PlayerScoreCard`'daki k-lig "?" rozetinden alındı
 * (yuvarlak, `border-muted`) — yeni bir gösterge icat edilmedi. Boyut oradaki
 * 14px yerine 13px: kardeşi olan "CSV İndir" 9px'lik bir satır ve 14px rozet
 * o satırı büyütüyordu.
 *
 * `py-1 -my-1`: dokunma alanını büyütürken layout ayak izini DEĞİŞTİRMİYOR
 * (negatif margin dolguyu birebir geri alıyor) — `FunnelV2Table`'ın
 * "Kişi / Oyun" düğmesindeki aynı desen.
 */
function InfoHint({ id, onOpen }: { id: HintId; onOpen: (id: HintId) => void }) {
  return (
    <button
      type="button"
      onClick={() => onOpen(id)}
      aria-label={`${HINTS[id].title} — bu nedir?`}
      className="shrink-0 p-1 -m-1 active:opacity-70 transition-opacity"
    >
      {/* Daire İÇ span'de: dolgu doğrudan butona verilseydi `rounded-full`
          15×23'lük bir elips üretirdi. */}
      <span className="w-[13px] h-[13px] rounded-full border border-muted text-muted text-[9px] font-mono leading-none flex items-center justify-center">
        ?
      </span>
    </button>
  );
}

/** CSV dosya adına (uzantısız temel isim) bugünün tarihini ekler — ör. "kelimeki-uyeler-2026-07-25.csv". */
function csvFilename(baseName: string): string {
  return `${baseName}-${new Date().toISOString().slice(0, 10)}.csv`;
}

/**
 * Sürüm tablolarının ORTAK gövdesi: ana kategori PLATFORM, satır açılınca o
 * platformun sürüm kırılımı (16 Eylül 2026, kullanıcı isteği: *"Sürüm
 * dağılımını expandible ana kategorilere getirip detayları altlarına
 * topla"*).
 *
 * İki çağıranı var ve ikisi AYNI soruyu farklı ölçüyle sorduğundan tek
 * gövdeyi paylaşıyorlar — "Sürüm Dağılımı" (oyun açılışı) ve "Bildirim İzni
 * Verenler" (kişi). Ayrışırlarsa okuyan "bunlar neden farklı davranıyor" diye
 * sorar; eski `DeviceOsTable`/`DeviceBrandTable` çiftinde (şimdi `DeviceTreeTable`) alınmış ders.
 *
 * ⚠ **[total] AYRI bir parametre, `groups`tan TOPLANMIYOR.** Bildirim izni
 * tablosunda değerler benzersiz KİŞİ ve iki gruba birden düşen biri toplamada
 * iki kez sayılırdı; o tablonun platform ve genel toplamlarını sunucu
 * `grouping sets` ile ayrı ayrı `distinct` hesaplıyor. Oyun açılışı sayan
 * tabloda toplama zaten doğru, ama sözleşme tek: toplamı ÇAĞIRAN verir.
 * Bu yüzden grup toplamlarının aritmetik olarak `total`a eşit olma
 * ZORUNLULUĞU YOKTUR (`DeviceTreeTable`teki aynı durum).
 *
 * ⚠ Yüzdeler HER ZAMAN genel toplamın payı — açılan satırlar da. Grubun payı
 * gösterilseydi açık satırların yüzdeleri kapalı satırlarınkiyle
 * kıyaslanamazdı (`DeviceTreeTable`in kuralının aynısı).
 *
 * ⚠ `useState` erken `return`ün ÜSTÜNDE — altına inerse boş/yüklenen durumda
 * hook atlanır ve React #300 patlar (`npm run verify-hook-order`).
 */
function PlatformVersionTable({
  groups,
  total,
  valueLabel,
  emptyLabel,
  csvBaseName,
  infoHint,
}: {
  groups: PlatformVersionGroup[] | null;
  total: number;
  valueLabel: string;
  emptyLabel: string;
  csvBaseName: string;
  infoHint?: ReactNode;
}) {
  const [acik, setAcik] = useState<ReadonlySet<string>>(() => new Set());

  // Boş/yüklenirken de `?` çizilir — GuestBreakdownTable ile aynı gerekçe.
  if (groups === null || groups.length === 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {groups === null ? 'Yükleniyor…' : emptyLabel}
        </div>
      </div>
    );
  }

  // ⚠ Yerel `const`a alınıyor: `handleExportCsv` bir fonksiyon bildirimi ve
  // TS, erken `return`ün daraltmasını kapanışın içine taşımıyor.
  const gruplar = groups;
  const yuzde = (n: number) => (total > 0 ? ((n / total) * 100).toFixed(2) : '0.00');
  // Sürümü olmayan istemci "bilinmiyor" döner — ekranda "—": web'in sürümü
  // YOK, bu bir eksik veri değil. Bildirim izni tablosunda ise aynı değer
  // "sürüm damgasından önce hizalanmış cihaz" demek; ikisi de "sayı yok"
  // değil "sürüm yok" anlamına geldiğinden gösterim ortak.
  const surumEtiketi = (v: string) => (v === 'bilinmiyor' ? '—' : v);

  function toggle(platform: string) {
    setAcik((onceki) => {
      const y = new Set(onceki);
      if (y.has(platform)) y.delete(platform);
      else y.add(platform);
      return y;
    });
  }

  // CSV platformu VE sürümü birlikte, DÜZ olarak verir — tabloyu katlamak
  // veriyi gizlemek değil, ekranı kısaltmak içindi (`DeviceTreeTable` ile aynı).
  function handleExportCsv() {
    downloadCsv(
      csvFilename(csvBaseName),
      ['İstemci', 'Sürüm', valueLabel, '%'],
      [
        ...gruplar.flatMap((g) => [
          [g.label, '(istemci toplamı)', g.value, yuzde(g.value)],
          ...g.versions.map((v) => [
            g.label,
            surumEtiketi(v.app_version),
            v.value,
            yuzde(v.value),
          ]),
        ]),
        ['TOPLAM', '', total, '100.00'],
      ],
    );
  }

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex items-center justify-end gap-2">
        {infoHint}
        <button type="button" onClick={handleExportCsv} className={csvLinkCls}>
          CSV İndir
        </button>
      </div>
      <div className="overflow-x-auto">
        <table className="w-auto text-[11px] font-mono border-collapse">
          <thead>
            <tr className="text-left text-muted border-b border-border">
              <th className="py-1.5 pr-8 font-bold uppercase tracking-[1px]">İstemci</th>
              <th className="py-1.5 pr-8 font-bold uppercase tracking-[1px] text-center">
                {valueLabel}
              </th>
              <th className="py-1.5 font-bold uppercase tracking-[1px] text-center">%</th>
            </tr>
          </thead>
          <tbody>
            {gruplar.map((g) => {
              const open = acik.has(g.platform);
              // Tek sürümlü platformda ok GÖSTERİLMEZ: açılınca aynı sayıyı
              // bir kez daha yazardı — web'in tek satırı ("—") tam bu durum.
              const acilir = g.versions.length > 1;
              return (
                <Fragment key={g.platform}>
                  <tr className="border-b border-border/50">
                    <td className="py-1.5 pr-8 text-text whitespace-nowrap">
                      {!acilir ? (
                        <span className="inline-block pl-[14px]">{g.label}</span>
                      ) : (
                        <button
                          type="button"
                          onClick={() => toggle(g.platform)}
                          aria-expanded={open}
                          aria-label={`${g.label} — sürüm kırılımını ${open ? 'kapat' : 'aç'}`}
                          className="tap-expand relative inline-flex items-center gap-1.5 active:opacity-70 transition-opacity"
                        >
                          {/* Ok DÖNÜYOR, iki ayrı ikon değil — cihaz
                              tablolarıyla aynı öğe, aynı hareket. */}
                          <svg
                            viewBox="0 0 10 6"
                            className={`w-[8px] h-[5px] shrink-0 transition-transform ${open ? 'rotate-180' : ''}`}
                            aria-hidden="true"
                          >
                            <path d="M1 1l4 4 4-4" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
                          </svg>
                          {g.label}
                        </button>
                      )}
                    </td>
                    <td className="py-1.5 pr-8 text-muted whitespace-nowrap text-center">{g.value}</td>
                    <td className="py-1.5 text-muted whitespace-nowrap text-center">{yuzde(g.value)}%</td>
                  </tr>
                  {open &&
                    g.versions.map((v) => (
                      <tr
                        key={`${g.platform}|${v.app_version}`}
                        className="border-b border-border/50 bg-panel/40"
                      >
                        <td className="py-1 pr-8 pl-5 text-muted whitespace-nowrap">
                          {surumEtiketi(v.app_version)}
                        </td>
                        <td className="py-1 pr-8 text-muted whitespace-nowrap text-center">{v.value}</td>
                        <td className="py-1 text-muted whitespace-nowrap text-center">{yuzde(v.value)}%</td>
                      </tr>
                    ))}
                </Fragment>
              );
            })}
            <tr className="border-b border-border/50">
              <td className="py-1.5 pr-8 text-text font-bold whitespace-nowrap">TOPLAM</td>
              <td className="py-1.5 pr-8 text-text font-bold whitespace-nowrap text-center">{total}</td>
              <td className="py-1.5 text-text font-bold whitespace-nowrap text-center">100.00%</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  );
}


/**
 * Cihaz AĞACI — Platform → Marka → Model → İşletim sistemi sürümü.
 *
 * 7 Ekim 2026, kullanıcı isteği: *"Cihaz ve cihaz markası tabloları
 * birleşemez mi? Android → Marka → Model"* + *"Samsung Android 13'te kaç kişi
 * var — modelin alt kırılımı olabilir"*. Önceki `DeviceOsTable` (platform →
 * sürüm) ve `DeviceBrandTable` (marka → model) bu tabloda birleşti; ayrı bir
 * "Cihaz Markası" tablosu YOK. Platform satırı açılınca iki dal çıkar:
 * **markalar** (her biri açılır: model → o modelin sürümleri) ve **Sürümler**
 * (platformun TÜM sürümleri, markadan bağımsız — "kaç kişi eski Android'de?"
 * sorusu markaya bakmadan bu daldan okunur). Masaüstünde marka yok, yalnızca
 * sürümler.
 *
 * ⚠ Yüzdeler HER ZAMAN genel toplamın payı — açılan satırlar da; yoksa açık
 * satırlar kapalılarla kıyaslanamaz (eski iki tablonun kuralı).
 * ⚠ Üst satırın sayısı alt satırların toplamı DEĞİL: üç ayrı RPC, bkz.
 * `deviceTree` (`src/utils/deviceLabels.ts`).
 * ⚠ `useState` erken `return`ün ÜSTÜNDE — altına inerse boş/yüklenen durumda
 * hook atlanır ve React #300 patlar (`npm run verify-hook-order`).
 */
function DeviceTreeTable({
  rows,
  infoHint,
}: {
  rows: DeviceTreePlatform[] | null;
  infoHint?: ReactNode;
}) {
  const [acik, setAcik] = useState<ReadonlySet<string>>(() => new Set());

  // Boş/yüklenirken de `?` çizilir — GuestBreakdownTable ile aynı gerekçe.
  if (rows === null || rows.length === 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {rows === null ? 'Yükleniyor…' : 'Bu aralıkta ziyaret yok.'}
        </div>
      </div>
    );
  }

  // ⚠ Yerel `const`a alınıyor: `handleExportCsv` bir fonksiyon bildirimi ve
  // TS, erken `return`ün daraltmasını kapanışın içine taşımıyor.
  const gruplar = rows;
  const toplam = gruplar.reduce((sum, r) => sum + r.visitors, 0);
  const yuzde = (n: number) => (toplam > 0 ? ((n / toplam) * 100).toFixed(2) : '0.00');

  function toggle(anahtar: string) {
    setAcik((onceki) => {
      const y = new Set(onceki);
      if (y.has(anahtar)) y.delete(anahtar);
      else y.add(anahtar);
      return y;
    });
  }

  // CSV ağacı DÜZ verir ve her satırın seviyesini yazar — tabloyu katlamak
  // veriyi gizlemek değil, ekranı kısaltmak içindi.
  function handleExportCsv() {
    const satirlar: (string | number)[][] = [];
    for (const g of gruplar) {
      const p = platformLabel(g.deviceType);
      satirlar.push([p, '', '', '', 'platform', g.visitors, yuzde(g.visitors)]);
      for (const b of g.brands) {
        satirlar.push([p, b.brand, '', '', 'marka', b.visitors, yuzde(b.visitors)]);
        for (const m of b.models) {
          const ad = m.deviceModel ?? 'model bildirmiyor';
          satirlar.push([p, b.brand, ad, '', 'model', m.visitors, yuzde(m.visitors)]);
          for (const v of m.versions) {
            satirlar.push([p, b.brand, ad, osVersionLabel(g.deviceType, v.osVersion), 'model-sürüm', v.visitors, yuzde(v.visitors)]);
          }
        }
      }
      for (const v of g.versions) {
        satirlar.push([p, '', '', osVersionLabel(g.deviceType, v.osVersion), 'platform-sürüm', v.visitors, yuzde(v.visitors)]);
      }
    }
    satirlar.push(['TOPLAM', '', '', '', '', toplam, '100.00']);
    downloadCsv(
      csvFilename('kelimeki-cihaz-agaci'),
      ['Platform', 'Marka', 'Model', 'İşletim Sistemi', 'Seviye', 'Ziyaretçi', '%'],
      satirlar,
    );
  }

  /** Tek satır: [seviye] girinti, açılabiliyorsa dönen ok, sayı ve yüzde. */
  function satir(
    anahtar: string,
    seviye: 0 | 1 | 2 | 3,
    etiket: string,
    visitors: number,
    acilabilir: boolean,
    ariaEk: string,
  ) {
    const open = acik.has(anahtar);
    const girinti = ['', 'pl-4', 'pl-8', 'pl-12'][seviye];
    return (
      <tr key={anahtar} className={`border-b border-border/50 ${seviye > 0 ? 'bg-panel/40' : ''}`}>
        <td className={`${seviye === 0 ? 'py-1.5 text-text' : 'py-1 text-muted'} pr-8 whitespace-nowrap ${girinti}`}>
          {acilabilir ? (
            <button
              type="button"
              onClick={() => toggle(anahtar)}
              aria-expanded={open}
              aria-label={`${etiket} — ${ariaEk} ${open ? 'kapat' : 'aç'}`}
              className="tap-expand relative inline-flex items-center gap-1.5 active:opacity-70 transition-opacity"
            >
              {/* Ok DÖNÜYOR, iki ayrı ikon değil — açık/kapalı aynı öğenin iki hâli. */}
              <svg
                viewBox="0 0 10 6"
                className={`w-[8px] h-[5px] shrink-0 transition-transform ${open ? 'rotate-180' : ''}`}
                aria-hidden="true"
              >
                <path d="M1 1l4 4 4-4" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
              </svg>
              {etiket}
            </button>
          ) : (
            // Açılacak alt satır YOKSA ok da yok — açılmayan oka basmak "bozuk" hissi verir.
            <span className="inline-block pl-[14px]">{etiket}</span>
          )}
        </td>
        <td className={`${seviye === 0 ? 'py-1.5' : 'py-1'} pr-8 text-muted whitespace-nowrap text-center`}>{visitors}</td>
        <td className={`${seviye === 0 ? 'py-1.5' : 'py-1'} text-muted whitespace-nowrap text-center`}>{yuzde(visitors)}%</td>
      </tr>
    );
  }

  const govde: ReactNode[] = [];
  for (const g of gruplar) {
    const pk = `p|${g.deviceType}`;
    const etiket = platformLabel(g.deviceType);
    govde.push(satir(pk, 0, etiket, g.visitors, g.brands.length + g.versions.length > 0, 'kırılımı'));
    if (!acik.has(pk)) continue;
    for (const b of g.brands) {
      const bk = `b|${g.deviceType}|${b.brand}`;
      govde.push(satir(bk, 1, b.brand, b.visitors, b.models.length > 0, 'model kırılımını'));
      if (!acik.has(bk)) continue;
      for (const m of b.models) {
        const mk = `m|${g.deviceType}|${b.brand}|${m.deviceModel ?? ''}`;
        govde.push(
          satir(mk, 2, m.deviceModel ?? 'model bildirmiyor', m.visitors, m.versions.length > 0, 'sürüm kırılımını'),
        );
        if (!acik.has(mk)) continue;
        for (const v of m.versions) {
          govde.push(
            satir(`${mk}|${v.osVersion ?? ''}`, 3, osVersionLabel(g.deviceType, v.osVersion), v.visitors, false, ''),
          );
        }
      }
    }
    // Platformun markadan bağımsız sürümleri. Marka dalı olmayan platformda
    // (masaüstü) doğrudan listelenir, ek bir "Sürümler" başlığına gerek yok.
    if (g.brands.length === 0) {
      for (const v of g.versions) {
        govde.push(satir(`v|${g.deviceType}|${v.osVersion ?? ''}`, 1, osVersionLabel(g.deviceType, v.osVersion), v.visitors, false, ''));
      }
    } else if (g.versions.length > 0) {
      const sk = `s|${g.deviceType}`;
      govde.push(
        satir(sk, 1, 'Sürümler', g.versions.reduce((a, v) => a + v.visitors, 0), true, 'tüm sürümleri'),
      );
      if (acik.has(sk)) {
        for (const v of g.versions) {
          govde.push(
            satir(`${sk}|${v.osVersion ?? ''}`, 2, osVersionLabel(g.deviceType, v.osVersion), v.visitors, false, ''),
          );
        }
      }
    }
  }

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex items-center justify-end gap-2">
        {infoHint}
        <button type="button" onClick={handleExportCsv} className={csvLinkCls}>
          CSV İndir
        </button>
      </div>
      <div className="overflow-x-auto">
        <table className="w-auto text-[11px] font-mono border-collapse">
          <thead>
            <tr className="text-left text-muted border-b border-border">
              <th className="py-1.5 pr-8 font-bold uppercase tracking-[1px]">Cihaz</th>
              <th className="py-1.5 pr-8 font-bold uppercase tracking-[1px] text-center">Ziyaretçi</th>
              <th className="py-1.5 font-bold uppercase tracking-[1px] text-center">%</th>
            </tr>
          </thead>
          <tbody>
            {govde}
            <tr className="border-b border-border/50">
              <td className="py-1.5 pr-8 text-text font-bold whitespace-nowrap">TOPLAM</td>
              <td className="py-1.5 pr-8 text-text font-bold whitespace-nowrap text-center">{toplam}</td>
              <td className="py-1.5 text-text font-bold whitespace-nowrap text-center">100.00%</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  );
}

/**
 * Kaynak hunisi (Büyüme > Kullanıcı): kaynak → kişi → başlayan → üye → oyun.
 *
 * "Ziyaretçi Kaynağı" tablosunun yerini aldı (16 Ağustos 2026, kullanıcı
 * isteği). İlk sütun eskisiyle AYNI sayı; üzerine iki adım eklendi.
 *
 * SÜTUNLAR İKİ AYRI KAYNAKTAN GELİYOR ve bu bilinçli: "Kişi" anonim
 * `guest_visits`ten, "Üye"/"Oyun" ise kayıt anında profile damgalanan
 * `profiles.signup_utm_source`tan. Aralarında join YOK — ziyaret satırlarını
 * hesaba bağlamak `PrivacyModal`daki anonimlik taahhüdünü bozardı. Bunun
 * doğal sonucu: bir satırda yalnızca ziyaretçi ya da yalnızca üye olabilir.
 *
 * İKİ GÖRÜNÜM: **Kişi / Oyun** (24 Eylül 2026, kullanıcı isteği: *"Bence bu
 * tablo elma armut karışmış. Burada görmek istediğimiz hangi kaynaktan kaç
 * kişi gelmiş, kaçı üye olmuş, kaçı oyun başlatmış, kaçı oyun bitirmiş…
 * Ayrıca başlayan, biten oyun ve ortalama oyun (kişi başı) kolonları da
 * olabilir alternatif olarak."*). Yerini aldığı `% / Sayı` düğmesi sayı
 * kipinde oyun ADEDİ, yüzde kipinde CİHAZ oranı gösteriyordu ve yüzdenin
 * tabanı sütuna göre değişiyordu (Başlayan → Gelen, Biten → Başlayan) —
 * canlıda Direkt'te 267 başlayan / 204 biten oyun "%6.4 / %10.5" okundu ve
 * "biten nasıl daha yüksek?" sorusunu doğurdu. Artık:
 *   - **Kişi**: Gelen · Üye · Oynayan Üye · Başlatan · Bitiren — hepsi KİŞİ;
 *     yüzde o satırın GELEN'ine göre, Oynayan Üye'ninki ise ÜYE'ye göre
 *     (`signup_players / signups`, kohort — aynı gün eklendi: davetle gelen
 *     önce üye olup sonra oynadığından misafir sütunlarında görünmüyordu).
 *   - **Oyun**: Başlayan Oyun · Biten Oyun · Oyun / Kişi (starts/starters).
 * Tek ekranda iki birim yan yana DURMAZ. RPC değişmedi; bütün sayılar zaten
 * dönüyordu, yalnızca sunum değişti.
 *
 * "Başlayan" 21 Ağustos 2026'da eklendi (ROADMAP #9) ve huninin KÖR olan
 * adımını kapatıyor: ilk Instagram kampanyasında 80 kişi / 0 üye / 0 oyun
 * ölçüldü, ama "Oyun" hem yalnızca BİTMİŞ oyunu hem yalnızca GİRİŞLİ
 * kullanıcıyı sayıyor — yani o 0, "kimse oynamadı" mı "kimse bitirmedi" mi
 * ayırt edilemiyordu. `game_starts` misafiri de sayıyor ve etiketini
 * ziyaretle AYNI anonim koddan alıyor, dolayısıyla `başlatan / kişi` bu
 * tablodaki tek gerçek cihaz-bazlı dönüşüm oranı.
 *
 * TABLO BAŞTAN SONA MİSAFİR HUNİSİ (22 Ağustos 2026, kullanıcı isteği:
 * *"gelenler üye olmadan kaç oyun başlatmış (başlayan), gelenler üye olmadan
 * kaç oyun bitirmiş (biten)"*). "Gelen" BAŞTAN BERİ misafir-only idi
 * (`App.tsx`: ziyaret kaydı yalnızca oturum kapalıyken yazılıyor), "Başlayan"
 * ile "Biten" karışıktı — yani tablo üç farklı kitleyi yan yana koyuyor ve
 * bunu hiçbir yerde söylemiyordu. Artık üçü de aynı kitle.
 *
 * "Biten"i ayırıp "Başlayan"ı bırakmak YANLIŞ olurdu: ikisi bir çift ve
 * `biten/başlayan` tamamlanma oranını besliyor; yalnız birini indirmek oranı
 * "misafir bitişi ÷ TÜM başlangıçlar" yapıp sessizce düşük gösterirdi. Bunun
 * için `game_starts`e bir `is_guest` bayrağı eklendi — `user_id` DEĞİL, çünkü
 * o tablo bilerek hesap kimliği taşımıyor (gizlilik taahhüdü); bir bayrak
 * hangi hesap olduğunu söylemediğinden taahhüt aynen ayakta.
 *
 * "Biten" sütunu 22 Ağustos 2026'da ESKİ "Oyun" sütununun YERİNE geldi ve bu
 * bir yeniden adlandırma DEĞİL, ölçünün kendisinin değişmesi. Eski sütun
 * `games` üzerinden yalnızca ÜYELERİN bitirdiği oyunu sayıyordu — yani
 * reklamdan gelen misafir trafiğinde TANIM GEREĞİ hep 0 görünüyordu (ölçüldü,
 * Instagram: 47 başlayan / 3 üye / 0 üye-oyunu) ve huninin son adımı gerçekte
 * hâlâ kördü: "Başlayan" ile karşılaştırılabilir bir bitiş ölçüsü yoktu.
 * `game_finishes` misafiri de sayıyor ve 22 Ağustos'tan beri kendi
 * `utm_source`'unu taşıyor. Eski ölçü SİLİNMEDİ — RPC hâlâ `member_games`
 * (üyelerin oyun adedi) ve `players` (benzersiz oynayan üye) döndürüyor,
 * ikisi de CSV'de duruyor, yalnızca tabloda gösterilmiyor. İkisi BİLEREK
 * korunuyor ve bu, üye tarafını ekrana taşımamanın da gerekçesi: onlar
 * üyenin KAYIT damgasından gelir, yani hesabı takip eder — bir üye başka bir
 * cihazdan oynarsa cihaz etiketi 'bilinmiyor'a düşer, kayıt damgası düşmez.
 * "Bu kanal değerli üye getirdi mi" sorusunun daha güvenilir cevabı budur;
 * cihaz etiketiyle ikinci bir üye ölçüsü üretmek aynı sorunun iki farklı
 * yanıtını doğururdu (bu kod tabanının en sık tekrarlayan hata sınıfı).
 *
 * SINIR: `üye/gelen` yalnızca İKİ UCU DA damgalanmış bir kaynakta gerçek bir
 * dönüşüm oranıdır — `?ref=instagram` ile gelen ziyaretçi de oradan üye olan
 * hesap da aynı etiketi taşıdığı için anlamlı. Taban 0 olan satırlarda (ör.
 * damgalama öncesi üyelerin toplandığı "bilinmiyor") oran HİÇ hesaplanmaz,
 * "—" gösterilir; sıfıra bölmek yerine "bilinmiyor" demek doğrusu. Oran
 * %100'ü aşabilir (iki ölçü ayrı dimension) ve bu bir hata değil — ekrandaki
 * `?` açıklaması bunu da söylüyor.
 *
 * CSV her zaman HAM SAYI verir (düğmeden bağımsız) — retention tablosundaki
 * aynı karar: yuvarlama kaybı olmaz, yüzde zaten yeniden hesaplanabilir.
 * `starters`/`member_games`/`players` tabloda hiç ayrı sütun değil, CSV'de var.
 */
/**
 * Tanıtım turu hunisi (Onboarding Faz 5, 8 Eylül 2026) — kaynak başına bir
 * satır. Kasten KÜÇÜK: `FunnelV2Table`'ın görünüm düğmesi/CSV'si burada yok,
 * çünkü tablo en çok iki satır ve altı sayı taşıyor.
 */
function SignupFunnelTable({
  rows,
  infoHint,
}: {
  rows: AdminSignupFunnelRow[] | null;
  infoHint?: ReactNode;
}) {
  // Boş/yüklenirken de `?` çizilir (öteki tablolarla aynı gerekçe).
  if (rows === null || rows.length === 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {rows === null ? 'Yükleniyor…' : 'Bu aralıkta veri yok.'}
        </div>
      </div>
    );
  }
  const etiket = (platform: string) => (platform === 'web' ? 'Web' : 'Uygulama');
  // Uygulama bu sayaca 1.1.2'den beri yazıyor (ROADMAP #35, #651); o sürüm
  // sahaya inene kadar açılış 0 gelir ve 0 "hiç açılmadı" değil "bilinmiyor"
  // demektir, "—" gösterilir.
  const olculmuyor = (r: AdminSignupFunnelRow) => r.platform === 'app' && r.starts === 0;
  const toplam = rows.reduce(
    (t, r) => ({ starts: t.starts + r.starts, completions: t.completions + r.completions }),
    { starts: 0, completions: 0 },
  );
  // Toplamın oranı yalnızca açılışı ölçülen satırlardan kurulabilir.
  const olculen = rows.filter((r) => !olculmuyor(r));
  const toplamOranTabani = olculen.reduce((t, r) => t + r.starts, 0);
  const toplamOranPayi = olculen.reduce((t, r) => t + r.completions, 0);
  const oranMetni = (pay: number, payda: number) =>
    payda > 0 ? `%${Math.round((pay / payda) * 100)}` : '—';
  return (
    <div className="flex flex-col gap-1.5">
      {infoHint && <div className="self-end">{infoHint}</div>}
      <div className="overflow-x-auto">
        <table className="w-full text-xs font-mono">
          <thead>
            <tr className="text-muted border-b border-border">
              <th className="text-left py-1 pr-2 font-normal">Platform</th>
              <th className="text-right py-1 px-2 font-normal">Açılış</th>
              <th className="text-right py-1 px-2 font-normal">Tamamlama</th>
              <th className="text-right py-1 pl-2 font-normal">Oran</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <tr key={row.platform} className="border-b border-border/50">
                <td className="text-left py-1 pr-2 text-text">{etiket(row.platform)}</td>
                <td className="text-right py-1 px-2 text-text">
                  {olculmuyor(row) ? '—' : row.starts}
                </td>
                <td className="text-right py-1 px-2 text-text">{row.completions}</td>
                <td className="text-right py-1 pl-2 text-text">
                  {olculmuyor(row) ? '—' : oranMetni(row.completions, row.starts)}
                </td>
              </tr>
            ))}
            <tr className="font-bold">
              <td className="text-left py-1 pr-2 text-text">Toplam</td>
              <td className="text-right py-1 px-2 text-text">{toplam.starts}</td>
              <td className="text-right py-1 px-2 text-text">{toplam.completions}</td>
              <td className="text-right py-1 pl-2 text-text">
                {oranMetni(toplamOranPayi, toplamOranTabani)}
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  );
}

const JOURNEY_LABEL: Record<string, string> = {
  landing: 'Karşılama sayfası',
  landing_cta: 'Uygulamaya geçti',
  app: 'Uygulama açıldı',
  tutorial_start: 'Tanıtımı açtı',
  tutorial_done: 'Tanıtımı bitirdi',
  tutorial_skip: 'Tanıtımı atladı',
  game_start: 'Oyun başladı',
  first_move: 'İlk hamle',
  move_5: '5. hamle',
  game_finish: 'Oyun bitti',
  signup_form: 'Kayıt formu',
  signup_done: 'Kayıt oldu',
  login: 'Giriş yaptı',
  store: 'Mağazaya gitti',
};

/**
 * Orada "ayrılmak" bounce değil, başarı: oturumu kapatan iki adım + mağaza
 * rozetine dokunmak (`store`, 28 Eylül 2026 — kişi uygulamayı kurmaya gitti)
 * + oyunu bitirmek (`game_finish`, 29 Eylül 2026 — Dönen görünümünde
 * "Oyun bitti — %100" en çok kaybettiren adım diye kırmızı yanıyordu).
 */
const JOURNEY_SUCCESS = new Set(['game_finish', 'signup_done', 'login', 'store']);

/**
 * Dönen (uygulamadan giren) oturumda karşılama adımları anlamsız: oturum
 * zaten uygulamada başladı; `landing_cta` orada yalnızca uygulama içindeki
 * bir bağlantıdan sonra, akışın ORTASINDA düşüyor ve en üst satırda
 * "Uygulamaya geçti 4" diye kafa karıştırıyordu (29 Eylül 2026).
 */
const JOURNEY_LANDING_ONLY = new Set(['landing', 'landing_cta']);

/**
 * Hiç gösterilmeyen adım: `landing_cta` ("Uygulamaya geçti") her zaman
 * "Uygulama açıldı" ile aynı sayıyı veriyordu (30 Eylül 2026 ölçümü: Yeni,
 * son 30 gün, 53 = 53; geçip açılmayan oturum 0) — aynı şeyi iki satır
 * söylüyordu (kullanıcı: *"Uygulamaya geçtiyi kaldırabiliriz"*). Veri
 * toplanmaya devam ediyor, yalnızca kartta yok.
 */
const JOURNEY_HIDDEN = new Set(['landing_cta']);

/**
 * Türetilmiş BİLGİ satırı — bir adım değil, sunucu okuma anında hesaplıyor
 * (`tutorial_skip`: tanıtımı açıp bitirmeden oyuna geçen oturum, 30 Eylül
 * 2026). Kimse orada "ayrılmıyor" (oyuna devam etti), Ayrılan/Ayrılma "—".
 */
const JOURNEY_INFO = new Set(['tutorial_skip']);

function formatJourneySeconds(sec: number | null): string {
  if (sec === null) return '—';
  if (sec < 60) return `${Math.round(sec)} sn`;
  if (sec < 3600) return `${Math.round(sec / 60)} dk`;
  return `${(sec / 3600).toFixed(1).replace('.', ',')} sa`;
}

/**
 * Ziyaretçi yolculuğu (23 Eylül 2026) — web misafir oturumlarının adım başına
 * ulaşan / burada ayrılan sayısı. Yazan taraf `utils/webJourney.ts`, sunucu
 * `admin_web_journey`. Hiç ulaşılmamış adım satırı gizlenir (karşılama
 * bugün yalnızca ilk kez gelene gösteriliyor, tanıtım yalnızca ilk oyunda
 * açılıyor — boş satırlar okumayı zorlaştırıyordu).
 */
function WebJourneyTable({
  rows,
  device,
  onDeviceChange,
  entry,
  onEntryChange,
  infoHint,
}: {
  rows: AdminWebJourneyRow[] | null;
  device: string;
  onDeviceChange: (v: string) => void;
  entry: string;
  onEntryChange: (v: string) => void;
  infoHint?: ReactNode;
}) {
  const toplam = rows ? rows.reduce((t, r) => t + r.left_here, 0) : 0;
  // Etkileşimsiz (yalnızca ilk pingi gelmiş) oturumlar sunucuda satırlardan
  // düşülüyor; sayı her satırda aynı, ilkinden okunur.
  const etkilesimsiz = rows?.[0]?.idle ?? 0;
  const gorunen = rows
    ? rows.filter(
        (r) =>
          r.reached > 0 &&
          !JOURNEY_HIDDEN.has(r.step) &&
          !(entry === 'app' && JOURNEY_LANDING_ONLY.has(r.step)),
      )
    : [];
  const karsilama = rows?.find((r) => r.step === 'landing');
  const ust = (
    <div className="flex items-center justify-between gap-2">
      <div className="flex items-center flex-wrap gap-2">
        {/* Yeni ↔ dönen (23 Eylül 2026): karta düşen ilk gerçek satır 205
            oyunluk, hesapsız düzenli bir misafirdi. Bounce sorusu YENİ
            ziyaretçi hakkında, bu yüzden varsayılan "Yeni". */}
        <AdminSelect
          value={entry}
          onChange={onEntryChange}
          options={[
            { value: 'landing', label: 'Yeni' },
            { value: 'app', label: 'Dönen' },
            { value: 'all', label: 'Tümü' },
          ]}
        />
        <AdminSelect
          value={device}
          onChange={onDeviceChange}
          options={[
            { value: 'all', label: 'Tüm Cihazlar' },
            { value: 'desktop', label: 'Masaüstü' },
            { value: 'ios', label: 'iOS' },
            { value: 'android', label: 'Android' },
          ]}
        />
        {rows !== null && (toplam > 0 || etkilesimsiz > 0) && (
          <span className="text-[11px] font-mono text-muted">
            {toplam} oturum{etkilesimsiz > 0 && ` · ${etkilesimsiz} etkileşimsiz`}
          </span>
        )}
      </div>
      {infoHint}
    </div>
  );
  if (rows === null || gorunen.length === 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {ust}
        <div className="text-xs font-mono text-muted text-center py-6">
          {rows === null ? 'Yükleniyor…' : 'Bu aralıkta veri yok.'}
        </div>
      </div>
    );
  }
  const enYuksek = Math.max(
    ...gorunen
      .filter((r) => !JOURNEY_SUCCESS.has(r.step) && !JOURNEY_INFO.has(r.step) && r.reached > 0)
      .map((r) => r.left_here / r.reached),
    0,
  );
  return (
    <div className="flex flex-col gap-1.5">
      {ust}
      <div className="overflow-x-auto">
        <table className="w-full text-xs font-mono">
          <thead>
            <tr className="text-muted border-b border-border">
              <th className="text-left py-1 pr-2 font-normal">Adım</th>
              <th className="text-right py-1 px-2 font-normal">Ulaşan</th>
              <th className="text-right py-1 px-2 font-normal">Ayrılan</th>
              <th className="text-right py-1 px-2 font-normal">Ayrılma</th>
              <th className="text-right py-1 px-2 font-normal">Hemen çıkan (&lt;3 sn)</th>
              <th className="text-right py-1 pl-2 font-normal">Süre</th>
            </tr>
          </thead>
          <tbody>
            {gorunen.map((row) => {
              const basari = JOURNEY_SUCCESS.has(row.step);
              const bilgi = JOURNEY_INFO.has(row.step);
              const oran = row.left_here / row.reached;
              // En çok kaybettiren adım vurgulanır: kartın sorduğu tek soru bu.
              const zirve = !basari && !bilgi && row.left_here > 0 && oran === enYuksek;
              return (
                <tr key={row.step} className="border-b border-border/50">
                  <td className={`text-left py-1 pr-2 ${zirve ? 'text-red font-bold' : 'text-text'}`}>
                    {JOURNEY_LABEL[row.step] ?? row.step}
                  </td>
                  <td className="text-right py-1 px-2 text-text">{row.reached}</td>
                  <td className="text-right py-1 px-2 text-text">{bilgi ? '—' : row.left_here}</td>
                  <td className={`text-right py-1 px-2 ${zirve ? 'text-red font-bold' : 'text-text'}`}>
                    {basari ? '✓' : bilgi ? '—' : `%${Math.round(oran * 100)}`}
                  </td>
                  <td className="text-right py-1 px-2 text-text">
                    {bilgi || row.left_fast === undefined ? '—' : row.left_fast}
                  </td>
                  <td className="text-right py-1 pl-2 text-muted">
                    {formatJourneySeconds(row.median_seconds)}
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      {karsilama && karsilama.left_here > 0 && karsilama.median_scroll !== null && (
        <p className="text-[11px] font-mono text-muted">
          Karşılamada ayrılanlar sayfanın medyan %{Math.round(karsilama.median_scroll)} kadarını
          gördü.
        </p>
      )}
    </div>
  );
}

/**
 * Hamle Avı kutuları (ROADMAP #48, 3 Kasım 2026): kaç kişi oynadı, toplam oyun, kişi başı ortalama,
 * bulma oranı, süre, seri, üye rekoru + günlük seri. Sözleşme ve sayım kuralları: `AdminHamleAviStats`.
 * `undefined` = yükleniyor, `null` = Supabase yok/veri yok.
 */
function HamleAviCard({
  stats,
  infoHint,
}: {
  stats: AdminHamleAviStats | null | undefined;
  infoHint?: ReactNode;
}) {
  if (!HAMLE_AVI_SERVER_ENABLED) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          Ölçüm KAPALI — gizlilik metni (mobil PR'ıyla birlikte) yayınlanınca açılır. Sunucu tarafı hazır.
        </div>
      </div>
    );
  }
  if (stats === undefined || stats === null) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {stats === undefined ? 'Yükleniyor…' : 'Veri yok.'}
        </div>
      </div>
    );
  }
  const pct = (n: number, d: number) => (d > 0 ? `%${Math.round((n / d) * 100)}` : '—');
  const num = (n: number | null | undefined, digits = 1) =>
    n === null || n === undefined ? '—' : n.toLocaleString('tr-TR', { maximumFractionDigits: digits });
  const perPlayer = stats.players > 0 ? stats.plays / stats.players : null;
  const boxes: { label: string; value: string; sub?: string }[] = [
    {
      label: 'Oynayan kişi',
      value: num(stats.players, 0),
      sub: `üye ${num(stats.players_members, 0)} · misafir ${num(stats.players_guests, 0)}`,
    },
    { label: 'Toplam oyun', value: num(stats.plays, 0) },
    { label: 'Kişi başı oyun', value: num(perPlayer), sub: 'ortalama' },
    {
      label: 'Bulma oranı',
      value: pct(stats.found, stats.plays),
      sub: `bulundu ${num(stats.found, 0)} · süre bitti ${num(stats.missed, 0)} · çıktı ${num(stats.left, 0)}`,
    },
    { label: 'Ort. bulma süresi', value: stats.avg_seconds_found === null ? '—' : `${num(stats.avg_seconds_found)} sn` },
    {
      label: 'Ort. seri',
      value: num(stats.avg_streak_lost),
      sub: `bozulurken · en yüksek seri ${num(stats.max_streak, 0)}`,
    },
    {
      label: 'Rekorlu üye',
      value: num(stats.members_with_record, 0),
      sub: `tüm zamanlar · ort. ${num(stats.avg_record)} · en yüksek ${num(stats.max_record, 0)}`,
    },
    {
      label: 'Üye başına görülen',
      value: num(stats.avg_seen_members),
      sub: `bulmaca · ${num(stats.members_total, 0)} üye`,
    },
  ];
  // Boş günler sıfırla doldurulur: çizgi grafik atlanan günleri doğrudan birleştirirdi.
  const daily = fillDailyGaps(stats.daily, { players: 0, plays: 0, found: 0 }, istanbulToday());
  return (
    <div className="flex flex-col gap-2" data-admin-hamle-avi="">
      {infoHint && <div className="self-end">{infoHint}</div>}
      <div className="grid grid-cols-2 min-[580px]:grid-cols-4 gap-2">
        {boxes.map((b) => (
          /* "YZ Dengesi" kutularıyla AYNI biçim (5 Kasım 2026, kullanıcı isteği):
             `btn-raised-neutral` kabartma, ortalı büyük değer, altında 8px büyük harfli
             etiket ve ayrıntı. Izgara (2/4 sütun) Hamle Avı'na özgü kaldı: 8 kutu var. */
          <div
            key={b.label}
            className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center"
          >
            <div className="font-mono text-xl font-bold text-text">{b.value}</div>
            <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">{b.label}</div>
            {b.sub && <div className="text-[8px] font-mono text-muted mt-0.5">{b.sub}</div>}
          </div>
        ))}
      </div>
      {daily.length === 0 ? (
        <div className="text-xs font-mono text-muted text-center py-3">Bu aralıkta oyun yok.</div>
      ) : (
        <GrowthChart
          data={daily}
          granularity="day"
          series={HAMLE_AVI_SERIES}
          defaultActiveKeys={['plays', 'players']}
          controls={<span className={sectionTitleCls}>Günlük — oyun / kişi</span>}
          csvBaseName="kelimeki-hamle-avi"
        />
      )}
    </div>
  );
}

/**
 * Kelime Avı kutuları (ROADMAP #56, 15 Aralık 2026): Hamle Avı kartının kardeşi. Sözleşme ve sayım
 * kuralları: `AdminKelimeAviStats`. `undefined` = yükleniyor, `null` = Supabase yok/veri yok.
 */
function KelimeAviCard({
  stats,
  infoHint,
}: {
  stats: AdminKelimeAviStats | null | undefined;
  infoHint?: ReactNode;
}) {
  if (stats === undefined || stats === null) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {stats === undefined ? 'Yükleniyor…' : 'Veri yok.'}
        </div>
      </div>
    );
  }
  const pct = (n: number, d: number) => (d > 0 ? `%${Math.round((n / d) * 100)}` : '—');
  const num = (n: number | null | undefined, digits = 1) =>
    n === null || n === undefined ? '—' : n.toLocaleString('tr-TR', { maximumFractionDigits: digits });
  const perPlayer = stats.players > 0 ? stats.rounds / stats.players : null;
  // Bulma oranı paydası PASSIZ: pas seriyi bozmaz, sonuç sayılmaz (sunucu `rounds` da pas hariç).
  const boxes: { label: string; value: string; sub?: string }[] = [
    {
      label: 'Oynayan kişi',
      value: num(stats.players, 0),
      sub: `üye ${num(stats.players_members, 0)} · misafir ${num(stats.players_guests, 0)}`,
    },
    { label: 'Toplam tur', value: num(stats.rounds, 0), sub: 'pas hariç' },
    { label: 'Kişi başı tur', value: num(perPlayer), sub: 'ortalama' },
    {
      label: 'Bulma oranı',
      value: pct(stats.found, stats.rounds),
      sub: `bulundu ${num(stats.found, 0)} · bulamadı ${num(stats.missed, 0)} · çıktı ${num(stats.left, 0)}`,
    },
    { label: 'Ort. tahmin', value: num(stats.avg_guesses_found, 2), sub: 'bulunanlarda' },
    { label: 'Ort. bulma süresi', value: stats.avg_seconds_found === null ? '—' : `${num(stats.avg_seconds_found)} sn` },
    {
      label: 'Ort. seri',
      value: num(stats.avg_streak_lost),
      sub: `bozulurken · en yüksek seri ${num(stats.max_streak, 0)}`,
    },
    {
      label: 'Pas',
      value: num(stats.passes, 0),
      sub: `tur başına ${stats.rounds > 0 ? num(stats.passes / stats.rounds, 2) : '—'}`,
    },
  ];
  const daily = fillDailyGaps(stats.daily, { players: 0, rounds: 0, found: 0 }, istanbulToday());
  return (
    <div className="flex flex-col gap-2" data-admin-kelime-avi="">
      {infoHint && <div className="self-end">{infoHint}</div>}
      <div className="grid grid-cols-2 min-[580px]:grid-cols-4 gap-2">
        {boxes.map((b) => (
          <div
            key={b.label}
            className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center"
          >
            <div className="font-mono text-xl font-bold text-text">{b.value}</div>
            <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">{b.label}</div>
            {b.sub && <div className="text-[8px] font-mono text-muted mt-0.5">{b.sub}</div>}
          </div>
        ))}
      </div>
      {daily.length === 0 ? (
        <div className="text-xs font-mono text-muted text-center py-3">Bu aralıkta tur yok.</div>
      ) : (
        <GrowthChart
          data={daily}
          granularity="day"
          series={KELIME_AVI_SERIES}
          defaultActiveKeys={['rounds', 'players']}
          controls={<span className={sectionTitleCls}>Günlük — tur / kişi</span>}
          csvBaseName="kelimeki-kelime-avi"
        />
      )}
    </div>
  );
}

/**
 * Harf Ağı kutuları (ROADMAP #57, 15 Aralık 2026): Kelime Avı kartının kardeşi. Sözleşme ve sayım
 * kuralları: `AdminHarfAgiStats`. `undefined` = yükleniyor, `null` = Supabase yok/veri yok.
 */
function HarfAgiCard({
  stats,
  infoHint,
}: {
  stats: AdminHarfAgiStats | null | undefined;
  infoHint?: ReactNode;
}) {
  if (stats === undefined || stats === null) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {stats === undefined ? 'Yükleniyor…' : 'Veri yok.'}
        </div>
      </div>
    );
  }
  const pct = (n: number, d: number) => (d > 0 ? `%${Math.round((n / d) * 100)}` : '—');
  const num = (n: number | null | undefined, digits = 1) =>
    n === null || n === undefined ? '—' : n.toLocaleString('tr-TR', { maximumFractionDigits: digits });
  const perPlayer = stats.players > 0 ? stats.rounds / stats.players : null;
  const boxes: { label: string; value: string; sub?: string }[] = [
    {
      label: 'Oynayan kişi',
      value: num(stats.players, 0),
      sub: `üye ${num(stats.players_members, 0)} · misafir ${num(stats.players_guests, 0)}`,
    },
    {
      label: 'Toplam tur',
      value: num(stats.rounds, 0),
      sub: `4×4 ${num(stats.rounds_4, 0)} · 5×5 ${num(stats.rounds_5, 0)}`,
    },
    { label: 'Kişi başı tur', value: num(perPlayer), sub: 'ortalama' },
    {
      label: 'Tamamlanan',
      value: pct(stats.completed, stats.rounds),
      sub: `süre ${num(stats.by_time, 0)} · bitir ${num(stats.by_finish, 0)} · çıktı ${num(stats.left, 0)}`,
    },
    { label: 'Ort. kelime', value: num(stats.avg_words), sub: 'tamamlananlarda' },
    {
      label: 'Ort. puan',
      value: num(stats.avg_score),
      sub: `4×4 ${num(stats.avg_score_4)} · 5×5 ${num(stats.avg_score_5)} · en yüksek ${num(stats.max_score, 0)}`,
    },
    {
      label: 'Doluluk',
      value: stats.avg_fill === null ? '—' : `%${Math.round(stats.avg_fill * 100)}`,
      sub: `bulunan / tahtadaki kelime · ort. en uzun ${num(stats.avg_longest)} harf`,
    },
    {
      label: 'Rekor kıran',
      value: num(stats.new_records, 0),
      sub: `ort. süre ${stats.avg_seconds === null ? '—' : `${num(stats.avg_seconds, 0)} sn`}`,
    },
  ];
  const daily = fillDailyGaps(stats.daily, { players: 0, rounds: 0, completed: 0 }, istanbulToday());
  return (
    <div className="flex flex-col gap-2" data-admin-harf-agi="">
      {infoHint && <div className="self-end">{infoHint}</div>}
      <div className="grid grid-cols-2 min-[580px]:grid-cols-4 gap-2">
        {boxes.map((b) => (
          <div
            key={b.label}
            className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center"
          >
            <div className="font-mono text-xl font-bold text-text">{b.value}</div>
            <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">{b.label}</div>
            {b.sub && <div className="text-[8px] font-mono text-muted mt-0.5">{b.sub}</div>}
          </div>
        ))}
      </div>
      {daily.length === 0 ? (
        <div className="text-xs font-mono text-muted text-center py-3">Bu aralıkta tur yok.</div>
      ) : (
        <GrowthChart
          data={daily}
          granularity="day"
          series={HARF_AGI_SERIES}
          defaultActiveKeys={['rounds', 'players']}
          controls={<span className={sectionTitleCls}>Günlük — tur / kişi</span>}
          csvBaseName="kelimeki-harf-agi"
        />
      )}
    </div>
  );
}

function TutorialFunnelTable({
  rows,
  infoHint,
}: {
  rows: AdminTutorialFunnelRow[] | null;
  infoHint?: ReactNode;
}) {
  // Boş/yüklenirken de `?` çizilir (öteki tablolarla aynı gerekçe).
  if (rows === null || rows.length === 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {rows === null ? 'Yükleniyor…' : 'Bu aralıkta veri yok.'}
        </div>
      </div>
    );
  }
  return (
    <div className="flex flex-col gap-1.5">
      {infoHint && <div className="self-end">{infoHint}</div>}
      <div className="overflow-x-auto">
        <table className="w-full text-xs font-mono">
          <thead>
            <tr className="text-muted border-b border-border">
              <th className="text-left py-1 pr-2 font-normal">Kaynak</th>
              <th className="text-right py-1 px-2 font-normal">Başlatma</th>
              <th className="text-right py-1 px-2 font-normal">Bitirme</th>
              <th className="text-right py-1 px-2 font-normal">Oran</th>
              <th className="text-right py-1 pl-2 font-normal">Atlayan</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => {
              // Oran ADET üzerinden (15 Eylül 2026'da cihazdan çevrildi).
              // Gerekçe: port `anon_id` YAZMIYOR (`games_api.dart` →
              // `'anon_id': null`) ve `count(distinct anon_id)` NULL saymaz,
              // yani cihaz paydası YALNIZCA web'i görüyordu. Ölçüldü: son 30
              // günde 13 `auto` başlangıcının 11'i iOS'tan geliyordu ve kart
              // %85 yerine %50 yazıyordu (payda 2 web cihazı). Adet paydasının
              // bilinen bedeli — iki kez açıp bir kez bitiren cihaz oranı biraz
              // düşürür — kabul edildi: kitlenin %15'ini ölçmektense tamamını
              // biraz gürültülü ölçmek. Port damgalamayı eklerse cihaza geri
              // dönülebilir (ROADMAP → "Port anonim cihaz damgası").
              const oran = row.starts > 0 ? Math.round((row.finishes / row.starts) * 100) : null;
              const sahneler = Object.entries(row.skip_steps ?? {}).sort(
                (a, b) => Number(a[0]) - Number(b[0]),
              );
              return (
                <tr key={row.source} className="border-b border-border/50 align-top">
                  <td className="text-left py-1 pr-2 text-text">
                    {row.source === 'replay' ? 'Tekrar' : 'Otomatik'}
                    {sahneler.length > 0 && (
                      <div className="text-[10px] text-muted leading-tight pt-0.5">
                        bırakılan sahne: {sahneler.map(([k, n]) => `${k}. (${n})`).join(' · ')}
                      </div>
                    )}
                  </td>
                  <td className="text-right py-1 px-2 text-text">
                    {row.starts} <span className="text-muted">({row.starters})</span>
                  </td>
                  <td className="text-right py-1 px-2 text-text">
                    {row.finishes} <span className="text-muted">({row.finishers})</span>
                  </td>
                  <td className="text-right py-1 px-2 text-text">
                    {oran === null ? '—' : `%${oran}`}
                  </td>
                  <td className="text-right py-1 pl-2 text-text">{row.skips}</td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}

/**
 * Huni v2 (24 Eylül 2026, `docs/decisions/funnel-v2.md`) — KOHORT tablosu:
 * bütün sütunlar pencerede İLK KEZ gelen (`land`) AYNI cihaz kümesini sayar,
 * yani her oran ≤ %100. Satırlar platform → kanal → ham `?ref=` etiketi.
 * Eski Kaynak Hunisi'nin misafir yarısının yerini aldı; üye yarısı
 * "Kanal → Üye Kalitesi"nde (`MemberQualityTable`) yaşıyor.
 *
 * "Üye" sütunu `FUNNEL_MEMBER_EVENTS_ENABLED` kapalıyken "—" gösterir —
 * orada "0" yazmak "kimse üye olmadı" derdi. Bayrak gizlilik metninin
 * 24 Eylül 2026 güncellemesiyle (ROADMAP #36) açıldı.
 *
 * ⚠ `useState`ler erken `return`ün ÜSTÜNDE (`npm run verify-hook-order`).
 */
function FunnelV2Table({
  rows,
  infoHint,
}: {
  rows: AdminFunnelRow[] | null;
  infoHint?: ReactNode;
}) {
  const [gorunum, setGorunum] = useState<'kisi' | 'oyun'>('kisi');
  const [acik, setAcik] = useState<ReadonlySet<string>>(() => new Set());
  if (rows === null || rows.length === 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {rows === null ? 'Yükleniyor…' : 'Bu aralıkta veri yok.'}
        </div>
      </div>
    );
  }
  const g = groupFunnelV2(rows, FUNNEL_EXISTING_CHANNEL);
  const uyeVar = FUNNEL_MEMBER_EVENTS_ENABLED || g.total.signed_up > 0;

  function toggle(key: string) {
    setAcik((onceki) => {
      const y = new Set(onceki);
      if (y.has(key)) y.delete(key);
      else y.add(key);
      return y;
    });
  }

  function handleExportCsv() {
    const satir = (p: string, k: string, e: string, r: FunnelV2Totals) => [
      p,
      k,
      e,
      r.land,
      r.returned,
      r.signed_up,
      r.started,
      r.moved5,
      r.finished,
      r.games_started,
      r.games_finished,
      r.store,
      r.store_devices,
      r.kelime_avi,
      r.hamle_avi,
      r.harf_agi,
    ];
    downloadCsv(
      csvFilename('kelimeki-huni-v2'),
      ['Platform', 'Kanal', 'Kaynak', 'Land', 'Geri Gelen (2+ gün)', 'Üye', 'Oyun Başlatan', '5. Hamle', 'Oyun Bitiren', 'Başlayan Oyun', 'Biten Oyun', 'Mağaza (oturum)', 'Mağaza (cihaz)', 'Kelime Avı', 'Hamle Avı', 'Harf Ağı'],
      [
        ...g.platforms.flatMap((p) =>
          p.channels.flatMap((c) => c.sources.map((src) => satir(p.label, c.label, src.source, src))),
        ),
        satir('TOPLAM', '', '', g.total),
        ['Eski cihaz (kohort dışı)', FUNNEL_EXISTING_CHANNEL, '', g.existing, '', '', '', '', '', '', '', '', '', '', '', ''],
      ],
    );
  }

  const pct = (n: number, taban: number) => `${((n / taban) * 100).toFixed(1)}%`;

  function hucre(n: number | null, taban: number): ReactNode {
    if (n === null) return '—';
    if (taban <= 0) return String(n);
    return (
      <>
        {n}
        <span className="opacity-60 ml-1">{pct(n, taban)}</span>
      </>
    );
  }

  const basliklar =
    gorunum === 'kisi'
      ? ['Land', 'Mağaza (cihaz)', 'Mağaza (oturum)', '2+ Gün', 'Üye', 'Başlatan', '5. Hamle', 'Bitiren', 'Kelime Avı', 'Hamle Avı', 'Harf Ağı']
      : ['Başlayan Oyun', 'Biten Oyun', 'Oyun / Kişi'];

  function hucreler(r: FunnelV2Totals): ReactNode[] {
    if (gorunum === 'kisi') {
      return [
        String(r.land),
        // Mağaza (29 Eylül 2026): reklamın telefon ziyaretçisi sitede
        // oynamıyor, mağazaya gidiyor — öteki sütunlar onu hiç görmüyordu.
        // `store_devices` (18 Ekim 2026): kohort CİHAZI, taban Land → oran
        // okunabilir. `store` ise OTURUM (`web_sessions`, `?ref=`): Land ile
        // aynı birim DEĞİL, yüzdesiz düz sayı.
        hucre(r.store_devices, r.land),
        String(r.store),
        hucre(r.returned, r.land),
        hucre(uyeVar ? r.signed_up : null, r.land),
        hucre(r.started, r.land),
        // 5. Hamle (ROADMAP #52, 11 Aralık 2026): tabanı BAŞLATAN — "oyuna
        // başlayanların yüzde kaçı oyuna gerçekten girdi". İstemciler 1.1.9
        // treniyle yazmaya başlar; öncesi 0 (açıklamada yazıyor).
        hucre(r.moved5, r.started),
        // Tabanı BAŞLATAN: "oyuna başlayanların yüzde kaçı bitirdi".
        hucre(r.finished, r.started),
        // Kelime Avı (ROADMAP #54, 12 Aralık 2026): tabanı LAND — oyundan
        // bağımsız bir yüzey, "gelen cihazların yüzde kaçı denedi".
        hucre(r.kelime_avi, r.land),
        // 30 Aralık 2026: anonim tur tablolarından (sonucu kaydedilen ≥1 tur).
        hucre(r.hamle_avi, r.land),
        hucre(r.harf_agi, r.land),
      ];
    }
    return [
      String(r.games_started),
      String(r.games_finished),
      r.started > 0 ? (r.games_started / r.started).toFixed(1) : '—',
    ];
  }

  function sayilar(r: FunnelV2Totals, cls: string) {
    const h = hucreler(r);
    return h.map((c, i) => (
      <td key={i} className={`${cls} ${i < h.length - 1 ? 'pr-8' : ''} whitespace-nowrap text-center`}>
        {c}
      </td>
    ));
  }

  const ok = (open: boolean) => (
    <svg
      viewBox="0 0 10 6"
      className={`w-[8px] h-[5px] shrink-0 transition-transform ${open ? 'rotate-180' : ''}`}
      aria-hidden="true"
    >
      <path d="M1 1l4 4 4-4" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex items-center justify-end gap-3">
        <button
          type="button"
          onClick={() => setGorunum((v) => (v === 'kisi' ? 'oyun' : 'kisi'))}
          aria-pressed={gorunum === 'oyun'}
          aria-label={gorunum === 'kisi' ? 'Oyun sayılarına geç' : 'Kişi sayılarına geç'}
          className="text-[9px] font-mono uppercase tracking-[0.5px] py-1 -my-1 active:opacity-70 transition-opacity shrink-0"
        >
          <span className={gorunum === 'kisi' ? 'text-accent font-bold' : 'text-muted'}>Kişi</span>
          <span className="text-muted"> / </span>
          <span className={gorunum === 'oyun' ? 'text-accent font-bold' : 'text-muted'}>Oyun</span>
        </button>
        <button type="button" onClick={handleExportCsv} className={`${csvLinkCls} py-1 -my-1`}>
          CSV İndir
        </button>
        {infoHint}
      </div>
      <div className="overflow-x-auto">
        <table className="w-auto text-[11px] font-mono border-collapse">
          <thead>
            <tr className="text-left text-muted border-b border-border">
              <th className="py-1.5 pr-8 font-bold uppercase tracking-[1px]">Kaynak</th>
              {basliklar.map((b, i) => (
                <th
                  key={b}
                  className={`py-1.5 ${i < basliklar.length - 1 ? 'pr-8' : ''} font-bold uppercase tracking-[1px] text-center whitespace-nowrap`}
                >
                  {b}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {g.platforms.map((p) => (
              <Fragment key={p.platform}>
                <tr className="border-b border-border">
                  <td className="py-1.5 pr-8 text-text font-bold whitespace-nowrap">{p.label}</td>
                  {sayilar(p, 'py-1.5 text-text font-bold')}
                </tr>
                {p.channels.map((c) => {
                  const key = `${p.platform}:${c.channel}`;
                  const open = acik.has(key);
                  const acilir = c.sources.length > 1;
                  return (
                    <Fragment key={key}>
                      <tr className="border-b border-border/50">
                        <td className="py-1.5 pr-8 pl-3 text-text whitespace-nowrap">
                          {!acilir ? (
                            <span className="inline-block pl-[14px]">{c.label}</span>
                          ) : (
                            <button
                              type="button"
                              onClick={() => toggle(key)}
                              aria-expanded={open}
                              aria-label={`${p.label} ${c.label} — kaynak kırılımını ${open ? 'kapat' : 'aç'}`}
                              className="tap-expand relative inline-flex items-center gap-1.5 active:opacity-70 transition-opacity"
                            >
                              {ok(open)}
                              {c.label}
                            </button>
                          )}
                        </td>
                        {sayilar(c, 'py-1.5 text-muted')}
                      </tr>
                      {open &&
                        c.sources.map((src) => (
                          <tr key={src.source} className="border-b border-border/50 bg-panel/40">
                            <td className="py-1 pr-8 pl-8 text-muted whitespace-nowrap">{src.source}</td>
                            {sayilar(src, 'py-1 text-muted')}
                          </tr>
                        ))}
                    </Fragment>
                  );
                })}
              </Fragment>
            ))}
            <tr className="border-t border-border">
              <td className="py-1.5 pr-8 text-text font-bold whitespace-nowrap">TOPLAM</td>
              {sayilar(g.total, 'py-1.5 text-text font-bold')}
            </tr>
          </tbody>
        </table>
      </div>
      <p className="text-[10px] font-mono text-muted">
        Eski cihaz (kohort dışı): {g.existing}
        {!uyeVar && ' · Üye sütunu gizlilik metni güncellenince dolacak'}
      </p>
    </div>
  );
}

/**
 * Kanal → Üye Kalitesi (24 Eylül 2026) — Kaynak Hunisi'nin yerini aldı.
 * Kullanıcı: *"V1'i de farklı bir bakış açısı için modifiye edip tutmak
 * mümkün mü? Rakamların anlamlı olduğu başka bir versiyon gibi."*
 *
 * KOHORT: pencerede hesap açan üyeler, kayıt anındaki etikete göre; her
 * sütun o üyelerin kaçının oraya ulaştığını sayar (oran ≤ %100, taban
 * hep ÜYE). Misafir sütunları bilerek YOK — üç ayrı anonim tablodan,
 * farklı başlangıç tarihleriyle besleniyorlardı ve güvenilmezdiler; o soru
 * artık Huni v2'nin (`FunnelV2Table`). Gerekçe:
 * `supabase/migrations/20260924151205_admin_member_quality.sql`.
 *
 * Satır AÇILINCA kanalın ham etiketleri görünür (16 Eylül 2026 kararı:
 * *"expandible ana kategorilere getirip detayları altlarına topla"*);
 * grubun sayısı alt satırların TOPLAMI — gerekçe `groupMemberQuality`de.
 *
 * ⚠ `useState` erken `return`ün ÜSTÜNDE (`npm run verify-hook-order`).
 */
function MemberQualityTable({
  rows,
  infoHint,
}: {
  rows: AdminMemberQualityRow[] | null;
  infoHint?: ReactNode;
}) {
  const [acik, setAcik] = useState<ReadonlySet<string>>(() => new Set());
  if (rows === null || rows.length === 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {rows === null ? 'Yükleniyor…' : 'Bu aralıkta yeni üye yok.'}
        </div>
      </div>
    );
  }
  const gruplar = groupMemberQuality(rows);
  const total: MemberQualityTotals = rows.reduce(
    (a, r) => ({
      members: a.members + r.members,
      players: a.players + r.players,
      players_7d: a.players_7d + r.players_7d,
      returning_players: a.returning_players + r.returning_players,
      games: a.games + r.games,
    }),
    { members: 0, players: 0, players_7d: 0, returning_players: 0, games: 0 },
  );

  function toggle(channel: string) {
    setAcik((onceki) => {
      const y = new Set(onceki);
      if (y.has(channel)) y.delete(channel);
      else y.add(channel);
      return y;
    });
  }

  function handleExportCsv() {
    const satir = (kanal: string, kaynak: string, r: MemberQualityTotals) => [
      kanal,
      kaynak,
      r.members,
      r.players,
      r.players_7d,
      r.returning_players,
      r.games,
    ];
    downloadCsv(
      csvFilename('kelimeki-uye-kalitesi'),
      ['Kanal', 'Kaynak', 'Üye', 'Oynayan', '7 Günde Oynayan', '2+ Günde Oynayan', 'Biten Oyun'],
      [
        ...gruplar.flatMap((g) => g.sources.map((r) => satir(g.label, r.source, r))),
        satir('TOPLAM', '', total),
      ],
    );
  }

  function hucre(n: number, uye: number): ReactNode {
    if (uye <= 0) return String(n);
    return (
      <>
        {n}
        <span className="opacity-60 ml-1">{`${((n / uye) * 100).toFixed(0)}%`}</span>
      </>
    );
  }

  const basliklar = ['Üye', 'Oynayan', '7 Günde', '2+ Gün', 'Oyun / Üye'];

  function sayilar(r: MemberQualityTotals, cls: string) {
    const h: ReactNode[] = [
      String(r.members),
      hucre(r.players, r.members),
      hucre(r.players_7d, r.members),
      hucre(r.returning_players, r.members),
      r.members > 0 ? (r.games / r.members).toFixed(1) : '—',
    ];
    return h.map((c, i) => (
      <td key={i} className={`${cls} ${i < h.length - 1 ? 'pr-8' : ''} whitespace-nowrap text-center`}>
        {c}
      </td>
    ));
  }

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex items-center justify-end gap-3">
        <button type="button" onClick={handleExportCsv} className={`${csvLinkCls} py-1 -my-1`}>
          CSV İndir
        </button>
        {infoHint}
      </div>
      <div className="overflow-x-auto">
        <table className="w-auto text-[11px] font-mono border-collapse">
          <thead>
            <tr className="text-left text-muted border-b border-border">
              <th className="py-1.5 pr-8 font-bold uppercase tracking-[1px]">Kanal</th>
              {basliklar.map((b, i) => (
                <th
                  key={b}
                  className={`py-1.5 ${i < basliklar.length - 1 ? 'pr-8' : ''} font-bold uppercase tracking-[1px] text-center whitespace-nowrap`}
                >
                  {b}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {gruplar.map((g) => {
              const open = acik.has(g.channel);
              // Tek etiketli kanalda ok GÖSTERİLMEZ: açılınca aynı sayıyı bir
              // kez daha yazardı. Sıfır satırın (üye getirmeyen kanal) etiketi yok.
              const acilir = g.sources.length > 1;
              return (
                <Fragment key={g.channel}>
                  <tr className="border-b border-border/50">
                    <td className="py-1.5 pr-8 text-text whitespace-nowrap">
                      {!acilir ? (
                        <span className="inline-block pl-[14px]">{g.label}</span>
                      ) : (
                        <button
                          type="button"
                          onClick={() => toggle(g.channel)}
                          aria-expanded={open}
                          aria-label={`${g.label} — kaynak kırılımını ${open ? 'kapat' : 'aç'}`}
                          className="tap-expand relative inline-flex items-center gap-1.5 active:opacity-70 transition-opacity"
                        >
                          <svg
                            viewBox="0 0 10 6"
                            className={`w-[8px] h-[5px] shrink-0 transition-transform ${open ? 'rotate-180' : ''}`}
                            aria-hidden="true"
                          >
                            <path d="M1 1l4 4 4-4" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" />
                          </svg>
                          {g.label}
                        </button>
                      )}
                    </td>
                    {sayilar(g, 'py-1.5 text-muted')}
                  </tr>
                  {open &&
                    g.sources.map((row) => (
                      <tr key={row.source} className="border-b border-border/50 bg-panel/40">
                        <td className="py-1 pr-8 pl-5 text-muted whitespace-nowrap">{row.source}</td>
                        {sayilar(row, 'py-1 text-muted')}
                      </tr>
                    ))}
                </Fragment>
              );
            })}
            <tr className="border-b border-border/50">
              <td className="py-1.5 pr-8 text-text font-bold whitespace-nowrap">TOPLAM</td>
              {sayilar(total, 'py-1.5 text-text font-bold')}
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  );
}

/**
 * Retention kohort tablosu (Büyüme > Kullanıcı) — satır: kayıt haftası,
 * sütun: kayıttan sonraki hafta (H0 = kayıt haftasının kendisi).
 *
 * Hücrenin zemin tonu TEK bir hueyle (accent) açıktan koyuya gider — kohort
 * tablolarında gökkuşağı palet bir anti-desendir (renk sırası büyüklük sırası
 * değildir). Ton yalnızca ikincil bir işaret: oran her hücrede SAYIYLA da
 * yazıyor, yani bilgi asla renge tek başına bağlı değil (renk körlüğü/baskı).
 *
 * Azami ton `MAX_TINT`te durur ve bu ölçülmüş bir sınırdır: `text-text`
 * (#1B2430) o zeminde 6.7:1 kontrast veriyor (WCAG AA 4.5:1'in üstünde).
 * Hücre yazısı bu yüzden `text-muted` DEĞİL — muted, 0.25 tonun üstünde
 * 4.5:1'in altına düşüyor (ölçüldü).
 */
const MAX_TINT = 0.55;

/**
 * SÜREN haftanın hücresi (3 Ekim 2026): aynı ton, `PARTIAL_TINT` ile
 * soluklaştırılmış. Çarpan ölçülmüş bir sınır: soluk zeminde azami alfa
 * 0.55 × 0.4 = 0.22 — yazı `text-text` kalıyor (muted 0.25 tonun üstünde AA'yı
 * kaçırıyordu, bkz. `MAX_TINT`). Renk tek başına işaret DEĞİL: hücre ayrıca
 * italik ve kesikli çerçeveli, tablonun altında da bir açıklama satırı var.
 */
const PARTIAL_TINT = 0.4;

function RetentionCohortTable({
  cells,
  csvBaseName,
  infoHint,
}: {
  cells: AdminRetentionCell[] | null;
  csvBaseName: string;
  infoHint?: ReactNode;
}) {
  const grid = useMemo(() => {
    if (!cells) return null;
    const byWeek = new Map<
      string,
      { size: number; offsets: Map<number, { active: number; partial: boolean }> }
    >();
    let maxOffset = -1;
    let hasPartial = false;
    for (const c of cells) {
      let row = byWeek.get(c.cohort_week);
      if (!row) {
        row = { size: c.cohort_size, offsets: new Map() };
        byWeek.set(c.cohort_week, row);
      }
      const partial = c.is_partial === true;
      row.offsets.set(c.week_offset, { active: c.active_users, partial });
      if (partial) hasPartial = true;
      if (c.week_offset > maxOffset) maxOffset = c.week_offset;
    }
    // En yeni kohort üstte — taze kohort kaydırmadan görünsün.
    const weeks = [...byWeek.entries()].sort((a, b) => (a[0] < b[0] ? 1 : -1));
    return { weeks, maxOffset, hasPartial };
  }, [cells]);

  // Boş/yüklenirken de `?` çizilir (GuestBreakdownTable ile aynı gerekçe).
  if (grid === null || grid.weeks.length === 0 || grid.maxOffset < 0) {
    return (
      <div className="flex flex-col gap-1.5">
        {infoHint && <div className="self-end">{infoHint}</div>}
        <div className="text-xs font-mono text-muted text-center py-6">
          {grid === null ? 'Yükleniyor…' : 'Henüz tamamlanmış bir hafta yok.'}
        </div>
      </div>
    );
  }

  // Destructure: `handleExportCsv` bir fonksiyon bildirimi olduğundan TS,
  // yukarıdaki `grid === null` erken dönüşünün daralttığı tipi closure içinde
  // korumuyor (TS18047).
  const { weeks, maxOffset, hasPartial } = grid;
  const offsets = Array.from({ length: maxOffset + 1 }, (_, i) => i);

  function handleExportCsv() {
    // Yüzde değil HAM SAYI dışa aktarılıyor: yuvarlama kaybı olmuyor ve
    // "Üye" sütunu paydayı taşıdığından oran her zaman yeniden hesaplanabilir.
    downloadCsv(
      csvFilename(csvBaseName),
      ['Kohort (kayıt haftası)', 'Üye', ...offsets.map((o) => `H${o}`)],
      weeks.map(([week, row]) => [
        week,
        row.size,
        ...offsets.map((o) => {
          // Süren hafta CSV'ye KONMAZ: yarım bir sayı dışarıda "düşüş" diye
          // okunur ve ekrandaki soluk işaret dosyada yok.
          const v = row.offsets.get(o);
          return v === undefined || v.partial ? '' : v.active;
        }),
      ]),
    );
  }

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex items-center justify-end gap-2">
        {infoHint}
        <button type="button" onClick={handleExportCsv} className={csvLinkCls}>
          CSV İndir
        </button>
      </div>
      <div className="overflow-x-auto">
        <table className="w-auto text-[11px] font-mono border-collapse">
          <thead>
            <tr className="text-left text-muted border-b border-border">
              <th className="py-1.5 pr-4 font-bold uppercase tracking-[1px] whitespace-nowrap">Kohort</th>
              <th className="py-1.5 pr-4 font-bold uppercase tracking-[1px] text-center">Üye</th>
              {offsets.map((o) => (
                <th key={o} className="py-1.5 px-1.5 font-bold uppercase tracking-[1px] text-center">
                  H{o}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {weeks.map(([week, row]) => (
              <tr key={week} className="border-b border-border/50">
                <td className="py-1.5 pr-4 text-text whitespace-nowrap">
                  {new Date(week + 'T00:00:00').toLocaleDateString('tr-TR', { day: '2-digit', month: '2-digit' })}
                </td>
                <td className="py-1.5 pr-4 text-muted whitespace-nowrap text-center">{row.size}</td>
                {offsets.map((o) => {
                  const cell = row.offsets.get(o);
                  if (cell === undefined) {
                    // Penceresi henüz BAŞLAMAMIŞ hafta — boş.
                    return <td key={o} className="py-1.5 px-1.5" />;
                  }
                  const { active, partial } = cell;
                  const ratio = row.size > 0 ? active / row.size : 0;
                  // taban 0.06 (sıfır oranda bile hücre "veri var" desin) → azami MAX_TINT
                  const alpha = (0.06 + (MAX_TINT - 0.06) * ratio) * (partial ? PARTIAL_TINT : 1);
                  return (
                    <td
                      key={o}
                      className={[
                        'py-1.5 px-1.5 text-text text-center whitespace-nowrap',
                        partial ? 'italic' : '',
                      ].join(' ')}
                      style={{
                        backgroundColor: `rgba(37, 99, 235, ${alpha.toFixed(3)})`,
                        ...(partial
                          ? { outline: '1px dashed rgba(37, 99, 235, 0.45)', outlineOffset: '-1px' }
                          : null),
                      }}
                      title={
                        partial
                          ? `Süren hafta — şu ana kadar ${active}/${row.size} üye aktif`
                          : `${active}/${row.size} üye aktif`
                      }
                    >
                      %{Math.round(ratio * 100)}
                    </td>
                  );
                })}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {hasPartial && (
        <p className="text-[10px] font-mono text-muted leading-relaxed">
          Soluk, italik, kesikli hücre = süren hafta (henüz bitmedi; şu ana kadarki aktiflik).
        </p>
      )}
    </div>
  );
}

/**
 * Saniyeyi kısa bir süre etiketine çevirir (grafik ekseni/tooltip/tablo için).
 * 1 saatin altı saat:dakika:saniye biçiminde saat gibi ("6:34"); üstü kısaltılmış
 * birimlerle ("2s 15dk", "5g 18s", "3h 2g", "2a 1h", "1y 5a") — çok oturumlu
 * oyunlarda başlangıç-bitiş arası gerçekte saatler/günler/haftalar hatta
 * aylar/yıllar sürebildiğinden gün/hafta/ay/yıl kademeleri de var, yoksa örn.
 * 3 günlük bir ara "72s" gibi okunaksız gösterilirdi. Ay/yıl kademeleri
 * takvimsel değil yaklaşık (30/365 gün) — burada amaç kesin tarih farkı değil,
 * okunaklı bir ortalama süre etiketi.
 */
function formatDuration(totalSeconds: number): string {
  const s = Math.round(totalSeconds);
  if (s < 3600) {
    const m = Math.floor(s / 60);
    const rs = s % 60;
    return `${m}:${String(rs).padStart(2, '0')}`;
  }
  const totalMin = Math.floor(s / 60);
  const h = Math.floor(totalMin / 60);
  const rm = totalMin % 60;
  if (h < 24) return rm ? `${h}s ${rm}dk` : `${h}s`;
  const d = Math.floor(h / 24);
  const rh = h % 24;
  if (d < 7) return rh ? `${d}g ${rh}s` : `${d}g`;
  if (d < 30) {
    const w = Math.floor(d / 7);
    const rd = d % 7;
    return rd ? `${w}h ${rd}g` : `${w}h`;
  }
  if (d < 365) {
    const mo = Math.floor(d / 30);
    const rw = Math.floor((d % 30) / 7);
    return rw ? `${mo}a ${rw}h` : `${mo}a`;
  }
  const y = Math.floor(d / 365);
  const rmo = Math.floor((d % 365) / 30);
  return rmo ? `${y}y ${rmo}a` : `${y}y`;
}

function fmtDate(iso: string | null) {
  if (!iso) return '—';
  const d = new Date(iso);
  const date = d.toLocaleDateString('tr-TR');
  const time = d.toLocaleTimeString('tr-TR', { hour: '2-digit', minute: '2-digit' });
  return `${date} ${time}`;
}

function memberName(m: AdminMember) {
  return [m.first_name, m.last_name].filter(Boolean).join(' ').trim() || m.username || '—';
}

function memberNickname(m: AdminMember) {
  return m.display_name || '—';
}

function memberChannelLabel(m: AdminMember) {
  return m.signup_channel === 'form' ? 'Form' : 'Direkt';
}

/** Boş/eksik her alan için TEK gösterim — tabloda ve CSV'de aynı. */
const BOS = '—';

/**
 * Üyeler tablosunda İSİM kolonu yana kaydırırken SABİT kalır (21 Ağustos
 * 2026, kullanıcı isteği: *"sola doğru kaydırınca isim kolonunu
 * sabitleyebilir miyiz? Tabloda kişiyi takip etmek zor oluyor."*). Tablo 18
 * kolonla ~1800px olduğundan sağa kaydırırken hangi satırın kime ait olduğu
 * kayboluyordu.
 *
 * İki zorunluluk:
 * - **Opak zemin ŞART.** `sticky` hücre altındaki hücrelerin ÜSTÜNDE durur;
 *   arka planı saydam kalırsa kayan metin içinden geçer. Zemin `bg-panel`,
 *   yani modal gövdesinin kendi rengi.
 * - **GENİŞLİK KAPAKLANMALI.** İsim alanının uzunluk sınırı YOK ve bu kolon
 *   tablonun en genişi; kapaklanmazsa 320px'lik bir ekranda (tablo kabı
 *   246px) sabitlenen kolon görünür alanın TAMAMINI yer ve geri kalan 17
 *   kolon hiç görünmez. Ölçüldü: üretimdeki en uzun ad 18 karakter (~131px),
 *   yani 150px bugünkü hiçbir adı kırpmıyor — yalnızca uç durumlar `truncate`
 *   ile kısalır ve tam hâli `title`da kalır.
 * - **Sağ kenardaki ayraç `border-r` DEĞİL `box-shadow`.** Sabit hücre kayan
 *   içeriğin üstünde durduğundan ikisi arasında hiçbir sınır yoktu ve
 *   kırpılmış bir ad altından geçen kolonun metnine yapışık görünüyordu
 *   (ölçüm turunda ekran görüntüsünde yakalandı). `border-r` DENENDİ ve
 *   ÇİZİLMEDİ: tablo `border-collapse: collapse` olduğundan kenarlık hücreye
 *   değil TABLOYA ait olur, yani kaydıkça yerinde kalıp sabit hücrenin
 *   altında kaybolur. Gölge hücrenin kendisiyle birlikte taşınıyor. Renk
 *   `border` token'ının değeri (#DCE2EA) — Tailwind gölge yardımcısı token
 *   adı kabul etmiyor, biri değişirse öteki de değişmeli.
 */
const STICKY_NAME_CELL =
  'sticky left-0 z-[1] bg-panel max-w-[150px] truncate shadow-[1px_0_0_0_#DCE2EA]';

/**
 * Üyeler tablosunun BAŞLIK SATIRI dikeyde sabit (31 Ağustos 2026, kullanıcı
 * isteği: *"Admin/Üyeler başlık satırı sabitlenecek"*). Uzun listede
 * kaydırırken hangi kolonun ne olduğu kayboluyordu — `STICKY_NAME_CELL`'in
 * yatay karşılığı.
 *
 * ⚠ BU YALNIZCA TABLONUN KABI KENDİ DİKEY KAYDIRICISI OLDUĞUNDA ÇALIŞIR ve
 * bu ÖLÇÜLDÜ. Kap eskiden sadece `overflow-x-auto` idi; naif bir
 * `sticky top-0` HİÇ yapışmıyordu, çünkü `overflow-x: auto` verilen bir
 * elemanda `overflow-y` de `auto`ya hesaplanır (harness'te doğrulandı:
 * `computed overflowY === 'auto'`) — yani iç kap kendi başına bir kaydırma
 * bağlamı oluyor, ama yüksekliği sınırsız olduğundan hiç kaymıyor ve
 * başlık modalın gövdesiyle birlikte yukarı kayıp gidiyordu (ölçüldü:
 * modal 600px kaydırılınca başlığın `top`u −538). Kaba yükseklik sınırı +
 * `overflow-y` verilince başlık kabın üstüne yapışıyor (ölçüldü: başlığın
 * `top`u = kabın `top`u).
 *
 * Z-SIRASI ÜÇ KATMANLI: gövdedeki sabit isim hücresi `z-[1]`, başlık
 * hücreleri `z-[2]`, ikisi birden sabit olan BAŞLIK İSİM hücresi `z-[3]` —
 * aksi halde yana kaydırırken başlığın ismi diğer başlıkların altında
 * kalırdı.
 */
const STICKY_HEAD_CELL = 'sticky top-0 z-[2] bg-panel';
const STICKY_HEAD_NAME_CELL = `${STICKY_NAME_CELL} sticky top-0 z-[3]`;

/**
 * Geri Bildirim ve Şikayetler kartlarının başlığı — İKİ SATIR, tek satır DEĞİL
 * (23 Ağustos 2026, kullanıcı bildirdi: *"Görüş bildirim'de gelen mesajlarda
 * gönderenin ismi görünmüyor. Onu tam açık görmek lazım her durumda."*).
 *
 * Öncesinde ad/e-posta ile rozetler ve tarih AYNI satırdaydı: ad
 * `truncate min-w-0 flex-1`, rozetler ve tarih `shrink-0`. Yani satır
 * daraldıkça KIRPILAN tek şey addı — telefonda "Ser…" / "Ebr…" /
 * "kelimekitest4@sh…" kalıyordu. Bir gelen kutusunda kırpılacak EN SON şey
 * kimden geldiğidir: mesaj metni zaten kapalı kartta bilerek kırpılıyor
 * (açınca tamamı görünüyor), ama gönderenin kim olduğu hiçbir yerde
 * açılmıyordu.
 *
 * Ad artık KENDİ satırında ve `break-words` ile sarıyor (uzun bir e-posta
 * adresi boşluksuz olduğundan `break-words` şart, `truncate` yok); rozetler
 * ve tarih alttaki satırda, tarih `ml-auto` ile sağ uçta. Kart bir satır
 * (~14px) uzuyor — bilinçli takas.
 *
 * **Tek satırlık esnek bir çözüm DENENDİ ve ELENDİ:** `flex-wrap` + adın
 * `min-w-0` olması, flexbox'ın rozetleri alt satıra İTMESİ yerine adı bir
 * karaktere kadar DARALTIP dikey sarmasına yol açıyor (sarma kararı öğe
 * bazında ve esnek öğe önce yerleşiyor); ada `min-w-[…]` vermek ise rozet
 * grubunun kendisi kaba sığmadığında taşıyor. İki satır deterministik.
 *
 * Üyeler tablosundaki `STICKY_NAME_CELL` BİLEREK dokunulmadı — orası kapaklı
 * bir sabit kolon ve gerekçesi yukarıda ölçümle yazılı (bugünkü en uzun ad
 * 18 karakter/~131px, yani kırpılmıyor; uç durumda tam hâli `title`da).
 */
const CARD_HEADER = 'flex flex-col gap-1 text-[10px] font-mono text-muted';
const CARD_HEADER_NAME = 'break-words';
const CARD_HEADER_META = 'flex flex-wrap items-center gap-1.5';

/**
 * Cinsiyet etiketi. Kaynak `GENDER_OPTIONS` (kayıt formu ve Hesap Ayarları
 * ile AYNI liste) — ikinci bir eşleme yazmak, seçenekler değişince sessizce
 * ayrışırdı. `'unspecified'` formda seçilebilir DEĞİL ama şema kabul
 * ediyor, o yüzden ayrıca karşılanıyor: listede bulunamadığı için `BOS`a
 * düşseydi "hiç girmemiş" ile karışırdı.
 */
function memberGenderLabel(m: AdminMember) {
  if (!m.gender) return BOS;
  if (m.gender === 'unspecified') return 'Belirtilmemiş';
  return GENDER_OPTIONS.find((o) => o.value === m.gender)?.label ?? BOS;
}

/** Sadece TARİH (saat yok) — doğum tarihi için `fmtDate` fazla bilgi. */
function memberBirthDateLabel(m: AdminMember) {
  return isoToTrDate(m.birth_date).replace(/\//g, '.') || BOS;
}

/**
 * İzin/tercih hücresi. Onay verilmiş olan yeşil, verilmemiş olan nötr —
 * kırmızı BİLEREK kullanılmıyor: "pazarlama iznini vermemiş" bir hata ya da
 * uyarı değil, kullanıcının meşru tercihi (kırmızı bu panelde "Donduruldu"
 * gibi gerçek bir sorun demek).
 */
function ConsentCell({ on, onLabel = 'Evet', offLabel = 'Hayır' }: {
  on: boolean;
  onLabel?: string;
  offLabel?: string;
}) {
  return on ? (
    <span className="text-green font-bold">{onLabel}</span>
  ) : (
    <span className="text-muted">{offLabel}</span>
  );
}

/** `banned_until` gelecekte bir tarihse hesap şu an devre dışıdır. */
function isBanned(bannedUntil: string | null | undefined): boolean {
  return !!bannedUntil && new Date(bannedUntil).getTime() > Date.now();
}

function memberSortValue(m: AdminMember, key: MemberSortKey): string | number {
  switch (key) {
    case 'name':
      return trLower(memberName(m));
    case 'nickname':
      return trLower(memberNickname(m));
    case 'email':
      return trLower(m.email ?? '');
    case 'created_at':
      return m.created_at ? new Date(m.created_at).getTime() : 0;
    case 'last_sign_in_at':
      return m.last_sign_in_at ? new Date(m.last_sign_in_at).getTime() : 0;
    case 'is_admin':
      return m.is_admin ? 1 : 0;
    case 'signup_channel':
      return trLower(memberChannelLabel(m));
  }
}

export function AdminDashboard({ onClose, initialTab }: AdminDashboardProps) {
  const [tab, setTab] = useState<Tab>(initialTab ?? 'growth');
  const [members, setMembers] = useState<AdminMember[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [selectedMember, setSelectedMember] = useState<AdminMember | null>(null);
  const [growthSubTab, setGrowthSubTab] = useState<GrowthSubTab>('user');
  const [userActivity, setUserActivity] = useState<AdminUserActivityPoint[] | null>(null);
  const [userGranularity, setUserGranularity] = useState<AdminActivityGranularity>('day');
  const [userPeriod, setUserPeriod] = useState<number>(30);
  const [memberQuality, setMemberQuality] = useState<AdminMemberQualityRow[] | null>(null);
  const [funnelV2, setFunnelV2] = useState<AdminFunnelRow[] | null>(null);
  const [signupFunnel, setSignupFunnel] = useState<AdminSignupFunnelRow[] | null>(null);
  const [webJourney, setWebJourney] = useState<AdminWebJourneyRow[] | null>(null);
  const [journeyDevice, setJourneyDevice] = useState<string>('all');
  const [journeyEntry, setJourneyEntry] = useState<string>('landing');
  const [tutorialFunnel, setTutorialFunnel] = useState<AdminTutorialFunnelRow[] | null>(null);
  const [hamleAvi, setHamleAvi] = useState<AdminHamleAviStats | null | undefined>(undefined);
  const [kelimeAvi, setKelimeAvi] = useState<AdminKelimeAviStats | null | undefined>(undefined);
  const [harfAgi, setHarfAgi] = useState<AdminHarfAgiStats | null | undefined>(undefined);
  const [deviceBreakdown, setDeviceBreakdown] = useState<AdminDeviceBreakdownRow[] | null>(null);
  const [deviceModels, setDeviceModels] = useState<AdminDeviceModelRow[] | null>(null);
  const [osVersions, setOsVersions] = useState<AdminOsVersionRow[] | null>(null);
  const [deviceModelOs, setDeviceModelOs] = useState<AdminDeviceModelOsRow[] | null>(null);
  const [appVersions, setAppVersions] = useState<AdminAppVersionRow[] | null>(null);
  const [pushVersions, setPushVersions] = useState<AdminPushVersionRow[] | null>(null);
  const [activePlayers, setActivePlayers] = useState<AdminActivePlayersPoint[] | null>(null);
  const [retention, setRetention] = useState<AdminRetentionCell[] | null>(null);
  const [activation, setActivation] = useState<AdminActivationStats | null>(null);
  const [friendTotals, setFriendTotals] = useState<AdminFriendTotals | null>(null);
  const [gameActivity, setGameActivity] = useState<AdminGameActivityPoint[] | null>(null);
  const [activeHours, setActiveHours] = useState<AdminActiveHoursRow[] | null>(null);
  const [activeDays, setActiveDays] = useState<AdminActiveDaysRow[] | null>(null);
  // "Oyun Süresi" 16 Eylül 2026'da grafikten KUTULARA geçti (kullanıcı
  // isteği) — kutular pencerenin TAMAMININ medyanını gösterdiğinden seriden
  // türetilemez (medyanlar toplanamaz), kendi RPC'si var.
  const [durationSummary, setDurationSummary] = useState<AdminGameDurationSummary | null>(null);
  const [gameMix, setGameMix] = useState<AdminGameMix | null>(null);
  const [gameGranularity, setGameGranularity] = useState<AdminActivityGranularity>('day');
  const [gamePeriod, setGamePeriod] = useState<number>(30);
  const [gameScope, setGameScope] = useState<AdminGameScope>('total');
  const [gameSource, setGameSource] = useState<AdminGameSourceType>('total');
  const [gamePlayerCount, setGamePlayerCount] = useState<GameSubTab>('total');
  const [engagementTotals, setEngagementTotals] = useState<AdminEngagementTotals | null>(null);
  const [aiBalance, setAiBalance] = useState<AdminAiBalanceRow[] | null>(null);
  // YZ Dengesi penceresi (16 Aralık 2026): varsayılan son 30 gün — Kolay'ın
  // 2 Kasım ayar değişikliği tüm zamanların içinde eriyip sayıyı yanıltıyordu.
  const [aiWindow, setAiWindow] = useState<'30' | 'all'>('30');
  const [memberSearch, setMemberSearch] = useState('');
  // "Yalnızca onaylanmamışlar" (16 Eylül 2026, ROADMAP #9). Varsayılan
  // KAPALI: normalde liste onaysızları da göstermeli, filtre bir teşhis
  // aracı — canlıda ölçüldü, 56 hesabın yalnızca 4'ü onaysız.
  const [onlyUnconfirmed, setOnlyUnconfirmed] = useState(false);
  const [sortKey, setSortKey] = useState<MemberSortKey>('created_at');
  const [sortDir, setSortDir] = useState<SortDir>('desc');
  const [feedback, setFeedback] = useState<AdminFeedbackRow[] | null>(null);
  // destek@ kutusuna gelen ve henüz haber verilmemiş cevap sayısı — "Zoho"
  // rozetinin kaynağı. `null` = henüz yüklenmedi (rozet çizilmez).
  const [supportUnseen, setSupportUnseen] = useState<number | null>(null);
  const [feedbackOriginFilter, setFeedbackOriginFilter] = useState<'all' | 'user' | 'admin'>('all');
  const [feedbackToDelete, setFeedbackToDelete] = useState<AdminFeedbackRow | null>(null);
  const [messageTarget, setMessageTarget] = useState<AdminMember | null>(null);
  const [expandedFeedbackId, setExpandedFeedbackId] = useState<string | null>(null);
  const [replyDrafts, setReplyDrafts] = useState<Record<string, string>>({});
  const [replyOpenId, setReplyOpenId] = useState<string | null>(null);
  const [replySendingId, setReplySendingId] = useState<string | null>(null);
  const [replyError, setReplyError] = useState<string | null>(null);
  const [feedbackSubTab, setFeedbackSubTab] = useState<FeedbackSubTab>('inbox');
  const [showBlockedWords, setShowBlockedWords] = useState(false);
  const [chatReports, setChatReports] = useState<AdminChatReportRow[] | null>(null);
  const [clientErrors, setClientErrors] = useState<AdminClientErrorRow[] | null>(null);
  /**
   * "Hatalar" penceresi — kaç günlük. Büyüme'nin periyot kontrollerinden
   * BİLEREK bağımsız: orada soru "zaman içinde nasıl gidiyor", burada "şu an
   * bakılması gereken ne var" ve gruplama zaten zamanı düzleştiriyor.
   */
  const [errorDays, setErrorDays] = useState(7);
  /**
   * "Hatalar" platform filtresi (ROADMAP #11) — `'hepsi'` = filtre yok.
   *
   * Eleme SUNUCUDA yapılıyor, burada değil: satırlar (kind, message) ile
   * gruplanıyor ve `platforms` bir `string_agg`, yani iki platformda da
   * görülen bir hata TEK satır ve `occurrences`/`devices` ikisinin toplamı.
   * İstemcide elemek o satırı gösterir ama sayıları öteki platformu da
   * içerdiği hâlde bırakırdı. ÖLÇÜLDÜ (31 Ağustos 2026, canlı veri): böyle
   * bir satır GERÇEKTEN var — android+app-web'de 2 kez/2 cihaz, yalnız
   * android'de 1/1.
   */
  const [errorPlatform, setErrorPlatform] = useState<ClientPlatform | 'hepsi'>('hepsi');
  const [expandedErrorKey, setExpandedErrorKey] = useState<string | null>(null);
  const [expandedReportId, setExpandedReportId] = useState<string | null>(null);
  const [transcriptGameId, setTranscriptGameId] = useState<string | null>(null);
  const [banTarget, setBanTarget] = useState<{ id: string; name: string; banned: boolean } | null>(null);
  /** Açık metrik tanımı popup'ı (`?` rozetleri) — tek state, tek dialog. */
  const [hint, setHint] = useState<HintId | null>(null);
  const [banBusy, setBanBusy] = useState(false);
  const [banError, setBanError] = useState<string | null>(null);
  const [highlightedMemberId, setHighlightedMemberId] = useState<string | null>(null);

  // Panel YALNIZCA ✕ ile kapanır — arka plana dokunuş ve Escape kapatmaz
  // (30 Eylül 2026, kullanıcı: "ekranın yanlışlıkla başka yerine dokununca
  // kapanmasın"). Uzun bir tabloyu kaydırırken ya da filtre ararken kenara
  // kaçan tek bir dokunuş bütün paneli (sekme, kaydırma, açık satırlar)
  // sıfırlıyordu.
  const panelRef = useModalA11y(true, onClose, false);
  const feedbackDeleteRef = useModalA11y(!!feedbackToDelete, () => setFeedbackToDelete(null));
  const banConfirmRef = useModalA11y(!!banTarget, () => setBanTarget(null));
  const hintRef = useModalA11y(!!hint, () => setHint(null));

  useEffect(() => {
    if (tab !== 'members' || !highlightedMemberId) return;
    const el = document.getElementById(`admin-member-row-${highlightedMemberId}`);
    el?.scrollIntoView({ behavior: 'smooth', block: 'center' });
    const timer = setTimeout(() => setHighlightedMemberId(null), 2500);
    return () => clearTimeout(timer);
  }, [tab, highlightedMemberId]);

  // Hata dökümü kendi penceresine (`errorDays`) bağlı, o yüzden ayrı bir
  // effect. Panel açılır açılmaz çekiliyor — sekmeye girilmesini beklemiyoruz:
  // "Hatalar" sekmesinin kendisi bir rozet taşımadığından (bekleyen İŞ değil,
  // gözlem), admin oraya ancak bir sebep varsa girer ve o zaman veri hazır olur.
  useEffect(() => {
    fetchAdminClientErrors(errorDays, errorPlatform === 'hepsi' ? null : errorPlatform)
      .then(setClientErrors)
      .catch((e) => setError(String(e)));
  }, [errorDays, errorPlatform]);

  useEffect(() => {
    fetchAdminMembers()
      .then(setMembers)
      .catch((e) => setError(String(e)));
    fetchAdminFeedback()
      .then(setFeedback)
      .catch((e) => setError(String(e)));
    fetchSupportInboxUnseenCount()
      .then(setSupportUnseen)
      .catch((e) => setError(String(e)));
    fetchAdminChatReports()
      .then(setChatReports)
      .catch((e) => setError(String(e)));
    fetchAdminEngagementTotals()
      .then(setEngagementTotals)
      .catch((e) => setError(String(e)));
    fetchAdminFriendTotals()
      .then(setFriendTotals)
      .catch((e) => setError(String(e)));
    // Retention/aktivasyon üstteki periyot kontrollerine BİLEREK bağlı değil:
    // kohort tablosunun ekseni kayıt haftası (sabit 8 hafta), aktivasyon ise
    // tüm zamanların oranı — ikisi de "son N gün" penceresiyle anlam değiştirmez.
    fetchAdminRetentionCohorts(8)
      .then(setRetention)
      .catch((e) => setError(String(e)));
    fetchAdminActivationStats()
      .then(setActivation)
      .catch((e) => setError(String(e)));
  }, []);

  // YZ dengesi üstteki periyot kontrollerine BAĞLI DEĞİL (günlük kırılım bu
  // hacimde gürültü olurdu); kendi "Son 30 gün / Tümü" anahtarı var. Pencere
  // değişince yeniden çekilir; eski yanıt geç gelirse yenisini ezmesin diye
  // `iptal` bayrağı.
  useEffect(() => {
    let iptal = false;
    setAiBalance(null);
    fetchAdminAiBalance(aiWindow === '30' ? 30 : null)
      .then((rows) => {
        if (!iptal) setAiBalance(rows);
      })
      .catch((e) => {
        if (!iptal) setError(String(e));
      });
    return () => {
      iptal = true;
    };
  }, [aiWindow]);

  // Varsayılan tab: bekleyen iş varsa "Geri Bildirim" açık gelsin — panel
  // baştan beri "Büyüme" ile açılıyordu, yani okunmamış bir geri bildirim/
  // şikayet varken bile admin'i önce grafiklere düşürüyordu (kullanıcı
  // isteği, 4 Ağustos 2026). `LiveGamesTab` (bekleyen davet varsa "Oyun
  // Davetleri") ve `FriendsModal` (bekleyen istek varsa "Davetler") ile
  // BİREBİR aynı desen ve gerekçe: bekleyen iş her zaman ön plana çıkmalı.
  //
  // Alt sekme de aynı mantığı izliyor: gelen kutusunda bekleyen yoksa ama
  // şikayet varsa doğrudan "Şikayetler" açılır — aksi halde admin, rozeti
  // gördüğü hâlde boş bir "Gelen Kutusu" ile karşılaşırdı.
  //
  // Yalnızca İKİ liste de yüklendikten sonra bir kez uygulanır; elle sekme
  // seçildiği anda devre dışı kalır (aşağıdaki `selectTab`).
  const appliedDefaultTabRef = useRef(initialTab !== undefined);
  /**
   * Elle sekme seçimi — varsayılan-sekme effect'ini (aşağı) devre dışı
   * bırakır. Veri henüz yüklenmemişken bir sekmeye dokunulursa listeler
   * gelince effect seçimi ezerdi (`LiveGamesTab`/`FriendsModal`'daki aynı guard).
   */
  const selectTab = (next: Tab) => {
    appliedDefaultTabRef.current = true;
    setTab(next);
  };
  useEffect(() => {
    if (feedback === null || chatReports === null || appliedDefaultTabRef.current) return;
    appliedDefaultTabRef.current = true;
    const pendingFeedback = feedback.filter((f) => !f.handled).length;
    const pendingReports = chatReports.filter((r) => !r.handled).length;
    if (pendingFeedback + pendingReports === 0) return;
    setTab('feedback');
    if (pendingFeedback === 0) setFeedbackSubTab('flags');
  }, [feedback, chatReports]);

  // Not: period/granülerlik değişince önceki veriyi `null`'a çekip
  // "Yükleniyor…" göstermiyoruz — bu, o anda ekranda kaç grafik/tablo varsa
  // hepsini aynı anda küçük bir yer tutucuya küçültüp scroll konumunu (ör.
  // en alttaki Arkadaşlık bölümünü) kaybettiriyordu (kullanıcı geri bildirimi,
  // 27 Temmuz 2026). Yeni veri gelene kadar eski veri ekranda kalıp üzerine
  // yazılıyor — düzen boyutu sabit kaldığından scroll konumu korunuyor.
  // Beşi de aynı [userPeriod, userGranularity] bağımlılığına sahipti — ayrı
  // useEffect'ler yerine tek bir Promise.all'a birleştirildi (davranış aynı:
  // her biri kendi setX'ini bağımsız çağırır, biri reddederse diğerleri yine
  // de sonuçlanır, tek bir setError yeterli).
  useEffect(() => {
    const days = userPeriod * GRANULARITY_TO_DAYS[userGranularity];
    Promise.all([
      fetchAdminUserActivitySeries(userPeriod, userGranularity).then(setUserActivity),
      fetchAdminMemberQuality(days).then(setMemberQuality),
      fetchAdminFunnel(days).then(setFunnelV2),
      fetchAdminSignupFunnel(days).then(setSignupFunnel),
      fetchAdminTutorialFunnel(days).then(setTutorialFunnel),
      fetchAdminDeviceBreakdown(days).then(setDeviceBreakdown),
      fetchAdminDeviceModelBreakdown(days).then(setDeviceModels),
      fetchAdminOsVersionBreakdown(days).then(setOsVersions),
      fetchAdminDeviceModelOsBreakdown(days).then(setDeviceModelOs),
      fetchAdminAppVersionBreakdown(days).then(setAppVersions),
      fetchAdminPushVersionBreakdown(days).then(setPushVersions),
      fetchAdminActivePlayersSeries(userPeriod, userGranularity).then(setActivePlayers),
    ]).catch((e) => setError(String(e)));
  }, [userPeriod, userGranularity]);

  // Ziyaretçi yolculuğu ayrı: kendi cihaz süzgeci var, onu değiştirmek
  // yukarıdaki on tabloyu yeniden çekmemeli.
  useEffect(() => {
    const days = userPeriod * GRANULARITY_TO_DAYS[userGranularity];
    fetchAdminWebJourney(
      days,
      journeyDevice === 'all' ? null : (journeyDevice as 'ios' | 'android' | 'desktop'),
      journeyEntry === 'all' ? null : (journeyEntry as 'landing' | 'app'),
    )
      .then(setWebJourney)
      .catch((e) => setError(String(e)));
  }, [userPeriod, userGranularity, journeyDevice, journeyEntry]);

  // Hamle Avı Oyun alt sekmesinde (15 Ara 2026): yalnızca dönem seçimine bağlı,
  // Kapsam/Kişi/Kaynak süzgeçleri değişince yeniden çekilmez.
  useEffect(() => {
    fetchAdminHamleAviStats(gamePeriod * GRANULARITY_TO_DAYS[gameGranularity])
      .then(setHamleAvi)
      .catch((e) => setError(String(e)));
  }, [gamePeriod, gameGranularity]);

  useEffect(() => {
    fetchAdminGameActivitySeries(
      gamePeriod,
      gameGranularity,
      gameScope,
      gamePlayerCount === 'total' ? null : gamePlayerCount,
      gameSource,
    )
      .then(setGameActivity)
      .catch((e) => setError(String(e)));
    fetchAdminGameDurationSummary(
      gamePeriod,
      gameGranularity,
      gameScope,
      gamePlayerCount === 'total' ? null : gamePlayerCount,
      gameSource,
    )
      .then(setDurationSummary)
      .catch((e) => setError(String(e)));
  }, [gamePeriod, gameGranularity, gameScope, gamePlayerCount, gameSource]);

  // Kelime Avı kartı Oyun sekmesinde (Hamle Avı'nın kendi effect'i yukarıda — #1054) (15 Aralık 2026, kullanıcı isteği) ve yalnızca
  // dönem seçiciyi izler: kombolar (kaynak/kapsam/oyuncu sayısı) bu modlara uygulanmaz.
  useEffect(() => {
    const days = gamePeriod * GRANULARITY_TO_DAYS[gameGranularity];
    fetchAdminKelimeAviStats(days)
      .then(setKelimeAvi)
      .catch((e) => setError(String(e)));
  }, [gamePeriod, gameGranularity]);

  // Harf Ağı kartı (ROADMAP #57): Kelime Avı ile AYNI kural — yalnızca dönem seçiciyi izler.
  useEffect(() => {
    const days = gamePeriod * GRANULARITY_TO_DAYS[gameGranularity];
    fetchAdminHarfAgiStats(days)
      .then(setHarfAgi)
      .catch((e) => setError(String(e)));
  }, [gamePeriod, gameGranularity]);

  // "Aktif Saatler" AYRI bir effect'te ve bağımlılık dizisi BOŞ — grafik
  // üstteki kombolara bilerek bağlı değil (18 Eylül 2026, kullanıcı kararı:
  // bağımsız, sabit 30 günlük pencere). Yukarıdaki effect'e eklenseydi her
  // kombo değişiminde gereksiz bir RPC daha koşardı.
  useEffect(() => {
    fetchAdminActiveHours(30)
      .then(setActiveHours)
      .catch((e) => setError(String(e)));
  }, []);

  // "Aktif Günler" — ikizinin AYNI gerekçesiyle ayrı effect ve BOŞ bağımlılık
  // dizisi (20 Eylül 2026). Saatlerle aynı effect'e konulabilirdi, ama o
  // zaman biri düşünce öteki de hiç yüklenmezdi; ikisi bağımsız grafik,
  // bağımsız yükleniyor durumu taşıyorlar.
  useEffect(() => {
    fetchAdminActiveDays(30)
      .then(setActiveDays)
      .catch((e) => setError(String(e)));
  }, []);

  // "Oyun Dağılımı" — ikizlerinin AYNI gerekçesiyle ayrı effect ve BOŞ
  // bağımlılık dizisi (22 Eylül 2026). Burada gerekçe daha da güçlü:
  // pastaların kırdığı boyutlar (kaynak ve oyuncu sayısı) ÜSTTEKİ
  // kombolarla aynı boyutlar — bağlansaydı "Canlı" ya da "2 kişilik"
  // seçildiği anda ilgili pasta tek dilime düşer, yani filtre grafiğin
  // ölçtüğü şeyi yok ederdi.
  useEffect(() => {
    fetchAdminGameMix(30)
      .then(setGameMix)
      .catch((e) => setError(String(e)));
  }, []);

  function selectUserGranularity(g: AdminActivityGranularity) {
    setUserGranularity(g);
    setUserPeriod(PERIOD_OPTIONS[g][1]);
  }

  function selectGameGranularity(g: AdminActivityGranularity) {
    setGameGranularity(g);
    setGamePeriod(PERIOD_OPTIONS[g][1]);
  }

  // Canlı oyunlarda misafir kavramı yok (tüm katılımcılar girişli) — Canlı
  // seçilince Kayıtlı/Misafir kombosu tek seçeneğe ("Kayıtlı") düşüyor,
  // scope'u da buna göre sabitliyoruz.
  function selectGameSource(s: AdminGameSourceType) {
    setGameSource(s);
    if (s === 'online') setGameScope('registered');
  }

  // Aynı kısıtın TERSİ (16 Ağustos 2026, kullanıcı fark etti): kilit uzun
  // süre tek yönlüydü — Misafir seçiliyken kaynak kombosu hâlâ "Canlı"yı
  // gösteriyordu ve seçilince scope SESSİZCE "Kayıtlı"ya atlıyordu, yani
  // kullanıcının az önce seçtiği filtre habersizce değişiyordu. Misafir bir
  // Canlı oyun olamayacağından o kombinasyon zaten her zaman 0 satır döner.
  function selectGameScope(s: AdminGameScope) {
    setGameScope(s);
    if (s === 'guest') setGameSource('local');
  }

  function toggleSort(key: MemberSortKey) {
    if (sortKey === key) {
      setSortDir((d) => (d === 'asc' ? 'desc' : 'asc'));
    } else {
      setSortKey(key);
      setSortDir('asc');
    }
  }

  const filteredMembers = useMemo(() => {
    if (!members) return null;
    const q = trLower(memberSearch.trim());
    const searched = q
      ? members.filter(
          (m) => trLower(memberName(m)).includes(q) || trLower(memberNickname(m)).includes(q),
        )
      : members;
    // Onay filtresi aramadan SONRA uygulanıyor — ikisi birlikte daraltır
    // ("şu isim onaylamış mı?"), biri ötekini geçersiz kılmaz.
    const filtered = onlyUnconfirmed
      ? searched.filter((m) => m.email_confirmed_at === null)
      : searched;
    return [...filtered].sort((a, b) => {
      const av = memberSortValue(a, sortKey);
      const bv = memberSortValue(b, sortKey);
      const cmp =
        typeof av === 'string' ? av.localeCompare(bv as string, 'tr') : (av as number) - (bv as number);
      return sortDir === 'asc' ? cmp : -cmp;
    });
  }, [members, memberSearch, onlyUnconfirmed, sortKey, sortDir]);

  /** Onay filtresinin rozeti — kapalıyken de sayıyı gösterir (0 ise "yok"). */
  const unconfirmedCount = useMemo(
    () => (members ?? []).filter((m) => m.email_confirmed_at === null).length,
    [members],
  );

  function SortHeader({ label, sortKeyFor, className }: { label: string; sortKeyFor: MemberSortKey; className?: string }) {
    const active = sortKey === sortKeyFor;
    return (
      <th
        onClick={() => toggleSort(sortKeyFor)}
        className={`py-2 pr-3 font-bold cursor-pointer select-none hover:text-text transition-colors ${STICKY_HEAD_CELL} ${className ?? ''}`}
      >
        <span className="inline-flex items-center gap-1">
          {label}
          <span className={active ? 'text-accent' : 'text-border'}>{active && sortDir === 'desc' ? '▼' : '▲'}</span>
        </span>
      </th>
    );
  }

  // `relative`, sekmenin sağ üst köşesine oturan `CountBadge` için gerekli —
  // bekleyen iş sayısı artık başlığa " (N)" olarak gömülmüyor, Setup/
  // LiveGamesTab/FriendsModal sekmelerindeki kırmızı yuvarlak rozetin
  // aynısıyla gösteriliyor (kullanıcı isteği: "bu bir standart, her yerde
  // öyle olmalı", 3 Ağustos 2026).
  /**
   * Rozete tıklanınca sayaç sıfırlanır. Link'in kendisi `href`/`target` ile
   * çalışmaya devam ediyor (preventDefault YOK) — orta tık/yeni sekmede aç
   * gibi tarayıcı davranışları korunsun diye.
   *
   * İşaretleme başarısız olursa link yine de açılır; sayaç bir sonraki
   * yüklemede geri gelir. Bilerek: admin'i Zoho'ya götürmek, sayacı
   * güncellemekten önemli.
   */
  const handleZohoClick = () => {
    setSupportUnseen(0);
    markSupportInboxSeen().catch((e) => setError(String(e)));
  };

  const tabBtn = (active: boolean) =>
    `relative flex-1 py-2.5 px-3 rounded-md font-sans text-[11px] font-bold uppercase tracking-[1px] transition-colors ${
      active ? 'bg-accent text-white' : 'bg-panel text-muted border border-border'
    }`;

  /**
   * Üyeler CSV'si — ekrandaki tabloyla AYNI kolonlar, AYNI sırada. İkisi
   * ayrışırsa "CSV ekranda görüneni indirir" sözü (bkz. `?` popup'ı) yalan
   * olur; yeni bir kolon eklenirse buraya da eklenmeli.
   *
   * CSV'de boş hücre `BOS` (—) DEĞİL gerçekten boş: bir tablo hücresinde
   * tire okunabilirlik içindir, elektronik tabloda ise sahte bir değer olur
   * (filtre/sıralama onu veri sanır).
   */
  function exportMembersCsv() {
    if (!filteredMembers || filteredMembers.length === 0) return;
    downloadCsv(
      csvFilename('kelimeki-uyeler'),
      [
        'Ad', 'Soyad', 'Nickname', 'E-posta', 'E-posta Onayı', 'Cinsiyet', 'Doğum Tarihi',
        'Fotoğraf', 'Koşullar Onayı', 'Pazarlama Onayı', 'Pazarlama Onay Tarihi',
        'E-posta Bildirimi', 'Kanal', 'Kaynak', 'Davet Eden', 'Katılma',
        'Son Giriş', 'Rol', 'Durum',
      ],
      filteredMembers.map((m) => [
        m.first_name ?? '',
        m.last_name ?? '',
        m.display_name ?? '',
        m.email ?? '',
        // "CSV ekranda görüneni indirir" sözü: ekranda bir kolon varsa
        // CSV'de de olmalı. Tarih de yazılıyor — tabloda yer yok ama
        // dosyada bedava.
        m.email_confirmed_at ? fmtDate(m.email_confirmed_at) : 'Bekliyor',
        m.gender ? memberGenderLabel(m) : '',
        m.birth_date ? memberBirthDateLabel(m) : '',
        m.avatar_url ? 'Var' : '',
        m.agreed_to_terms ? 'Evet' : 'Hayır',
        m.marketing_consent ? 'Evet' : 'Hayır',
        m.marketing_consent_at ? fmtDate(m.marketing_consent_at) : '',
        m.email_notifications_enabled ? 'Açık' : 'Kapalı',
        memberChannelLabel(m),
        m.signup_utm_source ?? '',
        m.invited_by_name ?? '',
        fmtDate(m.created_at),
        m.last_sign_in_at ? fmtDate(m.last_sign_in_at) : '',
        m.is_admin ? 'Admin' : 'Üye',
        isBanned(m.banned_until) ? 'Donduruldu' : 'Aktif',
      ]),
    );
  }

  // Sekme rozetlerini besleyen iki sayaç. Filtreler `fetchAdminPendingCount`
  // (UserMenu'deki "Admin Paneli" rozeti) ile BİREBİR aynı olmalı — oradaki
  // toplam, buradaki iki sayının toplamıdır.
  const unhandledFeedbackCount = feedback?.filter((f) => !f.handled).length ?? 0;
  const unhandledChatReportCount = chatReports?.filter((r) => !r.handled).length ?? 0;
  const filteredFeedback = useMemo(
    () =>
      feedbackOriginFilter === 'all'
        ? feedback
        : feedback?.filter((f) => f.origin === feedbackOriginFilter) ?? null,
    [feedback, feedbackOriginFilter],
  );

  /**
   * "YZ Dengesi" kutuları — SABİT 3 × 3 IZGARA (7 Ekim 2026, kullanıcı isteği:
   * *"İlk satır 2 kişilik kolay, normal, zor; ikinci satır 4 kişilik kolay,
   * normal, zor. 3. satır ikincilikler olsun"*). Sütun = YZ seviyesi (Kolay ·
   * Normal · Zor), satır = ölçü:
   *   1. 2 kişilik — insan birinciliği
   *   2. 4 kişilik — insan birinciliği
   *   3. 4 kişilik — insan İKİNCİLİĞİ
   * Üç seviye de HER ZAMAN çizilir: o seviyede henüz oyun yoksa kutu "—"
   * gösterir (yoksa ızgara kayardı ve "Zor neden yok?" sorusu doğardı).
   *
   * İkincilik satırı 2 kişilik için BİLEREK yok (17 Ağustos 2026): orada
   * rank=2 kaybetmenin kendisi (canlıda ölçüldü: second_places === losses) ve
   * k-lig puanı getirmiyor, yani kutu yeni bir şey söylemeyip kayıp oranını
   * ikinci kez yazardı. 4 kişilikte k-lig ikinciliğe de puan verdiğinden yalnız
   * birinciliğe bakmak "insan puan alıyor mu" sorusunun yarısını ölçüyordu.
   *
   * Rastgele referansı `100 / oyuncu sayısı`: rastgele bir sonuçta 1. olma da
   * 2. olma da aynı olasılıkta (4 kişilikte %25).
   */
  const aiBalanceRows = useMemo(() => {
    type Card = { key: string; rate: number | null; label: string; detail: string };
    const levels: { id: AiLevel; ad: string }[] = [
      { id: 'kolay', ad: 'Kolay' },
      { id: 'normal', ad: 'Normal' },
      { id: 'zor', ad: 'Zor' },
    ];
    const bul = (players: number, level: AiLevel) =>
      (aiBalance ?? []).find((r) => r.players === players && r.ai_level === level);
    const kart = (players: 2 | 4, kind: 'first' | 'second'): Card[] =>
      levels.map(({ id, ad }) => {
        const r = bul(players, id);
        const baseline = Math.round(100 / players);
        const sayi = r ? (kind === 'first' ? r.wins : r.second_places) : 0;
        const oyun = r?.games ?? 0;
        return {
          key: `${players}-${id}-${kind}`,
          rate: oyun > 0 ? Math.round((100 * sayi) / oyun) : null,
          label: `${players} Kişilik · ${ad} — İnsan ${kind === 'first' ? 'Birincilik' : 'İkincilik'}`,
          detail:
            kind === 'first'
              ? `${r?.wins ?? 0}G / ${r?.ties ?? 0}B / ${r?.losses ?? 0}M · rastgele %${baseline}`
              : `${sayi}/${oyun} · rastgele %${baseline}`,
        };
      });
    return [kart(2, 'first'), kart(4, 'first'), kart(4, 'second')];
  }, [aiBalance]);

  /**
   * "Sürüm Dağılımı" — platform ana kategorisi + altında sürümler
   * (16 Eylül 2026). Ölçü oyun AÇILIŞI, yani toplanabilir: gruplar istemcide
   * kuruluyor.
   */
  const appVersionGroups = useMemo(
    () =>
      appVersions === null
        ? null
        : groupPlatformVersions(
            appVersions.map((r) => ({
              platform: r.platform,
              app_version: r.app_version,
              value: r.starts,
            })),
          ),
    [appVersions],
  );
  const appVersionTotal = useMemo(
    () => (appVersions ?? []).reduce((sum, r) => sum + r.starts, 0),
    [appVersions],
  );

  /**
   * "Bildirim İzni Verenler" — ağaç SUNUCUDAN geliyor, istemcide
   * TOPLANMIYOR.
   *
   * ⚠ Gerekçe doğruluk: değerler `count(distinct user_id)`. İki telefonu olan
   * (ya da pencere içinde sürüm atlayan) bir kişi iki yaprakta birden görünür
   * ve o yaprakları toplamak onu İKİ KEZ sayardı. Sunucu üç düzeyi de
   * (`surum`/`platform`/`toplam`) ayrı ayrı `distinct` hesaplıyor —
   * `admin_push_version_breakdown`, `grouping sets`.
   */
  const pushVersionGroups = useMemo(() => {
    if (pushVersions === null) return null;
    const gruplar = new Map<string, PlatformVersionGroup>();
    for (const r of pushVersions) {
      if (r.level === 'toplam') continue;
      const g =
        gruplar.get(r.platform) ?? {
          platform: r.platform,
          label: clientPlatformLabel(r.platform),
          value: 0,
          versions: [],
        };
      if (r.level === 'platform') g.value = r.kisi;
      else g.versions.push({ app_version: r.app_version, value: r.kisi });
      gruplar.set(r.platform, g);
    }
    for (const g of gruplar.values()) {
      g.versions.sort((a, b) => compareVersionDesc(a.app_version, b.app_version));
    }
    return [...gruplar.values()].sort(
      (a, b) => b.value - a.value || trCompare(a.label, b.label),
    );
  }, [pushVersions]);
  const pushVersionTotal = useMemo(
    () => pushVersions?.find((r) => r.level === 'toplam')?.kisi ?? 0,
    [pushVersions],
  );

  function exportFeedbackCsv() {
    if (!filteredFeedback || filteredFeedback.length === 0) return;
    downloadCsv(
      csvFilename('kelimeki-geri-bildirim'),
      ['Gönderen', 'E-posta', 'Kaynak', 'Tarih', 'Okundu', 'Mesaj', 'Yanıt'],
      filteredFeedback.map((f) => {
        const sender = f.user_id ? members?.find((m) => m.id === f.user_id) : null;
        return [
          sender ? memberName(sender) : f.email || 'Anonim',
          f.email ?? '',
          f.origin === 'admin' ? 'Gönderilen' : f.source === 'game_end' ? 'Oyun Sonu' : 'Genel',
          fmtDate(f.created_at),
          f.handled ? 'Evet' : 'Hayır',
          f.message,
          f.reply ?? '',
        ];
      }),
    );
  }

  /**
   * Hata dökümü CSV'si — ekranda görünen gruplanmış satırların AYNISI, artı
   * `sample_stack` (tabloda yalnızca kart açılınca görünüyor, ama bir hatayı
   * dışarı taşırken en çok gereken alan o).
   */
  function exportClientErrorsCsv() {
    if (!clientErrors || clientErrors.length === 0) return;
    downloadCsv(
      csvFilename('kelimeki-hatalar'),
      ['Tür', 'Mesaj', 'Kez', 'Cihaz', 'Platform', 'Derleme', 'Yol', 'İlk', 'Son', 'Yığın'],
      clientErrors.map((e) => [
        errorKindLabel(e.kind),
        e.message,
        e.occurrences,
        e.devices,
        e.platforms,
        e.builds,
        e.routes,
        fmtDate(e.first_seen),
        fmtDate(e.last_seen),
        e.sample_stack ?? '',
      ]),
    );
  }

  function toggleFeedbackHandled(f: AdminFeedbackRow) {
    const next = !f.handled;
    setFeedback((prev) => prev?.map((x) => (x.id === f.id ? { ...x, handled: next } : x)) ?? prev);
    void markFeedbackHandled(f.id, next).then((ok) => {
      if (!ok) {
        // Sunucu güncellemesi başarısız oldu — iyimser güncellemeyi geri al.
        setFeedback((prev) => prev?.map((x) => (x.id === f.id ? { ...x, handled: f.handled } : x)) ?? prev);
      }
    });
  }

  function confirmRemoveFeedback() {
    const f = feedbackToDelete;
    if (!f) return;
    setFeedbackToDelete(null);
    setFeedback((prev) => prev?.filter((x) => x.id !== f.id) ?? prev);
    deleteFeedback(f.id).catch((e) => {
      setError(String(e));
      // Silme başarısız oldu — kayıt listeden yanlışlıkla kaybolmuş olmasın.
      setFeedback((prev) => (prev ? [...prev, f].sort((a, b) => b.created_at.localeCompare(a.created_at)) : prev));
    });
  }

  async function confirmSetUserBanned() {
    const target = banTarget;
    if (!target) return;
    setBanBusy(true);
    setBanError(null);
    try {
      await setUserBanned(target.id, target.banned);
      setMembers((prev) =>
        prev?.map((m) =>
          m.id === target.id
            ? { ...m, banned_until: target.banned ? new Date(Date.now() + 1000 * 60 * 60 * 24 * 365 * 100).toISOString() : null }
            : m,
        ) ?? prev,
      );
      setBanTarget(null);
    } catch (e) {
      setBanError(e instanceof Error ? e.message : String(e));
    } finally {
      setBanBusy(false);
    }
  }

  async function submitFeedbackReply(f: AdminFeedbackRow) {
    const reply = (replyDrafts[f.id] ?? '').trim();
    if (!reply) return;
    setReplyError(null);
    setReplySendingId(f.id);
    try {
      const sender = f.user_id ? members?.find((m) => m.id === f.user_id) : null;
      const recipientName = sender?.display_name || sender?.first_name || undefined;
      await sendFeedbackReply(f.id, reply, recipientName);
      setFeedback(
        (prev) =>
          prev?.map((x) =>
            x.id === f.id
              ? { ...x, reply, replied_at: new Date().toISOString() }
              : x,
          ) ?? prev,
      );
      setReplyDrafts((prev) => {
        const next = { ...prev };
        delete next[f.id];
        return next;
      });
      setReplyOpenId(null);
    } catch (e) {
      setReplyError(e instanceof Error ? e.message : String(e));
    } finally {
      setReplySendingId(null);
    }
  }

  return createPortal(
    <div className="fixed inset-0 z-[150] flex items-center justify-center p-4">
      <div
        ref={panelRef}
        role="dialog"
        aria-modal="true"
        aria-label="Admin Paneli"
        tabIndex={-1}
        className="w-full max-w-[640px] bg-panel border border-[#B8C2D1] rounded-xl shadow-[0_20px_45px_rgba(15,23,42,0.5)] max-h-[85vh] flex flex-col overflow-hidden outline-none"
      >
        <div className="shrink-0 flex flex-col gap-3 px-5 pt-5 pb-4 border-b border-border">
          <div className="flex items-center justify-between">
            <h2 className="font-mono text-sm font-bold tracking-[1.5px] uppercase text-accent">
              Admin Paneli
            </h2>
            <button
              onClick={onClose}
              aria-label="Kapat"
              className="text-muted hover:text-text text-lg leading-none tap-expand w-7 h-7 flex items-center justify-center rounded active:scale-90 transition-transform"
            >
              ✕
            </button>
          </div>
          {/* ÖLÇÜLDÜ (derlenmiş CSS + Chromium): dördüncü sekme ("Hatalar")
              eklenince tek sıra 320px'te kabı 77px, 390px'te 7px AŞIYOR ve
              `overflow-hidden` bunu SESSİZCE kırpıyordu — `flex-1` sekmeyi
              `min-width:auto` yüzünden en uzun kelimesinin (BİLDİRİM) altına
              indiremiyor. Negatif eş: dördüncü buton kaldırılınca üç genişlikte
              de taşma 0. Bu yüzden dar ekranda 2×2 ızgara, tek sıraya ancak
              dört etiketin de TEK SATIRDA sığdığı genişlikten (≥580px; eşik
              "GERİ BİLDİRİM"in max-content'i olan ~120px'ten türetildi, dördü
              + boşluklar ≈ 498px) itibaren geçiliyor — daha erken geçmek
              etiketleri iki satıra bölüp başlığı yükseltiyordu. */}
          <div className="grid grid-cols-2 min-[580px]:grid-cols-4 gap-1.5">
            <button className={tabBtn(tab === 'members')} onClick={() => selectTab('members')}>
              Üyeler
            </button>
            <button className={tabBtn(tab === 'growth')} onClick={() => selectTab('growth')}>
              Büyüme
            </button>
            <button className={tabBtn(tab === 'feedback')} onClick={() => selectTab('feedback')}>
              Geri Bildirim
              {unhandledFeedbackCount + unhandledChatReportCount > 0 && (
                <CountBadge
                  count={unhandledFeedbackCount + unhandledChatReportCount}
                  className="absolute -top-1 -right-1"
                />
              )}
            </button>
            {/* Rozet YOK ve bu bilinçli: `CountBadge` bu projede "bekleyen İŞ"
                demek (bkz. CLAUDE.md → CountBadge). Bir hata kaydı admin'in
                yapması gereken bir kuyruk maddesi değil, bir gözlem — sayaç
                koymak rozet dilini sulandırırdı. */}
            <button className={tabBtn(tab === 'errors')} onClick={() => selectTab('errors')}>
              Hatalar
            </button>
          </div>

          {tab === 'growth' && (
            <div className="flex flex-col gap-2">
              <div className="flex gap-1.5">
                <button className={tabBtn(growthSubTab === 'user')} onClick={() => setGrowthSubTab('user')}>
                  Kullanıcı
                </button>
                <button className={tabBtn(growthSubTab === 'game')} onClick={() => setGrowthSubTab('game')}>
                  Oyun
                </button>
              </div>

              {growthSubTab === 'user' && (
                <div className="flex items-center flex-wrap gap-2">
                  <AdminSelect
                    value={userGranularity}
                    onChange={(v) => selectUserGranularity(v as AdminActivityGranularity)}
                    options={[
                      { value: 'day', label: 'Günlük' },
                      { value: 'week', label: 'Haftalık' },
                      { value: 'month', label: 'Aylık' },
                      { value: 'year', label: 'Yıllık' },
                    ]}
                  />
                  <AdminSelect
                    value={String(userPeriod)}
                    onChange={(v) => setUserPeriod(Number(v))}
                    options={PERIOD_OPTIONS[userGranularity].map((p) => ({
                      value: String(p),
                      label: `Son ${p} ${PERIOD_UNIT_LABEL[userGranularity]}`,
                    }))}
                  />
                </div>
              )}

              {growthSubTab === 'game' && (
                <div className="flex items-center flex-wrap gap-2">
                  <AdminSelect
                    value={gameSource}
                    onChange={(v) => selectGameSource(v as AdminGameSourceType)}
                    disabled={gameScope === 'guest'}
                    options={
                      gameScope === 'guest'
                        ? [{ value: 'local', label: 'Yapay Zeka' }]
                        : [
                            { value: 'total', label: 'Toplam' },
                            { value: 'online', label: 'Canlı' },
                            { value: 'local', label: 'Yapay Zeka' },
                          ]
                    }
                  />
                  <AdminSelect
                    value={gameScope}
                    onChange={(v) => selectGameScope(v as AdminGameScope)}
                    disabled={gameSource === 'online'}
                    options={
                      gameSource === 'online'
                        ? [{ value: 'registered', label: 'Kayıtlı' }]
                        : [
                            { value: 'total', label: 'Toplam' },
                            { value: 'registered', label: 'Kayıtlı' },
                            { value: 'guest', label: 'Misafir' },
                          ]
                    }
                  />
                  <AdminSelect
                    value={String(gamePlayerCount)}
                    onChange={(v) => setGamePlayerCount(v === 'total' ? 'total' : (Number(v) as 2 | 4))}
                    options={[
                      { value: 'total', label: 'Toplam' },
                      { value: '2', label: '2 Kişilik' },
                      { value: '4', label: '4 Kişilik' },
                    ]}
                  />
                  <AdminSelect
                    value={gameGranularity}
                    onChange={(v) => selectGameGranularity(v as AdminActivityGranularity)}
                    options={[
                      { value: 'day', label: 'Günlük' },
                      { value: 'week', label: 'Haftalık' },
                      { value: 'month', label: 'Aylık' },
                      { value: 'year', label: 'Yıllık' },
                    ]}
                  />
                  <AdminSelect
                    value={String(gamePeriod)}
                    onChange={(v) => setGamePeriod(Number(v))}
                    options={PERIOD_OPTIONS[gameGranularity].map((p) => ({
                      value: String(p),
                      label: `Son ${p} ${PERIOD_UNIT_LABEL[gameGranularity]}`,
                    }))}
                  />
                </div>
              )}
            </div>
          )}

          {/* Geri Bildirim'in alt sekmeleri + filtre satırı, Büyüme'dekiyle
              AYNI şekilde kaydırma kabının DIŞINDA (sabit başlık bölgesinde)
              duruyor — uzun bir listede aşağı inince filtreler gözden
              kaybolmasın diye (kullanıcı isteği, 15 Ağustos 2026). */}
          {tab === 'feedback' && (
            <div className="flex flex-col gap-2">
              <div className="flex gap-1.5">
                <button className={tabBtn(feedbackSubTab === 'inbox')} onClick={() => setFeedbackSubTab('inbox')}>
                  Gelen Kutusu
                  {unhandledFeedbackCount > 0 && (
                    <CountBadge count={unhandledFeedbackCount} className="absolute -top-1 -right-1" />
                  )}
                </button>
                <button className={tabBtn(feedbackSubTab === 'flags')} onClick={() => setFeedbackSubTab('flags')}>
                  Şikayetler
                  {unhandledChatReportCount > 0 && (
                    <CountBadge count={unhandledChatReportCount} className="absolute -top-1 -right-1" />
                  )}
                </button>
                {/* "Zoho" bir SEKME DEĞİL, dışarı çıkan bir link — bu yüzden
                    `tabBtn` kullanmıyor (aktif hâli yok) ve `flex-1` almıyor:
                    yanındaki iki gerçek sekme daralsın ama bu küçük kalsın
                    (kullanıcı isteği, 25 Ağustos 2026).

                    Rozet burada da "bekleyen İŞ" demek (bkz. CLAUDE.md →
                    CountBadge): destek@ kutusuna admin'in haberi olmadığı bir
                    cevap düşmüş. Tıklama iki şey yapar — sayacı sıfırlar ve
                    Zoho'yu açar; mailin kendisi panelde OKUNMAZ, orada okunur. */}
                <a
                  href={ZOHO_INBOX_URL}
                  target="_blank"
                  rel="noopener noreferrer"
                  title="destek@kelimeki.com gelen kutusunu Zoho'da aç"
                  onClick={handleZohoClick}
                  className="relative shrink-0 flex items-center py-2.5 px-3 rounded-md font-sans text-[11px] font-bold uppercase tracking-[1px] bg-panel text-muted border border-border hover:text-text transition-colors"
                >
                  Zoho
                  {!!supportUnseen && (
                    <CountBadge count={supportUnseen} className="absolute -top-1 -right-1" />
                  )}
                </a>
              </div>

              {feedbackSubTab === 'inbox' && (
                <div className="flex items-center justify-between gap-2 flex-wrap">
                  <div className="flex gap-1.5">
                    <button className={tabBtn(feedbackOriginFilter === 'all')} onClick={() => setFeedbackOriginFilter('all')}>
                      Tümü
                    </button>
                    <button className={tabBtn(feedbackOriginFilter === 'user')} onClick={() => setFeedbackOriginFilter('user')}>
                      Gelen
                    </button>
                    <button className={tabBtn(feedbackOriginFilter === 'admin')} onClick={() => setFeedbackOriginFilter('admin')}>
                      Gönderilen
                    </button>
                  </div>
                  <div className="flex items-center gap-2 shrink-0">
                    {filteredFeedback && filteredFeedback.length > 0 && (
                      <button type="button" onClick={exportFeedbackCsv} className={csvLinkCls}>
                        CSV İndir
                      </button>
                    )}
                    <InfoHint id="geri-bildirim" onOpen={setHint} />
                  </div>
                </div>
              )}
            </div>
          )}

          {/* Hatalar: pencere seçici + CSV + `?`, aynı gerekçeyle (uzun listede
              kaybolmasın) kaydırma kabının DIŞINDA. */}
          {tab === 'errors' && (
            <div className="flex items-center justify-between gap-2 flex-wrap">
              <div className="flex items-center gap-2 flex-wrap">
                <AdminSelect
                  value={String(errorDays)}
                  onChange={(v) => setErrorDays(Number(v))}
                  options={[
                    { value: '1', label: 'Son 24 Saat' },
                    { value: '7', label: 'Son 7 Gün' },
                    { value: '30', label: 'Son 30 Gün' },
                    { value: '90', label: 'Son 90 Gün' },
                  ]}
                />
                {/* Platform seçenekleri `ClientPlatform`in dört değeri —
                    `games.platform` kısıtıyla aynı sözleşme. `client_errors`
                    kolonunda KISIT YOK (bilerek: öngörülmemiş bir değer
                    yüzünden bir hata raporunu kör etmemek için), yani
                    listede olmayan bir platform yalnızca "Tüm Platformlar"
                    görünümünde okunur — orada `platforms` sütununda yazılı
                    olur. Filtre bir kolaylık, tek görüntüleme yolu değil. */}
                <AdminSelect
                  value={errorPlatform}
                  onChange={(v) => setErrorPlatform(v as ClientPlatform | 'hepsi')}
                  options={[
                    { value: 'hepsi', label: 'Tüm Platformlar' },
                    { value: 'web', label: 'Web' },
                    { value: 'ios', label: 'iOS' },
                    { value: 'android', label: 'Android' },
                    { value: 'app-web', label: 'App (web)' },
                  ]}
                />
              </div>
              <div className="flex items-center gap-2 shrink-0">
                {clientErrors && clientErrors.length > 0 && (
                  <button type="button" onClick={exportClientErrorsCsv} className={csvLinkCls}>
                    CSV İndir
                  </button>
                )}
                <InfoHint id="hatalar" onOpen={setHint} />
              </div>
            </div>
          )}
        </div>

        <div className="overflow-y-auto min-h-0 px-5 pt-4 pb-5 flex flex-col gap-4">
          {error && <div className="text-xs font-mono text-red">{error}</div>}

          {tab === 'members' && (
            <>
              <input
                type="text"
                value={memberSearch}
                onChange={(e) => setMemberSearch(e.target.value)}
                placeholder="İsim ya da nickname ara…"
                className="w-full bg-bg border border-border rounded-md px-2.5 py-1.5 text-[11px] font-mono text-text outline-none focus:border-accent transition-colors"
              />

              {/* "Yalnızca onaylanmamışlar" (16 Eylül 2026, ROADMAP #9).
                  ⚠ Onaysız hesap YOKKEN düğme çizilmiyor: basılacak ama
                  hiçbir şey yapmayacak bir kontrol "bozuk" hissi verir
                  (`DeviceTreeTable`teki "alt satır yoksa ok da yok"
                  kuralının aynısı). Sayı başlıkta yazıyor çünkü asıl bilgi
                  ZATEN o — filtre yalnızca listeyi daraltıyor. */}
              {unconfirmedCount > 0 && (
                <button
                  type="button"
                  onClick={() => setOnlyUnconfirmed((v) => !v)}
                  aria-pressed={onlyUnconfirmed}
                  className={`self-start text-[10px] font-mono uppercase tracking-[0.5px] border rounded-md px-2 py-1 active:opacity-70 transition-colors ${
                    onlyUnconfirmed
                      ? 'border-accent text-accent font-bold'
                      : 'border-border text-muted'
                  }`}
                >
                  Yalnızca onaylanmamışlar ({unconfirmedCount})
                </button>
              )}

              {members === null ? (
                <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
              ) : members.length === 0 ? (
                <div className="text-xs font-mono text-muted text-center py-6">
                  Kayıtlı üye yok.
                </div>
              ) : filteredMembers && filteredMembers.length === 0 ? (
                <div className="text-xs font-mono text-muted text-center py-6">
                  {/* Filtre açıkken "aramayla eşleşen" demek yanlış olurdu —
                      arama boş bile olabilir. */}
                  {onlyUnconfirmed
                    ? 'Bu aramada onaylanmamış üye yok.'
                    : 'Aramayla eşleşen üye yok.'}
                </div>
              ) : (
                <div className="overflow-auto max-h-[60vh]">
                  <table className="w-full text-[11px] font-mono border-collapse">
                    <thead>
                      <tr className="text-left text-muted border-b border-border">
                        <SortHeader label="İsim" sortKeyFor="name" className={STICKY_HEAD_NAME_CELL} />
                        <SortHeader label="Nickname" sortKeyFor="nickname" />
                        <SortHeader label="E-posta" sortKeyFor="email" />
                        {/* E-posta onayı (16 Eylül 2026, ROADMAP #9) —
                            E-posta'nın hemen SAĞINDA, çünkü o adresin
                            durumunu söylüyor. Sıralama anahtarı BİLEREK
                            eklenmedi (aşağıdaki yedi-anahtar kararının
                            aynısı); onaysızları toplamanın yolu sıralama
                            değil, üstteki filtre. */}
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Onay</th>
                        {/* Kayıt formunun geri kalanı + izinler (21 Ağustos
                            2026, kullanıcı isteği). Sıralama BİLEREK
                            eklenmedi: bu kolonlar tarama/dışa aktarma için,
                            sıralama ölçütü olarak anlamlı değiller ve yedi
                            yeni sıralama anahtarı başlığı gürültüye
                            boğardı. */}
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Cinsiyet</th>
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Doğum</th>
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Fotoğraf</th>
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Koşullar</th>
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Pazarlama</th>
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Pazarlama Tarihi</th>
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>E-posta Bildirimi</th>
                        <SortHeader label="Kanal" sortKeyFor="signup_channel" />
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Kaynak</th>
                        <th className={`py-2 pr-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Davet Eden</th>
                        <SortHeader label="Katılma" sortKeyFor="created_at" />
                        <SortHeader label="Son Giriş" sortKeyFor="last_sign_in_at" />
                        <SortHeader label="Rol" sortKeyFor="is_admin" />
                        <th className={`py-2 pl-3 text-left font-normal ${STICKY_HEAD_CELL}`}>Durum</th>
                        <th className={`py-2 pl-3 text-left font-normal ${STICKY_HEAD_CELL}`}></th>
                      </tr>
                    </thead>
                    <tbody>
                      {filteredMembers?.map((m) => {
                        const banned = isBanned(m.banned_until);
                        return (
                        <tr
                          key={m.id}
                          id={`admin-member-row-${m.id}`}
                          onClick={() => setSelectedMember(m)}
                          className={`group border-b border-border/50 cursor-pointer hover:bg-bg/60 active:opacity-70 transition-colors ${
                            highlightedMemberId === m.id ? 'bg-accent/20' : ''
                          }`}
                        >
                          {/* Sabit isim hücresi. Satırın vurgu/hover tonu
                              hücrenin OPAK zemininin üstüne ayrı bir katmanla
                              biniyor — aksi halde sabit hücre `bg-panel`de
                              kalır ve "Kişiye Git →" vurgusu ya da hover tam
                              o hücrede kaybolurdu (satır tonları saydam). */}
                          <td
                            title={memberName(m)}
                            className={`relative py-2 pr-3 text-text whitespace-nowrap ${STICKY_NAME_CELL}`}
                          >
                            <span
                              aria-hidden="true"
                              className={`absolute inset-0 pointer-events-none transition-colors group-hover:bg-bg/60 ${
                                highlightedMemberId === m.id ? 'bg-accent/20' : ''
                              }`}
                            />
                            <span className="relative">{memberName(m)}</span>
                          </td>
                          <td className="py-2 pr-3 text-text whitespace-nowrap">{memberNickname(m)}</td>
                          <td className="py-2 pr-3 text-text whitespace-nowrap">{m.email ?? BOS}</td>
                          {/* ⚠ `ConsentCell` KULLANILMIYOR ve bu bilinçli:
                              orada "hayır" tarafı soluk (`text-muted`),
                              çünkü Pazarlama/Fotoğraf'ta "hayır" bir eksik
                              DEĞİL kullanıcının tercihi. Burada tersi —
                              onaysız hesap 48 saat içinde SİLİNİYOR, yani
                              bakılması gereken bir durum; turuncu yazıyor.
                              Onaylıda tarih `title`da: kolon dar, ama
                              "ne zaman onayladı" CSV'de ve burada hover'da
                              var. */}
                          <td className="py-2 pr-3 whitespace-nowrap">
                            {m.email_confirmed_at ? (
                              <span className="text-green font-bold" title={fmtDate(m.email_confirmed_at)}>
                                Onaylı
                              </span>
                            ) : (
                              <span className="text-orange font-bold">Bekliyor</span>
                            )}
                          </td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">{memberGenderLabel(m)}</td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">{memberBirthDateLabel(m)}</td>
                          <td className="py-2 pr-3 whitespace-nowrap">
                            {/* URL gösterilmiyor: okunmaz ve satırı metrelerce
                                uzatır — sorulan soru "fotoğraf koymuş mu". */}
                            <ConsentCell on={!!m.avatar_url} onLabel="Var" offLabel={BOS} />
                          </td>
                          <td className="py-2 pr-3 whitespace-nowrap">
                            <ConsentCell on={m.agreed_to_terms} />
                          </td>
                          <td className="py-2 pr-3 whitespace-nowrap">
                            <ConsentCell on={m.marketing_consent} />
                          </td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">
                            {fmtDate(m.marketing_consent_at)}
                          </td>
                          <td className="py-2 pr-3 whitespace-nowrap">
                            <ConsentCell
                              on={m.email_notifications_enabled}
                              onLabel="Açık"
                              offLabel="Kapalı"
                            />
                          </td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">{memberChannelLabel(m)}</td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">
                            {m.signup_utm_source ?? BOS}
                          </td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">
                            {m.invited_by_name ?? BOS}
                          </td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">{fmtDate(m.created_at)}</td>
                          <td className="py-2 pr-3 text-muted whitespace-nowrap">{fmtDate(m.last_sign_in_at)}</td>
                          <td className="py-2 pr-3 whitespace-nowrap">
                            {m.is_admin ? (
                              <span className="text-accent font-bold">Admin</span>
                            ) : (
                              <span className="text-muted">Üye</span>
                            )}
                          </td>
                          <td className="py-2 pl-3 whitespace-nowrap">
                            {banned ? (
                              <span className="text-red font-bold">Donduruldu</span>
                            ) : (
                              <span className="text-muted">Aktif</span>
                            )}
                          </td>
                          <td className="py-2 whitespace-nowrap" onClick={(e) => e.stopPropagation()}>
                            <div className="flex items-center gap-2">
                              {m.email ? (
                                <button
                                  onClick={() => setMessageTarget(m)}
                                  className="text-[10px] font-mono text-accent hover:underline"
                                >
                                  Mesaj Gönder
                                </button>
                              ) : (
                                <span className="text-[10px] font-mono text-muted">—</span>
                              )}
                              <button
                                onClick={() => {
                                  setBanError(null);
                                  setBanTarget({ id: m.id, name: memberName(m), banned: !banned });
                                }}
                                className={`text-[10px] font-mono hover:underline ${banned ? 'text-accent' : 'text-red'}`}
                              >
                                {banned ? 'Dondurmayı Kaldır' : 'Hesabı Dondur'}
                              </button>
                            </div>
                          </td>
                        </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              )}
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2 shrink-0">
                  {filteredMembers && filteredMembers.length > 0 && (
                    <button type="button" onClick={exportMembersCsv} className={csvLinkCls}>
                      CSV İndir
                    </button>
                  )}
                  <InfoHint id="uyeler" onOpen={setHint} />
                </div>
                <div className="text-[10px] font-mono text-muted text-right">
                  {/* ⚠ Koşul ARAMAYA değil DARALTMAYA bakıyor: onay filtresi
                      de listeyi kısaltıyor ve sayaç "Toplam N üye" demeye
                      devam etseydi ekrandaki satır sayısıyla çelişirdi
                      (16 Eylül 2026'da filtre eklenirken düzeltildi). */}
                  {(memberSearch.trim() || onlyUnconfirmed) && members
                    ? `${filteredMembers?.length ?? 0} / ${members.length} üye`
                    : `Toplam ${members?.length ?? 0} üye`}
                </div>
              </div>
            </>
          )}

          {tab === 'growth' && (
            <>
              {growthSubTab === 'user' &&
                (userActivity === null ? (
                  <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
                ) : (
                  <GrowthChart
                    data={userActivity}
                    granularity={userGranularity}
                    series={USER_SERIES}
                    // İKİSİ de açık gelir (16 Ağustos 2026, kullanıcı isteği):
                    // "yeni üye 0 ama ziyaret var" ilişkisi ancak iki seri
                    // birlikte çizilince okunuyor — misafir serisini elle
                    // açmak gerekiyordu.
                    defaultActiveKeys={['signups', 'guest_visits']}
                    controls={<span className={sectionTitleCls}>Yeni Üye / M. Ziyaret</span>}
                    csvBaseName="kelimeki-yeni-uye-ziyaret"
                    infoHint={<InfoHint id="yeni-uye-ziyaret" onOpen={setHint} />}
                  />
                ))}

              {growthSubTab === 'user' && (
                <div className="flex flex-col gap-5 pt-2">
                  <div className="flex flex-col gap-2">
                    {activePlayers === null ? (
                      <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
                    ) : (
                      <GrowthChart
                        data={activePlayers}
                        granularity={userGranularity}
                        series={ACTIVE_PLAYER_SERIES}
                        defaultActiveKeys={['active_28d', 'active_in_bucket']}
                        controls={<span className={sectionTitleCls}>Aktif Oyuncu</span>}
                        csvBaseName="kelimeki-aktif-oyuncu"
                        infoHint={<InfoHint id="aktif-oyuncu" onOpen={setHint} />}
                      />
                    )}
                  </div>

                  <div className="flex flex-col gap-2">
                    {/* CSV'si olmayan iki panelden biri — `?` bölüm başlığının
                        yanında; yalnızca CSV'lere bakılsaydı bu açıklama
                        hiçbir yere düşmeden kaybolurdu. */}
                    <div className="flex items-center gap-2">
                      <span className={sectionTitleCls}>Aktivasyon</span>
                      <InfoHint id="aktivasyon" onOpen={setHint} />
                    </div>
                    <div className="grid grid-cols-2 gap-2">
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {activation === null
                            ? '…'
                            : activation.total_users > 0
                              ? `%${Math.round((activation.activated_users / activation.total_users) * 100)}`
                              : '—'}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          Aktivasyon Oranı
                        </div>
                      </div>
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {activation === null ? '…' : activation.never_activated}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          Hiç Oyun Bitirmemiş
                        </div>
                      </div>
                      {/* Bu iki kutu bir HUNİ okuyor (1 sa ⊂ 24 sa), alttaki
                          dağılım satırı ise ayrık kovaları. Buradaki kutu 9
                          Eylül 2026'da "İlk Oyuna Medyan Süre"den çevrildi:
                          medyan bu çift tepeli dağılımda gözlem OLMAYAN bir
                          boşluğa düşüyordu (gerekçe `AdminActivationStats`);
                          gözlenmiş bir sayı ürünün sorusunu daha dürüst
                          yanıtlıyor — "kaydolduğu oturumda oynadı mı". */}
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {activation === null ? '…' : activation.activated_within_1h}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          İlk Saatte Aktive
                        </div>
                      </div>
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {activation === null ? '…' : activation.activated_same_day}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          24 Saatte Aktive
                        </div>
                      </div>
                    </div>
                    {/* Bu satır bir AÇIKLAMA değil VERİ — kutulara sığmayan üçlü
                        dağılım. Tanım `?`e taşındı ama sayıları da oraya gömmek
                        canlı veriyi bir tıklamanın arkasına saklardı.
                        Sayıya iyelik eki TAKILMIYOR ("2'i" mi "2'si" mi?) —
                        Türkçe ünlü uyumu programatik olarak garanti
                        edilemediğinden kural, eki gerektirmeyen bir kalıp
                        seçmek (bkz. "Sıra: {isim}" ve k-lig eşik metinleri). */}
                    {activation !== null && (
                      <p className={captionCls}>
                        İlk oyununu bitirme dağılımı — 24 saatte: {activation.activated_same_day} · 1-3
                        gün: {activation.activated_within_3_days} · sonra: {activation.activated_later} ·
                        medyan: {formatHours(activation.median_hours_to_first_game)}
                      </p>
                    )}
                  </div>

                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>Retention (Kayıt Haftasına Göre)</span>
                    <RetentionCohortTable
                      cells={retention}
                      csvBaseName="kelimeki-retention"
                      infoHint={<InfoHint id="retention" onOpen={setHint} />}
                    />
                  </div>

                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Ziyaretçi Yolculuğu (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                      <PlatformTag kind="web" />
                    </span>
                    <WebJourneyTable
                      rows={webJourney}
                      device={journeyDevice}
                      onDeviceChange={setJourneyDevice}
                      entry={journeyEntry}
                      onEntryChange={setJourneyEntry}
                      infoHint={<InfoHint id="ziyaretci-yolculugu" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Huni v2 (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                    </span>
                    <FunnelV2Table
                      rows={funnelV2}
                      infoHint={<InfoHint id="huni-v2" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Kanal → Üye Kalitesi (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                    </span>
                    <MemberQualityTable
                      rows={memberQuality}
                      infoHint={<InfoHint id="uye-kalitesi" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Kayıt Hunisi (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                    </span>
                    <SignupFunnelTable
                      rows={signupFunnel}
                      infoHint={<InfoHint id="kayit-hunisi" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Tanıtım Turu (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                    </span>
                    <TutorialFunnelTable
                      rows={tutorialFunnel}
                      infoHint={<InfoHint id="tanitim-turu" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Cihaz (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                    </span>
                    <DeviceTreeTable
                      rows={
                        deviceBreakdown && osVersions && deviceModels && deviceModelOs
                          ? deviceTree(deviceBreakdown, osVersions, deviceModels, deviceModelOs)
                          : null
                      }
                      infoHint={<InfoHint id="cihaz" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Sürüm Dağılımı (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                      <PlatformTag kind="app" />
                    </span>
                    <PlatformVersionTable
                      groups={appVersionGroups}
                      total={appVersionTotal}
                      valueLabel="Başlangıç"
                      emptyLabel="Bu aralıkta oyun açılışı yok."
                      csvBaseName="kelimeki-surum"
                      infoHint={<InfoHint id="surum-dagilimi" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Bildirim İzni Verenler (Son {userPeriod} {PERIOD_UNIT_LABEL[userGranularity]})
                      <PlatformTag kind="app" />
                    </span>
                    {/* ⚠ ÜSTTEKİ TABLONUN KOPYASI DEĞİL — farklı soru, farklı
                        kapsam (bkz. AdminPushVersionRow). "Sürüm Dağılımı"
                        `game_starts`tan besleniyor ve OYUN AÇILIŞI sayıyor
                        (app satırlarında kişi sayılamıyor: port `anon_id`
                        göndermiyor). Bu tablo `push_tokens`tan besleniyor ve
                        KİŞİ sayıyor — token her uygulama açılışında
                        hizalandığından oyun oynanması gerekmiyor.

                        ⚠ BAŞLIK 16 Eylül 2026'da "Kurulu Sürümler — Kişi"den
                        değiştirildi (kullanıcı isteği: *"Bildirim izni
                        verenler yap"*). Eski başlık "kaç kişide hangi sürüm
                        KURULU" vaat ediyordu, oysa tablo yalnızca giriş yapmış
                        VE bildirim izni vermiş kişiyi görüyor. Canlıda
                        ölçüldü: tablo 8 kişi derken aynı pencerede tek başına
                        android 1.1.0'dan 134 oyun açılışı vardı — yani fark
                        bir arıza değil KAPSAM, ve artık başlıkta yazıyor. */}
                    <PlatformVersionTable
                      groups={pushVersionGroups}
                      total={pushVersionTotal}
                      valueLabel="Kişi"
                      emptyLabel="Bu aralıkta uygulamayı açan yok."
                      csvBaseName="kelimeki-bildirim-izni-surum"
                      infoHint={<InfoHint id="kurulu-surum" onOpen={setHint} />}
                    />
                  </div>
                  {/* "Platform" ve "Ana Ekrana Ekleme" tabloları 15 Ağustos 2026'da
                      kullanıcı kararıyla KALDIRILDI — ikisi de bugün anlamlı bir şey
                      söylemiyordu. Platform: kolon 14 Ağustos'ta eklendiği için 337
                      oyunun 326'sı "Bilinmiyor"du (ölçüldü: kolondan SONRA biten 11
                      oyunun 11'i doğru çözülüyor, yani veri sağlamdı — sorun yalnızca
                      geçmişin doldurulamamasıydı). Ana Ekrana Ekleme: `guest_visits`
                      yalnızca GİRİŞSİZKEN yazıldığından, PWA'yı kuran (tipik olarak
                      girişli) kesimi yapısal olarak ölçemiyordu.
                      VERİ TOPLAMA DEVAM EDİYOR — `games.platform`, `online_game_clients`
                      ve `guest_visits.is_standalone` yazılmaya devam ediyor; yalnızca
                      bu iki tablo çizilmiyor. Uygulamalar mağazaya çıkınca platform
                      dökümü web/iOS/Android/diğer olarak yeniden yapılandırılacak
                      (`fetchAdminPlatformBreakdown` + `AdminPlatformRow` bu yüzden
                      `api.ts`'te BİLEREK duruyor, şu an hiçbir yerden çağrılmıyor). */}
                  {/* ⚠ Arkadaşlık GRAFİĞİ 16 Eylül 2026'da kullanıcı kararıyla
                      KALDIRILDI — kutular kaldı. İki serinin ("gönderilen
                      istek" / "kurulan arkadaşlık") zaman içindeki şekli bir
                      karar değiştirmiyordu; sorulan soru "kaç arkadaşlık var"
                      ve onu kutular zaten yazıyor.
                      VERİ TOPLAMA DEVAM EDİYOR: `admin_friend_activity_series`
                      RPC'si ve `api.ts`teki `fetchAdminFriendActivitySeries`
                      DURUYOR — yalnızca bu ekran ARTIK ÇAĞIRMIYOR
                      ("Platform tablosu"yla aynı bilinçli bekleme deseni),
                      yani grafiği geri getirmek tek bileşenlik iş. */}
                  <div className="flex flex-col gap-2">
                    <div className="flex items-center gap-2">
                      <span className={sectionTitleCls}>Arkadaşlık</span>
                      <InfoHint id="arkadaslik" onOpen={setHint} />
                    </div>
                    <div className="grid grid-cols-2 gap-2">
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {friendTotals === null ? '…' : friendTotals.total_friendships}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          Toplam Arkadaşlık
                        </div>
                      </div>
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {friendTotals === null ? '…' : friendTotals.total_pending_requests}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          Bekleyen İstek
                        </div>
                      </div>
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {friendTotals === null ? '…' : friendTotals.total_invite_links}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          Oluşturulan Davet Linki
                        </div>
                      </div>
                      <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                        <div className="font-mono text-xl font-bold text-text">
                          {friendTotals === null ? '…' : friendTotals.total_invite_signups}
                        </div>
                        <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                          Davetle Katılan Üye
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              )}

              {growthSubTab === 'game' && (
                <>
                  {gameActivity === null ? (
                    <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
                  ) : (
                    <>
                      <GrowthChart
                        data={gameActivity}
                        granularity={gameGranularity}
                        series={GAME_COUNT_SERIES}
                        defaultActiveKeys={['games_finished']}
                        controls={<span className={sectionTitleCls}>Oyun Sayısı</span>}
                        csvBaseName="kelimeki-oyun-sayisi"
                        infoHint={<InfoHint id="oyun-sayisi" onOpen={setHint} />}
                      />
                    </>
                  )}

                  {/* Aktif Saatler — "Oyun Sayısı"nın HEMEN ALTINDA duruyor:
                      ikisi de oyun bitişlerini sayıyor, biri zaman içindeki
                      hacmi, öteki günün içindeki ritmi. Kombolara bağlı
                      olmadığı için kendi yükleniyor durumu var. */}
                  <div className="flex flex-col gap-2">
                    {activeHours === null ? (
                      <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
                    ) : (
                      <StackedBucketChart
                        data={activeHours}
                        series={FINISH_PLATFORM_SERIES}
                        bucketKey={(row) => row.hour_start}
                        bucketLabel={(row) => hourBucketLabel(row.hour_start)}
                        axisLabel={(row) => hourAxisLabel(row.hour_start)}
                        bucketHeader="Saat"
                        controls={<span className={sectionTitleCls}>Aktif Saatler (Son 30 Gün)</span>}
                        csvBaseName="kelimeki-aktif-saatler"
                        infoHint={<InfoHint id="aktif-saatler" onOpen={setHint} />}
                      />
                    )}
                  </div>

                  {/* Aktif Günler — "Aktif Saatler"in HEMEN ALTINDA duruyor
                      (20 Eylül 2026, kullanıcı isteği). İkisi aynı
                      popülasyonu iki farklı kovayla anlatıyor: biri günün
                      içindeki ritmi, öteki haftanın içindeki ritmi. Aynı
                      bileşen, aynı seri sabiti, aynı pencere — toplamları
                      birbirini TUTMAK zorunda (canlıda ölçüldü: ikisi de
                      1279). */}
                  <div className="flex flex-col gap-2">
                    {activeDays === null ? (
                      <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
                    ) : (
                      <StackedBucketChart
                        data={activeDays}
                        series={FINISH_PLATFORM_SERIES}
                        bucketKey={(row) => row.dow}
                        bucketLabel={(row) => dayBucketLabel(row.dow)}
                        axisLabel={(row) => dayAxisLabel(row.dow)}
                        bucketHeader="Gün"
                        controls={<span className={sectionTitleCls}>Aktif Günler (Son 30 Gün)</span>}
                        csvBaseName="kelimeki-aktif-gunler"
                        infoHint={<InfoHint id="aktif-gunler" onOpen={setHint} />}
                      />
                    )}
                  </div>

                  {/* Oyun Süresi — 16 Eylül 2026'da GRAFİKTEN KUTULARA geçti
                      (kullanıcı isteği: *"Oyun süresi grafiğini kaldır. YZ
                      dengesi gibi kutulara koyalım."*).

                      ⚠ Kutular seriden TÜRETİLEMEZ: seri KOVA BAŞINA medyan
                      taşıyor ve medyanlar toplanamaz. Pencerenin gerçek
                      medyanı için ayrı bir RPC var
                      (`admin_game_duration_summary`) ve filtreleri seriyle
                      birebir aynı. Kova medyanlarının ortalamasını almak ya da
                      son kovayı göstermek YANLIŞ olurdu.

                      CSV'si olmayan panel — `?` başlığın yanında (YZ Dengesi
                      ile aynı desen). */}
                  <div className="flex flex-col gap-2">
                    <div className="flex items-center gap-2">
                      <span className={sectionTitleCls}>Oyun Süresi (Medyan)</span>
                      <InfoHint id="oyun-suresi" onOpen={setHint} />
                    </div>
                    {durationSummary === null ? (
                      <div className="text-xs font-mono text-muted text-center py-4">Yükleniyor…</div>
                    ) : durationSummary.finished_games === 0 ? (
                      <div className="text-xs font-mono text-muted text-center py-4">
                        Bu aralıkta biten oyun yok.
                      </div>
                    ) : (
                      <div className="grid grid-cols-2 gap-2">
                        {DURATION_CARDS.map((c) => {
                          const v = durationSummary[c.key];
                          return (
                            <div
                              key={c.key}
                              className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center"
                            >
                              {/* Değer null ise "—": 0 dakika "çok hızlı
                                  bitmiş oyun" gibi okunurdu (serideki aynı
                                  kural). */}
                              <div className="font-mono text-xl font-bold text-text">
                                {v === null ? '—' : formatDuration(v)}
                              </div>
                              <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                                {c.label}
                              </div>
                            </div>
                          );
                        })}
                      </div>
                    )}
                    <p className={captionCls}>
                      {durationSummary === null
                        ? ''
                        : `Pencerede biten oyun: ${durationSummary.finished_games}`}
                    </p>
                  </div>

                  {/* Oyun Dağılımı — 22 Eylül 2026, kullanıcı isteği:
                      *"Admin Oyun altına 2 pie chart yanyana. 1. Yapay zeka
                      vs Arkadaşınla  2. 2 player vs 4 player (biten count)"*

                      Yeri bilinçli: üstündeki dört panel (Oyun Sayısı ·
                      Aktif Saatler · Aktif Günler · Oyun Süresi) hep AYNI
                      kümeyi — pencerede biten oyunları — farklı eksenlerden
                      anlatıyor; pastalar o dizinin son halkası ("o oyunlar
                      NEYDİ"). Beğeni/Paylaşma ve YZ Dengesi başka sorular,
                      bu yüzden altta kalıyor.

                      ⚠ İKİ PASTA TEK RPC'den besleniyor ve toplamları
                      TUTMAK ZORUNDA — alttaki satır bunu ekranda ölçüyor,
                      çünkü `game_finishes.player_count`te CHECK yok. */}
                  <div className="flex flex-col gap-2">
                    <div className="flex items-center gap-2">
                      <span className={sectionTitleCls}>Oyun Dağılımı (Son 30 Gün)</span>
                      <InfoHint id="oyun-dagilimi" onOpen={setHint} />
                    </div>
                    {gameMix === null ? (
                      <div className="text-xs font-mono text-muted text-center py-4">Yükleniyor…</div>
                    ) : (
                      <>
                        <div className="grid grid-cols-2 gap-3">
                          <SplitPieChart
                            title="Oyun Tipi"
                            slices={[
                              {
                                key: 'ai',
                                label: 'Yapay Zeka',
                                value: gameMix.ai_finished,
                                color: '#2a78d6',
                              },
                              {
                                key: 'friend',
                                label: 'Arkadaşınla',
                                value: gameMix.friend_finished,
                                color: '#D97706',
                              },
                            ]}
                          />
                          <SplitPieChart
                            title="Masa"
                            slices={[
                              {
                                key: 'p2',
                                label: '2 Kişilik',
                                value: gameMix.p2_finished,
                                color: '#2a78d6',
                              },
                              {
                                key: 'p4',
                                label: '4 Kişilik',
                                value: gameMix.p4_finished,
                                color: '#D97706',
                              },
                            ]}
                          />
                        </div>
                        <p className={captionCls}>
                          Pencerede biten oyun: {gameMix.finished_total}
                          {gameMix.p2_finished + gameMix.p4_finished !== gameMix.finished_total &&
                            ` — ⚠ masa kırılımı ${gameMix.p2_finished + gameMix.p4_finished} ediyor, yani 2/4 dışında oyuncu sayısı var`}
                        </p>
                      </>
                    )}
                  </div>

                  {/* ⚠ Beğeni/Paylaşma GRAFİĞİ 16 Eylül 2026'da kullanıcı
                      kararıyla KALDIRILDI — kutular kaldı (Arkadaşlık ile aynı
                      gerekçe ve aynı desen: seri DURUYOR, çizilmiyor). */}
                  <div className="flex items-center gap-2">
                    <span className={sectionTitleCls}>Beğeni / Paylaşma</span>
                    <InfoHint id="begeni-paylasma" onOpen={setHint} />
                  </div>
                  <div className="grid grid-cols-2 gap-2">
                    <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                      <div className="font-mono text-xl font-bold text-text">
                        {engagementTotals === null ? '…' : engagementTotals.total_likes}
                      </div>
                      <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                        Toplam Beğeni
                      </div>
                    </div>
                    <div className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center">
                      <div className="font-mono text-xl font-bold text-text">
                        {engagementTotals === null ? '…' : engagementTotals.total_shared_games}
                      </div>
                      <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                        Toplam Paylaşılan Oyun
                      </div>
                    </div>
                  </div>

                  {/* YZ Dengesi — 16 Ağustos 2026. Veri `games`te baştan beri
                      vardı ama hiçbir yerde gösterilmiyordu; oysa bu, YZ'ye
                      (`src/utils/ai.ts` / `kelimeki_core`) dokunan her
                      değişikliğin regresyonunu yakalayan tek sayı. Rastgele
                      referansı (2 kişilikte %50, 4 kişilikte %25) BİLEREK
                      ekranda yazıyor — onsuz "%31" alarm verici görünürken
                      aslında rastgelenin üstünde.
                      17 Ağustos 2026'da 4 kişilik için bir de "İkincilik"
                      kutusu eklendi (kullanıcı isteği): k-lig orada ikinciliğe
                      de puan verdiğinden yalnız birinciliğe bakmak "insan
                      puan alıyor mu" sorusunun yarısını ölçüyordu. */}
                  <div className="flex flex-col gap-2">
                    {/* CSV'si olmayan ikinci panel — `?` başlığın yanında. */}
                    <div className="flex items-center gap-2">
                      <span className={sectionTitleCls}>
                        YZ Dengesi ({aiWindow === '30' ? 'Son 30 gün' : 'Tümü'})
                      </span>
                      <InfoHint id="yz-dengesi" onOpen={setHint} />
                      {(['30', 'all'] as const).map((w) => (
                        <button
                          key={w}
                          type="button"
                          onClick={() => setAiWindow(w)}
                          aria-pressed={aiWindow === w}
                          className={`text-[10px] font-mono uppercase tracking-[0.5px] border rounded-md px-2 py-1 active:opacity-70 transition-colors ${
                            aiWindow === w
                              ? 'border-accent text-accent font-bold'
                              : 'border-border text-muted'
                          }`}
                        >
                          {w === '30' ? '30 gün' : 'Tümü'}
                        </button>
                      ))}
                    </div>
                    {aiBalance === null ? (
                      <div className="text-xs font-mono text-muted text-center py-4">Yükleniyor…</div>
                    ) : aiBalance.length === 0 ? (
                      <div className="text-xs font-mono text-muted text-center py-4">
                        {aiWindow === '30'
                          ? "Son 30 günde Yapay Zeka'ya karşı tamamlanmış oyun yok."
                          : "Henüz Yapay Zeka'ya karşı tamamlanmış oyun yok."}
                      </div>
                    ) : (
                      /* Sabit 3 sütun (Kolay · Normal · Zor), 3 satır — bkz.
                         `aiBalanceRows`. `grid-cols-3` kaynakta LİTERAL durduğu
                         için Tailwind üretir (çalışma anında kurulan
                         `grid-cols-${n}` sessizce uygulanmazdı). */
                      <div className="grid grid-cols-3 gap-2">
                        {aiBalanceRows.flat().map((c) => (
                          <div
                            key={c.key}
                            className="btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center"
                          >
                            <div className="font-mono text-xl font-bold text-text">
                              {c.rate === null ? '—' : `%${c.rate}`}
                            </div>
                            <div className="text-[8px] uppercase tracking-[1px] text-muted font-mono mt-0.5">
                              {c.label}
                            </div>
                            <div className="text-[8px] font-mono text-muted mt-0.5">{c.detail}</div>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                  {/* Hamle Avı — 15 Aralık 2026'da Kullanıcı alt sekmesinden buraya
                      taşındı (kullanıcı isteği: bulmaca modlarının verisi "Oyun"
                      altında toplansın). Yalnızca DÖNEM seçimine bağlı; Kapsam /
                      Kişi / Kaynak süzgeçleri bu karta uygulanmaz (olay tablosu
                      anonim, kişi sayısı ve kayıt kaynağı yok). */}
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Hamle Avı (Son {gamePeriod} {PERIOD_UNIT_LABEL[gameGranularity]})
                    </span>
                    <HamleAviCard
                      stats={hamleAvi}
                      infoHint={<InfoHint id="hamle-avi" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Kelime Avı (Son {gamePeriod} {PERIOD_UNIT_LABEL[gameGranularity]})
                    </span>
                    <KelimeAviCard
                      stats={kelimeAvi}
                      infoHint={<InfoHint id="kelime-avi" onOpen={setHint} />}
                    />
                  </div>
                  <div className="flex flex-col gap-2">
                    <span className={sectionTitleCls}>
                      Harf Ağı (Son {gamePeriod} {PERIOD_UNIT_LABEL[gameGranularity]})
                    </span>
                    <HarfAgiCard
                      stats={harfAgi}
                      infoHint={<InfoHint id="harf-agi" onOpen={setHint} />}
                    />
                  </div>
                </>
              )}
            </>
          )}

          {tab === 'errors' && (
            <>
              {clientErrors === null ? (
                <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
              ) : clientErrors.length === 0 ? (
                <div className="text-xs font-mono text-muted text-center py-6">
                  Bu pencerede hata kaydı yok.
                </div>
              ) : (
                <div className="flex flex-col gap-2">
                  {clientErrors.map((e) => {
                    // Anahtar id DEĞİL, çünkü satırlar gruplanmış geliyor —
                    // grubun kimliği tam olarak `(kind, mesaj imzası)` çifti.
                    const key = `${e.kind}|${e.message}`;
                    const isExpanded = expandedErrorKey === key;
                    return (
                      <div
                        key={key}
                        onClick={() => setExpandedErrorKey((prev) => (prev === key ? null : key))}
                        className="bg-bg border border-border rounded-lg p-3 flex flex-col gap-1.5 cursor-pointer"
                      >
                        <div className="flex items-center justify-between gap-2 text-[10px] font-mono text-muted">
                          <span className="shrink-0 px-1.5 py-0.5 rounded bg-red/20 text-red text-[9px] uppercase tracking-[0.5px]">
                            {errorKindLabel(e.kind)}
                          </span>
                          <span className="flex-1 min-w-0 truncate text-right">{e.platforms}</span>
                          <span className="shrink-0">{fmtDate(e.last_seen)}</span>
                        </div>

                        <p className={`text-xs text-text font-mono ${isExpanded ? 'break-words' : 'truncate'}`}>
                          {e.message}
                        </p>

                        {/* "Kez" ile "Cihaz" YAN YANA ve eşit vurguda: ikisi
                            ayrılmadan bir hatanın yaygın mı yoksa tek kişinin
                            döngüsü mü olduğu okunamıyor (bkz. `?` popup'ı). */}
                        <div className="flex items-center gap-3 text-[10px] font-mono text-muted">
                          <span>
                            <b className="text-text">{e.occurrences}</b> kez
                          </span>
                          <span>
                            <b className="text-text">{e.devices}</b> cihaz
                          </span>
                          <span className="truncate min-w-0">{e.builds}</span>
                        </div>

                        {/* Sürüm YALNIZCA varsa çizilir: web sürüm göndermez
                            (orada `build` sha'sı zaten tekil) ve boş bir
                            "Sürüm: —" satırı her web hatasında gürültü olurdu.
                            App'te ise mağazada aynı anda birden çok sürüm
                            yaşayacağından bu, "hangi sürümde düzeldi?"nin
                            tek cevabı. */}
                        {e.versions && (
                          <div className="text-[10px] font-mono text-muted">
                            Sürüm: <span className="text-text">{e.versions}</span>
                          </div>
                        )}

                        {isExpanded && (
                          <div className="flex flex-col gap-1.5 pt-1 border-t border-border">
                            <div className="text-[10px] font-mono text-muted">
                              Yol: <span className="text-text">{e.routes}</span>
                            </div>
                            <div className="text-[10px] font-mono text-muted">
                              İlk görülme: <span className="text-text">{fmtDate(e.first_seen)}</span>
                            </div>
                            {e.sample_stack && (
                              <pre className="text-[9px] font-mono text-muted bg-panel border border-border rounded-md p-2 overflow-x-auto whitespace-pre">
                                {e.sample_stack}
                              </pre>
                            )}
                          </div>
                        )}
                      </div>
                    );
                  })}
                </div>
              )}
            </>
          )}

          {tab === 'feedback' && (
            <>
              {feedbackSubTab === 'inbox' && (
            <>
              {feedback === null ? (
                <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
              ) : feedback.length === 0 ? (
                <div className="text-xs font-mono text-muted text-center py-6">
                  Henüz geri bildirim yok.
                </div>
              ) : filteredFeedback && filteredFeedback.length === 0 ? (
                <div className="text-xs font-mono text-muted text-center py-6">
                  Bu kategoride geri bildirim yok.
                </div>
              ) : (
                <div className="flex flex-col gap-2">
                  {filteredFeedback?.map((f) => {
                    const relatedMember = f.user_id ? members?.find((m) => m.id === f.user_id) : null;
                    const relatedLabel = relatedMember ? memberName(relatedMember) : (f.email || 'Anonim');
                    const headerLabel = f.origin === 'admin' ? `→ ${relatedLabel}` : relatedLabel;
                    const parent = f.related_to ? feedback?.find((x) => x.id === f.related_to) : null;
                    const isExpanded = expandedFeedbackId === f.id;
                    return (
                      <div
                        key={f.id}
                        onClick={() =>
                          setExpandedFeedbackId((prev) => (prev === f.id ? null : f.id))
                        }
                        className={`bg-bg border border-border rounded-lg p-3 flex flex-col gap-1.5 cursor-pointer ${
                          f.handled ? 'opacity-60' : ''
                        }`}
                      >
                        {/* Kimden geldiği KIRPILMAZ — bkz. CARD_HEADER. */}
                        <div className={CARD_HEADER}>
                          <span className={CARD_HEADER_NAME}>
                            {headerLabel}
                            {relatedMember && f.email ? ` · ${f.email}` : ''}
                          </span>
                          <div className={CARD_HEADER_META}>
                            {f.origin === 'admin' && (
                              <span className="shrink-0 px-1.5 py-0.5 rounded bg-accent/20 text-accent text-[9px] uppercase tracking-[0.5px]">
                                Gönderilen
                              </span>
                            )}
                            {f.related_to && (
                              <span className="shrink-0 px-1.5 py-0.5 rounded bg-panel border border-border text-[9px] uppercase tracking-[0.5px]">
                                ↳ Cevaben
                              </span>
                            )}
                            {f.reply && (
                              <span className="shrink-0 px-1.5 py-0.5 rounded bg-accent/20 text-accent text-[9px] uppercase tracking-[0.5px]">
                                Yanıtlandı
                              </span>
                            )}
                            {f.origin !== 'admin' && (
                              <span className="shrink-0 px-1.5 py-0.5 rounded bg-panel border border-border text-[9px] uppercase tracking-[0.5px]">
                                {f.source === 'game_end' ? 'Oyun Sonu' : 'Genel'}
                              </span>
                            )}
                            <span className="ml-auto shrink-0">{fmtDate(f.created_at)}</span>
                          </div>
                        </div>

                        {!isExpanded ? (
                          <p className="text-xs text-muted truncate">
                            {f.subject ? `${f.subject} — ${f.message}` : f.message}
                          </p>
                        ) : (
                          <>
                            {parent && (
                              <div className="bg-panel border border-border rounded-md p-2 flex flex-col gap-0.5">
                                <span className="text-[9px] uppercase tracking-[0.5px] text-muted font-mono">
                                  ↳ Şu mesaja cevaben ({fmtDate(parent.created_at)})
                                </span>
                                <p className="text-xs text-muted whitespace-pre-wrap truncate">
                                  {parent.subject ? `${parent.subject}: ` : ''}
                                  {parent.reply || parent.message}
                                </p>
                              </div>
                            )}
                            {f.subject && <p className="text-xs font-bold text-text">{f.subject}</p>}
                            <p className="text-xs text-text whitespace-pre-wrap">{f.message}</p>
                            {f.reply && (
                              <div className="bg-panel border border-border rounded-md p-2 flex flex-col gap-0.5">
                                <span className="text-[9px] uppercase tracking-[0.5px] text-muted font-mono">
                                  Yanıtın ({fmtDate(f.replied_at ?? f.created_at)})
                                </span>
                                <p className="text-xs text-text whitespace-pre-wrap">{f.reply}</p>
                              </div>
                            )}
                            <div
                              className="flex items-center justify-between gap-2"
                              onClick={(e) => e.stopPropagation()}
                            >
                              <div className="flex items-center gap-3">
                                <button
                                  onClick={() => toggleFeedbackHandled(f)}
                                  className="text-[10px] font-mono text-accent hover:underline"
                                >
                                  {f.handled ? 'Okunmadı işaretle' : 'Okundu işaretle'}
                                </button>
                                {f.origin === 'user' && !f.reply && (
                                  f.email ? (
                                    <button
                                      onClick={() => {
                                        setReplyError(null);
                                        setReplyOpenId((prev) => (prev === f.id ? null : f.id));
                                      }}
                                      className="text-[10px] font-mono text-accent hover:underline"
                                    >
                                      {replyOpenId === f.id ? 'Vazgeç' : 'Yanıtla'}
                                    </button>
                                  ) : (
                                    <span className="text-[10px] font-mono text-muted">E-posta yok, yanıtlanamaz</span>
                                  )
                                )}
                              </div>
                              <button
                                onClick={() => setFeedbackToDelete(f)}
                                aria-label="Sil"
                                title="Sil"
                                className="shrink-0 text-muted hover:text-red transition-colors"
                              >
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
                                  <polyline points="3 6 5 6 21 6" />
                                  <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" />
                                  <path d="M10 11v6" />
                                  <path d="M14 11v6" />
                                  <path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2" />
                                </svg>
                              </button>
                            </div>
                            {replyOpenId === f.id && (
                              <div
                                className="flex flex-col gap-1.5 pt-1 border-t border-border"
                                onClick={(e) => e.stopPropagation()}
                              >
                                <textarea
                                  className="w-full bg-panel border border-border rounded-md px-2 py-1.5 text-xs text-text outline-none focus:border-accent transition-colors resize-none"
                                  rows={3}
                                  maxLength={5000}
                                  placeholder={`${f.email} adresine yanıt yaz...`}
                                  value={replyDrafts[f.id] ?? ''}
                                  onChange={(e) =>
                                    setReplyDrafts((prev) => ({ ...prev, [f.id]: e.target.value }))
                                  }
                                  autoFocus
                                />
                                {replyError && (
                                  <p className="text-red text-[10px] font-mono">{replyError}</p>
                                )}
                                <button
                                  onClick={() => submitFeedbackReply(f)}
                                  disabled={
                                    replySendingId === f.id || !(replyDrafts[f.id] ?? '').trim()
                                  }
                                  className="self-end btn-raised bg-accent text-white rounded-md py-1.5 px-4 text-[10px] font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform disabled:opacity-50"
                                >
                                  {replySendingId === f.id ? '...' : 'Gönder'}
                                </button>
                              </div>
                            )}
                          </>
                        )}
                      </div>
                    );
                  })}
                </div>
              )}
            </>
              )}

              {feedbackSubTab === 'flags' && (
                <div className="flex flex-col gap-2">
                  {/* Küfür süzgecinin listesi (ROADMAP #37) — ayrı bir SEKME
                      değil: sekme satırı dar ekranda zaten sınırda. */}
                  <button
                    onClick={() => setShowBlockedWords(true)}
                    className="self-end text-[10px] font-mono text-accent hover:underline"
                  >
                    Kelime Süzgeci →
                  </button>
                  {chatReports === null ? (
                    <div className="text-xs font-mono text-muted text-center py-6">Yükleniyor…</div>
                  ) : chatReports.length === 0 ? (
                    <div className="text-xs font-mono text-muted text-center py-6">Henüz şikayet yok.</div>
                  ) : (
                    chatReports.map((r) => {
                      const isExpanded = expandedReportId === r.id;
                      return (
                        <div
                          key={r.id}
                          onClick={() => setExpandedReportId((prev) => (prev === r.id ? null : r.id))}
                          className={`bg-bg border border-border rounded-lg p-3 flex flex-col gap-1.5 cursor-pointer ${
                            r.handled ? 'opacity-60' : ''
                          }`}
                        >
                          {/* Kim kimi şikayet etti KIRPILMAZ — bkz. CARD_HEADER. */}
                          <div className={CARD_HEADER}>
                            <span className={CARD_HEADER_NAME}>
                              {r.reporter_name} → {r.reported_name}
                            </span>
                            <div className={CARD_HEADER_META}>
                              {r.withdrawn_at ? (
                                <span className="shrink-0 px-1.5 py-0.5 rounded bg-panel border border-border text-[9px] uppercase tracking-[0.5px]">
                                  Geri Çekildi
                                </span>
                              ) : r.handled ? (
                                <span className="shrink-0 px-1.5 py-0.5 rounded bg-accent/20 text-accent text-[9px] uppercase tracking-[0.5px]">
                                  İncelendi
                                </span>
                              ) : (
                                <span className="shrink-0 px-1.5 py-0.5 rounded bg-red/20 text-red text-[9px] uppercase tracking-[0.5px]">
                                  Yeni
                                </span>
                              )}
                              <span className="ml-auto shrink-0">{fmtDate(r.created_at)}</span>
                            </div>
                          </div>

                          {!isExpanded ? (
                            <p className="text-xs text-muted truncate">{r.reason}</p>
                          ) : (
                            <>
                              <p className="text-xs text-text whitespace-pre-wrap">{r.reason}</p>
                              <div className="flex items-center flex-wrap justify-between gap-2" onClick={(e) => e.stopPropagation()}>
                                <div className="flex items-center flex-wrap gap-3">
                                  <button
                                    onClick={() => {
                                      const next = !r.handled;
                                      const prevHandled = r.handled;
                                      setChatReports((prev) =>
                                        prev?.map((x) => (x.id === r.id ? { ...x, handled: next } : x)) ?? prev,
                                      );
                                      void markChatReportHandled(r.id, next).then((ok) => {
                                        if (!ok) {
                                          setChatReports((prev) =>
                                            prev?.map((x) => (x.id === r.id ? { ...x, handled: prevHandled } : x)) ?? prev,
                                          );
                                        }
                                      });
                                    }}
                                    className="text-[10px] font-mono text-accent hover:underline"
                                  >
                                    {r.handled ? 'Okunmadı işaretle' : 'Okundu işaretle'}
                                  </button>
                                  {r.game_finished ? (
                                    <button
                                      onClick={() => setTranscriptGameId(r.online_game_id)}
                                      className="text-[10px] font-mono text-accent hover:underline"
                                    >
                                      Sohbeti Görüntüle
                                    </button>
                                  ) : (
                                    <span className="text-[10px] font-mono text-muted">
                                      Oyun sürüyor, sohbet henüz görüntülenemez
                                    </span>
                                  )}
                                  <button
                                    onClick={() => {
                                      setTab('members');
                                      setMemberSearch('');
                                      setHighlightedMemberId(r.reported_user_id);
                                    }}
                                    className="text-[10px] font-mono text-accent hover:underline"
                                  >
                                    {r.reported_name} — Kişiye Git →
                                  </button>
                                </div>
                              </div>
                            </>
                          )}
                        </div>
                      );
                    })
                  )}
                </div>
              )}
            </>
          )}
        </div>
      </div>

      {selectedMember && (
        <PlayerScoreCard member={selectedMember} onClose={() => setSelectedMember(null)} isAdminView />
      )}

      {transcriptGameId && (
        <AdminChatTranscriptModal onlineGameId={transcriptGameId} onClose={() => setTranscriptGameId(null)} />
      )}
      {showBlockedWords && <AdminBlockedWordsModal onClose={() => setShowBlockedWords(false)} />}

      {messageTarget?.email && (
        <MemberMessageModal
          toUserId={messageTarget.id}
          toEmail={messageTarget.email}
          toName={memberName(messageTarget)}
          onClose={() => setMessageTarget(null)}
          onSent={() => fetchAdminFeedback().then(setFeedback).catch((e) => setError(String(e)))}
        />
      )}

      {feedbackToDelete && (
        <div
          className="fixed inset-0 z-[200] flex items-center justify-center px-4"
          onClick={(e) => e.stopPropagation()}
        >
          <div
            ref={feedbackDeleteRef}
            role="dialog"
            aria-modal="true"
            aria-label="Geri bildirim silme onayı"
            tabIndex={-1}
            className="w-full max-w-sm bg-panel border border-[#B8C2D1] rounded-2xl shadow-[0_20px_45px_rgba(15,23,42,0.5)] p-6 flex flex-col gap-4 outline-none"
          >
            <p className="text-base font-bold text-text font-sans">Dikkat!</p>
            <p className="text-sm text-text font-sans leading-relaxed">
              Bu geri bildirimi silmek istediğine emin misin?
            </p>
            <div className="flex gap-2 mt-1">
              <button
                onClick={confirmRemoveFeedback}
                className="btn-raised-red flex-1 py-2.5 rounded-md bg-red text-white text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Sil
              </button>
              <button
                onClick={() => setFeedbackToDelete(null)}
                className="btn-raised-neutral flex-1 py-2.5 rounded-md bg-void border border-border text-text text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Vazgeç
              </button>
            </div>
          </div>
        </div>
      )}

      {banTarget && (
        <div
          className="fixed inset-0 z-[200] flex items-center justify-center px-4"
          onClick={(e) => e.stopPropagation()}
        >
          <div
            ref={banConfirmRef}
            role="dialog"
            aria-modal="true"
            aria-label={banTarget.banned ? 'Hesabı dondurma onayı' : 'Dondurmayı kaldırma onayı'}
            tabIndex={-1}
            className="w-full max-w-sm bg-panel border border-[#B8C2D1] rounded-2xl shadow-[0_20px_45px_rgba(15,23,42,0.5)] p-6 flex flex-col gap-4 outline-none"
          >
            <p className="text-base font-bold text-text font-sans">Emin misiniz?</p>
            <p className="text-sm text-text font-sans leading-relaxed">
              {banTarget.banned ? (
                <>
                  <span className="font-bold">{banTarget.name}</span> hesabını dondurmak istediğinize emin misiniz?
                  Bu kullanıcı bir sonraki girişte/oturum yenilemede reddedilir.
                </>
              ) : (
                <>
                  <span className="font-bold">{banTarget.name}</span> hesabının dondurulmasını kaldırmak istediğinize
                  emin misiniz?
                </>
              )}
            </p>
            {banError && <p className="text-red text-[10px] font-mono">{banError}</p>}
            <div className="flex gap-2 mt-1">
              <button
                onClick={confirmSetUserBanned}
                disabled={banBusy}
                className={`flex-1 py-2.5 rounded-md text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform disabled:opacity-50 ${
                  banTarget.banned ? 'btn-raised-red bg-red text-white' : 'btn-raised bg-accent text-white'
                }`}
              >
                {banBusy ? '...' : banTarget.banned ? 'Hesabı Dondur' : 'Dondurmayı Kaldır'}
              </button>
              <button
                onClick={() => setBanTarget(null)}
                disabled={banBusy}
                className="btn-raised-neutral flex-1 py-2.5 rounded-md bg-void border border-border text-text text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform disabled:opacity-50"
              >
                Vazgeç
              </button>
            </div>
          </div>
        </div>
      )}

      {hint && (
        <div
          className="fixed inset-0 z-[200] flex items-center justify-center px-4"
          onClick={(e) => e.stopPropagation()}
        >
          <div
            ref={hintRef}
            role="dialog"
            aria-modal="true"
            aria-label={`${HINTS[hint].title} tanımı`}
            tabIndex={-1}
            className="w-full max-w-sm max-h-[80vh] overflow-y-auto bg-panel border border-[#B8C2D1] rounded-2xl shadow-[0_20px_45px_rgba(15,23,42,0.5)] p-6 flex flex-col gap-3"
          >
            <p className="text-base font-bold text-text font-sans">{HINTS[hint].title}</p>
            {/* Gövde `font-sans` 13px: `captionCls`in 9px mono'su bir paragraf
                için okunaksız — ekranda değil popup'ta olduğundan yer sıkıntısı
                yok. */}
            <div className="text-[13px] text-text font-sans leading-relaxed">{HINTS[hint].body}</div>
            <button
              onClick={() => setHint(null)}
              className="btn-raised-neutral mt-1 py-2.5 rounded-md bg-void border border-border text-text text-xs font-bold uppercase tracking-[1px] active:opacity-70 transition-opacity"
            >
              Kapat
            </button>
          </div>
        </div>
      )}
    </div>,
    document.body,
  );
}
