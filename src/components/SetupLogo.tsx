import { LogoMark } from "./LogoMark";
import { SETUP_LOGO_HEIGHT } from "./GameHeader";

// Kelimeki — Setup üst satırındaki logo (12 Aralık 2026).
//
// Ana sayfada düz logo. Alt ekranlarda (Yapay Zekaya Karşı / Arkadaşınla Canlı)
// logo bir DÜĞME olur ve altında tahtadaki "← Çıkış" ile AYNI biçimde (11 px,
// mono, `text` rengi, logonun SOL kenarına hizalı, AKIŞ DIŞI — satırın
// yüksekliğini değiştirmez) "← Geri" yazar. Kullanıcı kararı: "‹ yerine tahtadan
// çıkıştaki gibi ama 'Geri' yazalım". Tahtada etiket "Çıkış" çünkü oyundan çıkıyor
// (5 Kasım 2026: "Geri" oraya anlamsız bulundu); burada gerçekten bir üst
// ekrana dönülüyor, yani "Geri" doğru kelime. `GameHeader.tsx` BİLEREK
// değiştirilmedi: mobil `layout_parity_test` o dosyayı okuyor.
export function SetupLogo({ onBack }: { onBack?: () => void }) {
  if (!onBack) return <LogoMark height={SETUP_LOGO_HEIGHT} />;
  return (
    <button
      onClick={onBack}
      data-setup-geri=""
      aria-label="Ana sayfaya dön"
      className="relative shrink-0 flex flex-col items-center leading-none active:opacity-70 transition-opacity"
    >
      <LogoMark height={SETUP_LOGO_HEIGHT} />
      <span
        className="absolute top-full left-0 whitespace-nowrap font-mono leading-none text-text"
        style={{ fontSize: "11px", marginTop: 3 }}
      >
        ← Geri
      </span>
    </button>
  );
}
