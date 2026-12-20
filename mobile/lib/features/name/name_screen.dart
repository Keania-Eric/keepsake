import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/view_state.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_paper_background.dart';
import '../../core/widgets/app_state_message.dart';
import '../../data/repositories/book_repository.dart';
import 'name_view_model.dart';
import 'widgets/name_content.dart';

/// 05 · Name your book. The cover mirrors the title as it is typed; Return
/// (or Done, once the keyboard is down) saves it and opens /your-book.
class NameScreen extends StatefulWidget {
  const NameScreen({super.key, this.autofocus = true, this.rename = false});

  /// Off in goldens, so no cursor is drawn.
  final bool autofocus;

  /// Opened from 06a "Rename book": starts on the current title and goes
  /// back on Done instead of on to /your-book.
  final bool rename;

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  late final _vm = NameViewModel(books: context.read<BookRepository>())
    ..addListener(_onLoaded);
  final _title = TextEditingController();
  final _focus = FocusNode();
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    _vm.load();
  }

  /// Starts the field on the suggested title, once.
  void _onLoaded() {
    if (_filled) return;
    if (_vm.state case Ready(:final data)) {
      _filled = true;
      _title.text = widget.rename ? data.draft.title : data.ideas.title;
    }
  }

  void _useIdea(String idea) {
    _title.value = TextEditingValue(
      text: idea,
      selection: TextSelection.collapsed(offset: idea.length),
    );
  }

  Future<void> _done() async {
    if (!NameViewModel.canSave(_title.text)) {
      _focus.requestFocus();
      return;
    }
    final saved = await _vm.save(_title.text);
    if (!saved || !mounted) return;
    if (widget.rename) {
      context.pop(true);
    } else {
      await context.pushNamed(Routes.yourBook);
    }
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_onLoaded)
      ..dispose();
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: AppPaperBackground(
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => switch (_vm.state) {
              Loading() => const SizedBox.shrink(),
              Empty() => AppStateMessage(
                text: 'Pick some photos first.',
                action: 'Pick photos',
                actionKey: const Key('name.empty.action'),
                onAction: () => context.goNamed(Routes.pick),
              ),
              Failed(:final message) => AppStateMessage(
                text: message,
                action: 'Try again',
                actionKey: const Key('name.retry'),
                onAction: _vm.load,
              ),
              Ready(:final data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: NameContent(
                      plan: data,
                      title: _title,
                      focus: _focus,
                      autofocus: widget.autofocus,
                      onIdea: _useIdea,
                      onDone: _done,
                    ),
                  ),
                  if (!keyboardUp)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.screenMargin,
                        AppSpacing.s16,
                        AppSpacing.screenMargin,
                        math.max(
                          AppSpacing.ctaBottom,
                          safeBottom + AppSpacing.s6,
                        ),
                      ),
                      child: ListenableBuilder(
                        listenable: _title,
                        builder: (context, _) => AppButton(
                          key: const Key('name.done'),
                          label: 'Done',
                          onPressed:
                              NameViewModel.canSave(_title.text) && !_vm.saving
                              ? _done
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}
