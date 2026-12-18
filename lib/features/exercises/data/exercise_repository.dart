import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/database/isar_service.dart';
import 'exercise_model.dart';

final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return ExerciseRepository(isarService.isar);
});

class ExerciseRepository {
  final Isar _isar;

  ExerciseRepository(this._isar);

  /// Tüm egzersizleri anlık akış (Stream) olarak dinler ve filtreler.
  Stream<List<ExerciseModel>> watchExercises({
    String? category,
    String? muscleGroup,
    String? equipment,
    String searchQuery = '',
  }) {
    QueryBuilder<ExerciseModel, ExerciseModel, QAfterFilterCondition> query =
        _isar.exerciseModels.filter().idEqualTo(Isar.minId).or().not().idEqualTo(Isar.minId);

    if (category != null && category != ExerciseCategories.all) {
      query = query.and().categoryEqualTo(category);
    }

    if (muscleGroup != null && muscleGroup != MuscleGroups.all) {
      query = query.and().muscleGroupEqualTo(muscleGroup);
    }

    if (equipment != null && equipment != EquipmentTypes.all) {
      query = query.and().equipmentEqualTo(equipment);
    }

    if (searchQuery.trim().isNotEmpty) {
      query = query.and().nameContains(
            searchQuery.trim(),
            caseSensitive: false,
          );
    }

    return query.sortByName().watch(fireImmediately: true);
  }

  /// Tüm egzersizleri tek seferlik liste olarak getirir.
  Future<List<ExerciseModel>> getAllExercises() async {
    return _isar.exerciseModels.where().sortByName().findAll();
  }

  /// Kullanıcının kendi özel egzersizini veritabanına ekler.
  /// Aynı isimde egzersiz varsa [StateError] fırlatır.
  Future<ExerciseModel> addCustomExercise({
    required String name,
    required String category,
    required String muscleGroup,
    required String equipment,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Egzersiz adı boş bırakılamaz.');
    }

    final existing = await _isar.exerciseModels
        .filter()
        .nameEqualTo(trimmedName, caseSensitive: false)
        .findFirst();

    if (existing != null) {
      throw StateError('"$trimmedName" adında bir egzersiz zaten mevcut.');
    }

    final newExercise = ExerciseModel(
      name: trimmedName,
      category: category,
      muscleGroup: muscleGroup,
      equipment: equipment,
      isCustom: true,
    );

    await _isar.writeTxn(() async {
      await _isar.exerciseModels.put(newExercise);
    });

    return newExercise;
  }

  /// Kullanıcının eklediği özel egzersizi siler.
  Future<bool> deleteCustomExercise(Id id) async {
    return _isar.writeTxn(() async {
      final exercise = await _isar.exerciseModels.get(id);
      if (exercise == null || !exercise.isCustom) {
        return false;
      }
      return _isar.exerciseModels.delete(id);
    });
  }
}
