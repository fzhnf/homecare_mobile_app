import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_decorations.dart';
import 'app_button.dart';

/// A dialog component matching shadcn/ui Dialog design.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    this.description,
    required this.content,
    this.actions,
    this.showCloseButton = true,
  });

  final String title;
  final String? description;
  final Widget content;
  final List<Widget>? actions;
  final bool showCloseButton;

  /// Shows the dialog.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? description,
    required Widget content,
    List<Widget>? actions,
    bool showCloseButton = true,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AppDialog(
        title: title,
        description: description,
        content: content,
        actions: actions,
        showCloseButton: showCloseButton,
      ),
    );
  }

  /// Shows a confirmation dialog.
  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    String? description,
    String confirmText = 'Konfirmasi',
    String cancelText = 'Batal',
    bool isDestructive = false,
  }) async {
    final result = await show<bool>(
      context: context,
      title: title,
      description: description,
      content: const SizedBox.shrink(),
      actions: [
        AppButton(
          onPressed: () => Navigator.of(context).pop(false),
          variant: ButtonVariant.outline,
          child: Text(cancelText),
        ),
        AppButton(
          onPressed: () => Navigator.of(context).pop(true),
          variant: isDestructive
              ? ButtonVariant.destructive
              : ButtonVariant.primary,
          child: Text(confirmText),
        ),
      ],
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusXxl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTypography.h3.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                  if (showCloseButton)
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.muted.withValues(alpha: 0.5),
                          borderRadius: AppRadius.borderRadiusSm,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 8),
                Text(
                  description!,
                  style: AppTypography.body.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
              // Content
              const SizedBox(height: 16),
              content,
              // Actions
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions!
                      .map(
                        (action) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: action,
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A bottom sheet component matching shadcn/ui Sheet design.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    this.title,
    this.description,
    required this.child,
    this.showDragHandle = true,
    this.showCloseButton = false,
  });

  final String? title;
  final String? description;
  final Widget child;
  final bool showDragHandle;
  final bool showCloseButton;

  /// Shows the bottom sheet.
  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    String? description,
    required Widget child,
    bool showDragHandle = true,
    bool showCloseButton = false,
    bool isScrollControlled = true,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      builder: (context) => AppBottomSheet(
        title: title,
        description: description,
        showDragHandle: showDragHandle,
        showCloseButton: showCloseButton,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxl),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          if (showDragHandle)
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: AppRadius.borderRadiusFull,
              ),
            ),
          // Header
          if (title != null || showCloseButton)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  if (title != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title!,
                            style: AppTypography.h3.copyWith(
                              color: AppColors.foreground,
                            ),
                          ),
                          if (description != null) ...[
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
                    ),
                  if (showCloseButton)
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                ],
              ),
            ),
          // Content
          Flexible(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                title != null ? 16 : 24,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
