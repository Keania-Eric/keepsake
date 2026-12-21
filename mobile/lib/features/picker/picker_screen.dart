import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_system.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/view_state.dart';
import '../../data/models/photo.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/mock_data.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/photo_repository.dart';
import '../sign_up/sign_up_sheet.dart';
import '../tour/tour_controller.dart';
import '../tour/tour_layer.dart';
import '../tour/widgets/tour_modal.dart';
import 'picker_view_model.dart';
import 'widgets/picker_bar.dart';
import 'widgets/picker_tile.dart';

/// 03 · Pick photos, styled as the OS picker sheet (custom grid over the
/// mock library). 02a · Quick tour prompt sits on top when it opens.
class PickerScreen extends StatefulWidget {
  const PickerScreen({
    super.key,
    this.showTourPrompt = true,
    this.initialSelection = const [],
    this.startTour = false,
  });

  /// `?tour=1`: replay the demo tour straight away (H).
  final bool startTour;

  /// False right after the demo's "Start my own book".
  final bool showTourPrompt;

  /// Pre-picked photos (tests, demo).
  final List<Photo> initialSelection;

  @override
  State<PickerScreen> createState() => _PickerScreenState();
}

class _PickerScreenState extends State<PickerScreen> {
  late final _vm = PickerViewModel(
    photos: context.read<PhotoRepository>(),
    books: context.read<BookRepository>(),
    initialSelection: widget.initialSelection,
  );

  late bool _prompt = widget.showTourPrompt && !widget.startTour;

  @override
  void initState() {
    super.initState();
    // The library (and its permission prompt) waits until the tour is
    // declined or skipped; the demo photos stand behind the prompt.
    if (_prompt || widget.startTour) {
      _vm.showPhotos(MockData.library);
    } else {
      _vm.load();
    }
    if (widget.startTour) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startTour();
      });
    }
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _cancel() =>
      context.canPop() ? context.pop() : context.goNamed(Routes.welcome);

  Future<void> _add() async {
    // Signed-out users sign up first (I1), so uploads land on an account.
    // The demo tour skips it (H).
    final auth = context.read<AuthRepository>();
    final touring = context.read<TourController>().active;
    if (!touring && await auth.currentUser() == null) {
      if (!mounted) return;
      final ok = await showSignUpSheet(context, photoCount: _vm.count);
      if (!ok || !mounted) return;
    }
    final draft = await _vm.add();
    if (draft != null && mounted) await context.pushNamed(Routes.building);
  }

  void _startTour() {
    // Nothing made in the demo reaches the shelf (H).
    context.read<BookRepository>().beginDemo();
    context.read<OrderRepository>().beginDemo();
    context.read<TourController>().start();
    _vm.replaceSelection(MockData.figmaSelection());
    setState(() => _prompt = false);
  }

  void _declineTour() {
    context.read<TourController>().decline();
    setState(() => _prompt = false);
    _vm.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppSystem.backdrop,
      body: TourLayer(
        stage: TourStage.pick,
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSystem.sheetTopGap),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppSystem.sheet,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppSystem.sheetRadius),
                    ),
                    boxShadow: AppSystem.sheetShadow,
                  ),
                  child: ListenableBuilder(
                    listenable: _vm,
                    builder: (context, _) => _Sheet(
                      vm: _vm,
                      onCancel: _cancel,
                      onAdd: _vm.canAdd ? _add : null,
                    ),
                  ),
                ),
              ),
            ),
            if (_prompt)
              TourModal.prompt(
                key: const Key('picker.tourPrompt'),
                onShowMeAround: _startTour,
                onNoThanks: _declineTour,
              ),
          ],
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.vm, required this.onCancel, required this.onAdd});

  final PickerViewModel vm;
  final VoidCallback onCancel;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSystem.barTop),
        PickerBar(title: vm.title, onCancel: onCancel, onAdd: onAdd),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSystem.barSide,
            AppSystem.segmentGap,
            AppSystem.barSide,
            AppSystem.gridTop,
          ),
          child: PickerSegments(tab: vm.tab, onTab: vm.showTab),
        ),
        Expanded(
          child: switch ((vm.tab, vm.state)) {
            (PickerTab.collections, _) => const _Note(
              'No collections yet. Your albums will show here.',
            ),
            (_, Loading()) => const SizedBox.shrink(),
            (_, Empty()) => const _Note('No photos on this phone yet.'),
            (_, Failed(:final message)) => _Note(message),
            (_, Ready(:final data)) => _Grid(photos: data, vm: vm),
          },
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.photos, required this.vm});

  final List<Photo> photos;
  final PickerViewModel vm;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      key: const Key('picker.grid'),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppSystem.gridColumns,
        mainAxisSpacing: AppSystem.gridGap,
        crossAxisSpacing: AppSystem.gridGap,
      ),
      itemCount: photos.length,
      itemBuilder: (context, i) {
        final photo = photos[i];
        final order = vm.orderOf(photo);
        final tile = PickerTile(
          key: Key('picker.tile.${photo.id}'),
          photo: photo,
          index: i,
          order: order,
          onTap: order == null && vm.atLimit ? null : () => vm.toggle(photo),
        );
        // T1 spotlights the top row's last photo.
        return i == _tourPhoto
            ? TourTarget(id: 'picker.photo', child: tile)
            : tile;
      },
    );
  }
}

const _tourPhoto = 3;

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      child: Align(
        alignment: Alignment.topCenter,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: context.text.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
