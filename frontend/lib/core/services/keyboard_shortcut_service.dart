import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';

/// Keyboard shortcuts service for desktop platforms
/// Provides common shortcuts for navigation and actions
class KeyboardShortcutService {
  static final KeyboardShortcutService _instance =
      KeyboardShortcutService._internal();
  factory KeyboardShortcutService() => _instance;
  KeyboardShortcutService._internal();

  /// Register keyboard shortcuts for the app
  Map<LogicalKeySet, Intent> get shortcuts => {
        // Navigation shortcuts
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.digit1,
        ): const NavigateHomeIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.digit2,
        ): const NavigateTransactionsIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.digit3,
        ): const NavigateAnalyticsIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.digit4,
        ): const NavigateProfileIntent(),

        // Action shortcuts
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.keyN,
        ): const NewTransactionIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.keyR,
        ): const RefreshIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.keyK,
        ): const SearchIntent(),

        // Common shortcuts
        LogicalKeySet(LogicalKeyboardKey.escape): const CloseDialogIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.control,
          LogicalKeyboardKey.keyW,
        ): const CloseDialogIntent(),
      };

  Map<Type, Action<Intent>> get actions => {
        NavigateHomeIntent: CallbackAction<NavigateHomeIntent>(
          onInvoke: (intent) {
            final dashboardController = Get.find<dynamic>();
            if (dashboardController.runtimeType.toString().contains('Dashboard')) {
              dashboardController.changeNavIndex(0);
            }
            return null;
          },
        ),
        NavigateTransactionsIntent: CallbackAction<NavigateTransactionsIntent>(
          onInvoke: (intent) {
            final dashboardController = Get.find<dynamic>();
            if (dashboardController.runtimeType.toString().contains('Dashboard')) {
              dashboardController.changeNavIndex(1);
            }
            return null;
          },
        ),
        NavigateAnalyticsIntent: CallbackAction<NavigateAnalyticsIntent>(
          onInvoke: (intent) {
            final dashboardController = Get.find<dynamic>();
            if (dashboardController.runtimeType.toString().contains('Dashboard')) {
              dashboardController.changeNavIndex(3);
            }
            return null;
          },
        ),
        NavigateProfileIntent: CallbackAction<NavigateProfileIntent>(
          onInvoke: (intent) {
            final dashboardController = Get.find<dynamic>();
            if (dashboardController.runtimeType.toString().contains('Dashboard')) {
              dashboardController.changeNavIndex(4);
            }
            return null;
          },
        ),
        NewTransactionIntent: CallbackAction<NewTransactionIntent>(
          onInvoke: (intent) {
            Get.toNamed(Routes.addEditTransaction);
            return null;
          },
        ),
        RefreshIntent: CallbackAction<RefreshIntent>(
          onInvoke: (intent) {
            final dashboardController = Get.find<dynamic>();
            if (dashboardController.runtimeType.toString().contains('Dashboard')) {
              dashboardController.refreshDashboard();
            }
            return null;
          },
        ),
        SearchIntent: CallbackAction<SearchIntent>(
          onInvoke: (intent) {
            // Implement search functionality
            Get.snackbar(
              'Search',
              'Search functionality - Ctrl+K',
              snackPosition: SnackPosition.TOP,
              duration: const Duration(seconds: 2),
            );
            return null;
          },
        ),
        CloseDialogIntent: CallbackAction<CloseDialogIntent>(
          onInvoke: (intent) {
            if (Get.isDialogOpen == true) {
              Get.back();
            } else if (Get.isBottomSheetOpen == true) {
              Get.back();
            }
            return null;
          },
        ),
      };
}

// Intent classes
class NavigateHomeIntent extends Intent {
  const NavigateHomeIntent();
}

class NavigateTransactionsIntent extends Intent {
  const NavigateTransactionsIntent();
}

class NavigateAnalyticsIntent extends Intent {
  const NavigateAnalyticsIntent();
}

class NavigateProfileIntent extends Intent {
  const NavigateProfileIntent();
}

class NewTransactionIntent extends Intent {
  const NewTransactionIntent();
}

class RefreshIntent extends Intent {
  const RefreshIntent();
}

class SearchIntent extends Intent {
  const SearchIntent();
}

class CloseDialogIntent extends Intent {
  const CloseDialogIntent();
}

/// Keyboard shortcuts help dialog
class KeyboardShortcutsDialog extends StatelessWidget {
  const KeyboardShortcutsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.keyboard_outlined),
          SizedBox(width: 12),
          Text('Keyboard Shortcuts'),
        ],
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildShortcutCategory('Navigation', [
                _ShortcutItem('Ctrl + 1', 'Go to Dashboard'),
                _ShortcutItem('Ctrl + 2', 'Go to Transactions'),
                _ShortcutItem('Ctrl + 3', 'Go to Analytics'),
                _ShortcutItem('Ctrl + 4', 'Go to Profile'),
              ]),
              const SizedBox(height: 20),
              _buildShortcutCategory('Actions', [
                _ShortcutItem('Ctrl + N', 'New Transaction'),
                _ShortcutItem('Ctrl + R', 'Refresh'),
                _ShortcutItem('Ctrl + K', 'Search'),
              ]),
              const SizedBox(height: 20),
              _buildShortcutCategory('General', [
                _ShortcutItem('Esc', 'Close Dialog'),
                _ShortcutItem('Ctrl + W', 'Close Dialog'),
                _ShortcutItem('?', 'Show this help'),
              ]),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  Widget _buildShortcutCategory(String title, List<_ShortcutItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      item.keys,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      item.description,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _ShortcutItem {
  final String keys;
  final String description;

  _ShortcutItem(this.keys, this.description);
}
