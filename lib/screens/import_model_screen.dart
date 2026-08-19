import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';

import 'chat_screen.dart';

class _TypeOption {
  const _TypeOption(this.type, this.label);
  final ModelType type;
  final String label;
}

const _typeOptions = [
  _TypeOption(ModelType.general, 'General'),
  _TypeOption(ModelType.gemmaIt, 'Gemma'),
  _TypeOption(ModelType.qwen, 'Qwen 2.5'),
  _TypeOption(ModelType.qwen3, 'Qwen 3'),
  _TypeOption(ModelType.deepSeek, 'DeepSeek'),
  _TypeOption(ModelType.phi, 'Phi'),
];

class ImportModelScreen extends StatefulWidget {
  const ImportModelScreen({super.key});

  @override
  State<ImportModelScreen> createState() => _ImportModelScreenState();
}

class _ImportModelScreenState extends State<ImportModelScreen> {
  PlatformFile? _picked;
  ModelType _selectedType = ModelType.general;
  bool _isImporting = false;
  String? _error;

  Future<void> _pickFile() async {
    setState(() => _error = null);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['task', 'bin'],
      withData: false,
    );
    final file = result?.files.single;
    if (file == null || file.path == null) return;
    setState(() => _picked = file);
  }

  Future<void> _import() async {
    final file = _picked;
    if (file?.path == null) return;

    setState(() {
      _isImporting = true;
      _error = null;
    });

    try {
      final isBinary = file!.path!.toLowerCase().endsWith('.bin');
      await FlutterGemma.installModel(
        modelType: _selectedType,
        fileType: isBinary ? ModelFileType.binary : ModelFileType.task,
      ).fromFile(file.path!).install();

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ChatScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  String _formatSize(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb > 1024) return '${(mb / 1024).toStringAsFixed(2)} GB';
    return '${mb.toStringAsFixed(0)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final file = _picked;
    return Scaffold(
      appBar: AppBar(title: const Text('Import a model')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pick a .task or .bin model file already downloaded to this '
              'device (e.g. via a browser download, or copied over from a '
              'computer).',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isImporting ? null : _pickFile,
              icon: const Icon(Icons.folder_open),
              label: Text(file == null ? 'Choose file' : 'Choose a different file'),
            ),
            if (file != null) ...[
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(file.name),
                  subtitle: Text(_formatSize(file.size)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Model family', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              DropdownButtonFormField<ModelType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: _typeOptions
                    .map(
                      (o) => DropdownMenuItem(value: o.type, child: Text(o.label)),
                    )
                    .toList(),
                onChanged: _isImporting
                    ? null
                    : (value) {
                        if (value != null) setState(() => _selectedType = value);
                      },
              ),
              const SizedBox(height: 4),
              Text(
                "Not sure? Leave it on \"General\" — it only affects "
                'function-call/thinking formatting, not basic chat.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isImporting ? null : _import,
                child: _isImporting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Import and use this model'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                'Import failed:\n$_error',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
