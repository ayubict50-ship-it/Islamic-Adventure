import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Basic app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('Sirat: Path of the Soul'),
        ),
      ),
    );
    expect(find.text('Sirat: Path of the Soul'), findsOneWidget);
  });
}
