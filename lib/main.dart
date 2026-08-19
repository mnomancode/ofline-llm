import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma_mediapipe/flutter_gemma_mediapipe.dart';

import 'screens/model_picker_screen.dart';
import 'screens/chat_screen.dart';

/// Optional: pass with `flutter run --dart-define=HUGGINGFACE_TOKEN=hf_...`
/// Only needed for gated models (e.g. Gemma 3).
const _hfToken = String.fromEnvironment('HUGGINGFACE_TOKEN');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FlutterGemma.initialize(
    inferenceEngines: const [MediaPipeEngine()],
    huggingFaceToken: _hfToken.isNotEmpty ? _hfToken : null,
  );

  runApp(const OfflineLlmApp());
}

class OfflineLlmApp extends StatelessWidget {
  const OfflineLlmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline LLM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), useMaterial3: true),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const _StartupGate(),
    );
  }
}

/// Skips the model picker if a model is already installed and active from a
/// previous run, otherwise sends the user to pick one.
class _StartupGate extends StatelessWidget {
  const _StartupGate();

  @override
  Widget build(BuildContext context) {
    return FlutterGemma.hasActiveModel() ? const ChatScreen() : const ModelPickerScreen();
  }
}
