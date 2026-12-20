import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/widgets/app_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

void main() {
  testWidgets('showAppSheet opens with a grabber and closes on scrim tap', (
    tester,
  ) async {
    await pumpGolden(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: GestureDetector(
              onTap: () => showAppSheet<void>(
                context: context,
                builder: (_) => const Text('Sheet body'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet body'), findsOneWidget);
    expect(find.byKey(const Key('sheet.grabber')), findsOneWidget);

    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(find.text('Sheet body'), findsNothing);
  });
}
