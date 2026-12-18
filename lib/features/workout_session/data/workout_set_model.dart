import 'package:isar/isar.dart';

/// Bir antrenman oturumu içerisindeki tekil set kaydı (@embedded).
@embedded
class WorkoutSetModel {
  int exerciseId;
  String exerciseName;
  String category;
  String muscleGroup;
  int setNumber;
  double weight;
  int reps;
  double? rpe;
  bool isCompleted;

  WorkoutSetModel({
    this.exerciseId = 0,
    this.exerciseName = '',
    this.category = '',
    this.muscleGroup = '',
    this.setNumber = 1,
    this.weight = 0.0,
    this.reps = 0,
    this.rpe,
    this.isCompleted = false,
  });

  double get volume => isCompleted ? (weight * reps) : 0.0;

  WorkoutSetModel copyWith({
    int? exerciseId,
    String? exerciseName,
    String? category,
    String? muscleGroup,
    int? setNumber,
    double? weight,
    int? reps,
    double? rpe,
    bool? isCompleted,
  }) {
    return WorkoutSetModel(
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      category: category ?? this.category,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      setNumber: setNumber ?? this.setNumber,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      rpe: rpe ?? this.rpe,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Bir önceki antrenmandan gelen referans (hafıza) verisi
class PreviousSetMemory {
  final double weight;
  final int reps;
  final double? rpe;
  final DateTime? performedAt;

  const PreviousSetMemory({
    required this.weight,
    required this.reps,
    this.rpe,
    this.performedAt,
  });
}
