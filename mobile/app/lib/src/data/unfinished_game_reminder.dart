// Yarım kalan oyun hatırlatması — telefonun KENDİSİNE kurulan tek bir yerel
// bildirim (sunucu yok). Kararlar `util/unfinished_reminder.dart`ta; burada
// yalnızca sıra ve platform ucu.
//
// ── NEDEN EKLENTİ DEĞİL, MethodChannel ───────────────────────────────────
// Standart yol `flutter_local_notifications` + `timezone` olurdu. Bize
// gereken TEK şey "şu anda bir bildirim göster" ve "onu iptal et"; o paket
// karşılığında Android'de core library desugaring, kendi başlatma çağrısı,
// bildirim ikonu yapılandırması ve iki bağımlılık getiriyor. Bu depo aynı
// kararı `notification_shade.dart`ta da verdi (aynı gerekçe) ve iki dildeki
// adları bir parite testiyle koruyor: `unfinished_reminder_parity_test.dart`.
//
// ── SINIRLAR (bilinçli) ──────────────────────────────────────────────────
// - Android: `AlarmManager.setAndAllowWhileIdle` — TAM ZAMANLI DEĞİL (Doze
//   birkaç dakika kaydırabilir), karşılığında `SCHEDULE_EXACT_ALARM` izni
//   gerekmiyor. Cihaz YENİDEN BAŞLARSA alarm silinir; geri kurmak için
//   BOOT_COMPLETED alıcısı ve ek izin gerekirdi — tek bir hatırlatma için
//   değmez.
// - iOS: `UNTimeIntervalNotificationTrigger` — yeniden başlatmaya dayanıklı.
// - Web derlemesinde kanal yok: çağrı `MissingPluginException` fırlatır ve
//   yutulur (davranış: hiçbir şey olmaz — doğru davranış).
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:kelimeki_core/kelimeki_core.dart';

import '../storage/app_storage.dart';
import '../util/unfinished_reminder.dart';
import 'push_repo.dart';
import 'reminder_events.dart';

/// Platformun bekleyen hatırlatma hakkında BİLDİĞİ (12 Ekim 2026).
class HatirlatmaDurumu {
  /// Sistemde hâlâ zamanını bekleyen bir istek var.
  final bool bekliyor;

  /// Bildirim kullanıcıya GÖSTERİLDİ (iOS: teslim edilenler listesinde ya da
  /// panel temizlenirken orada görüldü; Android: alıcı `notify` etti).
  final bool teslim;

  const HatirlatmaDurumu({required this.bekliyor, required this.teslim});
}

/// Tek bir yerel bildirimi kuran/iptal eden dikiş. Testte sahtesi verilir.
abstract class HatirlatmaZamanlayici {
  /// Bekleyen hatırlatmayı (varsa) [zaman]a yeniden kurar. FIRLATMAZ.
  Future<void> kur(DateTime zaman, String baslik, String govde);

  /// Bekleyen hatırlatmayı iptal eder (yoksa hiçbir şey yapmaz). FIRLATMAZ.
  Future<void> iptal();

  /// Bekleyen/gösterilmiş hatırlatmanın platformdaki durumu; bilinmiyorsa
  /// (web, kanal yok, hata) `null`. FIRLATMAZ. ⚠ [iptal]den ÖNCE okunmalı:
  /// iptal platformdaki "gösterildi" işaretini de siler.
  Future<HatirlatmaDurumu?> durum();

  /// Telefonun bu uygulamaya ait BİLDİRİM ayarlarını açar (2 Ekim 2026,
  /// "Bildirimler kapalı" kartı). Açılabildiyse `true`. FIRLATMAZ.
  Future<bool> bildirimAyarlariniAc();
}

/// Gerçek uç — `MainActivity.kt` + `AppDelegate.swift`teki işleyiciler.
class PlatformHatirlatmaZamanlayici implements HatirlatmaZamanlayici {
  /// ⚠ Bu üç ad Kotlin ve Swift tarafıyla BİREBİR aynı olmak zorunda;
  /// uyuşmazlık SESSİZ bir arızadır (çağrı yutulur, bildirim hiç kurulmaz).
  /// `unfinished_reminder_parity_test.dart` üç dosyayı da okuyup karşılaştırır.
  static const kanal = MethodChannel('kelimeki/hatirlatma');
  static const kurMetot = 'yarimOyunKur';
  static const iptalMetot = 'yarimOyunIptal';
  static const ayarMetot = 'bildirimAyarlariniAc';
  static const durumMetot = 'yarimOyunDurum';

  const PlatformHatirlatmaZamanlayici();

  @override
  Future<void> kur(DateTime zaman, String baslik, String govde) async {
    try {
      await kanal.invokeMethod<void>(kurMetot, {
        'zamanMs': zaman.millisecondsSinceEpoch,
        'baslik': baslik,
        'govde': govde,
      });
    } catch (e) {
      debugPrint('[Kelimeki] yarım oyun hatırlatması kurulamadı: $e');
    }
  }

  @override
  Future<void> iptal() async {
    try {
      await kanal.invokeMethod<void>(iptalMetot);
    } catch (e) {
      debugPrint('[Kelimeki] yarım oyun hatırlatması iptal edilemedi: $e');
    }
  }

  @override
  Future<HatirlatmaDurumu?> durum() async {
    try {
      final m = await kanal.invokeMapMethod<String, Object?>(durumMetot);
      if (m == null) return null;
      return HatirlatmaDurumu(
        bekliyor: m['bekliyor'] == true,
        teslim: m['teslim'] == true,
      );
    } catch (e) {
      debugPrint('[Kelimeki] yarım oyun hatırlatma durumu okunamadı: $e');
      return null;
    }
  }

  @override
  Future<bool> bildirimAyarlariniAc() async {
    try {
      return await kanal.invokeMethod<bool>(ayarMetot) ?? false;
    } catch (e) {
      debugPrint('[Kelimeki] bildirim ayarları açılamadı: $e');
      return false;
    }
  }
}

/// Akışın tamamı: ne zaman kurulur, ne zaman iptal edilir, ne zaman
/// "teslim edildi" sayılır. Hiçbir metodu fırlatmaz — çağrı yerleri ekran
/// geçişleri ve yaşam döngüsü kancaları.
class YarimOyunHatirlatici {
  final Future<AppStorage> storage;
  final HatirlatmaZamanlayici zamanlayici;

  /// Sistem izni buradan okunur — push ile AYNI izin (Android
  /// POST_NOTIFICATIONS / iOS UNAuthorization). null ise izin yok sayılır.
  final PushMessaging? messaging;

  /// iOS'ta izin hiç sorulmamışsa diyalogsuz sessiz izin istenir (#46).
  final bool _ios;

  final DateTime Function() _saat;

  /// Ölçüm (11 Ekim 2026, `reminder_events`): hatırlatma kuruldu / uygun
  /// ayrılıştı ama izin yoktu. Kimliksiz, fırlatmaz.
  final ReminderEventLogger _olay;

  /// "Bildirimler kapalı" kartından ayarlara gönderilen oyun. Kullanıcı
  /// ayarlardan DÖNÜNCE (`uygulamaAcildi`) hatırlatma bu oyun için yeniden
  /// denenir — çıkış anında izin yoktu, kurulamamıştı. Bellekte tutulur:
  /// uygulama o arada kapanırsa kaybolur (bedeli: bir hatırlatma).
  GameState? _ayardanDonusBekleyen;

  YarimOyunHatirlatici({
    required this.storage,
    required this.zamanlayici,
    required this.messaging,
    DateTime Function()? saat,
    ReminderEventLogger? olay,
    bool? ios,
  })  : _saat = saat ?? DateTime.now,
        _olay = olay ?? reminderEvents.log,
        _ios = ios ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> _izinVar() async {
    final m = messaging;
    if (m == null) return false;
    try {
      var izin = await m.permission();
      // Yalnızca uygun bir ayrılışta buraya gelinir, yani istek hatırlatma
      // kurulacağı anda yapılır. Diyalog açılmaz.
      if (_ios && izin == PushPermission.notDetermined) {
        izin = await m.requestProvisional();
      }
      return izin == PushPermission.granted ||
          izin == PushPermission.provisional;
    } catch (_) {
      return false;
    }
  }

  /// Oyun ekranından ayrılırken (çıkış ya da uygulamanın arka plana gitmesi).
  Future<void> oyundanAyrildi(GameState s) async {
    try {
      final flags = (await storage).flags;
      bool kurulmaliMi(bool izinVar) => yarimOyunHatirlatmasiKurulmali(
            oyunSuruyor: s.phase == GamePhase.play && !s.isGameOver,
            turSayisi: s.turnCount,
            oyunKimligi: s.startedAt,
            hatirlatilanOyun: flags.yarimOyunHatirlatilan,
            izinVar: izinVar,
          );
      // Önce İZİN HARİÇ her koşul: uygun bir ayrılış mıydı? Değilse ölçülecek
      // bir şey yok (1 turluk oyun, bitmiş oyun, zaten hatırlatılmış oyun).
      if (!kurulmaliMi(true)) return;
      if (!kurulmaliMi(await _izinVar())) {
        // Yeni gelenin ASIL yolu: telefonu bırakarak ayrıldı, izin hiç
        // verilmemişti, kart da çıkmadı → hiçbir şey kurulmadı.
        _olay(kReminderSkipNoPermission);
        return;
      }
      final zaman = yarimOyunHatirlatmaZamani(_saat());
      await zamanlayici.kur(zaman, kYarimOyunBaslik, kYarimOyunGovde);
      await flags.yarimOyunKuruldu(s.startedAt, zaman);
      _olay(kReminderSet);
    } catch (e) {
      debugPrint('[Kelimeki] yarım oyun hatırlatma akışı hatası: $e');
    }
  }

  /// Setup'ın teşhis satırı için (12 Ekim 2026): kurulmuş bir hatırlatma
  /// varsa platformun onu GERÇEKTEN beklettiğini doğrular. Sonuç:
  /// `hatırlatma 13.10 19:00` (bekliyor) · `hatırlatma KURULAMADI` (Dart
  /// kurdu sanıyor, platformda istek yok ve zamanı gelmedi) · `null` (yok ya
  /// da bilinmiyor). Gerekçe: bu özellik dört deneme boyunca cihazda
  /// "gelmedi" dendi ve kurulup kurulmadığı hiçbir yerden okunamıyordu.
  Future<String?> teshis() async {
    try {
      final flags = (await storage).flags;
      final zaman = flags.yarimOyunKurulanZaman;
      if (flags.yarimOyunKurulanOyun == null || zaman == null) return null;
      final d = await zamanlayici.durum();
      if (d == null) return null;
      if (d.bekliyor) return 'hatırlatma ${yarimOyunTeshisZamani(zaman)}';
      if (zaman.isAfter(_saat()) && !d.teslim) return 'hatırlatma KURULAMADI';
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Kullanıcı "Bildirimler kapalı" kartından ayarlara gitti: ayarları açar
  /// ve dönüşte hatırlatmayı [s] için yeniden denemek üzere işaretler.
  Future<void> ayarlaraGonder(GameState s) async {
    _ayardanDonusBekleyen = s;
    final acildi = await zamanlayici.bildirimAyarlariniAc();
    if (!acildi) _ayardanDonusBekleyen = null;
  }

  /// Oyun BİTTİ — yarım kalan bir şey yok, bekleyen hatırlatma düşer.
  Future<void> oyunBitti() async {
    try {
      final flags = (await storage).flags;
      if (flags.yarimOyunKurulanOyun == null) return;
      await zamanlayici.iptal();
      await flags.yarimOyunKurulanTemizle();
    } catch (e) {
      debugPrint('[Kelimeki] yarım oyun hatırlatma akışı hatası: $e');
    }
  }

  /// Uygulama açıldı ya da öne geldi — kullanıcı döndü, bekleyen hatırlatma
  /// düşer. Platform bildirimi GÖSTERDİYSE o oyun bir daha hatırlatılmaz
  /// (12 Ekim 2026'ya kadar "zamanı geçtiyse" sayılıyordu — bkz.
  /// `yarimOyunHatirlatmasiTeslimEdildi`).
  ///
  /// Ayarlardan dönüşse ([ayarlaraGonder]) iptalden SONRA o oyun için
  /// hatırlatma yeniden denenir — aynı metodun içinde, sırayla: iki ayrı
  /// dinleyici olsaydı iptal ile kurma yarışırdı.
  Future<void> uygulamaAcildi() async {
    try {
      final flags = (await storage).flags;
      final oyun = flags.yarimOyunKurulanOyun;
      if (oyun != null) {
        // Durum İPTALDEN ÖNCE okunur: iptal platformdaki işareti de siler.
        final d = await zamanlayici.durum();
        if (yarimOyunHatirlatmasiTeslimEdildi(platformGosterdi: d?.teslim)) {
          await flags.yarimOyunHatirlatildi(oyun);
        }
        await zamanlayici.iptal();
        await flags.yarimOyunKurulanTemizle();
      }
    } catch (e) {
      debugPrint('[Kelimeki] yarım oyun hatırlatma akışı hatası: $e');
    }
    final bekleyen = _ayardanDonusBekleyen;
    if (bekleyen != null) {
      _ayardanDonusBekleyen = null;
      await oyundanAyrildi(bekleyen);
    }
  }
}
