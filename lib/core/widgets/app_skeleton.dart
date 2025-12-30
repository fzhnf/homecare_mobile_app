import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';

/// A skeleton loading placeholder matching shadcn/ui Skeleton.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  /// Width of skeleton. Defaults to full width.
  final double? width;

  /// Height of skeleton. Defaults to 16.
  final double? height;

  /// Border radius. Defaults to medium radius.
  final BorderRadius? borderRadius;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height ?? 16,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? AppRadius.borderRadiusMd,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                AppColors.muted,
                Color(0xFFE8EEF4),
                AppColors.muted,
              ],
              stops: [
                _animation.value - 1,
                _animation.value,
                _animation.value + 1,
              ].map((s) => s.clamp(0.0, 1.0)).toList(),
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton for text content.
class TextSkeleton extends StatelessWidget {
  const TextSkeleton({
    super.key,
    this.lines = 1,
    this.lastLineWidth = 0.6,
  });

  final int lines;
  final double lastLineWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(lines, (index) {
        final isLast = index == lines - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
          child: FractionallySizedBox(
            widthFactor: isLast && lines > 1 ? lastLineWidth : 1.0,
            alignment: Alignment.centerLeft,
            child: const AppSkeleton(height: 14),
          ),
        );
      }),
    );
  }
}

/// Skeleton for a stats card.
class StatsCardSkeleton extends StatelessWidget {
  const StatsCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusXxl,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSkeleton(width: 80, height: 12),
          const SizedBox(height: 8),
          const AppSkeleton(width: 60, height: 24),
          const SizedBox(height: 4),
          const AppSkeleton(width: 100, height: 10),
        ],
      ),
    );
  }
}

/// Skeleton for a list item.
class ListItemSkeleton extends StatelessWidget {
  const ListItemSkeleton({
    super.key,
    this.hasAvatar = false,
    this.hasSubtitle = true,
    this.hasTrailing = false,
  });

  final bool hasAvatar;
  final bool hasSubtitle;
  final bool hasTrailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          if (hasAvatar) ...[
            const AppSkeleton(
              width: 40,
              height: 40,
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppSkeleton(width: 120, height: 14),
                if (hasSubtitle) ...[
                  const SizedBox(height: 6),
                  const AppSkeleton(width: 80, height: 12),
                ],
              ],
            ),
          ),
          if (hasTrailing) ...[
            const SizedBox(width: 12),
            const AppSkeleton(width: 60, height: 14),
          ],
        ],
      ),
    );
  }
}

/// Skeleton for a table row.
class TableRowSkeleton extends StatelessWidget {
  const TableRowSkeleton({
    super.key,
    this.columns = 5,
  });

  final int columns;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: List.generate(columns, (index) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: AppSkeleton(
                width: index == 0 ? 80 : 60,
                height: 14,
              ),
            ),
          );
        }),
      ),
    );
  }
}
