import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formulas.dart';
import '../../exercises/data/exercise_model.dart';
import '../../routines/data/routine_model.dart';
import '../../routines/domain/overload_engine.dart';
import '../data/workout_draft_storage.dart';
import '../data/workout_repository.dart';
import '../data/workout_session_model.dart';
import '../data/workout_set_model.dart';

/// Set tamamlama denemesinin sonucu
enum SetToggleResult {
  completed,
  uncompleted,
  invalidReps,
}

/// Aktif oturumda ekranda düzenlenen tek bir set satırı durumu
class ActiveSetItem {
  final int setNumber;
  final String weightText;
  final String repsText;
  final double? rpe;
  final bool isCompleted;
  final PreviousSetMemory? previousMemory;

  const ActiveSetItem({
    required this.setNumber,
    this.weightText = '',
    this.repsText = '',
    this.rpe,
    this.isCompleted = false,
    this.previousMemory,
  });

  /// Kutucukta gösterilecek silik metin (placeholder) ağırlık değeri (etkin birimde)
  String weightPlaceholderForUnit(String unit) {
    if (previousMemory != null && previousMemory!.weight > 0) {
      final converted = WorkoutFormulas.convertWeight(
        previousMemory!.weight,
        'kg',
        unit,
      );
      return WorkoutFormulas.formatWeight(converted);
    }
    return '0';
  }

  /// Varsayılan kg birimi için geriye dönük getter
  String get weightPlaceholder => weightPlaceholderForUnit('kg');

  /// Kutucukta gösterilecek silik metin (placeholder) tekrar değeri
  String get repsPlaceholder {
    if (previousMemory != null && previousMemory!.reps > 0) {
      return previousMemory!.reps.toString();
    }
    return '0';
  }

  /// Girilen metni (veya boşsa önceki seti) etkin birim cinsinden sayısal ağırlığa çevirir
  double effectiveWeightInUnit(String unit) {
    final normalized = weightText.trim().replaceAll(',', '.');
    if (normalized.isNotEmpty) {
      return double.tryParse(normalized) ?? 0.0;
    }
    if (previousMemory != null && previousMemory!.weight > 0) {
      return WorkoutFormulas.convertWeight(previousMemory!.weight, 'kg', unit);
    }
    return 0.0;
  }

  /// Girilen metni (veya boşsa önceki seti) standart kg cinsinden sayısal ağırlığa çevirir
  double effectiveWeightKg(String unit) {
    final normalized = weightText.trim().replaceAll(',', '.');
    if (normalized.isNotEmpty) {
      final parsed = double.tryParse(normalized) ?? 0.0;
      return WorkoutFormulas.toKg(parsed, unit);
    }
    return previousMemory?.weight ?? 0.0;
  }

  /// Girilen metni (veya boşsa placeholder değerini) sayısal ağırlığa çevirir (kg varsayılan)
  double get effectiveWeight => effectiveWeightInUnit('kg');

  /// Girilen metni (veya boşsa placeholder değerini) sayısal tekrara çevirir
  int get effectiveReps {
    final trimmed = repsText.trim();
    if (trimmed.isNotEmpty) {
      return int.tryParse(trimmed) ?? 0;
    }
    return previousMemory?.reps ?? 0;
  }

  double get volume => isCompleted
      ? WorkoutFormulas.calculateSetVolume(effectiveWeight, effectiveReps)
      : 0.0;

  Map<String, dynamic> toDraftJson() => {
        'setNumber': setNumber,
        'weightText': weightText,
        'repsText': repsText,
        'rpe': rpe,
        'isCompleted': isCompleted,
        'previousMemory': previousMemory != null
            ? {
                'weight': previousMemory!.weight,
                'reps': previousMemory!.reps,
                'rpe': previousMemory!.rpe,
                'performedAt': previousMemory!.performedAt?.toIso8601String(),
              }
            : null,
      };

  factory ActiveSetItem.fromDraftJson(Map<String, dynamic> json) {
    final rawPrev = json['previousMemory'];
    PreviousSetMemory? prev;
    if (rawPrev is Map) {
      final prevMap = Map<String, dynamic>.from(rawPrev);
      final performedAtStr = prevMap['performedAt'] as String?;
      prev = PreviousSetMemory(
        weight: (prevMap['weight'] as num?)?.toDouble() ?? 0.0,
        reps: (prevMap['reps'] as num?)?.toInt() ?? 0,
        rpe: (prevMap['rpe'] as num?)?.toDouble(),
        performedAt:
            performedAtStr != null ? DateTime.tryParse(performedAtStr) : null,
      );
    }

    return ActiveSetItem(
      setNumber: (json['setNumber'] as num?)?.toInt() ?? 1,
      weightText: (json['weightText'] as String?) ?? '',
      repsText: (json['repsText'] as String?) ?? '',
      rpe: (json['rpe'] as num?)?.toDouble(),
      isCompleted: json['isCompleted'] == true,
      previousMemory: prev,
    );
  }

  ActiveSetItem copyWith({
    int? setNumber,
    String? weightText,
    String? repsText,
    double? rpe,
    bool? isCompleted,
    PreviousSetMemory? previousMemory,
    bool clearPreviousMemory = false,
  }) {
    return ActiveSetItem(
      setNumber: setNumber ?? this.setNumber,
      weightText: weightText ?? this.weightText,
      repsText: repsText ?? this.repsText,
      rpe: rpe ?? this.rpe,
      isCompleted: isCompleted ?? this.isCompleted,
      previousMemory:
          clearPreviousMemory ? null : (previousMemory ?? this.previousMemory),
    );
  }
}

/// Aktif oturumda listelenen bir egzersiz kartı, setleri ve Progressive Overload önerisi
class ActiveExerciseItem {
  final ExerciseModel exercise;
  final ExercisePreviousMemory previousMemory;
  final OverloadRecommendation? overloadRecommendation;
  final String weightUnit; // 'kg' veya 'lbs'
  final List<ActiveSetItem> sets;

  const ActiveExerciseItem({
    required this.exercise,
    required this.previousMemory,
    this.overloadRecommendation,
    this.weightUnit = 'kg',
    required this.sets,
  });

  double get exerciseVolume => sets.fold(0.0, (sum, item) {
        if (!item.isCompleted || item.effectiveReps <= 0) return sum;
        final weightKg = item.effectiveWeightKg(weightUnit);
        return sum +
            WorkoutFormulas.calculateSetVolume(weightKg, item.effectiveReps);
      });

  Map<String, dynamic> toDraftJson() => {
        'exercise': {
          'id': exercise.id,
          'name': exercise.name,
          'category': exercise.category,
          'muscleGroup': exercise.muscleGroup,
          'equipment': exercise.equipment,
          'isCustom': exercise.isCustom,
        },
        'weightUnit': weightUnit,
        'sets': sets.map((s) => s.toDraftJson()).toList(),
      };

  factory ActiveExerciseItem.fromDraftJson(Map<String, dynamic> json) {
    final exMap = Map<String, dynamic>.from(json['exercise'] as Map);
    final exercise = ExerciseModel(
      id: (exMap['id'] as num?)?.toInt() ?? 0,
      name: (exMap['name'] as String?) ?? '',
      category: (exMap['category'] as String?) ?? '',
      muscleGroup: (exMap['muscleGroup'] as String?) ?? '',
      equipment: (exMap['equipment'] as String?) ?? EquipmentTypes.barbell,
      isCustom: exMap['isCustom'] == true,
    );

    final rawSets = (json['sets'] as List<dynamic>?) ?? const [];
    final sets = rawSets
        .map(
          (e) => ActiveSetItem.fromDraftJson(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();

    final byNumber = <int, PreviousSetMemory>{};
    PreviousSetMemory? lastSet;
    for (final s in sets) {
      if (s.previousMemory != null) {
        byNumber[s.setNumber] = s.previousMemory!;
        lastSet = s.previousMemory;
      }
    }
    final memory = ExercisePreviousMemory(
      exerciseId: exercise.id,
      setsByNumber: byNumber,
      lastSet: lastSet,
    );

    return ActiveExerciseItem(
      exercise: exercise,
      previousMemory: memory,
      overloadRecommendation: OverloadEngine.evaluate(
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        memory: memory,
      ),
      weightUnit: (json['weightUnit'] as String?) == 'lbs' ? 'lbs' : 'kg',
      sets: sets,
    );
  }

  ActiveExerciseItem copyWith({
    ExerciseModel? exercise,
    ExercisePreviousMemory? previousMemory,
    OverloadRecommendation? overloadRecommendation,
    bool clearOverloadRecommendation = false,
    String? weightUnit,
    List<ActiveSetItem>? sets,
  }) {
    return ActiveExerciseItem(
      exercise: exercise ?? this.exercise,
      previousMemory: previousMemory ?? this.previousMemory,
      overloadRecommendation: clearOverloadRecommendation
          ? null
          : (overloadRecommendation ?? this.overloadRecommendation),
      weightUnit: weightUnit ?? this.weightUnit,
      sets: sets ?? this.sets,
    );
  }
}

/// Aktif antrenman oturumunun tüm durumu
class ActiveWorkoutState {
  final bool isActive;
  final String title;
  final DateTime? startTime;
  final List<ActiveExerciseItem> exercises;

  /// Eğer oturum bir şablondan (Routine) başlatıldıysa orijinal şablon referansı
  final RoutineModel? sourceRoutine;

  /// Oturum için varsayılan dinlenme süresi (saniye, şablondan veya 90 sn)
  final int restDurationSeconds;

  /// "Önceden yapılmış bir antrenman gir" modu (kronometre ve dinlenme sayacı kapalı)
  final bool isBackfillMode;

  const ActiveWorkoutState({
    this.isActive = false,
    this.title = 'Antrenman Oturumu',
    this.startTime,
    this.exercises = const [],
    this.sourceRoutine,
    this.restDurationSeconds = RoutineModel.defaultRestDurationSeconds,
    this.isBackfillMode = false,
  });

  /// Geçen süreyi her zaman başlangıç zamanına (wall-clock) göre hesaplar (Madde 11).
  int elapsedSecondsAt([DateTime? now]) {
    if (!isActive || isBackfillMode || startTime == null) return 0;
    final diff = (now ?? DateTime.now()).difference(startTime!).inSeconds;
    return diff > 0 ? diff : 0;
  }

  /// Geriye dönük uyumluluk için anlık geçen süre
  int get elapsedSeconds => elapsedSecondsAt();

  /// Geçmiş tarihli oturumda önceki set sorgusunun üst tarih sınırı (Madde 10).
  /// 17 Aralık oturumu için 17 Aralık 00:00'dan önceki kayıtlar sorgulanır;
  /// 18 Aralık veya aynı gün sonraki saatlerdeki kayıtlar önerilmez.
  DateTime? get referenceBeforeDate {
    if (!isBackfillMode || startTime == null) return null;
    return DateTime(startTime!.year, startTime!.month, startTime!.day);
  }

  /// Oturumdaki tamamlanmış setlerin anlık toplam hacmi (kg)
  double get totalVolume =>
      exercises.fold(0.0, (sum, ex) => sum + ex.exerciseVolume);

  /// Oturumdaki tamamlanmış toplam set sayısı
  int get completedSetsCount => exercises.fold(
        0,
        (sum, ex) => sum + ex.sets.where((s) => s.isCompleted).length,
      );

  /// Kullanıcının oturumda kaybolabilecek verisi (egzersiz, girilmiş set veya tamamlanmış set) olup olmadığı
  bool get hasUnsavedProgress {
    if (!isActive) return false;
    if (exercises.isEmpty) return false;
    return true;
  }

  /// Şablondan başlatılan oturumda hareket, set, ağırlık, tekrar veya RPE değişikliği
  /// yapılıp yapılmadığını tespit eder.
  bool get hasRoutineChanges {
    final routine = sourceRoutine;
    if (routine == null) return false;

    final originalConfigs = routine.exerciseConfigs;
    if (originalConfigs.length != exercises.length) return true;

    bool doubleDiffers(double? a, double? b) {
      if (a == null && b == null) return false;
      if (a == null || b == null) return true;
      return (a - b).abs() > 0.001;
    }

    for (var i = 0; i < exercises.length; i++) {
      final activeEx = exercises[i];
      final origEx = originalConfigs[i];

      if (activeEx.exercise.id != origEx.exerciseId &&
          activeEx.exercise.name.toLowerCase() !=
              origEx.exerciseName.toLowerCase()) {
        return true;
      }

      if (activeEx.weightUnit != origEx.weightUnit) return true;
      if (activeEx.sets.length != origEx.sets.length) return true;

      for (var j = 0; j < activeEx.sets.length; j++) {
        final activeSet = activeEx.sets[j];
        final origSet = origEx.sets[j];

        final currentWeight =
            double.tryParse(activeSet.weightText.trim().replaceAll(',', '.'));
        final currentReps = int.tryParse(activeSet.repsText.trim());
        final currentRpe = activeSet.rpe;

        final normWeight =
            (currentWeight != null && currentWeight > 0) ? currentWeight : null;
        final normReps =
            (currentReps != null && currentReps > 0) ? currentReps : null;

        if (doubleDiffers(normWeight, origSet.weight)) return true;
        if (normReps != origSet.reps) return true;
        if (doubleDiffers(currentRpe, origSet.rpe)) return true;
      }
    }

    return false;
  }

  /// Aktif oturumdaki güncel hareket ve set değerlerini şablon kaydına dönüştürür.
  List<RoutineExerciseConfig> toRoutineExerciseConfigs() {
    return exercises.map((exItem) {
      final setTemplates = exItem.sets.map((s) {
        final parsedWeight =
            double.tryParse(s.weightText.trim().replaceAll(',', '.'));
        final parsedReps = int.tryParse(s.repsText.trim());
        return RoutineSetTemplate(
          weight: (parsedWeight != null && parsedWeight > 0)
              ? parsedWeight
              : null,
          reps: (parsedReps != null && parsedReps > 0) ? parsedReps : null,
          rpe: s.rpe,
        );
      }).toList();

      return RoutineExerciseConfig(
        exerciseId: exItem.exercise.id,
        exerciseName: exItem.exercise.name,
        weightUnit: exItem.weightUnit,
        sets: setTemplates,
      );
    }).toList();
  }

  Map<String, dynamic> toDraftJson() => {
        'isActive': isActive,
        'title': title,
        'startTime': startTime?.toIso8601String(),
        'restDurationSeconds': restDurationSeconds,
        'isBackfillMode': isBackfillMode,
        'sourceRoutine': sourceRoutine != null
            ? {
                'id': sourceRoutine!.id,
                'name': sourceRoutine!.name,
                'description': sourceRoutine!.description,
                'exerciseIds': sourceRoutine!.exerciseIds,
                'exerciseNames': sourceRoutine!.exerciseNames,
                'exerciseConfigsJson': sourceRoutine!.exerciseConfigsJson,
                'restDurationSeconds':
                    sourceRoutine!.effectiveRestDurationSeconds,
                'createdAt': sourceRoutine!.createdAt.toIso8601String(),
              }
            : null,
        'exercises': exercises.map((e) => e.toDraftJson()).toList(),
      };

  factory ActiveWorkoutState.fromDraftJson(Map<String, dynamic> json) {
    final startStr = json['startTime'] as String?;
    final rawRoutine = json['sourceRoutine'];
    RoutineModel? routine;
    if (rawRoutine is Map) {
      final rMap = Map<String, dynamic>.from(rawRoutine);
      final createdAtStr = rMap['createdAt'] as String?;
      routine = RoutineModel(
        id: (rMap['id'] as num?)?.toInt() ?? 0,
        name: (rMap['name'] as String?) ?? '',
        description: (rMap['description'] as String?) ?? '',
        exerciseIds: ((rMap['exerciseIds'] as List<dynamic>?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        exerciseNames: ((rMap['exerciseNames'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        exerciseConfigsJson: (rMap['exerciseConfigsJson'] as String?) ?? '',
        restDurationSeconds:
            (rMap['restDurationSeconds'] as num?)?.toInt() ??
                RoutineModel.defaultRestDurationSeconds,
        createdAt:
            createdAtStr != null ? DateTime.tryParse(createdAtStr) : null,
      );
    }

    final rawExercises = (json['exercises'] as List<dynamic>?) ?? const [];
    final exercises = rawExercises
        .map(
          (e) => ActiveExerciseItem.fromDraftJson(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();

    return ActiveWorkoutState(
      isActive: json['isActive'] == true,
      title: (json['title'] as String?) ?? 'Antrenman Oturumu',
      startTime: startStr != null ? DateTime.tryParse(startStr) : null,
      exercises: exercises,
      sourceRoutine: routine,
      restDurationSeconds:
          (json['restDurationSeconds'] as num?)?.toInt() ??
              RoutineModel.defaultRestDurationSeconds,
      isBackfillMode: json['isBackfillMode'] == true,
    );
  }

  ActiveWorkoutState copyWith({
    bool? isActive,
    String? title,
    DateTime? startTime,
    List<ActiveExerciseItem>? exercises,
    RoutineModel? sourceRoutine,
    int? restDurationSeconds,
    bool? isBackfillMode,
  }) {
    return ActiveWorkoutState(
      isActive: isActive ?? this.isActive,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      exercises: exercises ?? this.exercises,
      sourceRoutine: sourceRoutine ?? this.sourceRoutine,
      restDurationSeconds: restDurationSeconds ?? this.restDurationSeconds,
      isBackfillMode: isBackfillMode ?? this.isBackfillMode,
    );
  }
}

class ActiveWorkoutNotifier extends StateNotifier<ActiveWorkoutState> {
  final WorkoutRepository _repository;
  final WorkoutDraftStorage? _draftStorage;
  final DateTime Function() _now;

  ActiveWorkoutNotifier(
    this._repository, {
    WorkoutDraftStorage? draftStorage,
    DateTime Function()? now,
  })  : _draftStorage = draftStorage, // ignore: prefer_initializing_formals
        _now = now ?? DateTime.now,
        super(const ActiveWorkoutState());

  void _persistDraft() {
    final storage = _draftStorage;
    if (storage == null) return;
    if (state.isActive) {
      unawaited(storage.saveWorkoutDraft(state.toDraftJson()));
    } else {
      unawaited(storage.clearWorkoutDraft());
    }
  }

  /// Uygulama yeniden açıldığında kayıtlı aktif antrenman taslağını geri yükler (Madde 5).
  Future<bool> restoreDraft() async {
    final storage = _draftStorage;
    if (storage == null || state.isActive) return false;

    final data = await storage.loadWorkoutDraft();
    if (data == null || data['isActive'] != true) return false;

    try {
      final restored = ActiveWorkoutState.fromDraftJson(data);
      if (restored.isActive) {
        state = restored;
        return true;
      }
    } catch (_) {
      await storage.clearWorkoutDraft();
    }
    return false;
  }

  /// Yeni bir antrenman oturumu başlatır ("Başla" butonu)
  void startWorkout({String? customTitle}) {
    if (state.isActive) return;

    final now = _now();
    state = ActiveWorkoutState(
      isActive: true,
      title: customTitle ?? 'Antrenman #${now.day}.${now.month}.${now.year}',
      startTime: now,
      exercises: const [],
    );
    _persistDraft();
  }

  /// FAZ 3.2 - Bir Şablondan (Routine) tek tuşla tüm hareketleriyle, kayıtlı
  /// ağırlık/tekrar/RPE değerleriyle ve şablona özel dinlenme süresiyle oturumu başlatır.
  Future<void> startWorkoutFromRoutine(
    RoutineModel routine,
    List<ExerciseModel> availableExercises,
  ) async {
    final now = _now();

    state = ActiveWorkoutState(
      isActive: true,
      title: routine.name,
      startTime: now,
      exercises: const [],
      sourceRoutine: routine,
      restDurationSeconds: routine.effectiveRestDurationSeconds,
      isBackfillMode: false,
    );
    _persistDraft();

    await appendExercisesFromRoutine(routine, availableExercises);
  }

  /// Önceden yapılmış bir antrenmanı (dinlenme süresi ve kronometre olmadan)
  /// hareket havuzundan seçerek girmek için geçmiş kayıt oturumu başlatır.
  void startPastWorkout({
    required DateTime workoutDate,
    String? customTitle,
  }) {
    final title = (customTitle != null && customTitle.trim().isNotEmpty)
        ? customTitle.trim()
        : 'Geçmiş Antrenman (${workoutDate.day}.${workoutDate.month}.${workoutDate.year})';

    state = ActiveWorkoutState(
      isActive: true,
      title: title,
      startTime: workoutDate,
      exercises: const [],
      isBackfillMode: true,
    );
    _persistDraft();
  }

  /// Önceden yapılmış bir antrenmanı (dinlenme süresi olmadan) kayıtlı bir şablondan başlatır.
  Future<void> startPastWorkoutFromRoutine({
    required RoutineModel routine,
    required List<ExerciseModel> availableExercises,
    required DateTime workoutDate,
    String? customTitle,
  }) async {
    final title = (customTitle != null && customTitle.trim().isNotEmpty)
        ? customTitle.trim()
        : routine.name;

    state = ActiveWorkoutState(
      isActive: true,
      title: title,
      startTime: workoutDate,
      exercises: const [],
      sourceRoutine: routine,
      restDurationSeconds: routine.effectiveRestDurationSeconds,
      isBackfillMode: true,
    );
    _persistDraft();

    await appendExercisesFromRoutine(routine, availableExercises);
  }

  /// Geçmiş antrenman girişinde seçili tarihi günceller ve tüm hareketlerin
  /// önceki set referanslarını yeni tarihe göre yeniden hesaplar (Madde 10).
  Future<void> updateBackfillDate(DateTime newDate) async {
    if (!state.isBackfillMode) return;
    state = state.copyWith(startTime: newDate);

    if (state.exercises.isEmpty) {
      _persistDraft();
      return;
    }

    final beforeDate = state.referenceBeforeDate;
    final exerciseIds = state.exercises.map((e) => e.exercise.id).toList();
    final memories = await _repository.getPreviousMemoriesForExercises(
      exerciseIds,
      beforeDate: beforeDate,
    );

    final updatedExercises = state.exercises.map((item) {
      final newMemory = memories[item.exercise.id] ??
          ExercisePreviousMemory(exerciseId: item.exercise.id);
      final newOverload = OverloadEngine.evaluate(
        exerciseId: item.exercise.id,
        exerciseName: item.exercise.name,
        memory: newMemory,
      );
      final updatedSets = item.sets.map((s) {
        final setMem = newMemory.memoryForSet(s.setNumber);
        return s.copyWith(
          previousMemory: setMem,
          clearPreviousMemory: setMem == null,
        );
      }).toList();

      return item.copyWith(
        previousMemory: newMemory,
        overloadRecommendation: newOverload,
        clearOverloadRecommendation: newOverload == null,
        sets: updatedSets,
      );
    }).toList();

    state = state.copyWith(exercises: updatedExercises);
    _persistDraft();
  }

  /// Aktif oturum devam ederken seçilen şablondaki egzersizleri (kayıtlı set değerleriyle)
  /// TEK TOPLU SORGU (Madde 9) ile mevcut oturuma ekler.
  Future<void> appendExercisesFromRoutine(
    RoutineModel routine,
    List<ExerciseModel> availableExercises,
  ) async {
    if (!state.isActive) {
      await startWorkoutFromRoutine(routine, availableExercises);
      return;
    }

    final exerciseById = {for (final ex in availableExercises) ex.id: ex};
    final exerciseByName = {
      for (final ex in availableExercises) ex.name.toLowerCase(): ex,
    };

    final existingIds = state.exercises.map((item) => item.exercise.id).toSet();
    final toAdd = <(ExerciseModel, RoutineExerciseConfig)>[];

    for (final config in routine.exerciseConfigs) {
      ExerciseModel? target = exerciseById[config.exerciseId];
      target ??= exerciseByName[config.exerciseName.toLowerCase()];
      if (target != null && !existingIds.contains(target.id)) {
        existingIds.add(target.id);
        toAdd.add((target, config));
      }
    }

    if (toAdd.isEmpty) return;

    // Madde 9 & 10: Tüm egzersizlerin önceki set hafızasını tek toplu sorguda ve tarih sınırı ile çek
    final memoriesMap = await _repository.getPreviousMemoriesForExercises(
      toAdd.map((pair) => pair.$1.id),
      beforeDate: state.referenceBeforeDate,
    );

    final newItems = <ActiveExerciseItem>[];
    for (final (exercise, config) in toAdd) {
      final memory = memoriesMap[exercise.id] ??
          ExercisePreviousMemory(exerciseId: exercise.id);
      newItems.add(
        _buildExerciseItem(
          exercise: exercise,
          memory: memory,
          templateSets: config.sets,
          weightUnit: config.weightUnit,
        ),
      );
    }

    state = state.copyWith(
      exercises: [...state.exercises, ...newItems],
    );
    _persistDraft();
  }

  /// Oturum başlığını günceller
  void updateTitle(String newTitle) {
    if (newTitle.trim().isEmpty) return;
    state = state.copyWith(title: newTitle.trim());
    _persistDraft();
  }

  /// Egzersiz seçildiğinde Isar'dan (oturum tarihine göre) bir önceki idmanın
  /// son ağırlık/tekrar verisini sorgular ve silik metin olarak hazırlar.
  Future<void> addExercise(
    ExerciseModel exercise, {
    List<RoutineSetTemplate>? templateSets,
    String weightUnit = 'kg',
  }) async {
    if (!state.isActive) {
      startWorkout();
    }

    // Aynı egzersiz zaten oturumda varsa yeni bir set ekle
    final existingIndex = state.exercises.indexWhere(
      (item) => item.exercise.id == exercise.id,
    );
    if (existingIndex != -1) {
      addSetToExercise(exercise.id);
      return;
    }

    final memory = await _repository.getPreviousMemoryForExercise(
      exercise.id,
      beforeDate: state.referenceBeforeDate,
    );

    final newExerciseItem = _buildExerciseItem(
      exercise: exercise,
      memory: memory,
      templateSets: templateSets,
      weightUnit: weightUnit,
    );

    state = state.copyWith(
      exercises: [...state.exercises, newExerciseItem],
    );
    _persistDraft();
  }

  ActiveExerciseItem _buildExerciseItem({
    required ExerciseModel exercise,
    required ExercisePreviousMemory memory,
    List<RoutineSetTemplate>? templateSets,
    String weightUnit = 'kg',
  }) {
    final overloadRec = OverloadEngine.evaluate(
      exerciseId: exercise.id,
      exerciseName: exercise.name,
      memory: memory,
    );

    final List<ActiveSetItem> initialSets;
    if (templateSets != null && templateSets.isNotEmpty) {
      initialSets = List.generate(templateSets.length, (index) {
        final setNum = index + 1;
        final tpl = templateSets[index];
        return ActiveSetItem(
          setNumber: setNum,
          weightText: tpl.weight != null
              ? WorkoutFormulas.formatWeight(tpl.weight!)
              : '',
          repsText: tpl.reps != null ? tpl.reps.toString() : '',
          rpe: tpl.rpe,
          previousMemory: memory.memoryForSet(setNum),
        );
      });
    } else {
      initialSets = List.generate(3, (index) {
        final setNum = index + 1;
        return ActiveSetItem(
          setNumber: setNum,
          previousMemory: memory.memoryForSet(setNum),
        );
      });
    }

    return ActiveExerciseItem(
      exercise: exercise,
      previousMemory: memory,
      overloadRecommendation: overloadRec,
      weightUnit: weightUnit,
      sets: initialSets,
    );
  }

  /// Aktif oturumdaki bir egzersizin ağırlık birimini (kg <-> lbs) değiştirir
  /// ve girilmiş ağırlık değerlerini otomatik dönüştürür.
  void changeExerciseWeightUnit(int exerciseId, String newUnit) {
    final updatedExercises = state.exercises.map((item) {
      if (item.exercise.id != exerciseId || item.weightUnit == newUnit) {
        return item;
      }

      final oldUnit = item.weightUnit;
      final convertedSets = item.sets.map((s) {
        final raw = double.tryParse(s.weightText.trim().replaceAll(',', '.'));
        if (raw != null && raw > 0) {
          final converted =
              WorkoutFormulas.convertWeight(raw, oldUnit, newUnit);
          return s.copyWith(
            weightText: WorkoutFormulas.formatWeight(converted),
          );
        }
        return s;
      }).toList();

      return item.copyWith(
        weightUnit: newUnit,
        sets: convertedSets,
      );
    }).toList();

    state = state.copyWith(exercises: updatedExercises);
    _persistDraft();
  }

  /// FAZ 3.1 - Önerilen Progressive Overload hedefini (+2.5 kg veya +1 tekrar)
  /// egzersizin etkin birimine (kg/lbs) dönüştürerek set kutucuklarına tek tuşla uygular.
  void applyOverloadRecommendation(int exerciseId) {
    final updatedExercises = state.exercises.map((item) {
      if (item.exercise.id != exerciseId) return item;
      final rec = item.overloadRecommendation;
      if (rec == null) return item;

      final targetWeightStr = WorkoutFormulas.formatWeight(
        rec.targetWeightForUnit(item.weightUnit),
      );
      final targetRepsStr = rec.targetReps.toString();

      final updatedSets = item.sets.map((s) {
        return s.copyWith(
          weightText: targetWeightStr,
          repsText: targetRepsStr,
        );
      }).toList();

      return item.copyWith(sets: updatedSets);
    }).toList();

    state = state.copyWith(exercises: updatedExercises);
    _persistDraft();
  }

  /// Oturumdan bir egzersiz kartını kaldırır
  void removeExercise(int exerciseId) {
    state = state.copyWith(
      exercises: state.exercises
          .where((item) => item.exercise.id != exerciseId)
          .toList(),
    );
    _persistDraft();
  }

  /// Belirli bir egzersize yeni set satırı ekler
  void addSetToExercise(int exerciseId) {
    final updatedExercises = state.exercises.map((item) {
      if (item.exercise.id != exerciseId) return item;

      final nextSetNumber = item.sets.length + 1;
      final prevMemory = item.previousMemory.memoryForSet(nextSetNumber);

      return item.copyWith(
        sets: [
          ...item.sets,
          ActiveSetItem(
            setNumber: nextSetNumber,
            previousMemory: prevMemory,
          ),
        ],
      );
    }).toList();

    state = state.copyWith(exercises: updatedExercises);
    _persistDraft();
  }

  /// Belirli bir egzersizden bir set satırını siler ve set numaralarını yeniden sıralar
  void removeSetFromExercise(int exerciseId, int setIndex) {
    final updatedExercises = state.exercises.map((item) {
      if (item.exercise.id != exerciseId) return item;
      if (item.sets.length <= 1) return item;

      final remaining = [...item.sets]..removeAt(setIndex);
      final renumbered = List.generate(remaining.length, (i) {
        final newSetNumber = i + 1;
        final mem = item.previousMemory.memoryForSet(newSetNumber);
        return remaining[i].copyWith(
          setNumber: newSetNumber,
          previousMemory: mem,
          clearPreviousMemory: mem == null,
        );
      });

      return item.copyWith(sets: renumbered);
    }).toList();

    state = state.copyWith(exercises: updatedExercises);
    _persistDraft();
  }

  /// Set ağırlık metnini günceller
  void updateSetWeight(int exerciseId, int setIndex, String weightText) {
    _updateSetItem(
      exerciseId,
      setIndex,
      (setItem) => setItem.copyWith(weightText: weightText),
    );
  }

  /// Set tekrar metnini günceller
  void updateSetReps(int exerciseId, int setIndex, String repsText) {
    _updateSetItem(
      exerciseId,
      setIndex,
      (setItem) => setItem.copyWith(repsText: repsText),
    );
  }

  /// Set zorluk derecesini (RPE 1-10) günceller (Faz 2.2)
  void updateSetRpe(int exerciseId, int setIndex, double rpe) {
    final clamped = rpe.clamp(1.0, 10.0);
    _updateSetItem(
      exerciseId,
      setIndex,
      (setItem) => setItem.copyWith(rpe: clamped),
    );
  }

  /// Setin "Tamamlandı (Check)" durumunu değiştirir.
  /// - Geçerli bir tekrar sayısı (en az 1) yoksa reddeder ([SetToggleResult.invalidReps]).
  /// - Vücut ağırlığı hareketlerinde 0 kg (ek ağırlık yok) + pozitif tekrar geçerlidir.
  /// - Kutucuk boşsa ve önceki idmandan placeholder varsa, etkin birime (kg/lbs) dönüştürerek kabul eder.
  SetToggleResult toggleSetCompletion(int exerciseId, int setIndex) {
    var result = SetToggleResult.uncompleted;

    final updatedExercises = state.exercises.map((item) {
      if (item.exercise.id != exerciseId) return item;
      if (setIndex < 0 || setIndex >= item.sets.length) return item;

      final setItem = item.sets[setIndex];
      final nextCompleted = !setItem.isCompleted;

      if (nextCompleted) {
        if (setItem.effectiveReps <= 0) {
          result = SetToggleResult.invalidReps;
          return item;
        }

        result = SetToggleResult.completed;
        var nextWeightText = setItem.weightText;
        var nextRepsText = setItem.repsText;

        if (nextWeightText.trim().isEmpty &&
            setItem.previousMemory != null &&
            setItem.previousMemory!.weight > 0) {
          final convertedWeight = WorkoutFormulas.convertWeight(
            setItem.previousMemory!.weight,
            'kg',
            item.weightUnit,
          );
          nextWeightText = WorkoutFormulas.formatWeight(convertedWeight);
        }
        if (nextRepsText.trim().isEmpty &&
            setItem.previousMemory != null &&
            setItem.previousMemory!.reps > 0) {
          nextRepsText = setItem.previousMemory!.reps.toString();
        }

        final updatedSets = [...item.sets];
        updatedSets[setIndex] = setItem.copyWith(
          isCompleted: true,
          weightText: nextWeightText,
          repsText: nextRepsText,
        );
        return item.copyWith(sets: updatedSets);
      } else {
        result = SetToggleResult.uncompleted;
        final updatedSets = [...item.sets];
        updatedSets[setIndex] = setItem.copyWith(isCompleted: false);
        return item.copyWith(sets: updatedSets);
      }
    }).toList();

    if (result != SetToggleResult.invalidReps) {
      state = state.copyWith(exercises: updatedExercises);
      _persistDraft();
    }

    return result;
  }

  void _updateSetItem(
    int exerciseId,
    int setIndex,
    ActiveSetItem Function(ActiveSetItem current) updater,
  ) {
    final updatedExercises = state.exercises.map((item) {
      if (item.exercise.id != exerciseId) return item;
      if (setIndex < 0 || setIndex >= item.sets.length) return item;

      final updatedSets = [...item.sets];
      updatedSets[setIndex] = updater(updatedSets[setIndex]);
      return item.copyWith(sets: updatedSets);
    }).toList();

    state = state.copyWith(exercises: updatedExercises);
    _persistDraft();
  }

  /// Antrenmanı tamamlar, Isar veritabanına kaydeder, taslağı temizler ve oturumu sıfırlar.
  Future<WorkoutSessionModel?> finishWorkout() async {
    if (!state.isActive) return null;

    final persistedSets = <WorkoutSetModel>[];
    for (final exItem in state.exercises) {
      var persistedSetNumber = 0;
      for (final s in exItem.sets) {
        if (!s.isCompleted || s.effectiveReps <= 0) continue;

        persistedSetNumber += 1;
        final weightInKg = s.effectiveWeightKg(exItem.weightUnit);
        persistedSets.add(
          WorkoutSetModel(
            exerciseId: exItem.exercise.id,
            exerciseName: exItem.exercise.name,
            category: exItem.exercise.category,
            muscleGroup: exItem.exercise.muscleGroup,
            setNumber: persistedSetNumber,
            weight: weightInKg < 0 ? 0.0 : weightInKg,
            reps: s.effectiveReps,
            rpe: s.rpe,
            isCompleted: true,
          ),
        );
      }
    }

    final totalVolume = persistedSets.fold<double>(
      0.0,
      (sum, item) => sum + (item.weight * item.reps),
    );

    final now = _now();
    final sessionStart = state.startTime ?? now;
    final durationSecs = state.isBackfillMode
        ? 0
        : now.difference(sessionStart).inSeconds.clamp(0, 86400 * 7);

    final session = WorkoutSessionModel(
      title: state.title,
      startTime: sessionStart,
      endTime: state.isBackfillMode ? sessionStart : now,
      durationSeconds: durationSecs,
      totalVolume: totalVolume,
      sets: persistedSets,
    );

    final saved = await _repository.saveWorkoutSession(session);
    state = const ActiveWorkoutState();
    _persistDraft();
    return saved;
  }

  /// Antrenmanı kaydetmeden iptal eder ve taslağı siler
  void cancelWorkout() {
    state = const ActiveWorkoutState();
    _persistDraft();
  }
}

final activeWorkoutProvider =
    StateNotifierProvider<ActiveWorkoutNotifier, ActiveWorkoutState>((ref) {
  final repository = ref.watch(workoutRepositoryProvider);
  final storage = ref.watch(workoutDraftStorageProvider);
  return ActiveWorkoutNotifier(repository, draftStorage: storage);
});

/// Geçmiş antrenman oturumlarını canlı (Stream) izleyen provider
final workoutHistoryProvider = StreamProvider<List<WorkoutSessionModel>>((ref) {
  final repository = ref.watch(workoutRepositoryProvider);
  return repository.watchWorkoutHistory();
});
