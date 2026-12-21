import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/repositories/book_repository.dart';

import 'screen.dart';

/// A customer with nothing on the shelf yet: the one the tour is offered to.
class NewCustomerBooks extends MockBookRepository {
  NewCustomerBooks() : super(clock: fixedClock);

  @override
  Future<List<Book>> shelf() async => const [];
}
