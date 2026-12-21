import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/photo_image.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/app_undo_toast.dart';
import '../../core/widgets/book/app_cover_book.dart';
import '../../data/models/book.dart';
import '../../data/models/order.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/support_repository.dart';
import '../tour/tour_controller.dart';
import '../tour/widgets/tour_modal.dart';
import 'track_help.dart';
import 'track_view_model.dart';
import 'widgets/bindery_peek.dart';
import 'widgets/help_sheet.dart';
import 'widgets/timeline.dart';

/// 15 · Order tracker. From Order placed it closes with X (15); from Home
/// it goes back (15a). Help → 15b; the bindery photo → 15c.
class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key, this.fromOrder = false});

  final bool fromOrder;

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  late final _vm = TrackViewModel(
    books: context.read<BookRepository>(),
    orders: context.read<OrderRepository>(),
    support: context.read<SupportRepository>(),
    demo: context.read<TourController>().active,
  );

  @override
  void initState() {
    super.initState();
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _leave() => !widget.fromOrder && context.canPop()
      ? context.pop()
      : context.goNamed(Routes.home);

  Future<void> _help(Order o) async {
    final action = await showHelpSheet(
      context,
      line:
          '${TrackViewModel.title(o)} · arriving '
          '${Formatters.weekday(o.arrival)}',
      contact: _vm.contact,
      addressOpen: o.addressOpen && o.delivery != null,
    );
    if (!mounted || action == null) return;
    await openHelp(context, _vm, o, action);
  }

  /// T4: the demo is thrown away either way (H).
  Future<void> _endTour({required bool startOwn}) async {
    final books = context.read<BookRepository>();
    final orders = context.read<OrderRepository>();
    final tour = context.read<TourController>();
    await books.endDemo();
    await orders.endDemo();
    tour.end();
    if (startOwn && mounted) {
      context.goNamed(Routes.pick, queryParameters: {'tour': 'off'});
    }
  }

  @override
  Widget build(BuildContext context) {
    final tour = context.watch<TourController>();
    final ending = tour.active && tour.stage == TourStage.end;
    return Scaffold(
      body: Stack(
        children: [
          _page(context),
          Positioned(
            left: AppSpacing.s16,
            right: AppSpacing.s16,
            bottom: AppSpacing.s8 + MediaQuery.paddingOf(context).bottom,
            child: ListenableBuilder(
              listenable: _vm,
              builder: (context, _) => AppUndoToast(
                key: const Key('track.toast'),
                visible: _vm.notice != null,
                message: _vm.notice ?? '',
              ),
            ),
          ),
          if (ending)
            TourModal.end(
              key: const Key('track.tourEnd'),
              onStartOwn: () => _endTour(startOwn: true),
              onLookAround: () => _endTour(startOwn: false),
            ),
        ],
      ),
    );
  }

  Widget _page(BuildContext context) {
    return AppPaperBackground(
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) {
            final state = _vm.state;
            final order = state is Ready<TrackData> ? state.data.order : null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.navTop),
                AppNavBar(
                  title: order == null
                      ? 'Your order'
                      : TrackViewModel.title(order),
                  leading: widget.fromOrder
                      ? AppNavLeading.close
                      : AppNavLeading.back,
                  onLeading: _leave,
                  trailing: order == null
                      ? null
                      : AppNavAction(
                          key: const Key('track.help'),
                          label: 'Help',
                          onTap: () => _help(order),
                        ),
                ),
                Expanded(
                  child: switch (state) {
                    Loading() => const SizedBox.shrink(),
                    Empty() => AppStateMessage(
                      text: 'No books on their way right now.',
                      action: 'Go home',
                      actionKey: const Key('track.empty.action'),
                      onAction: () => context.goNamed(Routes.home),
                    ),
                    Failed(:final message) => AppStateMessage(
                      text: message,
                      action: 'Try again',
                      actionKey: const Key('track.retry'),
                      onAction: _vm.load,
                    ),
                    Ready(:final data) => _Body(
                      data: data,
                      binderyPhotos: _vm.orders.binderyPhotos,
                    ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.data, required this.binderyPhotos});

  final TrackData data;
  final bool binderyPhotos;

  static const _headerTop = AppSpacing.s12;
  static const _timelineTop = AppSpacing.s36;
  static const _timelineInset = 7.0;

  @override
  Widget build(BuildContext context) {
    final o = data.order;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        _headerTop,
        AppSpacing.s16,
        AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(order: o, book: data.book),
          const SizedBox(height: _timelineTop),
          Padding(
            padding: const EdgeInsets.only(left: _timelineInset),
            child: Timeline(
              steps: TrackViewModel.steps(
                o,
                data.book,
                binderyPhotos: binderyPhotos,
              ),
              peek: BinderyPeekCard(onOpen: () => showBinderyPeek(context)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order, required this.book});

  final Order order;
  final Book? book;

  static const _thumb = 64.0;

  // Decode the cover photo near the thumbnail's size (3× for sharp screens).
  static const _photoWidth = 192;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final b = book;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s16,
      children: [
        SizedBox(
          width: _thumb,
          child: b == null
              ? null
              : AppCoverBook(
                  design: b.cover,
                  title: b.title,
                  subtitle: b.subtitle ?? '',
                  width: _thumb,
                  small: true,
                  photo: switch (b.frontPhoto) {
                    final String p => photoImage(p, width: _photoWidth),
                    null => null,
                  },
                ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.s4),
              Text(
                'ARRIVES',
                style: text.eyebrow.copyWith(color: colors.textTertiary),
              ),
              Text(
                Formatters.arrivalDate(order.arrival),
                key: const Key('track.arrives'),
                style: text.displayPeek,
              ),
              const SizedBox(height: AppSpacing.s4),
              if (order.deliverTo case final String to)
                Text(
                  to,
                  style: text.label.copyWith(color: colors.textSecondary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
