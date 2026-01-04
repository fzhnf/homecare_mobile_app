import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_decorations.dart';

/// Badge variants matching shadcn/ui Badge component.
enum BadgeVariant {
  /// Default style (primary background).
  primary,

  /// Secondary style (muted background).
  secondary,

  /// Destructive style (red).
  destructive,

  /// Outline style (border only).
  outline,

  /// Success style (green).
  success,

  /// Warning style (amber).
  warning,

  /// Info style (blue).
  info,

  /// Amber style.
  amber,

  /// Purple style.
  purple,

  /// Indigo style.
  indigo,
}

/// A badge component matching shadcn/ui Badge design.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.primary,
    this.icon,
    this.iconPosition = BadgeIconPosition.start,
    this.size = BadgeSize.md,
  });

  /// Badge text.
  final String label;

  /// Visual style variant.
  final BadgeVariant variant;

  /// Optional icon.
  final IconData? icon;

  /// Icon position relative to text.
  final BadgeIconPosition iconPosition;

  /// Badge size.
  final BadgeSize size;

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();
    final padding = size == BadgeSize.sm
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 3);
    final iconSize = size == BadgeSize.sm ? 10.0 : 12.0;
    final textStyle = size == BadgeSize.sm
        ? AppTypography.tiny
        : AppTypography.caption;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.borderRadiusMd,
        border: variant == BadgeVariant.outline
            ? Border.all(color: colors.border ?? AppColors.border, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null && iconPosition == BadgeIconPosition.start) ...[
            Icon(icon, size: iconSize, color: colors.foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: textStyle.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (icon != null && iconPosition == BadgeIconPosition.end) ...[
            const SizedBox(width: 4),
            Icon(icon, size: iconSize, color: colors.foreground),
          ],
        ],
      ),
    );
  }

  _BadgeColors _getColors() {
    switch (variant) {
      case BadgeVariant.primary:
        return _BadgeColors(
          background: AppColors.primary,
          foreground: AppColors.primaryForeground,
        );
      case BadgeVariant.secondary:
        return _BadgeColors(
          background: AppColors.muted,
          foreground: AppColors.mutedForeground,
        );
      case BadgeVariant.destructive:
        return _BadgeColors(
          background: AppColors.destructive,
          foreground: AppColors.destructiveForeground,
        );
      case BadgeVariant.outline:
        return _BadgeColors(
          background: Colors.transparent,
          foreground: AppColors.foreground,
          border: AppColors.border,
        );
      case BadgeVariant.success:
        return _BadgeColors(
          background: AppColors.statusSuccess.withValues(alpha: 0.15),
          foreground: AppColors.statusSuccess,
        );
      case BadgeVariant.warning:
        return _BadgeColors(
          background: AppColors.amber.withValues(alpha: 0.15),
          foreground: const Color(0xFFB45309), // Darker amber for text
        );
      case BadgeVariant.info:
        return _BadgeColors(
          background: AppColors.statusInfo.withValues(alpha: 0.15),
          foreground: AppColors.statusInfo,
        );
      case BadgeVariant.purple:
        return _BadgeColors(
          background: AppColors.purple.withValues(alpha: 0.15),
          foreground: AppColors.purple,
        );
      case BadgeVariant.indigo:
        return _BadgeColors(
          background: AppColors.indigo.withValues(alpha: 0.15),
          foreground: AppColors.indigo,
        );
      case BadgeVariant.amber:
        return _BadgeColors(
          background: AppColors.amber.withValues(alpha: 0.15),
          foreground: const Color(0xFFB45309),
        );
    }
  }
}

/// Badge size variants.
enum BadgeSize { sm, md, lg }

/// Icon position in badge.
enum BadgeIconPosition { start, end }

class _BadgeColors {
  const _BadgeColors({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}

/// Status badge specifically for registration/billing statuses.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.size = BadgeSize.md,
    this.compact = false,
  });

  /// Status string to display.
  final String status;

  /// Badge size.
  final BadgeSize size;

  /// Whether to render a compact version (small size).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status.toLowerCase());
    final effectiveSize = compact ? BadgeSize.sm : size;

    return AppBadge(
      label: config.label,
      variant: config.variant,
      icon: config.icon,
      size: effectiveSize,
    );
  }

  _StatusConfig _getStatusConfig(String status) {
    switch (status) {
      case 'perlu_persetujuan':
        return _StatusConfig(
          label: 'Perlu Persetujuan',
          variant: BadgeVariant.purple,
          icon: Icons.hourglass_empty_rounded,
        );
      case 'belum_diisi':
        return _StatusConfig(
          label: 'Belum Diisi',
          variant: BadgeVariant.amber,
          icon: Icons.edit_outlined,
        );
      case 'belum_dibuat_tagihan':
        return _StatusConfig(
          label: 'Siap Billing',
          variant: BadgeVariant.indigo,
          icon: Icons.receipt_long_outlined,
        );
      case 'selesai':
        return _StatusConfig(
          label: 'Selesai',
          variant: BadgeVariant.success,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'batal':
        return _StatusConfig(
          label: 'Batal',
          variant: BadgeVariant.destructive,
          icon: Icons.cancel_outlined,
        );
      case 'lunas':
      case 'sudah_dibayar':
        return _StatusConfig(
          label: 'Lunas',
          variant: BadgeVariant.success,
          icon: Icons.paid_outlined,
        );
      case 'pending':
      case 'belum_dibayar':
        return _StatusConfig(
          label: 'Pending',
          variant: BadgeVariant.warning,
          icon: Icons.access_time_rounded,
        );
      default:
        return _StatusConfig(
          label: status.replaceAll('_', ' ').toUpperCase(),
          variant: BadgeVariant.secondary,
        );
    }
  }
}

class _StatusConfig {
  const _StatusConfig({required this.label, required this.variant, this.icon});

  final String label;
  final BadgeVariant variant;
  final IconData? icon;
}

/// Visit type badge (Home Care, Rawat Jalan, etc.).
class VisitTypeBadge extends StatelessWidget {
  const VisitTypeBadge({
    super.key,
    required this.type,
    this.size = BadgeSize.md,
  });

  final String type;
  final BadgeSize size;

  @override
  Widget build(BuildContext context) {
    final text = type.toLowerCase();
    final Color background;
    final Color foreground;
    final Color border;

    if (text.contains('home')) {
      background = AppColors.secondary.withValues(alpha: 0.2);
      foreground = const Color(0xFF5A8523);
      border = AppColors.secondary.withValues(alpha: 0.3);
    } else if (text.contains('rawat')) {
      background = AppColors.purple.withValues(alpha: 0.1);
      foreground = AppColors.purple;
      border = AppColors.purple.withValues(alpha: 0.2);
    } else {
      background = AppColors.primary.withValues(alpha: 0.1);
      foreground = AppColors.primary;
      border = AppColors.primary.withValues(alpha: 0.2);
    }

    final padding = size == BadgeSize.sm
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 3);
    final textStyle = size == BadgeSize.sm
        ? AppTypography.tiny
        : AppTypography.caption;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.borderRadiusMd,
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        type,
        style: textStyle.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
