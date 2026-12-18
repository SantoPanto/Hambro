import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/database/isar_service.dart';
import '../../exercises/data/exercise_model.dart';
import 'routine_model.dart';

final routineRepositoryProvider = Provider<RoutineRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return RoutineRepository(isarService.isar);
});

class RoutineRepository {
  final Isar _isar;

  RoutineRepository(this._isar);

  /// Kayıtlı tüm şablonları (Routines) canlı (Stream) izler.
  Stream<List<RoutineModel>> watchRoutines() {
    return _isar.routineModels
        .where()
        .sortByCreatedAtDesc()
        .watch(fireImmediately: true);
  }

  /// Yeni bir antrenman şablonu (Routine) oluşturur ve Isar veritabanına kaydeder.
  Future<RoutineModel> createRoutine({
    required String name,
    String description = '',
    required List<ExerciseModel> exercises,
    List<RoutineExerciseConfig>? exerciseConfigs,
    int restDurationSeconds = RoutineModel.defaultRestDurationSeconds,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Şablon adı boş bırakılamaz.');
    }
    if (exercises.isEmpty) {
      throw ArgumentError('Şablona en az 1 egzersiz eklemelisiniz.');
    }
    if (restDurationSeconds <= 0 ||
        restDurationSeconds > RoutineModel.maxRestDurationSeconds) {
      throw ArgumentError(
        'Dinlenme süresi 1 saniye ile en fazla 10 dakika (10:00) arasında olmalıdır.',
      );
    }

    final configs = exerciseConfigs ??
        exercises
            .map(
              (e) => RoutineExerciseConfig(
                exerciseId: e.id,
                exerciseName: e.name,
              ),
            )
            .toList();

    final routine = RoutineModel(
      name: trimmedName,
      description: description.trim(),
      exerciseIds: configs.map((e) => e.exerciseId).toList(),
      exerciseNames: configs.map((e) => e.exerciseName).toList(),
      exerciseConfigsJson: RoutineModel.encodeConfigs(configs),
      restDurationSeconds: restDurationSeconds,
    );

    await _isar.writeTxn(() async {
      await _isar.routineModels.put(routine);
    });

    return routine;
  }

  /// Mevcut bir şablonu (adı, açıklaması, hareketleri, dinlenme süresi ve varsayılan ağırlık/tekrar/RPE değerleriyle) günceller.
  Future<RoutineModel> updateRoutine({
    required Id id,
    required String name,
    String description = '',
    required List<RoutineExerciseConfig> exerciseConfigs,
    int restDurationSeconds = RoutineModel.defaultRestDurationSeconds,
    DateTime? createdAt,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Şablon adı boş bırakılamaz.');
    }
    if (exerciseConfigs.isEmpty) {
      throw ArgumentError('Şablonda en az 1 egzersiz bulunmalıdır.');
    }
    if (restDurationSeconds <= 0 ||
        restDurationSeconds > RoutineModel.maxRestDurationSeconds) {
      throw ArgumentError(
        'Dinlenme süresi 1 saniye ile en fazla 10 dakika (10:00) arasında olmalıdır.',
      );
    }

    final updated = RoutineModel(
      id: id,
      name: trimmedName,
      description: description.trim(),
      exerciseIds: exerciseConfigs.map((e) => e.exerciseId).toList(),
      exerciseNames: exerciseConfigs.map((e) => e.exerciseName).toList(),
      exerciseConfigsJson: RoutineModel.encodeConfigs(exerciseConfigs),
      restDurationSeconds: restDurationSeconds,
      createdAt: createdAt,
    );

    await _isar.writeTxn(() async {
      await _isar.routineModels.put(updated);
    });

    return updated;
  }

  /// Bir şablonu siler.
  Future<bool> deleteRoutine(Id id) {
    return _isar.writeTxn(() async {
      return _isar.routineModels.delete(id);
    });
  }
}
