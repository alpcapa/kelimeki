// Küçük bayraklar/tekil değerler — SharedPreferences. Kural: buraya YALNIZCA
// sabit anahtarlı, küçük değerler girer; dinamik anahtar (oyun başına vb.)
// ya da yapısal veri SQLite'a gider (bkz. mobile/CLAUDE.md eşleme tablosu).
// Web→mobil veri taşınması YOK (localStorage okunamaz) — anahtarlar taze
// isim alanında.
import 'package:shared_preferences/shared_preferences.dart';

import '../util/onboarding.dart';
import '../util/uuid.dart';

class FlagsStore {
  final SharedPreferences prefs;
  FlagsStore(this.prefs);

  static const _seenIntro = 'seen_intro';
  static const _seenQuickstart = 'seen_quickstart';
  static const _seenTutorial = 'seen_tutorial';
  static const _seenChatIntro = 'seen_chat_intro';
  static const _seenRandomHint = 'seen_random_hint';
  static const _guestFirstPoints = 'guest_first_points_celebrated';
  static const _zoomHintShown = 'zoom_hint_shown';
  static const _zoomTried = 'zoom_tried';
  static const _friendSuggestAsked = 'friend_suggest_asked_game';
  static const _anonId = 'anon_id';
  static const _anonVisitDate = 'anon_visit_date';
  static const _utmSource = 'utm_source';
  static const _reviewFinished = 'review_games_finished';
  static const _reviewAsks = 'review_ask_count';
  static const _reviewLastAsked = 'review_last_asked_ms';

  /// İlk açılış tanıtımı (`IntroScreen`) bir kez gösterildi mi — web'in
  /// karşılama katmanındaki `kelimeki:seen-intro` anahtarının karşılığı
  /// (19 Ağustos 2026). Setup'taki "Tanıtım" linki bu bayrağa
  /// DOKUNMAZ: oradan açmak bir tekrar gösterim değil, kullanıcının kendi
  /// isteği.
  bool get seenIntro => prefs.getBool(_seenIntro) ?? false;
  Future<void> markIntroSeen() => prefs.setBool(_seenIntro, true);

  /// SALT OKUNUR MİRAS (7 Eylül 2026, Onboarding Faz 4) — web'in
  /// `kelimeki:seen-quickstart` anahtarının karşılığı. Portta bu bayrağı
  /// YAZAN hiç olmadı (Hızlı Başlangıç penceresi portta ilk oyunda
  /// kendiliğinden açılmıyordu), yani burada her zaman `false` döner; kapı
  /// yine de okuyor ki `shouldShowTutorial`ın dört sinyali web ile birebir
  /// aynı kalsın. Yazıcısı bilerek KALDIRILDI — yardım sayfasını okumak
  /// tanıtımı TÜKETMEZ (web ile aynı karar).
  bool get seenQuickstart => prefs.getBool(_seenQuickstart) ?? false;

  /// "Oynayarak öğren" tanıtımı bu cihazda gösterildi mi — web
  /// `kelimeki:tutorial-seen`. İşaret tanıtım AÇILIRKEN konur, bitince
  /// değil (zoom balonundaki kural): yarıda kapatılan bir tanıtım sonsuz
  /// döngüye dönüşmez. Kapı kararı `util/onboarding.dart`ta.
  bool get seenTutorial => prefs.getBool(_seenTutorial) ?? false;
  Future<void> markTutorialSeen() => prefs.setBool(_seenTutorial, true);

  /// Misafir "ilk puan" kutlaması bu cihazda gösterildi mi — web
  /// `kelimeki:first-points-celebrated`. Yalnızca MİSAFİR dalı için;
  /// girişlide ölçüt hesabın `wins` sayısı (bkz. `util/onboarding.dart`).
  bool get guestFirstPointsCelebrated =>
      prefs.getBool(_guestFirstPoints) ?? false;
  Future<void> markGuestFirstPointsCelebrated() =>
      prefs.setBool(_guestFirstPoints, true);

  /// Oyun sonu arkadaş önerisi en son HANGİ oyun için soruldu (web:
  /// `kelimeki.friendSuggest.<id>`; dinamik anahtar kuralı gereği burada tek
  /// değer — yalnızca SON oyunu hatırlar, tekrar açılışı bastırmaya yeter).
  String? get friendSuggestAskedGame => prefs.getString(_friendSuggestAsked);
  Future<void> markFriendSuggestAsked(String gameId) =>
      prefs.setString(_friendSuggestAsked, gameId);

  /// Uygulama içi puan isteği (ROADMAP #42) — bu cihazda biten oyun sayısı,
  /// kaç kez istendiği ve son istek anı. Karar `util/review_prompt.dart`ta.
  int get reviewGamesFinished => prefs.getInt(_reviewFinished) ?? 0;
  Future<void> bumpReviewGamesFinished() =>
      prefs.setInt(_reviewFinished, reviewGamesFinished + 1);
  int get reviewAskCount => prefs.getInt(_reviewAsks) ?? 0;
  int? get reviewLastAskedMs => prefs.getInt(_reviewLastAsked);
  Future<void> markReviewAsked(int nowMs) async {
    await prefs.setInt(_reviewAsks, reviewAskCount + 1);
    await prefs.setInt(_reviewLastAsked, nowMs);
  }

  bool get seenChatIntro => prefs.getBool(_seenChatIntro) ?? false;
  Future<void> markChatIntroSeen() => prefs.setBool(_seenChatIntro, true);

  /// Rastgele Oyuncu tanıtım balonu (12 Ekim 2026): Canlı sekmesindeki şeridin
  /// başlığında BİR kez; gösterim kararında işaretlenir, "denedi" şartı YOK
  /// (kalıcı balon oyuncuyu bezdirir). Web ikizi `kelimeki:seen-random-hint`
  /// (`src/utils/onboarding.ts`).
  bool get seenRandomHint => prefs.getBool(_seenRandomHint) ?? false;
  Future<void> markRandomHintSeen() => prefs.setBool(_seenRandomHint, true);

  /// Tahta zoom'u tanıtım balonu (1 Eylül 2026, kullanıcı isteği) — İKİ
  /// değer, çünkü kural iki şeye birden bakıyor: *"Deneyip büyütenlere bir
  /// daha gösterme. Hiç denememişse bir daha sefer tekrar göster."*
  ///   • `zoomHintShown`: balon kaç kez GÖSTERİLDİ (1 Ekim 2026'dan beri
  ///     eğitim balonu sırasının bir halkası, tavan 1 — `onboarding.dart`).
  ///   • `zoomTried`: kullanıcı çift dokunuşla zoom'u BİR KEZ bile yaptı mı
  ///     — yaptıysa balon bir daha hiç çıkmaz (sayaç ne olursa olsun).
  /// Web ikizi: `src/utils/onboarding.ts` (`kelimeki:zoom-hint-shown` /
  /// `kelimeki:zoom-tried`) — davranış birebir aynı olmalı.
  int get zoomHintShown => prefs.getInt(_zoomHintShown) ?? 0;
  Future<void> bumpZoomHintShown() =>
      prefs.setInt(_zoomHintShown, zoomHintShown + 1);

  bool get zoomTried => prefs.getBool(_zoomTried) ?? false;
  Future<void> markZoomTried() => prefs.setBool(_zoomTried, true);

  /// Bağlamsal ipuçları (Onboarding Faz 2, 8 Eylül 2026) — ipucu BAŞINA bir
  /// sayaç. Web ikizi `kelimeki:hint-shown:<id>`; kural zoom balonununkiyle
  /// aynı: "gösterim" balonun EKRANA GELMESİDİR, nasıl kapandığı sayacı
  /// etkilemez. Biri tavana çarpınca ötekiler SUSMAZ — üçü farklı mekaniği
  /// anlatıyor ve oyuncu ikisini bir oyunda, üçüncüsünü haftalar sonra
  /// yaşayabilir. Karar `util/onboarding.dart`taki saf fonksiyonda.
  static String _hintKey(OnboardingHintId id) => 'hint_shown_${id.name}';

  int hintShown(OnboardingHintId id) => id == OnboardingHintId.zoom
      // Zoom eski anahtarlarından: gösterilmiş YA DA kendisi denenmiş = tamam
      // (web `onboardingHintShownCounts` ile aynı).
      ? (zoomTried ? onboardingHintMaxShows : zoomHintShown)
      : prefs.getInt(_hintKey(id)) ?? 0;

  Map<OnboardingHintId, int> get onboardingHintShownCounts => {
        for (final id in OnboardingHintId.values) id: hintShown(id),
      };

  Future<void> bumpOnboardingHintShown(OnboardingHintId id) =>
      id == OnboardingHintId.zoom
          ? bumpZoomHintShown()
          : prefs.setInt(_hintKey(id), hintShown(id) + 1);

  /// Anonim ziyaretçi kimliği — ilk erişimde bir kez üretilir, sonra sabit
  /// (web visitTracking.ts anon-id davranışı).
  Future<String> anonId() async {
    final existing = prefs.getString(_anonId);
    if (existing != null) return existing;
    final id = uuidV4();
    await prefs.setString(_anonId, id);
    return id;
  }

  /// Anonim kod ÜRETİLMİŞ mi — ÜRETMEDEN okur (Huni v2'nin "önceden iz"
  /// sorusu, `hasPriorAppTrace`; `anonId()` çağırmak cevabı bozardı).
  bool get hasAnonId => prefs.getString(_anonId) != null;

  // ── Huni v2 (`funnel_api.dart`) ─────────────────────────────────────────
  // Web `funnel-v2:land` / `funnel-v2:visit-day` karşılığı. ⚠ `hasPriorAppTrace`
  // bu anahtarlara BAKMAZ: iz sayılsalardı yarıda kalan bir `land` ikinci
  // açılışta "mevcut"a dönerdi (web'in bilerek öneksiz anahtar kararı).
  static const _funnelLandChannel = 'funnel_v2_land_channel';
  static const _funnelLandSent = 'funnel_v2_land_sent';
  static const _funnelVisitDay = 'funnel_v2_visit_day';
  // `move_5` (ROADMAP #52) — web `funnel-v2:move5`. Yalnızca BAŞARILI
  // gönderimden sonra yazılır; cihaz başına bir kez.
  static const _funnelMove5Sent = 'funnel_v2_move5_sent';
  // `kelime_avi` (ROADMAP #54) — web `funnel-v2:kelime-avi`; aynı kural.
  static const _funnelKelimeAviSent = 'funnel_v2_kelime_avi_sent';

  String? get funnelLandChannel => prefs.getString(_funnelLandChannel);
  Future<void> setFunnelLandChannel(String channel) =>
      prefs.setString(_funnelLandChannel, channel);
  bool get funnelLandSent => prefs.getBool(_funnelLandSent) ?? false;
  Future<void> setFunnelLandSent() => prefs.setBool(_funnelLandSent, true);
  String? get funnelVisitDay => prefs.getString(_funnelVisitDay);
  Future<void> setFunnelVisitDay(String day) =>
      prefs.setString(_funnelVisitDay, day);
  bool get funnelMove5Sent => prefs.getBool(_funnelMove5Sent) ?? false;
  Future<void> setFunnelMove5Sent() => prefs.setBool(_funnelMove5Sent, true);
  bool get funnelKelimeAviSent => prefs.getBool(_funnelKelimeAviSent) ?? false;
  Future<void> setFunnelKelimeAviSent() =>
      prefs.setBool(_funnelKelimeAviSent, true);

  /// `device_visits` günlük damgası — web `kelimeki:device-visit-date`.
  /// `anonVisitDate`ten AYRI (web'in aynı gerekçesi: paylaşılsaydı biri
  /// ötekini bastırırdı; misafir pingi girişliyken hiç atılmıyor).
  static const _deviceVisitDate = 'device_visit_date';
  String? get deviceVisitDate => prefs.getString(_deviceVisitDate);
  Future<void> setDeviceVisitDate(String yyyymmdd) =>
      prefs.setString(_deviceVisitDate, yyyymmdd);

  /// Kurulum kaynağı damgası için referrer'ın okunup okunmadığı (#46-1,
  /// 13 Ekim 2026). `funnel_v2_land_*` bayraklarından AYRI: `land` kanalına
  /// dokunulmaz, eski cihazlarda da (kohortu şişirmeden) bir kez okunur.
  static const _installSourceStamped = 'install_source_stamped';
  bool get installSourceStamped =>
      prefs.getBool(_installSourceStamped) ?? false;
  Future<void> setInstallSourceStamped() =>
      prefs.setBool(_installSourceStamped, true);

  String? get anonVisitDate => prefs.getString(_anonVisitDate);
  Future<void> setAnonVisitDate(String yyyymmdd) =>
      prefs.setString(_anonVisitDate, yyyymmdd);

  /// UTM kaynağı FIRST-TOUCH'tır: bir kez yazılır, sonraki denemeler yok
  /// sayılır (web captureUtmSource ilkesi — üzerine yazmak kaynağı bozar).
  String? get utmSource => prefs.getString(_utmSource);
  Future<void> captureUtmSource(String source) async {
    if (prefs.getString(_utmSource) != null) return;
    await prefs.setString(_utmSource, source);
  }

  static const _feedbackTimes = 'feedback_submission_times';

  /// Görüş Bildir rate-limit geçmişi (epoch ms listesi) — web
  /// `kelimeki:feedback-submissions` eşleniği. Pencere/eşik kararı
  /// FeedbackRepo'nun işi; burada yalnızca ham saklama (sabit anahtar,
  /// küçük değer — dosya başındaki kurala uygun).
  List<int> get feedbackSubmissionTimes =>
      (prefs.getStringList(_feedbackTimes) ?? const [])
          .map(int.tryParse)
          .whereType<int>()
          .toList();

  Future<void> setFeedbackSubmissionTimes(List<int> times) => prefs
      .setStringList(_feedbackTimes, [for (final t in times) t.toString()]);

  static const _pushSorulmaSayisi = 'push_sorulma_sayisi';
  static const _pushSonSorulma = 'push_son_sorulma';

  /// KENDİ izin sayfamızın kaç kez gösterildiği (sistem diyaloğu DEĞİL).
  int get pushSorulmaSayisi => prefs.getInt(_pushSorulmaSayisi) ?? 0;

  /// Son gösterim anı — iki sorma arasındaki yedi günlük aralık için.
  DateTime? get pushSonSorulma {
    final ms = prefs.getInt(_pushSonSorulma);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> pushSorulduIsaretle(DateTime an) async {
    await prefs.setInt(_pushSorulmaSayisi, pushSorulmaSayisi + 1);
    await prefs.setInt(_pushSonSorulma, an.millisecondsSinceEpoch);
  }

  // ── Yarım kalan oyun hatırlatması (1 Ekim 2026) ─────────────────────────
  // Karar `util/unfinished_reminder.dart`ta; burada yalnızca durum. Cihazda
  // en fazla BİR bekleyen hatırlatma olur, bu üç anahtar onu tarif eder.
  static const _yarimOyunKurulanOyun = 'yarim_oyun_kurulan_oyun';
  static const _yarimOyunKurulanZaman = 'yarim_oyun_kurulan_zaman';
  // ⚠ `_v2` (12 Ekim 2026): eski anahtar "saat geçti + uygulama açıldı"
  // kuralıyla doluyordu ve bildirim hiç görünmemiş oyunları da kilitliyordu
  // (kullanıcının test oyunu dört denemede hiç hatırlatılmadı). Yeni kural
  // yalnızca platform "gösterdim" derse yazar; ad değişikliği eski, yanlış
  // dolmuş işaretleri bir kereye mahsus sıfırlar.
  static const _yarimOyunHatirlatilan = 'yarim_oyun_hatirlatilan_v2';

  /// Bekleyen hatırlatmanın oyunu (`startedAt`) — yoksa null.
  String? get yarimOyunKurulanOyun => prefs.getString(_yarimOyunKurulanOyun);

  /// Bekleyen hatırlatmanın zamanı — yoksa null.
  DateTime? get yarimOyunKurulanZaman {
    final ms = prefs.getInt(_yarimOyunKurulanZaman);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> yarimOyunKuruldu(String oyun, DateTime zaman) async {
    await prefs.setString(_yarimOyunKurulanOyun, oyun);
    await prefs.setInt(_yarimOyunKurulanZaman, zaman.millisecondsSinceEpoch);
  }

  Future<void> yarimOyunKurulanTemizle() async {
    await prefs.remove(_yarimOyunKurulanOyun);
    await prefs.remove(_yarimOyunKurulanZaman);
  }

  /// Hatırlatması TESLİM edilmiş son oyun — aynı oyun bir daha hatırlatılmaz.
  String? get yarimOyunHatirlatilan => prefs.getString(_yarimOyunHatirlatilan);
  Future<void> yarimOyunHatirlatildi(String oyun) =>
      prefs.setString(_yarimOyunHatirlatilan, oyun);

  // NOT: burada bir "sistem reddi sayacı" VARDI ve 28 Ağustos 2026'da
  // KALDIRILDI. Gerekçesi "firebase_messaging kalıcı reddi bildirmiyor"du;
  // ölçünce YANLIŞ çıktı — eklentinin `AuthorizationStatus` enum'unda
  // `deniedPermanently` var ve dokümanı tam da bunu diyor. Yetkili kaynak
  // varken yerel bir sayaç tutmak ikinci bir doğruluk kaynağı yaratırdı;
  // ikisi ayrışınca hangisinin doğru olduğu bilinemezdi.
}
