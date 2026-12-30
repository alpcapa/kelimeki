// Canlı oyun tahtası — OnlineGameScreen portunun testleri. Veri katmanı
// (loadGame/buildMoveHistory), GameController'ın koltuk sabitlemesi
// (actingSeat — Canlı'nın en ince kuralı) ve ekran akışları: sıra banner'ı,
// sıra bende değilken taş yerleştirme ("egzersiz"), gerçek hamle gönderimi,
// pas, YZ turu tetikleme, süre taraması, Realtime tazelenmesi.
// Gerçek RPC'ler/Realtime cihazda doğrulanacak (mobile/TESTING.md, bölüm 11).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/auth_service.dart';
import 'package:kelimeki/src/data/chat_api.dart';
import 'package:kelimeki/src/data/friends_api.dart';
import 'package:kelimeki/src/ui/text_scale.dart' show kMaxTextScale;
import 'package:kelimeki/src/ui/theme.dart';
import 'package:kelimeki/src/util/online_status.dart';
import 'package:kelimeki/src/data/online_games_api.dart';
import 'package:kelimeki/src/storage/app_storage.dart';
import 'package:kelimeki/src/game/game_controller.dart';
import 'package:kelimeki/src/ui/game/neo_box.dart'
    show ShapeDecorationWithCssShadows;
import 'package:kelimeki/src/ui/game/dialog_shell.dart' show KDialogCard;
import 'package:kelimeki/src/ui/game/neo_button.dart' show NeoButton;
import 'package:kelimeki/src/ui/tokens.dart' show kRed;
import 'package:kelimeki/src/ui/game/board_widget.dart'
    show BoardWidget, DashedBorderPainter;
import 'package:kelimeki/src/ui/game/rack_widget.dart' show RackWidget;
import 'package:kelimeki/src/ui/game/tile_widget.dart' show TileWidget;
import 'package:kelimeki/src/util/offline_notice.dart';
import 'package:kelimeki/src/ui/live/online_game_screen.dart';
import 'package:kelimeki_core/kelimeki_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/fake_online_gateway.dart';
import 'support/real_io.dart';
import 'support/test_fonts.dart';
import 'support/test_view.dart';

late SetWordSource words;

Tile t(String letter) => Tile(letter: letter, pts: letterPoints(letter));

Player _player(String name,
        {required bool isAI, required int index, required List<Tile> rack}) =>
    Player(
      name: name,
      corners: cornersFor(2)[index],
      colorIndex: index,
      isAI: isAI,
      surrendered: false,
      rack: rack,
      score: 0,
      bestMoveScore: 0,
      bestWordScore: 0,
      longestWord: '',
      moveCount: 0,
      moveScoreSum: 0,
    );

/// Rafım: KELİME + joker (game_screen_test ile aynı kurulum — (0,0)'dan
/// başlayan KELİME köşe hücresine değer ve 7 puan eder).
List<Tile> get myRackTiles => [
      t('K'),
      t('E'),
      t('L'),
      t('İ'),
      t('M'),
      t('E'),
      const Tile(letter: '?', pts: 0),
    ];

GameState _baseState({bool opponentIsAi = false}) => GameState(
      phase: GamePhase.play,
      startedAt: '',
      multiSession: false,
      endReason: EndReason.normal,
      board: createEmptyBoard(),
      bag: List<Tile>.filled(60, const Tile(letter: 'A', pts: 1)),
      bonuses: buildInitialBonuses(),
      placed: const {},
      players: [
        _player('Ironman', isAI: false, index: 0, rack: myRackTiles),
        _player(opponentIsAi ? 'Yapay Zeka 2' : 'Esiner',
            isAI: opponentIsAi,
            index: 1,
            rack: List<Tile>.filled(7, const Tile(letter: 'A', pts: 1))),
      ],
      current: 0,
      selectedTile: null,
      swapMode: false,
      swapSelection: const [],
      turnCount: 0,
      consecutivePasses: 0,
      isGameOver: false,
      message: '',
      messageType: MessageKind.none,
      lastMoveCells: const [],
      moveHistory: const [],
    );

/// GameState → `online_game_states` satırının JSON şekli (sunucunun public
/// kopyası: raf YOK, yalnızca rackCount).
Map<String, Object?> stateJson(
  GameState s, {
  int? current,
  int? turnCount,
  bool isGameOver = false,
}) =>
    {
      'board': [
        for (final row in s.board) [for (final tile in row) tile?.toJson()]
      ],
      'bonuses': {for (final e in s.bonuses.entries) e.key: 'TW'},
      'players': [
        for (final p in s.players)
          {
            'name': p.name,
            'corners': p.corners,
            'colorIndex': p.colorIndex,
            'isAI': p.isAI,
            'surrendered': p.surrendered,
            'rackCount': p.rack.length,
            'score': p.score,
            'bestMoveScore': p.bestMoveScore,
            'bestWordScore': p.bestWordScore,
            'longestWord': p.longestWord,
            'moveCount': p.moveCount,
            'moveScoreSum': p.moveScoreSum,
          }
      ],
      'current': current ?? s.current,
      'turn_count': turnCount ?? s.turnCount,
      'consecutive_passes': s.consecutivePasses,
      'is_game_over': isGameOver,
      'end_reason': null,
      'last_move_cells': const <List<int>>[],
      'bag_count': s.bag.length,
      'started_at': s.startedAt,
    };

int _dbSeq = 0;

/// Gerçek (ffi) SQLite depo — `online_game_chat_test.dart`taki aynı köprü.
Future<AppStorage> newStorageForWidget(WidgetTester tester) async {
  late AppStorage storage;
  await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('kelimeki-draft-test');
    storage = await AppStorage.open(
      factory: databaseFactoryFfi,
      path: '${dir.path}/t${_dbSeq++}.db',
      prefs: await SharedPreferences.getInstance(),
      nowMs: () => DateTime.now().millisecondsSinceEpoch,
    );
  });
  return storage;
}

/// Boş tahta + verilen hücrelerde RAKİBİN (owner 1) taşı.
Board oppBoard(List<(int, int)> cells) {
  final b = [for (final row in createEmptyBoard()) List<Tile?>.of(row)];
  for (final (r, c) in cells) {
    b[r][c] = const Tile(letter: 'K', pts: 5, owner: 1);
  }
  return b;
}

Finder rackTile(int i) => find.byKey(ValueKey('rack-$i'));
Finder boardCell(int r, int c) => find.byKey(ValueKey('cell-$r-$c'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUpAll(() async {
    await loadAppFonts();
    final f = File('assets/dictionary/words_tr.txt');
    words = SetWordSource(const LineSplitter()
        .convert(f.readAsStringSync())
        .where((w) => w.isNotEmpty));
    expect(words.contains('kelime'), isTrue);
  });

  // Parça 59: "Tekrar Oyna" biten oyunun kadrosunu aynen taşır.
  // `create_online_game`'in üç kısıtı burada kanıtlanıyor: çağıran BAŞTA,
  // YZ SONDA, ve RPC'ye yalnız type+user_id gidiyor (name/relation değil).
  group('rematchSlots', () {
    test('çağıran kurucu DEĞİLSE bile ilk koltuğa geçer', () {
      final g = OnlineGame.fromJson(gameRow(
        id: 'g1',
        myId: 'me',
        createdBy: 'esiner',
        myRole: 'invitee',
      ));
      final slots = rematchSlots(g.slots, 'me');
      expect([
        for (final s in slots) s.toJson()
      ], [
        {'type': 'human', 'user_id': 'me'},
        {'type': 'human', 'user_id': 'esiner'},
      ]);
    });

    test('4 kişilik: YZ koltuğu SONDA kalır, insan sırası korunur', () {
      final g = OnlineGame.fromJson(gameRow(
        id: 'g1',
        myId: 'me',
        createdBy: 'a',
        playerCount: 4,
        slots: [
          slotHuman('a', name: 'A'),
          slotHuman('b', name: 'B'),
          slotHuman('me', name: 'Ironman', relation: 'self'),
          slotAi,
        ],
      ));
      expect([
        for (final s in rematchSlots(g.slots, 'me')) s.toJson()
      ], [
        {'type': 'human', 'user_id': 'me'},
        {'type': 'human', 'user_id': 'a'},
        {'type': 'human', 'user_id': 'b'},
        {'type': 'ai'},
      ]);
    });
  });

  group('buildMoveHistory', () {
    test('bölge vergisi AYRI satır olur; pas/değiştir action taşır', () {
      final rows = [
        OnlineMoveRow(
          turn: 0,
          playerIndex: 0,
          action: 'play',
          words: const ['KELİME'],
          points: 7,
          lostShares: const [LostShare(to: 1, amount: 3)],
          tileCount: 6,
          finishJokerCount: 0,
          bingo: true,
        ),
        const OnlineMoveRow(
          turn: 1,
          playerIndex: 1,
          action: 'exchange',
          words: [],
          points: 0,
          lostShares: [],
          tileCount: 3,
          finishJokerCount: 0,
          bingo: false,
        ),
        const OnlineMoveRow(
          turn: 2,
          playerIndex: 0,
          action: 'pass',
          words: [],
          points: 0,
          lostShares: [],
          tileCount: 0,
          finishJokerCount: 0,
          bingo: false,
        ),
      ];
      final h = buildMoveHistory(rows);
      expect(h, hasLength(4)); // play + vergi satırı + exchange + pass
      expect(h[0].action, isNull);
      expect(h[0].bingo, isTrue);
      expect(h[0].lostShares, hasLength(1));
      // Vergi satırı: alan oyuncu adına, invasionFrom dolu.
      expect(h[1].player, 1);
      expect(h[1].points, 3);
      expect(h[1].invasionFrom, 0);
      expect(h[2].action, 'exchange');
      expect(h[2].tileCount, 3);
      expect(h[3].action, 'pass');
      expect(h[3].tileCount, isNull);
    });
  });

  group('OnlineGamesRepo.loadGame', () {
    test('state + kendi rafım + hamleler birlikte çözülür', () async {
      final s = _baseState();
      final gw = FakeOnlineGamesGateway()
        ..stateRow = stateJson(s)
        ..rackRows = [for (final tile in myRackTiles) tile.toJson()]
        ..moveRows = [
          {
            'turn': 0,
            'player_index': 1,
            'action': 'pass',
            'words': <String>[],
            'points': 0,
            'lost_shares': null,
            'tile_count': 0,
            'finish_joker_count': 0,
            'bingo': false,
          }
        ];
      final snap = await OnlineGamesRepo(gw).loadGame('g1');
      expect(snap, isNotNull);
      expect(snap!.state.players, hasLength(2));
      expect(snap.myRack.map((t) => t.letter).join(), 'KELİME?');
      expect(snap.moves.single.action, 'pass');
    });

    test('state satırı yoksa / hata olursa null', () async {
      final gw = FakeOnlineGamesGateway(); // stateRow null
      expect(await OnlineGamesRepo(gw).loadGame('g1'), isNull);
      gw.gameLoadFailWith = Exception('ağ');
      expect(await OnlineGamesRepo(gw).loadGame('g1'), isNull);
    });
  });

  group('GameController.actingSeat (Canlı koltuk sabitleme)', () {
    test('sıra rakipteyken PLACE_TILE BENİM rafımdan işler, current korunur',
        () {
      final c = GameController(
          words: words, autoPlayAi: false, nowIso: () => '', actingSeat: 0);
      // Sunucu state'i: sıra 1. oyuncuda.
      c.restore(_baseState().copyWith(current: 1));
      c.dispatch(const PlaceTileAction(r: 0, c: 0, rackIndex: 0));

      expect(c.state.placed[cellKey(0, 0)]?.letter, 'K');
      // Taş BENİM rafımdan düştü (rakibinkinden değil).
      expect(c.state.players[0].rack, hasLength(6));
      expect(c.state.players[1].rack, hasLength(7));
      // Sunucu sırası korundu — sabitleme yalnızca reduce süresince.
      expect(c.state.current, 1);
      // Taşın sahibi de ben olmalıyım (Board rengi buradan geliyor).
      expect(c.state.placed[cellKey(0, 0)]?.owner, 0);
    });

    test('no-op action orijinal state nesnesini korur', () {
      final c = GameController(
          words: words, autoPlayAi: false, nowIso: () => '', actingSeat: 0);
      c.restore(_baseState().copyWith(current: 1));
      final before = c.state;
      // Dolu olmayan ama geçersiz indeks → reducer no-op.
      c.dispatch(const PlaceTileAction(r: 0, c: 0, rackIndex: 99));
      expect(identical(c.state, before), isTrue);
    });

    test('actingSeat verilmezse davranış değişmez (yerel oyun)', () {
      final c =
          GameController(words: words, autoPlayAi: false, nowIso: () => '');
      c.restore(_baseState().copyWith(current: 1));
      c.dispatch(const PlaceTileAction(r: 0, c: 0, rackIndex: 0));
      // Sıra 1'de olduğundan taş 1. oyuncunun rafından düşer (yerel kural).
      expect(c.state.players[1].rack, hasLength(6));
      expect(c.state.players[0].rack, hasLength(7));
    });
  });

  group('OnlineGameScreen', () {
    Future<FakeOnlineGamesGateway> pumpScreen(
      WidgetTester tester, {
      int current = 0,
      bool opponentIsAi = false,
      String myUserId = 'me',
      List<Map<String, Object?>>? moveRows,
      GlobalKey? boundaryKey,
      bool isGameOver = false,
      OnlineStatus? onlineStatus,
      double textScale = 1.0,
      Size view = const Size(420, 900),
      ChatRepo? chat,
      FriendsRepo? friends,
      Future<AppStorage>? storage,
      Board? board,
      int turnCount = 0,
    }) async {
      await setPhoneViewSize(tester, view);
      final s0 = _baseState(opponentIsAi: opponentIsAi);
      final s = board == null ? s0 : s0.copyWith(board: board);
      final gw = FakeOnlineGamesGateway()
        ..stateRow = stateJson(s,
            current: current, turnCount: turnCount, isGameOver: isGameOver)
        ..rackRows = [for (final tile in myRackTiles) tile.toJson()]
        ..moveRows = moveRows ?? const [];
      final row = gameRow(
        id: 'g1',
        myId: 'me',
        status: 'active',
        slots: [
          slotHuman('me', name: 'Ironman', relation: 'self'),
          if (opponentIsAi) slotAi else slotHuman('esiner', name: 'Esiner'),
        ],
      );
      Widget screen = OnlineGameScreen(
        game: game(row),
        myUserId: myUserId,
        onlineGames: OnlineGamesRepo(gw),
        words: words,
        auth: AuthService.fake(user: fakeUser('me')),
        onlineStatus: onlineStatus,
        chat: chat,
        friends: friends,
        storage: storage,
      );
      if (boundaryKey != null) {
        screen = RepaintBoundary(key: boundaryKey, child: screen);
      }
      await tester.pumpWidget(MaterialApp(
        theme: kelimekiTheme(),
        home: textScale == 1.0
            ? screen
            : Builder(
                builder: (ctx) => MediaQuery(
                  data: MediaQuery.of(ctx)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: screen,
                ),
              ),
      ));
      await tester.pump(); // initState → loadGame (sahte uç, mikrotask)
      await tester.pump();
      return gw;
    }

    /// Ekranın periyodik Timer'ı dispose'da iptal ediliyor — test sonunda
    /// ağacı söküp bunu tetiklemezsek "A Timer is still pending" düşer.
    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    }

    // Yükseklik bütçesi (ROADMAP #38) — yerel ekranın kapısı
    // `board_fit_test.dart`ta. Canlı ekranın başlığı web'de 6 px UZUNDU
    // (`BOARD_CHROME_PX`in +7 payı); portta ayrıca ölçülüyor.
    //
    // ⚠ İKİ DURUM, İKİ İDDİA (27 Eylül 2026'da ölçüldü):
    //  - SIRA BENDE: alt şerit TAMAMEN ekranın içinde (1104×768 → PAS GEÇ'in
    //    altı 765, 1180×820 → 817). Oynanabilirliğin ölçüsü bu.
    //  - SIRA RAKİPTE / YZ'DE: mesaj satırının yerine bekleme bandı geliyor
    //    (`_TurnBanner`, web'de de 30 → ~43 px) ve PAS GEÇ'in altı 9 px
    //    taşıyor (777 · 829). Bilerek KABUL: o anda butonlar zaten pasif,
    //    raf ve bant görünür; sıra gelince bant kalkar ve şerit sığar.
    //    Kapatmak porta özel bir krom terimi (tahtayı web'dekinden küçük
    //    çizmek) demekti — `board_fit.dart`ın "üç sabit birebir" kararı.
    //    Burada yalnızca taşmanın 9 px'i AŞMADIĞI ve rafın tam göründüğü
    //    kilitli: başlık/bant büyürse bu test düşer.
    //  ⚠ 1 Ekim 2026: cihazda (yatay iPad, sıra bende) 3 px'lik pay YETMEDİ;
    //    port başlığı web geometrisine indi (kartın üstü 88 → 63,
    //    `game_header.dart`). Artık iki durumda da şerit ekranın içinde.
    for (final (ad, current, ai) in const [
      ('sıra bende', 0, false),
      ('sıra rakipte', 1, false),
      ('sıra YZ\'de', 1, true),
    ]) {
      for (final view in const [Size(1104, 768), Size(1180, 820)]) {
        testWidgets(
            'yükseklik bütçesi — $ad, ${view.width.toInt()}×${view.height.toInt()}',
            (tester) async {
          await pumpScreen(tester,
              current: current, opponentIsAi: ai, view: view);
          expect(tester.takeException(), isNull);
          final pas = tester.getRect(find
              .ancestor(
                  of: find.text('PAS GEÇ').first,
                  matching: find.byType(GestureDetector))
              .first);
          final raf = tester.getRect(find.byType(RackWidget));
          expect(raf.bottom, lessThanOrEqualTo(view.height),
              reason: 'raf ekranın altına taşıyor');
          // 1 Ekim 2026: başlık web'e inince sıra bende ≥16 px pay,
          // bekleme bandıyla bile (eskiden +9 taşıyordu) şerit ekranın
          // İÇİNDE — iPad cihaz turunda 3 px'lik pay yetmedi.
          expect(pas.bottom,
              lessThanOrEqualTo(view.height - (current == 0 ? 16 : 0)),
              reason: 'alt şerit ekranın altına taşıyor: ${pas.bottom}');
          await unmount(tester);
        });
      }
    }

    testWidgets('katılımcı değilsen dürüst uyarı', (tester) async {
      await pumpScreen(tester, myUserId: 'baskasi');
      expect(find.text('Bu oyunun katılımcısı değilsin.'), findsOneWidget);
      expect(find.text('GERİ DÖN'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('sıra rakipte: banner, süre taraması, YZ tetiklenmez',
        (tester) async {
      final gw = await pumpScreen(tester, current: 1);
      expect(find.textContaining('SIRA: ESİNER'), findsOneWidget);
      expect(gw.turnTimeoutChecks, ['g1']);
      expect(gw.aiTriggers, isEmpty); // rakip insan
      await unmount(tester);
    });

    // Kardeş ekran (game_screen.dart) uyarının KENDİSİNİ ve reaktifliğini
    // test ediyor; buradaki soru yalnızca KABLO: iki ekran da BoardWidget'a
    // onlineStatus'u geçmek ZORUNDA (bilinçli kod tekrarı çifti — biri
    // atlanırsa uyarı yalnızca bir ekranda çıkar ve hiçbir derleyici bunu
    // yakalamaz).
    testWidgets('Canlı ekranda da "Çevrimdışı" uyarısı çıkar (kablo)',
        (tester) async {
      await pumpScreen(tester,
          current: 0, onlineStatus: OnlineStatus.fake(online: false));
      expect(find.text('Çevrimdışı'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets(
        'TORBA sayacı ayrı stilli — game_screen.dart ile AYNI NeoButton '
        'richLabel deseni (bkz. mobile/CLAUDE.md Parça 26)', (tester) async {
      await pumpScreen(tester, current: 0);
      // _baseState: bag 60 taş.
      final torbaText = tester.widget<Text>(find.text('TORBA 60'));
      final richLabel = torbaText.textSpan as TextSpan;
      final countSpan = richLabel.children!
          .whereType<TextSpan>()
          .firstWhere((s) => s.text == '60');
      expect(countSpan.style!.fontSize, 11);
      expect(countSpan.style!.color, const Color(0xFF2563EB));
      await unmount(tester);
    });

    testWidgets('sıra YZ koltuğunda: nabızlı banner + play-ai-turn tetiklenir',
        (tester) async {
      final gw = await pumpScreen(tester, current: 1, opponentIsAi: true);
      expect(find.textContaining('HAMLESİNİ HESAPLIYOR'), findsOneWidget);
      expect(gw.aiTriggers, ['g1']);
      await unmount(tester);
    });

    testWidgets(
        'sıra rakipteyken taş yerleştirilebilir (egzersiz): banner yerini '
        'mesaja bırakır, OYNA pasif kalır', (tester) async {
      final gw = await pumpScreen(tester, current: 1);

      for (var c = 0; c < 6; c++) {
        await tester.tap(rackTile(0));
        await tester.pump();
        await tester.tap(boardCell(0, c));
        await tester.pump();
      }
      // Geçerlilik geri bildirimi sıra bende değilken de çalışır.
      expect(find.text('+7'), findsOneWidget);
      expect(find.textContaining('SIRA: ESİNER —'), findsNothing);
      expect(find.text('Kelime geçerli — Sıra: Esiner'), findsOneWidget);

      // OYNA pasif: dokunmak hiçbir şey göndermez.
      await tester.tap(find.text('OYNA'));
      await tester.pump();
      expect(gw.submitted, isEmpty);
      await unmount(tester);
    });

    testWidgets('sıra bende: KELİME → OYNA → submit_move doğru payload',
        (tester) async {
      final gw = await pumpScreen(tester, current: 0);

      expect(find.textContaining('kendi köşenden'), findsOneWidget);
      for (var c = 0; c < 6; c++) {
        await tester.tap(rackTile(0));
        await tester.pump();
        await tester.tap(boardCell(0, c));
        await tester.pump();
      }
      expect(find.text('Oyna tuşuyla kelimeyi onayla.'), findsOneWidget);

      await tester.tap(find.text('OYNA'));
      await tester.pump();
      await tester.pump();

      expect(gw.submitted, hasLength(1));
      final sent = gw.submitted.single;
      expect(sent['gameId'], 'g1');
      expect(sent['action'], 'play');
      expect(sent['words'], ['KELİME']);
      expect(sent['basePoints'], 7);
      expect(sent['lostShares'], isEmpty); // rakip bölgesine değmiyor
      final placements = sent['placements']! as List<Map<String, Object?>>;
      expect(placements, hasLength(6));
      expect(placements.first['r'], 0);
      expect(placements.first['letter'], 'K');
      await unmount(tester);
    });

    // Uçak modunda listeden bir Canlı oyuna dokununca ekran sonsuza dek
    // "Yükleniyor…"da asılı kalıyordu: yükleme başarısız olunca `_refresh`
    // sessizce dönüyor ("ekran korunur" — TAZELEMEDE doğru, İLK yüklemede
    // korunacak bir şey yok). Kullanıcı bunu yayındaki webde bildirdi
    // (14 Ağustos 2026). Negatif eş: `if (!_loaded) _loadFailed = true`
    // satırı kaldırılırsa bu test düşer.
    testWidgets('ilk yükleme başarısızsa "Yükleniyor…" yerine panel çıkar',
        (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      final gw = FakeOnlineGamesGateway()
        ..gameLoadFailWith = Exception('ClientException: Failed to fetch');
      final row = gameRow(
        id: 'g1',
        myId: 'me',
        status: 'active',
        slots: [
          slotHuman('me', name: 'Ironman', relation: 'self'),
          slotHuman('esiner', name: 'Esiner'),
        ],
      );
      await tester.pumpWidget(MaterialApp(
        theme: kelimekiTheme(),
        home: OnlineGameScreen(
          game: game(row),
          myUserId: 'me',
          onlineGames: OnlineGamesRepo(gw),
          words: words,
          auth: AuthService.fake(user: fakeUser('me')),
        ),
      ));
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Yükleniyor…'), findsNothing);
      expect(find.text(kOfflineLiveTitle), findsOneWidget);
      expect(find.text('TEKRAR DENE'), findsOneWidget);
      // Kart İÇERİĞİNE göre küçülmeli. `NeoBox` çocuğunu `SizedBox.expand`
      // ile sarıyor (boyutu dışarıdan belli olan yerler için) — `Center`
      // altında kullanılınca kartı ekran boyu beyaz bir dikdörtgene
      // çeviriyordu (14 Ağustos 2026, kullanıcı cihazda "bozuk" bildirdi).
      // Negatif eş: DecoratedBox yerine NeoBox konursa yükseklik 251 → 900.
      final card = find
          .ancestor(
              of: find.text(kOfflineLiveTitle),
              matching: find.byType(DecoratedBox))
          .first;
      expect(tester.getSize(card).height, lessThan(400));
      expect(find.text('← ${trUpper(kOfflineBackLabel)}'), findsOneWidget);

      // Bağlantı dönünce "Tekrar Dene" gerçekten yükleyebilmeli.
      gw
        ..gameLoadFailWith = null
        ..stateRow = stateJson(_baseState(), current: 0)
        ..rackRows = [for (final tile in myRackTiles) tile.toJson()];
      await tester.tap(find.text('TEKRAR DENE'));
      await tester.pumpAndSettle();
      expect(find.text(kOfflineLiveTitle), findsNothing);
      expect(find.text('OYNA'), findsOneWidget);
      await unmount(tester);
    });

    // Ağ hatasında ham "ClientException: Failed to fetch…" yerine ne olduğunu
    // anlatan metin; sunucunun KENDİ reddi ise olduğu gibi kalmalı.
    testWidgets('çevrimdışı hamlede açıklayıcı metin, sunucu reddi ham hâliyle',
        (tester) async {
      final gw = await pumpScreen(tester, current: 0);
      gw.submitFailWith = Exception('ClientException: Failed to fetch');
      await tester.tap(find.text('PAS GEÇ'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'PAS GEÇ')));
      await tester.pumpAndSettle();
      expect(find.text(kOfflineMoveNotice), findsOneWidget);
      expect(find.textContaining('Failed to fetch'), findsNothing);

      gw.submitFailWith = Exception('Sıra sende değil.');
      await tester.tap(find.text('PAS GEÇ'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'PAS GEÇ')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sıra sende değil.'), findsOneWidget);
      await unmount(tester);
    });

    // ⚠ SAHTE "Sıra sende değil." — 11 Eylül 2026, kullanıcı iPhone'da
    // yaşadı: taşları koydu, OYNA'ya bastı, ekranda hata gördü, GERİ
    // dönünce hamlenin ASLINDA OYNANDIĞINI gördü. Canlıdan doğrulandı:
    // sunucuda hamlenin TEK satırı vardı, yani ilk gönderim ulaşmıştı.
    //
    // Mekanizma: sunucunun idempotency kontrolü doğru yerde duruyor (turn
    // kontrolünden ÖNCE), ama anahtar `OnlineApi`nin İÇİNDE üretiliyordu ve
    // dışarı hiç açılmıyordu. Kullanıcı hatayı görüp tekrar denediğinde
    // gönderim TAZE bir UUID ile gidiyor, sunucu bunu YENİ bir hamle sanıyor
    // ve sıra çoktan geçtiği için reddediyordu.
    //
    // Negatif eş: `_moveIdFor` yerine her çağrıda `uuidV4()` üretilirse
    // DÜŞER (id'ler ayrışır).
    testWidgets('aynı hamlenin İKİNCİ denemesi AYNI moveId ile gider',
        (tester) async {
      final gw = await pumpScreen(tester, current: 0);

      Future<void> pasDene() async {
        await tester.tap(find.text('PAS GEÇ'));
        await tester.pumpAndSettle();
        await tester.tap(find.descendant(
            of: find.byType(KDialogCard),
            matching: find.widgetWithText(NeoButton, 'PAS GEÇ')));
        await tester.pumpAndSettle();
      }

      gw.submitFailWith = Exception('Sıra sende değil.');
      await pasDene();
      gw.submitFailWith = null;
      await pasDene();

      expect(gw.submitAttempts, hasLength(2));
      expect(gw.submitAttempts[0], isNotNull);
      expect(gw.submitAttempts[1], gw.submitAttempts[0],
          reason: 'ikinci deneme yeni bir UUID taşırsa sunucunun idempotency '
              'kontrolü devreye giremez ve sahte "Sıra sende değil." geri '
              'gelir');
      await unmount(tester);
    });

    // Başarıdan SONRA anahtar TEMİZLENMELİ, yoksa bir sonraki tur aynı
    // id'yi taşır ve sunucu onu "zaten işledim" sayıp hamleyi SESSİZCE
    // yutar — düzeltmenin ters yöndeki hatası bu olurdu.
    testWidgets('başarılı gönderimden sonra moveId YENİLENİR', (tester) async {
      final gw = await pumpScreen(tester, current: 0);

      Future<void> pasDene() async {
        await tester.tap(find.text('PAS GEÇ'));
        await tester.pumpAndSettle();
        await tester.tap(find.descendant(
            of: find.byType(KDialogCard),
            matching: find.widgetWithText(NeoButton, 'PAS GEÇ')));
        await tester.pumpAndSettle();
      }

      await pasDene();
      await pasDene();

      expect(gw.submitAttempts, hasLength(2));
      expect(gw.submitAttempts[1], isNot(gw.submitAttempts[0]));
      await unmount(tester);
    });

    // Gönderim hatası, taşlar TAHTADAYKEN de görünmeli. Mevcut "sunucu reddi
    // mesaj satırına düşer" testi PAS GEÇ kullandığından bu hatayı yapısal
    // olarak göremiyordu: pas'ta tahta boş, dolayısıyla `myTurnNote` hiç
    // devreye girmiyor. Oysa OYNA reddedilince taşlar tahtada kalır, taslak
    // geçerli olmaya devam eder ve türetilen not hatayı yutuyordu — uçak
    // modunda kullanıcının gördüğü tam olarak buydu (14 Ağustos 2026).
    // Negatif eş: `_submitError` yerine `_setMessage` kullanılırsa düşer.
    testWidgets('OYNA reddedilirse hata taşlar tahtadayken de görünür',
        (tester) async {
      final gw = await pumpScreen(tester, current: 0);
      gw.submitFailWith = Exception('Bağlantı yok.');

      for (var c = 0; c < 6; c++) {
        await tester.tap(rackTile(0));
        await tester.pump();
        await tester.tap(boardCell(0, c));
        await tester.pump();
      }
      expect(find.text('Oyna tuşuyla kelimeyi onayla.'), findsOneWidget);

      await tester.tap(find.text('OYNA'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Bağlantı yok.'), findsOneWidget);
      expect(find.text('Oyna tuşuyla kelimeyi onayla.'), findsNothing);

      // Koymadan 300 ms sonra: aynı noktaya hemen ikinci dokunuş artık
      // ÇİFT DOKUNUŞTUR (zoom, board_zoom.dart) ve yutulur.
      await tester.pump(const Duration(milliseconds: 350));
      // Taslağa dokunulunca hata geçmişe ait olur (web `placedSignature`).
      await tester.tap(boardCell(0, 5)); // taşı geri al
      await tester.pumpAndSettle();
      expect(find.textContaining('Bağlantı yok.'), findsNothing);
      await unmount(tester);
    });

    testWidgets(
        'sürükleme sırasında sayfa kaymıyor (game_screen.dart ile aynı düzeltme)',
        (tester) async {
      await pumpScreen(tester, current: 0);
      ScrollPhysics? scrollPhysics() => tester
          .widget<SingleChildScrollView>(find.byWidgetPredicate((w) =>
              w is SingleChildScrollView && w.scrollDirection == Axis.vertical))
          .physics;
      expect(scrollPhysics(), isNull);

      final start = tester.getCenter(rackTile(0));
      final target = tester.getCenter(boardCell(0, 0)) + const Offset(0, 30);
      final g = await tester.startGesture(start);
      await g.moveTo(start + const Offset(0, -40)); // eşik aşılır
      await tester.pump();
      expect(scrollPhysics(), isA<NeverScrollableScrollPhysics>());
      await g.moveTo(target);
      await tester.pump();
      // Hover çerçevesinin geometrisi — game_screen_test.dart'taki AYNI
      // kontrol (bkz. orada, "hayalet taş hedefi görsel olarak örtüyor"
      // notu): konum gözle değil `DashedBorderPainter`'ın gerçek render
      // rect'i (0,0) hücresinin rect'iyle karşılaştırılarak doğrulanıyor.
      final hoverFinder = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is DashedBorderPainter);
      expect(hoverFinder, findsOneWidget);
      final hoverRect = tester.getRect(hoverFinder);
      final targetCellRect = tester.getRect(boardCell(0, 0));
      expect((hoverRect.center - targetCellRect.center).distance, lessThan(1),
          reason: 'Hover çerçevesi (0,0) hücresinin merkezinde değil — '
              'hover=$hoverRect hücre=$targetCellRect');
      await g.up();
      await tester.pump();
      expect(scrollPhysics(), isNull);
      await unmount(tester);
    });

    testWidgets(
        'regresyon (Parça 27): tahtanın dışına sürüklerken hayalet taş '
        'KIRPILMIYOR — game_screen.dart ile aynı düzeltme', (tester) async {
      await pumpScreen(tester, current: 0);
      final start = tester.getCenter(rackTile(0));
      final offBoard = tester.getCenter(find.byType(RackWidget));
      final g = await tester.startGesture(start);
      await g.moveTo(start + const Offset(0, -40)); // eşik aşılır
      await tester.pump();
      await g.moveTo(offBoard);
      await tester.pump();

      Finder outsideGhost() => find.byWidgetPredicate((w) {
            if (w is! TileWidget) return false;
            final e = find.byWidget(w).evaluate().first;
            var underBoardOrRack = false;
            e.visitAncestorElements((a) {
              if (a.widget.runtimeType == BoardWidget ||
                  a.widget.runtimeType == RackWidget) {
                underBoardOrRack = true;
                return false;
              }
              return true;
            });
            return !underBoardOrRack;
          });
      expect(outsideGhost(), findsOneWidget);

      final ghostElement = outsideGhost().evaluate().first;
      Element? stackElement;
      ghostElement.visitAncestorElements((a) {
        if (a.widget is Stack) {
          stackElement = a;
          return false;
        }
        return true;
      });
      expect(stackElement, isNotNull,
          reason: 'Hayalet taşın bir Stack atası olmalı');
      final stackSize = (stackElement!.renderObject as RenderBox).size;
      expect(stackSize, isNot(Size.zero),
          reason: 'Overlay Stack (0,0)\'a küçülmüş — hayalet taş tamamen '
              'kırpılıyor demektir. stackSize=$stackSize');

      await g.up();
      await tester.pump();
      await unmount(tester);
    });

    // Parça 58: kullanıcı gerçek bir iki kişilik oyunda bildirdi — taş
    // sürüklerken rakip AYNI ANDA hamle yapınca taş havada asılı kaldı ve
    // ekran tamamen tepkisiz kaldı. Rakibin hamlesi `turnAdvanced` olduğundan
    // taslak taşlar temizleniyor ve raf sunucudan gelenle DEĞİŞİYOR; kaynak
    // taşın `Listener`'ı bu arada sökülürse `PointerUpEvent` hiç ulaşmıyor,
    // `_dragRef`/`_hiddenSource`/hayalet taş sonsuza dek asılı kalıyor
    // (kaydırma da `NeverScrollableScrollPhysics`te kilitli).
    Finder outsideGhostFinder() => find.byWidgetPredicate((w) {
          if (w is! TileWidget) return false;
          final e = find.byWidget(w).evaluate().first;
          var underBoardOrRack = false;
          e.visitAncestorElements((a) {
            if (a.widget.runtimeType == BoardWidget ||
                a.widget.runtimeType == RackWidget) {
              underBoardOrRack = true;
              return false;
            }
            return true;
          });
          return !underBoardOrRack;
        });

    for (final fromRack in [true, false]) {
      testWidgets(
          'sürükleme sırasında rakip hamle yaparsa ekran DONMUYOR '
          '(${fromRack ? 'raftan' : 'tahtadan'})', (tester) async {
        final gw = await pumpScreen(tester, current: 0);
        ScrollPhysics? scrollPhysics() => tester
            .widget<SingleChildScrollView>(find.byWidgetPredicate((w) =>
                w is SingleChildScrollView &&
                w.scrollDirection == Axis.vertical))
            .physics;

        Offset start;
        if (fromRack) {
          start = tester.getCenter(rackTile(0));
        } else {
          // Önce bir taş yerleştir, sonra ONU sürükle (kaynak = tahta hücresi;
          // rakibin hamlesi bu taşı temizleyeceğinden Listener'ı sökülür).
          await tester.tap(rackTile(0));
          await tester.pump();
          await tester.tap(boardCell(0, 0));
          await tester.pump();
          start = tester.getCenter(boardCell(0, 0));
        }

        final g = await tester.startGesture(start);
        await g.moveTo(start + const Offset(0, -40)); // eşik aşılır
        await tester.pump();
        expect(scrollPhysics(), isA<NeverScrollableScrollPhysics>());
        expect(outsideGhostFinder(), findsOneWidget);

        // Rakip AYNI ANDA oynadı: sunucudaki tur ilerledi, sıra karşıya geçti.
        // Tahtadan sürüklenen taslak taş ancak rakibin taşı AYNI hücreye
        // oturduysa silinir (5 Kasım 2026: taslak artık yalnızca çakışmada /
        // raf uyuşmazlığında atılıyor) — kaynağın ortadan kalktığı durum bu.
        gw.stateRow = stateJson(
          fromRack
              ? _baseState()
              : _baseState().copyWith(board: oppBoard([(0, 0)])),
          current: 1,
          turnCount: 1,
        );
        gw.gameListener!();
        await tester.pump();
        await tester.pump();

        // Parmak HÂLÂ ekranda ama sürükleme burada bitmeli: taslak silindiği
        // için hayalet taş artık var olmayan bir kaynağı gösteriyor.
        expect(outsideGhostFinder(), findsNothing,
            reason: 'Rakip oynadı ama hayalet taş hâlâ havada.');
        expect(scrollPhysics(), isNull,
            reason: 'Rakip oynadı ama sayfa hâlâ kaydırılamıyor.');

        await g.up();
        await tester.pump();

        expect(scrollPhysics(), isNull,
            reason: 'Sürükleme bitti ama sayfa hâlâ kilitli — ekran donmuş.');
        expect(outsideGhostFinder(), findsNothing,
            reason: 'Hayalet taş havada asılı kaldı.');
        // Kaynak taş gizli kalmamalı: rafta 7 taş da görünür olmalı.
        expect(
            find.descendant(
                of: find.byType(RackWidget), matching: find.byType(TileWidget)),
            findsNWidgets(7));
        await unmount(tester);
      });
    }

    // ── Canlı oyunda TASLAK (5 Kasım 2026) ─────────────────────────────────
    // Kural: sıra rakipteyken bulunan iyi hamle rakip oynayınca da ve ekrandan
    // çıkıp girince KAYBOLMAZ; taslak YALNIZCA bir hücresine rakibin taşı
    // oturduysa (ya da raf uyuşmazsa) atılır. Çekirdek vakaları
    // `kelimeki_core/test/run_all.dart` → testLiveDraft'ta; burada ekran
    // akışı: kalma, atma + bilgi satırı, kalıcılık.
    int rackCount() => find
        .descendant(
            of: find.byType(RackWidget), matching: find.byType(TileWidget))
        .evaluate()
        .length;
    const draftNote =
        'Rakibin hamlesi taslağınla çakıştı, taşların rafa döndü.';

    Future<void> placeDraft(WidgetTester tester) async {
      await tester.tap(rackTile(0));
      await tester.pump();
      await tester.tap(boardCell(0, 0));
      await tester.pump();
    }

    testWidgets('rakip ÇAKIŞMAYAN hamle yaparsa taslak KALIR', (tester) async {
      final gw = await pumpScreen(tester, current: 1);
      await placeDraft(tester);
      expect(rackCount(), 6);

      gw.stateRow = stateJson(
        _baseState().copyWith(board: oppBoard([(6, 6)])),
        current: 0,
        turnCount: 1,
      );
      gw.gameListener!();
      await tester.pump();
      await tester.pump();

      expect(rackCount(), 6,
          reason: 'çakışma yok ama taslak rakibin hamlesiyle silindi');
      expect(find.text(draftNote), findsNothing);
      await unmount(tester);
    });

    testWidgets(
        'rakip taslağın HÜCRESİNE oynarsa taşlar rafa döner + bilgi satırı',
        (tester) async {
      final gw = await pumpScreen(tester, current: 1);
      await placeDraft(tester);
      expect(rackCount(), 6);

      gw.stateRow = stateJson(
        _baseState().copyWith(board: oppBoard([(0, 0)])),
        current: 0,
        turnCount: 1,
      );
      gw.gameListener!();
      await tester.pump();
      await tester.pump();

      expect(rackCount(), 7, reason: 'çakışan taslak rafa dönmedi');
      expect(find.text(draftNote), findsOneWidget,
          reason: 'sessiz kayıp: kullanıcıya neden söylenmedi');
      await unmount(tester);
    });

    testWidgets('ekrandan çıkıp girince taslak GERİ GELİR (aynı cihaz)',
        (tester) async {
      final storage = await newStorageForWidget(tester);
      await pumpScreen(tester, current: 1, storage: Future.value(storage));
      await drainRealIo(tester);
      await placeDraft(tester);
      expect(rackCount(), 6);
      await drainRealIo(tester); // kayıt yazılsın
      await unmount(tester);

      await pumpScreen(tester, current: 1, storage: Future.value(storage));
      await drainRealIo(tester);
      expect(rackCount(), 6, reason: 'kayıtlı taslak geri yüklenmedi');
      await unmount(tester);
    });

    testWidgets(
        'çıkıp girince: rakip ÇAKIŞMAYAN hamle yaptıysa taslak yine gelir',
        (tester) async {
      final storage = await newStorageForWidget(tester);
      await pumpScreen(tester, current: 1, storage: Future.value(storage));
      await drainRealIo(tester);
      await placeDraft(tester);
      await drainRealIo(tester);
      await unmount(tester);

      await pumpScreen(tester,
          current: 0,
          turnCount: 1,
          board: oppBoard([(6, 6)]),
          storage: Future.value(storage));
      await drainRealIo(tester);
      expect(rackCount(), 6, reason: 'rakip oynadı ama kayıtlı taslak silindi');
      expect(find.text(draftNote), findsNothing);
      await unmount(tester);
    });

    testWidgets(
        'çıkıp girince: rakip taslağın hücresine oynadıysa atılır + bilgi',
        (tester) async {
      final storage = await newStorageForWidget(tester);
      await pumpScreen(tester, current: 1, storage: Future.value(storage));
      await drainRealIo(tester);
      await placeDraft(tester);
      await drainRealIo(tester);
      await unmount(tester);

      await pumpScreen(tester,
          current: 0,
          turnCount: 1,
          board: oppBoard([(0, 0)]),
          storage: Future.value(storage));
      await drainRealIo(tester);
      expect(rackCount(), 7, reason: 'çakışan kayıtlı taslak geri yüklendi');
      expect(find.text(draftNote), findsOneWidget);
      await drainRealIo(tester);
      await unmount(tester);

      // Atılan taslak kayıttan da silinmeli — üçüncü açılışta geri gelmesin.
      await pumpScreen(tester,
          current: 0,
          turnCount: 1,
          board: oppBoard([(0, 0)]),
          storage: Future.value(storage));
      await drainRealIo(tester);
      expect(rackCount(), 7);
      expect(find.text(draftNote), findsNothing,
          reason: 'bilgi satırı her açılışta tekrarlandı: kayıt silinmedi');
      await unmount(tester);
    });

    // JOKER taslağı (5 Kasım 2026): iki hesapla elle testte rafa joker
    // gelmedi (100 taşta 2 adet), bu yüzden akış ekran testiyle sınanıyor:
    // joker koy → harf penceresi → çıkıp gir. Harf KORUNMALI.
    Future<void> placeJokerDraft(WidgetTester tester) async {
      await tester.tap(rackTile(6)); // '?' (rafta ★)
      await tester.pump();
      await tester.tap(boardCell(1, 0));
      await tester.pumpAndSettle();
      expect(find.text('JOKER HANGİ HARF OLSUN?'), findsOneWidget);
      await tester.tap(find.text('B').first);
      await tester.pumpAndSettle();
    }

    testWidgets('JOKER taslağı: çıkıp girince AYNI HARFLE geri gelir',
        (tester) async {
      final storage = await newStorageForWidget(tester);
      await pumpScreen(tester, current: 1, storage: Future.value(storage));
      await drainRealIo(tester);
      await placeJokerDraft(tester);
      expect(rackCount(), 6, reason: 'joker rafta kaldı (tahtaya konmadı)');
      expect(find.descendant(of: boardCell(1, 0), matching: find.text('B')),
          findsWidgets);
      await drainRealIo(tester); // kayıt yazılsın
      await unmount(tester);

      await pumpScreen(tester, current: 1, storage: Future.value(storage));
      await drainRealIo(tester);
      expect(rackCount(), 6, reason: 'kayıtlı joker taslağı geri yüklenmedi');
      expect(find.descendant(of: boardCell(1, 0), matching: find.text('B')),
          findsWidgets,
          reason: 'joker geri geldi ama SEÇİLEN HARFİ (B) kaybetti');
      await unmount(tester);
    });

    testWidgets('JOKER taslağı: rakip ÇAKIŞMAYAN hamle yapınca harfiyle KALIR',
        (tester) async {
      final gw = await pumpScreen(tester, current: 1);
      await placeJokerDraft(tester);
      gw.stateRow = stateJson(
        _baseState().copyWith(board: oppBoard([(6, 6)])),
        current: 0,
        turnCount: 1,
      );
      gw.gameListener!();
      await tester.pump();
      await tester.pump();
      expect(rackCount(), 6,
          reason: 'joker taslağı rakibin hamlesiyle silindi');
      expect(find.descendant(of: boardCell(1, 0), matching: find.text('B')),
          findsWidgets);
      await unmount(tester);
    });

    testWidgets(
        'JOKER taslağı: rakip jokerin hücresine oynarsa joker RAFA döner',
        (tester) async {
      final gw = await pumpScreen(tester, current: 1);
      await placeJokerDraft(tester);
      gw.stateRow = stateJson(
        _baseState().copyWith(board: oppBoard([(1, 0)])),
        current: 0,
        turnCount: 1,
      );
      gw.gameListener!();
      await tester.pump();
      await tester.pump();
      expect(rackCount(), 7, reason: 'joker rafa dönmedi');
      expect(
          find.descendant(
              of: find.byType(RackWidget), matching: find.byType(TileWidget)),
          findsNWidgets(7));
      expect(find.text(draftNote), findsOneWidget);
      await unmount(tester);
    });

    testWidgets(
        'sürükleme ortasında arka plana alınırsa drag İPTAL olur '
        '(web clearStuckDrag)', (tester) async {
      await pumpScreen(tester, current: 0);
      ScrollPhysics? scrollPhysics() => tester
          .widget<SingleChildScrollView>(find.byWidgetPredicate((w) =>
              w is SingleChildScrollView && w.scrollDirection == Axis.vertical))
          .physics;

      final start = tester.getCenter(rackTile(0));
      final g = await tester.startGesture(start);
      await g.moveTo(start + const Offset(0, -40));
      await tester.pump();
      expect(scrollPhysics(), isA<NeverScrollableScrollPhysics>());
      expect(outsideGhostFinder(), findsOneWidget);

      // Uygulama arka plana alındı — cihazda bu anda PointerUp bir daha
      // hiç gelmeyebiliyor; web'in visibilitychange/blur neti bunu temizler.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();

      expect(scrollPhysics(), isNull,
          reason: 'Arka plana alınınca sürükleme temizlenmedi — ekran '
              'kilitli kalıyor, kurtuluş yalnızca uygulamayı kapatmak.');
      expect(outsideGhostFinder(), findsNothing);

      await g.up();
      await tester.pump();
      await unmount(tester);
    });

    testWidgets('PAS GEÇ: onay → submit_move pass', (tester) async {
      final gw = await pumpScreen(tester, current: 0);

      await tester.tap(find.text('PAS GEÇ'));
      await tester.pumpAndSettle();
      expect(find.text('Pas Geçiyorsun!'), findsOneWidget);
      await tester.tap(find.text('VAZGEÇ'));
      await tester.pumpAndSettle();
      expect(gw.submitted, isEmpty);

      await tester.tap(find.text('PAS GEÇ'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'PAS GEÇ')));
      await tester.pumpAndSettle();
      expect(gw.submitted.single['action'], 'pass');
      await unmount(tester);
    });

    // REGRESYON (29 Eylül 2026, kullanıcı web'de bildirdi): hamle sunucuya
    // TEK kez yazılmıştı ama ekran yalnızca Realtime yankısını beklediğinden,
    // soket düşmüşse OYNA etkin kalıyor, ikinci basış gerçek "Sıra sende
    // değil." alıyordu. Sahte uç `submitMove`da `gameListener`ı ÇAĞIRMIYOR
    // (= Realtime yankısı gelmiyor); ekran yine de durumu kendisi okumalı.
    testWidgets(
        'başarılı gönderimden sonra durum Realtime beklenmeden yeniden okunur',
        (tester) async {
      final gw = await pumpScreen(tester, current: 0);
      final once = gw.gameStateCalls;

      await tester.tap(find.text('PAS GEÇ'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'PAS GEÇ')));
      await tester.pumpAndSettle();

      expect(gw.submitted.single['action'], 'pass');
      expect(gw.gameStateCalls, greaterThan(once),
          reason: 'gönderimden sonra loadGame çağrılmadı — ekran Realtime '
              'yankısına muhtaç kalıyor');
      await unmount(tester);
    });

    testWidgets('sunucu reddi mesaj satırına düşer', (tester) async {
      final gw = await pumpScreen(tester, current: 0);
      gw.submitFailWith = Exception('Sıra sende değil.');

      await tester.tap(find.text('PAS GEÇ'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'PAS GEÇ')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sıra sende değil.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Realtime olayı ekranı tazeler', (tester) async {
      final gw = await pumpScreen(tester, current: 1);
      expect(gw.gameSubscribeCount, 1);
      final before = gw.gameStateCalls;

      // Rakip oynadı: sunucu state'i güncellendi, olay geldi.
      final s = _baseState();
      gw.stateRow = stateJson(s, current: 0, turnCount: 1);
      gw.gameListener!();
      await tester.pump();
      await tester.pump();

      expect(gw.gameStateCalls, greaterThan(before));
      // Sıra bana geçti: banner gitti, OYNA görünür durumda.
      expect(find.textContaining('SIRA: ESİNER'), findsNothing);
      await unmount(tester);
      expect(gw.gameUnsubscribeCount, 1);
    });

    // Rafın üstündeki mesaj satırı yazı ölçeğinde KESİLMEZ — Canlı ekran.
    //
    // 12 Eylül 2026, kullanıcı iPhone'da (büyük punto): mesajın 2. satırı
    // ("Kelimeler: ÇATAK") yarım görünüyordu. Ekran `SizedBox(height: 30)` +
    // `maxLines: 2` ile SABİT yükseklik veriyordu; web ikizi
    // (`OnlineGameScreen.tsx`) `min-h-[30px]`, yani ASGARİ.
    //
    // ⚠ Bu, YEREL oyun ekranında 2 Eylül 2026'da düzeltilmiş hatanın TIPATIP
    // aynısı (`message_line_test.dart`) — o turda Canlı ikizi atlanmıştı.
    // Kapı bu yüzden İKİ dosyada: desen paylaşılıyor, hata da paylaşılıyor.
    //
    // Test yapıyı değil DAVRANIŞI ölçüyor: kutu, içindeki metni tamamen
    // barındırıyor mu?
    testWidgets('mesaj satırı ölçekte kesilmez (kutu metni barındırır)',
        (tester) async {
      const uzunMesaj = 'Esiner: +13 puan (4 puanı Ironman kaptı) '
          'Kelimeler: ARA';

      Future<double> yukseklikFarki(double olcek) async {
        await pumpScreen(
          tester,
          current: 0,
          textScale: olcek,
          moveRows: [
            {
              'turn': 0,
              'player_index': 1,
              'action': 'play',
              'words': ['ARA'],
              'points': 13,
              'lost_shares': [
                {'to': 0, 'amount': 4}
              ],
              'tile_count': 3,
              'finish_joker_count': 0,
              'bingo': false,
            }
          ],
        );
        final kutu = tester.getRect(find.byKey(const ValueKey('message-line')));
        // ⚠ `getRect(find.text(...))` KESİLMEYİ GÖRMEZ: sabit kutuda metin
        // de 30 px'e SIKIŞTIRILIYOR ve fark 0 çıkıyor — ölçüldü (düzeltme geri
        // alınarak): ölçek 1,3'te kutu 30, metnin rect'i de 30, oysa metin
        // gerçekte 40 px istiyordu. Yani metnin İHTİYACI ayrıca hesaplanmalı.
        //
        // ⚠ Stil widget'ın KENDİSİNDEN okunuyor, elle yeniden yazılmıyor:
        // `Text` çevresindeki `DefaultTextStyle` ile birleşiyor ve temanın
        // satır yüksekliği bare bir `TextStyle`da YOK. Elle kurulan ilk sürüm
        // bu yüzden 42 ↔ 40 diye tutarsız ölçtü.
        final metinW = tester.widget<Text>(find.text(uzunMesaj));
        final stil = DefaultTextStyle.of(tester.element(find.text(uzunMesaj)))
            .style
            .merge(metinW.style);
        final tp = TextPainter(
          text: TextSpan(text: uzunMesaj, style: stil),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          textScaler: TextScaler.linear(olcek),
        )..layout(maxWidth: kutu.width);
        await unmount(tester);
        return tp.height - kutu.height;
      }

      // Normal ölçek: kutu zaten 30 px asgarisinde ve metin sığıyor.
      expect(await yukseklikFarki(1.0), lessThanOrEqualTo(0.5),
          reason: 'ölçek 1,0da metin kutuya sığmalı');
      // Tavan: kutu metinle birlikte BÜYÜMELİ. Sabit yükseklikte bu düşer —
      // duyarlılığı ölçüldü (30 px kutuda taşan metin).
      expect(await yukseklikFarki(kMaxTextScale), lessThanOrEqualTo(0.5),
          reason: 'ölçek tavanında metin kutudan taşıyor — KESİLİR');
    });

    testWidgets('son hamle mesajı sunucudaki satırdan türetilir + görüntü',
        (tester) async {
      final key = GlobalKey();
      await pumpScreen(
        tester,
        current: 0,
        boundaryKey: key,
        moveRows: [
          {
            'turn': 0,
            'player_index': 1,
            'action': 'play',
            'words': ['ARA'],
            'points': 13,
            'lost_shares': [
              {'to': 0, 'amount': 4}
            ],
            'tile_count': 3,
            'finish_joker_count': 0,
            'bingo': false,
          }
        ],
      );

      expect(
          find.text('Esiner: +13 puan (4 puanı Ironman kaptı) Kelimeler: ARA'),
          findsOneWidget);

      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final out = File('build/screenshots/online_game.png');
        out.parent.createSync(recursive: true);
        out.writeAsBytesSync(bytes!.buffer.asUint8List());
      });
      await unmount(tester);
    });

    // GameOver'ı kapatmak "Görüş Bildir" formunu AÇMAZ — Parça 48'in
    // otomatik açılışı 26 Eylül 2026'da kullanıcı kararıyla kaldırıldı
    // (web + port birlikte). Form yalnızca modalın içindeki linkle açılır.
    testWidgets('GameOver kapatılınca Görüş Bildir formu AÇILMAZ',
        (tester) async {
      await pumpScreen(tester, isGameOver: true);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Kapat'), findsOneWidget);

      await tester.tap(find.byTooltip('Kapat'));
      await tester.pumpAndSettle();
      expect(
          find.text(trUpper('Görüşleriniz Bizim İçin Önemli')), findsNothing);
      expect(find.byTooltip('Kapat'), findsNothing);
      await unmount(tester);
    });

    // Oyun sonu modalındaki "Oyun Geçmişi" SUNUCUDAN gelen hamleleri
    // göstermeli. Canlı'da reducer'ın `moveHistory`si boş olduğundan, modal
    // ham `state`i alırsa "Henüz kazanılmış bir puan yok." der — tahta
    // altındaki "Hamleler" linki ise doğru listeyi gösterir; kullanıcı bu
    // ayrışmayı cihazda bildirdi (14 Ağustos 2026). Negatif eş: GameOverModal
    // `onOpenHistory` yerine `state`i kendisi kullanırsa bu test düşer.
    testWidgets('GameOver → Oyun Geçmişi sunucudaki hamleleri gösterir',
        (tester) async {
      await pumpScreen(
        tester,
        isGameOver: true,
        moveRows: [
          {
            'turn': 0,
            'player_index': 1,
            'action': 'play',
            'words': ['ARA'],
            'points': 13,
            'lost_shares': const [],
            'tile_count': 3,
            'finish_joker_count': 0,
            'bingo': false,
          }
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OYUN GEÇMİŞİ'));
      await tester.pumpAndSettle();

      expect(find.text('Henüz kazanılmış bir puan yok.'), findsNothing);
      expect(find.textContaining('ARA'), findsWidgets);

      await tester.tap(find.byTooltip('Kapat').last); // hamle geçmişi
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kapat')); // GameOver
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets('oyun bitince TEKRAR OYNA: onay → aynı kadroyla yeni oyun',
        (tester) async {
      final gw = await pumpScreen(tester, isGameOver: true);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kapat')); // GameOver
      await tester.pumpAndSettle();

      expect(find.text('TEKRAR OYNA'), findsOneWidget);
      expect(find.text('CANLI LİSTESİ'), findsNothing);

      // VAZGEÇ hiçbir şey göndermemeli.
      await tester.tap(find.text('TEKRAR OYNA'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Emin misin?'), findsOneWidget);
      await tester.tap(find.text('VAZGEÇ'));
      await tester.pumpAndSettle();
      expect(gw.createdSlots, isEmpty);

      await tester.tap(find.text('TEKRAR OYNA'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'TEKRAR OYNA')));
      await tester.pumpAndSettle();

      expect(gw.createdCounts, [2]);
      expect(gw.createdSlots.single, [
        {'type': 'human', 'user_id': 'me'},
        {'type': 'human', 'user_id': 'esiner'},
      ]);
      expect(find.text('Davetiniz gönderilmiştir.'), findsNothing,
          reason: 'Metin tek satır değil — textContaining ile aranmalı.');
      expect(find.textContaining('Davetiniz gönderilmiştir.'), findsOneWidget);

      await tester.tap(find.text('TAMAM'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    // ── Engellediğim rakip (13 Ekim 2026, kullanıcı kararı; web ikizi
    // `OnlineGameScreen.tsx` `blocked` fazı): oyun KURULMAZ, önce engel
    // kaldırılır; Engel Ayarları kapanınca rövanş KENDİLİĞİNDEN devam eder.
    Future<void> tekrarOynaOnayla(WidgetTester tester) async {
      await tester.tap(find.text('TEKRAR OYNA'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'TEKRAR OYNA')));
      await tester.pumpAndSettle();
    }

    testWidgets('TEKRAR OYNA: engellediğim rakip → oyun KURULMAZ, uyarı çıkar',
        (tester) async {
      final chatGw = FakeChatGateway()
        ..blockedRows = [blockedRow('esiner', 'Esiner')];
      final gw =
          await pumpScreen(tester, isGameOver: true, chat: ChatRepo(chatGw));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kapat')); // GameOver
      await tester.pumpAndSettle();

      await tekrarOynaOnayla(tester);

      expect(
          find.text('Esiner kullanıcısını engellediğiniz için önce engeli '
              'kaldırmanız gerekiyor.'),
          findsOneWidget);
      expect(find.text('ENGEL AYARLARI'), findsOneWidget);
      expect(gw.createdSlots, isEmpty, reason: 'Oyun kurulmamalı.');

      // VAZGEÇ: hiçbir şey kurulmaz, ekran ayakta kalır.
      await tester.tap(find.text('VAZGEÇ'));
      await tester.pumpAndSettle();
      expect(gw.createdSlots, isEmpty);
      expect(find.text('TEKRAR OYNA'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets(
        'TEKRAR OYNA: Engel Ayarları → engeli kaldır → rövanş KENDİLİĞİNDEN devam eder',
        (tester) async {
      final chatGw = UnblockingChatGateway()
        ..blockedRows = [blockedRow('esiner', 'Esiner')];
      final gw =
          await pumpScreen(tester, isGameOver: true, chat: ChatRepo(chatGw));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kapat')); // GameOver
      await tester.pumpAndSettle();

      await tekrarOynaOnayla(tester);
      await tester.tap(find.text('ENGEL AYARLARI'));
      await tester.pumpAndSettle();
      expect(find.text('Esiner'), findsOneWidget,
          reason: 'Engel Ayarları açılmalı, engelli kişi listede olmalı.');

      // Satırdaki "Engeli Kaldır" → onay paneli → onayla.
      await tester.tap(find.text('Engeli Kaldır'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Engeli Kaldır').last);
      await tester.pumpAndSettle();
      expect(chatGw.unblockedCalls, ['esiner']);
      expect(gw.createdSlots, isEmpty, reason: 'Modal açıkken kurulmamalı.');

      await tester.tap(find.byTooltip('Kapat').last); // Engellediklerim
      await tester.pumpAndSettle();

      expect(gw.createdSlots.single, [
        {'type': 'human', 'user_id': 'me'},
        {'type': 'human', 'user_id': 'esiner'},
      ]);
      expect(find.textContaining('Davetiniz gönderilmiştir.'), findsOneWidget);
      await tester.tap(find.text('TAMAM'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets(
        'TEKRAR OYNA: engel listesi OKUNAMAZSA akış engellenmez (sunucu kapısı geçerli)',
        (tester) async {
      final chatGw = FakeChatGateway()
        ..moderationFailWith = Exception('ağ yok');
      final gw =
          await pumpScreen(tester, isGameOver: true, chat: ChatRepo(chatGw));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kapat')); // GameOver
      await tester.pumpAndSettle();

      await tekrarOynaOnayla(tester);

      expect(gw.createdSlots, hasLength(1),
          reason: 'Kolaylık denetimi, güvenlik kapısı DEĞİL.');
      expect(find.text('ENGEL AYARLARI'), findsNothing);
      await tester.tap(find.text('TAMAM'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    // ── Yabancılı rövanş (S2, 13 Ekim 2026; web ikizi `buildRematchPlan`):
    // arkadaş olmayan rakip → AÇIK (rastgele) koltuk, arkadaş → davet.
    Future<FakeOnlineGamesGateway> yabanciRovans(
      WidgetTester tester, {
      List<Map<String, Object?>> friendRows = const [],
      Object? friendsFail,
    }) async {
      final fr = FakeFriendsGateway()
        ..friendsRows = friendRows
        ..listFriendsFailWith = friendsFail;
      final gw =
          await pumpScreen(tester, isGameOver: true, friends: FriendsRepo(fr));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kapat')); // GameOver
      await tester.pumpAndSettle();
      await tester.tap(find.text('TEKRAR OYNA'));
      await tester.pumpAndSettle();
      return gw;
    }

    testWidgets(
        'TEKRAR OYNA: rakip ARKADAŞ DEĞİL → açık koltuklu ilan (create_random_game)',
        (tester) async {
      final gw = await yabanciRovans(tester);
      expect(
          find.text('Arkadaşınız olmayan oyuncunun yerine rastgele bir oyuncu '
              'aranacak. Emin misin?'),
          findsOneWidget);
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'TEKRAR OYNA')));
      await tester.pumpAndSettle();

      expect(gw.createdSlots, isEmpty,
          reason: 'create_online_game çağrılmamalı.');
      expect(gw.createdRandom.single.$1, 2);
      expect(gw.createdRandom.single.$2, [
        {'type': 'human', 'user_id': 'me'},
        {'type': 'open'},
      ]);
      expect(find.text('İlanın yayında'), findsOneWidget);
      await tester.tap(find.text('TAMAM'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets('TEKRAR OYNA: var olan ilana KATILDI → ayrı başlık',
        (tester) async {
      final gw = await yabanciRovans(tester);
      gw.createRandomResult = {
        'joined': true,
        'game_id': 'ilan-9',
        'started': false,
      };
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'TEKRAR OYNA')));
      await tester.pumpAndSettle();
      expect(find.text('Oyuna katıldın'), findsOneWidget);
      expect(find.text('İlanın yayında'), findsNothing);
      await tester.tap(find.text('TAMAM'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets(
        'TEKRAR OYNA: rakip ARKADAŞ → bugünkü akış AYNEN (create_online_game)',
        (tester) async {
      final gw = await yabanciRovans(tester, friendRows: [
        {
          'friend_id': 'esiner',
          'name': 'Esiner',
          'avatar_url': null,
          'since': null
        },
      ]);
      expect(
          find.textContaining('Esiner ile aynı kadroda yeni bir oyun açılacak'),
          findsOneWidget);
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'TEKRAR OYNA')));
      await tester.pumpAndSettle();
      expect(gw.createdRandom, isEmpty);
      expect(gw.createdSlots.single, [
        {'type': 'human', 'user_id': 'me'},
        {'type': 'human', 'user_id': 'esiner'},
      ]);
      await tester.tap(find.text('TAMAM'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets(
        'TEKRAR OYNA: arkadaş listesi OKUNAMAZSA bugünkü akış (herkes yabancı SANILMAZ)',
        (tester) async {
      final gw = await yabanciRovans(tester, friendsFail: Exception('ağ yok'));
      expect(
          find.textContaining('Esiner ile aynı kadroda yeni bir oyun açılacak'),
          findsOneWidget);
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'TEKRAR OYNA')));
      await tester.pumpAndSettle();
      expect(gw.createdRandom, isEmpty,
          reason: 'Hata "arkadaşım yok" sayılmamalı.');
      expect(gw.createdSlots, hasLength(1));
      await tester.tap(find.text('TAMAM'));
      await tester.pumpAndSettle();
      await unmount(tester);
    });

    testWidgets('TEKRAR OYNA: sunucu reddi olduğu gibi gösterilir',
        (tester) async {
      final gw = await pumpScreen(tester, isGameOver: true);
      gw.createError = PostgrestException(
          message: 'Yalnızca arkadaşlarını davet edebilirsin.');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kapat')); // GameOver
      await tester.pumpAndSettle();

      await tester.tap(find.text('TEKRAR OYNA'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(KDialogCard),
          matching: find.widgetWithText(NeoButton, 'TEKRAR OYNA')));
      await tester.pumpAndSettle();

      expect(find.text('Yalnızca arkadaşlarını davet edebilirsin.'),
          findsOneWidget);
      // web'de hata dalının butonu "Kapat", başarı dalınınki "Tamam"
      // (OnlineGameScreen.tsx `error` vs `sent` fazı) — port ikisini tek
      // diyalogda birleştirdiğinden etiket içeriğe göre seçiliyor.
      expect(find.text('TAMAM'), findsNothing);
      await tester.tap(find.text('KAPAT'));
      await tester.pumpAndSettle();
      // Hata dalında listeye DÖNÜLMEZ — ekran ayakta kalmalı.
      expect(find.text('TEKRAR OYNA'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets(
        'boş taslakta OYNA/GERİ AL AKTİF ve OYNA "Harf yerleştirilmedi." der '
        '(web: disabled={!canAct} — placed.isEmpty koşulu YOK)',
        (tester) async {
      final gw = await pumpScreen(tester, current: 0);

      // Hiç taş yerleştirilmemişken ikisi de tıklanabilir olmalı: butonu
      // kapatmak, motorun bu durum için ürettiği mesajı ulaşılamaz kılıyordu.
      expect(
        tester
            .widget<NeoButton>(find.widgetWithText(NeoButton, 'OYNA'))
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<NeoButton>(find.widgetWithText(NeoButton, 'GERİ AL'))
            .onPressed,
        isNotNull,
      );

      await tester.tap(find.text('OYNA'));
      await tester.pumpAndSettle();
      expect(find.text('Harf yerleştirilmedi.'), findsOneWidget);
      // Sunucuya hiçbir şey gitmemeli — yalnızca yerel doğrulama konuştu.
      expect(gw.submitted, isEmpty);
      await unmount(tester);
    });

    testWidgets(
        'sıra rakipteyken banner rengi TOKEN kırmızısından türer (kMoveInvalid '
        'DEĞİL) + shadow-raised + web dolgusu', (tester) async {
      await pumpScreen(tester, current: 1);
      final box = tester.widget<Container>(
        find
            .ancestor(
              of: find.textContaining('SIRA: ESİNER'),
              matching: find.byType(Container),
            )
            .last,
      );
      final deco = box.decoration as ShapeDecorationWithCssShadows;
      // 13 Ağustos 2026'ya kadar burada #E0483A (tahtaya özel kırmızı) vardı;
      // bandın kendi nabız noktası ve metni ise ZATEN kRed kullanıyordu.
      expect(deco.color, kRed.withValues(alpha: 0.1));
      expect(deco.borderColor, kRed.withValues(alpha: 0.4));
      expect(deco.shadows, isNotEmpty); // web shadow-raised
      expect(box.padding,
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12));
      await unmount(tester);
    });
  });
}
