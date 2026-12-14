// Setup ana sayfasının dört kartı — web ikizlerine karşı kilit (12 Aralık 2026,
// ROADMAP #55). `SetupModeCards.tsx` / `SetupLogo.tsx` / `Setup.tsx`
// metinleri ve simge path'i ayrışırsa web CI'ın `parite` işi düşer.
//
// Dart tarafındaki başlıklar büyük harf SABİT (web CSS `uppercase`); doğru
// büyük harfin Türkçe kuralıyla (`trUpper`, i → İ) üretildiği burada kanıtlanır.
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/ui/setup/setup_mode_cards.dart';
import 'package:kelimeki_core/kelimeki_core.dart';

import 'support/web_source.dart';

void main() {
  final cards = readRepoFile('src/components/SetupModeCards.tsx');
  final logo = readRepoFile('src/components/SetupLogo.tsx');
  final setup = readRepoFile('src/components/Setup.tsx');

  String attr(String src, String name) =>
      pick(src, RegExp('$name="([^"]+)"'), '$name="…"');

  test('kart başlıkları: web metni + trUpper = Dart sabiti', () {
    final yz = pick(cards, RegExp(r'title="(Yapay Zekaya Karşı)"'),
        'Yapay Zeka başlığı');
    final ark = pick(
        cards, RegExp(r'title="(Arkadaşınla Canlı)"'), 'Arkadaş başlığı');
    expect(kModeCardLocalTitle, trUpper(yz));
    expect(kModeCardLiveTitle, trUpper(ark));
  });

  test('kart ipuçları ve ayırıcı etiketleri web ile BİREBİR', () {
    expect(attr(cards, 'hint').isNotEmpty, isTrue);
    expect(cards.contains('hint="$kModeCardLocalHint"'), isTrue);
    expect(cards.contains('hint="$kModeCardLiveHint"'), isTrue);
    expect(
        kDividerPlay,
        trUpper(pick(
            cards, RegExp(r'<Divider label="([^"]+)" />'), 'Kelimeki oyna')));
    expect(
        kDividerMini,
        trUpper(pick(cards, RegExp(r'<Divider label="(Ya da bir mini[^"]+)"'),
            'mini oyun')));
  });

  test('alt ekran başlıkları: web Setup.tsx aynı iki başlığı kullanıyor', () {
    expect(setup.contains('"Arkadaşınla Canlı"'), isTrue);
    expect(setup.contains('"Yapay Zekaya Karşı"'), isTrue);
    expect(setup.contains('SubScreenTitle'), isTrue);
  });

  test('"← Geri" etiketi web SetupLogo ile aynı', () {
    expect(logo.contains('← Geri'), isTrue);
  });

  test('kart ikonları: web emojisi = Dart sabiti (k ikonu KALDIRILDI)', () {
    expect(cards.contains('icon="$kModeCardLocalIcon"'), isTrue);
    expect(cards.contains('icon="$kModeCardLiveIcon"'), isTrue);
    expect(cards.contains('<KIcon'), isFalse,
        reason: 'Web KIcon kalktı (12 Ara 2026); port da çizmemeli.');
  });
}
