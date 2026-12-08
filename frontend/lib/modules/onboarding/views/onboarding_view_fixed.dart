import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/localization/translation_service.dart';

/// Fixed onboarding with proper overflow handling
class OnboardingViewFixed extends StatefulWidget {
  const OnboardingViewFixed({super.key});

  @override
  State<OnboardingViewFixed> createState() => _OnboardingViewFixedState();
}

class _OnboardingViewFixedState extends State<OnboardingViewFixed> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final box = GetStorage();
    await box.write('hasCompletedOnboarding', true);
    await box.write('has_seen_onboarding', true);
    Get.offAllNamed(Routes.login);
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                // Top Bar - Fixed Height
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Language Selector
                      InkWell(
                        onTap: () => _showLanguageModal(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                TranslationService.getLanguageFlag(
                                    TranslationService.currentLanguageCode),
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                TranslationService.currentLanguageCode
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Skip Button
                      if (_currentPage < 2)
                        TextButton(
                          onPressed: _completeOnboarding,
                          child: Text('skip'.tr),
                        ),
                    ],
                  ),
                ),

                // PageView - Takes remaining space
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (page) => setState(() => _currentPage = page),
                    children: [
                      _buildPage(
                        image: 'assets/images/onboarding_1.svg',
                        color: AppColors.primary,
                        title: 'onboarding_title_1'.tr,
                        subtitle: 'onboarding_sub_1'.tr,
                        isDark: isDark,
                      ),
                      _buildPage(
                        image: 'assets/images/onboarding_2.svg',
                        color: const Color(0xFF8B5CF6),
                        title: 'onboarding_title_2'.tr,
                        subtitle: 'onboarding_sub_2'.tr,
                        isDark: isDark,
                      ),
                      _buildPage(
                        image: 'assets/images/onboarding_3.svg',
                        color: const Color(0xFF10B981),
                        title: 'onboarding_title_3'.tr,
                        subtitle: 'onboarding_sub_3'.tr,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),

                // Bottom Controls - Fixed Height
                Container(
                  constraints: const BoxConstraints(maxWidth: 480),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Page Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          final isActive = index == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: isActive ? 24 : 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.primary
                                  : (isDark ? Colors.white24 : Colors.black26),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 20),

                      // Next Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _currentPage == 2 ? 'get_started'.tr : 'next'.tr,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Sign In Link
                      TextButton(
                        onPressed: _completeOnboarding,
                        child: Text('sign_in'.tr),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPage({
    required String image,
    required Color color,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        final maxWidth = constraints.maxWidth;
        // Wide windows (tablet landscape, desktop, web): picture on the left,
        // text on the right. Phones: picture above the text.
        final isWide = maxWidth >= 900 && maxHeight >= 360;

        final illustration = SvgPicture.asset(
          image,
          fit: BoxFit.contain,
          semanticsLabel: title,
          placeholderBuilder: (_) => Icon(
            Icons.image_outlined,
            size: 64,
            color: color.withValues(alpha: 0.4),
          ),
        );

        final text = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: isWide ? TextAlign.start : TextAlign.center,
              style: TextStyle(
                fontSize: isWide ? 34 : 24,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              subtitle,
              textAlign: isWide ? TextAlign.start : TextAlign.center,
              style: TextStyle(
                fontSize: isWide ? 17 : 15,
                color: isDark ? Colors.white70 : const Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ],
        );

        if (isWide) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 420),
                        child: illustration,
                      ),
                    ),
                    const SizedBox(width: 56),
                    Expanded(
                      flex: 4,
                      child: SingleChildScrollView(child: text),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final imageHeight = (maxHeight * 0.45).clamp(140.0, 300.0);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: maxHeight - 32, // Account for padding
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: imageHeight, child: illustration),
                SizedBox(height: maxHeight * 0.06),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: text,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLanguageModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final currentCode = TranslationService.currentLanguageCode;
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Text(
                        'select_language'.tr,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: ListView(
                        controller: scrollController,
                        shrinkWrap: true,
                        children: TranslationService.languages.map((lang) {
                          final isSelected = lang['code'] == currentCode;
                          return ListTile(
                            leading: Text(lang['flag'] ?? '',
                                style: const TextStyle(fontSize: 26)),
                            title: Text(
                              lang['name'] ?? '',
                              style: TextStyle(
                                fontWeight:
                                    isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppColors.primary : null,
                              ),
                            ),
                            subtitle: Text(lang['englishName'] ?? ''),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle_rounded,
                                    color: AppColors.primary)
                                : null,
                            onTap: () async {
                              Navigator.of(ctx).pop();
                              await TranslationService.changeLocale(lang['code']!);
                              setState(() {});
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
