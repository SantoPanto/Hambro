import '../../../core/utils/formulas.dart';
import '../../workout_session/data/workout_repository.dart';

enum OverloadType {
  increaseWeight,
  increaseReps,
}

/// FAZ 3.1 - Progressive Overload (Aşamalı Yüklenme) öneri modeli
class OverloadRecommendation {
  final int exerciseId;
  final String exerciseName;
  final OverloadType type;
  final double previousWeight;
  final int previousReps;
  final double targetWeight;
  final int targetReps;
  final String badgeLabel;
  final String message;

  const OverloadRecommendation({
    required this.exerciseId,
    required this.exerciseName,
    required this.type,
    required this.previousWeight,
    required this.previousReps,
    required this.targetWeight,
    required this.targetReps,
    required this.badgeLabel,
    required this.message,
  });

  /// Hedef ağırlığı etkin birime ('kg' veya 'lbs') dönüştürür.
  double targetWeightForUnit(String unit) {
    return WorkoutFormulas.convertWeight(targetWeight, 'kg', unit);
  }

  /// Etkin birime göre rozet metni döner.
  String badgeLabelForUnit(String unit) {
    if (type == OverloadType.increaseReps) return '+1 Tekrar Yap';
    if (unit == 'lbs') {
      final deltaLbs = WorkoutFormulas.formatWeight(
        WorkoutFormulas.kgToLbs(2.5),
      );
      return '+$deltaLbs lbs Artır';
    }
    return '+2.5 kg Artır';
  }

  /// Etkin birime göre öneri mesajı döner.
  String messageForUnit(String unit) {
    final formattedTarget = WorkoutFormulas.formatWeight(
      targetWeightForUnit(unit),
    );
    if (type == OverloadType.increaseWeight) {
      final deltaText = unit == 'lbs'
          ? '+${WorkoutFormulas.formatWeight(WorkoutFormulas.kgToLbs(2.5))} lbs'
          : '+2.5 kg';
      return 'Bu hafta $exerciseName egzersizinde $deltaText artırmalısın (Hedef: $formattedTarget $unit × $targetReps)';
    }
    return 'Bu hafta $exerciseName egzersizinde +1 tekrar yapmalısın (Hedef: $formattedTarget $unit × $targetReps)';
  }
}

/// Geçmiş antrenman verisini (ağırlık, tekrar ve RPE) analiz ederek
/// "+2.5 kg artırmalısın" veya "+1 tekrar yapmalısın" önerisi üreten motor.
class OverloadEngine {
  OverloadEngine._();

  static OverloadRecommendation? evaluate({
    required int exerciseId,
    required String exerciseName,
    required ExercisePreviousMemory memory,
  }) {
    final lastSet = memory.lastSet;
    if (lastSet == null || (lastSet.weight <= 0 && lastSet.reps <= 0)) {
      return null;
    }

    final prevWeight = lastSet.weight;
    final prevReps = lastSet.reps;
    final prevRpe = lastSet.rpe;

    // Kural 1: Eğer önceki sette tekrar sayısı >= 8 ise ve RPE aşırı yüksek değilse (<= 8.5 veya girilmemişse)
    // ve hareket ağırlıklı bir hareketse (+2.5 kg artış öner).
    final readyForWeightIncrease =
        prevWeight > 0 && prevReps >= 8 && (prevRpe == null || prevRpe <= 8.5);

    if (readyForWeightIncrease) {
      final targetWeight = prevWeight + 2.5;
      final formattedTarget = WorkoutFormulas.formatWeight(targetWeight);
      return OverloadRecommendation(
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        type: OverloadType.increaseWeight,
        previousWeight: prevWeight,
        previousReps: prevReps,
        targetWeight: targetWeight,
        targetReps: prevReps,
        badgeLabel: '+2.5 kg Artır',
        message:
            'Bu hafta $exerciseName egzersizinde +2.5 kg artırmalısın (Hedef: $formattedTarget kg × $prevReps)',
      );
    }

    // Kural 2: Tekrar sayısı < 8 ise veya RPE > 8.5 ise aynı ağırlıkta +1 tekrar öner.
    final targetReps = prevReps + 1;
    final formattedWeight = WorkoutFormulas.formatWeight(prevWeight);
    return OverloadRecommendation(
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      type: OverloadType.increaseReps,
      previousWeight: prevWeight,
      previousReps: prevReps,
      targetWeight: prevWeight,
      targetReps: targetReps,
      badgeLabel: '+1 Tekrar Yap',
      message:
          'Bu hafta $exerciseName egzersizinde +1 tekrar yapmalısın (Hedef: $formattedWeight kg × $targetReps)',
    );
  }
}
