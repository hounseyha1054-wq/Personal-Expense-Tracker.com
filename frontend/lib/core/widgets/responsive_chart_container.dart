import 'package:flutter/material.dart';
import '../utils/responsive_layout.dart';

/// A responsive container specifically optimized for charts
/// Provides better sizing and padding based on screen size
class ResponsiveChartContainer extends StatelessWidget {
  final Widget chart;
  final String? title;
  final Widget? subtitle;
  final List<Widget>? actions;
  final EdgeInsetsGeometry? padding;
  
  const ResponsiveChartContainer({
    super.key,
    required this.chart,
    this.title,
    this.subtitle,
    this.actions,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final isTablet = context.isTablet;
    final isDesktop = context.isDesktop;
    
    // Responsive height based on screen size
    final double chartHeight = isDesktop
        ? 400
        : isTablet
            ? 320
            : 260;
    
    // Responsive padding
    final EdgeInsetsGeometry effectivePadding = padding ??
        EdgeInsets.all(isDesktop ? 24 : isTablet ? 20 : 16);
    
    return Container(
      padding: effectivePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null || actions != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  if (title != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title!,
                            style: TextStyle(
                              fontSize: isDesktop ? 20 : 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            subtitle!,
                          ],
                        ],
                      ),
                    ),
                  if (actions != null) ...actions!,
                ],
              ),
            ),
          SizedBox(
            height: chartHeight,
            child: chart,
          ),
        ],
      ),
    );
  }
}

/// Responsive grid gap calculator
class ResponsiveSpacing {
  static double getGridSpacing(BuildContext context) {
    if (context.isDesktop) return 24;
    if (context.isTablet) return 20;
    return 16;
  }
  
  static double getCardPadding(BuildContext context) {
    if (context.isDesktop) return 24;
    if (context.isTablet) return 20;
    return 16;
  }
  
  static double getSectionSpacing(BuildContext context) {
    if (context.isDesktop) return 32;
    if (context.isTablet) return 24;
    return 20;
  }
}
