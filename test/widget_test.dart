import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('Sirat game renders start screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SiratActionGameApp());
    expect(find.text('Sirat: Path of the Soul'), findsOneWidget);
  });
}
