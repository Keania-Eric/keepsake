import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/utils/view_state.dart';
import 'package:keepsake/data/models/photo.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/photo_repository.dart';
import 'package:keepsake/features/picker/picker_view_model.dart';

import '../../helpers/screen.dart';

List<Photo> _many(int n) => [
  for (var i = 0; i < n; i++) Photo(id: 'p$i', asset: 'a$i'),
];

void main() {
  late MockBookRepository books;
  PickerViewModel vm0([List<Photo> initial = const []]) => PickerViewModel(
    photos: MockPhotoRepository(),
    books: books,
    initialSelection: initial,
  );

  setUp(() => books = MockBookRepository(clock: fixedClock));

  test('loads the 48-photo mock library', () async {
    final vm = vm0();
    await vm.load();
    expect((vm.state as Ready<List<Photo>>).data, hasLength(48));
  });

  test('toggle numbers photos in pick order and renumbers on removal', () {
    final vm = vm0();
    final [a, b, c] = MockData.library.take(3).toList();
    vm
      ..toggle(a)
      ..toggle(b)
      ..toggle(c);
    expect([vm.orderOf(a), vm.orderOf(b), vm.orderOf(c)], [1, 2, 3]);
    vm.toggle(a);
    expect([vm.orderOf(a), vm.orderOf(b), vm.orderOf(c)], [null, 1, 2]);
  });

  test('title follows the count', () {
    final vm = vm0();
    expect(vm.title, 'Select Photos');
    vm.toggle(MockData.library.first);
    expect(vm.title, '1 Photo Selected');
    vm.replaceSelection(MockData.figmaSelection());
    expect(vm.title, '34 Photos Selected');
  });

  test('Add needs at least 20 photos', () {
    final vm = vm0(_many(19));
    expect(vm.canAdd, isFalse);
    vm.toggle(const Photo(id: 'x', asset: 'x'));
    expect(vm.canAdd, isTrue);
  });

  test('stops at 60; picked photos can still be removed', () {
    final vm = vm0(_many(60));
    expect(vm.atLimit, isTrue);
    vm.toggle(const Photo(id: 'extra', asset: 'x'));
    expect(vm.count, 60);
    vm.toggle(const Photo(id: 'p0', asset: 'a0'));
    expect(vm.count, 59);
  });

  test('add starts a draft that becomes current', () async {
    final picked = MockData.figmaSelection();
    final vm = vm0(picked);
    final draft = await vm.add();
    expect(draft?.photoCount, 34);
    expect((await books.currentDraft())?.id, draft?.id);
    expect(draft?.photos.first, picked.first);
  });
}
