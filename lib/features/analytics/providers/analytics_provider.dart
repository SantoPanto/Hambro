import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_extensions.dart';
import '../../../core/utils/formulas.dart';
import '../../exercises/data/exercise_model.dart';
import '../../exercises/providers/exercise_provider.dart';
import '../../workout_session/providers/active_workout_provider.dart';
import '../data/analytics_repository.dart';
import '../data/body_metric_model.dart';

/// 1RM Hesaplama Formülü Seçenekleri (Faz 2.1)
enum OneRmFormulaType {
  epley('Epley Formülü'),
  brzycki('Brzycki Formülü');

  final String label;
  const OneRmFormulaType(this.label);
}

/// 1RM grafiğindeki tek bir tarihsel veri noktası
class OneRmDataPoint {
  final DateTime date;
  final double estimatedOneRm;
  final double bestWeight;
  final int bestReps;
  final double? rpe;

  const OneRmDataPoint({
    required this.date,
    required this.estimatedOneRm,
    required this.bestWeight,
    required this.bestReps,
    this.rpe,
  });
}

/// Kas grubu başına toplam tonaj (Hacim) veri noktası (Faz 2.3)
class MuscleVolumeData {
  final String muscleGroup;
  final String shortLabel;
  final double totalVolume;
  final int setsCount;

  const MuscleVolumeData({
    required this.muscleGroup,
    required this.shortLabel,
    required this.totalVolume,
    required this.setsCount,
  });
}

/// Vücut ağırlığı ve antrenman hacmi korelasyon noktası (Faz 2.4)
class BodyCorrelationPoint {
  final DateTime date;
  final double? bodyWeightKg;
  final double workoutVolumeKg;

  const BodyCorrelationPoint({
    required this.date,
    this.bodyWeightKg,
    this.workoutVolumeKg = 0.0,
  });
}

/// Seçili 1RM formülü (Epley veya Brzycki)
final selectedOneRmFormulaProvider = StateProvider<OneRmFormulaType>((ref) {
  return OneRmFormulaType.epley;
});

/// 1RM analizi için seçili egzersiz ID'si (null ise kaydı olan ilk egzersiz seçilir)
final selectedAnalyticsExerciseIdProvider = StateProvider<int?>((ref) {
  return null;
});

/// Kas grubu hacim grafiği için seçili gün aralığı (7 = Haftalık, 28 = 4 Haftalık, 365 = Yıllık)
final selectedVolumeRangeDaysProvider = StateProvider<int>((ref) {
  return 7;
});

/// Vücut ağırlığı kayıtlarını canlı izleyen StreamProvider
final bodyMetricsStreamProvider = StreamProvider<List<BodyMetricModel>>((ref) {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.watchBodyMetrics();
});

/// FAZ 2.1 - Seçili egzersiz ve formüle göre 1RM gelişim zaman serisini hesaplar.
final oneRmProgressionProvider = Provider<List<OneRmDataPoint>>((ref) {
  final historyAsync = ref.watch(workoutHistoryProvider);
  final exercisesAsync = ref.watch(allExercisesProvider);
  final selectedExId = ref.watch(selectedAnalyticsExerciseIdProvider);
  final formula = ref.watch(selectedOneRmFormulaProvider);

  final sessions = historyAsync.valueOrNull ?? const [];
  final exercises = exercisesAsync.valueOrNull ?? const [];

  // Hedef egzersizi belirle: Kullanıcı seçmişse o, yoksa geçmişte kaydı olan ilk egzersiz
  int? targetExerciseId = selectedExId;
  if (targetExerciseId == null) {
    for (final session in sessions) {
      if (session.sets.isNotEmpty) {
        targetExerciseId = session.sets.first.exerciseId;
        break;
      }
    }
    targetExerciseId ??= exercises.firstOrNull?.id;
  }

  if (targetExerciseId == null) return const [];

  // Oturumları eskiden yeniye sırala
  final chronological = [...sessions]
    ..sort((a, b) => a.startTime.compareTo(b.startTime));

  final points = <OneRmDataPoint>[];

  for (final session in chronological) {
    final matchingSets = session.sets.where(
      (s) =>
          s.exerciseId == targetExerciseId &&
          s.isCompleted &&
          s.weight > 0 &&
          s.reps > 0,
    );

    if (matchingSets.isEmpty) continue;

    double maxOneRm = 0.0;
    double bestWeight = 0.0;
    int bestReps = 0;
    double? bestRpe;

    for (final s in matchingSets) {
      final oneRm = formula == OneRmFormulaType.epley
          ? WorkoutFormulas.calculateEpley1RM(s.weight, s.reps)
          : WorkoutFormulas.calculateBrzycki1RM(s.weight, s.reps);

      if (oneRm > maxOneRm) {
        maxOneRm = oneRm;
        bestWeight = s.weight;
        bestReps = s.reps;
        bestRpe = s.rpe;
      }
    }

    if (maxOneRm > 0) {
      points.add(
        OneRmDataPoint(
          date: session.startTime,
          estimatedOneRm: maxOneRm,
          bestWeight: bestWeight,
          bestReps: bestReps,
          rpe: bestRpe,
        ),
      );
    }
  }

  return points;
});

/// FAZ 2.3 - Haftalık (veya seçili periyotta) kas grubu başına kaldırılan toplam tonajı hesaplar.
final muscleGroupVolumeProvider = Provider<List<MuscleVolumeData>>((ref) {
  final historyAsync = ref.watch(workoutHistoryProvider);
  final rangeDays = ref.watch(selectedVolumeRangeDaysProvider);
  final sessions = historyAsync.valueOrNull ?? const [];

  final cutoffDate = DateTime.now()
      .dateOnly
      .subtract(Duration(days: rangeDays - 1));

  final volumeByMuscle = <String, double>{
    for (final m in MuscleGroups.values) m: 0.0,
  };
  final setsByMuscle = <String, int>{
    for (final m in MuscleGroups.values) m: 0,
  };

  for (final session in sessions) {
    if (session.startTime.dateOnly.isBefore(cutoffDate)) continue;

    for (final s in session.sets) {
      if (!s.isCompleted || s.weight <= 0 || s.reps <= 0) continue;
      final muscle = s.muscleGroup.isNotEmpty
          ? s.muscleGroup
          : MuscleGroups.chest;
      volumeByMuscle[muscle] =
          (volumeByMuscle[muscle] ?? 0.0) + (s.weight * s.reps);
      setsByMuscle[muscle] = (setsByMuscle[muscle] ?? 0) + 1;
    }
  }

  String shortenMuscleLabel(String muscle) {
    final parenIndex = muscle.indexOf('(');
    if (parenIndex != -1) {
      return muscle.substring(0, parenIndex).trim();
    }
    return muscle;
  }

  return MuscleGroups.values.map((muscle) {
    return MuscleVolumeData(
      muscleGroup: muscle,
      shortLabel: shortenMuscleLabel(muscle),
      totalVolume: volumeByMuscle[muscle] ?? 0.0,
      setsCount: setsByMuscle[muscle] ?? 0,
    );
  }).toList();
});

/// FAZ 2.4 - Vücut ağırlığı ölçümleri ile antrenman hacmini aynı zaman ekseninde birleştirir.
final bodyWeightCorrelationProvider = Provider<List<BodyCorrelationPoint>>((ref) {
  final historyAsync = ref.watch(workoutHistoryProvider);
  final bodyMetricsAsync = ref.watch(bodyMetricsStreamProvider);

  final sessions = historyAsync.valueOrNull ?? const [];
  final metrics = bodyMetricsAsync.valueOrNull ?? const [];

  final dailyVolumes = <DateTime, double>{};
  for (final session in sessions) {
    final day = session.startTime.dateOnly;
    final vol = session.totalVolume > 0
        ? session.totalVolume
        : session.sets.fold<double>(0.0, (sum, s) => sum + (s.weight * s.reps));
    dailyVolumes[day] = (dailyVolumes[day] ?? 0.0) + vol;
  }

  final dailyBodyWeights = <DateTime, double>{};
  for (final m in metrics) {
    dailyBodyWeights[m.date.dateOnly] = m.weightKg;
  }

  final allDates = <DateTime>{
    ...dailyVolumes.keys,
    ...dailyBodyWeights.keys,
  }.toList()
    ..sort((a, b) => a.compareTo(b));

  // Son kaydedilen vücut ağırlığını ara günlerde de referans olarak taşı (kesintisiz çizgi için)
  double? lastKnownWeight;
  return allDates.map((date) {
    final recordedWeight = dailyBodyWeights[date];
    if (recordedWeight != null) {
      lastKnownWeight = recordedWeight;
    }
    return BodyCorrelationPoint(
      date: date,
      bodyWeightKg: recordedWeight ?? lastKnownWeight,
      workoutVolumeKg: dailyVolumes[date] ?? 0.0,
    );
  }).toList();
});
