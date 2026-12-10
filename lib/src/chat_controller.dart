import 'dart:async';
import 'package:flutter/foundation.dart';
import 'llm_adapter.dart';
import 'models.dart';

class AiVoiceChatController extends ChangeNotifier {
  AiVoiceChatController({
    required LlmProviderAdapter adapter,
    this.voiceAdapter = const DemoVoiceInputAdapter(),
    List<ChatMessage>? initialMessages,
  })  : _adapter = adapter,
        _messages = List<ChatMessage>.from(initialMessages ?? const []);

  LlmProviderAdapter _adapter;
  final VoiceInputAdapter voiceAdapter;
  final List<ChatMessage> _messages;

  StreamSubscription<String>? _activeStream;
  bool _isStreaming = false;
  bool _isListening = false;
  int _idCounter = 0;

  LlmProviderAdapter get adapter => _adapter;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isStreaming => _isStreaming;
  bool get isListening => _isListening;

  void setAdapter(LlmProviderAdapter next) {
    _adapter = next;
    notifyListeners();
  }

  void clearHistory() {
    stopStreaming();
    _messages.clear();
    notifyListeners();
  }

  void stopStreaming() {
    _activeStream?.cancel();
    _activeStream = null;
    if (_isStreaming) {
      _isStreaming = false;
      if (_messages.isNotEmpty && _messages.last.isStreaming) {
        _messages[_messages.length - 1] =
            _messages.last.copyWith(isStreaming: false);
      }
      notifyListeners();
    }
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    stopStreaming();

    final userMsg = ChatMessage(
      id: 'msg-${++_idCounter}',
      role: ChatRole.user,
      content: text,
      createdAt: DateTime.now(),
    );
    _messages.add(userMsg);

    final assistantId = 'msg-${++_idCounter}';
    _messages.add(
      ChatMessage(
        id: assistantId,
        role: ChatRole.assistant,
        content: '',
        createdAt: DateTime.now(),
        provider: _adapter.kind,
        isStreaming: true,
      ),
    );
    _isStreaming = true;
    notifyListeners();

    final completer = Completer<void>();
    final buffer = StringBuffer();

    _activeStream = _adapter
        .streamCompletion(history: List.unmodifiable(_messages), prompt: text)
        .listen(
      (chunk) {
        buffer.write(chunk);
        final idx = _messages.indexWhere((m) => m.id == assistantId);
        if (idx != -1) {
          _messages[idx] = _messages[idx].copyWith(content: buffer.toString());
          notifyListeners();
        }
      },
      onError: (Object err) {
        final idx = _messages.indexWhere((m) => m.id == assistantId);
        if (idx != -1) {
          _messages[idx] = _messages[idx].copyWith(
            content: 'Error: $err',
            isStreaming: false,
          );
        }
        _isStreaming = false;
        _activeStream = null;
        notifyListeners();
        if (!completer.isCompleted) completer.complete();
      },
      onDone: () {
        final idx = _messages.indexWhere((m) => m.id == assistantId);
        if (idx != -1) {
          _messages[idx] = _messages[idx].copyWith(isStreaming: false);
        }
        _isStreaming = false;
        _activeStream = null;
        notifyListeners();
        if (!completer.isCompleted) completer.complete();
      },
    );

    return completer.future;
  }

  Future<String?> captureVoiceAndSend() async {
    if (_isListening) return null;
    _isListening = true;
    notifyListeners();

    try {
      final transcript = await voiceAdapter.captureTranscript();
      if (transcript != null && transcript.trim().isNotEmpty) {
        await sendMessage(transcript);
      }
      return transcript;
    } finally {
      _isListening = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _activeStream?.cancel();
    super.dispose();
  }
}
