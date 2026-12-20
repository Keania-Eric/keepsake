import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/widgets/app_nav_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

void main() {
  testWidgets('back button fires and is labelled', (tester) async {
    var back = 0;
    await pumpComponent(
      tester,
      AppNavBar(title: 'Your book', onLeading: () => back++),
    );
    expect(find.text('Your book'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    await tester.tap(find.byKey(const Key('navBar.leading')));
    expect(back, 1);
    expect(tester.getSize(find.byType(AppNavBar)).height, 44);
  });

  testWidgets('close variant and trailing action', (tester) async {
    var help = 0;
    await pumpComponent(
      tester,
      AppNavBar(
        title: 'Edition No. 005',
        leading: AppNavLeading.close,
        onLeading: () {},
        trailing: AppNavAction(label: 'Help', onTap: () => help++),
      ),
    );
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    await tester.tap(find.text('Help'));
    expect(help, 1);
  });

  testWidgets('long titles ellipsize without overflow', (tester) async {
    await expectComponentFits(
      tester,
      AppNavBar(
        title: 'A very long book title that will not fit on small phones',
        onLeading: () {},
        trailing: AppNavAction(label: 'Done', emphasized: true, onTap: () {}),
      ),
    );
  });
}
