import { CountBadge } from "./CountBadge";
import { TurnTriangle } from "./LiveGamesTab";
import { HamleAviButton } from "./HamleAviButton";

// Kelimeki — Setup ANA SAYFASININ iki asıl oyun kartı (12 Aralık 2026).
//
// Neden: Hamle Avı + Kelime Avı eklenince ana sayfa doldu ve asıl Kelimeki
// oyunlarını (Yapay Zeka / Arkadaş sekmeleri + forma) ekranın ortasına itti
// (kullanıcı). Karar: iki sekme, mini oyunlarla AYNI kart biçimine geçti; kart
// kendi ekranını açar (`Setup`: `mainView` "local" | "live"). Ana sayfa yalnızca
// dört karttan oluşur; asıl oyunlar ÜSTTE, mini oyunlar "Ya da bir mini oyun
// dene" ayırıcısının altında. 15 Aralık 2026: Hamle Avı "Kelimeki oyna" bölümüne
// (Arkadaş kartının altına) geçti; ayırıcının altında Kelime Avı kaldı.
//
// Başlıklar kullanıcı onaylı: "Yapay Zekaya Karşı" · "Arkadaşınla Canlı"
// (12 Aralık 2026 ikinci tur; önce "…Karşı Oyna" idi, kısaltıldı). Kart gövdesi `HamleAviButton`
// ile AYNI sınıf dizesi — biri değişirse öteki de.
// İkonlar (12 Aralık 2026, kullanıcı): sistem emojisi — 🤖 / 👫, Hamle Avı'nın 🎯'si ve
// Kelime Avı'nın 🔎'sı gibi. Önce favicon'daki altı çizgili k (`KIcon`) vardı, "çok beğenmedim"
// denip kaldırıldı; çizgi (2D) robot/kişi önerileri de "standart sistem emojisi daha iyi ve renkli"
// diye elendi. Kap `w-7` + 26 px, dört kartta AYNI (başlıklar hizalı). 🧑‍🤝‍🧑 ÖNCE seçilmişti ama iPhone'da
// iki AYNI cinsiyetten kişi çiziyor (kullanıcı ekran görüntüsüyle gösterdi: "dişi erkek olan daha
// iyi sanki") → 👫 (kadın + erkek). Eski "birleşik emoji bölünür" riski de böylece kalktı.
// Rozet: kartın SAĞ ÜSTÜ (eski sekme rozetiyle aynı yer ve `CountBadge`).
// Rozet zinciri anlamı değişmedi: Yapay Zeka = devam eden oyun sayısı;
// Arkadaş = sırası sende + davet + bitişini görmediğin oyun.
const CARD =
  "relative w-full btn-raised-neutral bg-panel text-text border border-border min-h-[56px] rounded-md font-sans font-bold flex items-center justify-between px-4 active:scale-[0.97] transition-transform";

function ModeCard({
  icon,
  title,
  hint,
  badge,
  onClick,
  testId,
}: {
  icon: string;
  title: string;
  hint: string;
  badge: number;
  onClick: () => void;
  testId: string;
}) {
  return (
    <button onClick={onClick} data-setup-mod-karti={testId} className={CARD}>
      {badge > 0 && <CountBadge count={badge} className="absolute -top-1 -right-1" />}
      <span className="flex items-center gap-3">
        <span className="w-7 flex justify-center text-[26px] leading-none" aria-hidden>
          {icon}
        </span>
        <span className="flex flex-col items-start leading-tight text-left">
          <span className="text-sm uppercase tracking-[0.5px]">{title}</span>
          <span className="text-[10px] text-muted font-mono normal-case font-normal">{hint}</span>
        </span>
      </span>
      <TurnTriangle inline={false} />
    </button>
  );
}

// Ortalı metin + iki yanında çizgi (flex-1 h-px). `decorative` = yalnızca ayırıcı, okunmaz.
// Kelimeki mavisi + kalın (`accent` = LOGO_COLOR #2563EB): ana sayfanın iki başlığı (14 Aralık 2026,
// kullanıcı isteği). Başka çağıranı YOK (`BeyinLigiList` kendi yerel `Divider`ını taşıyor).
// ⚠ İki çağrının JSX biçimi (etiket ilk, ardından kapanış) BİLEREK değişmiyor: mobil
// `setup_mode_cards_parity_test` etiketleri kaynaktan regex ile ayrıştırıyor — araya özellik
// eklemek ya da bu yoruma o kalıbı yazmak testi (web CI `parite`) düşürür.
export function Divider({ label, decorative = false }: { label: string; decorative?: boolean }) {
  return (
    <div className="flex items-center gap-2" aria-hidden={decorative || undefined}>
      <div className="flex-1 h-px bg-border" />
      <span className="text-[11px] font-mono font-bold text-accent uppercase">{label}</span>
      <div className="flex-1 h-px bg-border" />
    </div>
  );
}

// Alt ekran başlığı (12 Aralık 2026, kullanıcı: "alt sayfalardaki başlıkları da aynı tarza
// getirmek iyi olabilir"): iki yanında çizgi, ortada başlık — ana sayfadaki ayırıcılarla aynı
// iskelet, ama metin kart başlıklarıyla AYNI (14 px, kalın, büyük harf, `text` rengi) ki
// sayfa başlığı olduğu belli olsun. `<h2>` kalır (ekran okuyucu/test başlık arar).
export function SubScreenTitle({ label }: { label: string }) {
  return (
    <h2 className="flex items-center gap-3 font-sans" style={{ margin: 0 }}>
      <span className="flex-1 h-px bg-border" aria-hidden />
      <span className="text-sm font-bold text-text uppercase tracking-[0.5px] text-center leading-tight">
        {label}
      </span>
      <span className="flex-1 h-px bg-border" aria-hidden />
    </h2>
  );
}

export function SetupModeCards({
  onOpenLocal,
  onOpenLive,
  onOpenHamleAvi,
  localBadge,
  liveBadge,
}: {
  onOpenLocal: () => void;
  onOpenLive: () => void;
  onOpenHamleAvi: () => void;
  localBadge: number;
  liveBadge: number;
}) {
  return (
    <>
      {/* "Kelimeki oyna" başlığı da alttaki ayırıcıyla AYNI çizgili-ortalı biçimde
          (12 Aralık 2026, kullanıcı) — ikisi `Divider`; ekran okuyucu için bu
          başlık okunur kalır, alttaki saf ayırıcı gizlidir. */}
      <Divider label="Kelimeki oyna" />
      <ModeCard
        icon="🤖"
        title="Yapay Zekaya Karşı"
        hint="2 ya da 4 kişilik · Kolay · Normal · Zor"
        badge={localBadge}
        onClick={onOpenLocal}
        testId="yapay-zeka"
      />
      <ModeCard
        icon="👫"
        title="Arkadaşınla Canlı"
        hint="Canlı oyun · davet et, sırayla oyna"
        badge={liveBadge}
        onClick={onOpenLive}
        testId="arkadas"
      />
      {/* Hamle Avı Kelimeki'nin kendi tahtasında oynandığı için asıl oyunlarla aynı bölümde
          (15 Aralık 2026, kullanıcı; ROADMAP #57). */}
      <HamleAviButton onOpen={onOpenHamleAvi} />
      <Divider label="Ya da bir mini oyun dene" decorative />
    </>
  );
}
