import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/formulas.dart';
import '../../providers/analytics_provider.dart';

/// FAZ 2.3 - Haftalık bazda kas grubu başına kaldırılan toplam tonajı (Volume)
/// fl_chart BarChart üzerinden gösteren kart.
class MuscleVolumeChartCard extends ConsumerWidget {
  const MuscleVolumeChartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rangeDays = ref.watch(selectedVolumeRangeDaysProvider);
    final muscleData = ref.watch(muscleGroupVolumeProvider);

    final totalPeriodVolume = muscleData.fold<double>(
      0.0,
      (sum, item) => sum + item.totalVolume,
    );
    final maxMuscleVolume = muscleData.isEmpty
        ? 0.0
        : muscleData
            .map((m) => m.totalVolume)
            .reduce((a, b) => a > b ? a : b);

    final nonZeroMuscles = muscleData
        .where((m) => m.totalVolume > 0)
        .toList()
      ..sort((a, b) => b.totalVolume.compareTo(a.totalVolume));
    final topSummary = nonZeroMuscles.isEmpty
        ? 'Son $rangeDays gün için kayıtlı kas grubu hacmi bulunmuyor.'
        : 'Son $rangeDays gün özeti: ${nonZeroMuscles.take(3).map((m) => '${m.muscleGroup} ${WorkoutFormulas.formatWeight(m.totalVolume)} kg (${m.setsCount} set)').join(', ')}.';

    return Card(
      key: const Key('muscle_volume_chart_card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSizes.p12,
              runSpacing: AppSizes.p8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kas Grubu Başına Hacim (Tonaj) Dağılımı',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Seçili periyotta toplam kaldırılan tonaj: ${WorkoutFormulas.formatWeight(totalPeriodVolume)} kg',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entry in const [
                      (7, 'Haftalık (7G)'),
                      (28, 'Aylık (28G)'),
                      (365, 'Yıllık'),
                    ])
                      ChoiceChip(
                        label: Text(
                          entry.$2,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: rangeDays == entry.$1,
                        onSelected: (_) {
                          ref
                              .read(selectedVolumeRangeDaysProvider.notifier)
                              .state = entry.$1;
                        },
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p20),

            Semantics(
              label: topSummary,
              child: SizedBox(
                height: 230,
                child: BarChart(
                  BarChartData(
                    maxY: (maxMuscleVolume * 1.25).clamp(100.0, double.infinity),
                    minY: 0,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => const FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 48,
                          getTitlesWidget: (value, _) => Text(
                            '${value.toInt()}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 34,
                          getTitlesWidget: (value, _) {
                            final idx = value.toInt();
                            if (idx < 0 || idx >= muscleData.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                muscleData[idx].shortLabel,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final item = muscleData[group.x];
                          return BarTooltipItem(
                            '${item.muscleGroup}\n'
                            '${WorkoutFormulas.formatWeight(item.totalVolume)} kg (${item.setsCount} set)',
                            const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                    barGroups: List.generate(muscleData.length, (index) {
                      final item = muscleData[index];
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: item.totalVolume,
                            width: 16,
                            color: item.totalVolume > 0
                                ? AppColors.accent
                                : AppColors.surfaceVariant,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p12),
            Text(
              topSummary,
              key: const Key('muscle_volume_accessible_summary'),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
