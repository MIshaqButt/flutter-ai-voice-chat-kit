enum ChatRole { user, assistant, system }

enum LlmProviderKind { demo, gemini, openai, claude }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.provider,
    this.isStreaming = false,
  });

  final String id;
  final ChatRole role;
  final String content;
  final DateTime createdAt;
  final LlmProviderKind? provider;
  final bool isStreaming;

  ChatMessage copyWith({
    String? content,
    bool? isStreaming,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      content: content ?? this.content,
      createdAt: createdAt,
      provider: provider,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}
