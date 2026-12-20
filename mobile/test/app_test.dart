import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'first run opens Welcome; the CTA opens the picker with the tour prompt',
    (tester) async {
      await tester.pumpWidget(const KeepsakeApp());
      await tester.pumpAndSettle();
      expect(find.text('Make your first book'), findsOneWidget);
      await tester.tap(find.byKey(const Key('welcome.start')));
      await tester.pumpAndSettle();
      expect(find.text('Quick tour?'), findsOneWidget);
      expect(find.text('Select Photos'), findsOneWidget);
    },
  );

  testWidgets('Home deep link shows the shelf', (tester) async {
    await tester.pumpWidget(
      KeepsakeApp(
        initialLocation: '/home',
        clock: () => DateTime(2026, 12, 12, 9),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your shelf'), findsOneWidget);
  });
}
