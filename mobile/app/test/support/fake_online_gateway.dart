// Canlı oyun testlerinin paylaştığı sahte uçlar — davet/kabul akışı
// (live_games_test), oynanış ekranı (online_game_screen_test) ve oyun içi
// mesajlaşma (chat_test/online_game_chat_test) aynı gateway'leri kullanıyor.
import 'package:kelimeki/src/data/chat_api.dart';
import 'package:kelimeki/src/data/friends_api.dart';
import 'package:kelimeki/src/data/online_games_api.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'dart:async';

class FakeOnlineGamesGateway implements OnlineGamesGateway {
  // ── Liste tarafı (davet/kabul) ──────────────────────────────────────────
  List<Map<String, Object?>> rows = [];
  List<Map<String, Object?>> turnRows = [];
  List<Map<String, Object?>> deadlineRows = [];

  final createdCounts = <int>[];
  final createdSlots = <List<Map<String, Object?>>>[];
  final notified = <String>[];
  final responded = <(String, bool)>[];
  final turnTimeoutChecks = <String>[];
  final inviteExpiryChecks = <String>[];

  Object? failWith;
  Object? notifyFailWith;
  int listCalls = 0;
  int subscribeCount = 0;
  int unsubscribeCount = 0;

  /// Süpürme RPC'lerinin sunucu etkisini taklit etmek için.
  void Function(String gameId)? onCheckInviteExpiry;
  void Function(String gameId)? onCheckTurnTimeout;

  // ── Oynanış tarafı ──────────────────────────────────────────────────────
  Map<String, Object?>? stateRow;
  List<Map<String, Object?>> rackRows = [];
  List<Map<String, Object?>> moveRows = [];

  final submitted = <Map<String, Object?>>[];

  /// Her `submitMove` denemesinin `moveId`'si — DÜŞENLER DAHİL. İdempotency
  /// anahtarının denemeler arasında korunduğunu ancak düşen çağrının id'sini
  /// de görerek kanıtlayabiliriz (11 Eylül 2026 vakası).
  final submitAttempts = <String?>[];
  final aiTriggers = <String>[];

  /// `set_online_game_platform` çağrıları — (gameId, platform).
  final platformReports = <(String, String)>[];

  /// Telemetri hatasının oyunu ETKİLEMEDİĞİNİ kanıtlamak için.
  Object? platformFailWith;
  int gameStateCalls = 0;
  int gameSubscribeCount = 0;
  int gameUnsubscribeCount = 0;
  Object? submitFailWith;
  Object? aiFailWith;
  Object? gameLoadFailWith;

  /// subscribeGame'in verdiği geri çağrı — testler "sunucudan olay geldi"
  /// senaryosunu bununla sürer.
  void Function()? gameListener;

  void _maybeFail() {
    final f = failWith;
    if (f != null) throw f;
  }

  /// true ise liste ucu HİÇ CEVAP VERMEZ (asılı future) — "ağ cevabını
  /// beklemeden karar veriliyor mu?" testleri için.
  bool listHangs = false;

  /// İlk N `listMine()` çağrısı AĞ hatasıyla düşer, sonrakiler normal —
  /// "yarıda kalan istek boş liste gibi okunmasın" (21 Ağustos 2026).
  int netFailFirst = 0;
  int netFailCalls = 0;

  /// `netFailFirst` düşüşlerinin FIRLATACAĞI hata. Verilmezse taşıma
  /// istisnası. 504 gibi GEÇİCİ SUNUCU hataları ayrı bir daldan geçiyor
  /// (`isTransientServerError`), sahte uç yalnızca taşıma hatası
  /// üretebildiği sürece o dal ölçülemezdi (17 Eylül 2026).
  Object? netFailError;

  /// Web `hasValidSession` ikizi — oturum kapısı testleri için.
  bool sessionValid = true;

  @override
  bool get hasValidSession => sessionValid;

  @override
  Future<List<Map<String, Object?>>> listMine() async {
    // Sayaç EN BAŞTA: "tekrar denendi mi?" testleri düşen denemeleri de
    // saymak zorunda.
    listCalls++;
    _maybeFail();
    if (netFailCalls < netFailFirst) {
      netFailCalls++;
      throw netFailError ?? Exception('ClientException: Failed to fetch');
    }
    if (listHangs) return Completer<List<Map<String, Object?>>>().future;
    return [for (final r in rows) Map<String, Object?>.of(r)];
  }

  /// `create_online_game`in KENDİ reddi (ör. "Yalnızca arkadaşlarını davet
  /// edebilirsin.") — genel `failWith`ten ayrı, çünkü ekran o sırada
  /// yüklenmiş durumda ve öteki uçların çalışmaya devam etmesi gerekiyor.
  Object? createError;

  @override
  Future<String> create(
      int playerCount, List<Map<String, Object?>> slots) async {
    final ce = createError;
    if (ce != null) throw ce;
    _maybeFail();
    createdCounts.add(playerCount);
    createdSlots.add(slots);
    return 'new-game';
  }

  // ── Rastgele Oyuncu (3 Ekim 2026) ───────────────────────────────────────

  /// `list_random_games` satırları (şerit) ve `list_my_random_games`
  /// satırları (benim ilanlarım). Varsayılan boş = "ilan yok".
  List<Map<String, Object?>> randomRows = [];
  List<Map<String, Object?>> myRandomRows = [];

  /// `listMyRandom()` bu kadar çağrı AĞ hatasıyla düşer — "ilan listesi
  /// alınamadı" yolu için (`myRandom == null`).
  int myRandomNetFailFirst = 0;
  int myRandomNetFailCalls = 0;
  int myRandomCalls = 0;
  int randomListCalls = 0;
  final randomListOffsets = <int>[];

  /// `listRandom()` ağ hatası verir mi.
  bool randomListFails = false;

  final createdRandom = <(int, List<Map<String, Object?>>)>[];
  final acceptedRandom = <String>[];
  final leftRandom = <String>[];
  final cancelledRandom = <String>[];

  /// `create_random_game`/`accept_random_game` dönüşü (jsonb).
  Map<String, Object?> createRandomResult = {
    'joined': false,
    'game_id': 'ilan-1',
    'started': false,
  };
  Map<String, Object?> acceptRandomResult = {
    'joined': true,
    'game_id': 'ilan-1',
    'started': false,
    'seat': 1,
  };

  /// Sunucunun Türkçe reddi (P0001) gibi hatalar için.
  Object? createRandomError;
  Object? acceptRandomError;
  Object? leaveRandomError;

  /// Kabul/ayrıl/iptal sunucu etkisini taklit eder (liste satırlarını
  /// değiştirmek için).
  void Function(String gameId)? onAcceptRandom;
  void Function(String gameId)? onLeaveRandom;
  void Function(String gameId)? onCancelRandom;

  @override
  Future<Map<String, Object?>> createRandom(
      int playerCount, List<Map<String, Object?>> slots) async {
    final e = createRandomError;
    if (e != null) throw e;
    createdRandom.add((playerCount, slots));
    return createRandomResult;
  }

  @override
  Future<Map<String, Object?>> acceptRandom(String gameId) async {
    final e = acceptRandomError;
    acceptedRandom.add(gameId);
    if (e != null) throw e;
    onAcceptRandom?.call(gameId);
    return acceptRandomResult;
  }

  @override
  Future<void> leaveRandom(String gameId) async {
    final e = leaveRandomError;
    leftRandom.add(gameId);
    if (e != null) throw e;
    onLeaveRandom?.call(gameId);
  }

  @override
  Future<void> cancelRandom(String gameId) async {
    final e = leaveRandomError;
    cancelledRandom.add(gameId);
    if (e != null) throw e;
    onCancelRandom?.call(gameId);
  }

  @override
  Future<List<Map<String, Object?>>> listRandom(int limit, int offset) async {
    randomListCalls++;
    randomListOffsets.add(offset);
    if (randomListFails) {
      throw Exception('ClientException: Failed to fetch');
    }
    return [for (final r in randomRows) Map<String, Object?>.of(r)];
  }

  @override
  Future<List<Map<String, Object?>>> listMyRandom() async {
    myRandomCalls++;
    if (myRandomNetFailCalls < myRandomNetFailFirst) {
      myRandomNetFailCalls++;
      throw Exception('ClientException: Failed to fetch');
    }
    return [for (final r in myRandomRows) Map<String, Object?>.of(r)];
  }

  @override
  Future<void> notifyGameInvite(String gameId) async {
    final f = notifyFailWith;
    if (f != null) throw f;
    notified.add(gameId);
  }

  @override
  Future<void> respondInvite(String inviteId, bool accept) async {
    _maybeFail();
    responded.add((inviteId, accept));
  }

  @override
  Future<List<Map<String, Object?>>> turns(List<String> gameIds) async => [
        for (final r in turnRows)
          if (gameIds.contains(r['online_game_id'])) r
      ];

  @override
  Future<List<Map<String, Object?>>> deadlines(List<String> gameIds) async => [
        for (final r in deadlineRows)
          if (gameIds.contains(r['online_game_id'])) r
      ];

  @override
  Future<void> checkTurnTimeout(String gameId) async {
    turnTimeoutChecks.add(gameId);
    onCheckTurnTimeout?.call(gameId);
  }

  @override
  Future<void> checkInviteExpiry(String gameId) async {
    inviteExpiryChecks.add(gameId);
    onCheckInviteExpiry?.call(gameId);
  }

  /// Biten oyunun ham koltukları — oyun geçmişindeki "Tekrar Oyna" testleri
  /// doldurur. Varsayılan `null` = "erişilemedi", yani rövanşın hata dalı.
  Map<String, List<Map<String, Object?>>?> finishedSlots = {};

  @override
  Future<List<Map<String, Object?>>?> finishedGameSlots(
          String onlineGameId) async =>
      finishedSlots[onlineGameId];

  /// Bitişi görülmemiş oyunlar — testler tek tek doldurabilsin diye alan.
  List<String> unseenFinished = const [];

  /// `markFinishesSeen` çağrıları: `null` = toplu (sekme ziyareti),
  /// dolu = tek oyun (bitiş modalı). Sıra ve içerik testlerde sınanıyor.
  final List<String?> finishesSeenCalls = [];

  /// true ise işaretleme AĞ HATASI verir — "yalnızca sunucu onaylarsa
  /// sıfırla" kuralının negatif eşi için.
  bool failMarkFinishesSeen = false;

  /// true ise görülmemiş çekimi AĞ HATASI verir — "haber düşse de sayılar
  /// gelmeli" kuralının negatif eşi.
  bool unseenFinishedThrows = false;

  @override
  Future<List<String>> unseenFinishedGames() async {
    if (unseenFinishedThrows) throw Exception('ağ');
    return unseenFinished;
  }

  @override
  Future<void> markFinishesSeen({String? onlineGameId}) async {
    if (failMarkFinishesSeen) throw Exception('ağ');
    finishesSeenCalls.add(onlineGameId);
    unseenFinished = const [];
  }

  @override
  void Function() subscribe(void Function() onChange,
      {void Function()? onResubscribe}) {
    subscribeCount++;
    lastOnChange = onChange;
    lastOnResubscribe = onResubscribe;
    onChanges.add(onChange);
    if (onResubscribe != null) onResubscribes.add(onResubscribe);
    return () {
      unsubscribeCount++;
      onChanges.remove(onChange);
      if (onResubscribe != null) onResubscribes.remove(onResubscribe);
    };
  }

  /// Testler "sunucudan Realtime olayı geldi"yi buradan sürer.
  void Function()? lastOnChange;

  /// Testler kanalın KOPUP yeniden bağlanmasını buradan taklit eder.
  void Function()? lastOnResubscribe;

  /// ⚠ AYNI ANDA BİRDEN FAZLA ABONE OLABİLİR — `lastOn*` yalnızca SONUNCUSUNU
  /// tutar ve bu 27 Ağustos 2026'da bir testi sessizce yanlış yere baktırdı:
  /// `SetupScreen` (rozet) ve `LiveGamesTab` (liste) ikisi de abone oluyor,
  /// sekme açıkken `lastOnResubscribe` LİSTENİNKİNİ gösteriyordu; test
  /// listeyi tetikleyip rozetten sonuç bekliyordu. Birden fazla abonenin
  /// olabildiği yerde `fireAllOn*` kullan.
  final onChanges = <void Function()>[];
  final onResubscribes = <void Function()>[];

  void fireAllOnChange() {
    for (final f in [...onChanges]) {
      f();
    }
  }

  void fireAllOnResubscribe() {
    for (final f in [...onResubscribes]) {
      f();
    }
  }

  @override
  Future<Map<String, Object?>?> gameState(String gameId) async {
    final f = gameLoadFailWith;
    if (f != null) throw f;
    gameStateCalls++;
    return stateRow;
  }

  @override
  Future<List<Map<String, Object?>>> myRack(String gameId) async => rackRows;

  @override
  Future<List<Map<String, Object?>>> moves(String gameId) async => moveRows;

  @override
  Future<void> triggerAiTurn(String gameId) async {
    final f = aiFailWith;
    if (f != null) throw f;
    aiTriggers.add(gameId);
  }

  @override
  Future<void> setPlatform(String gameId, String platform) async {
    final f = platformFailWith;
    if (f != null) throw f;
    platformReports.add((gameId, platform));
  }

  @override
  Future<void> submitMove({
    required String gameId,
    required String action,
    List<Map<String, Object?>>? placements,
    List<String>? exchangeLetters,
    List<String> words = const [],
    List<Map<String, Object?>>? wordScores,
    int basePoints = 0,
    List<Map<String, Object?>> lostShares = const [],
    String? moveId,
  }) async {
    final f = submitFailWith;
    // ⚠ BAŞARISIZ denemeyi de kaydet: idempotency anahtarının denemeler
    // arasında KORUNDUĞUNU ancak düşen çağrının id'sini de görerek
    // kanıtlayabiliriz (11 Eylül 2026 vakası).
    submitAttempts.add(moveId);
    if (f != null) throw f;
    submitted.add({
      'moveId': moveId,
      'gameId': gameId,
      'action': action,
      'placements': placements,
      'exchangeLetters': exchangeLetters,
      'words': words,
      'wordScores': wordScores,
      'basePoints': basePoints,
      'lostShares': lostShares,
    });
  }

  @override
  void Function() subscribeGame(String gameId, void Function() onChange) {
    gameSubscribeCount++;
    gameListener = onChange;
    return () {
      gameUnsubscribeCount++;
      gameListener = null;
    };
  }
}

class FakeChatGateway implements ChatGateway {
  List<Map<String, Object?>> rows = [];
  List<String> mutes = [];
  List<String> activeReports = [];
  final sent = <(String, String)>[];
  final mutedCalls = <(String, String, bool)>[];
  final reportedCalls = <(String, String, String)>[];
  final withdrawnCalls = <String>[];

  Object? messagesFailWith;
  Object? sendFailWith;
  Object? mutesFailWith;
  Object? reportsFailWith;
  Object? muteFailWith;
  Object? reportFailWith;
  Object? withdrawFailWith;

  /// Doluysa `withdrawReports` tamamlanana kadar bekler — pencere istek
  /// sürerken kapatılınca ne olduğunu sınamak için (HA2-M2).
  Completer<void>? withdrawGate;

  /// subscribe'ın verdiği geri çağrı — testler "sunucudan yeni mesaj geldi"
  /// senaryosunu bununla sürer.
  void Function(Map<String, Object?> row)? insertListener;
  int subscribeCount = 0;
  int unsubscribeCount = 0;

  /// Kaç kez çekildi — ön plana dönüş tazelemesi bunu artırmalı.
  int messagesCalls = 0;

  @override
  Future<List<Map<String, Object?>>> messages(String gameId) async {
    messagesCalls++;
    final f = messagesFailWith;
    if (f != null) throw f;
    return rows;
  }

  @override
  Future<void> send(String gameId, String message) async {
    final f = sendFailWith;
    if (f != null) throw f;
    sent.add((gameId, message));
  }

  @override
  void Function() subscribe(
      String gameId, void Function(Map<String, Object?> row) onInsert) {
    subscribeCount++;
    insertListener = onInsert;
    return () => unsubscribeCount++;
  }

  @override
  Future<List<String>> myMutes() async {
    final f = mutesFailWith;
    if (f != null) throw f;
    return mutes;
  }

  @override
  Future<List<String>> myActiveReports() async {
    final f = reportsFailWith;
    if (f != null) throw f;
    return activeReports;
  }

  /// Sunucudaki okundu damgası (`online_game_chat_reads`) — `null` = satır
  /// yok. `markChatRead` sunucu gibi yalnızca İLERİ yazar.
  String? serverLastReadAt;
  Object? lastReadFailWith;
  Object? markReadFailWith;
  final markReadCalls = <(String, String)>[];

  @override
  Future<String?> chatLastReadAt(String gameId) async {
    final f = lastReadFailWith;
    if (f != null) throw f;
    return serverLastReadAt;
  }

  @override
  Future<void> markChatRead(String gameId, String readAt) async {
    final f = markReadFailWith;
    if (f != null) throw f;
    markReadCalls.add((gameId, readAt));
    final cur = serverLastReadAt;
    if (cur == null || DateTime.parse(readAt).isAfter(DateTime.parse(cur))) {
      serverLastReadAt = readAt;
    }
  }

  /// `list_blocked_users` satırları (`blocked_user_id`/`blocked_name`/
  /// `blocked_avatar_url`/`is_reported`) — sahte uç GERÇEK ucun ham şeklini
  /// döndürür, ayrıştırma `BlockedUser.fromJson`da sınansın.
  List<Map<String, Object?>> blockedRows = [];
  Object? moderationFailWith;
  final blockedCalls = <String>[];
  final unblockedCalls = <String>[];
  Object? blockFailWith;
  Object? unblockFailWith;

  @override
  Future<List<Map<String, Object?>>> blockedUsers() async {
    final f = moderationFailWith;
    if (f != null) throw f;
    return blockedRows;
  }

  @override
  Future<void> blockUser(String targetUserId) async {
    final f = blockFailWith;
    if (f != null) throw f;
    blockedCalls.add(targetUserId);
  }

  @override
  Future<void> unblockUser(String targetUserId) async {
    final f = unblockFailWith;
    if (f != null) throw f;
    unblockedCalls.add(targetUserId);
  }

  @override
  Future<void> setMute(String gameId, String targetUserId, bool muted) async {
    final f = muteFailWith;
    if (f != null) throw f;
    mutedCalls.add((gameId, targetUserId, muted));
  }

  @override
  Future<void> report(String gameId, String targetUserId, String reason) async {
    final f = reportFailWith;
    if (f != null) throw f;
    reportedCalls.add((gameId, targetUserId, reason));
  }

  @override
  Future<void> withdrawReports(String targetUserId) async {
    await withdrawGate?.future;
    final f = withdrawFailWith;
    if (f != null) throw f;
    withdrawnCalls.add(targetUserId);
  }

  /// Sunucudaki `chat_rules_version` — `null` = hiç kabul edilmemiş.
  int? rulesVersion;
  Object? rulesVersionFailWith;
  Object? acceptRulesFailWith;
  final acceptedRulesCalls = <int>[];

  @override
  Future<int?> chatRulesVersion() async {
    final f = rulesVersionFailWith;
    if (f != null) throw f;
    return rulesVersion;
  }

  @override
  Future<void> acceptChatRules(int version) async {
    final f = acceptRulesFailWith;
    if (f != null) throw f;
    acceptedRulesCalls.add(version);
    rulesVersion = version;
  }
}

Map<String, Object?> chatRow({
  required String id,
  required String senderUserId,
  required String message,
  String? createdAt,
}) =>
    {
      'id': id,
      'sender_user_id': senderUserId,
      'message': message,
      'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
    };

class FakeFriendsGateway implements FriendsGateway {
  @override
  String? currentUserId;
  FakeFriendsGateway({this.currentUserId = 'me'});

  List<Map<String, Object?>> friendsRows = [];
  final sentRequests = <String>[];

  /// Doluysa `listFriends` bunu fırlatır — "arkadaş listesi OKUNAMADI" yolu
  /// (rövanş planı hatada `null` alır, boş liste DEĞİL).
  Object? listFriendsFailWith;

  @override
  Future<List<Map<String, Object?>>> listFriends() async {
    final f = listFriendsFailWith;
    if (f != null) throw f;
    return friendsRows;
  }

  @override
  Future<String> sendRequest(String targetId) async {
    sentRequests.add(targetId);
    return 'pending';
  }

  @override
  Future<void> notifyFriendRequest(String friendId) async {}

  /// "Tüm oyuncular" (`list_users_for_friend`) ve arama satırları —
  /// `{'id','name','avatar_url','relation'}` biçiminde.
  List<Map<String, Object?>> usersRows = [];
  List<Map<String, Object?>> searchRows = [];
  final acceptedRequests = <String>[];

  @override
  Future<List<Map<String, Object?>>> searchUsers(String query) async =>
      searchRows;
  @override
  Future<List<Map<String, Object?>>> listUsers(int offset, int limit) async =>
      usersRows.skip(offset).take(limit).toList();
  @override
  Future<void> acceptRequest(String requesterId) async =>
      acceptedRequests.add(requesterId);
  @override
  Future<void> deleteRelation(String otherId) async {}
  @override
  Future<List<Map<String, Object?>>> listIncomingRequests() async => [];
  @override
  Future<Map<String, Object?>?> relationRow(String targetId) async => null;
  String? inviteToken;
  @override
  Future<String?> createInviteToken() async => inviteToken;
  @override
  Future<String?> inviteInfo(String token) async => null;
  @override
  Future<String?> acceptInvite(String token) async => null;

  List<Map<String, Object?>> outgoingRows = [];
  @override
  Future<List<Map<String, Object?>>> listOutgoingRequests() async =>
      outgoingRows;

  /// Canlı formun "Sık oynadıkların" şeridi — testler doldurur.
  List<String> frequent = const [];
  @override
  Future<List<String>> frequentOpponents(int limit) async =>
      frequent.take(limit).toList();
}

// ── Satır kurucuları (list_my_online_games şekli) ───────────────────────────

Map<String, Object?> slotHuman(String userId,
        {String? name, String? relation, String? inviteStatus, String? via}) =>
    {
      'type': 'human',
      'user_id': userId,
      'name': name ?? userId,
      'avatar_url': null,
      'relation': relation,
      'invite_status': inviteStatus,
      if (via != null) 'via': via,
    };

/// Hesabı silinmiş bir oyuncunun koltuğu: uuid `online_games.slots` içinde
/// KALIR (koltuk eşlemesi ötekinin arşivi için gerekli) ama `profiles`
/// satırı gittiğinden `list_my_online_games` adı NULL döndürür.
Map<String, Object?> slotDeletedHuman(String userId) => {
      'type': 'human',
      'user_id': userId,
      'name': null,
      'avatar_url': null,
      'relation': null,
      'invite_status': null,
    };

const Map<String, Object?> slotAi = {'type': 'ai'};

/// Ham AÇIK koltuk (`list_my_random_games`, Rastgele Oyuncu).
const Map<String, Object?> slotOpen = {'type': 'open'};

/// Eski istemci MASKESİ: `list_my_online_games` açık koltuğu böyle döndürür.
/// ⚠ `type == 'ai'` — gerçek Yapay Zeka'dan TEK farkı `open: true`.
const Map<String, Object?> slotOpenMasked = {'type': 'ai', 'open': true};

/// `list_random_games` satırı (şerit kartı).
Map<String, Object?> randomListingRow({
  required String id,
  String creatorId = 'kurucu',
  String? creatorName = 'Ayşe',
  int playerCount = 2,
  List<String>? seats,
  int? openSeats,
  String? createdAt,
}) {
  final koltuklar = seats ??
      [
        'creator',
        for (var i = 1; i < playerCount; i++) 'open',
      ];
  return {
    'id': id,
    'player_count': playerCount,
    'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
    'creator_id': creatorId,
    'creator_name': creatorName,
    'creator_avatar_url': null,
    'seats': koltuklar,
    'open_seats': openSeats ?? koltuklar.where((s) => s == 'open').length,
  };
}

/// `list_my_random_games` satırı.
Map<String, Object?> myRandomRow({
  required String id,
  String myRole = 'creator',
  String status = 'pending',
  int playerCount = 2,
  List<Map<String, Object?>>? slots,
  String? createdAt,
  String? expiresAt,
  String? myInviteId,
}) {
  final koltuklar = slots ??
      [
        slotHuman('me', name: 'Ironman', relation: 'self'),
        for (var i = 1; i < playerCount; i++) slotOpen,
      ];
  final bos = koltuklar.where((s) => s['type'] == 'open').length;
  return {
    'id': id,
    'created_by': 'me',
    'player_count': playerCount,
    'status': status,
    'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
    'expires_at': expiresAt ??
        DateTime.now().toUtc().add(const Duration(days: 7)).toIso8601String(),
    'slots': koltuklar,
    'filled_seats': koltuklar.length - bos,
    'open_seats': bos,
    'my_role': myRole,
    'my_invite_id': myInviteId,
  };
}

/// `created_by` BİLEREK nullable: kurucusu hesabını silmiş bir oyunda sunucu
/// NULL döndürüyor (`on delete set null`, bkz. account-deletion kararı).
/// Koltuklardaki uuid ise silinmiyor — bu yüzden varsayılan koltuk kurgusu
/// `createdBy` null olsa bile kurucunun eski uuid'sini taşımaya devam eder,
/// tıpkı üretimdeki satır gibi.
Map<String, Object?> gameRow({
  required String id,
  required String myId,
  String? createdBy = 'esiner',
  int playerCount = 2,
  String status = 'active',
  String myRole = 'invitee',
  String? myInviteStatus,
  String? myInviteId,
  String? createdAt,
  List<Map<String, Object?>>? slots,
}) =>
    {
      'id': id,
      'created_by': createdBy,
      'player_count': playerCount,
      'status': status,
      'slots': slots ??
          [
            if (createdBy == null)
              slotDeletedHuman('silinmis-kurucu-uuid')
            else
              slotHuman(createdBy, name: 'Esiner', relation: 'accepted'),
            slotHuman(myId,
                name: 'Ironman',
                relation: 'self',
                inviteStatus: myInviteStatus),
          ],
      'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
      'my_role': myRole,
      'my_invite_status': myInviteStatus,
      'my_invite_id': myInviteId,
    };

OnlineGame game(Map<String, Object?> row) => OnlineGame.fromJson(row);

User fakeUser(String id) => User(
      id: id,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
      email: '$id@ornek.com',
    );

/// `list_blocked_users` ham satırı (bkz. `FakeChatGateway.blockedRows`).
Map<String, Object?> blockedRow(String id, String name,
        {bool reported = false}) =>
    {
      'blocked_user_id': id,
      'blocked_name': name,
      'blocked_avatar_url': null,
      'is_reported': reported,
    };

/// `unblockUser` listeden de düşer — gerçek sunucudaki gibi; temel
/// `FakeChatGateway` yalnızca çağrıyı kaydeder (liste sabit kalır).
class UnblockingChatGateway extends FakeChatGateway {
  @override
  Future<void> unblockUser(String targetUserId) async {
    await super.unblockUser(targetUserId);
    blockedRows.removeWhere((r) => r['blocked_user_id'] == targetUserId);
  }
}
