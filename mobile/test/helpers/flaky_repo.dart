import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/repositories/book_repository.dart';

import 'screen.dart';

/// Fails [failures] times to load the draft, then behaves like the mock.
class FlakyRepo extends MockBookRepository {
  FlakyRepo({required this.failures}) : super(clock: fixedClock);

  int failures;

  @override
  Future<Book?> currentDraft() async {
    if (failures > 0) {
      failures--;
      throw StateError('offline');
    }
    return super.currentDraft();
  }
}
