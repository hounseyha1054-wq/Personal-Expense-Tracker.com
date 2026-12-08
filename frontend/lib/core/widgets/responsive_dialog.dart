import 'package:flutter/material.dart';
import '../utils/responsive_layout.dart';

/// A responsive dialog that adapts to screen size
/// Shows as full-screen bottom sheet on mobile, centered dialog on desktop
class ResponsiveDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    List<Widget>? actions,
    bool dismissible = true,
    double? maxWidth,
    double? maxHeight,
  }) {
    final isMobile = context.isMobile;

    if (isMobile) {
      // Show as bottom sheet on mobile
      return showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        isDismissible: dismissible,
        enableDrag: dismissible,
        backgroundColor: Colors.transparent,
        builder: (context) => _ResponsiveDialogContent(
          title: title,
          actions: actions,
          child: child,
          maxHeight: maxHeight,
        ),
      );
    } else {
      // Show as dialog on tablet/desktop
      return showDialog<T>(
        context: context,
        barrierDismissible: dismissible,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: maxWidth ?? (context.isDesktop ? 600 : 500),
              maxHeight: maxHeight ?? MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).dialogBackgroundColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _ResponsiveDialogContent(
              title: title,
              actions: actions,
              child: child,
              maxHeight: null, // Let container handle max height
            ),
          ),
        ),
      );
    }
  }
}

class _ResponsiveDialogContent extends StatelessWidget {
  final String? title;
  final Widget child;
  final List<Widget>? actions;
  final double? maxHeight;

  const _ResponsiveDialogContent({
    this.title,
    required this.child,
    this.actions,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: EdgeInsets.all(isMobile ? 20 : 24),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: TextStyle(
                      fontSize: isMobile ? 20 : 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                ),
              ],
            ),
          ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 20 : 24,
              vertical: 12,
            ),
            child: child,
          ),
        ),
        if (actions != null && actions!.isNotEmpty)
          Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actions!,
            ),
          ),
        if (isMobile) SizedBox(height: bottomPadding),
      ],
    );

    if (isMobile) {
      // Bottom sheet style for mobile
      return Container(
        constraints: BoxConstraints(
          maxHeight: maxHeight ?? MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: theme.dialogBackgroundColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        child: content,
      );
    }

    // Dialog style for desktop/tablet
    return content;
  }
}

/// Responsive confirmation dialog
class ResponsiveConfirmDialog {
  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
    bool isDestructive = false,
  }) {
    return ResponsiveDialog.show<bool>(
      context: context,
      title: title,
      maxWidth: 450,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          message,
          style: const TextStyle(fontSize: 16),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelText),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: isDestructive
                ? Colors.red
                : (confirmColor ?? Theme.of(context).colorScheme.primary),
          ),
          child: Text(confirmText),
        ),
      ],
    );
  }
}

/// Responsive loading dialog
class ResponsiveLoadingDialog {
  static void show(BuildContext context, {String? message}) {
    ResponsiveDialog.show(
      context: context,
      dismissible: false,
      maxWidth: 300,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ],
      ),
    );
  }

  static void hide(BuildContext context) {
    Navigator.of(context).pop();
  }
}
