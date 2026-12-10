import 'dart:async';
import 'models.dart';

/// Pluggable LLM streaming contract for Gemini, OpenAI, Claude, or local models.
abstract class LlmProviderAdapter {
  LlmProviderKind get kind;
  String get displayName;

  Stream<String> streamCompletion({
    required List<ChatMessage> history,
    required String prompt,
  });
}

/// Zero-API-key deterministic streaming adapter for instant demos & widget tests.
class DemoStreamingLlmAdapter implements LlmProviderAdapter {
  const DemoStreamingLlmAdapter({
    this.kind = LlmProviderKind.demo,
    this.displayName = 'Local Demo (Zero-Key)',
    this.tokenDelay = const Duration(milliseconds: 18),
  });

  @override
  final LlmProviderKind kind;

  @override
  final String displayName;

  final Duration tokenDelay;

  @override
  Stream<String> streamCompletion({
    required List<ChatMessage> history,
    required String prompt,
  }) async* {
    final lower = prompt.toLowerCase();
    final response = lower.contains('code') || lower.contains('flutter')
        ? 'Here is a clean Flutter streaming snippet for **$prompt**:\n\n'
            '```dart\n'
            'final controller = AiVoiceChatController(\n'
            '  adapter: const DemoStreamingLlmAdapter(),\n'
            ');\n'
            'await controller.sendMessage("Build a BLoC screen");\n'
            '```\n\n'
            'Swap `DemoStreamingLlmAdapter` with your Gemini, OpenAI, or Claude BYOK adapter in 1 line.'
        : 'Streaming response from **$displayName** for: "$prompt".\n\n'
            'This kit supports token-by-token streaming, fenced code blocks with 1-tap copy, and voice-to-text input.';

    final words = response.split(' ');
    for (var i = 0; i < words.length; i++) {
      if (tokenDelay > Duration.zero) {
        await Future<void>.delayed(tokenDelay);
      }
      yield i == 0 ? words[i] : ' ${words[i]}';
    }
  }
}

/// Pluggable voice-to-text contract (wire `speech_to_text` in production).
abstract class VoiceInputAdapter {
  Future<String?> captureTranscript();
}

class DemoVoiceInputAdapter implements VoiceInputAdapter {
  const DemoVoiceInputAdapter({
    this.sampleTranscript = 'Show me a Flutter code example for streaming AI chat',
  });

  final String sampleTranscript;

  @override
  Future<String?> captureTranscript() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return sampleTranscript;
  }
}
