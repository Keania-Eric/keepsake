import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/theme/app_motion.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/view_state.dart';
import '../../data/api/api_client.dart';
import '../../data/models/book.dart';
import '../../data/models/checkout.dart';
import '../../data/models/cover_design.dart';
import '../../data/models/order.dart';
import '../../data/models/support.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/support_repository.dart';

enum TrackStatus { done, current, future }

/// One row of the tracker timeline.
@immutable
class TrackStep {
  const TrackStep({
    required this.title,
    required this.meta,
    required this.body,
    required this.state,
    this.peek = false,
  });

  final String title;
  final String meta;
  final String body;
  final TrackStatus state;

  /// Shows the bindery photo under it.
  final bool peek;
}

@immutable
class TrackData {
  const TrackData({required this.order, required this.book});
  final Order order;
  final Book? book;
}

/// 15 · Order tracker: the active order as a story of four steps.
class TrackViewModel extends ChangeNotifier {
  TrackViewModel({
    required this.books,
    required this.orders,
    required this.support,
    this.demo = false,
    this.noticeFor = AppMotion.toastVisible,
  });

  final BookRepository books;
  final OrderRepository orders;
  final SupportRepository support;

  /// The tour: nothing reaches the support inbox.
  final bool demo;
  final Duration noticeFor;

  SupportContact get contact => support.latest;

  /// Toast text after a Help action, or null.
  String? _notice;
  String? get notice => _notice;
  Timer? _noticeTimer;

  ViewState<TrackData> _state = const Loading();
  ViewState<TrackData> get state => _state;

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    _state = const Loading();
    notifyListeners();
    unawaited(support.refresh().then((_) => notifyListeners()));
    try {
      final order = await orders.activeOrder();
      if (order == null) {
        _state = const Empty();
      } else {
        final draft = await books.currentDraft();
        final shelf = await books.shelf();
        final book = [
          ?draft,
          ...shelf,
        ].where((b) => b.id == order.bookId).firstOrNull;
        _state = Ready(TrackData(order: order, book: book));
      }
    } on Object {
      _state = const Failed('We couldn’t load your order.');
    }
    notifyListeners();
  }

  /// Shows [message] in the toast for its usual time.
  void showNotice(String message) {
    _noticeTimer?.cancel();
    _notice = message;
    _noticeTimer = Timer(noticeFor, () {
      _notice = null;
      notifyListeners();
    });
    notifyListeners();
  }

  /// 15b › Change delivery address. An error to show, or null when done.
  Future<String?> changeAddress(DeliveryDetails to) async {
    final state = _state;
    if (state is! Ready<TrackData>) return null;
    try {
      final order = await orders.changeAddress(state.data.order, to);
      _state = Ready(TrackData(order: order, book: state.data.book));
      showNotice('Address changed. We’ll deliver to ${to.area.trim()}.');
      return null;
    } on AddressLocked catch (e) {
      return e.message;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// 15b › Report a problem. An error to show, or null when sent.
  Future<String?> report(ProblemReason reason, String message) async {
    final state = _state;
    try {
      if (!demo) {
        await support.report(
          orderId: state is Ready<TrackData> ? state.data.order.id : null,
          reason: reason,
          message: message,
        );
      }
      showNotice('Sent. We’ll get back to you within a day.');
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// "Edition No. 005".
  static String title(Order o) =>
      'Edition No. ${Formatters.edition(o.edition)}';

  static List<TrackStep> steps(Order o, Book? b, {bool binderyPhotos = true}) {
    final making =
        o.stage == OrderStage.printing || o.stage == OrderStage.binding;
    TrackStatus at(int i) {
      final current = switch (o.stage) {
        OrderStage.printing || OrderStage.binding => 1,
        OrderStage.shipping => 2,
        OrderStage.delivered => 4,
      };
      return i < current
          ? TrackStatus.done
          : i == current
          ? TrackStatus.current
          : TrackStatus.future;
    }

    final pages = b?.pageCount ?? 32;
    final cover = b?.cover ?? const CoverDesign();
    final coverLine = cover.template == CoverTemplate.linen
        ? 'Linen is being cut for your ${cover.shade.label.toLowerCase()} '
              'cover.'
        : 'Your ${cover.template.label} cover is being printed.';
    final c = o.confirmedAt;
    return [
      TrackStep(
        title: 'Order confirmed',
        meta: '${Formatters.shortDate(c)}, ${Formatters.time(c)}',
        body: 'Your files passed our print check: 300 DPI, crops locked.',
        state: at(0),
      ),
      TrackStep(
        title: 'Printing & binding',
        meta: making ? 'In progress' : 'Done',
        body: making
            ? 'Your $pages pages are on the press at our Lagos bindery. '
                  '$coverLine'
            : 'Your $pages pages are printed and bound.',
        state: at(1),
        peek: making && binderyPhotos,
      ),
      TrackStep(
        title: 'Dispatched',
        meta: switch (at(2)) {
          TrackStatus.future =>
            'Expected ${Formatters.shortDate(o.dispatchAt)}',
          TrackStatus.current => 'On its way',
          TrackStatus.done => 'Done',
        },
        body: switch ((at(2), o.isGift)) {
          (TrackStatus.future, _) => 'We’ll share the rider’s name and number.',
          (_, true) =>
            'Our rider calls ${o.recipient ?? 'them'} before arriving.',
          (_, false) => 'Our rider calls you before arriving.',
        },
        state: at(2),
      ),
      TrackStep(
        title: 'Delivered',
        meta: 'Expected ${Formatters.shortDate(o.arrival)}',
        body: o.isGift
            ? 'Wrapped, with your note on top.'
            : 'Wrapped and ready for your shelf.',
        state: at(3),
      ),
    ];
  }
}
