// Kelimeki — Canlı oyun formunun arkadaş şeridi (25 Aralık 2026).
// "?" (Rastgele) + "+" (Davet et)
// kolonu SOLDA SABİT; TÜM arkadaşlar yanında iki satır hâlinde yana kayar; eski dikey liste yerine geçer
// (liste sayfayı uzatıyor, "Davet Gönder" görüşten çıkıyordu). Kaydırıldığı yarım kolon, kenar solması ve
// konum çubuğuyla belli olur. Port ikizi: `ui/live/friend_strip.dart`.
import { useEffect, useRef, useState, type ReactNode } from 'react';
import { PLAYER_COLORS } from '../game/constants';
import type { RankTier } from '../utils/leagueRank';
import { Avatar } from './Avatar';
import { RankSeal } from './RankSeal';

export interface StripFriend {
  friend_id: string;
  name: string;
  avatar_url: string | null;
}

interface FriendStripProps {
  friends: StripFriend[];
  selected: string[];
  onToggle: (id: string) => void;
  tierOf: (id: string) => RankTier | null | undefined;
  randomCount: number;
  onRandom: () => void;
  onInvite: () => void;
}

/** Görünen tam kolon sayısına eklenen pay: bir sonraki kolon hep yarım görünür. */
const PEEK = 0.6;

export function FriendStrip({ friends, selected, onToggle, tierOf, randomCount, onRandom, onInvite }: FriendStripProps) {
  const ref = useRef<HTMLDivElement>(null);
  const boxRef = useRef<HTMLDivElement>(null);
  const [boxWidth, setBoxWidth] = useState(0);
  const [view, setView] = useState({ width: 0, total: 0, left: 0 });

  const measure = () => {
    if (boxRef.current) setBoxWidth(boxRef.current.clientWidth);
    const el = ref.current;
    if (el) setView({ width: el.clientWidth, total: el.scrollWidth, left: el.scrollLeft });
  };
  useEffect(() => {
    measure();
    const el = ref.current;
    if (!el) return;
    const ro = new ResizeObserver(measure);
    ro.observe(el);
    return () => ro.disconnect();
  }, []);
  // Kolon eni ölçümden sonra değişir; içerik eni ondan sonra okunmalı.
  useEffect(measure, [boxWidth, view.width, friends.length]);

  // Sabit kolon dahil: yarım kolon hep sağ kenarda.
  const col = boxWidth ? boxWidth / (Math.max(3, Math.floor(boxWidth / 80)) + PEEK) : 80;
  const scrollable = view.total - view.width > 1;

  const tile = (key: string, circle: ReactNode, label: string, on: boolean, props: React.ButtonHTMLAttributes<HTMLButtonElement>) => (
    <button key={key} type="button" {...props} className="flex flex-col items-center gap-1 min-w-0 py-1 active:scale-[0.95] transition-transform">
      {circle}
      <span className={`w-full truncate px-0.5 text-center text-[11px] font-bold ${on ? 'text-text' : 'text-muted'}`}>{label}</span>
    </button>
  );
  const badge = 'absolute w-[19px] h-[19px] rounded-full border-2 border-white flex items-center justify-center';

  const friendTile = (f: StripFriend) => {
    const seat = selected.indexOf(f.friend_id);
    const color = seat >= 0 ? PLAYER_COLORS[seat + 1].base : null;
    const tier = tierOf(f.friend_id);
    return tile(
      f.friend_id,
      <span className="relative rounded-full w-[52px] h-[52px]" style={{ boxShadow: color ? `0 0 0 3px ${color}` : undefined }}>
        <Avatar url={f.avatar_url} name={f.name} size={52} lazy />
        {tier && (
          <span className={`${badge} -right-1 -bottom-1 bg-white`}>
            <RankSeal tier={tier} size={17} />
          </span>
        )}
        {color && (
          <span className={`${badge} -right-1 -top-1 text-white text-[10px] leading-none`} style={{ background: color }} aria-hidden>
            ✓
          </span>
        )}
      </span>,
      f.name,
      seat >= 0,
      {
        onClick: () => onToggle(f.friend_id),
        'aria-pressed': seat >= 0,
        'aria-label': `${f.name} — ${seat >= 0 ? 'seçimi kaldır' : 'seç'}`,
      },
    );
  };

  const actions = (
    <div className="flex flex-col gap-2 shrink-0 py-1" style={{ width: col }}>
      {tile(
        'random',
        <span className="relative w-[52px] h-[52px] rounded-full bg-bg border-[1.5px] border-dashed border-muted text-muted font-bold text-2xl flex items-center justify-center">
          ?
          {randomCount > 0 && <span className={`${badge} -right-1 -top-1 bg-accent text-white text-[9px] font-mono`}>×{randomCount}</span>}
        </span>,
        'Rastgele',
        randomCount > 0,
        { onClick: onRandom, 'aria-label': `Rastgele Oyuncu — boş koltuğa ekle${randomCount > 0 ? ` (${randomCount} seçili)` : ''}` },
      )}
      {tile(
        'invite',
        <span className="w-[52px] h-[52px] rounded-full bg-[#EEF4FF] border-[1.5px] border-dashed border-accent text-accent text-2xl flex items-center justify-center" aria-hidden>
          +
        </span>,
        'Davet et',
        false,
        { onClick: onInvite, 'aria-label': 'Arkadaşını davet et' },
      )}
    </div>
  );
  const columns: ReactNode[] = [];
  for (let i = 0; i < friends.length; i += 2) {
    columns.push(
      <div key={friends[i].friend_id} className="flex flex-col gap-2 shrink-0" style={{ width: col }}>
        {friends.slice(i, i + 2).map(friendTile)}
      </div>,
    );
  }

  const fade = 'absolute top-0 bottom-0 w-7 pointer-events-none from-white to-transparent';
  return (
    <div data-friend-strip="">
      <div ref={boxRef} className="flex">
        {actions}
        <div className="relative flex-1 min-w-0">
        {/* py/px: seçim halkası ve rozetler kayan kutuda kırpılmasın */}
        <div ref={ref} onScroll={measure} className="flex overflow-x-auto overscroll-x-contain py-1 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden">
          {columns}
        </div>
        {view.left > 1 && <div className={`${fade} left-0 bg-gradient-to-r`} />}
        {scrollable && view.left < view.total - view.width - 1 && <div className={`${fade} right-0 bg-gradient-to-l`} />}
        </div>
      </div>
      {scrollable && (
        <div className="relative mx-auto mt-1 h-1 w-[90px] rounded-full bg-border" aria-hidden>
          <span
            className="absolute top-0 h-1 rounded-full bg-muted"
            style={{ width: `${(view.width / view.total) * 100}%`, left: `${(view.left / view.total) * 100}%` }}
          />
        </div>
      )}
    </div>
  );
}
