import 'package:flutter/material.dart';
import 'package:flutter_ai_voice_chat_kit/flutter_ai_voice_chat_kit.dart';

void main() => runApp(const AiVoiceChatDemoApp());

class AiVoiceChatDemoApp extends StatefulWidget {
  const AiVoiceChatDemoApp({super.key});

  @override
  State<AiVoiceChatDemoApp> createState() => _AiVoiceChatDemoAppState();
}

class _AiVoiceChatDemoAppState extends State<AiVoiceChatDemoApp> {
  late final AiVoiceChatController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AiVoiceChatController(
      adapter: const DemoStreamingLlmAdapter(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Flutter AI Voice Chat Kit'),
          actions: [
            IconButton(
              tooltip: 'Clear chat',
              onPressed: _controller.clearHistory,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: AiVoiceChatView(controller: _controller),
      ),
    );
  }
}
