import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_decorations.dart';

/// A card component matching shadcn/ui Card design.
/// Provides header, title, description, content, and footer slots.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.header,
    this.title,
    this.titleWidget,
    this.description,
    this.descriptionWidget,
    this.content,
    this.footer,
    this.padding,
    this.margin,
    this.borderColor,
    this.backgroundColor,
    this.elevation = 0,
    this.onTap,
  });

  /// Optional custom header widget (replaces title area).
  final Widget? header;

  /// Card title text.
  final String? title;

  /// Custom title widget (overrides title string).
  final Widget? titleWidget;

  /// Card description text.
  final String? description;

  /// Custom description widget (overrides description string).
  final Widget? descriptionWidget;

  /// Main content of the card.
  final Widget? content;

  /// Footer widget.
  final Widget? footer;

  /// Custom padding. Defaults to 24px.
  final EdgeInsets? padding;

  /// Card margin.
  final EdgeInsets? margin;

  /// Custom border color.
  final Color? borderColor;

  /// Custom background color.
  final Color? backgroundColor;

  /// Card elevation (for shadow).
  final double elevation;

  /// Callback when card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      padding: padding ?? AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.card,
        borderRadius: AppRadius.borderRadiusXxl,
        border: Border.all(color: borderColor ?? AppColors.border, width: 1),
        boxShadow: elevation > 0 ? AppShadows.sm : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null) header!,
          if (header == null &&
              (title != null ||
                  titleWidget != null ||
                  description != null ||
                  descriptionWidget != null))
            _buildHeader(),
          if (content != null) content!,
          if (footer != null) ...[const SizedBox(height: 16), footer!],
        ],
      ),
    );

    Widget result = cardContent;

    if (onTap != null) {
      result = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.borderRadiusXxl,
          child: cardContent,
        ),
      );
    }

    if (margin != null) {
      result = Padding(padding: margin!, child: result);
    }

    return result;
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.only(
        bottom: content != null || footer != null ? 16 : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titleWidget != null)
            titleWidget!
          else if (title != null)
            Text(
              title!,
              style: AppTypography.h3.copyWith(color: AppColors.cardForeground),
            ),
          if (descriptionWidget != null) ...[
            const SizedBox(height: 4),
            descriptionWidget!,
          ] else if (description != null) ...[
            const SizedBox(height: 4),
            Text(
              description!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A compact card variant for stats/metrics display.
class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.accentColor,
    this.backgroundColor,
    this.foregroundColor,
    this.onTap,
    this.showAccentBar = true,
  });

  /// Label text (uppercase style at top).
  final String label;

  /// Main value display.
  final String value;

  /// Optional subtitle text.
  final String? subtitle;

  /// Optional icon.
  final IconData? icon;

  /// Icon color.
  final Color? iconColor;

  /// Icon background color.
  final Color? iconBackgroundColor;

  /// Accent bar color at bottom.
  final Color? accentColor;

  /// Card background color (for gradient cards).
  final Color? backgroundColor;

  /// Text color (for colored backgrounds).
  final Color? foregroundColor;

  /// Tap callback.
  final VoidCallback? onTap;

  /// Whether to show accent bar at bottom.
  final bool showAccentBar;

  @override
  Widget build(BuildContext context) {
    final isColoredCard = backgroundColor != null;
    final textColor =
        foregroundColor ??
        (isColoredCard ? Colors.white : AppColors.foreground);
    final mutedTextColor =
        foregroundColor?.withValues(alpha: 0.8) ??
        (isColoredCard
            ? Colors.white.withValues(alpha: 0.8)
            : AppColors.mutedForeground);

    Widget cardContent = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.card,
        borderRadius: AppRadius.borderRadiusXxl,
        border: isColoredCard
            ? null
            : Border.all(
                color: accentColor?.withValues(alpha: 0.3) ?? AppColors.border,
                width: 1,
              ),
        boxShadow: isColoredCard ? AppShadows.lg : AppShadows.sm,
      ),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          // Decorative background icon for colored cards
          if (icon != null && isColoredCard)
            Positioned(
              bottom: -16,
              right: -16,
              child: Transform.rotate(
                angle: 0.2,
                child: Icon(
                  icon,
                  size: 80,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Label
                        Text(
                          label,
                          style: AppTypography.statLabel.copyWith(color: mutedTextColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Value
                        Text(
                          value,
                          style: AppTypography.statValue.copyWith(color: textColor),
                        ),
                      ],
                    ),
                  ),
                  // Icon container
                  if (icon != null)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color:
                            iconBackgroundColor ??
                            (isColoredCard
                                ? Colors.white.withValues(alpha: 0.2)
                                : accentColor?.withValues(alpha: 0.1) ??
                                      AppColors.muted),
                        borderRadius: AppRadius.borderRadiusLg,
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color:
                            iconColor ??
                            (isColoredCard
                                ? Colors.white
                                : accentColor ?? AppColors.primary),
                      ),
                    ),
                ],
              ),
              // Subtitle
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: AppTypography.tiny.copyWith(color: mutedTextColor),
                ),
              ],
            ],
          ),
        ],
      ),
    );

    // Add accent bar at bottom for non-colored cards
    if (showAccentBar && !isColoredCard && accentColor != null) {
      cardContent = ClipRRect(
        borderRadius: AppRadius.borderRadiusXxl,
        child: Stack(
          children: [
            cardContent,
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(height: 4, color: accentColor),
            ),
          ],
        ),
      );
    }

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.borderRadiusXxl,
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

/// A gradient action card for navigation links.
class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.gradient,
    this.backgroundColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Gradient? gradient;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderRadiusXxl,
        child: AnimatedContainer(
          duration: AppDurations.normal,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null ? backgroundColor : null,
            borderRadius: AppRadius.borderRadiusXxl,
            boxShadow: AppShadows.lg,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: AppRadius.borderRadiusXl,
                ),
                child: Icon(icon, size: 24, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.h4.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
