// Kelimeki — Rastgele Oyuncu (açık ilan) için SAF kurallar.
// Tasarım: docs/decisions/random-opponent.md. Kapı: `npm run verify-random-games`.
// Port ikizi YAZILMADI (bu iş yalnızca web): Flutter'a taşınırken kurallar
// buradaki fonksiyon notlarından birebir alınır.
//
// Neden ayrı saf dosya: bu kuralların kırılma biçimi SESSİZ (bir oyun yanlış
// sekmede görünür, bir rozet şişer, açık koltuk "Yapay Zeka" diye yazılır) ve
// bileşen içinde sınanamıyor. İmport yalnızca TİP — bu dosya Supabase
// istemcisini çekmez, `verify-random-games` onu düz esbuild ile bağlayabilir.
import type {
  MyRandomGame,
  OnlineGame,
  OnlineGameSlot,
  RandomGameResult,
  RandomListing,
  RandomSeatState,
} from '../lib/database.types';

// ── Koltuk türleri ──────────────────────────────────────────────────────────

/**
 * Koltuk AÇIK mı (Rastgele Oyuncu bekleniyor)?
 *
 * ⚠ İki biçim var: ham `{type:'open'}` (`list_my_random_games`) ve eski
 * istemci maskesi `{type:'ai', open:true}` (`list_my_online_games`, 3 Ekim
 * 2026). Maske yüzünden `type === 'ai'` kontrolü AÇIK koltuğu "Yapay Zeka"
 * sayardı — koltuğu çizen her yer bu fonksiyondan geçmeli.
 */
export function isOpenSeat(slot: OnlineGameSlot): boolean {
  return slot.type === 'open' || (slot.type === 'ai' && slot.open === true);
}

/** GERÇEK Yapay Zeka koltuğu (açık koltuk maskesi DEĞİL). */
export function isRealAiSeat(slot: OnlineGameSlot): boolean {
  return slot.type === 'ai' && slot.open !== true;
}

/**
 * "Bekliyor n/N" için DOLU koltuk sayısı. Yapay Zeka dolu sayılır (oyunu
 * beklemiyor); açık koltuk ve henüz yanıtlamamış arkadaş davetlisi (kurucu
 * hariç) dolu SAYILMAZ.
 */
export function filledSeatCount(slots: readonly OnlineGameSlot[]): number {
  return slots.filter((s) => {
    if (isOpenSeat(s)) return false;
    if (s.type === 'human') return s.invite_status !== 'pending';
    return true;
  }).length;
}

/**
 * Oyun bir RASTGELE ilandan mı doğdu (4 Ekim 2026, kullanıcı: "devam eden oyunlarda diğerlerinden
 * ayrışmıyor; takımdaki pembe gibi açık mavi ve rastgele tag'i ile gösterelim")? İlandan oturan HER
 * koltuk `via:'random'` taşır (`_random_take_seat`) ve `list_my_online_games` insan koltuğunu `||`
 * ile zenginleştirdiğinden alan korunur → bir ilandan başlayan oyunda EN AZ BİR koltukta vardır
 * (karma kadroda arkadaş koltukları taşımaz, ama rastgele koltuk taşır). Kurucunun kendi koltuğu
 * taşımaz — bu yüzden tek koltuğa değil TÜM koltuklara bakılır.
 */
export function isRandomOriginGame(slots: readonly OnlineGameSlot[]): boolean {
  return slots.some((s) => s.type === 'human' && s.via === 'random');
}

// ── Kova sınıflandırması (LiveGamesTab) ─────────────────────────────────────

/**
 * Rastgele ilanın KURUCUSU / ilandan KABUL EDENİ olduğum oyunların id'leri —
 * bunlar yalnızca "Devam Edenler"de ("Bekliyor n/N") görünür, davet kovalarına
 * (`waiting` = Bekleyen Oyunlar, `acceptedWaiting` = Kabul Ettin) GİRMEZ.
 *
 * ⚠ DÖRT KOVA DERSİ (live-game.md, 4 Ağustos 2026): `list_my_online_games`
 * bu oyunları AYRICA döndürür — kurucu `my_role='creator'`, kabul eden
 * `my_role='invitee' + 'accepted'` olarak. Süzmezsek aynı oyun iki sekmede
 * birden görünür.
 *
 * ⚠ `'friend'` GİRMEZ: karma kadroda arkadaş olarak davet edilen kişi için
 * bugünkü davet/kabul akışı AYNEN geçerli (`invites`/`acceptedWaiting`).
 * `list_my_random_games` onu da döndürüyor; id'ye körü körüne bakmak onun
 * davetini kaybettirirdi.
 *
 * `myRandom === null` = liste ALINAMADI. O durumda yalnızca KESİN olanı
 * saklıyoruz: açık koltuğu olan ve kurucusu ben olduğum oyun (açık koltuklu
 * oyunu yalnızca ilan RPC'si açabilir). Kabul edenin satırı geçici olarak
 * "Kabul Ettin"de görünebilir — arkadaş davetlisini yanlışlıkla gizlemekten
 * iyi.
 */
export function randomManagedIds(
  myRandom: readonly Pick<MyRandomGame, 'id' | 'my_role'>[] | null,
  rows: readonly OnlineGame[],
): Set<string> {
  const ids = new Set<string>();
  if (myRandom) {
    for (const r of myRandom) {
      if (r.my_role === 'creator' || r.my_role === 'random') ids.add(r.id);
    }
  }
  for (const g of rows) {
    if (g.my_role === 'creator' && g.status === 'pending' && g.slots.some(isOpenSeat)) ids.add(g.id);
  }
  return ids;
}

export interface LiveGameBuckets {
  invites: OnlineGame[];
  active: OnlineGame[];
  waiting: OnlineGame[];
  acceptedWaiting: OnlineGame[];
}

/**
 * `LiveGamesTab`'in dört kovası (sıralamasız). `invites` ve `active`
 * `countPendingActions` ile AYNI süzgeç; `managed` yalnızca bekleyen iki
 * kovayı (`waiting`/`acceptedWaiting`) daraltır — `active` ve `invites`
 * ETKİLENMEZ: oyun dolup başlayınca normal bir oyun gibi görünmeli, karma
 * kadrodaki arkadaşın bekleyen daveti bugünkü gibi sayılmalı.
 */
export function classifyLiveGames(
  rows: readonly OnlineGame[],
  managed: ReadonlySet<string>,
): LiveGameBuckets {
  return {
    invites: rows.filter(
      (g) => g.my_role === 'invitee' && g.my_invite_status === 'pending' && g.status === 'pending',
    ),
    active: rows.filter((g) => g.status === 'active'),
    waiting: rows.filter(
      (g) => g.my_role === 'creator' && g.status === 'pending' && !managed.has(g.id),
    ),
    acceptedWaiting: rows.filter(
      (g) =>
        g.my_role === 'invitee' &&
        g.my_invite_status === 'accepted' &&
        g.status === 'pending' &&
        !managed.has(g.id),
    ),
  };
}

/**
 * "Devam Edenler"de "Bekliyor n/N" satırı olarak görünecek benim ilanlarım:
 * kurucu olduğum ya da ilandan kabul ettiğim, HÂLÂ bekleyen oyunlar. Dolup
 * başlamış olan `active` kovasında zaten görünür (çift satır olmasın).
 * `'friend'` burada YOK (davet akışında).
 */
export function myWaitingRandomGames(
  myRandom: readonly MyRandomGame[] | null,
): MyRandomGame[] {
  return (myRandom ?? []).filter(
    (g) => g.status === 'pending' && (g.my_role === 'creator' || g.my_role === 'random'),
  );
}

// ── Şerit ───────────────────────────────────────────────────────────────────

/** Şerit kartı: başkasının ilanı ya da BENİM ilanım (`mine` = rolüm; 4 Ekim 2026, §15). */
export interface StripListing extends RandomListing {
  mine?: 'creator' | 'random';
}

/**
 * Başkalarının ilanlarını şeride hazırlar: id ile TEKİLLEŞTİR (offset
 * sayfalaması kayar, sunucu aynı satırı iki kez verebilir), `excludeIds`
 * (benim ilan/oyun id'lerim — kartım ayrıca eklenir, "benim kartım kazanır")
 * dışında bırak, sırayı koru (sunucu: en yeni önce). ⚠ 4 Ekim 2026'dan beri
 * kendi ilanımı `creator_id`'ye bakıp ÇIKARMAZ (§15).
 */
export function visibleListings(
  listings: readonly RandomListing[],
  excludeIds: ReadonlySet<string> = new Set(),
): RandomListing[] {
  const seen = new Set<string>();
  const out: RandomListing[] = [];
  for (const l of listings) {
    if (seen.has(l.id)) continue;
    seen.add(l.id);
    if (excludeIds.has(l.id)) continue;
    out.push(l);
  }
  return out;
}

/**
 * Benim bekleyen ilanım → şerit kartı. Kurucu kimliği `created_by` (kurucu
 * ben değilsem slots içinden ad/avatar). Koltuk durumları `list_random_games`
 * ile AYNI anlamda: açık → 'open', gerçek YZ → 'ai', kurucu → 'creator',
 * yanıtı beklenen/reddeden davetli → 'invited', diğer insan → 'filled'
 * (`filledSeatCount` ile tutarlı: yalnızca `pending` dolu sayılmaz).
 */
export function myRandomToListing(g: MyRandomGame): StripListing {
  const creatorSlot = g.slots.find((s) => s.type === 'human' && s.user_id === g.created_by);
  const human = creatorSlot && creatorSlot.type === 'human' ? creatorSlot : null;
  const seats = g.slots.map<RandomSeatState>((s) => {
    if (isOpenSeat(s)) return 'open';
    if (isRealAiSeat(s)) return 'ai';
    if (s.type === 'human') {
      if (s.user_id === g.created_by) return 'creator';
      return s.invite_status === 'pending' || s.invite_status === 'declined' ? 'invited' : 'filled';
    }
    return 'filled';
  });
  return {
    id: g.id,
    player_count: g.player_count,
    created_at: g.created_at,
    creator_id: g.created_by,
    creator_name: human?.name ?? null,
    creator_avatar_url: human?.avatar_url ?? null,
    seats,
    open_seats: g.open_seats,
    mine: g.my_role === 'random' ? 'random' : 'creator',
  };
}

/**
 * Şeridin TAM listesi (§15): önce BENİM bekleyen ilanlarım (en yeni önce),
 * sonra başkalarınınki (sunucu sırası). Kimliği `myRandom`da geçen hiçbir
 * başkası-satırı tekrar eklenmez (benim kartım kazanır; arkadaş/aktif oyun
 * da şeritte çıkmaz).
 */
export function stripListings(
  others: readonly RandomListing[],
  myRandom: readonly MyRandomGame[] | null,
): StripListing[] {
  const mine = myWaitingRandomGames(myRandom)
    .slice()
    .sort((a, b) => (Date.parse(b.created_at) || 0) - (Date.parse(a.created_at) || 0))
    .map(myRandomToListing);
  const exclude = new Set((myRandom ?? []).map((g) => g.id));
  return [...mine, ...visibleListings(others, exclude)];
}

/** Şerit kartındaki "N koltuk kaldı" — zaman/yaş bilgisi KONMAZ. */
export function seatsLeftLabel(open: number): string {
  return open === 1 ? '1 koltuk kaldı' : `${open} koltuk kaldı`;
}

/**
 * HENÜZ DOLMAMIŞ koltuk sayısı = açık + yanıtı beklenen/reddeden davetli (12 Ekim
 * 2026, kullanıcı: *"her yerde x koltuk kaldı yazsın"*). "Bekliyor" etiketleri
 * (benim kartım, Devam Edenler "Bekliyor n/N") bununla değişti.
 * Neden `open_seats` değil: karma kadroda (arkadaş + rastgele koltuk) son açık
 * koltuğu biri kapsa da oyun, arkadaş yanıtlayana kadar `pending` kalır
 * (`_random_take_seat`: açık 0 VE bekleyen davet 0 → `active`). O durumda açık
 * koltuk 0'dır ama oyun başlamamıştır; "0 koltuk kaldı" yanlış okunurdu. Dolmamış
 * koltuk sayısı bekleyen oyunda ≥1 olur ve `Bekliyor n/N`deki N − dolu ile AYNI.
 */
export function unfilledSeatCount(seats: readonly RandomSeatState[]): number {
  return seats.filter((s) => s === 'open' || s === 'invited').length;
}

/**
 * Şerit kartındaki "N koltuk kaldı" sayısı: BAŞKASININ ilanında kabul edebileceğim
 * AÇIK koltuklar (`open_seats`); BENİM ilanımda dolmamış koltuklar.
 */
export function cardSeatsLeft(l: Pick<StripListing, 'open_seats' | 'seats' | 'mine'>): number {
  return l.mine ? unfilledSeatCount(l.seats) : l.open_seats;
}

// ── Kurulum formu: esnek kadro ──────────────────────────────────────────────

/**
 * Seçili koltuklardaki "Rastgele Oyuncu" işareti. Gerçek bir kullanıcı
 * kimliği (uuid) ile ÇAKIŞAMAZ.
 */
export const RANDOM_SEAT = '?';

/**
 * Rastgele satırına dokunuş (kullanıcı, 4 Ekim 2026: "seçildikten sonra tekrar
 * üstüne basınca geri alsın"): boş bir koltuğu "?" yapar. Boş koltuk KALMADIYSA ve
 * seçimde "?" varsa dokunuş TÜM "?" koltuklarını geri alır (2 kişide ikinci
 * dokunuş = geri al; 4 kişide ×3'ten sonraki dokunuş = geri al). Dolu ve "?" yoksa:
 * 2 kişide dolu arkadaş koltuğu DEĞİŞTİRİLİR (tek rakip), 4 kişide dokunuş etkisiz.
 */
export function addRandomSeat(selected: readonly string[], playerCount: 2 | 4): string[] {
  if (selected.length < playerCount - 1) return [...selected, RANDOM_SEAT];
  if (selected.includes(RANDOM_SEAT)) return selected.filter((s) => s !== RANDOM_SEAT);
  if (playerCount === 2) return [RANDOM_SEAT];
  return [...selected];
}

/** Arkadaş satırına dokunuş (eski `toggleFriend` ile AYNI kural; "?" koltukları korunur). */
export function toggleFriendSeat(
  selected: readonly string[],
  friendId: string,
  playerCount: 2 | 4,
): string[] {
  if (playerCount === 2) return selected.includes(friendId) ? [] : [friendId];
  if (selected.includes(friendId)) return selected.filter((id) => id !== friendId);
  if (selected.length >= 3) return [...selected];
  return [...selected, friendId];
}

/** Koltuk kartına dokunuş: o koltuğu boşaltır. */
export function removeSeatAt(selected: readonly string[], index: number): string[] {
  return selected.filter((_, i) => i !== index);
}

export const randomSeatCount = (selected: readonly string[]): number =>
  selected.filter((s) => s === RANDOM_SEAT).length;

/** En az bir "?" varsa kadro bir İLAN (`create_random_game`), yoksa bugünkü davet yolu. */
export const usesRandomSeat = (selected: readonly string[]): boolean => randomSeatCount(selected) > 0;

/** 2 kişide 1, 4 kişide en az 2 (ortadaki iki koltuk dolmalı). */
export function canSubmitSeats(selected: readonly string[], playerCount: 2 | 4): boolean {
  return playerCount === 2 ? selected.length === 1 : selected.length >= 2;
}

/** 4 kişide tam 2 seçim → 4. koltuk Yapay Zeka (bugünkü kural; rastgele kadroda da, karar B). */
export const aiLastSeat = (selected: readonly string[], playerCount: 2 | 4): boolean =>
  playerCount === 4 && selected.length === 2;

/**
 * `create_random_game`'e giden `p_slots`: koltuk 0 çağıran, sonra seçimler
 * (arkadaş → human, "?" → open), 4 kişide tam 2 seçimde sondaki YZ.
 */
export function buildRandomSlots(
  userId: string,
  selected: readonly string[],
  playerCount: 2 | 4,
): OnlineGameSlot[] {
  return [
    { type: 'human', user_id: userId },
    ...selected.map<OnlineGameSlot>((s) =>
      s === RANDOM_SEAT ? { type: 'open' } : { type: 'human', user_id: s },
    ),
    ...(aiLastSeat(selected, playerCount) ? [{ type: 'ai' } as OnlineGameSlot] : []),
  ];
}

// ── Metinler (port birebir aynısını kullanmalı) ─────────────────────────────

/** Kabul sonrası ileti. */
export function acceptNotice(r: Pick<RandomGameResult, 'started'>): string {
  return r.started ? 'Kabul ettin. Oyun başladı.' : 'Kabul ettin. Diğer oyuncular bekleniyor.';
}

/** "Davet Gönder" sonrası başlık + açıklama (onay ekranı). */
export function createdNotice(r: Pick<RandomGameResult, 'joined' | 'started'>): {
  title: string;
  body: string;
} {
  if (r.joined) {
    return {
      title: 'Oyuna katıldın',
      body: r.started
        ? 'Uygun bir ilan vardı, ona katıldın. Oyun başladı.'
        : 'Uygun bir ilan vardı, ona katıldın. Diğer oyuncular bekleniyor.',
    };
  }
  return {
    title: 'İlanın yayında',
    body: 'İlanın yayında. Biri kabul edince oyun başlar. 7 gün içinde dolmazsa kendiliğinden kalkar, ceza yok.',
  };
}

/** Şeridin ve kartların sabit yoklama aralığı (ms) — Realtime RLS yüzünden şerit olayla beslenemez. */
export const RANDOM_STRIP_POLL_MS = 30_000;
/** Öne dönüş/odak yoklamasının en sık tekrar aralığı (ms). */
export const RANDOM_STRIP_MIN_GAP_MS = 8_000;
/** Şerit yalnızca ilk sayfayı çeker. */
export const RANDOM_STRIP_LIMIT = 20;

// ── Boş şerit + tanıtım balonu (12 Ekim 2026, kullanıcı) ───────────────────
// Eskiden liste boşken şerit TAMAMEN gizleniyordu — özellik tam bilinmesi
// gereken anda görünmüyordu. Artık şerit HEP görünür; boşken tek satır
// "Rastgele oyun aç, isteyen katılsın." (bağlantı kısmı = başlıktaki "Rastgele
// oyun aç" ile AYNI eylem; 24 Aralık 2026, kullanıcı). Port ikizi: `util/random_games.dart` (parite testi okur).

/** Boş şeridin satırı: önce bağlantı gibi vurgulanan kısım, ardından düz metin. */
export const RANDOM_EMPTY_LINK = 'Rastgele oyun aç';
export const RANDOM_EMPTY_TEXT = ', isteyen katılsın.';

/**
 * Tek seferlik tanıtım balonu (kullanıcının cümleleri, 12 Ekim 2026).
 * ⚠ "Rastgele" yazımı: ürünün her yerinde böyle (kullanıcı mesajında
 * "rasgele" geçti, tutarlılık için bilerek "Rastgele").
 */
export const RANDOM_HINT_TEXT =
  'Rastgele oyun ile herkesle oynayabilirsin. Oyun aç, isteyen katılsın. Önce gelen koltuğu kapar.';

/** Üç cümle 4 sn'de okunmaz (genel balon süresi `ONBOARDING_HINT_MS`). */
export const RANDOM_HINT_MS = 7000;

/**
 * Boş durum yalnızca sunucu BAŞARIYLA yanıt verdikten sonra gösterilir:
 * `loaded=false` (ilk çekim sürüyor ya da ağ hatası) iken "ilan yok" satırını
 * göstermek yalan olurdu — bugünkü kod ağ hatasında eldeki listeyi koruyor
 * (`rows !== null` kuralı), burada da aynı ilke.
 */
export type RandomStripMode = 'hidden' | 'empty' | 'cards';

export function randomStripMode(loaded: boolean, visibleCount: number): RandomStripMode {
  if (visibleCount > 0) return 'cards';
  return loaded ? 'empty' : 'hidden';
}
