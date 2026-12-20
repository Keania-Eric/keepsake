import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/utils/assets.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/building/building_screen.dart';
import 'package:keepsake/features/building/widgets/book_assembly.dart';
import 'package:keepsake/features/building/widgets/book_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

BookSlot _photo(int i) => (photo: AppImages.demoPhoto(i), drop: 1.0);

/// 04 at Figma's three moments (photo 9, 17 and 31 of 34), with the book
/// frozen in the pose each frame shows.
void main() {
  for (final (name, placed, pose) in [
    (
      '04_building_your_book_start',
      8,
      const BookPose(
        left: emptySlot,
        right: [emptySlot, emptySlot],
        caption: 'Landmark Beach, 20 Dec',
        turn: 0.84,
        leafFront: [emptySlot, emptySlot],
        fill: 8 / 34,
      ),
    ),
    (
      '04_building_your_book_middle',
      16,
      BookPose(
        left: _photo(6),
        right: [_photo(3), emptySlot],
        caption: 'Friendsmas, Ikoyi',
        fill: 16 / 34,
      ),
    ),
    (
      '04_building_your_book_near_end',
      30,
      BookPose(
        left: _photo(9),
        right: const [emptySlot, emptySlot],
        caption: 'Flytime Fest night',
        turn: 0.4,
        leafFront: const [emptySlot, emptySlot],
        fill: 30 / 34,
      ),
    ),
  ]) {
    testWidgets(name, (tester) async {
      final books = MockBookRepository(clock: fixedClock);
      await tester.runAsync(() => books.startDraft(MockData.figmaSelection()));
      await pumpScreen(
        tester,
        BuildingScreen(frozenAt: placed, frozenPose: pose),
        books: books,
        reduceMotion: true,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
