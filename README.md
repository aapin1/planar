# SpecArchitect

SpecArchitect is an AI-powered tool that transforms vague app ideas into detailed technical specifications. Simply speak or type your app idea, and let the AI generate a comprehensive technical blueprint that you can use with coding agents like Windsurf/Cursor.

## Features

- **Intuitive Interface**: Clean, minimalist design with a "Deep Space Future" theme
- **Voice Input**: Speak your app idea (coming soon)
- **Text Input**: Type your app idea in a sleek glassmorphic text field
- **AI Processing**: Watch as the AI analyzes your idea with animated progress indicators
- **Detailed Output**: Receive a comprehensive technical specification in Markdown format
- **Tech Stack Suggestions**: Get recommendations for technologies based on your app idea
- **Copy to Clipboard**: Easily copy the entire specification with one click

## Tech Stack

- **Framework**: Flutter (Web Target)
- **State Management**: Flutter Riverpod (Annotation based)
- **Routing**: GoRouter
- **Styling**: Google Fonts, Glassmorphism design language
- **Architecture**: Feature-first folder structure (Layered architecture: Presentation, Domain, Data)

## Design System

- **Theme**: "Deep Space Future"
  - **Background**: Deep Midnight Blue (`#050511`) to Void Black gradient
  - **Primary Accent**: Electric Cyan (`#00F0FF`)
  - **Secondary Accent**: Neon Purple (`#BC13FE`)
  - **Surface**: Glassmorphism (White with 5-10% opacity, blur effect)
- **Typography**: 'Inter' for UI, 'JetBrains Mono' for code blocks
- **Vibe**: Minimalist, clean, high-performance. Like Linear.app or Perplexity

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── routing/
│   │   └── app_router.dart
│   └── theme/
│       ├── app_colors.dart
│       ├── app_theme.dart
│       └── app_typography.dart
├── features/
│   ├── home/
│   │   ├── domain/
│   │   │   ├── generation_provider.dart
│   │   │   └── generation_state.dart
│   │   └── presentation/
│   │       ├── home_screen.dart
│   │       └── widgets/
│   │           ├── breathing_action_button.dart
│   │           ├── glass_container.dart
│   │           └── glass_text_field.dart
│   └── result/
│       └── presentation/
│           ├── result_screen.dart
│           └── widgets/
│               ├── copy_button.dart
│               └── tech_stack_chip.dart
├── services/
│   └── mock_ai_service.dart
└── main.dart
```

## Getting Started

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter pub run build_runner build --delete-conflicting-outputs` to generate code
4. Run `flutter run -d chrome` to launch the application in Chrome

## Note

This is currently a frontend-only implementation with a mock AI service that returns hardcoded responses. In a production environment, you would integrate with an actual AI service using API keys.

## Future Enhancements

- Voice input implementation
- User accounts and saved specifications
- Export options (PDF, Word, etc.)
- Custom themes
- Mobile app version
