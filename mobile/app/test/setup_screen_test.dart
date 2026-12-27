// Setup ekranı testleri — web Setup.tsx misafir akışının paritesi: oyuncu
// sayısı seçimi, Misafir+YZ kadrosuyla oyun başlatma, Arkadaşınla sekmesinin
// misafir görünümü (LiveGamesTab giriş çağrısı), tekil kayıt varken
// anti-kaçış (form yok, Devam Eden Oyun satırı) ve kayıttan devam.
// Gerçek SQLite (ffi) + gerçek sözlük.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/bootstrap.dart';
import 'package:kelimeki/src/config/env.dart';
import 'package:kelimeki/src/ui/route_observer.dart';
import 'package:kelimeki/src/ui/theme.dart';
import 'package:kelimeki/src/data/auth_service.dart';
import 'package:kelimeki/src/data/cloud_save_repo.dart';
import 'package:kelimeki/src/data/meaning_store.dart';
import 'package:kelimeki/src/config/version_gate.dart';
import 'package:kelimeki/src/data/friends_api.dart';
import 'package:kelimeki/src/data/online_games_api.dart';
import 'package:kelimeki/src/game/game_controller.dart';
import 'package:kelimeki/src/game/local_game_repo.dart';
import 'package:kelimeki/src/ui/game/neo_button.dart';
import 'package:kelimeki/src/ui/setup/membership_perks_box.dart';
import 'package:kelimeki/src/storage/app_storage.dart';
import 'package:kelimeki/src/ui/auth/auth_modal.dart';
import 'package:kelimeki/src/ui/game/count_badge.dart';
import 'package:kelimeki/src/ui/auth/account_button.dart';
import 'package:kelimeki/src/ui/game/logo_mark.dart';
import 'package:kelimeki/src/ui/game/game_screen.dart';
import 'package:kelimeki/src/ui/tutorial/tutorial_game.dart';
import 'package:kelimeki/src/ui/live/guest_live_sheet.dart';
import 'package:kelimeki/src/util/live_game_request.dart';
import 'package:kelimeki/src/ui/live/live_games_tab.dart';
import 'package:kelimeki/src/ui/setup/setup_mode_cards.dart';
import 'package:kelimeki/src/ui/setup/setup_screen.dart';
import 'package:kelimeki/src/ui/devam_eden_govde.dart';
import 'package:kelimeki/src/ui/game/player_avatar_row.dart';
import 'package:kelimeki/src/ui/text_scale.dart';
import 'package:kelimeki_core/kelimeki_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/setup_nav.dart';
import 'support/fake_cloud_save_gateway.dart';
import 'support/web_source.dart';
import 'support/fake_online_gateway.dart';
import 'support/real_io.dart';
import 'support/test_fonts.dart';
import 'package:kelimeki/src/data/analytics.dart';
import 'support/fake_analytics.dart';
import 'support/test_view.dart';
import 'package:kelimeki/src/util/online_status.dart';

late SetWordSource words;

Future<AppStorage> openTestStorage() async {
  SharedPreferences.setMockInitialValues({});
  return AppStorage.open(
    factory: databaseFactoryFfi,
    path: inMemoryDatabasePath,
    prefs: await SharedPreferences.getInstance(),
  );
}

AppServices services(
        {Future<AppStorage>? storage,
        AuthService? auth,
        CloudSaveRepo? cloudSaves}) =>
    AppServices(
      onlineStatus: OnlineStatus.fake(),
      dictionary: Future.value(words),
      meanings: MeaningStore(bundle: rootBundle),
      auth: auth ?? AuthService(null),
      supabase: null,
      versionGate: VersionGateStatus.ok,
      storage: storage,
      cloudSaves: cloudSaves,
    );

/// "Arkadaşınla (N)" rozeti/girişte otomatik sekme testleri için — girişli,
/// depolamasız (bu davranış `local_game_saves`e hiç dokunmuyor).
AppServices liveBadgeServices(AuthService auth, OnlineGamesRepo onlineGames,
        {OnlineStatus? onlineStatus, FriendsRepo? friends}) =>
    AppServices(
      onlineStatus: onlineStatus ?? OnlineStatus.fake(),
      dictionary: Future.value(words),
      meanings: MeaningStore(bundle: rootBundle),
      auth: auth,
      supabase: null,
      versionGate: VersionGateStatus.ok,
      onlineGames: onlineGames,
      // `LiveGamesTab` listeyi ancak `friends` varken çiziyor; rozet
      // testlerinin çoğu listeye bakmadığından bu alan isteğe bağlı.
      friends: friends,
    );

/// "ARKADAŞINLA" sekmesinin KENDİ rozeti. `find.byType(CountBadge)` tek
/// başına yetmiyor: sekme açıldığında `LiveGamesTab`in alt sekmeleri de
/// rozet taşıyabiliyor, yani genel arama yanlış rozeti bulabilir.
/// ⚠ `.first` KULLANMA: rozet yokken zincirin ucu boşalıyor ve `findsNothing`
/// eşleştiricisi mismatch'i tarif ederken patlıyor ("No results have been
/// found yet") — hata mesajı testin GERÇEK sonucunu gizliyor.
Finder arkadaslaRozeti() => find.descendant(
      of: find.ancestor(
          of: find.byKey(const ValueKey('mod-karti-arkadas')),
          matching: find.byType(Stack)),
      matching: find.byType(CountBadge),
    );

/// [anaSayfa] = false (varsayılan): kurulum ekranı "Yapay Zekaya Karşı"
/// ekranı AÇIK başlar — web'in eski varsayılan sekmesi, yani formu/listeyi
/// sınayan testler değişmeden kalır. true: yalnızca dört kartlı ana sayfa.
Future<void> pumpSetup(WidgetTester tester, AppServices s,
    {bool anaSayfa = false}) async {
  await tester.pumpWidget(MaterialApp(
    theme: kelimekiTheme(),
    // ÜRETİMLE AYNI olmak ZORUNDA (app.dart `navigatorObservers`): Setup'ın
    // "bir ekrandan dönüldü" tazelemesi `RouteAware.didPopNext`ten geliyor ve
    // o yalnızca rotayı gözleyen observer ile ABONE observer aynı nesneyse
    // çalışır. Harness bunu vermezse `didPopNext` HİÇ koşmaz ve dönüş
    // testi — bir hata olmadığı hâlde — düşer.
    navigatorObservers: [kRouteObserver],
    home: SetupScreen(services: s),
  ));
  await tester.pumpAndSettle();
  if (!anaSayfa) await acYapayZeka(tester);
}

void main() {
  tanitimKapisiTestleri();
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUpAll(() async {
    await loadRobotoIfAvailable();
    final f = File('assets/dictionary/words_tr.txt');
    words = SetWordSource(const LineSplitter()
        .convert(f.readAsStringSync())
        .where((w) => w.isNotEmpty));
  });

  // 10 Eylül 2026, kullanıcı iPhone'da (TestFlight) bildirdi: *"setup
  // tarafında oyna butonu ekran dışında kalıyor"*. ÖLÇÜLDÜ (gerçek güvenli
  // alan paylarıyla — üst 59, alt 34): 375 pt genişlikte VARSAYILAN yazı
  // boyutunda bile buton 769–786'ya düşüyordu, görünür alt sınır 778; 393
  // pt'de ×1,0 kurtuluyor ama ×1,3'te ikisi de düşüyordu. 375 pt gerçek bir
  // hedef: iPhone SE/mini ve Display Zoom açık HER iPhone.
  //
  // İlk çözüm buton satırını ekranın altına yapıştırmaktı. 1 Ekim 2026'da
  // (ROADMAP #41 karar 2) "Oyuncular" koltuk listesi tek satıra indi, form
  // kısaldı ve düğme web'le aynı yere, AKIŞA döndü — bu test hâlâ onu
  // KAYDIRMADAN, ilk karede ölçüyor; akıştaki düğme üç bileşimde de geçiyor.
  // 3 Kasım 2026 (ROADMAP #48): Hamle Avı girişi + ayırıcı HER görünümde en
  // üstteydi ve 375 pt @1,3'te düğmeyi ilk kareden ~35 px aşağı itip o tek
  // bileşimi muaf bırakmıştı. 12 Aralık 2026 (ROADMAP #55): Hamle Avı artık
  // YALNIZCA ana sayfada; Yapay Zeka ekranının üstünde yalnızca ince bir başlık
  // var → muafiyet KALKTI, üç bileşim de ilk karede (ölçüldü).
  for (final (genislik, yukseklik, olcek, ilkKare) in const [
    (375.0, 812.0, 1.0, true),
    (375.0, 812.0, kMaxTextScale, true),
    (393.0, 852.0, kMaxTextScale, true),
  ]) {
    testWidgets(
        'OYUNU BAŞLAT ilk karede GÖRÜNÜR — ${genislik.toInt()} pt @$olcek '
        '(akışta, zorluğun altında)', (tester) async {
      const guvenli = EdgeInsets.only(top: 59, bottom: 34);
      await setPhoneViewSize(tester, Size(genislik, yukseklik));
      await tester.pumpWidget(MaterialApp(
        theme: kelimekiTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(olcek),
            padding: guvenli,
            viewPadding: guvenli,
          ),
          child: child!,
        ),
        home: SetupScreen(services: services()),
      ));
      await tester.pumpAndSettle();
      await acYapayZeka(tester);

      final r = tester.getRect(find.text('OYUNU BAŞLAT'));
      if (!ilkKare) {
        // Muaf bileşim: yine de ekranda VAR (kaydırılabilir gövdede), kaybolmadı.
        expect(r.top, greaterThan(0));
        return;
      }
      expect(r.bottom, lessThanOrEqualTo(yukseklik - guvenli.bottom),
          reason: 'buton alt gösterge payının üstünde kalmalı: '
              '${r.bottom} > ${yukseklik - guvenli.bottom}');
      expect(r.top, greaterThan(0));
    });
  }

  testWidgets(
      'ana sayfa + Yapay Zeka ekranı: dört kart, ← Geri, ekran görüntüsü',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      theme: kelimekiTheme(),
      navigatorObservers: [kRouteObserver],
      home: RepaintBoundary(
        key: key,
        child: ColoredBox(
          color: Colors.white,
          child: SetupScreen(services: services()),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    Future<void> yaz(String ad) => tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final out = File('build/screenshots/$ad.png');
          out.parent.createSync(recursive: true);
          out.writeAsBytesSync(bytes!.buffer.asUint8List());
        });

    // Ana sayfa: düz logo (düğme DEĞİL), dört kart.
    expect(find.byKey(const ValueKey('setup-geri')), findsNothing);
    expect(find.text('← Geri'), findsNothing);
    expect(find.text(kModeCardLocalTitle), findsOneWidget);
    expect(find.text(kModeCardLiveTitle), findsOneWidget);
    expect(find.text('HAMLE AVI'), findsOneWidget);
    expect(find.text('OYUNU BAŞLAT'), findsNothing);
    await yaz('setup_ana_sayfa');

    // Alt ekran: başlık + logo "← Geri" düğmesi; mini oyunlar YOK.
    await acYapayZeka(tester);
    expect(find.byKey(const ValueKey('setup-geri')), findsOneWidget);
    expect(find.text('← Geri'), findsOneWidget);
    expect(find.text(kModeCardLocalTitle), findsOneWidget,
        reason: 'alt ekran başlığı (kart değil)');
    expect(find.text('HAMLE AVI'), findsNothing);
    expect(find.text(kDividerPlay), findsNothing);
    expect(find.text('OYUNU BAŞLAT'), findsOneWidget);
    await yaz('setup_yapay_zeka');

    // ← Geri → ana sayfa.
    await anaSayfayaDon(tester);
    expect(find.text('HAMLE AVI'), findsOneWidget);
    expect(find.byKey(const ValueKey('setup-geri')), findsNothing);
  });

  testWidgets('form: 2/4 seçimi kadroyu değiştirir, ekran görüntüsü',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      theme: kelimekiTheme(),
      home: RepaintBoundary(
        key: key,
        child: ColoredBox(
          color: Colors.white,
          child: SetupScreen(services: services()),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await acYapayZeka(tester);

    // "Oyuncular" koltuk listesi YOK (ROADMAP #41 karar 2) — yerine web'le
    // BİREBİR aynı tek satırlık kadro özeti.
    expect(find.text('OYUNCULAR'), findsNothing);
    expect(find.text('Yapay Zeka 2'), findsNothing);
    expect(find.text('2 kişilik oyunda yapay zekaya karşı oynarsın.'),
        findsOneWidget);

    await tester.tap(find.text('4 KİŞİ'));
    await tester.pump();
    expect(find.text('4 kişilik oyunda 3 yapay zekaya karşı oynarsın.'),
        findsOneWidget);

    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final out = File('build/screenshots/setup_form.png');
      out.parent.createSync(recursive: true);
      out.writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });

  testWidgets(
      'ZORLUK (ROADMAP #23 Faz 4-5): OYUNCU SAYISI\'nın altında Kolay/Normal/'
      'Zor, misafirde varsayılan Kolay, seçili seviyenin açıklaması ve puanı',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 950));
    await pumpSetup(tester, services());

    expect(find.text('ZORLUK'), findsOneWidget);
    expect(find.text('KOLAY'), findsOneWidget);
    expect(find.text('NORMAL'), findsOneWidget);
    // Zor Faz 5'le (7 Eylül 2026) seçiciye girdi (web `SELECTABLE_AI_LEVELS`).
    expect(find.text('ZOR'), findsOneWidget);
    // Sıra web ile aynı: OYUNCU SAYISI → ZORLUK → OYUNU BAŞLAT → üyelik
    // kutusu (ROADMAP #41 karar 2).
    final ySayi = tester.getTopLeft(find.text('OYUNCU SAYISI')).dy;
    final yZorluk = tester.getTopLeft(find.text('ZORLUK')).dy;
    final yBaslat = tester.getTopLeft(find.text('OYUNU BAŞLAT')).dy;
    final yUyelik =
        tester.getTopLeft(find.text('Neden Ücretsiz Üye Olmalıyım?')).dy;
    expect(yZorluk, greaterThan(ySayi));
    expect(yBaslat, greaterThan(yZorluk));
    expect(yUyelik, greaterThan(yBaslat));

    // Her seviyenin altında açıklama var. Bu test MİSAFİR (services()
    // girişsiz) → varsayılan Kolay (1 Ekim 2026, `defaultAiLevel`) ve
    // "(Puan takibi üyelik gerektirir)" eki. Normal'e geçip 2 kişilik →
    // birincilik + "ikincilik puan kazandırmaz". Tam metinler
    // `ai_level_parity_test`te.
    expect(find.textContaining('Karşımda o kadar zor'), findsOneWidget);
    await tester.tap(find.text('NORMAL'));
    await tester.pump();
    expect(find.textContaining('Ortalama bir oyuncuyum'), findsOneWidget);
    expect(
        find.textContaining('birincilik 2 k-lig puanı kazandırır, ikincilik '
            'puan kazandırmaz. (Puan takibi üyelik gerektirir)'),
        findsOneWidget);
    await tester.tap(find.text('KOLAY'));
    await tester.pump();
    expect(find.textContaining('Karşımda o kadar zor'), findsOneWidget);
    expect(find.textContaining('birincilik 1 k-lig puanı kazandırır'),
        findsOneWidget);
    expect(find.textContaining('Ortalama bir oyuncuyum'), findsNothing);
    // 4 kişilik → Kolay'da ikincilik 0 → "puan kazandırmaz" kalır; Normal'de
    // "birincilik 2, ikincilik 1".
    await tester.tap(find.text('4 KİŞİ'));
    await tester.pump();
    expect(find.textContaining('ikincilik puan kazandırmaz'), findsOneWidget);
    await tester.tap(find.text('NORMAL'));
    await tester.pump();
    expect(
        find.textContaining('birincilik 2, ikincilik 1 k-lig puanı kazandırır. '
            '(Puan takibi üyelik gerektirir)'),
        findsOneWidget);
    expect(find.textContaining('Karşımda o kadar zor'), findsNothing);
    await tester.tap(find.text('ZOR'));
    await tester.pump();
    expect(find.textContaining('İyi oyuncuyum'), findsOneWidget);
    expect(
        find.textContaining('birincilik 4, ikincilik 2 k-lig puanı '
            'kazandırıyor. (Puan takibi üyelik gerektirir) Bol şans!'),
        findsOneWidget);
  });

  testWidgets(
      'ZORLUK: Kolay seçilip OYUNU BAŞLAT → state.aiLevel = kolay ve JSON\'da '
      'yazılı (bulut kaydı/web okuyacak)', (tester) async {
    await setPhoneViewSize(tester, const Size(420, 950));
    await pumpSetup(
        tester, services(auth: AuthService.fake(user: fakeUser('me'))));

    await tester.tap(find.text('KOLAY'));
    await tester.pump();
    await tester.tap(find.text('OYUNU BAŞLAT'));
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsOneWidget);
    final screen = tester.widget<GameScreen>(find.byType(GameScreen));
    expect(screen.controller.state.aiLevel, AiLevel.kolay);
    // JSON'da da yazılı — bulut kaydı/web bunu okuyacak.
    expect(gameStateToJson(screen.controller.state)['aiLevel'], 'kolay');
  });

  // Negatif eş — AYRI test: aynı testte ikinci bir pumpSetup, ilk oyunun
  // "devam eden oyun" kartını gösterip formu gizliyor (OYUNU BAŞLAT yok).
  testWidgets(
      'ZORLUK: Normal ile başlayan oyunda aiLevel alanı HİÇ '
      'yazılmaz — `normal` değeri de değil', (tester) async {
    await setPhoneViewSize(tester, const Size(420, 950));
    await pumpSetup(tester, services());
    // Misafirde varsayılan Kolay (1 Ekim 2026) — Normal açıkça seçiliyor.
    await tester.tap(find.text('NORMAL'));
    await tester.pump();
    await tester.tap(find.text('OYUNU BAŞLAT'));
    await tester.pumpAndSettle();
    final screen = tester.widget<GameScreen>(find.byType(GameScreen));
    expect(screen.controller.state.aiLevel, isNull);
    expect(gameStateToJson(screen.controller.state).containsKey('aiLevel'),
        isFalse);
  });

  testWidgets(
      'regresyon (Parça 29): içerik sütunu web\'in max-w-[460px]\'iyle AYNI '
      'genişlikte sınırlı — GameHeader/Board\'un 680\'iyle KARIŞTIRILMAMALI',
      (tester) async {
    // Geniş bir viewport (iPad yatay benzeri) — dar bir ekranda maxWidth'in
    // hiç devreye girmediğini (içerik zaten daha dar olduğunu) fark etmeyiz.
    await setPhoneViewSize(tester, const Size(1024, 900));
    await pumpSetup(tester, services());

    final constrainedBoxes = tester
        .widgetList<ConstrainedBox>(find.byType(ConstrainedBox))
        .where((c) => c.constraints.maxWidth == 460);
    expect(constrainedBoxes, isNotEmpty,
        reason: 'Setup içeriği 460px\'e kısıtlanmış bir ConstrainedBox '
            'içermeli (web Setup.tsx max-w-[460px])');
    expect(
        tester
            .widgetList<ConstrainedBox>(find.byType(ConstrainedBox))
            .where((c) => c.constraints.maxWidth == 480),
        isEmpty,
        reason: 'Eski (yanlış) 480px sabiti hâlâ kullanılıyor');

    // ⚠ Yukarıdaki iki iddia YETMEZ — 13 Ağustos 2026'da kullanıcı aynı
    // şikâyeti ("app web'den geniş duruyor") ikinci kez bildirdiğinde bu
    // test YEŞİLDİ. Sebep: `max-w-[460px] px-4` Tailwind'de border-box,
    // yani 460 dolguyu İÇERİR ve içerik 428'dir; port ise yatay dolguyu
    // ConstrainedBox'ın DIŞINA koyduğundan içerik 460 kalıyordu (%7.5
    // geniş). Ölçülen değer artık burada: tam genişlik bir buton (Column
    // `stretch`) tam olarak 428 olmalı.
    final baslat =
        tester.getSize(find.widgetWithText(NeoButton, 'OYUNU BAŞLAT'));
    expect(baslat.width, 428,
        reason: 'içerik genişliği web ile aynı olmalı: 460 − 2×16 (px-4)');
  });

  testWidgets('OYUNU BAŞLAT: Misafir + YZ kadrosuyla GameScreen açılır',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    await pumpSetup(tester, services());

    await tester.tap(find.text('OYUNU BAŞLAT'));
    await tester.pumpAndSettle();
    // Misafir giriş uyarısı YOK (1 Ekim 2026, ROADMAP #41 karar 4 — web
    // 27 Eylül): OYUNU BAŞLAT doğrudan oyunu açar.
    expect(find.textContaining('lütfen giriş yapın'), findsNothing);

    expect(find.byType(GameScreen), findsOneWidget);
    final screen = tester.widget<GameScreen>(find.byType(GameScreen));
    final players = screen.controller.state.players;
    expect(players, hasLength(2));
    expect(players[0].name, guestPlayerName);
    expect(players[0].isAI, isFalse);
    expect(players[1].name, 'Yapay Zeka 2');
    expect(players[1].isAI, isTrue);
  });

  testWidgets('girişli kullanıcıda da uyarı YOK — oyun doğrudan açılır',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    await pumpSetup(
        tester, services(auth: AuthService.fake(user: fakeUser('me'))));

    await tester.tap(find.text('OYUNU BAŞLAT'));
    await tester.pumpAndSettle();
    expect(find.textContaining('lütfen giriş yapın'), findsNothing);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets(
      'misafirde "Neden Ücretsiz Üye Olmalıyım?" kutusu: 6 madde + giriş açar',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    await pumpSetup(tester, services());

    expect(find.text('Neden Ücretsiz Üye Olmalıyım?'), findsOneWidget);
    // web MEMBERSHIP_PERKS ile birebir aynı sıra — ilk ve son madde yeterli
    // kanıt (aradakiler aynı listeden geliyor, tek tek tekrar etmeye gerek yok).
    expect(find.text('Arkadaşlarınla çoklu canlı oyun oynama'), findsOneWidget);
    expect(find.text('Arkadaş ekleyip listende tutma'), findsOneWidget);
    // Kutu OYUNU BAŞLAT'ın ALTINDA ve ona yapışık değil — web'in `gap-5`i
    // (20). 10 Eylül–1 Ekim 2026 arası düğme ekranın altına yapışıktı ve
    // bu iddia "çubuk içeriği gizlemesin" ölçüyordu; düğme akışa döndü
    // (ROADMAP #41 karar 2), eski iddia geri geldi.
    final baslatAlt =
        tester.getBottomLeft(find.widgetWithText(NeoButton, 'OYUNU BAŞLAT')).dy;
    final kutuUst = tester
        .getTopLeft(find.ancestor(
            of: find.text('Neden Ücretsiz Üye Olmalıyım?'),
            matching: find.byType(MembershipPerksBox)))
        .dy;
    expect(kutuUst - baslatAlt, closeTo(20, 0.5),
        reason: 'web gap-5 = 20 (kutu üstü $kutuUst, düğme altı $baslatAlt)');

    // Zorluk açıklaması her seviyede göründüğünden (6 Eylül 2026) kutu 900
    // px'lik ekranın altına taşıyor; görünmeyen düğmeye dokunuş ulaşmaz.
    await tester.ensureVisible(find.text('GİRİŞ YAP / KAYIT OL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GİRİŞ YAP / KAYIT OL'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthModal), findsOneWidget);
  });

  testWidgets(
      'Arkadaşınla Canlı ekranı misafire giriş çağrısı gösterir, '
      '← Geri ana sayfaya döner', (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    await pumpSetup(tester, services(), anaSayfa: true);

    await acArkadas(tester);
    // Girişsiz + Supabase yapılandırılmamış: LiveGamesTab'ın misafir görünümü;
    // GİRİŞ YAP butonu yalnızca auth.configured iken çizilir (burada değil).
    expect(
        find.text('Canlı oyun oynamak için giriş yapmalısın.'), findsOneWidget);
    expect(find.text('OYUNU BAŞLAT'), findsNothing);

    await anaSayfayaDon(tester);
    expect(find.byKey(const ValueKey('mod-karti-yapay-zeka')), findsOneWidget);
    await acYapayZeka(tester);
    expect(find.text('OYUNU BAŞLAT'), findsOneWidget);
  });

  // ROADMAP #41 karar 23: Arkadaşlar penceresinin OYNA'sı — Setup, üstte bir
  // ekran (oyun) açıksa ona dönüp "Arkadaşınla"ya geçer; formu LiveGamesTab
  // açar (isteği o tüketir, Setup TÜKETMEZ).
  testWidgets('OYNA isteği: üstteki ekran kapanır, Arkadaşınla açılır',
      (tester) async {
    liveGameRequests.reset();
    addTearDown(liveGameRequests.reset);
    await setPhoneViewSize(tester, const Size(420, 900));
    await pumpSetup(
        tester, services(auth: AuthService.fake(user: fakeUser('me'))));
    expect(find.text('OYUNU BAŞLAT'), findsOneWidget);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('oyun ekranı'))));
    await tester.pumpAndSettle();
    expect(find.text('oyun ekranı'), findsOneWidget);

    liveGameRequests
        .request(const LiveGameRequest(friendId: 'f1', playerCount: 2));
    await tester.pumpAndSettle();
    expect(find.text('oyun ekranı'), findsNothing);
    // Arkadaşınla görünümü (bu sahte serviste canlı depo yok → düz metin).
    expect(find.text('OYUNU BAŞLAT'), findsNothing);
    expect(
        find.text('Canlı oyun oynamak için giriş yapmalısın.'), findsOneWidget);
  });

  // ROADMAP #41 karar 9 (web 27 Eylül, port 1 Ekim 2026): girişsiz kullanıcı
  // "Arkadaşınla Canlı" kartına dokununca alttan pencere — Üye Ol · Giriş
  // Yap · Şimdi değil. 12 Aralık 2026 (ROADMAP #55): pencere ANA SAYFANIN
  // üstünde açılır, ekran değişmez; "Şimdi değil"/kapatma ana sayfada bırakır
  // (eskiden Yapay Zeka sekmesine atardı); giriş tamamlanırsa Arkadaş ekranına
  // geçilir. Giriş penceresinden vazgeçilirse pencere geri gelir (web
  // `guestSheetOpen && !showAuthModal`).
  group('girişsiz Arkadaşınla Canlı penceresi', () {
    Future<void> arkadasinla(WidgetTester tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      await pumpSetup(tester, services(auth: AuthService.fake()),
          anaSayfa: true);
      await tester.tap(find.byKey(const ValueKey('mod-karti-arkadas')));
      await tester.pumpAndSettle();
      expect(find.text(kGuestLiveTitle), findsOneWidget);
      expect(find.text(kGuestLiveBody), findsOneWidget);
      // Pencere ana sayfanın ÜSTÜNDE: ekran değişmedi.
      expect(
          find.byKey(const ValueKey('mod-karti-yapay-zeka')), findsOneWidget);
    }

    testWidgets('"Şimdi değil" → pencere kapanır, ana sayfada kalınır',
        (tester) async {
      await arkadasinla(tester);
      await tester.tap(find.text('ŞİMDİ DEĞİL'));
      await tester.pumpAndSettle();
      expect(find.text(kGuestLiveTitle), findsNothing);
      expect(
          find.byKey(const ValueKey('mod-karti-yapay-zeka')), findsOneWidget);
      expect(find.text('OYUNU BAŞLAT'), findsNothing);
      expect(find.byKey(const ValueKey('setup-geri')), findsNothing);
    });

    testWidgets('zemine dokunmak da ana sayfada bırakır', (tester) async {
      await arkadasinla(tester);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text(kGuestLiveTitle), findsNothing);
      expect(
          find.byKey(const ValueKey('mod-karti-yapay-zeka')), findsOneWidget);
      expect(find.text('OYUNU BAŞLAT'), findsNothing);
    });

    testWidgets(
        'GİRİŞ YAP → giriş penceresi; vazgeçince alt pencere geri gelir',
        (tester) async {
      await arkadasinla(tester);
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('GİRİŞ YAP')));
      await tester.pumpAndSettle();
      expect(find.byType(AuthModal), findsOneWidget);
      expect(find.text(kGuestLiveTitle), findsNothing);
      expect(find.textContaining('TAKMA İSİM', findRichText: true),
          findsNothing); // giriş modu
      Navigator.of(tester.element(find.byType(AuthModal))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(AuthModal), findsNothing);
      expect(find.text(kGuestLiveTitle), findsOneWidget);
    });

    testWidgets('ÜYE OL → giriş penceresi KAYIT modunda açılır',
        (tester) async {
      await arkadasinla(tester);
      await tester.tap(find.text('ÜYE OL'));
      await tester.pumpAndSettle();
      expect(find.byType(AuthModal), findsOneWidget);
      expect(find.textContaining('TAKMA İSİM', findRichText: true),
          findsOneWidget);
    });

    testWidgets(
        'giriş TAMAMLANIRSA Arkadaş ekranına geçilir (ana sayfada kalınmaz)',
        (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      final auth = AuthService.fake();
      await pumpSetup(tester, services(auth: auth), anaSayfa: true);
      await tester.tap(find.byKey(const ValueKey('mod-karti-arkadas')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('GİRİŞ YAP')));
      await tester.pumpAndSettle();
      expect(find.byType(AuthModal), findsOneWidget);
      auth.debugSetUser(fakeUser('me'));
      await tester.pumpAndSettle();
      if (find.byType(AuthModal).evaluate().isNotEmpty) {
        Navigator.of(tester.element(find.byType(AuthModal))).pop();
        await tester.pumpAndSettle();
      }
      expect(find.text(kGuestLiveTitle), findsNothing);
      expect(find.byKey(const ValueKey('setup-geri')), findsOneWidget,
          reason: 'alt ekrana (Arkadaş) geçildi → logo "← Geri" düğmesi');
    });

    test('metinler web `GuestLiveSheet` ile BİREBİR', () {
      final web = readRepoFile('src/components/LiveGamesTab.tsx');
      // Web JSX'te gövde metni tek satır; başlık ayrı satırda.
      for (final t in [
        kGuestLiveTitle,
        kGuestLiveBody,
        kGuestLiveSignup,
        kGuestLiveLogin,
        kGuestLiveToAi,
      ]) {
        expect(web.contains(t), isTrue, reason: 'web metni ayrıştı: "$t"');
      }
    });
  });

  testWidgets(
      'kayıt varken anti-kaçış: form yok, Devam Eden Oyun satırı + devam',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    // SQLite (ffi) I/O'su GERÇEK async — testWidgets'ın fake-async bölgesi
    // bunları asla çözmez (ilk sürüm 10 dakika asılı kaldı); depolamaya
    // dokunan her adım runAsync köprüsünden geçmek zorunda.
    late AppStorage storage;
    late int savedTurn;
    await tester.runAsync(() async {
      // Önce gerçek bir yarım oyun kaydet (turnCount>=2, sıra misafirde).
      storage = await openTestStorage();
      final repo = LocalGameRepo(storage);
      // Tohumlu RNG (7 Eylül 2026): tohumsuz rafla YZ nadiren ilk hamlede
      // kelime bulamayıp DEĞİŞİM yapıyor, skoru 0 kalıyor ve aşağıdaki "tek
      // bir 0" beklentisi CI'da rastgele düşüyordu (PR #475'te bir kez).
      // Testin konusu düzen, YZ'nin hamlesi değil — raf sabitlendi.
      final c = GameController(
          words: words,
          autoPlayAi: false,
          nowIso: () => '',
          rng: Mulberry32(7));
      final session = repo.attach(c);
      c.dispatch(StartAction(const [
        PlayerSetup(name: guestPlayerName, isAI: false),
        PlayerSetup(name: 'Yapay Zeka 2', isAI: true),
      ]));
      c.dispatch(const PassAction());
      c.dispatch(const AiPlayAction());
      expect(c.state.turnCount, greaterThanOrEqualTo(2));
      savedTurn = c.state.turnCount;
      await session.end();
    });

    await pumpSetup(tester, services(storage: Future.value(storage)));
    // initState'in depolama zinciri (loadSave/drain) gerçek async — çözülene
    // kadar runAsync ile bekleyip yeniden çiz.
    for (var i = 0;
        i < 50 && tester.any(find.text('KAYITLAR KONTROL EDİLİYOR…'));
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(find.text('DEVAM EDEN OYUN'), findsOneWidget);
    expect(find.textContaining('SIRA SENDE'), findsOneWidget);
    expect(find.textContaining('SONRA SİLİNECEK'), findsOneWidget);
    // Anti-kaçış: yeni oyun formu hiç yok.
    expect(find.text('OYUNU BAŞLAT'), findsNothing);
    expect(find.text('OYUNCU SAYISI'), findsNothing);
    // Web: bu görünümde de (form yerine) kutu çıkıyor — className="mt-2" ile.
    expect(find.text('Neden Ücretsiz Üye Olmalıyım?'), findsOneWidget);

    // Devam: satıra dokun → GameScreen aynı turdan açılır. Dokunuş
    // loadSave (gerçek I/O) tetiklediğinden yine runAsync köprüsü gerekir.
    await tester.tap(find.textContaining('SIRA SENDE'));
    for (var i = 0; i < 50 && !tester.any(find.byType(GameScreen)); i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsOneWidget);
    final screen = tester.widget<GameScreen>(find.byType(GameScreen));
    expect(screen.controller.state.turnCount, savedTurn);
    expect(screen.controller.state.multiSession, isTrue);
    await tester.runAsync(() => storage.close());
  });

  testWidgets(
      'oyun ekranı AÇIKKEN giriş yapılırsa TEK bulut satırı doğar '
      '(migrasyon kapısı — 15 Eylül 2026 hayalet satırı)', (tester) async {
    // Vakanın uçtan uca hâli: misafir oyunun ORTASINDA giriş yapıyor.
    // Setup route'u oyun ekranının ALTINDA ayakta kaldığından auth
    // dinleyicisi hâlâ çalışıyor ve `migrateGuestSave` misafir slotunu
    // buluta taşımaya kalkıyordu; devri `GameSessionHost` de yaptığından
    // AYNI oyun İKİ satır olup biri bir daha güncellenmeyen bir "Devam Eden
    // Oyun" olarak kalıyordu. Kapı (`_gameRouteOpen`) migrasyonu susturur.
    await setPhoneViewSize(tester, const Size(420, 900));
    late AppStorage storage;
    await tester.runAsync(() async {
      storage = await openTestStorage();
      final repo = LocalGameRepo(storage);
      final c = GameController(
          words: words,
          autoPlayAi: false,
          nowIso: () => '',
          rng: Mulberry32(7));
      final session = repo.attach(c);
      c.dispatch(StartAction(const [
        PlayerSetup(name: guestPlayerName, isAI: false),
        PlayerSetup(name: 'Yapay Zeka 2', isAI: true),
      ]));
      c.dispatch(const PassAction());
      c.dispatch(const AiPlayAction());
      await session.end();
    });

    final gw = FakeSaveGateway();
    final auth = AuthService.fake(
        profile: const KProfile(id: 'me', displayName: 'Ironman'));
    await pumpSetup(
        tester,
        services(
            storage: Future.value(storage),
            auth: auth,
            cloudSaves: CloudSaveRepo(gw)));
    for (var i = 0;
        i < 50 && tester.any(find.text('KAYITLAR KONTROL EDİLİYOR…'));
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.tap(find.textContaining('SIRA SENDE'));
    for (var i = 0; i < 50 && !tester.any(find.byType(GameScreen)); i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(find.byType(GameScreen), findsOneWidget);

    // ——— OYUN İÇİNDE GİRİŞ (oyun ekranının GİRİŞ düğmesi) ———
    auth.debugSetUser(fakeUser('me'));
    // ⚠ İKİ ayrı saat ilerletilmek zorunda: bulut yazmasının 600 ms'lik
    // debounce'u testin SAHTE saatinde yaşıyor (`pump(süre)` ilerletir,
    // süresiz `pump()` İLERLETMEZ — ilk yazımda satır bu yüzden hiç
    // doğmadı), depolama/ağ I/O'su ise GERÇEK async (`runAsync`).
    for (var i = 0; i < 30 && gw.rows.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    // Migrasyonun ikinci satırı açması için fazladan zaman tanı — testin
    // iddiası "henüz açmadı" değil, "AÇMIYOR".
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }

    expect(gw.rows, hasLength(1),
        reason: 'devir + migrasyon aynı oyunu iki satıra bölmemeli');
    final satir = gameStateFromJson(
        (gw.rows.values.single['state'] as Map).cast<String, Object?>());
    final ekran = tester.widget<GameScreen>(find.byType(GameScreen));
    expect(satir.turnCount, ekran.controller.state.turnCount);
    expect(satir.players[0].name, 'Ironman');
    // Devirde başlatılan misafir-slotu silmesi GERÇEK sqflite I/O'su ve bu
    // test rotayı hiç pop etmediğinden `host.end()` onu beklemiyor —
    // `drainRealIo` olmadan yük altındaki CI'da "A Timer is still pending"
    // riski kalır (bkz. support/real_io.dart).
    await drainRealIo(tester);
    await tester.runAsync(() => storage.close());
  });

  testWidgets('GİRİŞ satırının üstü/altı web ile aynı (12/0)', (tester) async {
    // 13 Ağustos 2026, kullanıcı yan yana karşılaştırmayla bildirdi: "sağ
    // üstteki giriş butonunun üstündeki boşluk app'de daha fazla, biraz
    // aşağıda duruyor."
    //
    // Web'de bu satır Setup içeriğinden AYRI bir kutu (`App.tsx`):
    //   <div … px-3.5 pt-3>   <UserMenu/>        → ÜSTTE 12
    //   <main><div … px-4 py-6>                  → 24
    //     <div … -mt-5>  <LogoMark/>             → −20  ⇒ ARADA 4
    // Yani `py-6`nın 24'ü logo bloğunun NEGATİF margin'iyle eriyor — o
    // margin gözden kaçarsa hesap 24 çıkar. Derlenmiş CSS + Chromium'da
    // iki viewport'ta (1000/420) ölçüldü: 12.0 ve 4.0.
    //
    // Port ise tek sütun kullandığından üstte 24 (kaydırma dolgusu)
    // veriyordu; ARADAKİ 4'ü baştan doğruydu ve 13 Ağustos 2026'da
    // kullanıcı onu tercih edince web `-mt-3`ten `-mt-5`e çekildi.
    await setPhoneViewSize(tester, const Size(1000, 800));
    final gw = FakeOnlineGamesGateway();
    await pumpSetup(
        tester, liveBadgeServices(AuthService.fake(), OnlineGamesRepo(gw)));

    final ekran = tester.getRect(find.byType(SetupScreen));
    final giris = tester.getRect(find.byType(AccountButton));
    final logo = tester.getRect(find.byType(LogoMark).first);

    expect(giris.top - ekran.top, 12, reason: 'GİRİŞ üstü web pt-3 = 12');
    // 17 Ağustos 2026: kullanıcı Blok 6 görsel turunda 4'ü de kaldırdı
    // (*"az boşluk bize alt kısımda daha fazla yer kazandırır"*). İKİ taraf
    // birlikte indi — web `-mt-5` → `-mt-6`, portta `SizedBox` silindi.
    // 5 Kasım 2026 (kullanıcı isteği): logo GİRİŞ ile AYNI satırda, solda —
    // web `App.tsx` kurulum dalının `justify-between` satırı. Boy oyun
    // başlığındaki logonun 1,2 katı (1000 px'te üst sınır 43.2).
    expect(logo.height, moreOrLessEquals(43.2, epsilon: 0.5));
    expect(logo.left, lessThan(giris.left), reason: 'logo solda, GİRİŞ sağda');
    expect(logo.center.dy, moreOrLessEquals(giris.center.dy, epsilon: 1),
        reason: 'ikisi aynı satırda, dikeyde ortalı');
  });

  testWidgets(
      'Arkadaş kartı rozeti: bekleyen davet + sırası bende olan oyun toplamı; '
      'girişte ekran OTOMATİK AÇILMAZ (12 Aralık 2026: ana sayfa hep açılır)',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    final gw = FakeOnlineGamesGateway()
      ..rows = [
        gameRow(
            id: 'inv',
            myId: 'me',
            status: 'pending',
            myRole: 'invitee',
            myInviteStatus: 'pending',
            myInviteId: 'i1'),
      ];
    await pumpSetup(
        tester,
        liveBadgeServices(
            AuthService.fake(user: fakeUser('me')), OnlineGamesRepo(gw)),
        anaSayfa: true);

    expect(tester.widget<CountBadge>(find.byType(CountBadge)).count, 1);
    expect(arkadaslaRozeti(), findsOneWidget);
    // Eskiden bekleyen iş varken girişte "Arkadaşınla" kendiliğinden açılırdı
    // (web `appliedLoginDefaultRef`); kullanıcı kararıyla KAPANDI.
    expect(find.byType(LiveGamesTab), findsNothing);
    expect(find.byKey(const ValueKey('mod-karti-yapay-zeka')), findsOneWidget);
  });

  testWidgets(
      'Arkadaş kartı rozeti: bekleyen iş YOKKEN rozet çıkmaz ve ana sayfa '
      'açık kalır (negatif eşi — kök CLAUDE.md dersi)', (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    final gw = FakeOnlineGamesGateway();
    await pumpSetup(
        tester,
        liveBadgeServices(
            AuthService.fake(user: fakeUser('me')), OnlineGamesRepo(gw)),
        anaSayfa: true);

    expect(find.byType(CountBadge), findsNothing);
    expect(find.byType(LiveGamesTab), findsNothing);
    expect(find.text('OYUNU BAŞLAT'), findsNothing);
    expect(find.byKey(const ValueKey('mod-karti-arkadas')), findsOneWidget);
  });

  testWidgets(
      'hesap değişiminde (çıkış) alt ekran ANA SAYFAYA döner; ikinci hesap '
      'bekleyen işi olsa bile ana sayfada kalır (web 5 Ağustos dersi + 12 Aralık)',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    final gw = FakeOnlineGamesGateway()
      ..rows = [
        gameRow(
            id: 'inv',
            myId: 'a',
            status: 'pending',
            myRole: 'invitee',
            myInviteStatus: 'pending',
            myInviteId: 'i1'),
      ];
    final auth = AuthService.fake(user: fakeUser('a'));
    await pumpSetup(tester, liveBadgeServices(auth, OnlineGamesRepo(gw)),
        anaSayfa: true);
    expect(find.byType(LiveGamesTab), findsNothing);
    await acArkadas(tester);
    expect(find.byType(LiveGamesTab), findsOneWidget);

    // Çıkış: bomboş bir alt ekranda kalmasın diye ana sayfaya sıfırlanmalı.
    auth.debugSetUser(null);
    await tester.pumpAndSettle();
    expect(find.byType(LiveGamesTab), findsNothing);
    expect(find.byKey(const ValueKey('mod-karti-arkadas')), findsOneWidget);

    // İkinci hesap (b): kendi bekleyen işi var ama ekran AÇILMAZ — yalnızca
    // kart rozeti sayıyı gösterir.
    gw.rows = [
      gameRow(
          id: 'inv2',
          myId: 'b',
          status: 'pending',
          myRole: 'invitee',
          myInviteStatus: 'pending',
          myInviteId: 'i2'),
    ];
    auth.debugSetUser(fakeUser('b'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveGamesTab), findsNothing);
    expect(arkadaslaRozeti(), findsOneWidget);
  });

  // 1 Ekim 2026: "Tanıtım" linki KALKTI. 5 Kasım 2026: "Nasıl oynanır?"
  // bağlantısı da logo altından kalktı → footer'daki "Yardım" (herkes için).
  testWidgets(
      'logo altında link satırı YOK; "Yardım" footer\'da ve yardımı açar',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    await pumpSetup(tester, services());
    expect(find.text('Nasıl oynanır?'), findsNothing);
    expect(find.text('Tanıtım'), findsNothing);
    expect(find.text(' · '), findsNothing);

    await tester.scrollUntilVisible(find.text('Yardım'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Yardım'));
    await tester.pumpAndSettle();
    expect(find.text('HIZLI BAŞLANGIÇ'), findsOneWidget);
  });

  testWidgets('footer: "Yardım" girişli kullanıcıda da var (herkes için)',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    await pumpSetup(
        tester, services(auth: AuthService.fake(user: fakeUser('me'))));
    await tester.scrollUntilVisible(find.text('Yardım'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Yardım'), findsOneWidget);
  });

  testWidgets(
      'oyun kartları + seçim butonları web ile AYNI punto/kutu — ölçülerek '
      'eşlendi (kart 14px başlık/56px; OYUNCU SAYISI 14px/44px)',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    await tester.pumpWidget(MaterialApp(
      theme: kelimekiTheme(),
      home: SetupScreen(services: services()),
    ));
    await tester.pumpAndSettle();

    // 12 Aralık 2026: "YAPAY ZEKA"/"ARKADAŞ" sekmeleri iki karta döndü (web
    // `ModeCard`: `min-h-[56px]`, başlık `text-sm` 14px kalın, ipucu 10px mono).
    final baslik = tester.widget<Text>(find.text(kModeCardLocalTitle));
    expect(baslik.style!.fontSize, 14);
    expect(baslik.style!.fontWeight, FontWeight.bold);
    final ipucu = tester.widget<Text>(find.text(kModeCardLocalHint));
    expect(ipucu.style!.fontSize, 10);
    expect(
        tester
            .getSize(find.byKey(const ValueKey('mod-karti-yapay-zeka')))
            .height,
        greaterThanOrEqualTo(56 - 0.01));

    // Beklenen değerler web'in DERLENMİŞ CSS'i (dist/assets/index-*.css)
    // Chromium'da render edilip `getComputedStyle`/`getBoundingClientRect`
    // ile okunarak alındı — Tailwind sınıflarından zihnen türetilmedi
    // (Parça 33'ün dersi). Oyuncu sayısı butonları (`_ChoiceButton`) aynen:
    await acYapayZeka(tester);
    final sayi = tester.widget<Text>(find.text('2 KİŞİ'));
    expect(sayi.style!.fontSize, 14);
    expect(sayi.style!.height, moreOrLessEquals(20 / 14, epsilon: 0.001));

    // Kutu yüksekliği: 12+12 dolgu + 20 satır = 44. Web'de 46 ölçülüyor;
    // aradaki 2px, web'in `border`ının yer kaplaması. Flutter'da çerçeve
    // `foregroundDecoration`da (Parça 4'ün bilinçli kararı — aktif/pasif
    // kalınlık farkı düzeni kaydırmasın diye) ve yer KAPLAMIYOR. Telafi için
    // sahte bir dolgu eklenmedi: bu, çerçeve bir gün decoration'a taşınırsa
    // sessizce iki kez sayılacak bir sihirli sayı olurdu. 2px fark bilinçli.
    expect(
      tester.getSize(find.byType(NeoButton).first).height,
      moreOrLessEquals(44, epsilon: 0.5),
    );
  });

  // Parça 56 — web ile ÖLÇÜLEREK hizalanan Setup metrikleri. Değerlerin
  // hepsi kelimeki.com'un DERLENMİŞ CSS'i Chromium'da render edilerek
  // alındı (Tailwind sınıflarından zihnen türetilmedi — Parça 33 dersi).
  testWidgets('Setup başlık bloğu ve hukuki alt satır web ile aynı',
      (tester) async {
    await setPhoneViewSize(tester, const Size(390, 844));
    await pumpSetup(tester, services());

    // Web ölçümü: logo alt → paragraf üst 20px, paragraf alt → link üst
    // 16px (blok `gap-1` + paragrafın `mt-4`/linklerin `mt-3`ü ÜST ÜSTE
    // biniyor — port ikisinde de yalnızca margin'i taşımıştı).
    //
    // ⚠ 24 AĞUSTOS 2026 — İKİNCİ sayı 16 → 33: link satırı artık 48px'lik
    // bir dokunma hedefi (`TapTarget`; web `min-h-[48px]`) ve METİN o
    // kutunun ortasında duruyor, yani boşluğun üstüne kutunun üst yarısı
    // (17px) ekleniyor. Aradaki 16px'lik AYIRICI değişmedi — değişen,
    // metnin kendi kutusu içindeki yeri. İki platform BİRLİKTE büyüdü.
    // ⚠ 7 EYLÜL 2026 — 33 → 16 (kullanıcı: "fazla boşlukları makul hale
    // getir"): ayırıcı 16 → 8 (web `mt-3` → `mt-1`) ve hedef 48 → 32 (web
    // `min-h-[32px]`), yani 8 + (32-16)/2 = 16. Yine iki platform birlikte.
    // ⚠ 1 EKİM 2026 — tanıtım paragrafı KALKTI (ROADMAP #41 karar 2, web
    // 27 Eylül): logo → link metni = ayırıcı 8 (web `gap-1` + `mt-1`) +
    // 32px'lik dokunma hedefinin üst yarısı (8) = 16.
    // 5 Kasım 2026: logo→link ölçümleri kalktı — "Nasıl oynanır?" logo altından
    // footer'a ("Yardım") taşındı; logo artık GİRİŞ satırında (yukarıdaki test).
    expect(find.textContaining('Kelimeler kurarak'), findsNothing);
    expect(find.text('Nasıl oynanır?'), findsNothing);

    // Web Setup'ın en altındaki hukuki linkler — port hiç taşımamıştı.
    await tester.scrollUntilVisible(find.text('Kullanım Koşulları'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Kullanım Koşulları'), findsOneWidget);
    expect(find.text('Gizlilik Politikası'), findsOneWidget);
  });

  // Web `Setup.tsx` ana sayfa (12 Aralık 2026, ROADMAP #55): DÖRT kart, kabın
  // `gap-5`iyle (20 px) alt alta — "Kelimeki oyna" ayırıcısı → Yapay Zeka →
  // Arkadaş → Hamle Avı → "Ya da bir mini oyun dene" → Kelime Avı → Harf Ağı
  // (15 Ara 2026). Hem misafirde hem girişlide aynı; mini oyunlar YALNIZCA ana
  // sayfada, "YENİ" balonu hepsinde görünür.
  for (final girisli in [false, true]) {
    testWidgets(
        'ana sayfa (${girisli ? "girişli" : "misafir"}): dört kart 20 px '
        'aralıkla, Hamle Avı Arkadaş\'ın altında, YENİ balonu görünür',
        (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      await pumpSetup(
          tester,
          services(
              auth: girisli ? AuthService.fake(user: fakeUser('me')) : null),
          anaSayfa: true);
      final baslik = tester.getRect(find.text(kDividerPlay));
      final yz =
          tester.getRect(find.byKey(const ValueKey('mod-karti-yapay-zeka')));
      final arkadas =
          tester.getRect(find.byKey(const ValueKey('mod-karti-arkadas')));
      final mini = tester.getRect(find.text(kDividerMini));
      final hamle =
          tester.getRect(find.byKey(const ValueKey('hamle-avi-buton')));
      // Kelime Avı (12 Aralık 2026, ROADMAP #54): Hamle Avı'nın hemen altında,
      // aynı `gap-5` (20); web `HamleAviButton`ın iki düğmesi.
      final kelime =
          tester.getRect(find.byKey(const ValueKey('kelime-avi-buton')));
      expect(find.text('KELİME AVI'), findsOneWidget);
      expect(find.text('5 dakikada 5 harfli kelimeyi bul!'), findsOneWidget);
      expect(find.byKey(const ValueKey('kelime-avi-yeni')), findsOneWidget);
      expect(find.text('HAMLE AVI'), findsOneWidget);
      expect(find.text('3 dakikada en iyi hamleyi bul!'), findsOneWidget);
      // Hamle Avı'nda "YENİ" balonu YOK (16 Aralık 2026); Kelime Avı'nda duruyor.
      expect(find.byKey(const ValueKey('hamle-avi-yeni')), findsNothing);
      // Eski "KİME KARŞI" sekme başlığı ve "YA DA BİR OYUN KUR" ayırıcısı YOK.
      expect(find.text('KİME KARŞI'), findsNothing);
      expect(find.text('YA DA BİR OYUN KUR'), findsNothing);
      // 56 = dokunma hedefi tabanı. `- 0.01` payı: logo satırı #940'tan beri
      // AKIŞKAN (kesirli) yükseklikte olduğundan koordinatlar kesirli çıkıyor.
      expect(yz.height, greaterThanOrEqualTo(56 - 0.01));
      expect(arkadas.height, greaterThanOrEqualTo(56 - 0.01));
      expect(hamle.height, greaterThanOrEqualTo(56 - 0.01));
      expect(yz.top - baslik.bottom, closeTo(20, 2));
      expect(arkadas.top - yz.bottom, closeTo(20, 2));
      // 15 Aralık 2026 (ROADMAP #57): Hamle Avı "Kelimeki oyna" bölümünde,
      // Arkadaş kartının ALTINDA; ayırıcının altında Kelime Avı + Harf Ağı.
      final harf = tester.getRect(find.byKey(const ValueKey('harf-agi-buton')));
      expect(find.text('HARF AĞI'), findsOneWidget);
      expect(find.text('4-5 dakikada tahtadaki kelimeleri bul!'), findsOneWidget);
      expect(find.byKey(const ValueKey('harf-agi-yeni')), findsOneWidget);
      expect(hamle.top - arkadas.bottom, closeTo(20, 2));
      expect(mini.top - hamle.bottom, closeTo(20, 2));
      expect(kelime.top - mini.bottom, closeTo(20, 2));
      expect(harf.top - kelime.bottom, closeTo(20, 2));
      expect(kelime.height, greaterThanOrEqualTo(56 - 0.01));
      expect(harf.height, greaterThanOrEqualTo(56 - 0.01));
    });
  }

  // 6 Kasım 2026 (#940 + #924): logo satırı → İLK öğe arası web `py-6` = 24,
  // girişli ve misafir aynı. 12 Aralık 2026: ilk öğe artık "Kelimeki oyna"
  // başlığı (eskiden Hamle Avı girişi).
  testWidgets(
      'logo satırı → ilk öğe arası web py-6 = 24 (girişli ve misafir aynı)',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 900));
    for (final svc in [
      services(),
      services(auth: AuthService.fake(user: fakeUser('me'))),
    ]) {
      await pumpSetup(tester, svc, anaSayfa: true);
      expect(find.textContaining('Kelimeler kurarak'), findsNothing);
      expect(find.text('Nasıl oynanır?'), findsNothing);

      final satir = tester.getRect(find
          .ancestor(of: find.byType(LogoMark).first, matching: find.byType(Row))
          .first);
      final ilk = tester.getRect(find.text(kDividerPlay));
      expect(ilk.top - satir.bottom, closeTo(24, 1.5));
    }
  });

  // 15 Aralık 2026 (kullanıcı cihazda yakaladı): web `-mt-4` (#1046) portta yoktu —
  // iki footer satırının merkezleri web'de 32 px, portta 48 idi.
  testWidgets(
      'footer: "Paylaş · Yardım" satırı web gibi 16 px yukarı biner (merkezler 32 px)',
      (tester) async {
    await setPhoneViewSize(tester, const Size(420, 950));
    await pumpSetup(tester, services());
    await tester.scrollUntilVisible(find.text('Kullanım Koşulları'), 200,
        scrollable: find.byType(Scrollable).first);
    final ust = tester.getCenter(find.text('Gizlilik Politikası')).dy;
    final alt = tester.getCenter(find.text('Paylaş')).dy;
    expect(alt - ust, closeTo(32, 1.5));
  });

  // 19 Ağustos 2026 (kullanıcı isteği): "Paylaş" artık GİRİŞTEN BAĞIMSIZ —
  // web `Setup.tsx` de onu `user &&` koşuluna bağlamıyor. Yani misafir de
  // girişli de AYNI üç maddeli footer'ı görüyor.
  testWidgets(
      'footer: "Paylaş" misafirde de görünür (giriş şartı YOK) ve '
      'altında "© Kelimeki" satırı var', (tester) async {
    await setPhoneViewSize(tester, const Size(420, 950));
    await pumpSetup(tester, services());

    await tester.scrollUntilVisible(find.text('Kullanım Koşulları'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Kullanım Koşulları'), findsOneWidget);
    expect(find.text('Gizlilik Politikası'), findsOneWidget);
    expect(find.text('Paylaş'), findsOneWidget);
    expect(find.text('© Kelimeki'), findsOneWidget);

    // Ayraç SAYISI da ölçülüyor: metnin VARLIĞINI doğrulayan bir test,
    // aradaki tutkalın (ayraç/boşluk) web'den sapmasını göremez — nitekim
    // 17 Ağustos'taki ilk sürümde girişli footer'da ayraç EKSİKTİ ve dört
    // test birden yeşil kalmıştı. 9 Kasım 2026'dan beri İKİ satır × birer ayraç
    // (Koşullar · Gizlilik / Paylaş · Yardım) = 2 ayraç.
    // Not: logo altındaki misafir link satırı BOŞLUKLU ' · ' kullanıyor,
    // yani bu finder'a takılmıyor (ölçüldü).
    expect(find.text('·'), findsNWidgets(2));

    // Telif satırı hukuki satırın ALTINDA (web'in "Son çağrı" footer'ı).
    final legal = tester.getRect(find.text('Kullanım Koşulları'));
    final copy = tester.getRect(find.text('© Kelimeki'));
    expect(copy.top, greaterThan(legal.bottom));

    // ...ve ORTALI. 19 Ağustos 2026'da kullanıcı cihazda sola yapışmış
    // gördü: kapsayıcı Column `CrossAxisAlignment.stretch` olduğundan bu
    // Text tam genişliği kaplıyor ve `textAlign` verilmezse varsayılan
    // `start`, yani SOLA hizalanıyor.
    //
    // ⚠ BURADA GEOMETRİK BİR ORTALAMA KONTROLÜ İŞE YARAMAZ — tam da bu
    // yüzden hata satır eklendiği günden beri testten kaçtı: `stretch`
    // altında Text'in RenderBox'ı zaten tam genişlikte, yani `getRect(...).center.dx` iki
    // durumda da ekran merkezini verir; sola kaçan şey KUTU değil kutunun
    // İÇİNDEKİ glyph'ler. Bu yüzden boyamayı belirleyen özelliğin kendisi
    // ölçülüyor. Aynı sebeple yukarıdaki `copy.top > legal.bottom` kontrolü
    // de bu sapmayı göremiyordu — dikey sıra doğruydu.
    expect(tester.widget<Text>(find.text('© Kelimeki')).textAlign,
        TextAlign.center,
        reason: 'Telif satırı web\'de ortalı; `stretch` Column altında bunu '
            'sağlayan tek şey textAlign.center.');
  });

  testWidgets(
      'footer: "Paylaş" mevcut handleShare\'i (?ref=arkadas) ÇAĞIRIR — '
      'yeni bir paylaşım yolu yazılmadı', (tester) async {
    // GA4 `invite_link_shared` {source: setup_footer} — Faz 3.
    final fakeAnalytics = FakeAnalytics();
    analytics.configure(fakeAnalytics);
    addTearDown(analytics.reset);
    await setPhoneViewSize(tester, const Size(420, 950));
    String? sharedText;
    String? sharedUrl;
    await tester.pumpWidget(MaterialApp(
      theme: kelimekiTheme(),
      home: SetupScreen(
        services: services(auth: AuthService.fake(user: fakeUser('me'))),
        share: ({
          required png,
          required text,
          required url,
          required origin,
        }) async {
          sharedText = text;
          sharedUrl = url;
        },
      ),
    ));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Kullanım Koşulları'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Paylaş'), findsOneWidget);

    // İki satır → İKİ ayraç (Koşullar · Gizlilik / Paylaş · Yardım).
    expect(find.text('·'), findsNWidgets(2));
    expect(find.text('© Kelimeki'), findsOneWidget);

    await tester.tap(find.text('Paylaş'));
    await tester.pump();

    expect(sharedText, 'Hemen ücretsiz dene!');
    expect(sharedUrl, 'https://kelimeki.com/?ref=arkadas');
    expect(fakeAnalytics.names, ['invite_link_shared']);
    expect(fakeAnalytics.events.single.$2, {'source': 'setup_footer'});
  });

  // 9 Kasım 2026 (1.1.6 turu, kullanıcı: "Footer'daki Yardım çok aşağıda
  // gözüküyor"): dört madde tek Wrap'teyken büyük yazıda "Yardım" kendi
  // başına alt satıra düşüyordu. Artık BİLİNÇLİ iki satır; yazı ölçeğinden
  // bağımsız: hukuki iki bağlantı üstte, Paylaş · Yardım altta AYNI satırda.
  for (final olcek in [1.0, kMaxTextScale]) {
    testWidgets(
        'footer İKİ satır: Paylaş ile Yardım AYNI satırda (ölçek $olcek)',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = olcek;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await setPhoneViewSize(tester, const Size(420, 900));
      await pumpSetup(tester, services());
      await tester.scrollUntilVisible(find.text('Yardım'), 200,
          scrollable: find.byType(Scrollable).first);

      final koselar = tester.getRect(find.text('Kullanım Koşulları'));
      final gizlilik = tester.getRect(find.text('Gizlilik Politikası'));
      final paylas = tester.getRect(find.text('Paylaş'));
      final yardim = tester.getRect(find.text('Yardım'));
      expect((koselar.center.dy - gizlilik.center.dy).abs(), lessThan(1.5),
          reason: 'hukuki iki bağlantı aynı satırda olmalı');
      expect((paylas.center.dy - yardim.center.dy).abs(), lessThan(1.5),
          reason: 'Yardım Paylaş ile AYNI satırda olmalı (alt satıra tek '
              'başına düşmemeli)');
      expect(paylas.top, greaterThan(koselar.bottom),
          reason: 'Paylaş · Yardım satırı hukuki satırın ALTINDA');
    });
  }

  testWidgets(
      'teşhis satırı DERLEME kimliğini gösterir (bayat derlemeyi ekran '
      'görüntüsünden ayırt edebilmek için)', (tester) async {
    // 15 Ağustos 2026: kullanıcı iki kez BAYAT bir derlemeyi test edip
    // "düzelmemiş" diye bildirdi — ekranda hangi kodun çalıştığını söyleyen
    // hiçbir şey yoktu. Etiket CI'da `--dart-define=BUILD_SHA=...` ile
    // dolar; testte tanım olmadığından `yerel` yazmalı.
    await setPhoneViewSize(tester, const Size(420, 950));
    await pumpSetup(tester, services());
    expect(find.textContaining('Derleme yerel'), findsOneWidget);
  });

  test('formatBuildLabel — CI damgası, yalnız sha, ve yerel derleme', () {
    expect(formatBuildLabel('', ''), 'yerel');
    expect(formatBuildLabel('', '15.08 11:42'), 'yerel',
        reason: 'sha yoksa saat tek başına bir kimlik DEĞİL');
    expect(formatBuildLabel('a1b2c3d', ''), 'a1b2c3d');
    expect(formatBuildLabel('a1b2c3d', '15.08 11:42'), 'a1b2c3d · 15.08 11:42');
  });

  testWidgets(
      'ARKADAŞINLA rozeti KENDİNİ TOPARLAR: kanal yeniden bağlanınca ve '
      'bağlantı geri gelince tazelenir (27 Ağustos 2026 saha hatası)',
      (tester) async {
    // Kullanıcı bildirdi: zayıf bağlantıda bekleyen 8 oyunu oynadı, rozet
    // 8'de TAKILI kaldı; listedeki her satır "Rakibin hamlesi bekleniyor"
    // diyordu — yani rozet ile liste birbiriyle ÇELİŞİYORDU.
    //
    // Sebep: Realtime kanalı kopunca kendi hamlelerinin yayınladığı olaylar
    // kayboluyor, `pendingCounts()` de ağ hatasında `null` döndüğünden
    // (bilinçli) SON BİLİNEN rozet korunuyor. `LiveGamesTab` bu iki
    // kancayı (onResubscribe + bağlantı dönüşü) baştan beri taşıyordu,
    // rozet taşımıyordu.
    await setPhoneViewSize(tester, const Size(420, 900));
    final net = OnlineStatus.fake();
    final gw = FakeOnlineGamesGateway()
      ..rows = [
        gameRow(
            id: 'inv',
            myId: 'me',
            status: 'pending',
            myRole: 'invitee',
            myInviteStatus: 'pending',
            myInviteId: 'i1'),
      ];
    await pumpSetup(
        tester,
        liveBadgeServices(
            AuthService.fake(user: fakeUser('me')), OnlineGamesRepo(gw),
            onlineStatus: net),
        anaSayfa: true);
    expect(tester.widget<CountBadge>(find.byType(CountBadge)).count, 1);

    // Sunucuda iş bitti ama HİÇBİR olay gelmedi (kanal kopuktu).
    gw.rows = [];

    // ARACIN CANLI OLDUĞUNU ÖNCE KANITLA: kanca olmadan rozet BAYAT kalır.
    // Bu satır düşerse aşağıdaki iddialar boşuna geçerdi.
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<CountBadge>(arkadaslaRozeti()).count, 1,
        reason: 'olay gelmeden rozet zaten tazelenmiş — test bir şey '
            'kanıtlamıyor demektir');

    // (1) Kanal KOPUP yeniden bağlandı.
    // `fireAllOnResubscribe`: sekme açıkken hem rozet hem liste abone —
    // `lastOnResubscribe` yalnızca SONUNCUYU (listeyi) tutuyor.
    gw.fireAllOnResubscribe();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(arkadaslaRozeti(), findsNothing,
        reason: 'yeniden bağlanma bir tazeleme sinyalidir');

    // (2) Bağlantı gidip geri geldi — rozeti yeniden bayatlatıp ölçüyoruz.
    gw.rows = [
      gameRow(
          id: 'inv2',
          myId: 'me',
          status: 'pending',
          myRole: 'invitee',
          myInviteStatus: 'pending',
          myInviteId: 'i2'),
    ];
    net.debugSetOnline(false);
    await tester.pump();
    net.debugSetOnline(true);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.widget<CountBadge>(arkadaslaRozeti()).count, 1,
        reason: 'bağlantı dönünce rozet tazelenmeli (web Setup.tsx '
            "window.addEventListener('online', …) karşılığı)");
  });

  testWidgets(
      'ARKADAŞINLA rozeti oyundan DÖNÜŞTE tazelenir — listeyle AYNI ANDA '
      '(28 Ağustos 2026 saha hatası)', (tester) async {
    // Kullanıcı bildirdi: *"Hiç bekleyen oyunum kalmamış olmasına rağmen
    // tab'da 1 uzun süre durdu. Sonra ekran kapandı, açınca gitti."*
    //
    // Kök sebep bir web↔port YAPI farkı: web'de oyuna girince Setup unmount
    // olup dönüşte remount oluyor, yani rozet effect'i baştan koşuyor.
    // Flutter'da Setup `MaterialApp.home` ve oyun ÜSTÜNE push ediliyor —
    // Setup hiç unmount olmuyor, rozetin tek dayanağı Realtime olayı ve
    // öne dönüş kalıyordu. `LiveGamesTab` dönüş anını LİSTE için baştan beri
    // garanti ediyordu (`_openGame` → `_reload`); rozet etmiyordu.
    await setPhoneViewSize(tester, const Size(420, 900));
    final gw = FakeOnlineGamesGateway()
      ..rows = [gameRow(id: 'g1', myId: 'me', status: 'active')]
      // `current: 1` = 'me' ikinci koltukta, yani SIRA BENDE → rozet 1.
      ..turnRows = [
        {'online_game_id': 'g1', 'current': 1},
      ];
    await pumpSetup(
        tester,
        liveBadgeServices(
            AuthService.fake(user: fakeUser('me')), OnlineGamesRepo(gw),
            friends: FriendsRepo(FakeFriendsGateway())),
        anaSayfa: true);
    expect(tester.widget<CountBadge>(arkadaslaRozeti()).count, 1);

    // Kart rozeti yalnızca ANA SAYFADA görünür; oyunun listesi Arkadaş
    // ekranında (12 Aralık 2026) — oraya geçilir, dönüşte ana sayfaya çıkılıp
    // rozet okunur.
    await acArkadas(tester);
    // "Esiner açtı" satırı 6 Eylül 2026'da kalktı (yerine puan satırı);
    // kart artık anahtarıyla bulunuyor.
    await tester.tap(find.byKey(const ValueKey('game-g1')));
    await tester.pumpAndSettle();
    // `skipOffstage: false` ZORUNLU: push edilen rota üsttekini sahne dışına
    // alır ama SÖKMEZ — hatanın kaynağı zaten tam olarak bu (Setup mount'ta
    // kaldığı için remount tazelemesi hiç olmuyor).
    expect(find.byType(SetupScreen, skipOffstage: false), findsOneWidget,
        reason: 'Setup push altında MOUNT kalıyor — hatanın kaynağı bu');

    // Hamle oynandı: sunucuda bekleyen iş kalmadı ama HİÇBİR Realtime olayı
    // gelmedi (kanal kopuktu / olay kaçtı) ve uygulama öne de dönmedi.
    gw.rows = [];
    gw.turnRows = [];

    // `pageBack()` bir AppBar geri butonu arıyor; Canlı tahtanın kendi
    // çıkış düzeni var, o yüzden rota doğrudan pop ediliyor — testin konusu
    // dönüşün KENDİSİ, kullanıcının onu nasıl tetiklediği değil.
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await anaSayfayaDon(tester);
    expect(arkadaslaRozeti(), findsNothing,
        reason: 'oyundan dönüş, listeninki gibi, rozet için de KESİN bir an');
  });

  testWidgets(
      'ARKADAŞINLA rozeti LİSTEYLE hizalanır: davet kabulünden ve sekme '
      'dönüşünden sonra Realtime olayı gelmese de düşer (28 Eylül 2026 '
      'saha hatası)', (tester) async {
    // Kullanıcı bildirdi: *"Arkadaşınla tabında 1 görünüyordu oyun
    // olmamasına rağmen. Yapay zeka tabına basıp geri geldim ama değişmedi.
    // Uygulamayı kapatıp açtım düzeldi."* Canlıda ölçüldü: rövanş davetini
    // kabul etmişti, yeni oyunda sıra rakipteydi — doğru rozet 0.
    //
    // Kök sebep: kabulden sonra liste kendini tazeliyordu
    // (`_handleRespond` → `_reload`), rozet YALNIZCA Realtime olayını
    // bekliyordu; sekme değiştirmek de yalnızca listeyi yeniden yüklüyordu.
    await setPhoneViewSize(tester, const Size(420, 900));
    Map<String, Object?> davet() => gameRow(
        id: 'inv',
        myId: 'me',
        status: 'pending',
        myRole: 'invitee',
        myInviteStatus: 'pending',
        myInviteId: 'i1');
    final gw = FakeOnlineGamesGateway()..rows = [davet()];
    await pumpSetup(
        tester,
        liveBadgeServices(
            AuthService.fake(user: fakeUser('me')), OnlineGamesRepo(gw),
            friends: FriendsRepo(FakeFriendsGateway())),
        anaSayfa: true);
    // Bekleyen iş var → giriş varsayılanı Canlı sekmesini zaten açtı.
    expect(tester.widget<CountBadge>(arkadaslaRozeti()).count, 1);
    await acArkadas(tester);
    expect(find.text('KABUL ET'), findsOneWidget);

    // (1) Kabul: sunucuda oyun başladı, sıra RAKİPTE (koltuk 0 = Esiner).
    // Sahte uç hiçbir Realtime olayı yayınlamıyor — kanal kopuk gibi.
    gw.rows = [
      gameRow(
          id: 'inv', myId: 'me', myInviteStatus: 'accepted', myInviteId: 'i1'),
    ];
    gw.turnRows = [
      {'online_game_id': 'inv', 'current': 0},
    ];
    await tester.tap(find.text('KABUL ET'));
    await tester.pumpAndSettle();
    expect(gw.responded, [('i1', true)]);
    await anaSayfayaDon(tester);
    expect(arkadaslaRozeti(), findsNothing,
        reason: 'kabulden sonra liste tazelendi — rozet listeyle ÇELİŞEMEZ');

    // (2) Sekme dönüşü: rozeti yeniden bayatlatıp ölçüyoruz. Yeni bir davet
    // geldi ama olayı kaçtı; kullanıcı öteki sekmeye gidip geri geliyor.
    gw.rows = [davet()];
    gw.turnRows = [];
    expect(arkadaslaRozeti(), findsNothing,
        reason: 'olay gelmeden rozet zaten tazelenmiş — test bir şey '
            'kanıtlamıyor demektir');
    await acArkadas(tester);
    await anaSayfayaDon(tester);
    expect(tester.widget<CountBadge>(arkadaslaRozeti()).count, 1,
        reason: 'ekrana dönüş listeyi yeniden yükler, rozet onunla gelir');
  });

  // ─────────────────────────────────────────────────────────────────────
  // SINIF 2 (sessiz sıkışma) — "Devam Eden Oyun" satırı.
  //
  // İLK DÜZELTME YANLIŞ ŞEYİ SUÇLADI: sağ sütunun tamamı eşikte alta
  // alınmıştı ("SIRA SENDE etiketi yer yiyor" gerekçesiyle). Kullanıcı
  // cihazda gördü — etiket kartın ortasında duruyordu — ve ölçüm onu haklı
  // çıkardı (320 px): "SIRA SENDE" 89,6 → 113,4 px, SÜRE satırı 194,3 →
  // 246,9 px. Sağ sütunun enini süre belirliyordu, ölçek 1,0'da bile.
  //
  // Test üç şeyi kilitliyor, çünkü üçü ayrı ayrı bozulabilir:
  //   1. durum etiketi oyuncu satırıyla AYNI satırda (alta kaymıyor),
  //   2. süre satırı ONLARIN ALTINDA,
  //   3. isim alanı ölçek tavanında DARALMIYOR — sıkışmanın kendisi.
  testWidgets(
      'DEVAM EDEN OYUN: durum satırda kalır, süre alta iner, isim alanı sıkışmaz',
      (tester) async {
    late AppStorage storage;
    await tester.runAsync(() async {
      storage = await openTestStorage();
      final repo = LocalGameRepo(storage);
      // Tohumlu RNG (7 Eylül 2026): tohumsuz rafla YZ nadiren ilk hamlede
      // kelime bulamayıp DEĞİŞİM yapıyor, skoru 0 kalıyor ve aşağıdaki "tek
      // bir 0" beklentisi CI'da rastgele düşüyordu (PR #475'te bir kez).
      // Testin konusu düzen, YZ'nin hamlesi değil — raf sabitlendi.
      final c = GameController(
          words: words,
          autoPlayAi: false,
          nowIso: () => '',
          rng: Mulberry32(7));
      final session = repo.attach(c);
      c.dispatch(StartAction(const [
        PlayerSetup(name: guestPlayerName, isAI: false),
        PlayerSetup(name: 'Yapay Zeka 2', isAI: true),
      ]));
      c.dispatch(const PassAction());
      c.dispatch(const AiPlayAction());
      await session.end();
    });

    Future<(double, double, bool, bool)> olc(double olcek) async {
      // En dar desteklenen telefon: sıkışma burada en sert.
      await setPhoneViewSize(tester, const Size(320, 900));
      await tester.pumpWidget(MaterialApp(
        theme: kelimekiTheme(),
        navigatorObservers: [kRouteObserver],
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(olcek)),
            child:
                SetupScreen(services: services(storage: Future.value(storage))),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      // İkinci çağrıda widget ağacı YERİNDE güncellenir, Setup state'i (zaten
      // Yapay Zeka ekranında) korunur — kart yalnızca ana sayfadaysa aranır.
      if (find
          .byKey(const ValueKey('mod-karti-yapay-zeka'))
          .evaluate()
          .isNotEmpty) {
        await acYapayZeka(tester);
      }
      for (var i = 0;
          i < 50 && tester.any(find.text('KAYITLAR KONTROL EDİLİYOR…'));
          i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(find.text('DEVAM EDEN OYUN'), findsOneWidget);
      // PUAN SATIRI (6 Eylül 2026): avatarların altında, her puan kendi
      // avatarının hizasında (hiza iddiası `score_line_test`te; burada
      // satırın YERİ). İnsan pas geçti (0), YZ oynadı.
      final puan = find.descendant(
          of: find.byKey(kDevamEdenSolKey),
          matching: find.byType(AvatarScoreRow));
      expect(puan, findsOneWidget, reason: 'puan satırı avatarların altında');
      expect(
          find.descendant(of: puan, matching: find.text('0')), findsOneWidget);
      // Ölçülen şey avatar dizisi DEĞİL, onu barındıran sol ALANIN eni:
      // `Expanded` düzeninde sağdakinden artakalan alan bu.
      //
      // ⚠ Bulucu 2 Eylül 2026'da anahtara çevrildi. Öncesi
      // `find.ancestor(of: PlayerAvatarRow, matching: Column).first`di ve
      // sol taraf "avatar + Sıra: X" olduğu sürece doğru sütunu buluyordu;
      // o alt satır KALKINCA sol taraf tek bir `PlayerAvatarRow`a indi
      // (kendi eni sabit 36 px) ve bulucu DIŞ sütuna sıçrayıp kartın
      // tamamını ölçmeye başlardı — test düşmez, SESSİZCE anlamsızlaşırdı.
      final isim = tester.getRect(find.byKey(kDevamEdenSolKey));
      // Sıkışmanın GERÇEK kurbanı: avatar şeridi sol alana SIĞIYOR mu.
      // Oran iddiası (aşağıda) soyut; bu somut — daralma bir şeyi
      // taşırıyorsa hata BURADA görünür.
      // ⚠ Bulucu `byType` DEĞİL, anahtarlı sol alanın ALTINDA aranıyor:
      // aynı ekranda ("Son Oynadıklarım" vb.) ikinci bir `PlayerAvatarRow`
      // belirirse `byType` "Found N widgets" ile patlar ya da yanlış olanı
      // ölçer. Bu daldaki sessiz-bulucu dersinin aynısı.
      final avatar = tester.getRect(find.descendant(
          of: find.byKey(kDevamEdenSolKey),
          matching: find.byType(PlayerAvatarRow)));
      final durum = tester.getRect(find.textContaining('SIRA SENDE'));
      final sure = tester.getRect(find.textContaining('SONRA'));
      final puanRect = tester.getRect(puan);
      expect(puanRect.top, greaterThanOrEqualTo(avatar.bottom),
          reason: 'puan satırı avatar şeridinin ALTINDA olmalı');
      expect(sure.top, greaterThanOrEqualTo(puanRect.bottom),
          reason: 'kalan süre puan satırının ALTINDA olmalı');
      return (
        isim.width,
        avatar.width,
        // durum oyuncu satırıyla DİKEYDE örtüşüyor mu (aynı satır mı)
        durum.top < isim.bottom && durum.bottom > isim.top,
        sure.top >= durum.bottom, // süre durumun ALTINDA mı
      );
    }

    final (enNormal, avatarNormal, satirdaNormal, altaNormal) = await olc(1.0);
    final (enTavan, avatarTavan, satirdaTavan, altaTavan) =
        await olc(kMaxTextScale);

    // Düzen ölçekten BAĞIMSIZ — iki ölçekte de aynı şekil (bu, kalkan
    // `buyukOlcek` dalının negatif eşi: dal geri gelirse biri düşer).
    expect(satirdaNormal, isTrue, reason: 'ölçek 1,0da durum satırda olmalı');
    expect(satirdaTavan, isTrue,
        reason: 'ölçek ${kMaxTextScale}te de durum satırda KALMALI');
    expect(altaNormal, isTrue, reason: 'süre satırı altta olmalı');
    expect(altaTavan, isTrue, reason: 'süre satırı tavanda da altta olmalı');

    // ── Sıkışma ────────────────────────────────────────────────────────
    // ÖNCE SOMUT OLAN: avatar şeridi sol alana sığmalı. Daralmanın
    // ölçülebilir bir ZARARI varsa burada görünür — oran iddiası (aşağıda)
    // bunun yalnızca VEKİLİ.
    expect(avatarNormal, lessThanOrEqualTo(enNormal),
        reason: 'avatar şeridi (${avatarNormal.toStringAsFixed(1)} px) sol '
            'alana (${enNormal.toStringAsFixed(1)} px) sığmalı');
    expect(avatarTavan, lessThanOrEqualTo(enTavan),
        reason: 'ölçek tavanında avatar şeridi '
            '(${avatarTavan.toStringAsFixed(1)} px) sol alana '
            '(${enTavan.toStringAsFixed(1)} px) sığmalı');

    // Oran iddiası: mutlak px'e DEĞİL orana bağlı, çünkü px font
    // metriklerinden türüyor ve ortama göre oynuyor (bu depoda bir kez CI'ı
    // düşürdü).
    //
    // ⚠ EŞİK 0,75 → 0,70 (2 Eylül 2026) ve bu bir "testi susturma" DEĞİL,
    // ölçülmüş bir yeniden ayar. Üç gerçek:
    //
    // 1. **0,75 tasarlanmış bir sınır değildi, bir CIRCIR'dı** — o günkü
    //    ölçüm 0,765'ti ve eşik onun hemen altına kondu. Ölçüldü ki eşik
    //    HERHANGİ bir punto artışını bloke ediyor: 15 px → 0,710 (gerçek),
    //    14 px → 0,739 (türetildi). Yani kullanıcı "fontu biraz büyüt"
    //    dediği anda bu iddia hangi puntoda olursa olsun düşüyordu.
    // 2. **Sol sütunda artık METİN YOK.** Daralmanın kurbanı "Sıra: X"
    //    satırıydı; 2 Eylül'de kaldırıldı. Geriye kalan `PlayerAvatarRow`
    //    SABİT genişlikte (20 px avatar, 4 px bindirme) ve ölçekle
    //    BÜYÜMÜYOR — yukarıdaki iki somut iddia tam da bunu kilitliyor.
    // 3. **Daralmanın kaynağı meşru:** durum etiketi ölçekle büyüyor ve
    //    `Expanded` olmayan taraftan yer alıyor. Durdurmanın tek yolu ekran
    //    başına ölçek kısıtı olurdu — `mobile/CLAUDE.md` kural 1 bunu
    //    YASAKLIYOR (tavan TEK yerde).
    //
    // Yani 0,70 "ne kadar kötüye izin veriyoruz" değil, "beklenmedik bir
    // ikinci daralma kaynağı belirirse haber ver" eşiği. ÖLÇÜLEN: 130,2 →
    // 92,5 px = 0,710.
    expect(enTavan / enNormal, greaterThanOrEqualTo(0.70),
        reason: 'isim alanı ${enNormal.toStringAsFixed(1)} → '
            '${enTavan.toStringAsFixed(1)} px, yani beklenenden çok daraldı');

    await tester.runAsync(() => storage.close());
  });
}

// ── Tanıtım kapısı (Onboarding Faz 4, 7 Eylül 2026) ────────────────────────
// Web `Setup.onStart(..., showTutorial)` paritesi: tertemiz bir depoda ilk
// "OYUNU BAŞLAT" tanıtım EKRANINI açar (GameScreen'i değil); bitirmek ve
// atlamak gerçek oyunu başlatır; işaret tanıtım AÇILIRKEN konur. Depo yoksa
// (bu dosyanın öteki testleri) kapı KAPALI — o testler değişmedi.
// ⚠ `testWidgets` İÇİNDE `tester.runAsync` ile açılır — sqflite'ın gerçek
// I/O'su sahte zaman bölgesinde çözülmez (mobile/CLAUDE.md etki analizi
// taraması: "await newRepo( testWidgets içinde çıkarsa runAsync").
// Yol `inMemoryDatabasePath` DEĞİL, test başına geçici dosya: ffi fabrikası
// aynı yolu tek örnek (singleInstance) olarak açıyor, bir testin kapatmadan
// bıraktığı kayıt bir sonrakinde "DEVAM EDEN OYUN" olarak çıkıyordu (test
// sırasına bağlı sessiz kaçak).
Future<AppStorage> openStorageWith(Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final dir = Directory.systemTemp.createTempSync('kelimeki-tanitim-');
  return AppStorage.open(
    factory: databaseFactoryFfi,
    path: '${dir.path}/test.db',
    prefs: await SharedPreferences.getInstance(),
  );
}

/// Depolama zinciri (loadSave/drain, kayıt oturumu) GERÇEK async —
/// `pumpAndSettle` çözmez; runAsync köprüsünden bekleyip yeniden çiz
/// (bu dosyanın "devam eden oyun" testiyle aynı desen).
Future<void> gorunmesiniBekle(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 100 && !tester.any(f); i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
  expect(f, findsOneWidget);
}

Future<void> formuBekle(WidgetTester tester) =>
    gorunmesiniBekle(tester, find.text('OYUNU BAŞLAT'));

void tanitimKapisiTestleri() {
  group('tanıtım kapısı', () {
    testWidgets(
        'tertemiz depoda misafir: OYUNU BAŞLAT → tanıtım; ATLA → '
        'gerçek oyun; bayrak AÇILIRKEN yazıldı', (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      final storage = (await tester.runAsync(() => openStorageWith({})))!;
      await pumpSetup(tester, services(storage: Future.value(storage)));
      await formuBekle(tester);

      // İlk oyun → zorluk varsayılanı Kolay (ROADMAP #41 karar 7).
      expect(tester.widget<Text>(find.text('KOLAY')).style?.color,
          isNot(tester.widget<Text>(find.text('NORMAL')).style?.color),
          reason: 'ilk oyunda Kolay seçili görünmeli');
      await tester.tap(find.text('OYUNU BAŞLAT'));
      // Misafir giriş uyarısı YOK (1 Ekim 2026, ROADMAP #41 karar 4) —
      // tanıtım doğrudan açılır; `pumpAndSettle` KULLANILAMAZ (tanıtımın
      // nabız animasyonu hiç durmaz, aşağıdaki nota bkz.).
      await tester.pump();
      await gorunmesiniBekle(tester, find.byType(TutorialGame));

      expect(find.byType(GameScreen), findsNothing);
      expect(find.text('TANITIM · 1/4'), findsOneWidget);
      expect(storage.flags.seenTutorial, isTrue,
          reason: '"bir kere" — işaret tanıtım açılırken konur');
      final t = tester.widget<TutorialGame>(find.byType(TutorialGame));
      expect(t.playerName, guestPlayerName);

      // Rota geçişi bitmeden "ATLA →" hit-test'e girmiyor (sayfa hâlâ
      // kayıyor); `pumpAndSettle` KULLANILAMAZ — raf/tahta vurgusunun nabız
      // animasyonu sonsuz tekrar ediyor, asla "settle" olmaz.
      await tester.pump(const Duration(milliseconds: 400));
      // Açılış penceresi YOK (1 Ekim 2026, ROADMAP #41 karar 5) —
      // "ATLA →" doğrudan erişilebilir. Sıradaki oyun Setup'taki seçim.
      expect(find.text('Kelimeki Tanıtım Turu'), findsNothing);
      expect(t.next, (aiLevel: AiLevel.kolay, playerCount: 2));
      await tester.tap(find.text('ATLA →'));
      await gorunmesiniBekle(tester, find.byType(GameScreen));
      // Pop geçişi + rotanın kaldırıldığı sonraki kare.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.byType(TutorialGame), findsNothing);
      final screen = tester.widget<GameScreen>(find.byType(GameScreen));
      expect(screen.controller.state.players[1].isAI, isTrue);
      // Tanıtım "gördü" bayrağını yazdıktan SONRA kurulan oyun yine Kolay —
      // seviye OYUNU BAŞLAT anında sabitlenir (web `onStart` ile aynı).
      expect(screen.controller.state.aiLevel, AiLevel.kolay);
      await tester.runAsync(() => storage.close());
    });

    // 1 Ekim 2026, kullanıcı: *"Misafir her zaman kolay olsun bence. İlk
    // oyun şart değil."* — tanıtımı görmüş (oynamış) misafir de Kolay ile
    // başlar; girişli oynamış kullanıcı Normal (negatif eş aşağıda).
    testWidgets('oynamış MİSAFİR yine Kolay; oynamış GİRİŞLİ Normal',
        (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      final storage = (await tester
          .runAsync(() => openStorageWith({'seen_tutorial': true})))!;
      await pumpSetup(tester, services(storage: Future.value(storage)));
      await formuBekle(tester);
      await tester.tap(find.text('OYUNU BAŞLAT'));
      await gorunmesiniBekle(tester, find.byType(GameScreen));
      final screen = tester.widget<GameScreen>(find.byType(GameScreen));
      expect(screen.controller.state.aiLevel, AiLevel.kolay);
      await tester.runAsync(() => storage.close());
    });

    testWidgets('tanıtımı görmüş depoda doğrudan GameScreen', (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      final storage = (await tester
          .runAsync(() => openStorageWith({'seen_tutorial': true})))!;
      await pumpSetup(tester, services(storage: Future.value(storage)));
      await formuBekle(tester);
      await tester.tap(find.text('OYUNU BAŞLAT'));
      await gorunmesiniBekle(tester, find.byType(GameScreen));
      expect(find.byType(TutorialGame), findsNothing);
      await tester.runAsync(() => storage.close());
    });

    testWidgets(
        'girişli — hesap tanıtımdan ESKİ: tertemiz depoda bile '
        'tanıtım açılmaz (kapının asıl işi)', (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      final storage = (await tester.runAsync(() => openStorageWith({})))!;
      // `fakeUser` 2026-01-01'de açılmış — TUTORIAL_LAUNCH_AT'ten eski.
      await pumpSetup(
          tester,
          services(
              storage: Future.value(storage),
              auth: AuthService.fake(user: fakeUser('me'))));
      await formuBekle(tester);
      await tester.tap(find.text('OYUNU BAŞLAT'));
      await gorunmesiniBekle(tester, find.byType(GameScreen));
      expect(find.byType(TutorialGame), findsNothing);
      // 2 Ekim 2026 — kural DEĞİŞTİ: gerçek oyun başlayınca cihaz bayrağı
      // konur. Eskiden `isFalse`tı ve tam bu açığı kilitliyordu: aynı cihaz
      // çıkış yapınca misafir olarak tanıtıma düşüyordu (1.1.2'de ölçüldü,
      // `docs/decisions/onboarding.md`). Yazım `unawaited` — köprüden bekle.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      expect(storage.flags.seenTutorial, isTrue,
          reason: 'bu cihazda oynandı — çıkış yapınca tanıtım AÇILMAMALI');
      // Negatif eş: oynamış (ilk oyun değil) GİRİŞLİ kullanıcı Normal
      // (alan yazılmaz) — misafirdeki "her zaman Kolay" ona sızmamalı.
      expect(
          tester
              .widget<GameScreen>(find.byType(GameScreen))
              .controller
              .state
              .aiLevel,
          isNull);
      await tester.runAsync(() => storage.close());
    });

    testWidgets('girişli — hesap tanıtımdan YENİ: tanıtım açılır, hesap adıyla',
        (tester) async {
      await setPhoneViewSize(tester, const Size(420, 900));
      final storage = (await tester.runAsync(() => openStorageWith({})))!;
      final user = User(
        id: 'yeni',
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-09-08T09:00:00.000Z',
        email: 'yeni@ornek.com',
      );
      await pumpSetup(
          tester,
          services(
              storage: Future.value(storage),
              auth: AuthService.fake(
                  user: user,
                  profile: const KProfile(id: 'yeni', displayName: 'Yeni'))));
      await formuBekle(tester);
      await tester.tap(find.text('OYUNU BAŞLAT'));
      await gorunmesiniBekle(tester, find.byType(TutorialGame));
      final t = tester.widget<TutorialGame>(find.byType(TutorialGame));
      expect(t.playerName, 'Yeni');
      await tester.runAsync(() => storage.close());
    });
  });

  // Teşhis satırı — mağaza karesi için kapatılabilir oldu (11 Eylül 2026).
  // ⚠ Bu bayrağın ters yönü (varsayılan AÇIK) ayrı bir testle zaten kilitli:
  // *"teşhis satırı DERLEME kimliğini gösterir"*. İkisi birlikte, bayrağın
  // yanlışlıkla varsayılan olarak kapanmasını da yakalar — o satır bir
  // düzeltmenin cihaza gerçekten indiğini kanıtlayan tek yer
  // (bkz. mobile/CLAUDE.md → "Derleme kimliği").
  group('teşhis satırı', () {
    testWidgets('showDiagnostics: false ile çizilmez (mağaza karesi)',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: kelimekiTheme(),
        navigatorObservers: [kRouteObserver],
        home: SetupScreen(services: services(), showDiagnostics: false),
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('Derleme '), findsNothing);
      // Üstündeki telif satırı DURUYOR — kapatılan yalnızca teşhis.
      expect(find.text('© Kelimeki'), findsOneWidget);
    });
  });
}
