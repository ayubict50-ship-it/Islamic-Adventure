import 'package:flutter_test/flutter_test.dart';
import 'package:sirat_path/main.dart'; // আপনার pubspec.yaml-এর 'name:' অনুযায়ী বদলে নিন

void main() {
  testWidgets('Sirat game renders start screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SiratActionGameApp());
    expect(find.text('Sirat: Path of the Soul'), findsOneWidget);
  });
}
