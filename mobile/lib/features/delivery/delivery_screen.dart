import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_segmented_control.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/app_switch.dart';
import '../../data/models/checkout.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/price_repository.dart';
import '../shared/save_and_leave.dart';
import 'delivery_view_model.dart';
import 'widgets/delivery_form.dart';
import 'widgets/totals_block.dart';

/// 12 · Delivery (gift) and 12a (for me). Continue → /payment.
class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  late final _vm = DeliveryViewModel(
    books: context.read<BookRepository>(),
    orders: context.read<OrderRepository>(),
    prices: context.read<PriceRepository>(),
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

  Future<void> _continue() async {
    if (await _vm.next() && mounted) await context.pushNamed(Routes.payment);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.navTop),
                AppNavBar(
                  title: 'Delivery',
                  onLeave: leaveAction(
                    context,
                    step: Routes.delivery,
                    bookId: _vm.draftId,
                    save: () async => true,
                  ),
                  onLeading: () => context.canPop()
                      ? context.pop()
                      : context.goNamed(Routes.preview),
                  trailing: const AppNavAction(label: '4 of 5', onTap: null),
                ),
                Expanded(
                  child: switch (_vm.state) {
                    Loading() => const SizedBox.shrink(),
                    Empty() => AppStateMessage(
                      text: 'There’s no book to send yet.',
                      action: 'Pick photos',
                      actionKey: const Key('delivery.empty.action'),
                      onAction: () => context.goNamed(Routes.pick),
                    ),
                    Failed(:final message) => AppStateMessage(
                      text: message,
                      action: 'Try again',
                      actionKey: const Key('delivery.retry'),
                      onAction: _vm.load,
                    ),
                    Ready() => _Body(vm: _vm, onContinue: _continue),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.vm, required this.onContinue});

  final DeliveryViewModel vm;
  final VoidCallback onContinue;

  static const _segTop = AppSpacing.s10;
  static const _formTop = AppSpacing.s24 + 4;
  static const _switchGap = AppSpacing.s14;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final d = vm.details;
    final q = vm.quote;
    if (d == null || q == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    _segTop,
                    AppSpacing.s16,
                    _formTop,
                  ),
                  child: AppSegmentedControl<DeliveryFor>(
                    key: const Key('delivery.for'),
                    style: AppSegmentedStyle.segmented,
                    segments: const [
                      (value: DeliveryFor.me, label: 'For me'),
                      (value: DeliveryFor.gift, label: 'Send as a gift'),
                    ],
                    selected: vm.forWhom,
                    onChanged: vm.setFor,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                  ),
                  child: DeliveryForm(
                    key: ValueKey(vm.forWhom),
                    details: d,
                    maxNote: DeliveryViewModel.maxNote,
                    onChanged: vm.edit,
                  ),
                ),
                if (d.isGift)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      _switchGap,
                      AppSpacing.s16,
                      AppSpacing.s18,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Hide the price on the packing slip',
                            style: text.body,
                          ),
                        ),
                        AppSwitch(
                          key: const Key('delivery.hidePrice'),
                          value: d.hidePrice,
                          semanticLabel: 'Hide the price on the packing slip',
                          onChanged: (v) =>
                              vm.edit((d) => d.copyWith(hidePrice: v)),
                        ),
                      ],
                    ),
                  ),
                TotalsBlock(quote: q),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            0,
            AppSpacing.screenMargin,
            AppSpacing.s10,
          ),
          child: AppButton(
            key: const Key('delivery.continue'),
            label: 'Continue to payment',
            onPressed: vm.canContinue ? onContinue : null,
          ),
        ),
      ],
    );
  }
}
