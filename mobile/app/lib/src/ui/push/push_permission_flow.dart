// Bildirim izni akışı — KARAR `util/push_rules.dart`ta, burada yalnızca
// sırayı yürütmek var.
//
// ⚠ SIRA KRİTİK ve tek bir sebebi var: Android 13+'ta sistem diyaloğu
// kalıcı olarak susturulabiliyor (`deniedPermanently`). Bu yüzden ÖNCE bizim
// kartımız çıkıyor; sistem diyaloğu ANCAK kullanıcı orada "Aç" derse
// tetikleniyor. "Şimdi Değil" bir sistem denemesi HARCAMAZ — ara adımın tek
// varlık sebebi bu.
//
// Tetikleyici (ürün kararı, 28 Ağustos 2026): "Canlı sekmesi açıldı VE en az
// bir aktif oyun/bekleyen davet var". Konum değil DURUM — oyunu olmayan
// birine, olmayan oyunlar için bildirim sorulmuyor. Aynı kontrol oyun
// kurma/kabul anında da çalışır (hangisi önce gelirse).
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/push_repo.dart';
import '../../data/reminder_events.dart';
import '../../storage/flags_store.dart';
import '../../util/push_rules.dart';
import '../../util/unfinished_reminder.dart';
import '../game/dialog_shell.dart';

/// Gerekiyorsa izin kartını gösterir ve sonucuna göre token'ı senkronlar.
///
/// Her çağrıda önce SİSTEM durumu okunuyor — yerel sayaç tek başına yeterli
/// değil: kullanıcı izni sistem ayarlarından açmış/kapatmış olabilir ve o
/// bilgi bizde yok.
///
/// Hiçbir yolu fırlatmaz: bu akış Canlı sekmesinin açılışında çalışıyor,
/// bir izin/eklenti hatası sekmeyi düşüremez.
/// Token durumunu sistem izniyle HİZALAR — hiçbir şey sormadan.
///
/// **NEDEN AYRI BİR FONKSİYON (28 Ağustos 2026, cihaz testinde bulundu):**
/// hizalama eskiden yalnızca `pushIzniAkisi`'nin içindeydi, o da yalnızca
/// Canlı sekmesinin `_reload()`'undan çağrılıyordu. Sonuç: bildirimi SİSTEM
/// AYARLARINDAN kapatan ve Canlı sekmesine girmeyen kullanıcının token'ı
/// tabloda kalıyordu — sunucu göndermeye devam ediyor, işletim sistemi
/// sessizce yutuyordu. Cihazda ÖLÇÜLDÜ: bildirim kapatılıp uygulama tamamen
/// kapatılıp açıldı, satır durdu (`updated_at` bile değişmedi); Canlı
/// sekmesi açılınca AYNI SANİYE silindi. Yani mekanizma doğruydu,
/// tetikleyicisi yanlış yerdeydi.
///
/// Kritik nokta: **sistem ayarı uygulamanın DIŞINDA değişiyor.** Bunu
/// yakalamanın tek güvenilir anı uygulamanın öne dönüşü (`resumed`) —
/// bir sekmenin açılmasına bağlamak yapısal olarak yetersiz. Çağrı yerleri
/// artık `_HomeGate` (açılış + `resumed` + oturum değişimi) ve Canlı sekmesi.
///
/// Uygulanan izni döndürür; hata olursa `null` (fırlatmaz — bu akış hiçbir
/// ekranı düşüremez).
Future<PushPermission?> pushTokenlariHizala({
  required PushMessaging messaging,
  required PushRepo repo,
  required String userId,
}) async {
  try {
    final izin = await messaging.permission();
    await repo.senkronize(userId: userId, izin: izin);
    return izin;
  } catch (e) {
    debugPrint('[Kelimeki] push token hizalama hatası: $e');
    return null;
  }
}

Future<void> pushIzniAkisi(
  BuildContext context, {
  required PushMessaging messaging,
  required PushRepo repo,
  required FlagsStore flags,
  required String userId,
  required bool aktifOyunVar,
  DateTime? simdi,
}) async {
  try {
    // Karar ne olursa olsun token durumu İZİNLE hizalanır — kullanıcı
    // ayarlardan açmış olabilir (yazılır) ya da kapatmış olabilir (silinir).
    // Bu, sormaktan BAĞIMSIZ ve tek kaynaktan (yukarıdaki fonksiyon) geçer.
    final izin = await pushTokenlariHizala(
      messaging: messaging,
      repo: repo,
      userId: userId,
    );
    if (izin == null) return; // hata zaten loglandı

    final sorulmali = pushIzniSorulmali(
      aktifOyunVar: aktifOyunVar,
      izinZatenVerildi: izin == PushPermission.granted,
      kaliciReddedildi: izin == PushPermission.permanentlyDenied,
      soruldu: flags.pushSorulmaSayisi,
      sonSorulma: flags.pushSonSorulma,
      simdi: simdi ?? DateTime.now(),
    );
    if (!sorulmali || !context.mounted) return;

    // ⚠ Sayaç kartı GÖSTERMEDEN ÖNCE artıyor. Sonra artırsaydık, kart
    // açıkken uygulama kapanan bir kullanıcıya her açılışta yeniden
    // sorulurdu — "üç kez" sınırı sessizce sonsuza dönerdi.
    await flags.pushSorulduIsaretle(simdi ?? DateTime.now());
    if (!context.mounted) return;

    final kabul = await showKConfirm(
      context,
      title: 'Bildirimleri açalım mı?',
      message: 'Sıra sana geldiğinde ve oyunun süresi dolmak üzereyken haber '
          'verelim. İstediğin zaman Hesap Ayarları\'ndan kapatabilirsin.',
      confirmLabel: 'BİLDİRİMLERİ AÇ',
      cancelLabel: 'ŞİMDİ DEĞİL',
    );
    if (!kabul) return;

    // Sistem diyaloğu YALNIZCA buradan açılıyor.
    final yeniIzin = await messaging.requestPermission();
    await repo.senkronize(userId: userId, izin: yeniIzin);
  } catch (e) {
    debugPrint('[Kelimeki] push izin akışı hatası: $e');
  }
}

/// "Oyunun yarım kalırsa hatırlatalım mı?" — yarım bir oyundan ÇIKARKEN
/// sorulan izin kartı (1 Ekim 2026; akış `data/unfinished_game_reminder.dart`).
///
/// **NEDEN AYRI BİR KART:** `pushIzniAkisi` yalnızca girişli kullanıcıya ve
/// Canlı oyun bağlamında soruyor; misafir izni HİÇ görmüyordu, yani yerel
/// hatırlatma da ona hiç ulaşamazdı. Bu kartın tetikleyicisi bir DURUM
/// (yarım kalmış, en az bir tur oynanmış oyun) — Canlı kartıyla aynı ilke:
/// bildirimin işe yarayacağı an.
///
/// ⚠ Sayaç ve kalıcı-ret kuralı Canlı kartıyla ORTAK (`pushIzniSorulmali`,
/// en fazla üç kez, arada yedi gün): ikisi AYNI sistem iznini istiyor, ayrı
/// sayaç tutmak kullanıcıya toplamda altı kez sormak olurdu.
///
/// Token BURADA yazılmıyor: girişli kullanıcının token'ı bir sonraki öne
/// dönüşte `_HomeGate._pushHizala` ile zaten hizalanıyor (tek kaynak).
/// Dönüş: kullanıcı "Bildirimler kapalı" kartında AYARLARI AÇ dediyse
/// `true` (2 Ekim 2026) — çağıran ayarları açar. Fırlatmaz.
Future<bool> yarimOyunIzniAkisi(
  BuildContext context, {
  required PushMessaging messaging,
  required FlagsStore flags,
  DateTime? simdi,
  bool? ios,
  ReminderEventLogger? olay,
}) async {
  // Ölçüm (11 Ekim 2026, `reminder_events`): kart gösterildi / onaylandı /
  // ertelendi + sistem diyaloğunun sonucu. Kimliksiz, fırlatmaz.
  final kaydet = olay ?? reminderEvents.log;
  try {
    final izin = await messaging.permission();
    final apple = ios ?? defaultTargetPlatform == TargetPlatform.iOS;
    final kart = yarimOyunKartiSec(
      izinVerildi: izin == PushPermission.granted,
      sistemTekrarSoramaz: izin == PushPermission.permanentlyDenied ||
          (apple && izin == PushPermission.denied),
      soruldu: flags.pushSorulmaSayisi,
      sonSorulma: flags.pushSonSorulma,
      simdi: simdi ?? DateTime.now(),
    );
    if (kart == null || !context.mounted) return false;

    // Sayaç kartı GÖSTERMEDEN önce artıyor — `pushIzniAkisi`ndeki gerekçe.
    await flags.pushSorulduIsaretle(simdi ?? DateTime.now());
    if (!context.mounted) return false;

    final kartAdi = kart == YarimOyunKarti.ayaraGonder
        ? kReminderCardAyar
        : kReminderCardIzin;
    kaydet(kReminderCardShown, card: kartAdi);

    if (kart == YarimOyunKarti.ayaraGonder) {
      // Sistem diyaloğu bir daha açılamıyor — tek yol telefonun ayarları.
      // Ayarları açan ve dönüşte hatırlatmayı yeniden deneyen çağıran
      // (`YarimOyunHatirlatici.ayarlaraGonder`); burası yalnızca soruyor.
      final ayaraGit = await showKConfirm(
        context,
        title: kYarimOyunAyarBaslik,
        message: kYarimOyunAyarMetni,
        confirmLabel: 'AYARLARI AÇ',
        cancelLabel: 'ŞİMDİ DEĞİL',
      );
      kaydet(ayaraGit ? kReminderCardAccept : kReminderCardDecline,
          card: kartAdi);
      return ayaraGit;
    }

    final kabul = await showKConfirm(
      context,
      title: 'Oyunun yarım kaldı',
      message: 'Yarın akşam bir kez hatırlatalım mı? Kaldığın yerden devam '
          'edersin. İstediğin zaman telefonunun ayarlarından kapatabilirsin.',
      confirmLabel: 'HATIRLAT',
      cancelLabel: 'ŞİMDİ DEĞİL',
    );
    kaydet(kabul ? kReminderCardAccept : kReminderCardDecline, card: kartAdi);
    if (kabul) {
      final sonuc = await messaging.requestPermission();
      kaydet(sonuc == PushPermission.granted
          ? kReminderOsGranted
          : kReminderOsDenied);
    }
    return false;
  } catch (e) {
    debugPrint('[Kelimeki] yarım oyun izin akışı hatası: $e');
    return false;
  }
}

/// İLK biten oyunun sonunda sorulan izin kartı (ROADMAP #46).
///
/// Yalnızca bu cihazda HİÇ izin kartı gösterilmemişse çıkar: yarım oyun
/// kartı logoyla çıkışı bekliyor, uygulamayı doğrudan kapatan onu hiç
/// görmüyor. Sayaç öteki kartlarla ORTAK.
///
/// Sistem diyaloğunun açılamayacağı durumda (Android kalıcı ret, iOS ret)
/// kart çıkmaz. Android 13+ hiç sorulmamışken de `denied` döner.
/// Dönüş: kart gösterildiyse `true`. Fırlatmaz.
Future<bool> oyunSonuIzniAkisi(
  BuildContext context, {
  required PushMessaging messaging,
  required FlagsStore flags,
  DateTime? simdi,
  bool? ios,
  ReminderEventLogger? olay,
}) async {
  final kaydet = olay ?? reminderEvents.log;
  var gosterildi = false;
  try {
    if (flags.pushSorulmaSayisi > 0) return false;
    final izin = await messaging.permission();
    final apple = ios ?? defaultTargetPlatform == TargetPlatform.iOS;
    if (izin == PushPermission.granted ||
        izin == PushPermission.permanentlyDenied ||
        (apple && izin == PushPermission.denied) ||
        !context.mounted) {
      return false;
    }

    // Sayaç kartı GÖSTERMEDEN önce artıyor — `pushIzniAkisi`ndeki gerekçe.
    await flags.pushSorulduIsaretle(simdi ?? DateTime.now());
    if (!context.mounted) return false;
    gosterildi = true;
    kaydet(kReminderCardShown, card: kReminderCardSon);

    final kabul = await showKConfirm(
      context,
      title: kOyunSonuKartBaslik,
      message: kOyunSonuKartMetni,
      confirmLabel: 'BİLDİRİMLERİ AÇ',
      cancelLabel: 'ŞİMDİ DEĞİL',
    );
    kaydet(kabul ? kReminderCardAccept : kReminderCardDecline,
        card: kReminderCardSon);
    if (kabul) {
      final sonuc = await messaging.requestPermission();
      kaydet(
          sonuc == PushPermission.granted
              ? kReminderOsGranted
              : kReminderOsDenied,
          card: kReminderCardSon);
    }
  } catch (e) {
    debugPrint('[Kelimeki] oyun sonu izin akışı hatası: $e');
  }
  return gosterildi;
}

const String kOyunSonuKartBaslik = 'Bildirimleri açalım mı?';
const String kOyunSonuKartMetni =
    'Bir oyunun yarım kalırsa hatırlatalım. Canlı oyunda sıra sana '
    'geldiğinde de haber verelim.';

/// "Bildirimler kapalı" kartının metni (2 Ekim 2026).
const String kYarimOyunAyarBaslik = 'Bildirimler kapalı';
const String kYarimOyunAyarMetni =
    'Oyunun yarım kaldı. Yarın akşam hatırlatabilmemiz için telefonunun '
    'ayarlarından Kelimeki bildirimlerini açman gerekiyor.';
