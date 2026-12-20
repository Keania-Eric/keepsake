import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/features/welcome/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

void main() {
  testWidgets('CTA opens the picker', (tester) async {
    await pumpScreen(tester, const WelcomeScreen());
    await tester.tap(find.byKey(const Key('welcome.start')));
    await tester.pumpAndSettle();
    expect(find.text('stub:pick'), findsOneWidget);
  });

  testWidgets('fits small and large phones at 1.3x text', (tester) async {
    await expectScreenFits(tester, const WelcomeScreen());
  });
}
