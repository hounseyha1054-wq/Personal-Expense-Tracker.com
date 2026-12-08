import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Keyboard shortcuts for the desktop / web layout.
///
/// All bindings use Alt, because browsers keep Ctrl+1..4, Ctrl+N, Ctrl+R and
/// Ctrl+W for themselves and never pass them to the page.
class AppShortcuts {
  AppShortcuts._();

  /// Builds the bindings for a [CallbackShortcuts] widget.
  static Map<ShortcutActivator, VoidCallback> bindings({
    required void Function(int navIndex) onNavigate,
    required VoidCallback onNewTransaction,
    required VoidCallback onRefresh,
    required VoidCallback onShowHelp,
  }) {
    return {
      const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () => onNavigate(0),
      const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () => onNavigate(1),
      const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () => onNavigate(3),
      const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () => onNavigate(4),
      const SingleActivator(LogicalKeyboardKey.keyN, alt: true): onNewTransaction,
      const SingleActivator(LogicalKeyboardKey.keyR, alt: true): onRefresh,
      const SingleActivator(LogicalKeyboardKey.keyK, alt: true): onShowHelp,
      const SingleActivator(LogicalKeyboardKey.f1): onShowHelp,
    };
  }

  static void showHelp(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const KeyboardShortcutsDialog(),
    );
  }
}

/// Keyboard shortcuts help dialog
class KeyboardShortcutsDialog extends StatelessWidget {
  const KeyboardShortcutsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.keyboard_outlined),
          const SizedBox(width: 12),
          Expanded(child: Text('keyboard_shortcuts'.tr)),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _item('Alt + 1', 'nav_home'.tr, isDark),
              _item('Alt + 2', 'nav_transactions'.tr, isDark),
              _item('Alt + 3', 'nav_analytics'.tr, isDark),
              _item('Alt + 4', 'nav_profile'.tr, isDark),
              const Divider(height: 24),
              _item('Alt + N', 'add_transaction'.tr, isDark),
              _item('Alt + R', 'shortcut_refresh'.tr, isDark),
              _item('Alt + K / F1', 'keyboard_shortcuts'.tr, isDark),
              _item('Esc', 'cancel'.tr, isDark),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('close'.tr),
        ),
      ],
    );
  }

  Widget _item(String keys, String description, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 120,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Text(
              keys,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(description, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
