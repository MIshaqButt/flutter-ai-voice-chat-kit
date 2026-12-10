# flutter-ai-voice-chat-kit (`v1.0.0`)

[![CI](https://github.com/MIshaqButt/flutter-ai-voice-chat-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/MIshaqButt/flutter-ai-voice-chat-kit/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-cyan.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.19+-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Zero Third-Party Deps](https://img.shields.io/badge/Runtime_Deps-0-8B5CF6)](pubspec.yaml)

A **multi-LLM (Gemini / OpenAI / Claude BYOK + zero-API-key demo) Flutter AI & Voice Chat UI Kit** with token-by-token streaming, fenced code blocks with 1-tap **Copy**, stop-generation controls, and pluggable voice-to-text input.

---

## Architecture

```mermaid
flowchart LR
    UI["AiVoiceChatView<br/>(Mic + Prompt + Stop)"] --> Ctrl["AiVoiceChatController<br/>(ChangeNotifier)"]
    Ctrl --> LLM["LlmProviderAdapter<br/>(Demo / Gemini / OpenAI / Claude)"]
    Ctrl --> Voice["VoiceInputAdapter<br/>(Demo / speech_to_text)"]
    LLM -->|Stream<String>| Bubble["AiChatBubble<br/>(Markdown + Code Copy Card)"]
```

---

## Quick Start

```bash
git clone https://github.com/MIshaqButt/flutter-ai-voice-chat-kit.git
cd flutter-ai-voice-chat-kit
flutter pub get
flutter analyze && flutter test
```

---

## Author

Built by **Muhammad Ishaq Butt** — Senior Mobile Application Engineer (39+ published iOS & Android apps).

- Portfolio: https://mishaqbutt-portfolio.vercel.app
- GitHub: https://github.com/MIshaqButt
- LinkedIn: https://www.linkedin.com/in/mishaqbutt/
- Medium: https://medium.com/@ishaq.info1
