import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/app_undo_toast.dart';
import '../../data/local/device_store.dart';
import '../tour/tour_controller.dart';
import 'leave_sheet.dart';

/// Where a draft was left (DECISIONS 2026-12-22): the step's route, kept on
/// this phone so Home's draft card reopens it.
abstract final class ResumeStep {
  static const _key = 'draft.step';

  /// The steps a draft can be left at, 07 to 13.
  static const steps = {
    Routes.cover,
    Routes.format,
    Routes.edit,
    Routes.pages,
    Routes.preview,
    Routes.delivery,
    Routes.payment,
  };

  static Future<void> remember(
    DeviceStore device, {
    required String bookId,
    required String step,
  }) => device.write(_key, '$bookId $step');

  /// The step [bookId] was left at, once: it is forgotten as it's taken.
  static Future<String?> take(DeviceStore device, String bookId) async {
    final saved = await device.read(_key);
    if (saved == null) return null;
    await device.write(_key, '');
    final [id, step] = saved.split(' ').followedBy(['']).take(2).toList();
    return id == bookId && steps.contains(step) ? step : null;
  }
}

/// The nav bar's leave action for [step], or null during the demo tour,
/// whose book is never saved.
VoidCallback? leaveAction(
  BuildContext context, {
  required String step,
  required String? bookId,
  required Future<bool> Function() save,
}) => context.watch<TourController>().active
    ? null
    : () => saveAndLeave(context, step: step, bookId: bookId, save: save);

/// The close button on steps 07–13: asks with the leave sheet, saves the
/// step's edits with [save], remembers [step] and goes Home.
Future<void> saveAndLeave(
  BuildContext context, {
  required String step,
  required String? bookId,
  required Future<bool> Function() save,
  String title = 'Leave for now?',
}) async {
  final device = context.read<DeviceStore>();
  final leave = await showLeaveSheet(context, title: title);
  if (leave != true || !context.mounted) return;
  var saved = false;
  try {
    saved = await save();
  } on Object {
    // Reported below.
  }
  if (!context.mounted) return;
  if (!saved || bookId == null) {
    showAppNotice(context, 'Couldn’t save your book. Try again.');
    return;
  }
  try {
    await ResumeStep.remember(device, bookId: bookId, step: step);
  } on Object {
    // The draft is saved; it reopens at Your book instead.
  }
  if (context.mounted) context.goNamed(Routes.home);
}
