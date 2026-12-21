import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/assets.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/photo_image.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_pill_button.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/cards/app_draft_card.dart';
import '../../core/widgets/cards/app_order_status_card.dart';
import '../../data/local/device_store.dart';
import '../../data/models/book.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../shared/save_and_leave.dart';
import 'home_view_model.dart';
import 'widgets/account_sheet.dart';
import 'widgets/home_shelf.dart';

/// 02 · Home: your shelf. Returning users land here.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.clock});

  /// Fixed clock for tests and goldens.
  final DateTime Function()? clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _vm = HomeViewModel(
    books: context.read<BookRepository>(),
    orders: context.read<OrderRepository>(),
    auth: context.read<AuthRepository>(),
    clock: widget.clock,
  )..load();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _startBook() => context.pushNamed(Routes.pick);

  Future<void> _account() async {
    final user = _vm.user;
    if (user == null) return;
    if (await showAccountSheet(context, user: user)) await _vm.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: _vm,
                  builder: (context, _) => switch (_vm.state) {
                    Loading() => const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                    Failed(:final message) => AppStateMessage(
                      text: message,
                      action: 'Try again',
                      onAction: _vm.load,
                    ),
                    Empty() => const AppStateMessage(
                      text: 'Your shelf is empty. Your first book goes here.',
                    ),
                    Ready(:final data) => _HomeContent(
                      data: data,
                      now: _vm.now,
                      user: _vm.user,
                      onAccount: _account,
                    ),
                  },
                ),
              ),
              Padding(
                // Figma: 40 pt from the screen edge on a 34 pt home bar.
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.s16,
                  AppSpacing.screenMargin,
                  math.max(AppSpacing.ctaBottom, safeBottom + AppSpacing.s6),
                ),
                child: AppButton(
                  key: const Key('home.start'),
                  label: 'Start a new book',
                  onPressed: _startBook,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The draft card opens Your book, then the step the draft was left at, so
/// back still leads through Your book (DECISIONS 2026-12-22).
Future<void> _resume(BuildContext context, Book draft) async {
  final device = context.read<DeviceStore>();
  String? step;
  try {
    step = await ResumeStep.take(device, draft.id);
  } on Object {
    // Opens Your book.
  }
  if (!context.mounted) return;
  unawaited(context.pushNamed(Routes.yourBook));
  if (step != null) unawaited(context.pushNamed(step));
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.data,
    required this.now,
    required this.user,
    required this.onAccount,
  });

  final HomeData data;
  final DateTime now;
  final User? user;
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final draft = data.draft;
    final order = data.order;
    const margin = EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: margin,
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Keepsake', style: text.displayS),
                  ),
                ),
                AppPillButton(
                  key: const Key('home.gift'),
                  label: 'Gift a book',
                  icon: AppIcons.gift,
                  onPressed: () => context.pushNamed(Routes.pick),
                ),
                if (user case final User u) ...[
                  const SizedBox(width: AppSpacing.s8),
                  AppAvatar(
                    key: const Key('home.account'),
                    initials: u.initials,
                    onTap: onAccount,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
          Padding(
            padding: margin,
            child: Text(
              Formatters.longDate(now).toUpperCase(),
              style: text.eyebrow.copyWith(color: colors.textTertiary),
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Padding(
            padding: margin,
            child: Text(Formatters.greeting(now), style: text.displayM),
          ),
          if (draft != null) ...[
            const SizedBox(height: AppSpacing.s32),
            Padding(
              // The card's hit area reaches 4 pt past the margin (02).
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              child: AppDraftCard(
                title: draft.title,
                meta: [
                  Formatters.count(draft.photoCount, 'photo'),
                  Formatters.count(draft.pageCount, 'page'),
                  if (draft.editedAt case final DateTime t)
                    'edited ${Formatters.ago(t, now)}',
                ].join(' · '),
                printReady: draft.printReady,
                shade: draft.coverShade,
                photo: draft.coverPhoto == null
                    ? null
                    : photoImage(draft.coverPhoto!),
                onTap: () => _resume(context, draft),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s56),
          Padding(
            padding: margin,
            child: Semantics(
              header: true,
              child: Text('Your shelf', style: text.titleM),
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          Padding(
            padding: margin,
            child: HomeShelf(
              books: data.shelf,
              // A draft opens where it's worked on; a printed book in the
              // flip-book (DECISIONS 2026-12-22).
              onOpen: (b) => b.status == BookStatus.draft
                  ? context.pushNamed(Routes.yourBook)
                  : context.pushNamed(
                      Routes.preview,
                      queryParameters: {'book': b.id},
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Padding(
            padding: margin,
            child: Text(
              _shelfCaption(data),
              style: text.label.copyWith(color: colors.textSecondary),
            ),
          ),
          if (order != null) ...[
            const SizedBox(height: AppSpacing.s14),
            Padding(
              padding: margin,
              child: AppOrderStatusCard(
                title:
                    'Edition No. ${Formatters.edition(order.edition)} · '
                    '${order.stage.label}',
                arrival: 'Arrives ${Formatters.shortWeekday(order.arrival)}',
                stepsDone: order.stage.stepsDone,
                onTap: () => context.pushNamed(Routes.track),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }

  static String _shelfCaption(HomeData data) {
    final printed = data.printedCount;
    final editions = Formatters.count(printed, 'edition');
    return data.draft == null
        ? '$editions printed'
        : '$editions printed · your ${Formatters.ordinal(printed + 1)} is '
              'still being written';
  }
}
