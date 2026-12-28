// Yarım kalan oyun hatırlatması — saf kurallar + akış (1 Ekim 2026).
// Platform ucu sahte; adların Kotlin/Swift paritesi ayrı dosyada
// (`unfinished_reminder_parity_test.dart`).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/push_repo.dart';
import 'package:kelimeki/src/data/unfinished_game_reminder.dart';
import 'package:kelimeki/src/storage/app_storage.dart';
import 'package:kelimeki/src/storage/flags_store.dart';
import 'package:kelimeki/src/game/game_controller.dart';
import 'package:kelimeki/src/ui/game/game_screen.dart';
import 'package:kelimeki/src/ui/push/push_permission_flow.dart';
import 'package:kelimeki/src/ui/theme.dart';
import 'package:kelimeki/src/util/unfinished_reminder.dart';
import 'package:kelimeki_core/kelimeki_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeZamanlayici implements HatirlatmaZamanlayici {
  final kurulanlar = <DateTime>[];
  int iptalSayisi = 0;
  String? baslik;
  String? govde;

  @override
  Future<void> kur(DateTime zaman, String baslik, String govde) async {
    kurulanlar.add(zaman);
    bekliyor = true;
    teslim = false;
    this.baslik = baslik;
    this.govde = govde;
  }

  @override
  Future<void> iptal() async {
    iptalSayisi += 1;
    // Gerçek uç gibi: iptal hem bekleyeni hem "gösterildi" kanıtını siler.
    bekliyor = false;
    teslim = false;
  }

  /// Platformun bildiği — gerçek uçta iOS/Android sorgusu. `null` dönsün
  /// istenirse [durumBilinmiyor].
  bool bekliyor = false;
  bool teslim = false;
  bool durumBilinmiyor = false;

  @override
  Future<HatirlatmaDurumu?> durum() async => durumBilinmiyor
      ? null
      : HatirlatmaDurumu(bekliyor: bekliyor, teslim: teslim);

  int ayarAcmaSayisi = 0;
  bool ayarAcilabilir = true;

  @override
  Future<bool> bildirimAyarlariniAc() async {
    ayarAcmaSayisi += 1;
    return ayarAcilabilir;
  }
}

class _FakeMessaging implements PushMessaging {
  PushPermission izin;
  _FakeMessaging(this.izin);

  @override
  Future<PushPermission> permission() async => izin;
  @override
  Future<PushPermission> requestPermission() async => izin;
  @override
  Future<String?> token() async => null;
  @override
  Stream<String> onTokenRefresh() => const Stream.empty();
}

class _VerenMessaging extends _FakeMessaging {
  _VerenMessaging() : super(PushPermission.notDetermined);
  @override
  Future<PushPermission> requestPermission() async => PushPermission.granted;
}

GameState _oyun({
  String startedAt = '2026-10-01T10:00:00.000Z',
  int turnCount = 4,
  bool bitti = false,
  GamePhase phase = GamePhase.play,
}) =>
    createInitialState().copyWith(
      phase: phase,
      startedAt: startedAt,
      turnCount: turnCount,
      isGameOver: bitti,
    );

void main() {
  group('yarimOyunHatirlatmaZamani', () {
    test('sabah ayrılan → ertesi gün 19:00 (aynı akşam 12 saatten yakın)', () {
      expect(yarimOyunHatirlatmaZamani(DateTime(2026, 10, 1, 10)),
          DateTime(2026, 10, 2, 19));
    });

    test('akşam ayrılan → ertesi gün 19:00', () {
      expect(yarimOyunHatirlatmaZamani(DateTime(2026, 10, 1, 20, 30)),
          DateTime(2026, 10, 2, 19));
    });

    test('gece yarısından sonra ayrılan → AYNI gün 19:00', () {
      expect(yarimOyunHatirlatmaZamani(DateTime(2026, 10, 2, 3)),
          DateTime(2026, 10, 2, 19));
    });

    test('tam 07:00 → aynı gün 19:00 (12 saat sınırı dahil)', () {
      expect(yarimOyunHatirlatmaZamani(DateTime(2026, 10, 2, 7)),
          DateTime(2026, 10, 2, 19));
    });

    test('ay ve yıl taşması', () {
      expect(yarimOyunHatirlatmaZamani(DateTime(2026, 12, 31, 21)),
          DateTime(2027, 1, 1, 19));
    });

    test('her zaman en az 12 saat sonra', () {
      for (var saat = 0; saat < 24; saat++) {
        final ayrilis = DateTime(2026, 10, 1, saat, 17);
        final z = yarimOyunHatirlatmaZamani(ayrilis);
        expect(z.difference(ayrilis) >= kYarimOyunEnKisaBekleme, isTrue,
            reason: '$ayrilis → $z');
        expect(z.hour, kYarimOyunHatirlatmaSaati);
      }
    });
  });

  group('yarimOyunHatirlatmasiKurulmali', () {
    bool karar({
      bool oyunSuruyor = true,
      int turSayisi = 4,
      String oyun = 'a',
      String? hatirlatilan,
      bool izinVar = true,
    }) =>
        yarimOyunHatirlatmasiKurulmali(
          oyunSuruyor: oyunSuruyor,
          turSayisi: turSayisi,
          oyunKimligi: oyun,
          hatirlatilanOyun: hatirlatilan,
          izinVar: izinVar,
        );

    test('yarım oyun + izin → kur', () => expect(karar(), isTrue));
    test('bitmiş oyun → kurma',
        () => expect(karar(oyunSuruyor: false), isFalse));
    test('hiç oynanmamış (turnCount < 2) → kurma',
        () => expect(karar(turSayisi: 1), isFalse));
    test('kimliksiz state → kurma', () => expect(karar(oyun: ''), isFalse));
    test('AYNI oyun zaten hatırlatıldı → kurma',
        () => expect(karar(hatirlatilan: 'a'), isFalse));
    test('başka bir oyun hatırlatılmıştı → kur',
        () => expect(karar(hatirlatilan: 'b'), isTrue));
    test('izin yok → kurma', () => expect(karar(izinVar: false), isFalse));
  });

  group('YarimOyunHatirlatici', () {
    late AppStorage storage;
    late _FakeZamanlayici zamanlayici;
    late _FakeMessaging messaging;
    late DateTime simdi;
    late YarimOyunHatirlatici h;
    final olaylar = <String>[];

    setUp(() async {
      sqfliteFfiInit();
      SharedPreferences.setMockInitialValues({});
      storage = await AppStorage.open(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
        prefs: await SharedPreferences.getInstance(),
      );
      zamanlayici = _FakeZamanlayici();
      messaging = _FakeMessaging(PushPermission.granted);
      simdi = DateTime(2026, 10, 1, 10);
      h = YarimOyunHatirlatici(
        storage: Future.value(storage),
        zamanlayici: zamanlayici,
        messaging: messaging,
        saat: () => simdi,
        olay: (e, {card}) => olaylar.add(e),
      );
      olaylar.clear();
    });

    test('ayrılınca ertesi gün 19:00 kurulur, metin tek kaynaktan', () async {
      await h.oyundanAyrildi(_oyun());
      expect(zamanlayici.kurulanlar, [DateTime(2026, 10, 2, 19)]);
      expect(zamanlayici.baslik, kYarimOyunBaslik);
      expect(zamanlayici.govde, kYarimOyunGovde);
      expect(storage.flags.yarimOyunKurulanOyun, _oyun().startedAt);
    });

    test('izin yoksa hiçbir şey kurulmaz', () async {
      messaging.izin = PushPermission.denied;
      await h.oyundanAyrildi(_oyun());
      expect(zamanlayici.kurulanlar, isEmpty);
      expect(storage.flags.yarimOyunKurulanOyun, isNull);
    });

    group('ölçüm — reminder_events (11 Ekim 2026)', () {
      test('kurulunca `set` yazılır', () async {
        await h.oyundanAyrildi(_oyun());
        expect(olaylar, ['set']);
      });

      test(
          'uygun ayrılış ama izin YOK → `skip_no_permission` (yeni gelenin '
          'asıl yolu)', () async {
        messaging.izin = PushPermission.notDetermined;
        await h.oyundanAyrildi(_oyun());
        expect(olaylar, ['skip_no_permission']);
        expect(zamanlayici.kurulanlar, isEmpty);
      });

      test('uygun OLMAYAN ayrılış (1 tur) izinsiz bile olsa SAYILMAZ',
          () async {
        messaging.izin = PushPermission.notDetermined;
        await h.oyundanAyrildi(_oyun(turnCount: 1));
        expect(olaylar, isEmpty);
      });

      test('bitmiş oyun SAYILMAZ', () async {
        messaging.izin = PushPermission.notDetermined;
        await h.oyundanAyrildi(_oyun(bitti: true));
        expect(olaylar, isEmpty);
      });

      test('aynı oyun zaten hatırlatılmışsa SAYILMAZ', () async {
        await storage.flags.yarimOyunHatirlatildi(_oyun().startedAt);
        await h.oyundanAyrildi(_oyun());
        expect(olaylar, isEmpty);
      });
    });

    test('Firebase yoksa (messaging null) hiçbir şey kurulmaz', () async {
      final hh = YarimOyunHatirlatici(
        storage: Future.value(storage),
        zamanlayici: zamanlayici,
        messaging: null,
        saat: () => simdi,
      );
      await hh.oyundanAyrildi(_oyun());
      expect(zamanlayici.kurulanlar, isEmpty);
    });

    test('erken dönüş: iptal edilir, oyun HATIRLATILMIŞ sayılmaz', () async {
      await h.oyundanAyrildi(_oyun());
      simdi = DateTime(2026, 10, 1, 22); // 19:00'dan (ertesi gün) önce döndü
      await h.uygulamaAcildi();
      expect(zamanlayici.iptalSayisi, 1);
      expect(storage.flags.yarimOyunKurulanOyun, isNull);
      expect(storage.flags.yarimOyunHatirlatilan, isNull);
      // Aynı oyundan yeniden ayrılınca YİNE kurulabilir.
      await h.oyundanAyrildi(_oyun());
      expect(zamanlayici.kurulanlar, hasLength(2));
    });

    test('bildirimden sonra dönüş: aynı oyun bir daha hatırlatılmaz', () async {
      await h.oyundanAyrildi(_oyun());
      simdi = DateTime(2026, 10, 2, 19, 30);
      zamanlayici
        ..bekliyor = false
        ..teslim = true; // platform: bildirim GÖSTERİLDİ
      await h.uygulamaAcildi();
      expect(storage.flags.yarimOyunHatirlatilan, _oyun().startedAt);
      await h.oyundanAyrildi(_oyun());
      expect(zamanlayici.kurulanlar, hasLength(1),
          reason: 'aynı yarım oyun için ikinci hatırlatma YOK');
      // Başka bir oyun ise yine hatırlatılır.
      await h.oyundanAyrildi(_oyun(startedAt: '2026-10-02T20:00:00.000Z'));
      expect(zamanlayici.kurulanlar, hasLength(2));
    });

    // 12 Ekim 2026 regresyonu: kullanıcı aynı oyunla dört kez denedi, hiç
    // bildirim görmedi. Eski kural "saat geçtiyse gösterildi" diyordu ve
    // ilk açılışta oyunu kalıcı olarak kilitliyordu.
    test('saat GEÇTİ ama platform göstermedi: oyun kilitlenmez, yine kurulur',
        () async {
      await h.oyundanAyrildi(_oyun());
      simdi = DateTime(2026, 10, 2, 19, 30);
      zamanlayici
        ..bekliyor = false
        ..teslim = false;
      await h.uygulamaAcildi();
      expect(storage.flags.yarimOyunHatirlatilan, isNull);
      await h.oyundanAyrildi(_oyun());
      expect(zamanlayici.kurulanlar, hasLength(2));
    });

    test('platform durumu bilinmiyorsa (web) teslim SAYILMAZ', () async {
      await h.oyundanAyrildi(_oyun());
      simdi = DateTime(2026, 10, 2, 19, 30);
      zamanlayici.durumBilinmiyor = true;
      await h.uygulamaAcildi();
      expect(storage.flags.yarimOyunHatirlatilan, isNull);
    });

    test('teşhis: bekliyorsa zaman, platformda yoksa KURULAMADI', () async {
      expect(await h.teshis(), isNull, reason: 'kurulmuş bir şey yok');
      await h.oyundanAyrildi(_oyun());
      expect(await h.teshis(), 'hatırlatma 02.10 19:00');
      zamanlayici.bekliyor = false; // Dart kurdu sanıyor, platformda yok
      expect(await h.teshis(), 'hatırlatma KURULAMADI');
      zamanlayici.durumBilinmiyor = true;
      expect(await h.teshis(), isNull);
    });

    test('oyun bitince bekleyen hatırlatma iptal edilir', () async {
      await h.oyundanAyrildi(_oyun());
      await h.oyunBitti();
      expect(zamanlayici.iptalSayisi, 1);
      expect(storage.flags.yarimOyunKurulanOyun, isNull);
    });

    test('bekleyen yokken açılış/bitiş platforma DOKUNMAZ', () async {
      await h.uygulamaAcildi();
      await h.oyunBitti();
      expect(zamanlayici.iptalSayisi, 0);
    });

    test('ayarlardan dönüş: izin açıldıysa hatırlatma DÖNÜŞTE kurulur',
        () async {
      messaging.izin = PushPermission.permanentlyDenied;
      await h.ayarlaraGonder(_oyun());
      expect(zamanlayici.ayarAcmaSayisi, 1);
      expect(zamanlayici.kurulanlar, isEmpty);
      // Kullanıcı ayarlardan bildirimleri açıp döndü.
      messaging.izin = PushPermission.granted;
      await h.uygulamaAcildi();
      expect(zamanlayici.kurulanlar, [DateTime(2026, 10, 2, 19)]);
      expect(storage.flags.yarimOyunKurulanOyun, _oyun().startedAt);
      // Bekleyen TEK kullanımlık: sonraki dönüş kurulanı iptal eder, yeniden
      // KURMAZ (normal "erken dönüş" kuralı).
      await h.uygulamaAcildi();
      expect(zamanlayici.kurulanlar, hasLength(1));
      expect(zamanlayici.iptalSayisi, 1);
    });

    test('ayarlardan izin AÇILMADAN dönüş: hiçbir şey kurulmaz', () async {
      messaging.izin = PushPermission.permanentlyDenied;
      await h.ayarlaraGonder(_oyun());
      await h.uygulamaAcildi();
      expect(zamanlayici.kurulanlar, isEmpty);
    });

    test('ayarlar açılamadıysa dönüşte deneme yapılmaz', () async {
      zamanlayici.ayarAcilabilir = false;
      messaging.izin = PushPermission.permanentlyDenied;
      await h.ayarlaraGonder(_oyun());
      messaging.izin = PushPermission.granted;
      await h.uygulamaAcildi();
      expect(zamanlayici.kurulanlar, isEmpty);
    });

    test('bitmiş ya da hiç oynanmamış oyun kurmaz', () async {
      await h.oyundanAyrildi(_oyun(bitti: true));
      await h.oyundanAyrildi(_oyun(turnCount: 1));
      await h.oyundanAyrildi(_oyun(phase: GamePhase.setup));
      expect(zamanlayici.kurulanlar, isEmpty);
    });
  });

  group('yarimOyunKartiSec (2 Ekim 2026 — "Bildirimler kapalı" kartı)', () {
    final simdi = DateTime(2026, 10, 2, 10);
    YarimOyunKarti? sec({
      bool izinVerildi = false,
      bool sistemTekrarSoramaz = false,
      int soruldu = 0,
      DateTime? sonSorulma,
    }) =>
        yarimOyunKartiSec(
          izinVerildi: izinVerildi,
          sistemTekrarSoramaz: sistemTekrarSoramaz,
          soruldu: soruldu,
          sonSorulma: sonSorulma,
          simdi: simdi,
        );

    test('izin verilmişse kart yok', () {
      expect(sec(izinVerildi: true), isNull);
      expect(sec(izinVerildi: true, sistemTekrarSoramaz: true), isNull);
    });

    test('sistem sorabiliyorsa izin kartı, soramıyorsa AYAR kartı', () {
      expect(sec(), YarimOyunKarti.izinIste);
      expect(sec(sistemTekrarSoramaz: true), YarimOyunKarti.ayaraGonder);
    });

    test('ayar kartı da ORTAK sayaca tabi (3 kez, arada 7 gün)', () {
      expect(sec(sistemTekrarSoramaz: true, soruldu: 3), isNull);
      expect(
          sec(
              sistemTekrarSoramaz: true,
              soruldu: 1,
              sonSorulma: simdi.subtract(const Duration(days: 2))),
          isNull);
      expect(
          sec(
              sistemTekrarSoramaz: true,
              soruldu: 1,
              sonSorulma: simdi.subtract(const Duration(days: 8))),
          YarimOyunKarti.ayaraGonder);
    });
  });

  group('yarimOyunIzniAkisi — hangi kart (2 Ekim 2026)', () {
    late AppStorage storage;

    setUp(() async {
      sqfliteFfiInit();
      SharedPreferences.setMockInitialValues({});
      storage = await AppStorage.open(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
        prefs: await SharedPreferences.getInstance(),
      );
    });

    final olaylar = <String>[];

    Future<bool?> calistir(WidgetTester tester, PushPermission izin,
        {required bool ios, String? bas}) async {
      olaylar.clear();
      bool? sonuc;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              sonuc = await yarimOyunIzniAkisi(context,
                  messaging: _FakeMessaging(izin),
                  flags: storage.flags,
                  ios: ios,
                  olay: (e, {card}) => olaylar.add('$e:${card ?? '-'}'));
            },
            child: const Text('çık'),
          ),
        ),
      ));
      await tester.tap(find.text('çık'));
      await tester.pumpAndSettle();
      if (bas != null) {
        await tester.tap(find.text(bas));
        await tester.pumpAndSettle();
      }
      return sonuc;
    }

    testWidgets('Android kalıcı ret → "Bildirimler kapalı", AYARLARI AÇ true',
        (tester) async {
      final sonuc = await calistir(tester, PushPermission.permanentlyDenied,
          ios: false, bas: 'AYARLARI AÇ');
      expect(find.text(kYarimOyunAyarBaslik), findsNothing);
      expect(sonuc, isTrue);
      expect(storage.flags.pushSorulmaSayisi, 1,
          reason: 'ayar kartı da ORTAK sayaçtan yer');
    });

    testWidgets('iOS ret (denied) → ayar kartı (iOS bir daha SORMAZ)',
        (tester) async {
      await calistir(tester, PushPermission.denied, ios: true);
      expect(find.text(kYarimOyunAyarBaslik), findsOneWidget);
      expect(find.text('Oyunun yarım kaldı'), findsNothing);
    });

    testWidgets('Android denied (sistem yine sorabilir) → izin kartı',
        (tester) async {
      final sonuc = await calistir(tester, PushPermission.denied,
          ios: false, bas: 'HATIRLAT');
      expect(sonuc, isFalse);
    });

    testWidgets('ayar kartında ŞİMDİ DEĞİL → false', (tester) async {
      final sonuc = await calistir(tester, PushPermission.permanentlyDenied,
          ios: false, bas: 'ŞİMDİ DEĞİL');
      expect(sonuc, isFalse);
    });

    testWidgets('ölçüm: izin kartı → HATIRLAT → sistem izni verildi',
        (tester) async {
      await calistir(tester, PushPermission.notDetermined,
          ios: true, bas: 'HATIRLAT');
      // Sahte `requestPermission` mevcut izni döndürür → notDetermined = ret.
      expect(olaylar, ['card_shown:izin', 'card_accept:izin', 'os_denied:-']);
    });

    testWidgets('ölçüm: sistem diyaloğu izin verirse os_granted',
        (tester) async {
      olaylar.clear();
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => yarimOyunIzniAkisi(context,
                messaging: _VerenMessaging(),
                flags: storage.flags,
                ios: true,
                olay: (e, {card}) => olaylar.add('$e:${card ?? '-'}')),
            child: const Text('çık'),
          ),
        ),
      ));
      await tester.tap(find.text('çık'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('HATIRLAT'));
      await tester.pumpAndSettle();
      expect(olaylar, ['card_shown:izin', 'card_accept:izin', 'os_granted:-']);
    });

    testWidgets(
        'ölçüm: izin kartında ŞİMDİ DEĞİL → card_decline, sistem '
        'diyaloğu HİÇ açılmaz', (tester) async {
      await calistir(tester, PushPermission.notDetermined,
          ios: true, bas: 'ŞİMDİ DEĞİL');
      expect(olaylar, ['card_shown:izin', 'card_decline:izin']);
    });

    testWidgets('ölçüm: ayar kartı → AYARLARI AÇ → card_accept:ayar',
        (tester) async {
      await calistir(tester, PushPermission.permanentlyDenied,
          ios: false, bas: 'AYARLARI AÇ');
      expect(olaylar, ['card_shown:ayar', 'card_accept:ayar']);
    });

    testWidgets('ölçüm: ayar kartı → ŞİMDİ DEĞİL → card_decline:ayar',
        (tester) async {
      await calistir(tester, PushPermission.permanentlyDenied,
          ios: false, bas: 'ŞİMDİ DEĞİL');
      expect(olaylar, ['card_shown:ayar', 'card_decline:ayar']);
    });

    testWidgets('ölçüm: kart ÇIKMAYINCA (izin zaten var) hiçbir olay yok',
        (tester) async {
      await calistir(tester, PushPermission.granted, ios: true);
      expect(olaylar, isEmpty);
    });
  });

  group('oyunSonuIzniAkisi — ilk biten oyun (#46)', () {
    final olaylar = <String>[];
    late FlagsStore flags;

    setUp(() async {
      olaylar.clear();
      SharedPreferences.setMockInitialValues({});
      flags = FlagsStore(await SharedPreferences.getInstance());
    });

    Future<bool?> calistir(WidgetTester tester, PushMessaging m,
        {bool ios = false, String? dokun}) async {
      bool? sonuc;
      await tester.pumpWidget(MaterialApp(
        theme: kelimekiTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              sonuc = await oyunSonuIzniAkisi(context,
                  messaging: m,
                  flags: flags,
                  ios: ios,
                  olay: (e, {card}) => olaylar.add('$e:${card ?? '-'}'));
            },
            child: const Text('git'),
          ),
        ),
      ));
      await tester.tap(find.text('git'));
      await tester.pumpAndSettle();
      if (dokun != null) {
        await tester.tap(find.text(dokun));
        await tester.pumpAndSettle();
      }
      return sonuc;
    }

    testWidgets('Android (denied = hiç sorulmamış): kart çıkar, izin istenir',
        (tester) async {
      final m = _VerenMessaging()..izin = PushPermission.denied;
      expect(await calistir(tester, m, dokun: 'BİLDİRİMLERİ AÇ'), isTrue);
      expect(olaylar, ['card_shown:son', 'card_accept:son', 'os_granted:son']);
      expect(flags.pushSorulmaSayisi, 1);
    });

    testWidgets('ŞİMDİ DEĞİL sistem diyaloğunu açmaz', (tester) async {
      final m = _VerenMessaging();
      await calistir(tester, m, ios: true, dokun: 'ŞİMDİ DEĞİL');
      expect(olaylar, ['card_shown:son', 'card_decline:son']);
    });

    testWidgets('daha önce bir kart görüldüyse çıkmaz', (tester) async {
      await flags.pushSorulduIsaretle(DateTime(2026, 1, 1));
      final m = _FakeMessaging(PushPermission.notDetermined);
      expect(await calistir(tester, m), isFalse);
      expect(find.text(kOyunSonuKartMetni), findsNothing);
    });

    for (final (ad, izin, ios) in [
      ('izin açık', PushPermission.granted, false),
      ('Android kalıcı ret', PushPermission.permanentlyDenied, false),
      ('iOS ret', PushPermission.denied, true),
    ]) {
      testWidgets('$ad: kart çıkmaz, sayaç artmaz', (tester) async {
        expect(await calistir(tester, _FakeMessaging(izin), ios: ios), isFalse);
        expect(find.text(kOyunSonuKartMetni), findsNothing);
        expect(flags.pushSorulmaSayisi, 0);
      });
    }

    for (final (ad, kartli) in [('kart çıkar', true), ('kart çıkmaz', false)]) {
      testWidgets('oyun ekranı: GameOver kapanınca $ad', (tester) async {
        tester.view.physicalSize = const Size(420, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final golden = jsonDecode(
          File('../kelimeki_core/test/goldens/reducer_ai4.json')
              .readAsStringSync(),
        ) as Map<String, dynamic>;
        final bitmis = gameStateFromJson(
            (((golden['steps'] as List).last as Map)['state'] as Map)
                .cast<String, Object?>());
        final words = SetWordSource(const ['ab']);
        final c =
            GameController(words: words, autoPlayAi: false, nowIso: () => '');
        c.restore(bitmis);
        sqfliteFfiInit();
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final storage = (await tester.runAsync(() => AppStorage.open(
              factory: databaseFactoryFfi,
              path: inMemoryDatabasePath,
              prefs: prefs,
            )))!;
        if (!kartli) {
          await storage.flags.pushSorulduIsaretle(DateTime(2026, 1, 1));
        }
        await tester.pumpWidget(MaterialApp(
          theme: kelimekiTheme(),
          home: GameScreen(
              controller: c,
              words: words,
              storage: Future.value(storage),
              pushMessaging: _FakeMessaging(PushPermission.denied)),
        ));
        await tester.pumpAndSettle();
        expect(find.text(kOyunSonuKartMetni), findsNothing);
        await tester.tap(find.byTooltip('Kapat'));
        await tester.pumpAndSettle();
        expect(find.text(kOyunSonuKartMetni),
            kartli ? findsOneWidget : findsNothing);
      });
    }
  });
}
