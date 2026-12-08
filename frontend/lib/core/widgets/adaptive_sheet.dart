import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/responsive_layout.dart';

/// Width of a sheet's content when it is shown as a centered dialog.
const double kAdaptiveDialogWidth = 520;

/// Wraps sheet content in a centered, rounded dialog for tablet and desktop windows.
Widget _dialogFrame(
  BuildContext context,
  Widget child, {
  Color? backgroundColor,
  double maxWidth = kAdaptiveDialogWidth,
}) {
  return Dialog(
    backgroundColor: backgroundColor ?? Theme.of(context).cardColor,
    surfaceTintColor: Colors.transparent,
    clipBehavior: Clip.antiAlias,
    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SizedBox(width: maxWidth, child: child),
    ),
  );
}

/// Drop-in replacement for [showModalBottomSheet].
///
/// On phones it is a normal bottom sheet. On tablet and desktop windows the same
/// content opens as a centered dialog, which is what people expect with a mouse.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool isDismissible = true,
  bool enableDrag = true,
  Color? backgroundColor,
  ShapeBorder? shape,
  double dialogMaxWidth = kAdaptiveDialogWidth,
}) {
  if (context.isMobile) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: backgroundColor,
      shape: shape,
      builder: builder,
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    builder: (dialogContext) => _dialogFrame(
      dialogContext,
      builder(dialogContext),
      backgroundColor: backgroundColor,
      maxWidth: dialogMaxWidth,
    ),
  );
}

/// Drop-in replacement for [Get.bottomSheet] with the same adaptive behaviour
/// as [showAdaptiveSheet]. Content that closes itself with `Get.back()` keeps working.
Future<T?> showAdaptiveGetSheet<T>(
  Widget child, {
  bool isScrollControlled = false,
  bool isDismissible = true,
  Color? backgroundColor,
  double dialogMaxWidth = kAdaptiveDialogWidth,
}) {
  final isMobile = Get.width < ResponsiveBreakpoints.tabletMin;
  if (isMobile) {
    return Get.bottomSheet<T>(
      child,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      backgroundColor: backgroundColor,
    );
  }

  return Get.dialog<T>(
    Builder(
      builder: (dialogContext) => _dialogFrame(
        dialogContext,
        child,
        // Sheet content paints its own background, so the frame stays transparent.
        backgroundColor: backgroundColor ?? Colors.transparent,
        maxWidth: dialogMaxWidth,
      ),
    ),
    barrierDismissible: isDismissible,
  );
}
