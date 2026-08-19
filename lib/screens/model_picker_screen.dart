import 'package:flutter/material.dart';

import '../models/curated_model.dart';
import 'download_screen.dart';
import 'import_model_screen.dart';

class ModelPickerScreen extends StatelessWidget {
  const ModelPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose a model'),
        actions: [
          IconButton(
            tooltip: 'Import a model from this device',
            icon: const Icon(Icons.file_open_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ImportModelScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: CuratedModel.all.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == CuratedModel.all.length) {
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const Icon(Icons.file_open_outlined),
                title: const Text(
                  'Import a model already on this device',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Pick a .task or .bin file from storage'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ImportModelScreen()),
                  );
                },
              ),
            );
          }
          final model = CuratedModel.all[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Text(
                model.displayName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(model.description),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Chip(
                          label: Text('~${model.approxSizeMb} MB'),
                          visualDensity: VisualDensity.compact,
                        ),
                        if (model.requiresAuth) ...[
                          const SizedBox(width: 8),
                          const Chip(
                            label: Text('Needs HF token'),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              trailing: const Icon(Icons.download_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DownloadScreen(model: model),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
