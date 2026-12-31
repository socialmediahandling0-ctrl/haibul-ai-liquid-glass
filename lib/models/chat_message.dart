import 'assistant_profile.dart';

enum MessageKind {
  userDraft,
  assistantReply,
  systemNotice,
}

/// Represents a chat message inside a HAIBUL AI conversation.
/// `assistantReply` is ONLY ever created from a real HTTPS backend stream.
class ChatEntry {
  const ChatEntry({
    required this.id,
    required this.assistantId,
    required this.kind,
    required this.text,
    required this.timestamp,
    this.isStreaming = false,
  });

  final String id;
  final AssistantId assistantId;
  final MessageKind kind;
  final String text;
  final DateTime timestamp;
  final bool isStreaming;

  ChatEntry copyWith({
    String? text,
    bool? isStreaming,
  }) {
    return ChatEntry(
      id: id,
      assistantId: assistantId,
      kind: kind,
      text: text ?? this.text,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}
