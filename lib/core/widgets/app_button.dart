import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_decorations.dart';

/// Button variants matching shadcn/ui Button component.
enum ButtonVariant {
  /// Primary filled button (blue background)
  primary,

  /// Destructive button (red background)
  destructive,

  /// Outlined button (border only)
  outline,

  /// Secondary button (muted background)
  secondary,

  /// Ghost button (transparent, hover effect only)
  ghost,

  /// Link-style button (text only)
  link,
}

/// Button sizes matching shadcn/ui Button component.
enum ButtonSize {
  /// Small: height 32px
  sm,

  /// Medium (default): height 36px
  md,

  /// Large: height 40px
  lg,

  /// Icon only: square button
  icon,
}

/// A button component that matches shadcn/ui Button design.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.md,
    this.isLoading = false,
    this.icon,
    this.iconPosition = ButtonIconPosition.start,
    this.fullWidth = false,
  });

  /// Callback when button is pressed. Set to null to disable.
  final VoidCallback? onPressed;

  /// Button content (usually Text widget).
  final Widget child;

  /// Visual style variant.
  final ButtonVariant variant;

  /// Size variant.
  final ButtonSize size;

  /// Shows loading spinner when true.
  final bool isLoading;

  /// Optional icon to display.
  final IconData? icon;

  /// Position of icon relative to text.
  final ButtonIconPosition iconPosition;

  /// Whether button should take full width.
  final bool fullWidth;

  @override
  State<AppButton> createState() => _AppButtonState();
}

enum ButtonIconPosition { start, end }

class _AppButtonState extends State<AppButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        width: widget.fullWidth ? double.infinity : null,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isDisabled ? null : widget.onPressed,
            borderRadius: AppRadius.borderRadiusLg,
            child: AnimatedContainer(
              duration: AppDurations.fast,
              padding: _getPadding(),
              decoration: _getDecoration(isDisabled),
              child: _buildContent(isDisabled),
            ),
          ),
        ),
      ),
    );
  }

  EdgeInsets _getPadding() {
    switch (widget.size) {
      case ButtonSize.sm:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
      case ButtonSize.md:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case ButtonSize.lg:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 10);
      case ButtonSize.icon:
        return const EdgeInsets.all(8);
    }
  }

  BoxDecoration _getDecoration(bool isDisabled) {
    final opacity = isDisabled ? 0.5 : 1.0;

    switch (widget.variant) {
      case ButtonVariant.primary:
        return BoxDecoration(
          color: AppColors.primary.withValues(alpha: opacity),
          borderRadius: AppRadius.borderRadiusLg,
          boxShadow: _isHovered && !isDisabled ? AppShadows.md : null,
        );

      case ButtonVariant.destructive:
        return BoxDecoration(
          color: AppColors.destructive.withValues(alpha: opacity),
          borderRadius: AppRadius.borderRadiusLg,
          boxShadow: _isHovered && !isDisabled ? AppShadows.md : null,
        );

      case ButtonVariant.outline:
        return BoxDecoration(
          color: _isHovered && !isDisabled
              ? AppColors.muted.withValues(alpha: 0.5)
              : Colors.transparent,
          borderRadius: AppRadius.borderRadiusLg,
          border: Border.all(
            color: AppColors.border.withValues(alpha: opacity),
            width: 1,
          ),
        );

      case ButtonVariant.secondary:
        return BoxDecoration(
          color:
              (_isHovered && !isDisabled
                      ? AppColors.muted
                      : AppColors.muted.withValues(alpha: 0.7))
                  .withValues(alpha: opacity),
          borderRadius: AppRadius.borderRadiusLg,
        );

      case ButtonVariant.ghost:
        return BoxDecoration(
          color: _isHovered && !isDisabled
              ? AppColors.muted.withValues(alpha: 0.5)
              : Colors.transparent,
          borderRadius: AppRadius.borderRadiusLg,
        );

      case ButtonVariant.link:
        return const BoxDecoration();
    }
  }

  Color _getForegroundColor(bool isDisabled) {
    final opacity = isDisabled ? 0.5 : 1.0;

    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppColors.primaryForeground.withValues(alpha: opacity);
      case ButtonVariant.destructive:
        return AppColors.destructiveForeground.withValues(alpha: opacity);
      case ButtonVariant.outline:
      case ButtonVariant.secondary:
      case ButtonVariant.ghost:
        return AppColors.foreground.withValues(alpha: opacity);
      case ButtonVariant.link:
        return AppColors.primary.withValues(alpha: opacity);
    }
  }

  Widget _buildContent(bool isDisabled) {
    final color = _getForegroundColor(isDisabled);
    final iconSize = widget.size == ButtonSize.sm ? 14.0 : 16.0;

    if (widget.isLoading) {
      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      );
    }

    final List<Widget> children = [];

    if (widget.icon != null &&
        widget.iconPosition == ButtonIconPosition.start) {
      children.add(Icon(widget.icon, size: iconSize, color: color));
      if (widget.size != ButtonSize.icon) {
        children.add(const SizedBox(width: 6));
      }
    }

    if (widget.size != ButtonSize.icon) {
      children.add(
        DefaultTextStyle(
          style:
              (widget.size == ButtonSize.sm
                      ? AppTypography.buttonSmall
                      : AppTypography.button)
                  .copyWith(
                    color: color,
                    decoration: widget.variant == ButtonVariant.link
                        ? TextDecoration.underline
                        : null,
                  ),
          child: widget.child,
        ),
      );
    }

    if (widget.icon != null && widget.iconPosition == ButtonIconPosition.end) {
      if (widget.size != ButtonSize.icon) {
        children.add(const SizedBox(width: 6));
      }
      children.add(Icon(widget.icon, size: iconSize, color: color));
    }

    if (widget.size == ButtonSize.icon && widget.icon != null) {
      return Icon(widget.icon, size: iconSize, color: color);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }
}

/// Convenience constructors for common button variants.
extension AppButtonHelpers on AppButton {
  /// Creates a primary button.
  static AppButton primary({
    required VoidCallback? onPressed,
    required Widget child,
    bool isLoading = false,
    IconData? icon,
    bool fullWidth = false,
  }) {
    return AppButton(
      onPressed: onPressed,
      variant: ButtonVariant.primary,
      isLoading: isLoading,
      icon: icon,
      fullWidth: fullWidth,
      child: child,
    );
  }

  /// Creates a destructive button.
  static AppButton destructive({
    required VoidCallback? onPressed,
    required Widget child,
    bool isLoading = false,
    IconData? icon,
  }) {
    return AppButton(
      onPressed: onPressed,
      variant: ButtonVariant.destructive,
      isLoading: isLoading,
      icon: icon,
      child: child,
    );
  }

  /// Creates an outline button.
  static AppButton outline({
    required VoidCallback? onPressed,
    required Widget child,
    IconData? icon,
  }) {
    return AppButton(
      onPressed: onPressed,
      variant: ButtonVariant.outline,
      icon: icon,
      child: child,
    );
  }

  /// Creates an icon-only button.
  static AppButton icon({
    required VoidCallback? onPressed,
    required IconData icon,
    ButtonVariant variant = ButtonVariant.ghost,
  }) {
    return AppButton(
      onPressed: onPressed,
      variant: variant,
      size: ButtonSize.icon,
      icon: icon,
      child: const SizedBox.shrink(),
    );
  }
}
