// Oyun ekranındaki alt buton satırının (Pas Geç · Değiştir · Karıştır · Geri Al · Torba) ikonları
// ve ortak sınıfları: ikon üstte, yazı altta (30 Aralık 2026, kullanıcı seçimi; `docs/decisions/components.md`).
// Üç tüketici: App.tsx · OnlineGameScreen.tsx · HamleAvi.tsx. Port ikizi 1.2.2'de.

export const ACTION_BAR_BTN =
  'flex-1 h-12 px-0.5 flex flex-col items-center justify-center gap-[3px] rounded-md font-sans text-[10px] leading-3 whitespace-nowrap font-bold uppercase tracking-[0.6px] bg-panel text-text border border-border active:scale-[0.97] transition-transform';

const PATHS = {
  pas: (
    <>
      <path d="M5 5l9 7-9 7z" />
      <path d="M18 5v14" />
    </>
  ),
  degistir: <path d="M4 8h14l-3.5-3.5M20 16H6l3.5 3.5" />,
  karistir: (
    <path d="M3 7h3c5 0 7 10 12 10h3M3 17h3c5 0 7-10 12-10h3M18.5 4.5L21 7l-2.5 2.5M18.5 14.5L21 17l-2.5 2.5" />
  ),
  geriAl: (
    <>
      <path d="M9 5L4 10l5 5" />
      <path d="M4 10h10a6 6 0 010 12h-3" transform="translate(0 -2)" />
    </>
  ),
  torba: (
    <>
      <path d="M9.5 8L8 5h8l-1.5 3" />
      <path d="M9.5 8h5c3 2.5 4.5 4.5 4.5 7 0 3-2.5 4-7 4s-7-1-7-4c0-2.5 1.5-4.5 4.5-7z" />
    </>
  ),
};

/** Süs: erişilebilir adı butonun yazısı taşır. */
export function ActionIcon({ name }: { name: keyof typeof PATHS }) {
  return (
    <svg
      aria-hidden="true"
      className="shrink-0 text-accent"
      width="18"
      height="18"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      {PATHS[name]}
    </svg>
  );
}
