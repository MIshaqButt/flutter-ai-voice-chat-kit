import 'package:flutter/material.dart';
import '../chat_controller.dart';
import 'chat_bubble.dart';

class AiVoiceChatView extends StatefulWidget {
  const AiVoiceChatView({
    super.key,
    required this.controller,
    this.hintText = 'Ask Gemini, OpenAI, or Claude...',
  });

  final AiVoiceChatController controller;
  final String hintText;

  @override
  State<AiVoiceChatView> createState() => _AiVoiceChatViewState();
}

class _AiVoiceChatViewState extends State<AiVoiceChatView> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    widget.controller.sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final messages = widget.controller.messages;
        return Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? const Center(
                      child: Text(
                        'Start a conversation or tap the mic to speak',
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      itemCount: messages.length,
                      itemBuilder: (_, i) => AiChatBubble(message: messages[i]),
                    ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: const BoxDecoration(
                  color: Color(0xFF0B1120),
                  border: Border(top: BorderSide(color: Color(0xFF1E293B))),
                ),
                child: Row(
                  children: [
                    IconButton(
                      key: const Key('voice_mic_button'),
                      tooltip: 'Voice input',
                      onPressed: widget.controller.isListening
                          ? null
                          : widget.controller.captureVoiceAndSend,
                      icon: Icon(
                        widget.controller.isListening ? Icons.graphic_eq : Icons.mic,
                        color: const Color(0xFF38BDF8),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        key: const Key('chat_prompt_field'),
                        controller: _textController,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: widget.hintText,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (widget.controller.isStreaming)
                      IconButton(
                        key: const Key('stop_stream_button'),
                        onPressed: widget.controller.stopStreaming,
                        icon: const Icon(Icons.stop_circle, color: Color(0xFFF43F5E)),
                      )
                    else
                      IconButton(
                        key: const Key('send_prompt_button'),
                        onPressed: _submit,
                        icon: const Icon(Icons.send_rounded, color: Color(0xFF38BDF8)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
