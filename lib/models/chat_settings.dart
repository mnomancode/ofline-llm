/// Generation parameters for a chat session, plus the model's context size.
/// Mirrors flutter_gemma's own `createChat`/`getActiveModel` defaults so an
/// untouched settings screen behaves exactly like the SDK default.
class ChatSettings {
  const ChatSettings({
    this.temperature = 0.8,
    this.topK = 40,
    this.topP,
    this.contextSize = 1024,
    this.systemInstruction,
  });

  /// Higher = more random. 0 is closest to deterministic.
  final double temperature;

  /// Only the top K most likely tokens are considered at each step.
  final int topK;

  /// Nucleus sampling cutoff (0-1). Null disables it (SDK default).
  final double? topP;

  /// Max tokens the model can hold in context. Changing this reloads the
  /// model (it's fixed at load time), unlike the other fields.
  final int contextSize;

  final String? systemInstruction;

  static const contextSizeOptions = [512, 1024, 2048, 4096];

  ChatSettings copyWith({
    double? temperature,
    int? topK,
    double? topP,
    bool clearTopP = false,
    int? contextSize,
    String? systemInstruction,
    bool clearSystemInstruction = false,
  }) {
    return ChatSettings(
      temperature: temperature ?? this.temperature,
      topK: topK ?? this.topK,
      topP: clearTopP ? null : (topP ?? this.topP),
      contextSize: contextSize ?? this.contextSize,
      systemInstruction: clearSystemInstruction
          ? null
          : (systemInstruction ?? this.systemInstruction),
    );
  }
}
