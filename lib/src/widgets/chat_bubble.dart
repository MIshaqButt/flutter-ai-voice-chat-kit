import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models.dart';

class AiChatBubble extends StatelessWidget {
  const AiChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final segments = _parseSegments(message.content);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 640),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF0EA5E9) : const Color(0xFF131B2E),
          borderRadius: BorderRadius.circular(18),
          border: isUser ? null : Border.all(color: const Color(0xFF24324D)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final segment in segments)
              if (segment.isCode)
                _CodeBlockCard(code: segment.text, language: segment.language)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: SelectableText(
                    segment.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : const Color(0xFFE2E8F0),
                      fontSize: 14.5,
                      height: 1.45,
                    ),
                  ),
                ),
            if (message.isStreaming)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<_Segment> _parseSegments(String text) {
    final regex = RegExp(r'```(\w*)\n([\s\S]*?)```');
    final segments = <_Segment>[];
    var cursor = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > cursor) {
        final plain = text.substring(cursor, match.start).trim();
        if (plain.isNotEmpty) segments.add(_Segment(text: plain));
      }
      segments.add(
        _Segment(
          text: match.group(2)?.trimRight() ?? '',
          isCode: true,
          language: match.group(1) ?? 'code',
        ),
      );
      cursor = match.end;
    }

    if (cursor < text.length) {
      final tail = text.substring(cursor).trim();
      if (tail.isNotEmpty) segments.add(_Segment(text: tail));
    }

    return segments.isEmpty ? [_Segment(text: text)] : segments;
  }
}

class _Segment {
  const _Segment({required this.text, this.isCode = false, this.language = ''});
  final String text;
  final bool isCode;
  final String language;
}

class _CodeBlockCard extends StatelessWidget {
  const _CodeBlockCard({required this.code, required this.language});

  final String code;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF070C18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  language.isEmpty ? 'code' : language,
                  style: const TextStyle(
                    color: Color(0xFF7DD3FC),
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
                InkWell(
                  key: const Key('copy_code_button'),
                  onTap: () => Clipboard.setData(ClipboardData(text: code)),
                  child: const Row(
                    children: [
                      Icon(Icons.copy, size: 14, color: Colors.white70),
                      SizedBox(width: 4),
                      Text('Copy', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SelectableText(
              code,
              style: const TextStyle(
                color: Color(0xFF93C5FD),
                fontSize: 13,
                fontFamily: 'monospace',
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
