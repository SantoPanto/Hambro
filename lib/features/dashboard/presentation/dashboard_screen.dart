import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/formulas.dart';
import '../../workout_session/providers/active_workout_provider.dart';
import '../providers/dashboard_provider.dart';
import 'widgets/volume_heatmap_card.dart';

class DashboardScreen extends ConsumerWidget {
  final VoidCallback onStartQuickWorkout;

  const DashboardScreen({
    super.key,
    required this.onStartQuickWorkout,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final activeWorkout = ref.watch(activeWorkoutProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final compactAppBarAction = screenWidth < 400 || textScale >= 1.5;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hambro • Genel Bakış',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.p12),
            child: compactAppBarAction
                ? IconButton.filled(
                    key: const Key('dashboard_start_workout_button'),
                    tooltip: activeWorkout.isActive
                        ? 'Oturuma Dön'
                        : 'Antrenmana Başla',
                    onPressed: () {
                      if (!activeWorkout.isActive) {
                        ref
                            .read(activeWorkoutProvider.notifier)
                            .startWorkout();
                      }
                      onStartQuickWorkout();
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                    ),
                    icon: Icon(
                      activeWorkout.isActive
                          ? Icons.bolt_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  )
                : ElevatedButton.icon(
                    key: const Key('dashboard_start_workout_button'),
                    onPressed: () {
                      if (!activeWorkout.isActive) {
                        ref
                            .read(activeWorkoutProvider.notifier)
                            .startWorkout();
                      }
                      onStartQuickWorkout();
                    },
                    icon: Icon(
                      activeWorkout.isActive
                          ? Icons.bolt_rounded
                          : Icons.play_arrow_rounded,
                      size: 18,
                    ),
                    label: Text(
                      activeWorkout.isActive
                          ? 'Oturuma Dön'
                          : 'Antrenmana Başla',
                    ),
                  ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: statsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Text(
                'İstatistikler yüklenemedi: $err',
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
            data: (stats) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p16,
                  AppSizes.p12,
                  AppSizes.p16,
                  96,
                ),
                children: [
                  // 1. Özet Metrik Kartları (Responsive Grid/Wrap)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isSingleColumn =
                          constraints.maxWidth < 360 || textScale >= 1.5;
                      final isWide =
                          !isSingleColumn &&
                          constraints.maxWidth >= AppSizes.mobileBreakpoint;
                      final itemWidth = isSingleColumn
                          ? constraints.maxWidth
                          : isWide
                              ? (constraints.maxWidth - (AppSizes.p12 * 3)) / 4
                              : (constraints.maxWidth - AppSizes.p12) / 2;

                      return Wrap(
                        spacing: AppSizes.p12,
                        runSpacing: AppSizes.p12,
                        children: [
                          SizedBox(
                            width: itemWidth,
                            child: _StatCard(
                              title: 'Toplam Hacim',
                              value:
                                  '${WorkoutFormulas.formatWeight(stats.totalVolume)} kg',
                              icon: Icons.scale_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: _StatCard(
                              title: 'Antrenman',
                              value: '${stats.totalWorkouts}',
                              icon: Icons.fitness_center_rounded,
                              color: AppColors.accent,
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: _StatCard(
                              title: 'Tamamlanan Set',
                              value: '${stats.totalSets}',
                              icon: Icons.done_all_rounded,
                              color: AppColors.warning,
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: _StatCard(
                              title: 'Aktif Gün',
                              value: '${stats.activeDaysCount}',
                              icon: Icons.calendar_month_rounded,
                              color: const Color(0xFFA855F7),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSizes.p16),

                  // 2. Takvim ve Isı Haritası (Heatmap) Modülü (Faz 1.5)
                  VolumeHeatmapCard(stats: stats),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSizes.p12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
