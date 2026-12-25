// Oyun İçi Mesajlaşma — Faz 1: Canlı oyundaki gerçek sohbet penceresi.
// Board'un "Mesajlaşma" butonuyla açılır — src/components/ChatModal.tsx
// portu. Mesaj listesi/mute/rapor setleri ÇAĞIRANDAN (OnlineGameScreen)
// gelir; bu widget yalnızca gönderim formunu ve `ChatThread`'i render eder.
import 'package:flutter/material.dart';

import 'chat_rules_modal.dart';
import 'chat_thread.dart';
import '../game/modal_shell.dart';
import '../tap_target.dart';
import '../tokens.dart';
import '../form_input.dart';
import '../../util/chat_rules.dart';
import '../../util/error_message.dart';

const _accent = kAccent;
const _muted = kMuted;
const _red = kRed;

const int kChatMaxLength = 200;

/// Sohbet Kuralları'nı kabul ettiği bilinen kullanıcılar — uygulama ömrü
/// boyunca her gönderimde sunucuya sormamak için (web `chatRulesAcceptedFor`).
/// Asıl kayıt sunucuda; bu yalnızca bir önbellek.
final Set<String> _chatRulesAcceptedFor = <String>{};

@visibleForTesting
void resetChatRulesCacheForTest() => _chatRulesAcceptedFor.clear();

class ChatParticipant {
  final String userId;
  final String name;
  final String? avatarUrl;
  final int colorIndex;
  const ChatParticipant({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.colorIndex,
  });
}

class ChatMessage {
  final String id;
  final String senderUserId;
  final String message;
  final String createdAt;
  const ChatMessage({
    required this.id,
    required this.senderUserId,
    required this.message,
    required this.createdAt,
  });
}

Future<void> showChatModal(
  BuildContext context, {
  required List<ChatMessage> messages,
  required List<ChatParticipant> participants,
  required String myUserId,
  required Future<void> Function(String text) onSend,
  required VoidCallback onOpenSettings,
  required Set<String> mutedUserIds,
  required Set<String> reportedUserIds,
  required void Function(String userId) onOpenParticipantSettings,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => ChatModal(
      messages: messages,
      participants: participants,
      myUserId: myUserId,
      onSend: onSend,
      onOpenSettings: onOpenSettings,
      mutedUserIds: mutedUserIds,
      reportedUserIds: reportedUserIds,
      onOpenParticipantSettings: onOpenParticipantSettings,
    ),
  );
}

class ChatModal extends StatefulWidget {
  final List<ChatMessage> messages;
  final List<ChatParticipant> participants;
  final String myUserId;
  final Future<void> Function(String text) onSend;
  final VoidCallback onOpenSettings;
  final Set<String> mutedUserIds;
  final Set<String> reportedUserIds;
  final void Function(String userId) onOpenParticipantSettings;

  /// Sohbet Kuralları kapısı (`util/chat_rules.dart`) — ikisi birlikte
  /// verilirse ilk gönderimden önce BİR KEZ onay penceresi çıkar. Verilmezse
  /// kapı YOK (bileşen testleri için).
  final Future<int?> Function()? loadChatRulesVersion;
  final Future<void> Function(int version)? acceptChatRules;

  const ChatModal({
    super.key,
    required this.messages,
    required this.participants,
    required this.myUserId,
    required this.onSend,
    required this.onOpenSettings,
    required this.mutedUserIds,
    required this.reportedUserIds,
    required this.onOpenParticipantSettings,
    this.loadChatRulesVersion,
    this.acceptChatRules,
  });

  @override
  State<ChatModal> createState() => _ChatModalState();
}

class _ChatModalState extends State<ChatModal> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _sending = false;
  String? _error;

  @override
  void didUpdateWidget(ChatModal old) {
    super.didUpdateWidget(old);
    // En yeni mesaj en ÜSTTE (aşağıdaki `.reversed`) — yeni mesaj gelince
    // listenin başına kaydırılır (web `scrollTop = 0`).
    if (widget.messages.length != old.messages.length &&
        _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty || _sending) return;
    // İlk mesajdan önce BİR KEZ Sohbet Kuralları onayı (web ChatModal ile
    // aynı akış). "Vazgeç" mesajı göndermez, yazılan metin kutuda kalır.
    final load = widget.loadChatRulesVersion;
    final accept = widget.acceptChatRules;
    if (load != null &&
        accept != null &&
        !_chatRulesAcceptedFor.contains(widget.myUserId)) {
      setState(() => _sending = true);
      final surum = await load();
      if (!mounted) return;
      setState(() => _sending = false);
      if (needsChatRulesConsent(surum)) {
        final kabul = await showChatRulesModal(context,
            onAccept: () => accept(kChatRulesVersion));
        if (!kabul || !mounted) return;
      }
      _chatRulesAcceptedFor.add(widget.myUserId);
    }
    await _send(_controller.text.trim());
  }

  Future<void> _send(String trimmed) async {
    if (trimmed.isEmpty) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    // ⚠ Her `await`ten sonra `mounted` (HA2-M2, 17 Aralık 2026): pencere
    // `showDialog` ile açılıyor ve gönderim sürerken kapatılabiliyor.
    // Kapanmış bir State'te `setState` release'te `_element!` null
    // kontrolüyle FIRLAR (React'in no-op'u değil) ve yakalanmamış hata olur.
    try {
      await widget.onSend(trimmed);
      if (!mounted) return;
      _controller.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyErrorMessage(e,
          surface: 'mesaj', fallback: 'Mesaj gönderilemedi.'));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Web: eskiden-yeniye gelen listeyi ters çevirip en yeniyi üste alır —
    // ChatThread kendi tarafında sıralama yapmaz.
    final threadMessages = [
      for (final m in widget.messages.reversed)
        ChatThreadMessage(
          name: widget.participants
                  .where((p) => p.userId == m.senderUserId)
                  .map((p) => p.name)
                  .firstOrNull ??
              'Oyuncu',
          colorIndex: widget.participants
                  .where((p) => p.userId == m.senderUserId)
                  .map((p) => p.colorIndex)
                  .firstOrNull ??
              0,
          avatarUrl: widget.participants
              .where((p) => p.userId == m.senderUserId)
              .map((p) => p.avatarUrl)
              .firstOrNull,
          message: m.message,
          createdAt: m.createdAt,
          mine: m.senderUserId == widget.myUserId,
          senderId: m.senderUserId,
          // Bayrak rapora, yasak işareti yalnızca sessize almaya bakar —
          // biri rapor edildiyse bayrak kazanır (ikisi asla birlikte).
          badge: widget.reportedUserIds.contains(m.senderUserId)
              ? ChatBadge.reported
              : widget.mutedUserIds.contains(m.senderUserId)
                  ? ChatBadge.muted
                  : null,
        ),
    ];

    return KModal(
      title: 'Mesajlaşma',
      // ✕ ile AYNI 48'lik kutu (`KIconButton`) — iki hedef yan yana
      // duruyor, biri 48 diğeri 40 olsaydı ıskalayan dokunuş sessizce
      // yanlış butona düşerdi.
      headerAction: KIconButton(
        icon: Icons.settings,
        tooltip: 'Sohbet Ayarları',
        color: _muted,
        onPressed: widget.onOpenSettings,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kutunun ÜSTÜNDE, hint'e EK olarak (kullanıcı isteği, 2 Eylül
          // 2026): hint yazmaya başlayınca kayboluyor. Web eşi
          // `src/components/ChatModal.tsx` — punto/renk/boşluk birebir
          // (11px, kMuted, SpaceMono, altında 4px).
          const Text('Oyunculara buradan mesaj gönder',
              style: TextStyle(
                  fontFamily: 'SpaceMono', fontSize: 11, color: _muted)),
          const SizedBox(height: 4),
          TextField(
            controller: _controller,
            maxLength: kChatMaxLength,
            maxLines: 2,
            minLines: 2,
            enabled: !_sending,
            onChanged: (_) => setState(() {}),
            style: kInputTextStyle,
            // counterText: '' — özel sayaç aşağıda (web de öyle).
            decoration: kInputDecoration(hint: 'Mesajınızı girin'),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_controller.text.length}/$kChatMaxLength',
                  style: const TextStyle(
                      fontFamily: 'SpaceMono', fontSize: 10, color: _muted)),
              ElevatedButton(
                onPressed: (_sending || _controller.text.trim().isEmpty)
                    ? null
                    : _handleSend,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _accent.withValues(alpha: 0.4),
                  disabledForegroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: Text(_sending ? 'Gönderiliyor…' : 'Gönder',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(_error!,
                style: const TextStyle(
                    fontFamily: 'SpaceMono', fontSize: 10, color: _red)),
          ],
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 288), // web max-h-72
            child: SingleChildScrollView(
              controller: _scrollController,
              child: ChatThread(
                messages: threadMessages,
                emptyText: 'Henüz mesaj yok. İlk mesajı sen gönder!',
                onBadgeClick: widget.onOpenParticipantSettings,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
