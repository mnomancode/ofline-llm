import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';

import '../models/chat_settings.dart';
import 'chat_settings_screen.dart';
import 'model_picker_screen.dart';

class _ChatMessage {
  _ChatMessage({required this.text, required this.isUser});

  String text;
  final bool isUser;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messages = <_ChatMessage>[];
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  InferenceModel? _model;
  InferenceChat? _chat;
  bool _isLoadingModel = true;
  bool _isGenerating = false;
  String? _loadError;
  ChatSettings _settings = const ChatSettings();

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      final model = await FlutterGemma.getActiveModel(
        maxTokens: _settings.contextSize,
      );
      final chat = await model.createChat(
        temperature: _settings.temperature,
        topK: _settings.topK,
        topP: _settings.topP,
        systemInstruction: _settings.systemInstruction,
      );
      if (!mounted) return;
      setState(() {
        _model = model;
        _chat = chat;
        _isLoadingModel = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _isLoadingModel = false;
      });
    }
  }

  Future<void> _openSettings() async {
    final result = await Navigator.of(context).push<ChatSettings>(
      MaterialPageRoute(
        builder: (_) => ChatSettingsScreen(initial: _settings),
      ),
    );
    if (result == null || !mounted) return;

    final needsFullReload = result.contextSize != _settings.contextSize;
    setState(() {
      _settings = result;
      _messages.clear();
      _isLoadingModel = true;
      _loadError = null;
    });

    if (needsFullReload) {
      await _model?.close();
      _model = null;
      _chat = null;
      await _loadModel();
    } else {
      try {
        await _chat?.session.close();
        final chat = await _model!.createChat(
          temperature: _settings.temperature,
          topK: _settings.topK,
          topP: _settings.topP,
          systemInstruction: _settings.systemInstruction,
        );
        if (!mounted) return;
        setState(() {
          _chat = chat;
          _isLoadingModel = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _loadError = e.toString();
          _isLoadingModel = false;
        });
      }
    }
  }

  Future<void> _send() async {
    final text = _inputController.text.trim();
    final chat = _chat;
    if (text.isEmpty || chat == null || _isGenerating) return;

    _inputController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _messages.add(_ChatMessage(text: '', isUser: false));
      _isGenerating = true;
    });
    _scrollToBottom();

    try {
      await chat.addQueryChunk(Message.text(text: text, isUser: true));
      await for (final response in chat.generateChatResponseAsync()) {
        if (response is TextResponse) {
          setState(() => _messages.last.text += response.token);
          _scrollToBottom();
        }
      }
    } catch (e) {
      setState(() => _messages.last.text = 'Error: $e');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _changeModel() async {
    await _model?.close();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ModelPickerScreen()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _model?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeModelName = FlutterGemma.activeModelSpec?.name;
    return Scaffold(
      appBar: AppBar(
        title: Text(activeModelName ?? 'Chat'),
        actions: [
          IconButton(
            tooltip: 'Chat settings',
            icon: const Icon(Icons.tune),
            onPressed: _isLoadingModel ? null : _openSettings,
          ),
          IconButton(
            tooltip: 'Change model',
            icon: const Icon(Icons.swap_horiz),
            onPressed: _changeModel,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoadingModel
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
            ? _ErrorView(error: _loadError!, onRetry: _changeModel)
            : Column(
                children: [
                  Expanded(
                    child: _messages.isEmpty
                        ? const _EmptyChatHint()
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(12),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) =>
                                _MessageBubble(message: _messages[index]),
                          ),
                  ),
                  _Composer(
                    controller: _inputController,
                    enabled: !_isGenerating,
                    onSend: _send,
                  ),
                ],
              ),
      ),
    );
  }
}

class _EmptyChatHint extends StatelessWidget {
  const _EmptyChatHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Say something — this model runs entirely on your device, '
          'no internet required.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Could not load the model:\n$error', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Choose a different model'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message.text.isEmpty ? '…' : message.text,
          style: TextStyle(
            color: isUser ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: const InputDecoration(
                hintText: 'Message',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: enabled ? onSend : null,
            icon: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}
