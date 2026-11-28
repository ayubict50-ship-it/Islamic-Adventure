import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_adventure/main.dart';

void main() {
  testWidgets('Sirat game home screen and journey flow smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SiratGameApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Sirat: Path of the Soul'), findsAtLeastNWidgets(1));

    final startButton = find.text('নতুন যাত্রা শুরু করুন');
    expect(startButton, findsOneWidget);

    await tester.ensureVisible(startButton);
    await tester.pump();

    await tester.tap(startButton, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Sirat: Path of the Soul'), findsAtLeastNWidgets(1));
  });
}
