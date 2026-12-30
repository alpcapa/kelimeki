// Kelimeki — Rastgele Oyuncu (3 Ekim 2026): "Devam Edenler"in üstündeki yatay
// kayan ilan şeridi + benim bekleyen ilanım için "Bekliyor n/N" satırı.
// Tasarım ve gerekçeler: docs/decisions/random-opponent.md (§4, §11, §15).
// §15 (4 Ekim 2026): şerit BENİM bekleyen ilanımı da kart olarak gösterir.
// Saf kurallar (süzgeç, metinler, aralıklar): `utils/randomGames.ts`.
//
// ⚠ Şerit Realtime ile BESLENEMEZ: Realtime RLS'e uyar ve başkasının açtığı
// ilan bana olay olarak gelmez (§11). Bu yüzden sayfa GÖRÜNÜRKEN ve yalnızca
// bu bileşen takılıyken (Devam Edenler açıkken) yoklanır; öne dönüşte/odakta/
// çevrimiçine dönüşte de bir kez. Yalnızca ilk sayfa (20) — offset sayfalaması
// kayar, id ile tekilleştirilir.
//
// ⚠ Liste boşken şerit artık GİZLENMEZ (12 Ekim 2026, kullanıcı): sunucu
// BAŞARIYLA boş dediyse tek satır "Rastgele oyun aç, isteyen katılsın." çıkar
// (`randomStripMode`); ilk çekim sürerken/ağ hatasında gizli kalır (yalan
// "yok" demesin). Bileşen her durumda BAĞLI (yoklama sürsün) — hook'lar erken
// `return`ün ÜSTÜNDE (verify-hook-order). Başlıktaki tek seferlik tanıtım
// balonu (`RANDOM_HINT_TEXT`) bu hep-görünür başlığa çapalı.
import { useEffect, useRef, useState } from 'react';
import { CORNER, PLAYER_COLORS, cornersFor } from '../game/constants';
import { acceptRandomGame, fetchRandomGames } from '../lib/api';
import type { MyRandomGame, RandomGameResult, RandomListing } from '../lib/database.types';
import { friendlyErrorMessage } from '../utils/errorMessage';
import { hasSeenRandomHint, markRandomHintSeen } from '../utils/onboarding';
import {
  RANDOM_EMPTY_LINK,
  RANDOM_EMPTY_TEXT,
  RANDOM_HINT_MS,
  RANDOM_HINT_TEXT,
  RANDOM_STRIP_LIMIT,
  RANDOM_STRIP_MIN_GAP_MS,
  RANDOM_STRIP_POLL_MS,
  cardSeatsLeft,
  filledSeatCount,
  isOpenSeat,
  randomStripMode,
  seatsLeftLabel,
  stripListings,
} from '../utils/randomGames';
import { Avatar } from './Avatar';
import { HintBubble } from './HintBubble';
import { PlayerAvatarRow } from './PlayerAvatarRow';

/** `user.id` → son çekilen ilanlar. Sekme değişince yeniden mount'ta şerit boş başlamasın. */
const stripCache = new Map<string, RandomListing[]>();

/** Köşe indeksinin (0 sol-üst · 1 sağ-üst · 2 sol-alt · 3 sağ-alt) 13 birimlik mini tahtadaki yeri. */
const MINI_CORNERS = [
  [0, 0],
  [13 - CORNER, 0],
  [0, 13 - CORNER],
  [13 - CORNER, 13 - CORNER],
] as const;

/**
 * Koltuk göstergesi = mini tahta (30 Aralık 2026, kullanıcı): koltuk `i`, oyunda
 * oturacağı köşede ve o oyuncunun renginde. 2 kişilikte yalnız çapraz iki köşe,
 * 4 kişilikte dördü — kişi sayısı ayrıca yazılmaz. Dolu = dolu nokta; boş (açık /
 * henüz yanıtlamamış davetli) = ince halka.
 */
function SeatBoard({ seats }: { seats: RandomListing['seats'] }) {
  const corners = cornersFor(seats.length);
  const dolu = seats.filter((s) => s === 'creator' || s === 'filled' || s === 'ai').length;
  return (
    <svg
      viewBox="-0.3 -0.3 13.6 13.6"
      className="w-9 h-9 shrink-0"
      role="img"
      aria-label={`${seats.length} kişilik, ${dolu} koltuk dolu`}
    >
      <rect width="13" height="13" rx="1.2" className="fill-white stroke-tile-border" strokeWidth="0.45" />
      <rect x="4.4" y="4.4" width="4.2" height="4.2" rx="0.6" className="fill-void" />
      {seats.map((s, i) => {
        const [x, y] = MINI_CORNERS[corners[i][0]];
        const color = PLAYER_COLORS[i];
        const full = s === 'creator' || s === 'filled' || s === 'ai';
        return (
          <g key={i}>
            <rect x={x} y={y} width={CORNER} height={CORNER} rx="0.8" fill={color.tint} />
            <circle
              cx={x + CORNER / 2}
              cy={y + CORNER / 2}
              r={full ? 1.3 : 1.15}
              fill={full ? color.base : '#fff'}
              stroke={full ? undefined : color.base}
              strokeWidth={full ? undefined : 0.3}
            />
          </g>
        );
      })}
    </svg>
  );
}

interface RandomGamesStripProps {
  /** Oturumun kullanıcı kimliği (STRING — `user` nesnesi değil: effect bağımlılığı). */
  userId: string;
  /**
   * `list_my_random_games` sonucu (`null` = alınamadı). Bekleyen creator/random
   * ilanlarım şeride KART olarak eklenir (§15); kimlikleri başkaları listesinden
   * düşülür.
   */
  myRandom: readonly MyRandomGame[] | null;
  /** İptal/Ayrıl sürerken o ilanın id'si (düğme kilitli). */
  busyRandomId: string | null;
  /** Kartımdaki "İptal" (kurucu) / "Ayrıl" (kabul eden) — `LiveGamesTab.handleLeaveRandom`. */
  onLeaveMine: (game: MyRandomGame) => void;
  /** Başlıktaki "Rastgele oyun aç" — "Yeni Oyun Başlat" ile AYNI: kurulum ekranını açar. */
  onOpenCreate: () => void;
  /** Kabul başarılı: üst bileşen iletiyi gösterir, listeyi tazeler. */
  onAccepted: (result: RandomGameResult) => void;
  /** Kabul reddedildi (ör. "Bu oyun doldu."): sunucunun Türkçe metni. */
  onNotice: (text: string) => void;
  /**
   * Üst bileşen "şeridin kaynağı değişti" dediğinde artırdığı sayaç (ör.
   * `Ayrıl`/`İlanı iptal et` sonrası): şerit KENDİ listesini çeker (`myRandom`
   * "benim oyunlarım"dır, şerit ise herkesin ilanları), yoklamayı ya da sekme
   * değişimini beklemeden. 11 Ekim 2026, elle testte yakalandı: Ayrıl'a
   * basınca ilan şeride hemen dönmüyor, sekmeye gidip gelince dönüyordu.
   */
  refreshSignal?: number;
}

export function RandomGamesStrip({
  userId,
  myRandom,
  busyRandomId,
  onLeaveMine,
  onOpenCreate,
  onAccepted,
  onNotice,
  refreshSignal = 0,
}: RandomGamesStripProps) {
  const [listings, setListings] = useState<RandomListing[]>(() => stripCache.get(userId) ?? []);
  const [busyId, setBusyId] = useState<string | null>(null);
  // Sunucu en az bir kez BAŞARIYLA yanıt verdi mi (önbellek de sayılır): boş
  // durum yalnızca o zaman gösterilir.
  const [loaded, setLoaded] = useState(() => stripCache.has(userId));
  const [hintOn, setHintOn] = useState(false);
  const hintDecided = useRef(false);
  const refreshRef = useRef<(force: boolean) => void>(() => {});

  useEffect(() => {
    let cancelled = false;
    let inflight = false;
    let last = 0;
    const load = async (force: boolean) => {
      if (cancelled || inflight) return;
      if (typeof document !== 'undefined' && document.visibilityState !== 'visible') return;
      if (typeof navigator !== 'undefined' && navigator.onLine === false) return;
      const now = Date.now();
      if (!force && now - last < RANDOM_STRIP_MIN_GAP_MS) return;
      inflight = true;
      last = now;
      const rows = await fetchRandomGames(RANDOM_STRIP_LIMIT, 0);
      inflight = false;
      if (cancelled) return;
      // `null` = bilmiyoruz: ELDEKİ listeyi koru (boşla ezmek şeridi
      // sessizce kaldırırdı).
      if (rows !== null) {
        stripCache.set(userId, rows);
        setListings(rows);
        setLoaded(true);
      }
    };
    refreshRef.current = (force) => void load(force);
    void load(true);
    const timer = window.setInterval(() => void load(false), RANDOM_STRIP_POLL_MS);
    const onForeground = () => void load(false);
    document.addEventListener('visibilitychange', onForeground);
    window.addEventListener('focus', onForeground);
    window.addEventListener('online', onForeground);
    return () => {
      cancelled = true;
      window.clearInterval(timer);
      document.removeEventListener('visibilitychange', onForeground);
      window.removeEventListener('focus', onForeground);
      window.removeEventListener('online', onForeground);
    };
  }, [userId]);

  // İlk değer (0) mount'taki `load(true)` ile zaten karşılanıyor; yalnızca
  // SAYAÇ ARTINCA zorla tazele.
  useEffect(() => {
    if (refreshSignal > 0) refreshRef.current(true);
  }, [refreshSignal]);

  const visible = stripListings(listings, myRandom);
  const mode = randomStripMode(loaded, visible.length);

  // Tek seferlik tanıtım balonu: şerit görünür olduğu ilk anda KARAR verilir
  // (işaretlenir), 7 sn sonra kendiliğinden kapanır. Karar ile kapanış AYRI
  // effect: mod değişince (boş → kartlar) kapanış sayacı sıfırlanmasın.
  useEffect(() => {
    if (mode === 'hidden' || hintDecided.current) return;
    hintDecided.current = true;
    if (hasSeenRandomHint()) return;
    markRandomHintSeen();
    setHintOn(true);
  }, [mode]);
  useEffect(() => {
    if (!hintOn) return;
    const t = window.setTimeout(() => setHintOn(false), RANDOM_HINT_MS);
    return () => window.clearTimeout(t);
  }, [hintOn]);

  if (mode === 'hidden') return null;

  const accept = async (l: RandomListing) => {
    if (busyId) return;
    setBusyId(l.id);
    try {
      const sonuc = await acceptRandomGame(l.id);
      // Kabul edilen ilan şeritten hemen kalkar (yoklamayı beklemeden).
      setListings((cur) => cur.filter((x) => x.id !== l.id));
      onAccepted(sonuc);
    } catch (err) {
      onNotice(friendlyErrorMessage(err, { surface: 'rastgele-kabul', fallback: 'Kabul edilemedi.' }));
    } finally {
      setBusyId(null);
      // Başarıda da başarısızlıkta da (ör. "Bu oyun doldu.") şeridi tazele.
      refreshRef.current(true);
    }
  };

  return (
    <div className="flex flex-col gap-1">
      <div className="flex items-baseline justify-between gap-2">
        {/* Balon bu başlığa çapalı: şerit artık hep görünür, yani çapa hep var. */}
        <span className="relative inline-block text-[10px] uppercase tracking-[1.5px] text-muted font-mono font-bold">
          Rastgele Oyunlar{mode === 'cards' ? ` · ${visible.length}` : ''}
          {hintOn && <HintBubble text={RANDOM_HINT_TEXT} yon="ust" hiza="bas" />}
        </span>
        {mode === 'cards' && (
          <button
            type="button"
            onClick={onOpenCreate}
            className="shrink-0 min-h-[36px] pl-2.5 text-[10px] uppercase tracking-[1.5px] font-mono font-bold text-orange active:opacity-70"
          >
            Rastgele oyun aç
          </button>
        )}
      </div>
      {mode === 'empty' ? (
        // Boş durum: tek satır (kare kart DEĞİL — alttaki Devam Eden Oyunlar'ı
        // itmesin, 4 Ekim kararı). Tamamı düğme: başlıktaki
        // "Rastgele oyun aç" ile AYNI eylem (boşken o bağlantı gizli).
        <button
          type="button"
          onClick={onOpenCreate}
          className="w-full min-h-[44px] rounded-[10px] border border-border bg-panel shadow-raised px-3 py-2 text-center font-mono text-xs text-muted active:opacity-70"
        >
          <span className="font-bold text-orange">{RANDOM_EMPTY_LINK}</span>
          {RANDOM_EMPTY_TEXT}
        </button>
      ) : (
      <div
        className="no-scrollbar flex gap-2 overflow-x-auto pb-1 snap-x snap-proximity overscroll-x-contain"
        role="list"
        aria-label="Rastgele oyun ilanları"
      >
        {visible.map((l) => {
          const mine = l.mine;
          const myGame = mine ? (myRandom ?? []).find((g) => g.id === l.id) : undefined;
          return (
            <div
              key={l.id}
              role="listitem"
              // KARE kart (4 Ekim 2026, kullanıcı: dikey uzun kart alttaki asıl Devam Eden
              // Oyunlar'ı iter): 3 tam kart + 4.'nün ~1/4'ü görünür (devamı olduğu belli olsun).
              // eni = (şerit − 3 aralık) / 3.25, en çok 7rem (geniş ekranda daha çok kart sığar).
              className={`snap-start shrink-0 min-w-[84px] basis-[min(7rem,calc((100%-24px)/3.25))] aspect-square min-h-[108px] flex flex-col gap-0.5 rounded-[10px] border p-1.5 shadow-raised ${
                mine ? 'border-accent/30 bg-accent/5' : 'border-border bg-panel'
              }`}
            >
              <div className="flex items-center gap-1 min-w-0">
                <Avatar url={l.creator_avatar_url} name={l.creator_name} size={20} />
                <span className="min-w-0 flex-1 truncate text-[11px] font-bold text-text">
                  {l.creator_name ?? 'Oyuncu'}
                </span>
              </div>
              {/* Mini tahta + kalan koltuk (HER kartta). Benim kartımda sayı dolmamış koltuk
                  (açık + yanıtı beklenen davetli) — bkz. `unfilledSeatCount`. */}
              <div className="my-auto flex items-center gap-0.5 min-w-0">
                <SeatBoard seats={l.seats} />
                <p className="flex-1 min-w-0 text-center font-mono text-[9px] leading-tight text-muted">
                  <span className="block text-[15px] font-bold leading-none text-text">{cardSeatsLeft(l)}</span>{' '}
                  koltuk<br />kaldı
                </p>
              </div>
              {mine ? (
                // Benim ilanım (§15): "Kabul" YOK; küçük eylem (kurucu İptal, kabul eden Ayrıl).
                <button
                  type="button"
                  onClick={() => myGame && onLeaveMine(myGame)}
                  disabled={!myGame || busyRandomId === l.id}
                  aria-label={mine === 'creator' ? 'İlanı iptal et' : 'İlandan ayrıl'}
                  className="w-full min-h-[26px] btn-raised bg-red text-white rounded-md text-[11px] font-bold uppercase tracking-[0.5px] active:scale-[0.97] transition-transform disabled:opacity-50"
                >
                  {mine === 'creator' ? 'İptal' : 'Ayrıl'}
                </button>
              ) : (
                <button
                  type="button"
                  onClick={() => void accept(l)}
                  disabled={busyId !== null}
                  aria-label={`${l.creator_name ?? 'Oyuncu'} ilanını kabul et`}
                  className="w-full min-h-[26px] btn-raised bg-accent text-white rounded-md text-[11px] font-bold uppercase tracking-[0.5px] active:scale-[0.97] transition-transform disabled:opacity-50"
                >
                  Kabul
                </button>
              )}
            </div>
          );
        })}
      </div>
      )}
    </div>
  );
}

/**
 * Benim bekleyen ilanım ("Devam Edenler" listesinde, oyun satırlarının
 * altında): koltuk avatarları (dolu = avatar, açık = kesik çerçeveli "?"),
 * "Bekliyor n/N", kurucu için "İlanı iptal et", kabul eden için "Ayrıl"
 * (ceza yok). Satıra dokunmak bir şey açmaz — oyun henüz başlamadı.
 */
export function RandomWaitingRow({
  game,
  busy,
  onLeave,
}: {
  game: MyRandomGame;
  busy: boolean;
  onLeave: () => void;
}) {
  const creator = game.my_role === 'creator';
  const dolu = filledSeatCount(game.slots);
  const acik = game.slots.filter(isOpenSeat).length;
  const bekleyenDavetli = game.slots.some((s) => s.type === 'human' && s.invite_status === 'pending');
  return (
    <div className="shadow-raised flex flex-col gap-1.5 rounded-md px-2.5 py-2 border border-border bg-panel">
      <div className="flex items-center gap-2.5">
        <span className="flex-1 min-w-0">
          <PlayerAvatarRow
            players={game.slots.map((s) =>
              s.type === 'human'
                ? { name: s.name ?? 'Oyuncu', avatarUrl: s.avatar_url }
                : isOpenSeat(s)
                  ? { name: 'Rastgele oyuncu bekleniyor', isOpen: true }
                  : { name: 'Yapay Zeka', isAi: true },
            )}
          />
        </span>
        <span className="shrink-0 font-mono text-[13px] font-bold tracking-[0.5px] text-orange">
          {seatsLeftLabel(game.player_count - dolu)}
        </span>
      </div>
      <div className="flex items-center justify-between gap-2">
        <span className="min-w-0 truncate font-mono text-[11px] text-muted">
          {acik > 0
            ? 'Rastgele oyuncu bekleniyor'
            : bekleyenDavetli
              ? 'Arkadaş yanıtı bekleniyor'
              : 'Oyun başlıyor'}
        </span>
        <button
          type="button"
          onClick={onLeave}
          disabled={busy}
          className="shrink-0 min-h-[36px] pl-2 text-xs text-red underline underline-offset-[3px] active:opacity-70 disabled:opacity-50"
        >
          {creator ? 'İlanı iptal et' : 'Ayrıl'}
        </button>
      </div>
    </div>
  );
}
