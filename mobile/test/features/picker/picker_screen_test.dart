import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/local/device_store.dart';
import 'package:keepsake/data/models/photo.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/photo_repository.dart';
import 'package:keepsake/features/picker/picker_screen.dart';
import 'package:keepsake/features/tour/tour_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/new_customer.dart';
import '../../helpers/screen.dart';

Finder _tile(int i) => find.byKey(Key('picker.tile.photo-${i + 1}'));

class _Library extends MockPhotoRepository {
  int asked = 0;

  @override
  Future<List<Photo>> recent() {
    asked++;
    return super.recent();
  }
}

void main() {
  testWidgets('tour prompt: No thanks declines and shows the picker', (
    tester,
  ) async {
    final tour = TourController();
    final library = _Library();
    final device = MemoryDeviceStore();
    await pumpScreen(
      tester,
      const PickerScreen(),
      tour: tour,
      photos: library,
      books: NewCustomerBooks(),
      device: device,
    );
    expect(find.text('Quick tour?'), findsOneWidget);
    expect(find.byKey(const Key('picker.loading')), findsOneWidget);
    // No photo-access prompt under the tour prompt.
    expect(library.asked, 0);
    await tester.tap(find.text('No thanks'));
    await tester.pumpAndSettle();
    await tester.pump(); // the library load that follows the close
    await tester.pumpAndSettle();
    expect(library.asked, 1);
    expect(find.byKey(const Key('picker.grid')), findsOneWidget);
    expect(find.text('Quick tour?'), findsNothing);
    expect(tour.answered, isTrue);
    expect(tour.active, isFalse);
    expect(find.text('Select Photos'), findsOneWidget);
    expect(device.values['tour.answered'], isNotNull);
  });

  testWidgets('no tour prompt once answered, or with books on the shelf', (
    tester,
  ) async {
    for (final (books, device) in [
      (NewCustomerBooks(), MemoryDeviceStore()..values['tour.answered'] = '1'),
      (null, MemoryDeviceStore()),
    ]) {
      final library = _Library();
      await pumpScreen(
        tester,
        const PickerScreen(),
        photos: library,
        books: books,
        device: device,
      );
      expect(find.text('Quick tour?'), findsNothing);
      expect(library.asked, 1);
      expect(find.byKey(const Key('picker.grid')), findsOneWidget);
    }
  });

  testWidgets('tour prompt: Show me around starts the demo selection', (
    tester,
  ) async {
    final tour = TourController();
    final library = _Library();
    await pumpScreen(
      tester,
      const PickerScreen(),
      tour: tour,
      photos: library,
      books: NewCustomerBooks(),
      reduceMotion: true,
    );
    await tester.tap(find.text('Show me around'));
    await tester.pumpAndSettle();
    expect(tour.active, isTrue);
    expect(library.asked, 0);
    expect(find.text('34 Photos Selected'), findsOneWidget);
  });

  testWidgets('tapping tiles numbers them in order', (tester) async {
    await pumpScreen(tester, const PickerScreen(showTourPrompt: false));
    await tester.tap(_tile(2));
    await tester.tap(_tile(0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _tile(2), matching: find.text('1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _tile(0), matching: find.text('2')),
      findsOneWidget,
    );
    expect(find.text('2 Photos Selected'), findsOneWidget);
    await tester.tap(_tile(2));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _tile(0), matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('Add is disabled under 20, then opens building', (tester) async {
    await pumpScreen(
      tester,
      PickerScreen(
        showTourPrompt: false,
        initialSelection: MockData.library.take(19).toList(),
      ),
      auth: MockAuthRepository(user: MockData.account()),
    );
    await tester.tap(find.byKey(const Key('picker.add')));
    await tester.pumpAndSettle();
    expect(find.text('stub:building'), findsNothing);
    await tester.tap(_tile(20));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('picker.add')));
    await tester.pumpAndSettle();
    expect(find.text('stub:building'), findsOneWidget);
  });

  testWidgets('Collections tab shows the empty note', (tester) async {
    await pumpScreen(tester, const PickerScreen(showTourPrompt: false));
    await tester.tap(find.byKey(const Key('picker.tab.collections')));
    await tester.pumpAndSettle();
    expect(find.textContaining('No collections yet'), findsOneWidget);
    expect(find.byKey(const Key('picker.grid')), findsNothing);
  });

  testWidgets('fits small and large phones at 1.3x text', (tester) async {
    await expectScreenFits(tester, const PickerScreen());
    await expectScreenFits(
      tester,
      PickerScreen(
        showTourPrompt: false,
        initialSelection: MockData.figmaSelection(),
      ),
    );
  });
}
