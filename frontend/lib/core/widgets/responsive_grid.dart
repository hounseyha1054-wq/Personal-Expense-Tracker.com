import 'package:flutter/material.dart';
import '../utils/responsive_layout.dart';
import 'responsive_chart_container.dart';

/// A responsive grid that automatically adjusts columns based on screen size
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double? spacing;
  final double? runSpacing;
  final int? mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final double? childAspectRatio;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing,
    this.runSpacing,
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
    this.childAspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final isTablet = context.isTablet;
    final isDesktop = context.isDesktop;

    // Determine columns based on screen size
    final int columns = isDesktop
        ? (desktopColumns ?? 3)
        : isTablet
            ? (tabletColumns ?? 2)
            : (mobileColumns ?? 1);

    // Calculate spacing
    final double effectiveSpacing = spacing ??
        (isDesktop ? 20 : isTablet ? 16 : 12);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: effectiveSpacing,
        mainAxisSpacing: runSpacing ?? effectiveSpacing,
        childAspectRatio: childAspectRatio ?? 1.0,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// Responsive wrap layout for flexible content
class ResponsiveWrap extends StatelessWidget {
  final List<Widget> children;
  final double? spacing;
  final double? runSpacing;
  final WrapAlignment alignment;

  const ResponsiveWrap({
    super.key,
    required this.children,
    this.spacing,
    this.runSpacing,
    this.alignment = WrapAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveSpacing = spacing ?? ResponsiveSpacing.getGridSpacing(context);

    return Wrap(
      spacing: effectiveSpacing,
      runSpacing: runSpacing ?? effectiveSpacing,
      alignment: alignment,
      children: children,
    );
  }
}

/// Responsive card grid for dashboard-style layouts
class ResponsiveCardGrid extends StatelessWidget {
  final List<Widget> cards;
  final double? maxCardWidth;
  final double? minCardWidth;

  const ResponsiveCardGrid({
    super.key,
    required this.cards,
    this.maxCardWidth = 400,
    this.minCardWidth = 280,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = ResponsiveSpacing.getGridSpacing(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate number of columns based on available width
        final availableWidth = constraints.maxWidth;
        final int columns = (availableWidth / (minCardWidth! + spacing)).floor().clamp(1, 4);
        
        // Build rows
        final List<Widget> rows = [];
        for (int i = 0; i < cards.length; i += columns) {
          final end = (i + columns).clamp(0, cards.length);
          final rowCards = cards.sublist(i, end);
          
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int j = 0; j < rowCards.length; j++) ...[
                    Expanded(child: rowCards[j]),
                    if (j < rowCards.length - 1) SizedBox(width: spacing),
                  ],
                  // Add empty space for incomplete rows
                  for (int j = rowCards.length; j < columns; j++) ...[
                    if (j > 0) SizedBox(width: spacing),
                    const Expanded(child: SizedBox()),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Responsive two-column layout (sidebar + content)
class ResponsiveTwoColumn extends StatelessWidget {
  final Widget sidebar;
  final Widget content;
  final double sidebarWidth;
  final double? spacing;

  const ResponsiveTwoColumn({
    super.key,
    required this.sidebar,
    required this.content,
    this.sidebarWidth = 300,
    this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final effectiveSpacing = spacing ?? ResponsiveSpacing.getGridSpacing(context);

    if (isMobile) {
      // Stack vertically on mobile
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sidebar,
          SizedBox(height: effectiveSpacing),
          content,
        ],
      );
    }

    // Side-by-side on tablet/desktop
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: sidebarWidth,
          child: sidebar,
        ),
        SizedBox(width: effectiveSpacing),
        Expanded(child: content),
      ],
    );
  }
}
