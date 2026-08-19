import 'package:flutter/material.dart';

import '../models/chat_settings.dart';

/// Returns the edited settings via Navigator.pop, or null if the user backed
/// out without saving.
class ChatSettingsScreen extends StatefulWidget {
  const ChatSettingsScreen({required this.initial, super.key});

  final ChatSettings initial;

  @override
  State<ChatSettingsScreen> createState() => _ChatSettingsScreenState();
}

class _ChatSettingsScreenState extends State<ChatSettingsScreen> {
  late double _temperature = widget.initial.temperature;
  late int _topK = widget.initial.topK;
  late bool _topPEnabled = widget.initial.topP != null;
  late double _topP = widget.initial.topP ?? 0.95;
  late int _contextSize = widget.initial.contextSize;
  late final _systemController = TextEditingController(
    text: widget.initial.systemInstruction,
  );

  void _save() {
    Navigator.of(context).pop(
      ChatSettings(
        temperature: _temperature,
        topK: _topK,
        topP: _topPEnabled ? _topP : null,
        contextSize: _contextSize,
        systemInstruction: _systemController.text.trim().isEmpty
            ? null
            : _systemController.text.trim(),
      ),
    );
  }

  void _resetToDefaults() {
    const d = ChatSettings();
    setState(() {
      _temperature = d.temperature;
      _topK = d.topK;
      _topPEnabled = d.topP != null;
      _topP = d.topP ?? 0.95;
      _contextSize = d.contextSize;
      _systemController.text = d.systemInstruction ?? '';
    });
  }

  @override
  void dispose() {
    _systemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat settings'),
        actions: [
          IconButton(
            tooltip: 'Reset to defaults',
            icon: const Icon(Icons.restart_alt),
            onPressed: _resetToDefaults,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionLabel('Temperature: ${_temperature.toStringAsFixed(2)}'),
          const Text(
            'Higher = more varied/creative. Lower = more focused/repeatable.',
            style: TextStyle(color: Colors.grey),
          ),
          Slider(
            value: _temperature,
            min: 0,
            max: 2,
            divisions: 40,
            label: _temperature.toStringAsFixed(2),
            onChanged: (v) => setState(() => _temperature = v),
          ),
          const SizedBox(height: 12),

          _SectionLabel('Top-K: $_topK'),
          const Text(
            'Only the K most likely next words are considered. Lower = safer, '
            'more deterministic.',
            style: TextStyle(color: Colors.grey),
          ),
          Slider(
            value: _topK.toDouble(),
            min: 1,
            max: 100,
            divisions: 99,
            label: '$_topK',
            onChanged: (v) => setState(() => _topK = v.round()),
          ),
          const SizedBox(height: 12),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Top-P (nucleus sampling)'),
            subtitle: const Text('Off uses the model runtime default.'),
            value: _topPEnabled,
            onChanged: (v) => setState(() => _topPEnabled = v),
          ),
          if (_topPEnabled) ...[
            _SectionLabel('Top-P: ${_topP.toStringAsFixed(2)}'),
            Slider(
              value: _topP,
              min: 0.05,
              max: 1,
              divisions: 19,
              label: _topP.toStringAsFixed(2),
              onChanged: (v) => setState(() => _topP = v),
            ),
          ],
          const SizedBox(height: 12),

          _SectionLabel('Context size'),
          const Text(
            'Max tokens the model can remember. Bigger uses more RAM and '
            'reloads the model.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: ChatSettings.contextSizeOptions
                .map((s) => ButtonSegment(value: s, label: Text('$s')))
                .toList(),
            selected: {_contextSize},
            onSelectionChanged: (selection) =>
                setState(() => _contextSize = selection.first),
          ),
          const SizedBox(height: 20),

          _SectionLabel('System instruction (optional)'),
          const SizedBox(height: 8),
          TextField(
            controller: _systemController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'e.g. "Answer concisely, in bullet points."',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 28),

          FilledButton(
            onPressed: _save,
            child: const Text('Apply — resets current conversation'),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }
}
