import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_adventure/main.dart';

void main() {
  testWidgets('Sirat game home screen and journey flow smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SiratGameApp());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Sirat: Path of the Soul'), findsAtLeastNWidgets(1));
    expect(find.text('নতুন যাত্রা শুরু করুন'), findsOneWidget);

    await tester.tap(find.text('নতুন যাত্রা শুরু করুন'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('আপনার সিদ্ধান্ত বেছে নিন:'), findsOneWidget);
  });
}
