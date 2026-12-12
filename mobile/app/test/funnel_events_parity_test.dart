// Huni v2 mobil yarısı (`data/funnel_api.dart`) — web + SQL paritesi ve
// davranış (27 Eylül 2026, `docs/decisions/funnel-v2.md` → "PR 2").
//
// Web kaynağını (`src/utils/funnelEvents.ts`) ve sunucu fonksiyonunu
// (`log_funnel_event`) OKUR — olay/platform adı ya da `mevcut` kanalı
// ayrışırsa DÜŞER (sunucu bilinmeyen olayı SESSİZCE reddediyor, yani ayrışma
// hiçbir hata basmadan satır kaybettirirdi).
//
// ⚠ Bu testler SAHTE uçla çalışır — "sunucuya gerçekten doğru satır düştü
// mü" sorusunu CEVAPLAMAZ. Cihaz kontrolü `mobile/TESTING.md`'de.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/device_stamp.dart';
import 'package:kelimeki/src/data/funnel_api.dart';
import 'package:kelimeki/src/storage/flags_store.dart';
import 'package:kelimeki_core/kelimeki_core.dart' show HistoryEntry;
import 'package:shared_preferences/shared_preferences.dart';

import 'support/web_source.dart';

List<String> _tsArray(String src, String name) {
  final m = RegExp('export const $name = \\[([^\\]]*)\\]').firstMatch(src);
  expect(m, isNotNull, reason: '$name web kaynağında bulunamadı');
  return [
    for (final x in RegExp("'([a-z0-9_]+)'").allMatches(m!.group(1)!))
      x.group(1)!
  ];
}

List<String> _sqlArray(String sql, String name) {
  final m = RegExp('$name constant text\\[\\] := array\\[([^\\]]*)\\]')
      .firstMatch(sql);
  expect(m, isNotNull, reason: '$name SQL\'de bulunamadı');
  return [
    for (final x in RegExp("'([a-z0-9_]+)'").allMatches(m!.group(1)!))
      x.group(1)!
  ];
}

class _FakeGateway implements FunnelGateway {
  final calls = <Map<String, Object?>>[];
  Object? failWith;

  @override
  Future<void> logFunnelEvent({
    required String anonId,
    required String platform,
    required String event,
    String? channel,
    String? appVersion,
  }) async {
    if (failWith != null) throw failWith!;
    calls.add({
      'anon_id': anonId,
      'platform': platform,
      'event': event,
      'channel': channel,
      'app_version': appVersion,
    });
  }
}

Future<FlagsStore> _flags([Map<String, Object> init = const {}]) async {
  SharedPreferences.setMockInitialValues(init);
  return FlagsStore(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('web + SQL paritesi', () {
    final web = readRepoFile('src/utils/funnelEvents.ts');
    // `log_funnel_event`i TANIMLAYAN EN YENİ migration (11 Aralık 2026'ya
    // kadar ilk dosyaya sabitti; `move_5` migration'ıyla bayatlayacaktı).
    // Web kapısı (`verify-funnel-events`) aynı seçimi yapıyor.
    final sql = () {
      final dir = Directory('${repoRoot.path}/supabase/migrations');
      final adlar = dir
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .where((n) => n.endsWith('.sql'))
          .toList()
        ..sort();
      final tanimlayan = adlar
          .where((n) => readRepoFile('supabase/migrations/$n')
              .contains('create or replace function public.log_funnel_event'))
          .toList();
      // `group` gövdesi test DIŞI: `expect` burada OutsideTestException atar.
      if (tanimlayan.isEmpty) {
        throw StateError('log_funnel_event tanımlayan migration bulunamadı');
      }
      return readRepoFile('supabase/migrations/${tanimlayan.last}');
    }();

    test('olay adları web ve SQL ile BİREBİR (sıra dahil)', () {
      expect(kFunnelEvents, _tsArray(web, 'FUNNEL_EVENTS'));
      expect(kFunnelEvents, _sqlArray(sql, 'v_events'));
    });

    test('platformlar web ve SQL ile birebir', () {
      expect(kFunnelPlatforms, _tsArray(web, 'FUNNEL_PLATFORMS'));
      expect(kFunnelPlatforms, _sqlArray(sql, 'v_platforms'));
    });

    test('"mevcut" kanalı ve üye olayları bayrağı web ile aynı', () {
      expect(
          web, contains("FUNNEL_EXISTING_CHANNEL = '$kFunnelExistingChannel'"));
      expect(
          web,
          contains(
              'FUNNEL_MEMBER_EVENTS_ENABLED: boolean = $kFunnelMemberEventsEnabled'));
    });

    test('move_5 eşiği web ile aynı', () {
      expect(web, contains('FUNNEL_MOVE5_THRESHOLD = $kFunnelMove5Threshold'));
    });

    test('İstanbul günü: 00:30 İstanbul (21:30 UTC) YENİ güne sayılır', () {
      expect(istanbulDay(DateTime.utc(2026, 9, 26, 21, 30)), '2026-09-27');
      expect(istanbulDay(DateTime.utc(2026, 9, 26, 20, 59)), '2026-09-26');
    });
  });

  group('kelime_avi (ROADMAP #54)', () {
    test('FunnelRepo.kelimeAvi: bir kez gönderir, düşerse bayrak yazmaz',
        () async {
      final flags = await _flags();
      final g = _FakeGateway()..failWith = Exception('ağ');
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: false,
          platform: 'android',
          appVersion: '1.1.9')!;
      expect(await repo.kelimeAvi(), isFalse);
      expect(flags.funnelKelimeAviSent, isFalse);
      g.failWith = null;
      expect(await repo.kelimeAvi(), isTrue);
      expect(flags.funnelKelimeAviSent, isTrue);
      expect(await repo.kelimeAvi(), isFalse, reason: 'cihaz başına bir kez');
      expect(g.calls.map((c) => c['event']), ['kelime_avi']);
      expect(g.calls.single['platform'], 'android');
      expect(g.calls.single['channel'], isNull);
    });
  });

  group('move_5 (ROADMAP #52) — web `move5HumanMovesIfNew` ikizi', () {
    HistoryEntry h(int player, {int? invasionFrom, String? action}) =>
        HistoryEntry(
            turn: 0,
            player: player,
            words: const [],
            points: 0,
            invasionFrom: invasionFrom,
            action: action);
    bool yz(int p) => p == 1;
    // 5 insan + 4 YZ hamlesi (web kapısıyla AYNI fikstür).
    final bes = [h(0), h(1), h(0), h(1), h(0), h(1), h(0), h(1), h(0)];

    test('ilk gözlem (başlangıç/devam) göndermez', () {
      expect(move5HumanMovesIfNew(bes, yz, null), isNull);
    });
    test('yeni hamle yoksa ya da yalnızca YZ oynadıysa göndermez', () {
      expect(move5HumanMovesIfNew(bes, yz, bes.length), isNull);
      expect(move5HumanMovesIfNew([...bes, h(1)], yz, bes.length), isNull);
    });
    test('yeni insan hamlesi → oyunun toplam insan hamlesi', () {
      expect(move5HumanMovesIfNew(bes, yz, bes.length - 1), 5);
    });
    test('vergi pay satırı ve teslim sayılmaz', () {
      expect(
          move5HumanMovesIfNew([
            h(0),
            h(0, invasionFrom: 0),
            h(0, action: 'surrender'),
            h(0),
          ], yz, 3),
          2);
    });
    test('eşik ve cihaz başına bir kez', () {
      expect(shouldSendMove5(4, alreadySent: false), isFalse);
      expect(shouldSendMove5(5, alreadySent: false), isTrue);
      expect(shouldSendMove5(9, alreadySent: true), isFalse);
    });

    test('FunnelRepo.move5: bir kez gönderir, düşerse bayrak yazmaz', () async {
      final flags = await _flags();
      final g = _FakeGateway()..failWith = Exception('ağ');
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: true,
          platform: 'ios',
          appVersion: '1.1.9')!;
      expect(await repo.move5(5), isFalse);
      expect(flags.funnelMove5Sent, isFalse);
      g.failWith = null;
      expect(await repo.move5(4), isFalse, reason: 'eşik altı');
      expect(await repo.move5(6), isTrue);
      expect(flags.funnelMove5Sent, isTrue);
      expect(await repo.move5(7), isFalse, reason: 'cihaz başına bir kez');
      expect(g.calls.map((c) => c['event']), ['move_5']);
      expect(g.calls.single['platform'], 'ios');
      expect(g.calls.single['channel'], isNull);
      expect(g.calls.single['app_version'], '1.1.9');
    });
  });

  group('FunnelRepo', () {
    test('yeni kurulum: land kanalı "app", sonra günün visit\'i', () async {
      final flags = await _flags();
      final g = _FakeGateway();
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: false,
          platform: 'android',
          appVersion: '1.1.2',
          now: () => DateTime.utc(2026, 10, 5, 9))!;
      expect(await repo.open(), ['land', 'visit']);
      expect(g.calls.first['channel'], 'app');
      expect(g.calls.first['platform'], 'android');
      expect(g.calls.first['app_version'], '1.1.2');
      // Aynı gün ikinci açılış hiçbir şey göndermez.
      expect(await repo.open(), isEmpty);
    });

    test('eski kullanıcı (tanıtımı görmüş) → "mevcut"', () async {
      final flags = await _flags({'seen_intro': true});
      final g = _FakeGateway();
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: false,
          platform: 'ios')!;
      await repo.open();
      expect(g.calls.first['channel'], kFunnelExistingChannel);
    });

    test(
        'iz OLUŞTURMA ANINDA donar — sonradan üretilen anonim kod '
        'yeni cihazı "mevcut"a çevirmez', () async {
      final flags = await _flags();
      final g = _FakeGateway();
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: false,
          platform: 'ios')!;
      // Açılışta errorReporter / guest pingi kodu üretir (bootstrap sırası).
      await flags.anonId();
      await repo.open();
      expect(g.calls.first['channel'], 'app');
    });

    test(
        'land düşerse kanal DONMUŞ kalır, sonraki açılış aynı kanalla '
        'yeniden dener', () async {
      final flags = await _flags();
      final g = _FakeGateway()..failWith = Exception('ağ');
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: false,
          platform: 'android')!;
      expect(await repo.open(), isEmpty);
      // İkinci açılış: artık iz var (anonim kod üretildi) ama kanal donmuş.
      g.failWith = null;
      final repo2 = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: false,
          platform: 'android')!;
      expect(await repo2.open(), ['land', 'visit']);
      expect(g.calls.first['channel'], 'app');
    });

    test('ertesi İstanbul günü yeniden visit', () async {
      final flags = await _flags();
      final g = _FakeGateway();
      var now = DateTime.utc(2026, 10, 5, 9);
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: false,
          platform: 'android',
          now: () => now)!;
      await repo.open();
      now = DateTime.utc(2026, 10, 6, 9);
      expect(await repo.open(), ['visit']);
    });

    test('platform iOS/Android değilse repo YOK (app-web yazılmaz)', () async {
      final flags = await _flags();
      expect(
          FunnelRepo.create(
              gateway: _FakeGateway(),
              stamp: DeviceStamp(flags),
              signedIn: false,
              platform: 'app-web'),
          isNull);
    });

    test('olaylar: game_start / signup / üye game_finish gider', () async {
      final flags = await _flags();
      final g = _FakeGateway();
      final repo = FunnelRepo.create(
          gateway: g,
          stamp: DeviceStamp(flags),
          signedIn: true,
          platform: 'ios')!;
      expect(await repo.event('game_start', isGuest: false), isTrue);
      expect(await repo.event('game_finish', isGuest: false), isTrue);
      expect(await repo.event('signup', isGuest: true), isTrue);
      expect([for (final c in g.calls) c['event']],
          ['game_start', 'game_finish', 'signup']);
      // Kanal YALNIZCA land satırında (web sözleşmesi).
      expect(g.calls.every((c) => c['channel'] == null), isTrue);
    });
  });

  group('Play Install Referrer (30 Eylül 2026)', () {
    test('etiket kalıbı web taggedStoreUrl ile BİREBİR', () {
      final web = readRepoFile('src/utils/storeLinks.ts');
      expect(web,
          contains('/${kInstallReferrerSourcePattern.pattern}/.test(source)'));
      // Web'in Play'e yazdığı biçim — ayrıştırıcı tam bunu okuyor.
      expect(web, contains('utm_source=\${source}&utm_medium=web'));
    });

    test('ayrıştırma: reklam etiketi okunur, organik/bozuk olan düşer', () {
      expect(channelFromInstallReferrer('utm_source=meta-reel&utm_medium=web'),
          'meta-reel');
      expect(channelFromInstallReferrer('utm_source=meta-karusel'),
          'meta-karusel');
      expect(
          channelFromInstallReferrer(
              'utm_source=google-play&utm_medium=organic'),
          isNull);
      expect(channelFromInstallReferrer('utm_source=x&utm_medium=organic'),
          isNull);
      expect(channelFromInstallReferrer(null), isNull);
      expect(channelFromInstallReferrer(''), isNull);
      expect(channelFromInstallReferrer('utm_medium=web'), isNull);
      expect(channelFromInstallReferrer('utm_source=(not%20set)'), isNull);
      expect(channelFromInstallReferrer('utm_source=Meta-Reel'), isNull);
      expect(channelFromInstallReferrer('utm_source=${'a' * 41}'), isNull);
      expect(channelFromInstallReferrer('%%%bozuk'), isNull);
    });

    Future<FunnelRepo> repoWith(FlagsStore flags, _FakeGateway g,
            {required String platform,
            Future<String?> Function()? read}) async =>
        FunnelRepo.create(
            gateway: g,
            stamp: DeviceStamp(flags),
            signedIn: false,
            platform: platform,
            readInstallReferrer: read)!;

    test('Android yeni kurulum: land kanalı referrer etiketi', () async {
      final g = _FakeGateway();
      final repo = await repoWith(await _flags(), g,
          platform: 'android',
          read: () async => 'utm_source=meta-reel&utm_medium=web');
      await repo.open();
      expect(g.calls.first['event'], 'land');
      expect(g.calls.first['channel'], 'meta-reel');
    });

    test('okuma düşerse kanal "app" (açılış bozulmaz)', () async {
      final g = _FakeGateway();
      final repo = await repoWith(await _flags(), g,
          platform: 'android', read: () async => throw Exception('yok'));
      expect(await repo.open(), ['land', 'visit']);
      expect(g.calls.first['channel'], 'app');
    });

    test('eski cihaz referrer\'a BAKILMADAN "mevcut"', () async {
      var okundu = false;
      final g = _FakeGateway();
      final repo = await repoWith(await _flags({'seen_intro': true}), g,
          platform: 'android', read: () async {
        okundu = true;
        return 'utm_source=meta-reel';
      });
      await repo.open();
      expect(g.calls.first['channel'], kFunnelExistingChannel);
      expect(okundu, isFalse);
    });

    test('iOS referrer\'ı hiç çağırmaz', () async {
      var okundu = false;
      final g = _FakeGateway();
      final repo =
          await repoWith(await _flags(), g, platform: 'ios', read: () async {
        okundu = true;
        return 'utm_source=meta-reel';
      });
      await repo.open();
      expect(g.calls.first['channel'], 'app');
      expect(okundu, isFalse);
    });

    test('kanal donar: land düşse de ikinci açılış referrer\'ı yeniden okumaz',
        () async {
      var okuma = 0;
      final flags = await _flags();
      final g = _FakeGateway()..failWith = Exception('ağ');
      final repo =
          await repoWith(flags, g, platform: 'android', read: () async {
        okuma++;
        return 'utm_source=meta-reel';
      });
      await repo.open();
      g.failWith = null;
      await repo.open();
      expect(okuma, 1);
      expect(g.calls.first['channel'], 'meta-reel');
    });
  });
}
