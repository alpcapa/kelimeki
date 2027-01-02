// Kelimeki — "Harf Ağı" ekranı (15 Aralık 2026, ROADMAP #57).
//
// 4×4 ya da 5×5 harf tahtasında komşu harfleri sürükleyerek süre dolmadan kelime bul. Kelime Avı'nın
// kardeşi: aynı üst şerit/kart düzeni, aynı açılış penceresi + "bir daha gösterme" ile kısa pencere
// (boy seçici kısa pencerede de var). Kurallar `utils/harfAgi.ts`'te; burada yalnızca çizim + akış.
//
// ⚠ YALITIM (Hamle/Kelime Avı ve tanıtımla aynı): kayıt, bulut kaydı, `logGameStart`, `games` satırı,
// k-lig, istatistik, `funnel_events`, terk cezası ÇALIŞMAZ. Motora ve sunucuya DOKUNMAZ — rekor
// yalnızca cihazda (`harfAgiStore`). Sunucu kaydı/ölçüm sonra (#56 kalıbı).
// ⚠ Sürükleme pointer olaylarıyla; taşlarda `onClick` YOK (dokunmatikte compat click'in ikinci bir
// işlem yapmaması için — bkz. docs/decisions/touch-ux-bugs.md). Tahtada `touch-action: none`:
// sürüklerken sayfa kaymaz, çift dokunuş yakınlaşmaz.
import type { PointerEvent as ReactPointerEvent, ReactNode } from 'react';
import { Fragment, useCallback, useEffect, useRef, useState } from 'react';
import { isWordSetReady, getWordSet, preloadWordSet } from '../data/wordSetLoader';
import { setActivelyPlaying } from '../lib/pwa';
import { fetchMeaning } from '../lib/api';
import type { WordMeaning } from '../lib/database.types';
import { useModalA11y } from '../hooks/useModalA11y';
import {
  HARF_AGI_MIN_LEN,
  HARF_AGI_SECONDS,
  HARF_AGI_SIZES,
  HARF_AGI_WARN_SECONDS,
  extendPath,
  generateBoard,
  isBetterRecord,
  judgeWord,
  missedWords,
  recordOf,
  wordPoints,
  type BoardSize,
  type HarfAgiRecord,
} from '../utils/harfAgi';
import { claimHarfAgiFor, loadHarfAgi, mergeHarfAgiWithServer, saveHarfAgi } from '../utils/harfAgiStore';
import { LogoMark } from './LogoMark';
import { MeaningModal } from './MeaningModal';
import { Modal } from './Modal';
import { UserMenu } from './UserMenu';
import { fetchHarfAgiRecords, logHarfAgiEvent, reportHarfAgiRecords, type HarfAgiResult } from '../lib/harfAgiApi';

type Phase = 'loading' | 'intro' | 'play' | 'done';
type Tone = 'ok' | 'bad' | 'info';

const introPoints = (size: BoardSize): ReactNode[] => [
  'Komşu harfleri (çapraz dahil) parmağınla birleştir, parmağını kaldırınca kelime gönderilir.',
  'Bir harf aynı kelimede bir kez kullanılır.',
  <>
    En kısa kelime {size}×{size}'te <b>{HARF_AGI_MIN_LEN[size]}</b> harfli olmalıdır.
  </>,
  'Yalnızca sözlükteki kök hâller sayılır: "ev" olur, "evler" olmaz.',
  'k-lig puanını etkilemez.',
];

/** Seçili boyun puan tablosu (açılış penceresi, kutuların altında). Sayılar `wordPoints`ten; 8 = "8+". */
function PointTable({ size }: { size: BoardSize }) {
  const lengths = [3, 4, 5, 6, 7, 8].filter((n) => n >= HARF_AGI_MIN_LEN[size]);
  return (
    <table className="w-full table-fixed mb-3 font-mono text-xs text-center text-muted" data-harf-agi-puanlar="">
      <tbody>
        <tr>
          <th scope="row" className="text-left font-normal">Harf</th>
          {lengths.map((n) => (
            <td key={n}>{n === 8 ? '8+' : n}</td>
          ))}
        </tr>
        <tr>
          <th scope="row" className="text-left font-normal">Puan</th>
          {lengths.map((n) => (
            <td key={n} className="text-text font-bold">{wordPoints(n, size)}</td>
          ))}
        </tr>
      </tbody>
    </table>
  );
}

/** Kelime kutusunun satırları: uzun üstte, 8 = "8+" (puan tablosuyla aynı gruplar). */
const LENGTH_GROUPS = [8, 7, 6, 5, 4, 3];
const lengthGroup = (w: string) => Math.min(8, [...w].length);

const fmt = (ms: number) => {
  const s = Math.max(0, Math.ceil(ms / 1000));
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;
};

const DIALOG =
  'w-full max-w-sm bg-panel border border-[#B8C2D1] rounded-2xl shadow-[0_20px_45px_rgba(15,23,42,0.5)] p-6 flex flex-col gap-4 outline-none';
const BTN_OR =
  'btn-raised btn-raised-orange flex-1 py-2.5 rounded-md bg-orange text-white text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform';
const BTN_CANCEL =
  'btn-cancel flex-1 py-2.5 rounded-md text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform';

export function HarfAgi({ onExit, userId }: { onExit: () => void; userId?: string | null }) {
  // Cihaz rekoru bu oturuma bağlanır — aşağıdaki ilk okumalardan (`best`) ÖNCE (ROADMAP #58). Tembel başlatıcı
  // yalnız ilk render'da koşar; idempotent (StrictMode'un çift çağrısı zararsız). Açıkken hesap değişirse
  // aşağıdaki effect yeniden bağlanır. Bkz. `claimHarfAgiFor`.
  useState(() => claimHarfAgiFor(userId));
  const [phase, setPhase] = useState<Phase>('loading');
  const [ready, setReady] = useState(isWordSetReady());
  const [loadError, setLoadError] = useState(false);
  const [size, setSize] = useState<BoardSize>(() => loadHarfAgi().size);
  const [best, setBest] = useState<Record<BoardSize, HarfAgiRecord>>(() => loadHarfAgi().best);
  const [letters, setLetters] = useState<string[]>([]);
  const [solutions, setSolutions] = useState<Set<string>>(new Set());
  const [found, setFound] = useState<string[]>([]);
  const [path, setPath] = useState<number[]>([]);
  const [bad, setBad] = useState<number[]>([]);
  const [remaining, setRemaining] = useState(() => HARF_AGI_SECONDS[size] * 1000);
  const [note, setNote] = useState<{ text: string; tone: Tone } | null>(null);
  const [leaveOpen, setLeaveOpen] = useState(false);
  const [finishOpen, setFinishOpen] = useState(false);
  const [endReason, setEndReason] = useState<'time' | 'finish'>('time');
  const [newRecord, setNewRecord] = useState(false);
  const [meaning, setMeaning] = useState<{ word: string; data: WordMeaning | null; loading: boolean } | null>(null);
  const [dontShow, setDontShow] = useState(false);
  const [introCompact] = useState(() => loadHarfAgi().introHidden);
  const endsAt = useRef(0);
  const noteTimer = useRef<number | undefined>(undefined);
  const badTimer = useRef<number | undefined>(undefined);
  const boardRef = useRef<HTMLDivElement>(null);
  const listRef = useRef<HTMLDivElement>(null);
  const dragging = useRef(false);
  // Kelimeyi çizen TEK parmak (HA2-B3, 17 Ara 2026): öteki işaretçiler yok sayılır. Öncesinde ikinci
  // parmak tahtaya değince yol sıfırlanıyor, iki parmağın hareketi aynı yola karışıyor ve hangisi
  // kalkarsa kelime gönderiliyordu. Port ikizi `harf_agi_screen.dart` `_pointer`.
  const pointerRef = useRef<number | null>(null);
  // Sürükleme sırasında güncel yol (pointer olayları render'ı beklemeden okur).
  const pathRef = useRef<number[]>([]);
  const foundRef = useRef<string[]>([]);
  foundRef.current = found;
  const bestRef = useRef(best);
  bestRef.current = best;
  // Ölçüm (#57): her tur için TEK sonuç olayı; bayrak her turun başında sıfırlanır.
  const loggedRound = useRef(false);
  const solutionsRef = useRef(solutions);
  solutionsRef.current = solutions;
  const logRound = (result: HarfAgiResult, seconds: number, newRecord: boolean) => {
    if (loggedRound.current) return;
    loggedRound.current = true;
    const rec = recordOf(foundRef.current, size);
    void logHarfAgiEvent({
      result,
      size,
      words: rec.words,
      score: rec.score,
      longest: rec.longest,
      totalWords: solutionsRef.current.size,
      seconds,
      newRecord,
    });
  };
  /** Geçen süre: akarken `endsAt` kesin, onay penceresi açıkken (duraklatılmış) `remaining` durur. */
  const remainingRef = useRef(remaining);
  remainingRef.current = remaining;
  const elapsedSeconds = () => HARF_AGI_SECONDS[size] - Math.max(0, remainingRef.current) / 1000;

  // Sözlük hazır olana kadar bekle (ana pakette değil, ayrı parça).
  useEffect(() => {
    if (ready) return;
    let cancelled = false;
    preloadWordSet()
      .then(() => !cancelled && setReady(true))
      .catch(() => !cancelled && setLoadError(true));
    return () => {
      cancelled = true;
    };
  }, [ready]);

  useEffect(() => {
    if (ready && phase === 'loading') setPhase('intro');
  }, [ready, phase]);

  // Servis çalışanı güncellemesi bir tur sürerken sayfayı yeniden YÜKLEMESİN (Hamle/Kelime Avı ile aynı).
  useEffect(() => {
    setActivelyPlaying(phase === 'play');
    return () => setActivelyPlaying(false);
  }, [phase]);

  const flash = (text: string, tone: Tone) => {
    setNote({ text, tone });
    window.clearTimeout(noteTimer.current);
    noteTimer.current = window.setTimeout(() => setNote(null), 1600);
  };
  useEffect(
    () => () => {
      window.clearTimeout(noteTimer.current);
      window.clearTimeout(badTimer.current);
    },
    [],
  );

  /** Yeni tahta üretir ve süreyi başlatır (üretim ms düzeyinde; `verify-harf-agi` ölçer). */
  const startRound = useCallback(
    (s: BoardSize) => {
      const g = generateBoard(s, getWordSet());
      setLetters(g.letters);
      setSolutions(g.solutions);
      setFound([]);
      setPath([]);
      pathRef.current = [];
      setBad([]);
      setNote(null);
      setNewRecord(false);
      loggedRound.current = false;
      setRemaining(HARF_AGI_SECONDS[s] * 1000);
      endsAt.current = Date.now() + HARF_AGI_SECONDS[s] * 1000;
      setPhase('play');
    },
    [],
  );

  /** Tur bitti (süre doldu ya da BİTİR): puan sayılır, rekorsa cihaza yazılır. */
  const finishRound = useCallback(
    (reason: 'time' | 'finish') => {
      dragging.current = false;
      pathRef.current = [];
      setPath([]);
      setEndReason(reason);
      // Bulunanlar ref'ten okunur: geri sayım aralığı bu fonksiyonu tur başında yakalıyor.
      const f = foundRef.current;
      const rec = recordOf(f, size);
      const isNew = f.length > 0 && isBetterRecord(rec, bestRef.current[size]);
      if (isNew) {
        const next = { ...bestRef.current, [size]: rec };
        saveHarfAgi({ best: next });
        setBest(next);
        if (userId) void reportHarfAgiRecords(next);
      }
      setNewRecord(isNew);
      logRound(reason, reason === 'time' ? HARF_AGI_SECONDS[size] : elapsedSeconds(), isNew);
      setPhase('done');
    },
    [size, userId],
  );

  // ── Hesaba bağlı rekor (ROADMAP #58) ─────────────────────────────────────
  // Bağımlılık `userId` (user NESNESİ değil). Sunucu yavaşsa 2,5 sn sonra cihaz değeriyle devam edilir;
  // cihaz sunucudan ilerideyse (çevrimdışı oynanmışsa) arka planda gönderilir.
  useEffect(() => {
    if (claimHarfAgiFor(userId)) setBest(loadHarfAgi().best);
    if (!userId) return;
    let iptal = false;
    (async () => {
      const server = await Promise.race([
        fetchHarfAgiRecords(),
        new Promise<null>((r) => setTimeout(() => r(null), 2500)),
      ]);
      if (iptal) return;
      const merged = server ? mergeHarfAgiWithServer(server) : loadHarfAgi();
      setBest(merged.best);
      void reportHarfAgiRecords(merged.best);
    })();
    return () => {
      iptal = true;
    };
  }, [userId]);

  // ── Geri sayım ────────────────────────────────────────────────────────────
  // Yalnızca 'play' evresinde ve hiçbir onay penceresi açık değilken akar.
  const running = phase === 'play' && !leaveOpen && !finishOpen;
  useEffect(() => {
    if (!running) return;
    endsAt.current = Date.now() + remaining;
    const id = window.setInterval(() => {
      const left = endsAt.current - Date.now();
      if (left <= 0) {
        window.clearInterval(id);
        setRemaining(0);
        finishRound('time');
      } else {
        setRemaining(left);
      }
    }, 200);
    return () => window.clearInterval(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [running]);

  // Yeni kelime kendi satırının başına yazılır; görünmüyorsa YALNIZCA kutu oraya kayar (`scrollIntoView` değil:
  // o üst kapları da kaydırabilir). Tur bitince liste baştan (en uzunlardan) başlar.
  useEffect(() => {
    const el = listRef.current;
    if (!el) return;
    if (phase === 'done') el.scrollTop = 0;
    const last = found[found.length - 1];
    if (phase !== 'play' || !last) return;
    const w = el.querySelector(`[data-harf-agi-uzunluk="${lengthGroup(last)}"] [data-harf-agi-kelime]`);
    if (!w) return;
    const box = el.getBoundingClientRect();
    const r = w.getBoundingClientRect();
    if (r.top < box.top + 8) el.scrollTop -= box.top + 8 - r.top;
    else if (r.bottom > box.bottom - 8) el.scrollTop += r.bottom - box.bottom + 8;
  }, [found.length, phase]);

  // ── Sürükleme ─────────────────────────────────────────────────────────────
  /** Parmağın altındaki hücre; merkezdeki ~%72'lik dairenin dışı sayılmaz (çapraz geçişte yandaki taş yakalanmasın). */
  const cellAt = (x: number, y: number): number => {
    const el = boardRef.current;
    if (!el) return -1;
    const r = el.getBoundingClientRect();
    const cw = r.width / size;
    const ch = r.height / size;
    const col = Math.floor((x - r.left) / cw);
    const row = Math.floor((y - r.top) / ch);
    if (col < 0 || row < 0 || col >= size || row >= size) return -1;
    const cx = r.left + (col + 0.5) * cw;
    const cy = r.top + (row + 0.5) * ch;
    return Math.hypot(x - cx, y - cy) <= cw * 0.36 ? row * size + col : -1;
  };

  const canPlay = phase === 'play' && !leaveOpen && !finishOpen;

  const onDown = (e: ReactPointerEvent<HTMLDivElement>) => {
    if (!canPlay || dragging.current) return;
    const c = cellAt(e.clientX, e.clientY);
    if (c < 0) return;
    dragging.current = true;
    pointerRef.current = e.pointerId;
    e.currentTarget.setPointerCapture?.(e.pointerId);
    pathRef.current = [c];
    setPath([c]);
  };
  const onMove = (e: ReactPointerEvent<HTMLDivElement>) => {
    if (!dragging.current || e.pointerId !== pointerRef.current) return;
    const c = cellAt(e.clientX, e.clientY);
    if (c < 0) return;
    const next = extendPath(pathRef.current, c, size);
    if (next.length !== pathRef.current.length || next[next.length - 1] !== pathRef.current[pathRef.current.length - 1]) {
      pathRef.current = next;
      setPath(next);
    }
  };
  const onUp = (e: ReactPointerEvent<HTMLDivElement>) => {
    if (!dragging.current || e.pointerId !== pointerRef.current) return;
    dragging.current = false;
    pointerRef.current = null;
    const p = pathRef.current;
    pathRef.current = [];
    setPath([]);
    if (p.length < 2 || phase !== 'play') return;
    const r = judgeWord(letters, p, size, solutions, found);
    if (r.kind === 'ok') {
      setFound((f) => [...f, r.word]);
      flash(`${r.word} +${r.points} puan`, 'ok');
    } else if (r.kind === 'repeat') {
      flash('Zaten buldun', 'info');
    } else if (r.kind === 'short') {
      flash(`En az ${HARF_AGI_MIN_LEN[size]} harf`, 'info');
    } else {
      flash('Sözlükte yok', 'bad');
      setBad(p);
      window.clearTimeout(badTimer.current);
      badTimer.current = window.setTimeout(() => setBad([]), 400);
    }
  };

  // ── Çıkış / bitir / açılış ───────────────────────────────────────────────
  const handleExit = () => {
    if (phase === 'play' && found.length > 0) {
      setLeaveOpen(true);
      return;
    }
    // Kelime yokken onaysız çıkış: tur sürüyorsa 'left' (açılış/sonuç ekranından çıkış ölçülmez).
    if (phase === 'play') logRound('left', elapsedSeconds(), false);
    onExit();
  };
  const confirmLeave = () => {
    logRound('left', elapsedSeconds(), false);
    onExit();
  };
  const startPlaying = () => {
    if (dontShow) saveHarfAgi({ introHidden: true });
    saveHarfAgi({ size });
    startRound(size);
  };
  const openMeaning = (word: string) => {
    setMeaning({ word, data: null, loading: true });
    void fetchMeaning(word).then((data) =>
      setMeaning((m) => (m && m.word === word ? { word, data, loading: false } : m)),
    );
  };

  const leaveRef = useModalA11y(leaveOpen, () => setLeaveOpen(false));
  const finishRef = useModalA11y(finishOpen, () => setFinishOpen(false));

  const score = recordOf(found, size).score;
  const warn = remaining <= HARF_AGI_WARN_SECONDS * 1000;
  const done = phase === 'done';
  const missed = done ? missedWords(solutions, found, Infinity) : [];
  const curWord = path.map((i) => letters[i]).join('');
  const cells = letters.length === size * size ? letters : Array<string>(size * size).fill('');
  const boardMax = size === 4 ? 300 : 330;

  if (loadError) {
    return (
      <div className="min-h-[100dvh] flex flex-col items-center justify-center gap-3 px-6 text-center">
        <p className="text-sm text-text font-sans">Kelime listesi yüklenemedi. Bağlantını kontrol edip tekrar dene.</p>
        <button
          onClick={onExit}
          className="btn-raised-neutral px-4 py-2.5 rounded-md bg-void border border-border text-text text-xs font-bold uppercase tracking-[1px]"
        >
          Geri dön
        </button>
      </div>
    );
  }

  return (
    <div className="h-[100dvh] w-full flex flex-col items-center overflow-hidden" data-harf-agi="">
      {/* Üst şerit: Hamle/Kelime Avı ile AYNI (logo = çıkış, ortada başlık, sağda hesap menüsü). */}
      <div className="w-full max-w-[680px] px-3 pt-1 pb-1.5 grid grid-cols-[1fr_auto_1fr] items-center">
        <button
          onClick={handleExit}
          aria-label="Harf Ağı'ndan çık"
          className="justify-self-start flex items-center leading-none active:opacity-70 transition-opacity min-h-[36px] tap-expand"
        >
          <LogoMark height="clamp(28px, calc(-5.33px + 8.89vw), 36px)" />
        </button>
        <span
          className="font-mono font-bold tracking-[1px] text-text text-center whitespace-nowrap leading-none"
          style={{ fontSize: 'clamp(11px, calc(10vw - 21px), 13px)' }}
        >
          🔠 HARF AĞI
        </span>
        <div className="justify-self-end">
          <UserMenu />
        </div>
      </div>

      <div className="w-full max-w-[680px] px-3">
        <div
          className="bg-panel border border-border rounded-md flex items-center justify-between px-3 py-1"
          style={{ borderLeft: '5px solid #2563EB' }}
        >
          <div className="flex flex-col items-start" data-harf-agi-puan="">
            <span className="text-[10px] text-muted uppercase font-mono">Puan · {size}×{size}</span>
            <span className="font-mono font-bold text-xl leading-none">{score}</span>
            <span className="text-[10px] text-muted font-mono mt-0.5">Rekor {best[size].score}</span>
          </div>
          <div className="text-center">
            <span className="block text-[10px] text-muted uppercase font-mono">Kalan süre</span>
            <span
              data-harf-agi-sure=""
              className={`block font-mono font-bold leading-none ${warn && phase === 'play' ? 'text-red' : 'text-text'}`}
              style={{ fontSize: 34 }}
              aria-live="off"
            >
              {/* Tur başlamadan seçili boyun süresi: boy değişince gösterge de değişir. */}
              {fmt(phase === 'intro' || phase === 'loading' ? HARF_AGI_SECONDS[size] * 1000 : remaining)}
            </span>
          </div>
          <div className="flex items-center gap-0.5">
            {/* BİTİR, Kelime Avı'ndaki PAS'ın yeri (kullanıcı kararı, 15 Ara 2026): puan sayılır. */}
            <button
              onClick={() => setFinishOpen(true)}
              disabled={phase !== 'play'}
              data-harf-agi-bitir=""
              className="btn-raised btn-raised-orange bg-orange text-white rounded-md px-2 min-h-[28px] tap-expand font-mono text-[10px] font-bold tracking-[0.5px] active:scale-[0.97] transition-transform disabled:opacity-35"
            >
              BİTİR
            </button>
            <button
              onClick={handleExit}
              data-harf-agi-cik=""
              className="btn-raised-neutral bg-void border border-border text-text rounded-md px-2 min-h-[28px] tap-expand font-mono text-[10px] font-bold tracking-[0.5px] active:scale-[0.97] transition-transform"
            >
              ÇIK ✕
            </button>
          </div>
        </div>
      </div>

      <main className="w-full max-w-[680px] flex-1 min-h-0 flex flex-col items-center px-3 pb-[max(16px,env(safe-area-inset-bottom))]">
        {/* Tahta. Hücreler arasında `gap` YOK, her hücre kendi dolgusunu taşır: böylece hücre merkezleri
            tam (sütun + 0,5) / boy oranında olur ve hem isabet hesabı hem bağlantı çizgisi ölçüm gerektirmez.
            YATAYDA genişlik yüksekliğe bağlanır (sabit kısımlar ≈ 300 px). */}
        <div
          ref={boardRef}
          onPointerDown={onDown}
          onPointerMove={onMove}
          onPointerUp={onUp}
          onPointerCancel={onUp}
          data-harf-agi-tahta=""
          role="grid"
          aria-label={`${size}×${size} harf tahtası`}
          className={`relative grid w-full mt-3 select-none transition-opacity ${done ? 'opacity-45' : ''}`}
          style={{
            gridTemplateColumns: `repeat(${size}, minmax(0, 1fr))`,
            maxWidth: `min(${boardMax}px, max(200px, calc(100dvh - 330px)))`,
            touchAction: 'none',
            WebkitUserSelect: 'none',
          }}
        >
          {cells.map((ch, i) => {
            const on = path.includes(i);
            const isBad = bad.includes(i);
            return (
              <div key={i} role="gridcell" className="aspect-square p-[3px]">
                <div
                  data-harf-agi-hucre={i}
                  className={`w-full h-full rounded-[10px] border-[1.5px] border-b-[3px] flex items-center justify-center font-tile font-extrabold leading-none ${
                    isBad
                      ? 'bg-red border-red text-white'
                      : on
                        ? 'bg-accent border-accent text-white'
                        : 'bg-tile-bg border-tile-border text-tile-letter'
                  }`}
                  style={{ fontSize: size === 4 ? 'clamp(22px, 8vw, 32px)' : 'clamp(18px, 6.4vw, 27px)', WebkitTextStrokeWidth: '0.35px' }}
                >
                  {ch}
                </div>
              </div>
            );
          })}
          {path.length > 1 && (
            <svg
              className="absolute inset-0 w-full h-full pointer-events-none"
              viewBox={`0 0 ${size} ${size}`}
              preserveAspectRatio="none"
              aria-hidden
            >
              <polyline
                points={path.map((i) => `${(i % size) + 0.5},${Math.floor(i / size) + 0.5}`).join(' ')}
                fill="none"
                stroke="#F2650F"
                strokeOpacity={0.6}
                strokeWidth={0.12}
                strokeLinecap="round"
                strokeLinejoin="round"
              />
            </svg>
          )}
        </div>

        {done ? (
          // Sonuç: pencere YOK (Kelime Avı ile aynı) — satır (sonuç + YENİ TUR ›) tahtanın altında.
          <div className="w-full flex items-center justify-between gap-2 mt-2.5" style={{ maxWidth: boardMax }} data-harf-agi-sonuc="">
            <span className="text-[13px] font-bold font-sans text-text flex items-center gap-1.5 flex-wrap" role="status">
              {endReason === 'time' ? 'Süre doldu!' : 'Tur bitti!'} {found.length} kelime · {score} puan
              {newRecord && (
                <span className="bg-amber-100 text-amber-800 border border-amber-300 text-[10px] px-2 py-0.5 rounded-full whitespace-nowrap" data-harf-agi-rekor="">
                  YENİ REKOR! 🎉
                </span>
              )}
            </span>
            <button
              onClick={() => startRound(size)}
              data-harf-agi-yeni-tur=""
              className="btn-raised btn-raised-orange shrink-0 bg-orange text-white rounded-md px-3 py-1.5 text-[11px] font-bold tracking-[0.5px] font-sans active:scale-[0.97] transition-transform"
            >
              YENİ TUR ›
            </button>
          </div>
        ) : (
          // Sürüklenen kelime ya da son sonucun kısa mesajı.
          <div className="h-8 mt-1.5 flex items-center justify-center font-sans" role="status" aria-live="polite">
            {curWord ? (
              <span className="font-mono font-bold text-lg tracking-[2px] text-text">{curWord}</span>
            ) : note ? (
              <span className={`text-xs ${note.tone === 'ok' ? 'text-accent font-bold' : note.tone === 'bad' ? 'text-red' : 'text-muted'}`}>
                {note.text}
              </span>
            ) : phase === 'play' ? (
              <span className="text-xs text-muted">Komşu harfleri sürükle, parmağını kaldır</span>
            ) : null}
          </div>
        )}

        {/* Bulunan kelimeler kutusu, harf sayısına göre gruplu (kullanıcı kararı, 2 Oca 2027). ⚠ Oyunda bir satır
            ancak o uzunlukta ilk kelime BULUNUNCA çıkar ve hiçbir yerde adet yazmaz: boş satır ya da sayı, tahtada
            uzun kelime olup olmadığını ele verirdi. Sonuçta mavi = bulunan, gri = kaçırılan (tamamı), linkli. */}
        <div
          ref={listRef}
          data-harf-agi-kelimeler=""
          className={`w-full flex-1 bg-panel border border-border rounded-lg px-3 py-2 overflow-y-auto text-[13px] font-sans leading-[1.6] ${
            done ? 'min-h-[96px] mt-2.5' : 'min-h-[76px] max-h-[220px]'
          }`}
          style={{ maxWidth: boardMax }}
        >
          <span className="block text-[10px] text-muted uppercase font-mono">
            Bulunanlar ({found.length}){missed.length > 0 ? ` · gri: kaçırdıkların (${missed.length})` : ''}
          </span>
          {found.length === 0 && (
            <span className="text-xs text-muted">{done ? 'Bu turda kelime bulamadın.' : 'Henüz kelime yok.'}</span>
          )}
          {LENGTH_GROUPS.map((n) => {
            // En son bulunan satırın başında; kaçırılanlar (yalnız sonuçta) bulunanların ardında.
            const mine = found.filter((w) => lengthGroup(w) === n).reverse();
            const words = [...mine, ...missed.filter((w) => lengthGroup(w) === n)];
            if (words.length === 0) return null;
            return (
              <div
                key={n}
                data-harf-agi-uzunluk={n}
                className={`flex gap-2 ${done ? 'py-1 border-b border-border last:border-b-0 leading-[19px]' : 'leading-[20px]'}`}
              >
                <span className="w-[52px] whitespace-nowrap shrink-0 font-mono text-[11px] text-muted">
                  {n === 8 ? '8+' : n} harf
                </span>
                <span className="min-w-0 text-muted">
                  {words.map((w, i) => {
                    const isMissed = i >= mine.length;
                    const tone = isMissed ? 'text-muted font-medium' : 'text-accent font-bold';
                    return (
                      // Virgül kelimeye yapışık (`nowrap`): yoksa düğmeden sonra kırılıp satır başına düşüyordu.
                      <Fragment key={w}>
                        {i > 0 && ' '}
                        <span className="whitespace-nowrap">
                          {done ? (
                            <button
                              onClick={() => openMeaning(w)}
                              data-harf-agi-kelime={w}
                              data-harf-agi-kacirilan={isMissed ? '' : undefined}
                              className={`bg-transparent border-0 p-0 font-sans text-[13px] active:opacity-70 ${tone}`}
                            >
                              {w}
                            </button>
                          ) : (
                            <span data-harf-agi-kelime={w} className={tone}>
                              {w}
                            </span>
                          )}
                          {i < words.length - 1 && ','}
                        </span>
                      </Fragment>
                    );
                  })}
                </span>
              </div>
            );
          })}
        </div>
      </main>

      {phase === 'loading' && (
        <div className="fixed inset-0 z-[150] flex items-center justify-center text-sm text-muted font-sans" aria-live="polite">
          Hazırlanıyor…
        </div>
      )}

      {phase === 'intro' && (
        // Kelime Avı ile AYNI kabuk/akış: ✕ / Escape / dışarı tıklama = Vazgeç. "Bir daha gösterme"
        // işaretliyse madde listesi çıkmaz, BOY SEÇİCİ yine görünür, oyun kendiliğinden BAŞLAMAZ.
        <Modal title={<span className="inline-flex items-center gap-2"><span aria-hidden>🔠</span>Harf Ağı</span>} onClose={onExit}>
          <div data-harf-agi-intro="">
            <p className="text-sm text-text font-sans leading-relaxed m-0 mb-2">
              <b>{HARF_AGI_SECONDS[size] / 60} dakikada tahtadaki kelimeleri bul!</b>
            </p>
            {!introCompact && (
              <ul className="text-xs text-muted font-sans mb-3" style={{ listStyle: 'disc', paddingLeft: 18 }}>
                {introPoints(size).map((t, i) => (
                  <li key={i}>{t}</li>
                ))}
              </ul>
            )}
            <div className="grid grid-cols-2 gap-2 mb-3" role="radiogroup" aria-label="Tahta boyu">
              {HARF_AGI_SIZES.map((s) => (
                <button
                  key={s}
                  role="radio"
                  aria-checked={size === s}
                  onClick={() => setSize(s)}
                  data-harf-agi-boy={s}
                  className={`rounded-md border-[1.5px] py-2 font-sans font-bold text-sm active:scale-[0.97] transition-transform ${
                    size === s ? 'border-accent text-accent bg-bg' : 'border-border text-text bg-void'
                  }`}
                >
                  {s}×{s}
                  <span className="block text-[10px] font-mono font-normal text-muted">
                    Rekor {best[s].score > 0 ? best[s].score : '—'}
                  </span>
                </button>
              ))}
            </div>
            <PointTable size={size} />
            {!introCompact && (
              <label className="flex items-center gap-2 text-xs font-sans mb-3">
                <input type="checkbox" checked={dontShow} onChange={(e) => setDontShow(e.target.checked)} style={{ width: 16, height: 16 }} />
                Bir daha gösterme
              </label>
            )}
            <div className="flex gap-2">
              <button onClick={onExit} className={BTN_CANCEL}>
                Vazgeç
              </button>
              <button onClick={startPlaying} data-harf-agi-basla="" className={BTN_OR}>
                Başla
              </button>
            </div>
          </div>
        </Modal>
      )}

      {finishOpen && (
        <div className="fixed inset-0 z-[200] flex items-center justify-center px-4 bg-[rgba(15,23,42,0.5)]">
          <div ref={finishRef} role="dialog" aria-modal="true" aria-label="Bitirme onayı" tabIndex={-1} className={DIALOG}>
            <p className="text-base font-bold text-text font-sans">Tur bitsin mi?</p>
            <p className="text-sm text-text font-sans leading-relaxed">
              Puanın sayılır: <strong>{score}</strong> puan, {found.length} kelime.
            </p>
            <div className="flex gap-2 mt-1">
              <button onClick={() => setFinishOpen(false)} className={BTN_CANCEL}>
                Devam
              </button>
              <button
                onClick={() => {
                  setFinishOpen(false);
                  finishRound('finish');
                }}
                data-harf-agi-bitir-onay=""
                className={BTN_OR}
              >
                Bitir
              </button>
            </div>
          </div>
        </div>
      )}

      {leaveOpen && (
        <div className="fixed inset-0 z-[200] flex items-center justify-center px-4 bg-[rgba(15,23,42,0.5)]">
          <div ref={leaveRef} role="dialog" aria-modal="true" aria-label="Çıkış onayı" tabIndex={-1} className={DIALOG}>
            <p className="text-base font-bold text-text font-sans">Çıkmak istiyor musun?</p>
            <p className="text-sm text-text font-sans leading-relaxed">
              Çıkarsan bu tur sayılmaz (<strong>{score}</strong> puan). Rekorun ({best[size].score}) korunur.
            </p>
            <div className="flex gap-2 mt-1">
              <button onClick={() => setLeaveOpen(false)} className={BTN_CANCEL}>
                Devam
              </button>
              <button
                onClick={confirmLeave}
                className="btn-raised flex-1 py-2.5 rounded-md bg-accent text-white text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Çık
              </button>
            </div>
          </div>
        </div>
      )}

      {meaning && (
        <MeaningModal
          entries={[{ word: meaning.word, data: meaning.data, loading: meaning.loading }]}
          onClose={() => setMeaning(null)}
        />
      )}
    </div>
  );
}
