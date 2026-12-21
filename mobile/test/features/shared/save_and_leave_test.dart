import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/local/device_store.dart';
import 'package:keepsake/features/cover/cover_screen.dart';
import 'package:keepsake/features/delivery/delivery_screen.dart';
import 'package:keepsake/features/home/home_screen.dart';
import 'package:keepsake/features/shared/save_and_leave.dart';
import 'package:keepsake/features/tour/tour_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a step saves, remembers itself and goes Home', (tester) async {
    final books = await figmaDraftRepo(tester);
    final device = MemoryDeviceStore();
    await pumpScreen(
      tester,
      const CoverScreen(),
      books: books,
      device: device,
      reduceMotion: true,
    );
    await _tap(tester, 'navBar.leave');
    expect(find.text('Leave for now?'), findsOneWidget);
    await _tap(tester, 'draft.leave.save');
    expect(find.text('stub:home'), findsOneWidget);

    late String id;
    await tester.runAsync(() async => id = (await books.currentDraft())!.id);
    expect(await ResumeStep.take(device, id), 'cover');
    expect(await ResumeStep.take(device, id), isNull, reason: 'taken once');
  });

  testWidgets('Continue keeps you on the step', (tester) async {
    await pumpScreen(
      tester,
      const DeliveryScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    await _tap(tester, 'navBar.leave');
    await _tap(tester, 'draft.leave.continue');
    expect(find.text('Delivery'), findsOneWidget);
  });

  testWidgets('the demo tour has no leave button', (tester) async {
    await pumpScreen(
      tester,
      const CoverScreen(),
      books: await figmaDraftRepo(tester),
      tour: TourController()..start(),
      reduceMotion: true,
    );
    expect(find.byKey(const Key('navBar.leave')), findsNothing);
  });

  testWidgets('the draft card reopens the step it was left at', (tester) async {
    for (final (saved, route) in [
      ('detty-december payment', 'payment'),
      ('other-book payment', 'yourBook'),
      (null, 'yourBook'),
    ]) {
      final device = MemoryDeviceStore();
      if (saved != null) device.values['draft.step'] = saved;
      await pumpScreen(
        tester,
        const HomeScreen(clock: fixedClock),
        device: device,
      );
      await _tap(tester, 'draftCard');
      expect(find.text('stub:$route'), findsOneWidget, reason: saved);
    }
  });
}
