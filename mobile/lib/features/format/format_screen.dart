import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_cover.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/photo_image.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../core/widgets/choices/app_format_card.dart';
import '../../core/widgets/choices/app_swatch_picker.dart';
import '../../core/widgets/choices/app_type_choice.dart';
import '../../data/models/book.dart';
import '../../data/models/cover_design.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/price_repository.dart';
import '../shared/save_and_leave.dart';
import '../tour/tour_controller.dart';
import 'format_view_model.dart';
import 'widgets/detail_row.dart';
import 'widgets/format_book_render.dart';
import 'widgets/format_footer.dart';

/// 08 · Format & cover details: live render, format, shade, type and the
/// cover text; Continue → /edit.
class FormatScreen extends StatefulWidget {
  const FormatScreen({super.key});

  @override
  State<FormatScreen> createState() => _FormatScreenState();
}

class _FormatScreenState extends State<FormatScreen> {
  late final _vm = FormatViewModel(
    books: context.read<BookRepository>(),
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

  void _back() =>
      context.canPop() ? context.pop() : context.goNamed(Routes.cover);

  Future<void> _continue() async {
    if (!await _vm.save() || !mounted) return;
    // The tour's coach marks start in the editor; everyone else sees all
    // pages first and taps the one to change.
    final tour = context.read<TourController>().active;
    await context.pushNamed(tour ? Routes.edit : Routes.pages);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.navTop),
                AppNavBar(
                  title: 'Format & cover',
                  onLeading: _back,
                  onLeave: leaveAction(
                    context,
                    step: Routes.format,
                    bookId: _vm.draftId,
                    save: _vm.save,
                  ),
                  trailing: const AppNavAction(label: '3 of 5', onTap: null),
                ),
                Expanded(
                  child: switch (_vm.state) {
                    Loading() => const SizedBox.shrink(),
                    Empty() => AppStateMessage(
                      text: 'Pick some photos first.',
                      action: 'Pick photos',
                      actionKey: const Key('format.empty.action'),
                      onAction: () => context.goNamed(Routes.pick),
                    ),
                    Failed(:final message) => AppStateMessage(
                      text: message,
                      action: 'Try again',
                      actionKey: const Key('format.retry'),
                      onAction: _vm.load,
                    ),
                    Ready(:final data) => _Details(book: data, vm: _vm),
                  },
                ),
                if (_vm.book case final book?)
                  FormatFooter(
                    price: Formatters.naira(_vm.priceOf(book.format)),
                    meta: '${book.pageCount} pages · ships in 5–7 days',
                    onContinue: _vm.canContinue ? _continue : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.book, required this.vm});

  final Book book;
  final FormatViewModel vm;

  static const _renderTop = AppSpacing.s18;
  static const _cardsTop = AppSpacing.s24;
  static const _sectionGap = AppSpacing.s10;
  static const _labelGap = AppSpacing.s12;
  static const _rowsTop = AppSpacing.s6;
  static const _sampleType = (19.0, 24.7);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final design = book.cover;
    final photo = switch (design.wrapPhoto ?? book.coverPhoto) {
      final p? => photoImage(p),
      null => null,
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: _renderTop),
          Center(
            child: FormatBookRender(
              book: book,
              spine: book.spineText ?? FormatViewModel.suggestedSpine(book),
              photo: photo,
            ),
          ),
          const SizedBox(height: _cardsTop),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, f) in BookFormat.values.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s14),
                  Expanded(
                    child: AppFormatCard(
                      key: Key('format.${f.name}'),
                      title: f == BookFormat.softcover
                          ? 'Everyday Softcover'
                          : 'Linen Hardcover',
                      subtitle: f == BookFormat.softcover
                          ? 'Magazine feel'
                          : '8×8″ coffee table',
                      price: Formatters.naira(vm.priceOf(f)),
                      selected: book.format == f,
                      onTap: () => vm.setFormat(f),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: _sectionGap),
          AppSwatchPicker(
            key: const Key('format.shade'),
            label: 'Cover shade',
            swatches: [
              for (final s in CoverShade.values)
                (name: s.label, color: AppCover.shades[s] ?? colors.ink),
            ],
            selected: CoverShade.values.indexOf(design.shade),
            onChanged: (i) => vm.setShade(CoverShade.values[i]),
          ),
          const SizedBox(height: _labelGap),
          Text(
            'Type',
            style: text.fieldLabel.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: _sectionGap + 1),
          AppTypeChoice(
            key: const Key('format.type'),
            options: [
              for (final t in CoverType.values)
                (
                  label: t.label,
                  sample: AppCover.title(
                    t,
                    _sampleType.$1,
                    _sampleType.$2,
                    colors.ink,
                  ),
                ),
            ],
            selected: CoverType.values.indexOf(design.type),
            onChanged: (i) => vm.setType(CoverType.values[i]),
          ),
          const SizedBox(height: _rowsTop),
          DetailRow(
            key: const Key('format.title'),
            label: 'Title',
            value: book.title,
            maxLength: FormatViewModel.maxTitle,
            onChanged: vm.setTitle,
          ),
          DetailRow(
            key: const Key('format.subtitle'),
            label: 'Subtitle',
            value: book.subtitle ?? '',
            maxLength: FormatViewModel.maxSubtitle,
            onChanged: vm.setSubtitle,
          ),
          DetailRow(
            key: const Key('format.spine'),
            label: 'Spine',
            value: book.spineText ?? FormatViewModel.suggestedSpine(book),
            maxLength: FormatViewModel.maxSpine,
            onChanged: vm.setSpine,
          ),
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }
}
