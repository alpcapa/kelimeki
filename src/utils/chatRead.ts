// Kelimeki — Canlı oyun sohbetinin "okundu" kararı (saf fonksiyon).
//
// 23 Eylül 2026'ya kadar okundu damgası YALNIZCA cihazdaydı (localStorage)
// ve bu iki arıza üretiyordu (kullanıcı bildirdi):
//   1. Oyun bir cihazda İLK kez açılınca damga yok → "eski mesajları yeni
//      sayma" tohumu mevcut HER ŞEYİ okunmuş sayıyordu, gerçekten yeni gelmiş
//      mesajlar dahil — rozet 0, içeride iki yeni mesaj.
//   2. Bir cihazda okumak ötekine hiç ulaşmıyordu → okunmuş mesajlar başka
//      cihazda "yeni" görünüyordu.
// Damga artık sunucuda da (`online_game_chat_reads`, yalnızca İLERİ gider).
// Cihazdaki damga YEDEK olarak kalıyor: sunucuya ulaşılamazsa davranış
// bugünkünden kötü olmaz, ve port'un yalnızca-cihaz dönemindeki (1.1.1 ve
// öncesi) eski damgalar kaybolmaz.
//
// PORT İKİZİ: `mobile/app/lib/src/util/chat_read.dart` (ROADMAP #34) —
// `chat_read_test.dart` aşağıdaki doğrulayıcının vakalarını birebir koşar;
// karar değişirse ikisi AYNI TURDA (web hemen, port yarısı sürüm treniyle —
// kök CLAUDE.md "Mobil sürüm TRENİ"; port testi web kaynağını OKUMUYOR, yani
// ara dönemde CI düşmez, yalnız iki platform birkaç gün farklı davranır).
//
// Karar burada, bileşende DEĞİL — `npm run verify-chat-read` bunu sınıyor.

export interface ChatReadRow {
  sender_user_id: string;
  created_at: string;
}

export interface ChatReadInput {
  /**
   * Sunucudaki damga. `null` = sunucuda satır YOK (kesin), `undefined` =
   * BİLİNMİYOR (istek düştü / çevrimdışı). Ayrım önemli: bilinmiyorken
   * tohumu sunucuya yazmak, sunucudaki gerçek (daha eski) damganın üstüne
   * "hepsi okundu" basmak olurdu.
   */
  serverAt: string | null | undefined;
  /** Bu cihazdaki damga (`localStorage`), yoksa `null`. */
  localAt: string | null;
  /**
   * Sohbetin mesajları; `null` = liste OKUNAMADI (istek düştü). O durumda
   * karar VERİLMEZ: boş listeyle tohum "şimdi" olur ve — sunucu kesin boşsa —
   * sunucuya da yazılırdı; aradaki gerçek yeni mesajlar geri dönüşsüz okunmuş
   * sayılırdı (26 Eylül 2026).
   */
  rows: readonly ChatReadRow[] | null;
  myUserId: string;
  /** Tohum için "şimdi" — testte sabitlenebilsin diye dışarıdan. */
  nowIso: string;
  /**
   * Oyunun kuruluş anı (`online_games.created_at`). Verilmezse eski davranış
   * (tohum). Bkz. `CHAT_READ_SERVER_SINCE`.
   */
  gameCreatedAt?: string | null;
}

/**
 * İki istemcinin de okundu damgasını SUNUCUYA yazdığı ilk gün (HA2-W6, 17 Ara
 * 2026). Web 23 Eylül 2026'dan, port 1 Ekim 2026'dan (#649, 1.1.2) beri
 * yazıyor; ikisinin büyüğü + bir gün pay.
 *
 * Bu tarihten SONRA kurulan bir oyunda "sunucuda da cihazda da damga yok"
 * yalnızca tek bir şey demek: oyun HİÇ açılmadı. O zaman aradaki yabancı
 * mesajların HEPSİ okunmamıştır — eski tohum kuralı (hepsini okunmuş say)
 * tam da 23 Eylül'de kapatılan şikâyeti ("üstünde numara yoktu ama içeride 2
 * yeni mesaj vardı") yeni oyunlarda yaşatıyordu. Daha ESKİ oyunlarda tohum
 * kalır: orada damgasızlık "özellik yokken okundu" olabilir.
 */
export const CHAT_READ_SERVER_SINCE = '2026-10-02T00:00:00Z';

export interface ChatReadDecision {
  /**
   * Okunmamış sayısı (kendi mesajlarım hariç); `null` = karar verilmedi
   * (mesajlar okunamadı), çağıran mevcut sayacı korur.
   */
  unread: number | null;
  /** Cihaza yazılacak damga, yazılmayacaksa `null`. */
  writeLocal: string | null;
  /** Sunucuya gönderilecek damga, gönderilmeyecekse `null`. */
  pushToServer: string | null;
}

function ms(iso: string): number {
  const t = Date.parse(iso);
  return Number.isNaN(t) ? -Infinity : t;
}

/** İki damgadan büyüğü (biri yoksa öteki). */
export function laterOf(a: string | null | undefined, b: string | null | undefined): string | null {
  if (!a) return b ?? null;
  if (!b) return a;
  return ms(b) > ms(a) ? b : a;
}

/** Görülen en son mesajın `created_at`i, mesaj yoksa `null`. */
export function latestMessageAt(rows: readonly ChatReadRow[]): string | null {
  let best: string | null = null;
  for (const r of rows) best = laterOf(best, r.created_at);
  return best;
}

export function decideChatRead(input: ChatReadInput): ChatReadDecision {
  const { serverAt, localAt, rows, myUserId, nowIso, gameCreatedAt } = input;
  if (rows === null) return { unread: null, writeLocal: null, pushToServer: null };
  const known = laterOf(serverAt ?? null, localAt);

  // Hiç açılmamış YENİ oyun: sunucu KESİN boş (`null`; bilinmiyorsa değil —
  // başka cihazda okunmuş olabilir) ve oyun eşikten sonra kurulmuş → yabancı
  // mesajların hepsi okunmamış. Damga YAZILMAZ: henüz hiçbir şey okunmadı,
  // sohbet açılınca normal yol yazar.
  if (known === null && serverAt === null && gameCreatedAt && ms(gameCreatedAt) >= ms(CHAT_READ_SERVER_SINCE)) {
    return {
      unread: rows.filter((r) => r.sender_user_id !== myUserId).length,
      writeLocal: null,
      pushToServer: null,
    };
  }

  // Hiçbir yerde damga yok → oyunu hiç açmamış sayılmaz, ÖZELLİK yeni
  // devreye girmiş sayılır: mevcut geçmiş okunmuş kabul edilir (eski
  // "ilk ziyaret" kuralı). Artık yalnızca sunucu da KESİN boşsa.
  if (known === null) {
    const seed = latestMessageAt(rows) ?? nowIso;
    return {
      unread: 0,
      writeLocal: seed,
      pushToServer: serverAt === null ? seed : null,
    };
  }

  const unread = rows.filter(
    (r) => r.sender_user_id !== myUserId && ms(r.created_at) > ms(known),
  ).length;

  return {
    unread,
    // Sunucu daha ilerideyse (başka cihazda okunmuş) cihaz yetişir.
    writeLocal: localAt === known ? null : known,
    // Cihaz daha ilerideyse (çevrimdışı okunmuş / eski damga) sunucu yetişir.
    // Sunucu bilinmiyorken de denenir: sunucu yalnızca İLERİ gittiğinden
    // gerçek bir okumayı göndermek hiçbir durumda zarar vermez.
    pushToServer: localAt !== null && localAt === known && serverAt !== known ? localAt : null,
  };
}
