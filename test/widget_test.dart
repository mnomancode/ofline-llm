import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:offline_llm/models/curated_model.dart';
import 'package:offline_llm/screens/model_picker_screen.dart';

void main() {
  testWidgets('Model picker lists the curated models', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ModelPickerScreen()),
    );

    for (final model in CuratedModel.all) {
      await tester.scrollUntilVisible(find.text(model.displayName), 200);
      expect(find.text(model.displayName), findsOneWidget);
    }
  });
}
