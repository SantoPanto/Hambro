import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_extensions.dart';
import '../../workout_session/data/workout_session_model.dart';
import '../../workout_session/providers/active_workout_provider.dart';

/// Ana ekran (Dashboard) ve Isı Haritası (Heatmap) için hesaplanmış özet veriler
class DashboardStats {
  /// Gün bazında toplam kaldırılan hacim (Volume = Ağırlık x Tekrar x Set toplamı)
  final Map<DateTime, double> dailyVolumes;

  /// Gün bazında yapılan antrenman oturumları
  final Map<DateTime, List<WorkoutSessionModel>> dailySessions;

  final int totalWorkouts;
  final double totalVolume;
  final int totalSets;
  final int activeDaysCount;
  final double maxDailyVolume;

  const DashboardStats({
    this.dailyVolumes = const {},
    this.dailySessions = const {},
    this.totalWorkouts = 0,
    this.totalVolume = 0.0,
    this.totalSets = 0,
    this.activeDaysCount = 0,
    this.maxDailyVolume = 0.0,
  });

  double volumeForDay(DateTime day) => dailyVolumes[day.dateOnly] ?? 0.0;

  List<WorkoutSessionModel> sessionsForDay(DateTime day) =>
      dailySessions[day.dateOnly] ?? const [];
}

/// Isı haritasında (Heatmap) üzerine tıklanan/seçilen günü tutan provider
final selectedHeatmapDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now().dateOnly;
});

/// Geçmiş antrenman oturumlarını dinleyerek günlük hacim ısı haritası (Heatmap)
/// ve genel istatistikleri anlık olarak hesaplayan provider.
final dashboardStatsProvider = Provider<AsyncValue<DashboardStats>>((ref) {
  final historyAsync = ref.watch(workoutHistoryProvider);

  return historyAsync.whenData((sessions) {
    final dailyVolumes = <DateTime, double>{};
    final dailySessions = <DateTime, List<WorkoutSessionModel>>{};

    var totalVolume = 0.0;
    var totalSets = 0;
    var maxDailyVolume = 0.0;

    for (final session in sessions) {
      final dayKey = session.startTime.dateOnly;

      // Oturum hacmini (Ağırlık x Tekrar x Set) hesapla
      final sessionVolume = session.totalVolume > 0
          ? session.totalVolume
          : session.sets.fold<double>(
              0.0,
              (sum, s) => sum + (s.weight * s.reps),
            );

      final newDayVolume = (dailyVolumes[dayKey] ?? 0.0) + sessionVolume;
      dailyVolumes[dayKey] = newDayVolume;
      if (newDayVolume > maxDailyVolume) {
        maxDailyVolume = newDayVolume;
      }

      dailySessions.putIfAbsent(dayKey, () => []).add(session);

      totalVolume += sessionVolume;
      totalSets += session.sets.length;
    }

    return DashboardStats(
      dailyVolumes: dailyVolumes,
      dailySessions: dailySessions,
      totalWorkouts: sessions.length,
      totalVolume: totalVolume,
      totalSets: totalSets,
      activeDaysCount: dailyVolumes.length,
      maxDailyVolume: maxDailyVolume,
    );
  });
});
