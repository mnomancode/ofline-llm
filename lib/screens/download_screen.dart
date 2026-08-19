import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';

import '../models/curated_model.dart';
import 'chat_screen.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({required this.model, super.key});

  final CuratedModel model;

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  int _progress = 0;
  String? _error;
  bool _starting = true;
  CancelToken? _cancelToken;
  final _tokenController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAskForToken());
  }

  Future<void> _maybeAskForToken() async {
    if (!widget.model.requiresAuth) {
      _startDownload();
      return;
    }
    final token = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Hugging Face token required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This model is gated. Request access on its Hugging Face '
              'page, then paste a read token below.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenController,
              decoration: const InputDecoration(
                labelText: 'hf_...',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(_tokenController.text.trim()),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (token == null || token.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    _startDownload(token: token);
  }

  Future<void> _startDownload({String? token}) async {
    setState(() {
      _starting = false;
      _error = null;
      _progress = 0;
    });

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    try {
      await FlutterGemma.installModel(modelType: widget.model.modelType)
          .fromNetwork(widget.model.downloadUrl, token: token)
          .withCancelToken(cancelToken)
          .withProgress((progress) {
            if (mounted) setState(() => _progress = progress);
          })
          .install();

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ChatScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      if (CancelToken.isCancel(e)) {
        Navigator.of(context).pop();
        return;
      }
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Downloading ${widget.model.displayName}')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) ...[
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Download failed:\n$_error',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _startDownload(),
                  child: const Text('Retry'),
                ),
              ] else if (_starting) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text('Preparing…'),
              ] else ...[
                Text(
                  '$_progress%',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress / 100,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Keep the app open until this finishes.'),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: () =>
                      _cancelToken?.cancel('User cancelled download'),
                  child: const Text('Cancel'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
