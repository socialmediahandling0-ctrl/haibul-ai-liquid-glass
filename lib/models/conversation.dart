import 'assistant_profile.dart';
import 'chat_message.dart';

/// Groups messages into a named conversation supporting search, rename,
/// delete, and restore of archived sessions.
class ConversationThread {
  const ConversationThread({
    required this.id,
    required this.assistantId,
    required this.title,
    required this.entries,
    required this.updatedAt,
    this.archived = false,
  });

  final String id;
  final AssistantId assistantId;
  final String title;
  final List<ChatEntry> entries;
  final DateTime updatedAt;
  final bool archived;

  ConversationThread copyWith({
    String? title,
    List<ChatEntry>? entries,
    DateTime? updatedAt,
    bool? archived,
  }) {
    return ConversationThread(
      id: id,
      assistantId: assistantId,
      title: title ?? this.title,
      entries: entries ?? this.entries,
      updatedAt: updatedAt ?? this.updatedAt,
      archived: archived ?? this.archived,
    );
  }
}
