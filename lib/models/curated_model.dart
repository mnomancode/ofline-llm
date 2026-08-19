import 'package:flutter_gemma/flutter_gemma.dart';

/// A model offered in the picker. Sizes are approximate download sizes.
class CuratedModel {
  const CuratedModel({
    required this.displayName,
    required this.description,
    required this.modelType,
    required this.downloadUrl,
    required this.approxSizeMb,
    this.requiresAuth = false,
  });

  final String displayName;
  final String description;
  final ModelType modelType;
  final String downloadUrl;
  final int approxSizeMb;

  /// Gated on Hugging Face — needs a token with "Request Access" granted.
  final bool requiresAuth;

  /// Filename flutter_gemma will store the model under (used to check
  /// whether it's already installed and to uninstall it later).
  String get fileName => downloadUrl.split('/').last;

  static const List<CuratedModel> all = [
    CuratedModel(
      displayName: 'SmolLM 135M',
      description: 'Tiny and fast. Good for quick testing on any device.',
      modelType: ModelType.general,
      downloadUrl:
          'https://huggingface.co/litert-community/SmolLM-135M-Instruct/resolve/main/SmolLM-135M-Instruct_multi-prefill-seq_q8_ekv1280.task',
      approxSizeMb: 145,
    ),
    CuratedModel(
      displayName: 'Qwen 2.5 0.5B',
      description: 'Small multilingual chat model. Balanced speed/quality.',
      modelType: ModelType.qwen,
      downloadUrl:
          'https://huggingface.co/litert-community/Qwen2.5-0.5B-Instruct/resolve/main/Qwen2.5-0.5B-Instruct_multi-prefill-seq_q8_ekv1280.task',
      approxSizeMb: 530,
    ),
    CuratedModel(
      displayName: 'Qwen 2.5 1.5B',
      description: 'Stronger multilingual chat. Needs a beefier phone.',
      modelType: ModelType.qwen,
      downloadUrl:
          'https://huggingface.co/litert-community/Qwen2.5-1.5B-Instruct/resolve/main/Qwen2.5-1.5B-Instruct_multi-prefill-seq_q8_ekv4096.task',
      approxSizeMb: 1600,
    ),
    CuratedModel(
      displayName: 'Gemma 3 1B',
      description:
          "Google's Gemma 3. Requires a Hugging Face token with access granted on the model page.",
      modelType: ModelType.gemmaIt,
      downloadUrl:
          'https://huggingface.co/litert-community/Gemma3-1B-IT/resolve/main/gemma3-1b-it-int4.task',
      approxSizeMb: 550,
      requiresAuth: true,
    ),
    CuratedModel(
      displayName: 'DeepSeek R1 1.5B',
      description:
          'Reasoning-focused distilled model. Shows its step-by-step thinking.',
      modelType: ModelType.deepSeek,
      downloadUrl:
          'https://huggingface.co/litert-community/DeepSeek-R1-Distill-Qwen-1.5B/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B_multi-prefill-seq_q8_ekv1280.task',
      approxSizeMb: 1775,
    ),
    CuratedModel(
      displayName: 'Phi-4 Mini',
      description:
          "Microsoft's Phi-4. Strong reasoning and instruction following. Needs a capable phone and lots of free storage.",
      modelType: ModelType.general,
      downloadUrl:
          'https://huggingface.co/litert-community/Phi-4-mini-instruct/resolve/main/Phi-4-mini-instruct_multi-prefill-seq_q8_ekv1280.task',
      approxSizeMb: 3760,
    ),
  ];
}
