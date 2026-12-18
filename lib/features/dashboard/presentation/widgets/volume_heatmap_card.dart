import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/date_extensions.dart';
import '../../../../core/utils/formulas.dart';
import '../../providers/dashboard_provider.dart';

/// GitHub Contribution Grafiği tarzında günlük antrenman aktivitesini ve
/// o günkü toplam kaldırılan hacmi (Volume = Ağırlık x Tekrar x Set) gösteren Isı Haritası kartı.
class VolumeHeatmapCard extends ConsumerWidget {
  final DashboardStats stats;

  const VolumeHeatmapCard({
    super.key,
    required this.stats,
  });

  /// Günlük hacme göre 5 kademeli renk yoğunluğu döner (GitHub tarzı).
  Color _getHeatColor(double volume, double maxVolume) {
    if (volume <= 0) {
      return AppColors.surfaceVariant;
    }
    if (maxVolume <= 0) {
      return AppColors.primary;
    }

    final ratio = (volume / maxVolume).clamp(0.0, 1.0);
    if (ratio <= 0.25) {
      return AppColors.primary.withValues(alpha: 0.30);
    } else if (ratio <= 0.50) {
      return AppColors.primary.withValues(alpha: 0.52);
    } else if (ratio <= 0.75) {
      return AppColors.primary.withValues(alpha: 0.76);
    } else {
      return AppColors.primary;
    }
  }

  /// Son [weeksCount] haftalık (Pazartesi..Pazar) tarih matrisini üretir.
  List<List<DateTime>> _buildWeeksMatrix(DateTime today, int weeksCount) {
    // Bu haftanın Pazartesi gününü bul
    final currentWeekMonday =
        today.subtract(Duration(days: today.weekday - 1)).dateOnly;
    final startMonday =
        currentWeekMonday.subtract(Duration(days: (weeksCount - 1) * 7));

    return List.generate(weeksCount, (weekIndex) {
      final weekStart = startMonday.add(Duration(days: weekIndex * 7));
      return List.generate(7, (dayIndex) {
        return weekStart.add(Duration(days: dayIndex)).dateOnly;
      });
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedHeatmapDateProvider);
    final today = DateTime.now().dateOnly;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Ekran genişliğine göre (Masaüstü: 20 hafta, Mobil: 14 hafta) göster
        final weeksCount =
            constraints.maxWidth >= AppSizes.mobileBreakpoint ? 20 : 14;
        final weeks = _buildWeeksMatrix(today, weeksCount);

        final selectedVolume = stats.volumeForDay(selectedDate);
        final selectedSessions = stats.sessionsForDay(selectedDate);
        final selectedSetsCount = selectedSessions.fold<int>(
          0,
          (sum, s) => sum + s.sets.length,
        );

        return Card(
          key: const Key('volume_heatmap_card'),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Başlık ve Renk Skalası (Az -> Çok Hacim)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSizes.p12,
                  runSpacing: AppSizes.p8,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Antrenman ve Hacim Isı Haritası',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Günlük toplam hacim (Ağırlık × Tekrar × Set) yoğunluğu',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    // Renk Lejantı
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Az',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        for (final alpha in [0.0, 0.30, 0.52, 0.76, 1.0])
                          Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: alpha == 0.0
                                  ? AppColors.surfaceVariant
                                  : AppColors.primary.withValues(alpha: alpha),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        const SizedBox(width: 6),
                        const Text(
                          'Çok',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p16),

                // GitHub Tarzı Isı Haritası Izgarası
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sol Gün Etiketleri (Pzt, Çar, Cum, Paz)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _DayLabel('Pzt'),
                          _DayLabel('Sal'),
                          _DayLabel('Çar'),
                          _DayLabel('Per'),
                          _DayLabel('Cum'),
                          _DayLabel('Cmt'),
                          _DayLabel('Paz'),
                        ],
                      ),
                      const SizedBox(width: AppSizes.p8),

                      // Hafta Sütunları
                      ...weeks.map((weekDays) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: Column(
                            children: weekDays.map((day) {
                              final isFuture = day.isAfter(today);
                              final dayVolume = stats.volumeForDay(day);
                              final isSelected = day.isSameDay(selectedDate);
                              final dateFormatted =
                                  DateFormat('dd.MM.yyyy').format(day);

                              final cellSummary = dayVolume > 0
                                  ? '$dateFormatted: ${WorkoutFormulas.formatWeight(dayVolume)} kg'
                                  : '$dateFormatted: Antrenman yok';

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Semantics(
                                  button: !isFuture,
                                  selected: isSelected,
                                  label: cellSummary,
                                  child: Tooltip(
                                    message: cellSummary,
                                    child: InkWell(
                                      key: Key(
                                        'heatmap_cell_${day.year}_${day.month}_${day.day}',
                                      ),
                                      onTap: isFuture
                                          ? null
                                          : () {
                                              ref
                                                  .read(
                                                    selectedHeatmapDateProvider
                                                        .notifier,
                                                  )
                                                  .state = day;
                                            },
                                      borderRadius: BorderRadius.circular(4),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 140),
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: isFuture
                                              ? AppColors.surfaceVariant
                                                  .withValues(alpha: 0.35)
                                              : _getHeatColor(
                                                  dayVolume,
                                                  stats.maxDailyVolume,
                                                ),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: isSelected
                                              ? Border.all(
                                                  color: AppColors.textPrimary,
                                                  width: 1.8,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.p16),
                const Divider(color: AppColors.border, height: 1),
                const SizedBox(height: AppSizes.p12),

                // Seçili Günün Hacim ve Antrenman Detayı (Erişilebilir Metin Özeti)
                Semantics(
                  container: true,
                  label:
                      'Seçili tarih ${DateFormat('dd.MM.yyyy').format(selectedDate)}, hacim ${WorkoutFormulas.formatWeight(selectedVolume)} kg, ${selectedSessions.length} antrenman, $selectedSetsCount tamamlanan set',
                  child: Container(
                    key: const Key('selected_day_volume_summary'),
                    padding: const EdgeInsets.all(AppSizes.p12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSizes.p12,
                      runSpacing: AppSizes.p8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              selectedVolume > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.calendar_today_rounded,
                              size: 20,
                              color: selectedVolume > 0
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSizes.p12),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    DateFormat('dd.MM.yyyy')
                                        .format(selectedDate),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    selectedVolume > 0
                                        ? '${selectedSessions.length} antrenman • $selectedSetsCount tamamlanan set'
                                        : 'Bu tarihte kayıtlı antrenman bulunmuyor.',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: selectedVolume > 0
                                ? AppColors.primary.withValues(alpha: 0.16)
                                : AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusSm),
                          ),
                          child: Text(
                            '${WorkoutFormulas.formatWeight(selectedVolume)} kg',
                            key: const Key('selected_day_volume_value'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: selectedVolume > 0
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DayLabel extends StatelessWidget {
  final String text;

  const _DayLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 18,
      margin: const EdgeInsets.only(bottom: 5),
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
