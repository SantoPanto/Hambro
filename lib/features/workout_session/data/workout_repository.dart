import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/database/isar_service.dart';
import 'workout_session_model.dart';
import 'workout_set_model.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return WorkoutRepository(isarService.isar);
});

/// Bir egzersizin bir önceki antrenmandaki set hafızası özeti
class ExercisePreviousMemory {
  final int exerciseId;
  final Map<int, PreviousSetMemory> setsByNumber;
  final PreviousSetMemory? lastSet;

  const ExercisePreviousMemory({
    required this.exerciseId,
    this.setsByNumber = const {},
    this.lastSet,
  });

  /// Belirli bir set numarası için önce aynı numaralı seti, yoksa o idmandaki son seti döner.
  PreviousSetMemory? memoryForSet(int setNumber) {
    return setsByNumber[setNumber] ?? lastSet;
  }
}

class WorkoutRepository {
  static const int _batchSize = 50;

  final Isar _isar;

  WorkoutRepository(this._isar);

  /// KRİTİK ÖZELLİK (Faz 1.3 + Madde 9 & 10):
  /// Verilen egzersizler için Isar veritabanını en güncel oturumdan geriye doğru
  /// sayfalayarak (batch) tek geçişte toplu sorgular.
  /// - Tüm hedeflenen egzersizlerin son kaydı bulunduğunda erken durur (5.000 oturumu gereksiz taramaz).
  /// - [beforeDate] verilmişse yalnızca o tarihten ÖNCEKİ oturumları dikkate alır (Madde 10).
  Future<Map<int, ExercisePreviousMemory>> getPreviousMemoriesForExercises(
    Iterable<int> exerciseIds, {
    DateTime? beforeDate,
  }) async {
    final remainingIds = exerciseIds.toSet();
    final result = <int, ExercisePreviousMemory>{};
    if (remainingIds.isEmpty) return result;

    var offset = 0;
    while (remainingIds.isNotEmpty) {
      final List<WorkoutSessionModel> batch;
      if (beforeDate != null) {
        batch = await _isar.workoutSessionModels
            .filter()
            .startTimeLessThan(beforeDate)
            .sortByStartTimeDesc()
            .offset(offset)
            .limit(_batchSize)
            .findAll();
      } else {
        batch = await _isar.workoutSessionModels
            .where()
            .sortByStartTimeDesc()
            .offset(offset)
            .limit(_batchSize)
            .findAll();
      }

      if (batch.isEmpty) break;

      for (final session in batch) {
        if (remainingIds.isEmpty) break;
        if (beforeDate != null && !session.startTime.isBefore(beforeDate)) {
          continue;
        }

        // Oturumdaki setleri yalnızca hala aranan egzersizler için grupla
        final grouped = <int, List<WorkoutSetModel>>{};
        for (final s in session.sets) {
          if (!remainingIds.contains(s.exerciseId)) continue;
          if (!s.isCompleted || s.reps <= 0) continue;
          grouped.putIfAbsent(s.exerciseId, () => []).add(s);
        }

        for (final entry in grouped.entries) {
          final exId = entry.key;
          final byNumber = <int, PreviousSetMemory>{};
          PreviousSetMemory? lastMemory;

          for (final s in entry.value) {
            final memory = PreviousSetMemory(
              weight: s.weight,
              reps: s.reps,
              rpe: s.rpe,
              performedAt: session.startTime,
            );
            byNumber[s.setNumber] = memory;
            lastMemory = memory;
          }

          result[exId] = ExercisePreviousMemory(
            exerciseId: exId,
            setsByNumber: byNumber,
            lastSet: lastMemory,
          );
          remainingIds.remove(exId);
        }
      }

      if (batch.length < _batchSize) break;
      offset += _batchSize;
    }

    for (final exId in remainingIds) {
      result[exId] = ExercisePreviousMemory(exerciseId: exId);
    }

    return result;
  }

  /// Tek bir egzersiz için bir önceki idmandaki set hafızasını getirir.
  Future<ExercisePreviousMemory> getPreviousMemoryForExercise(
    int exerciseId, {
    DateTime? beforeDate,
  }) async {
    final map = await getPreviousMemoriesForExercises(
      [exerciseId],
      beforeDate: beforeDate,
    );
    return map[exerciseId] ?? ExercisePreviousMemory(exerciseId: exerciseId);
  }

  /// Tamamlanan antrenman oturumunu Isar veritabanına kaydeder.
  Future<WorkoutSessionModel> saveWorkoutSession(
    WorkoutSessionModel session,
  ) async {
    await _isar.writeTxn(() async {
      await _isar.workoutSessionModels.put(session);
    });
    return session;
  }

  /// Geçmiş antrenman oturumlarını en yeniden eskiye doğru canlı (Stream) izler.
  Stream<List<WorkoutSessionModel>> watchWorkoutHistory() {
    return _isar.workoutSessionModels
        .where()
        .sortByStartTimeDesc()
        .watch(fireImmediately: true);
  }

  /// Tüm geçmiş antrenmanları getirir.
  Future<List<WorkoutSessionModel>> getAllSessions() {
    return _isar.workoutSessionModels.where().sortByStartTimeDesc().findAll();
  }

  /// Geçmiş bir antrenman oturumunu Isar veritabanından kalıcı olarak siler.
  /// Tüm istatistikler (Heatmap, 1RM, Hacim, Korelasyon) bu akışı dinlediği için
  /// silinen antrenman uygulamanın tüm bölümlerinden anında kalkar.
  Future<bool> deleteWorkoutSession(Id id) {
    return _isar.writeTxn(() async {
      return _isar.workoutSessionModels.delete(id);
    });
  }
}
