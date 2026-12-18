import 'package:flutter_test/flutter_test.dart';
import 'package:hambro/features/exercises/data/exercise_model.dart';
import 'package:hambro/features/routines/data/routine_model.dart';
import 'package:hambro/features/workout_session/data/workout_draft_storage.dart';
import 'package:hambro/features/workout_session/data/workout_repository.dart';
import 'package:hambro/features/workout_session/data/workout_session_model.dart';
import 'package:hambro/features/workout_session/data/workout_set_model.dart';
import 'package:hambro/features/workout_session/providers/active_workout_provider.dart';
import 'package:hambro/features/workout_session/providers/rest_timer_provider.dart';

class _InMemoryWorkoutRepository implements WorkoutRepository {
  final List<WorkoutSessionModel> sessions = [];
  final Map<int, ExercisePreviousMemory> memoryOverrides = {};
  int batchQueryCalls = 0;

  @override
  Future<Map<int, ExercisePreviousMemory>> getPreviousMemoriesForExercises(
    Iterable<int> exerciseIds, {
    DateTime? beforeDate,
  }) async {
    batchQueryCalls += 1;
    final ids = exerciseIds.toSet();
    final result = <int, ExercisePreviousMemory>{};

    // Eğer açıkça override verildiyse onu kullan
    for (final id in ids) {
      if (memoryOverrides.containsKey(id)) {
        result[id] = memoryOverrides[id]!;
      }
    }

    final remaining = ids.where((id) => !result.containsKey(id)).toSet();
    if (remaining.isNotEmpty) {
      final sorted = [...sessions]
        ..sort((a, b) => b.startTime.compareTo(a.startTime));
      for (final s in sorted) {
        if (remaining.isEmpty) break;
        if (beforeDate != null && !s.startTime.isBefore(beforeDate)) continue;

        final grouped = <int, List<WorkoutSetModel>>{};
        for (final setItem in s.sets) {
          if (!remaining.contains(setItem.exerciseId)) continue;
          if (!setItem.isCompleted || setItem.reps <= 0) continue;
          grouped.putIfAbsent(setItem.exerciseId, () => []).add(setItem);
        }
        for (final entry in grouped.entries) {
          final byNumber = <int, PreviousSetMemory>{};
          PreviousSetMemory? last;
          for (final st in entry.value) {
            final mem = PreviousSetMemory(
              weight: st.weight,
              reps: st.reps,
              rpe: st.rpe,
              performedAt: s.startTime,
            );
            byNumber[st.setNumber] = mem;
            last = mem;
          }
          result[entry.key] = ExercisePreviousMemory(
            exerciseId: entry.key,
            setsByNumber: byNumber,
            lastSet: last,
          );
          remaining.remove(entry.key);
        }
      }
      for (final id in remaining) {
        result[id] = ExercisePreviousMemory(exerciseId: id);
      }
    }

    return result;
  }

  @override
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

  @override
  Future<WorkoutSessionModel> saveWorkoutSession(
    WorkoutSessionModel session,
  ) async {
    sessions.add(session);
    return session;
  }

  @override
  Stream<List<WorkoutSessionModel>> watchWorkoutHistory() =>
      Stream.value(List<WorkoutSessionModel>.from(sessions));

  @override
  Future<List<WorkoutSessionModel>> getAllSessions() async => sessions;

  @override
  Future<bool> deleteWorkoutSession(int id) async {
    sessions.removeWhere((s) => s.id == id);
    return true;
  }
}

void main() {
  final benchExercise = ExerciseModel(
    id: 1,
    name: 'Barbell Bench Press',
    category: ExerciseCategories.push,
    muscleGroup: MuscleGroups.chest,
    equipment: EquipmentTypes.barbell,
  );

  final pullUpExercise = ExerciseModel(
    id: 2,
    name: 'Pull-Up (Barfiks)',
    category: ExerciseCategories.pull,
    muscleGroup: MuscleGroups.back,
    equipment: EquipmentTypes.bodyweight,
  );

  final squatExercise = ExerciseModel(
    id: 3,
    name: 'Barbell Back Squat',
    category: ExerciseCategories.legs,
    muscleGroup: MuscleGroups.quads,
    equipment: EquipmentTypes.barbell,
  );

  final rowExercise = ExerciseModel(
    id: 4,
    name: 'Barbell Bent-Over Row',
    category: ExerciseCategories.pull,
    muscleGroup: MuscleGroups.back,
    equipment: EquipmentTypes.barbell,
  );

  group('Madde 3: Önceki set değerlerinde kg/lbs dönüşümü', () {
    test(
      '82.5 kg geçmiş set lbs modunda kabul edilip kaydedildiğinde kg karşılığı korunur',
      () async {
        final repo = _InMemoryWorkoutRepository();
        const prev = PreviousSetMemory(weight: 82.5, reps: 8, rpe: 8.0);
        repo.memoryOverrides[1] = const ExercisePreviousMemory(
          exerciseId: 1,
          setsByNumber: {1: prev, 2: prev, 3: prev},
          lastSet: prev,
        );

        final notifier = ActiveWorkoutNotifier(repo);
        notifier.startWorkout();
        await notifier.addExercise(benchExercise, weightUnit: 'lbs');

        final exItem = notifier.state.exercises.first;
        expect(exItem.sets.first.weightPlaceholderForUnit('lbs'), equals('181.9'));
        expect(exItem.overloadRecommendation, isNotNull);
        expect(
          exItem.overloadRecommendation!.messageForUnit('lbs'),
          contains('lbs'),
        );

        final toggleRes = notifier.toggleSetCompletion(1, 0);
        expect(toggleRes, equals(SetToggleResult.completed));
        expect(notifier.state.exercises.first.sets.first.weightText, equals('181.9'));
        expect(notifier.state.totalVolume, closeTo(660.0, 1.0));

        final saved = await notifier.finishWorkout();
        expect(saved, isNotNull);
        expect(saved!.sets.length, equals(1));
        expect(saved.sets.first.weight, closeTo(82.5, 0.05));
        expect(saved.totalVolume, closeTo(660.0, 1.0));
      },
    );

    test('KG -> LBS -> KG geçişi ve overload uygulaması etkin birimi korur', () async {
      final repo = _InMemoryWorkoutRepository();
      const prev = PreviousSetMemory(weight: 80.0, reps: 8, rpe: 8.0);
      repo.memoryOverrides[1] = const ExercisePreviousMemory(
        exerciseId: 1,
        setsByNumber: {1: prev},
        lastSet: prev,
      );

      final notifier = ActiveWorkoutNotifier(repo);
      notifier.startWorkout();
      await notifier.addExercise(benchExercise, weightUnit: 'kg');

      notifier.updateSetWeight(1, 0, '100');
      notifier.changeExerciseWeightUnit(1, 'lbs');
      expect(notifier.state.exercises.first.sets.first.weightText, equals('220.5'));

      notifier.changeExerciseWeightUnit(1, 'kg');
      expect(notifier.state.exercises.first.sets.first.weightText, equals('100'));

      notifier.changeExerciseWeightUnit(1, 'lbs');
      notifier.applyOverloadRecommendation(1);
      expect(notifier.state.exercises.first.sets.first.weightText, equals('181.9'));
    });
  });

  group('Madde 4: Geçerli ve tamamlanmış setleri kaydetme', () {
    test(
      'İki adet 60 kg × 8 planlı setten yalnız biri tamamlanırsa yalnızca 1 set ve 480 kg kaydedilir',
      () async {
        final repo = _InMemoryWorkoutRepository();
        final routine = RoutineModel(
          id: 10,
          name: 'Test Şablonu',
          exerciseIds: [1],
          exerciseNames: ['Barbell Bench Press'],
          exerciseConfigsJson: RoutineModel.encodeConfigs([
            const RoutineExerciseConfig(
              exerciseId: 1,
              exerciseName: 'Barbell Bench Press',
              sets: [
                RoutineSetTemplate(weight: 60, reps: 8),
                RoutineSetTemplate(weight: 60, reps: 8),
              ],
            ),
          ]),
        );

        final notifier = ActiveWorkoutNotifier(repo);
        await notifier.startWorkoutFromRoutine(routine, [benchExercise]);

        final res = notifier.toggleSetCompletion(1, 0);
        expect(res, equals(SetToggleResult.completed));
        expect(notifier.state.completedSetsCount, equals(1));
        expect(notifier.state.totalVolume, equals(480.0));

        final saved = await notifier.finishWorkout();
        expect(saved, isNotNull);
        expect(saved!.sets.length, equals(1));
        expect(saved.totalVolume, equals(480.0));
      },
    );

    test(
      'Sıfır tekrar reddedilir; vücut ağırlığı hareketinde 0 kg × pozitif tekrar korunur',
      () async {
        final repo = _InMemoryWorkoutRepository();
        final notifier = ActiveWorkoutNotifier(repo);
        notifier.startWorkout();
        await notifier.addExercise(pullUpExercise);

        final emptyResult = notifier.toggleSetCompletion(2, 0);
        expect(emptyResult, equals(SetToggleResult.invalidReps));
        expect(notifier.state.completedSetsCount, equals(0));

        notifier.updateSetReps(2, 0, '12');
        final validBodyweightResult = notifier.toggleSetCompletion(2, 0);
        expect(validBodyweightResult, equals(SetToggleResult.completed));
        expect(notifier.state.completedSetsCount, equals(1));

        final saved = await notifier.finishWorkout();
        expect(saved, isNotNull);
        expect(saved!.sets.length, equals(1));
        expect(saved.sets.first.weight, equals(0.0));
        expect(saved.sets.first.reps, equals(12));
      },
    );
  });

  group('Madde 5: Aktif antrenman taslağı ve dinlenme durumu geri yükleme', () {
    test('Yeniden açılışta setler, oturum tarihi ve dinlenme sayacı geri gelir', () async {
      final repo = _InMemoryWorkoutRepository();
      final storage = MemoryWorkoutDraftStorage();
      var currentTime = DateTime(2026, 12, 18, 10, 0, 0);

      final notifier1 = ActiveWorkoutNotifier(
        repo,
        draftStorage: storage,
        now: () => currentTime,
      );
      final timer1 = RestTimerNotifier(
        draftStorage: storage,
        now: () => currentTime,
      );

      notifier1.startWorkout(customTitle: 'Taslak İdmanı');
      await notifier1.addExercise(benchExercise);
      notifier1.updateSetWeight(1, 0, '100');
      notifier1.updateSetReps(1, 0, '6');
      notifier1.toggleSetCompletion(1, 0);
      timer1.startTimer(durationSeconds: 120);

      // 30 saniye geçtikten sonra uygulama yeniden açılmış gibi yeni notifier'lar oluştur
      currentTime = currentTime.add(const Duration(seconds: 30));
      final notifier2 = ActiveWorkoutNotifier(
        repo,
        draftStorage: storage,
        now: () => currentTime,
      );
      final timer2 = RestTimerNotifier(
        draftStorage: storage,
        now: () => currentTime,
      );

      final restored = await notifier2.restoreDraft();
      await timer2.restoreDraft();

      expect(restored, isTrue);
      expect(notifier2.state.isActive, isTrue);
      expect(notifier2.state.title, equals('Taslak İdmanı'));
      expect(notifier2.state.exercises.first.sets.first.weightText, equals('100'));
      expect(notifier2.state.exercises.first.sets.first.isCompleted, isTrue);
      expect(timer2.state.isRunning, isTrue);
      expect(timer2.state.remainingSeconds, equals(90));

      timer1.dispose();
      timer2.dispose();
    });
  });

  group('Madde 9: Şablon açarken toplu önceki set sorgusu', () {
    test('4 hareketli şablon tek toplu sorgu ile yüklenir', () async {
      final repo = _InMemoryWorkoutRepository();
      final routine = RoutineModel(
        id: 20,
        name: 'Tam Vücut 4 Hareket',
        exerciseIds: [1, 2, 3, 4],
        exerciseNames: [
          benchExercise.name,
          pullUpExercise.name,
          squatExercise.name,
          rowExercise.name,
        ],
      );

      final notifier = ActiveWorkoutNotifier(repo);
      await notifier.startWorkoutFromRoutine(
        routine,
        [benchExercise, pullUpExercise, squatExercise, rowExercise],
      );

      expect(notifier.state.exercises.length, equals(4));
      expect(repo.batchQueryCalls, equals(1));
    });
  });

  group('Madde 10: Geçmiş tarihli antrenmanda doğru referans', () {
    test(
      '17 Aralık oturumuna 18 Aralık seti önerilmez; tarih değişince referans yeniden hesaplanır',
      () async {
        final repo = _InMemoryWorkoutRepository();
        // 10 Aralık: 35 kg x 8
        repo.sessions.add(
          WorkoutSessionModel(
            id: 1,
            title: '10 Aralık İdmanı',
            startTime: DateTime(2026, 12, 10, 12, 0),
            totalVolume: 280.0,
            sets: [
              WorkoutSetModel(
                exerciseId: 1,
                exerciseName: 'Barbell Bench Press',
                weight: 35.0,
                reps: 8,
                setNumber: 1,
                isCompleted: true,
              ),
            ],
          ),
        );
        // 18 Aralık: 40 kg x 8 (17 Aralık'tan SONRA!)
        repo.sessions.add(
          WorkoutSessionModel(
            id: 2,
            title: '18 Aralık İdmanı',
            startTime: DateTime(2026, 12, 18, 12, 0),
            totalVolume: 320.0,
            sets: [
              WorkoutSetModel(
                exerciseId: 1,
                exerciseName: 'Barbell Bench Press',
                weight: 40.0,
                reps: 8,
                setNumber: 1,
                isCompleted: true,
              ),
            ],
          ),
        );

        final notifier = ActiveWorkoutNotifier(repo);
        notifier.startPastWorkout(workoutDate: DateTime(2026, 12, 17, 12, 0));
        await notifier.addExercise(benchExercise);

        // 17 Aralık oturumu 18 Aralık'taki 40 kg'ı DEĞİL, 10 Aralık'taki 35 kg'ı önermeli!
        expect(
          notifier.state.exercises.first.sets.first.previousMemory?.weight,
          equals(35.0),
        );

        // Tarihi 5 Aralık'a çek -> artık hiç önceki kayıt olmamalı!
        await notifier.updateBackfillDate(DateTime(2026, 12, 5, 12, 0));
        expect(
          notifier.state.exercises.first.sets.first.previousMemory,
          isNull,
        );
      },
    );
  });

  group('Madde 11: Antrenman zamanlayıcısının wall-clock doğruluğu', () {
    test('Süre başlangıç ve bitiş zamanlarından doğru hesaplanır', () async {
      final repo = _InMemoryWorkoutRepository();
      var fakeClock = DateTime(2026, 12, 18, 14, 0, 0);

      final notifier = ActiveWorkoutNotifier(
        repo,
        now: () => fakeClock,
      );
      notifier.startWorkout();
      await notifier.addExercise(benchExercise);
      notifier.updateSetWeight(1, 0, '80');
      notifier.updateSetReps(1, 0, '8');
      notifier.toggleSetCompletion(1, 0);

      // Arka planda 15 dakika (900 sn) geçtiğini simüle et (callback hiç çalışmadan!)
      fakeClock = fakeClock.add(const Duration(minutes: 15));
      expect(notifier.state.elapsedSecondsAt(fakeClock), equals(900));

      final saved = await notifier.finishWorkout();
      expect(saved, isNotNull);
      expect(saved!.durationSeconds, equals(900));
    });
  });
}
