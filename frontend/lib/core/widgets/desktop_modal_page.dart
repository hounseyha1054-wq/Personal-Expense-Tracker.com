import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/responsive_layout.dart';

/// Shows a routed page as a centered window over the previous screen on tablet
/// and desktop, and as a normal full-screen page on phones.
///
/// Use it with `GetPage(opaque: false, ...)` so the screen behind (with its
/// sidebar) stays visible, dimmed, instead of being replaced by a stretched page.
class DesktopModalPage extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final double maxHeight;

  /// Close the page when the dimmed area is clicked. Keep this off for forms,
  /// so a stray click cannot throw away what the user typed.
  final bool dismissOnBarrierTap;

  const DesktopModalPage({
    super.key,
    required this.child,
    this.maxWidth = 720,
    this.maxHeight = 860,
    this.dismissOnBarrierTap = false,
  });

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) return child;

    final theme = Theme.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: dismissOnBarrierTap ? () => Get.back() : null,
            child: const ColoredBox(color: Colors.black54),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
                child: Material(
                  color: theme.scaffoldBackgroundColor,
                  elevation: 24,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
