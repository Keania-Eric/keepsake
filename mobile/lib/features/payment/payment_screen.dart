import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_pressable.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/inputs/app_radio_card.dart';
import '../../data/models/checkout.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/price_repository.dart';
import '../shared/save_and_leave.dart';
import '../tour/tour_controller.dart';
import 'payment_view_model.dart';
import 'widgets/abroad_sheet.dart';

/// 13 · Payment. Pay → /placed.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final _vm = PaymentViewModel(
    books: context.read<BookRepository>(),
    orders: context.read<OrderRepository>(),
    prices: context.read<PriceRepository>(),
    auth: context.read<AuthRepository>(),
    demo: context.read<TourController>().active,
  );
  late final _contact = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm.load().then((_) {
      if (mounted) _contact.text = _vm.contact;
    });
  }

  @override
  void dispose() {
    _vm.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final order = await _vm.pay();
    if (order != null && mounted) {
      // The tour's pretend payment isn't announced.
      context.goNamed(
        Routes.placed,
        queryParameters: _vm.demo ? const {} : const {'paid': '1'},
      );
    }
  }

  Future<void> _abroad() async {
    final q = _vm.quote;
    if (q == null) return;
    if (await showAbroadSheet(context, q) == true && mounted) {
      _vm.choose(PayMethod.card); // naira, by card (DECISIONS 2026-12-21)
      await _pay();
    }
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
                  title: 'Payment',
                  onLeave: leaveAction(
                    context,
                    step: Routes.payment,
                    bookId: _vm.draftId,
                    save: () async => true,
                  ),
                  onLeading: () => context.canPop()
                      ? context.pop()
                      : context.goNamed(Routes.delivery),
                  trailing: const AppNavAction(label: '5 of 5', onTap: null),
                ),
                Expanded(
                  child: switch (_vm.state) {
                    Loading() => const SizedBox.shrink(),
                    Empty() => AppStateMessage(
                      text: 'There’s no book to pay for yet.',
                      action: 'Pick photos',
                      actionKey: const Key('payment.empty.action'),
                      onAction: () => context.goNamed(Routes.pick),
                    ),
                    Failed(:final message) => AppStateMessage(
                      text: message,
                      action: 'Try again',
                      actionKey: const Key('payment.retry'),
                      onAction: _vm.load,
                    ),
                    Ready() => _Body(
                      vm: _vm,
                      contact: _contact,
                      onPay: _pay,
                      onAbroad: _abroad,
                    ),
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
  const _Body({
    required this.vm,
    required this.contact,
    required this.onPay,
    required this.onAbroad,
  });

  final PaymentViewModel vm;
  final TextEditingController contact;
  final VoidCallback onPay;
  final VoidCallback onAbroad;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final q = vm.quote;
    if (q == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s10 + 1,
              AppSpacing.s16,
              AppSpacing.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'TOTAL',
                  style: text.eyebrow.copyWith(color: colors.textTertiary),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  Formatters.naira(q.total),
                  key: const Key('payment.total'),
                  style: text.displayAmount,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  vm.summary,
                  style: text.fieldLabel.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.s40 + 3),
                for (final (i, m) in PayMethod.values.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.s10),
                  AppRadioCard(
                    key: Key('payment.${m.name}'),
                    title: m.title,
                    subtitle: m.subtitle,
                    selected: vm.method == m,
                    onTap: () => vm.choose(m),
                  ),
                ],
                const SizedBox(height: AppSpacing.s4),
                AppPressable(
                  key: const Key('payment.abroad'),
                  onTap: onAbroad,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTouch,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Paying from abroad? See it in US dollars →',
                        style: text.label.copyWith(color: colors.textMuted),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Email for your receipt',
                  style: text.label.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.s2),
                TextField(
                  key: const Key('payment.contact'),
                  controller: contact,
                  onChanged: vm.setContact,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  style: text.input,
                  cursorColor: colors.ink,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.only(
                      bottom: AppSpacing.s6,
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: colors.lineDefault),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: colors.ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenMargin,
          ),
          child: AppButton(
            key: const Key('payment.pay'),
            label: vm.paying ? 'Paying…' : 'Pay ${Formatters.naira(q.total)}',
            onPressed: vm.canPay ? onPay : null,
          ),
        ),
        const SizedBox(height: AppSpacing.s6),
        Text(
          vm.error ?? 'Secured by Paystack',
          key: const Key('payment.note'),
          textAlign: TextAlign.center,
          style: text.caption.copyWith(
            color: vm.error == null ? colors.textFaint : colors.accent,
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
      ],
    );
  }
}
