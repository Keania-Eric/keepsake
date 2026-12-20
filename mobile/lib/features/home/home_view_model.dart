import 'package:flutter/foundation.dart';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/order.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/order_repository.dart';

/// Everything Home shows once loaded.
@immutable
class HomeData {
  const HomeData({required this.shelf, this.draft, this.order});

  /// All books in shelf order (the draft stands last).
  final List<Book> shelf;
  final Book? draft;
  final Order? order;

  int get printedCount => shelf.where((b) => b.edition != null).length;
}

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._books,
    required this._orders,
    required this._auth,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final BookRepository _books;
  final OrderRepository _orders;
  final AuthRepository _auth;

  /// Signed-in account (I8), or null when signed out (02).
  User? _user;
  User? get user => _user;

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// I9 · Sign out: the shelf stays, the avatar goes.
  Future<void> signOut() async {
    await _auth.signOut();
    _user = null;
    notifyListeners();
  }

  final DateTime Function() _clock;

  ViewState<HomeData> _state = const Loading();
  ViewState<HomeData> get state => _state;

  DateTime get now => _clock();

  Future<void> load() async {
    _state = const Loading();
    notifyListeners();
    try {
      final (shelf, draft, order, user) = await (
        _books.shelf(),
        _books.currentDraft(),
        _orders.activeOrder(),
        _auth.currentUser(),
      ).wait;
      _user = user;
      _state = shelf.isEmpty && draft == null
          ? const Empty()
          : Ready(HomeData(shelf: shelf, draft: draft, order: order));
    } on Object {
      _state = const Failed('We couldn’t load your shelf.');
    }
    notifyListeners();
  }
}
