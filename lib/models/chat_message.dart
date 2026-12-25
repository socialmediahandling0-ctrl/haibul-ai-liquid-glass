import 'assistant_profile.dart';

enum MessageKind {
  userDraft,
  systemNotice,
}

/// Represents a real local session entry.
/// Note: The app never fabricates fake AI assistant replies.
class ChatEntry {
  const ChatEntry({
    required this.id,
    required this.assistantId,
    required this.kind,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final AssistantId assistantId;
  final MessageKind kind;
  final String text;
  final DateTime timestamp;
}
