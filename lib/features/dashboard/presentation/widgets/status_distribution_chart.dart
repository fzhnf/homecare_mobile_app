import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';

/// Status distribution pie chart widget.
class StatusDistributionChart extends StatefulWidget {
  const StatusDistributionChart({
    super.key,
    required this.data,
    required this.title,
    this.unit = 'data',
    this.height = 200,
  });

  /// Data: list of maps with 'status', 'label', 'count', and optional 'color'.
  final List<Map<String, dynamic>> data;
  final String title;
  final String unit;
  final double height;

  @override
  State<StatusDistributionChart> createState() =>
      _StatusDistributionChartState();
}

class _StatusDistributionChartState extends State<StatusDistributionChart> {
  int touchedIndex = -1;

  List<Color> get _defaultColors => [
    AppColors.statusPending, // perlu_persetujuan - yellow/amber
    AppColors.chart2, // belum_diisi - cyan
    AppColors.primary, // belum_dibuat_tagihan - blue
    AppColors.secondary, // selesai - green
    AppColors.destructive, // batal - red
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return _buildEmptyState();
    }

    final total = widget.data.fold<int>(
      0,
      (sum, item) => sum + ((item['count'] as num?)?.toInt() ?? 0),
    );

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusXxl,
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: AppTypography.h4.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 4),
          Text(
            'Total: $total ${widget.unit}',
            style: AppTypography.caption.copyWith(
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              children: [
                // Pie chart
                SizedBox(
                  width: 100,
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              touchedIndex = -1;
                              return;
                            }
                            touchedIndex = pieTouchResponse
                                .touchedSection!
                                .touchedSectionIndex;
                          });
                        },
                      ),
                      borderData: FlBorderData(show: false),
                      sectionsSpace: 2,
                      centerSpaceRadius: 25,
                      sections: _generateSections(total),
                    ),
                  ),
                ),
                const SizedBox(width: 24), // The Gap requested by user
                // Legend
                Expanded(child: _buildLegend()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _generateSections(int total) {
    return widget.data.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final count = (item['count'] as num?)?.toInt() ?? 0;
      final isTouched = index == touchedIndex;
      final radius = isTouched ? 35.0 : 30.0;
      final color = _getColorForIndex(index, item);

      return PieChartSectionData(
        color: color,
        value: count.toDouble(),
        title: '',
        radius: radius,
        badgeWidget: isTouched
            ? Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  count.toString(),
                  style: AppTypography.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        badgePositionPercentageOffset: 1.5,
      );
    }).toList();
  }

  Color _getColorForIndex(int index, Map<String, dynamic> item) {
    // Check if color is provided
    if (item['color'] != null) {
      final colorValue = item['color'];
      if (colorValue is Color) return colorValue;
      if (colorValue is int) return Color(colorValue);
    }
    // Fallback to default colors
    return _defaultColors[index % _defaultColors.length];
  }

  Widget _buildLegend() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: widget.data.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final label =
              item['label'] as String? ?? item['status'] as String? ?? '';
          final count = (item['count'] as num?)?.toInt() ?? 0;
          final color = _getColorForIndex(index, item);
          final isTouched = index == touchedIndex;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: isTouched
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.5),
                              blurRadius: 4,
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      color: isTouched
                          ? AppColors.foreground
                          : AppColors.mutedForeground,
                      fontWeight: isTouched
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  count.toString(),
                  style: AppTypography.caption.copyWith(
                    color: isTouched ? color : AppColors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusXxl,
        boxShadow: AppShadows.sm,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart_outline_rounded,
              size: 48,
              color: AppColors.mutedForeground.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada data distribusi',
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
