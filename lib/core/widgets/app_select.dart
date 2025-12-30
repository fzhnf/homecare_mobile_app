import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_decorations.dart';

/// Item for AppSelect dropdown.
class SelectItem<T> {
  const SelectItem({
    required this.value,
    required this.label,
    this.icon,
    this.subtitle,
  });

  final T value;
  final String label;
  final IconData? icon;
  final String? subtitle;
}

/// A dropdown select component matching shadcn/ui Select design.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.isExpanded = true,
  });

  final List<SelectItem<T>> items;
  final ValueChanged<T?> onChanged;
  final T? value;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: AppRadius.borderRadiusLg,
            border: Border.all(
              color: errorText != null
                  ? AppColors.destructive
                  : AppColors.border,
              width: 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              hint: hint != null
                  ? Text(
                      hint!,
                      style: AppTypography.body.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                    )
                  : null,
              isExpanded: isExpanded,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.mutedForeground,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              borderRadius: AppRadius.borderRadiusLg,
              dropdownColor: AppColors.card,
              style: AppTypography.body.copyWith(color: AppColors.foreground),
              onChanged: enabled ? onChanged : null,
              items: items.map((item) {
                return DropdownMenuItem<T>(
                  value: item.value,
                  child: Row(
                    children: [
                      if (item.icon != null) ...[
                        Icon(
                          item.icon,
                          size: 18,
                          color: AppColors.mutedForeground,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(item.label),
                            if (item.subtitle != null)
                              Text(
                                item.subtitle!,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.mutedForeground,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.destructive,
            ),
          ),
        ],
      ],
    );
  }
}

/// A filter chip group for selecting from predefined options.
class FilterChipGroup<T> extends StatelessWidget {
  const FilterChipGroup({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.label,
    this.allowMultiple = false,
  });

  final List<SelectItem<T>> items;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;
  final String? label;
  final bool allowMultiple;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) {
            final isSelected = selected.contains(item.value);
            return FilterChip(
              label: Text(item.label),
              selected: isSelected,
              onSelected: (value) {
                final newSelection = Set<T>.from(selected);
                if (allowMultiple) {
                  if (value) {
                    newSelection.add(item.value);
                  } else {
                    newSelection.remove(item.value);
                  }
                } else {
                  newSelection.clear();
                  if (value) {
                    newSelection.add(item.value);
                  }
                }
                onChanged(newSelection);
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.15),
              checkmarkColor: AppColors.primary,
              labelStyle: AppTypography.bodySmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.foreground,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.borderRadiusMd,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
