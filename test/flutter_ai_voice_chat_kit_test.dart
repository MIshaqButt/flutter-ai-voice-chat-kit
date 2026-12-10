import 'package:flutter/material.dart';
import 'package:flutter_ai_voice_chat_kit/flutter_ai_voice_chat_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('streams assistant tokens and finishes cleanly', () async {
    final controller = AiVoiceChatController(
      adapter: const DemoStreamingLlmAdapter(tokenDelay: Duration.zero),
    );

    await controller.sendMessage('Show me Flutter code');
    expect(controller.messages.length, 2);
    expect(controller.messages.first.role, ChatRole.user);
    expect(controller.messages.last.role, ChatRole.assistant);
    expect(controller.messages.last.isStreaming, isFalse);
    expect(controller.messages.last.content, contains('```dart'));

    controller.dispose();
  });

  testWidgets('AiVoiceChatView sends prompt and renders fenced code block with Copy button',
      (tester) async {
    final controller = AiVoiceChatController(
      adapter: const DemoStreamingLlmAdapter(tokenDelay: Duration.zero),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: Scaffold(body: AiVoiceChatView(controller: controller)),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('chat_prompt_field')),
      'Give me Flutter code',
    );
    await tester.tap(find.byKey(const Key('send_prompt_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('copy_code_button')), findsOneWidget);
    controller.dispose();
  });
}
