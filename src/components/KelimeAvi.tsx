// Kelimeki — "Kelime Avı" ekranı (11 Aralık 2026, ROADMAP #54).
//
// 5 harfli gizli kelimeyi 6 hamlede ve 5 dakikada bul; bulursan seri +1, bulamazsan seri 0.
// Hamle Avı'nın kardeşi: aynı üst şerit/kart düzeni, aynı tanıtım penceresi + "bir daha gösterme"
// ile kısa "Başla" penceresi. Kurallar `utils/kelimeAvi.ts`'te; burada yalnızca çizim + akış.
//
// ⚠ YALITIM (Hamle Avı/tanıtımla aynı): kayıt, bulut kaydı, `logGameStart`, `games` satırı, k-lig,
// istatistik, terk cezası ÇALIŞMAZ. Motora ve sunucuya DOKUNMAZ — rekor yalnızca cihazda
// (`kelimeAviStore`). Sunucu kaydı/sıralama ilk ölçümden sonra (ROADMAP #54).
// ⚠ Sanal klavye BİLEREK özel: sistem klavyesi hiç açılmaz (i/İ-ı/I, tahtayı itme, iOS zoom);
// masaüstünde fiziksel klavye de aynı yoldan girer (`keyToLetter`).
import type { ReactNode } from 'react';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { isWordSetReady, getWordSet, preloadWordSet } from '../data/wordSetLoader';
import { setActivelyPlaying } from '../lib/pwa';
import { fetchMeaning } from '../lib/api';
import type { WordMeaning } from '../lib/database.types';
import { useModalA11y } from '../hooks/useModalA11y';
import { trLower, trUpper } from '../utils/turkish';
import {
  KELIME_AVI_KEY_ROWS,
  KELIME_AVI_LENGTH,
  KELIME_AVI_MAX_GUESSES,
  KELIME_AVI_SECONDS,
  KELIME_AVI_WARN_SECONDS,
  NEW_RUN,
  bestAfter,
  buildPool,
  evaluateGuess,
  guessProblem,
  keyToLetter,
  mergeKeyStates,
  onFound,
  onMissed,
  onPass,
  pickAnswer,
  type LetterState,
  type RunState,
} from '../utils/kelimeAvi';
import { claimKelimeAviFor, loadKelimeAvi, mergeKelimeAviWithServer, saveKelimeAvi } from '../utils/kelimeAviStore';
import { LogoMark } from './LogoMark';
import { MeaningModal } from './MeaningModal';
import { Modal } from './Modal';
import { UserMenu } from './UserMenu';
import { funnelKelimeAvi } from '../utils/funnelEvents';
import { fetchKelimeAviRecord, logKelimeAviEvent, reportKelimeAviRecord, type KelimeAviResult } from '../lib/kelimeAviApi';

type Phase = 'loading' | 'intro' | 'play' | 'found' | 'missed';

interface Guess {
  word: string;
  res: LetterState[];
}

const CELL_STYLE: Record<LetterState, string> = {
  ok: 'bg-accent border-accent text-white',
  near: 'bg-orange border-orange text-white',
  no: 'bg-[#C9D0DA] border-[#C9D0DA] text-muted',
};
const KEY_STYLE: Record<LetterState, string> = {
  ok: 'bg-accent border-accent text-white',
  near: 'bg-orange border-orange text-white',
  no: 'bg-[#C9D0DA] border-[#C9D0DA] text-[#8A93A3]',
};

const INTRO_POINTS: ReactNode[] = [
  <>
    <b className="text-accent">Mavi</b> - Harf doğru yerde. <b className="text-orange">Turuncu</b> - Harf başka yerde. Gri - Harf
    kelimede yok.
  </>,
  'Bulursan seri uzar, bilemezsen seri biter.',
  'Her seride 2 pas hakkın var; pas seriyi bozmaz.',
  'k-lig puanını etkilemez.',
];

const fmt = (ms: number) => {
  const s = Math.max(0, Math.ceil(ms / 1000));
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;
};

export function KelimeAvi({ onExit, userId }: { onExit: () => void; userId?: string | null }) {
  // Cihaz rekoru bu oturuma bağlanır — `best`in ilk okumasından ÖNCE (ROADMAP #58). Bkz. `claimKelimeAviFor`.
  useState(() => claimKelimeAviFor(userId));
  const [phase, setPhase] = useState<Phase>('loading');
  const [ready, setReady] = useState(isWordSetReady());
  const [loadError, setLoadError] = useState(false);
  const [run, setRun] = useState<RunState>(NEW_RUN);
  const [best, setBest] = useState(() => loadKelimeAvi().best);
  const [answer, setAnswer] = useState('');
  const [guesses, setGuesses] = useState<Guess[]>([]);
  const [cur, setCur] = useState('');
  const [keyStates, setKeyStates] = useState<Record<string, LetterState>>({});
  const [remaining, setRemaining] = useState(KELIME_AVI_SECONDS * 1000);
  const [note, setNote] = useState<string | null>(null);
  const [leaveOpen, setLeaveOpen] = useState(false);
  const [passOpen, setPassOpen] = useState(false);
  // Sonuçta cevabın TDK anlamı tahta ile klavye arasında gösterilir (kullanıcı, 11 Ara 2026).
  const [meaning, setMeaning] = useState<{ data: WordMeaning | null; loading: boolean }>({ data: null, loading: false });
  const [meaningOpen, setMeaningOpen] = useState(false);
  const [dontShow, setDontShow] = useState(false);
  const [introCompact, setIntroCompact] = useState(false);
  const endsAt = useRef(0);
  // Geri sayım aralığı `[running]`a bağlı ve kurulduğu andaki `guesses`ı yakalıyor; tahmin girmek
  // `running`i değiştirmediğinden süre dolunca yazılan `missed` olayı bayat sayıyı (pratikte 0)
  // taşıyordu (HA2-B1, 17 Ara 2026). Sayı ref'ten okunur — `HarfAgi.tsx`in `foundRef` deseni.
  const guessesRef = useRef<Guess[]>(guesses);
  guessesRef.current = guesses;
  const recentRef = useRef<string[]>(loadKelimeAvi().recent);
  const noteTimer = useRef<number | undefined>(undefined);
  // Ölçüm (#56): her tur için TEK sonuç olayı. Bayrak yeni kelimede (`loadNext`) ve başlatmada sıfırlanır.
  const loggedRound = useRef(false);
  const logRound = (result: KelimeAviResult, guessCount: number, seconds: number, streakBefore: number) => {
    if (loggedRound.current) return;
    loggedRound.current = true;
    void logKelimeAviEvent(result, guessCount, seconds, streakBefore);
  };
  /** Duraklatılmış (onay penceresi açık) turda `remaining` durur; akarken `endsAt` kesindir. */
  const elapsedSeconds = () => KELIME_AVI_SECONDS - Math.max(0, remaining) / 1000;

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

  const pool = useMemo(() => (ready ? buildPool(getWordSet()) : []), [ready]);

  /** Yeni cevap seçer ve tahtayı sıfırlar; `skipIntro` ise süre hemen başlar. */
  const loadNext = useCallback(
    (skipIntro: boolean) => {
      const next = trUpper(pickAnswer(pool, recentRef.current));
      recentRef.current = [...recentRef.current, trLower(next)].slice(-100);
      saveKelimeAvi({ recent: recentRef.current });
      setAnswer(next);
      setGuesses([]);
      setCur('');
      setKeyStates({});
      setNote(null);
      setRemaining(KELIME_AVI_SECONDS * 1000);
      loggedRound.current = false;
      if (skipIntro) {
        endsAt.current = Date.now() + KELIME_AVI_SECONDS * 1000;
        setPhase('play');
      } else {
        setIntroCompact(!!loadKelimeAvi().introHidden);
        setPhase('intro');
      }
    },
    [pool],
  );

  useEffect(() => {
    if (ready && phase === 'loading' && pool.length > 0) loadNext(false);
  }, [ready, phase, pool, loadNext]);

  // Servis çalışanı güncellemesi bir kelime sürerken sayfayı yeniden YÜKLEMESİN (Hamle Avı ile aynı).
  useEffect(() => {
    setActivelyPlaying(phase === 'play');
    return () => setActivelyPlaying(false);
  }, [phase]);

  // Kelime bitince (bulundu/bulunamadı) cevabın anlamı yüklenir; yeni kelimede sıfırlanır.
  const done = phase === 'found' || phase === 'missed';
  useEffect(() => {
    if (!done || !answer) {
      setMeaning({ data: null, loading: false });
      setMeaningOpen(false);
      return;
    }
    let cancelled = false;
    setMeaning({ data: null, loading: true });
    void fetchMeaning(answer).then((data) => {
      if (!cancelled) setMeaning({ data, loading: false });
    });
    return () => {
      cancelled = true;
    };
  }, [done, answer]);

  const flash = (text: string) => {
    setNote(text);
    window.clearTimeout(noteTimer.current);
    noteTimer.current = window.setTimeout(() => setNote(null), 1800);
  };
  useEffect(() => () => window.clearTimeout(noteTimer.current), []);

  /** Kelime bitti: bulundu mu bulunamadı mı — seri/rekor güncellenir, cihaza yazılır. */
  const finish = useCallback(
    (found: boolean, guessCount: number) => {
      if (found) {
        const elapsed = KELIME_AVI_SECONDS - Math.max(0, endsAt.current - Date.now()) / 1000;
        logRound('found', guessCount, elapsed, run.streak);
        const nextRun = onFound(run, guessCount, elapsed);
        const nextBest = bestAfter(best, nextRun);
        setRun(nextRun);
        setBest(nextBest);
        saveKelimeAvi({ best: nextBest });
        if (userId && nextBest !== best) void reportKelimeAviRecord(nextBest);
        setPhase('found');
      } else {
        logRound('missed', guessCount, KELIME_AVI_SECONDS - Math.max(0, endsAt.current - Date.now()) / 1000, run.streak);
        setRun(onMissed());
        setPhase('missed');
      }
    },
    [run, best, userId],
  );

  // ── Hesaba bağlı rekor (ROADMAP #58) ─────────────────────────────────────
  // Bağımlılık `userId` (user NESNESİ değil). Sunucu yavaşsa 2,5 sn sonra cihaz değeriyle devam edilir;
  // cihaz sunucudan ilerideyse (çevrimdışı oynanmışsa) arka planda gönderilir.
  useEffect(() => {
    if (claimKelimeAviFor(userId)) setBest(loadKelimeAvi().best);
    if (!userId) return;
    let iptal = false;
    (async () => {
      const server = await Promise.race([
        fetchKelimeAviRecord(),
        new Promise<null>((r) => setTimeout(() => r(null), 2500)),
      ]);
      if (iptal) return;
      const merged = server ? mergeKelimeAviWithServer(server) : loadKelimeAvi();
      setBest(merged.best);
      void reportKelimeAviRecord(merged.best);
    })();
    return () => {
      iptal = true;
    };
  }, [userId]);

  // ── Geri sayım ────────────────────────────────────────────────────────────
  // Yalnızca 'play' evresinde ve hiçbir onay penceresi açık değilken akar; durunca kalan süre
  // `remaining`de saklanır, devam edince oradan sürer.
  const running = phase === 'play' && !leaveOpen && !passOpen;
  useEffect(() => {
    if (!running) return;
    endsAt.current = Date.now() + remaining;
    const id = window.setInterval(() => {
      const left = endsAt.current - Date.now();
      if (left <= 0) {
        window.clearInterval(id);
        setRemaining(0);
        finish(false, guessesRef.current.length);
      } else {
        setRemaining(left);
      }
    }, 200);
    return () => window.clearInterval(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [running]);

  // ── Giriş ─────────────────────────────────────────────────────────────────
  const typeLetter = useCallback(
    (ch: string) => {
      if (phase !== 'play' || leaveOpen || passOpen) return;
      setCur((c) => (c.length < KELIME_AVI_LENGTH ? c + ch : c));
    },
    [phase, leaveOpen, passOpen],
  );
  const backspace = useCallback(() => {
    if (phase !== 'play' || leaveOpen || passOpen) return;
    setCur((c) => c.slice(0, -1));
  }, [phase, leaveOpen, passOpen]);
  const submit = useCallback(() => {
    if (phase !== 'play' || leaveOpen || passOpen) return;
    const problem = guessProblem(cur, getWordSet());
    if (problem) {
      flash(problem);
      return;
    }
    const res = evaluateGuess(cur, answer);
    const next = [...guesses, { word: cur, res }];
    setGuesses(next);
    setKeyStates((k) => mergeKeyStates(k, cur, res));
    setCur('');
    if (res.every((r) => r === 'ok')) finish(true, next.length);
    else if (next.length >= KELIME_AVI_MAX_GUESSES) finish(false, next.length);
  }, [phase, leaveOpen, passOpen, cur, answer, guesses, finish]);

  // Fiziksel klavye (masaüstü): aynı yol, aynı doğrulama.
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.ctrlKey || e.metaKey || e.altKey) return;
      if (e.key === 'Enter') {
        e.preventDefault();
        submit();
      } else if (e.key === 'Backspace') {
        e.preventDefault();
        backspace();
      } else {
        const l = keyToLetter(e.key);
        if (l) typeLetter(l);
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [submit, backspace, typeLetter]);

  // ── Çıkış / pas / tanıtım ────────────────────────────────────────────────
  const handleExit = () => {
    if (phase === 'play' && run.streak > 0) {
      setLeaveOpen(true);
      return;
    }
    // Seri yokken onaysız çıkış: tur sürüyorsa 'left' (intro/sonuç ekranından çıkış ölçülmez).
    if (phase === 'play') logRound('left', guesses.length, elapsedSeconds(), run.streak);
    onExit();
  };
  const confirmLeave = () => {
    // Çıkış seriyi sıfırlar; rekor zaten cihazda.
    logRound('left', guesses.length, elapsedSeconds(), run.streak);
    setRun(onMissed());
    onExit();
  };
  const confirmPass = () => {
    logRound('pass', guesses.length, elapsedSeconds(), run.streak);
    setRun((r) => onPass(r));
    setPassOpen(false);
    loadNext(true);
  };
  const leaveIntro = () => onExit();
  const startPlaying = () => {
    if (dontShow) saveKelimeAvi({ introHidden: true });
    endsAt.current = Date.now() + KELIME_AVI_SECONDS * 1000;
    loggedRound.current = false;
    setPhase('play');
    // Huni v2 `kelime_avi` (gizlilik (11)): cihaz başına ilk başlatma.
    funnelKelimeAvi();
  };

  const leaveRef = useModalA11y(leaveOpen, () => setLeaveOpen(false));
  const passRef = useModalA11y(passOpen, () => setPassOpen(false));

  const warn = remaining <= KELIME_AVI_WARN_SECONDS * 1000;
  const rows = Array.from({ length: KELIME_AVI_MAX_GUESSES }, (_, i) => {
    if (i < guesses.length) return { letters: [...guesses[i].word], res: guesses[i].res };
    if (i === guesses.length && phase === 'play') return { letters: [...cur], res: null };
    return { letters: [], res: null };
  });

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
    <div className="min-h-[100dvh] w-full flex flex-col items-center overflow-x-hidden" data-kelime-avi="">
      {/* Üst şerit: Hamle Avı ile AYNI (logo = çıkış, ortada başlık, sağda hesap menüsü). */}
      <div className="w-full max-w-[680px] px-3 pt-1 pb-1.5 grid grid-cols-[1fr_auto_1fr] items-center">
        <button
          onClick={handleExit}
          aria-label="Kelime Avı'ndan çık"
          className="justify-self-start flex items-center leading-none active:opacity-70 transition-opacity min-h-[36px] tap-expand"
        >
          <LogoMark height="clamp(28px, calc(-5.33px + 8.89vw), 36px)" />
        </button>
        <span
          className="font-mono font-bold tracking-[1px] text-text text-center whitespace-nowrap leading-none"
          style={{ fontSize: 'clamp(11px, calc(10vw - 21px), 13px)' }}
        >
          🔎 KELİME AVI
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
          <div className="flex flex-col items-start" data-kelime-avi-seri="">
            <span className="text-[10px] text-muted uppercase font-mono">Seri</span>
            <span className="font-mono font-bold text-xl leading-none">{run.streak}</span>
            <span className="text-[10px] text-muted font-mono mt-0.5">Rekor {best.streak}</span>
          </div>
          <div className="text-center">
            <span className="block text-[10px] text-muted uppercase font-mono">Kalan süre</span>
            <span
              data-kelime-avi-sure=""
              className={`block font-mono font-bold leading-none ${warn && phase === 'play' ? 'text-red' : 'text-text'}`}
              style={{ fontSize: 34 }}
              aria-live="off"
            >
              {fmt(remaining)}
            </span>
          </div>
          <div className="flex items-center gap-0.5">
            {/* Pas ÇIK'ın yanında (kullanıcı kararı, 11 Ara 2026); kalan hak parantezde. */}
            <button
              onClick={() => setPassOpen(true)}
              disabled={phase !== 'play' || run.passesLeft <= 0}
              data-kelime-avi-pas=""
              className="btn-raised btn-raised-orange bg-orange text-white rounded-md px-2 min-h-[28px] tap-expand font-mono text-[10px] font-bold tracking-[0.5px] active:scale-[0.97] transition-transform disabled:opacity-35"
            >
              PAS ({run.passesLeft})
            </button>
            <button
              onClick={handleExit}
              data-kelime-avi-cik=""
              className="btn-raised-neutral bg-void border border-border text-text rounded-md px-2 min-h-[28px] tap-expand font-mono text-[10px] font-bold tracking-[0.5px] active:scale-[0.97] transition-transform"
            >
              ÇIK ✕
            </button>
          </div>
        </div>
      </div>

      <main className="w-full max-w-[680px] flex-1 flex flex-col items-center px-3">
        {/* Tahta: 6 satır × 5 harf. YATAYDA (iPad/yatay telefon, 12 Ara 2026 kullanıcı: "aşağıya uzuyor, klavye kesiliyor")
            genişlik YÜKSEKLİĞE bağlanır: sabit kalan kısımlar (üst şerit + kart + sonuç + klavye) ≈ 440 px, tahta
            yüksekliği ≈ 1,2 × genişlik; en az 180. Dikey yerleşim DEĞİŞMEZ. Port ikizi: kelime_avi_screen.dart `_boardWidth`. */}
        <div className="grid grid-cols-5 gap-[7px] w-full max-w-[300px] landscape:max-w-[clamp(180px,calc((100dvh_-_440px)_/_1.2),300px)] mt-3" data-kelime-avi-tahta="" role="grid" aria-label="Tahminler">
          {rows.flatMap((row, r) =>
            Array.from({ length: KELIME_AVI_LENGTH }, (_, c) => {
              const ch = row.letters[c] ?? '';
              const state = row.res?.[c];
              const active = phase === 'play' && r === guesses.length && c === cur.length && c < KELIME_AVI_LENGTH;
              return (
                <div
                  key={`${r}-${c}`}
                  role="gridcell"
                  className={`aspect-square rounded-lg border flex items-center justify-center font-sans font-bold text-2xl select-none ${
                    state ? CELL_STYLE[state] : 'bg-panel border-border text-text'
                  } ${active ? 'outline outline-2 outline-accent' : ''}`}
                  style={state ? undefined : { boxShadow: 'inset 2px 2px 5px rgba(163,177,198,0.5), inset -2px -2px 4px rgba(255,255,255,0.85)' }}
                >
                  {ch}
                </div>
              );
            }),
          )}
        </div>

        {done ? (
          // Sonuç: pencere YOK — satır (sonuç + SONRAKİ ›) ve anlam kartı tahta ile klavye arasında.
          <div className="w-full max-w-[300px] mt-2.5" data-kelime-avi-sonuc={phase}>
            <div className="flex items-center justify-between gap-2 mb-2">
              <span className={`text-[13px] font-bold font-sans ${phase === 'found' ? 'text-green' : 'text-red'}`} role="status">
                {phase === 'found' ? `Tebrikler! ${guesses.length}. hamlede buldun 🎯` : 'Bulamadın — serin sıfırlandı'}
              </span>
              <button
                onClick={() => loadNext(true)}
                data-kelime-avi-sonraki=""
                className="btn-raised btn-raised-orange shrink-0 bg-orange text-white rounded-md px-3 py-1.5 text-[11px] font-bold tracking-[0.5px] font-sans active:scale-[0.97] transition-transform"
              >
                SONRAKİ ›
              </button>
            </div>
            <div className="bg-panel border border-border rounded-lg px-3 py-2.5 shadow-raised" data-kelime-avi-anlam="">
              <div className="flex items-baseline gap-2">
                <span className="text-[15px] font-extrabold tracking-[0.5px] text-text font-sans">{answer}</span>
                {meaning.data?.pos && <em className="text-xs text-muted font-sans">{meaning.data.pos}</em>}
              </div>
              {meaning.loading ? (
                <p className="text-xs text-muted font-sans mt-1 mb-0">Anlam yükleniyor…</p>
              ) : meaning.data ? (
                <>
                  <p
                    className="text-[12.5px] leading-[1.45] text-text font-sans mt-1 mb-0"
                    style={{ display: '-webkit-box', WebkitLineClamp: 3, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}
                  >
                    {meaning.data.meanings.join(' · ')}
                  </p>
                  <button
                    onClick={() => setMeaningOpen(true)}
                    className="mt-1 text-[11px] font-semibold text-accent font-sans bg-transparent border-0 p-0 active:opacity-70"
                  >
                    Tümünü gör ›
                  </button>
                </>
              ) : (
                <p className="text-xs text-muted font-sans mt-1 mb-0">Bu kelimenin anlamı bulunamadı.</p>
              )}
            </div>
          </div>
        ) : (
          <>
            <div className="h-5 mt-2 text-center text-xs font-sans" role="status" aria-live="polite">
              {note ? (
                <span className="text-red">{note}</span>
              ) : phase === 'play' ? (
                <span className="text-muted">
                  {guesses.length + 1}. hamle · {KELIME_AVI_LENGTH} harf gir
                </span>
              ) : null}
            </div>
            <div className="flex justify-center gap-3.5 text-[11px] text-muted font-sans mt-1">
          <span><i className="inline-block w-2.5 h-2.5 rounded-[3px] bg-accent mr-1 align-middle" />Doğru yer</span>
          <span><i className="inline-block w-2.5 h-2.5 rounded-[3px] bg-orange mr-1 align-middle" />Başka yerde</span>
          <span><i className="inline-block w-2.5 h-2.5 rounded-[3px] bg-[#C9D0DA] mr-1 align-middle" />Yok</span>
        </div>
          </>
        )}

        {/* 29 harfli Türkçe Q klavye + Sil / Gönder. Sistem klavyesi AÇILMAZ (bkz. dosya başı). */}
        <div className={`mt-auto w-full pt-4 pb-[max(28px,calc(env(safe-area-inset-bottom)+16px))] flex flex-col gap-[7px] select-none transition-opacity ${phase === 'play' ? '' : 'opacity-40 pointer-events-none'}`} data-kelime-avi-klavye="">
          {KELIME_AVI_KEY_ROWS.map((row, i) => (
            // Alt sıra: harf 2 pay, Sil/Gönder 3 pay, iç boşluk YOK → kenarlar orta sırayla hizalı,
            // harfler aynı genişlikte, Sil = Gönder (414 = 11 tuş × 34 + 10 aralık).
            <div key={i} className={`flex justify-center gap-1 ${i === 2 ? 'w-full max-w-[414px] mx-auto' : ''}`}>
              {i === 2 && (
                <button
                  onClick={backspace}
                  aria-label="Sil"
                  data-kelime-avi-sil=""
                  className="touch-manipulation flex-[3] min-w-0 h-11 flex items-center justify-center rounded-md bg-[#FDE8E8] border-[1.5px] border-red text-red active:scale-[0.97] transition-transform"
                >
                  <svg width="28" height="22" viewBox="0 0 30 24" aria-hidden="true">
                    <path d="M9.5 2H27a2 2 0 0 1 2 2v16a2 2 0 0 1-2 2H9.5L1 12z" fill="currentColor" />
                    <path d="M14 7.5l9 9M23 7.5l-9 9" fill="none" stroke="#fff" strokeWidth="2.8" strokeLinecap="round" />
                  </svg>
                </button>
              )}
              {row.map((l) => {
                const st = keyStates[l];
                return (
                  <button
                    key={l}
                    onClick={() => typeLetter(l)}
                    data-kelime-avi-tus={l}
                    className={`btn-raised-neutral touch-manipulation ${i === 2 ? 'flex-[2] min-w-0' : 'flex-1 max-w-[34px]'} h-11 rounded-md border font-sans font-semibold text-[15px] active:scale-[0.97] transition-transform ${
                      st ? KEY_STYLE[st] : 'bg-panel border-border text-text'
                    }`}
                  >
                    {l}
                  </button>
                );
              })}
              {i === 2 && (
                <button
                  onClick={submit}
                  data-kelime-avi-gonder=""
                  className="btn-raised btn-raised-orange touch-manipulation flex-[3] min-w-0 h-11 rounded-md bg-orange border border-orange text-white text-[min(9px,2.3vw)] font-bold uppercase font-sans active:scale-[0.97] transition-transform"
                >
                  Gönder
                </button>
              )}
            </div>
          ))}
        </div>
      </main>

      {phase === 'loading' && (
        <div className="fixed inset-0 z-[150] flex items-center justify-center text-sm text-muted font-sans" aria-live="polite">
          Hazırlanıyor…
        </div>
      )}

      {phase === 'intro' && (
        // Hamle Avı ile AYNI kabuk/akış: ✕ / Escape / dışarı tıklama = Vazgeç. "Bir daha gösterme"
        // işaretliyse madde listesi çıkmaz ama oyun da kendiliğinden BAŞLAMAZ (kısa Başla/Vazgeç kutusu).
        <Modal title={<span className="inline-flex items-center gap-2"><span aria-hidden>🔎</span>Kelime Avı</span>} onClose={leaveIntro}>
          <div data-kelime-avi-intro="">
            <p className={`text-sm text-text font-sans leading-relaxed m-0 ${introCompact ? 'mb-3' : 'mb-2'}`}>
              <b>{KELIME_AVI_SECONDS / 60} dakikada ve {KELIME_AVI_MAX_GUESSES} hamlede kelimeyi bul!</b>
            </p>
            {!introCompact && (
              <>
                <ul className="text-xs text-muted font-sans mb-3" style={{ listStyle: 'disc', paddingLeft: 18 }}>
                  {INTRO_POINTS.map((t, i) => (
                    <li key={i}>{t}</li>
                  ))}
                </ul>
                <label className="flex items-center gap-2 text-xs font-sans mb-3">
                  <input type="checkbox" checked={dontShow} onChange={(e) => setDontShow(e.target.checked)} style={{ width: 16, height: 16 }} />
                  Bir daha gösterme
                </label>
              </>
            )}
            <div className="flex gap-2">
              <button
                onClick={leaveIntro}
                className="btn-raised-neutral flex-1 py-2.5 rounded-md bg-void border border-border text-text text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Vazgeç
              </button>
              <button
                onClick={startPlaying}
                data-kelime-avi-basla=""
                className="btn-raised btn-raised-orange flex-1 py-2.5 rounded-md bg-orange text-white text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Başla
              </button>
            </div>
          </div>
        </Modal>
      )}

      {passOpen && (
        <div className="fixed inset-0 z-[200] flex items-center justify-center px-4 bg-[rgba(15,23,42,0.5)]">
          <div
            ref={passRef}
            role="dialog"
            aria-modal="true"
            aria-label="Pas onayı"
            tabIndex={-1}
            className="w-full max-w-sm bg-panel border border-[#B8C2D1] rounded-2xl shadow-[0_20px_45px_rgba(15,23,42,0.5)] p-6 flex flex-col gap-4 outline-none"
          >
            <p className="text-base font-bold text-text font-sans">Pas geçilsin mi?</p>
            <p className="text-sm text-text font-sans leading-relaxed">
              Kelime değişir, serin bozulmaz. Kalan pas hakkın: <strong>{run.passesLeft}</strong>
            </p>
            <div className="flex gap-2 mt-1">
              <button
                onClick={confirmPass}
                data-kelime-avi-pas-onay=""
                className="btn-raised btn-raised-orange flex-1 py-2.5 rounded-md bg-orange text-white text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Pas
              </button>
              <button
                onClick={() => setPassOpen(false)}
                className="btn-raised-neutral flex-1 py-2.5 rounded-md bg-void border border-border text-text text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Vazgeç
              </button>
            </div>
          </div>
        </div>
      )}

      {leaveOpen && (
        <div className="fixed inset-0 z-[200] flex items-center justify-center px-4 bg-[rgba(15,23,42,0.5)]">
          <div
            ref={leaveRef}
            role="dialog"
            aria-modal="true"
            aria-label="Çıkış onayı"
            tabIndex={-1}
            className="w-full max-w-sm bg-panel border border-[#B8C2D1] rounded-2xl shadow-[0_20px_45px_rgba(15,23,42,0.5)] p-6 flex flex-col gap-4 outline-none"
          >
            <p className="text-base font-bold text-text font-sans">Çıkmak istiyor musun?</p>
            <p className="text-sm text-text font-sans leading-relaxed">
              Çıkarsan serin sıfırlanır (Seri: <strong>{run.streak}</strong>). Rekorun ({best.streak}) korunur.
            </p>
            <div className="flex gap-2 mt-1">
              <button
                onClick={confirmLeave}
                className="btn-raised flex-1 py-2.5 rounded-md bg-accent text-white text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Çık
              </button>
              <button
                onClick={() => setLeaveOpen(false)}
                className="btn-raised-neutral flex-1 py-2.5 rounded-md bg-void border border-border text-text text-xs font-bold uppercase tracking-[1px] active:scale-[0.97] transition-transform"
              >
                Devam
              </button>
            </div>
          </div>
        </div>
      )}

      {meaningOpen && (
        <MeaningModal
          entries={[{ word: answer, data: meaning.data, loading: meaning.loading }]}
          onClose={() => setMeaningOpen(false)}
        />
      )}
    </div>
  );
}
