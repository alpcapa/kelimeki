import { useEffect } from "react";
import { TurnTriangle } from "./LiveGamesTab";

// Kelimeki — Setup'taki "Hamle Avı" girişi (3 Kasım 2026, ROADMAP #48).
//
// Yerleşim kararı (kullanıcı, 3 Kasım): Hamle Avı Setup'ta HER görünümde
// (misafir formu, girişli liste, misafirin devam eden oyunu) en ÜSTTE, kendi
// geniş satırında durur ve "Ya da bir oyun kur" ayırıcısıyla oyun kurma
// bölümünden ayrılır. Sebep: Zorluk seçicisinin yanında dururken Kolay/Normal/Zor'a bağlıymış
// gibi okunuyordu (Hamle Avı'nda rakip yok). 2/3+1/3 yan yana düzen denendi ve elendi.
// 12 Aralık 2026: Setup ana sayfası yeniden düzenlendi — iki mini oyun artık
// "Ya da bir mini oyun dene" ayırıcısının ALTINDA, ana sayfada ve iki asıl oyun
// kartının (`SetupModeCards`) ardından; ayırıcı oraya taşındı. Mini oyunlar
// yalnızca ana sayfada görünür (alt ekranlarda yok).
// 15 Aralık 2026 (kullanıcı, ROADMAP #57): Hamle Avı "Kelimeki oyna" bölümüne, "Arkadaşınla Canlı"
// kartının ALTINA taşındı — *"o kelimeki oyun formatında, diğerleri farklı"*. Bu yüzden iki düğme
// ayrı bileşen: `HamleAviButton` `SetupModeCards` içinde, `KelimeAviButton` mini oyun ayırıcısının altında.
// 🎯 simgesi kullanıcı onaylı. İkon kabı `SetupModeCards`taki emoji kabıyla AYNI (`w-7` + ~26 px): küçükken başlıklar hizasızdı (12 Ara 2026). "YENİ" balonu HEP görünür (kullanıcı, 3 Kasım 2026:
// "Şimdi hep kalsın") — önce bir kez açılınca kalkıyordu, kaldırıldı; ileride süreli/
// kullanıma bağlı bir kural istenirse karar kaydı product-backlog.md'de.
export function HamleAviButton({ onOpen }: { onOpen: () => void }) {
  // Bulmaca bankası (~700 KB) lazy parça: giriş anında inmeye başlarsa tahta, ekran açıldıktan sonra
  // bir süre BOŞ görünüyordu (kullanıcı, 7 Aralık 2026). Düğme ekrana gelince boşta ısıtılır; aynı
  // `import()` belirteci olduğundan `HamleAvi` içindeki çağrı hazır parçayı alır. Hata sessiz geçer.
  useEffect(() => {
    const warm = () => void import("../data/hamleAviBank.json").catch(() => undefined);
    const w = window as Window & { requestIdleCallback?: (cb: () => void) => number; cancelIdleCallback?: (id: number) => void };
    if (w.requestIdleCallback) {
      const id = w.requestIdleCallback(warm);
      return () => w.cancelIdleCallback?.(id);
    }
    const t = window.setTimeout(warm, 1500);
    return () => window.clearTimeout(t);
  }, []);
  return (
    <button
      onClick={onOpen}
      data-hamle-avi-buton=""
      className="relative w-full btn-raised-neutral bg-panel text-text border border-border min-h-[56px] rounded-md font-sans font-bold flex items-center justify-between px-4 active:scale-[0.97] transition-transform"
    >
      <span
        className="absolute -top-2 -right-1 bg-red text-white text-[9px] px-1.5 py-0.5 rounded-full tracking-[0.5px]"
        data-hamle-avi-yeni=""
      >
        YENİ
      </span>
      <span className="flex items-center gap-3">
        <span className="w-7 flex justify-center text-[26px] leading-none" aria-hidden>
          🎯
        </span>
        <span className="flex flex-col items-start leading-tight">
          <span className="text-sm uppercase tracking-[0.5px]">Hamle Avı</span>
          <span className="text-[10px] text-muted font-mono normal-case font-normal">
            3 dakikada en iyi hamleyi bul!
          </span>
        </span>
      </span>
      {/* "SIRA SENDE"nin yanındaki oynat üçgeninin AYNISI (28 Kas 2026, kullanıcı:
          `›` yerine) — `TurnTriangle`, marjinsiz. Port ikizi `TurnTriangleBox`. */}
      <TurnTriangle inline={false} />
    </button>
  );
}

// Kelime Avı (11 Aralık 2026, ROADMAP #54): ana sayfada "Ya da bir mini oyun dene" ayırıcısının altında.
export function KelimeAviButton({ onOpen }: { onOpen: () => void }) {
  return (
    <button
      onClick={onOpen}
      data-kelime-avi-buton=""
      className="relative w-full btn-raised-neutral bg-panel text-text border border-border min-h-[56px] rounded-md font-sans font-bold flex items-center justify-between px-4 active:scale-[0.97] transition-transform"
    >
      <span className="absolute -top-2 -right-1 bg-red text-white text-[9px] px-1.5 py-0.5 rounded-full tracking-[0.5px]">
        YENİ
      </span>
      <span className="flex items-center gap-3">
        <span className="w-7 flex justify-center text-[26px] leading-none" aria-hidden>
          🔎
        </span>
        <span className="flex flex-col items-start leading-tight">
          <span className="text-sm uppercase tracking-[0.5px]">Kelime Avı</span>
          <span className="text-[10px] text-muted font-mono normal-case font-normal">
            5 dakikada 5 harfli kelimeyi bul!
          </span>
        </span>
      </span>
      <TurnTriangle inline={false} />
    </button>
  );
}

// Harf Ağı (15 Aralık 2026, ROADMAP #57): Kelime Avı'nın altında, aynı kart. "YENİ" balonu hepsinde
// kalır (kullanıcı, 15 Ara 2026: "hepsinde kalsın şimdilik").
export function HarfAgiButton({ onOpen }: { onOpen: () => void }) {
  return (
    <button
      onClick={onOpen}
      data-harf-agi-buton=""
      className="relative w-full btn-raised-neutral bg-panel text-text border border-border min-h-[56px] rounded-md font-sans font-bold flex items-center justify-between px-4 active:scale-[0.97] transition-transform"
    >
      <span className="absolute -top-2 -right-1 bg-red text-white text-[9px] px-1.5 py-0.5 rounded-full tracking-[0.5px]">
        YENİ
      </span>
      <span className="flex items-center gap-3">
        <span className="w-7 flex justify-center text-[26px] leading-none" aria-hidden>
          🔠
        </span>
        <span className="flex flex-col items-start leading-tight">
          <span className="text-sm uppercase tracking-[0.5px]">Harf Ağı</span>
          <span className="text-[10px] text-muted font-mono normal-case font-normal">
            5 dakikada tahtadaki kelimeleri bul!
          </span>
        </span>
      </span>
      <TurnTriangle inline={false} />
    </button>
  );
}
