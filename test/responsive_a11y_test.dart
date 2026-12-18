import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hambro/app.dart';
import 'package:hambro/core/constants/app_colors.dart';
import 'package:hambro/features/analytics/data/analytics_repository.dart';
import 'package:hambro/features/analytics/data/body_metric_model.dart';
import 'package:hambro/features/analytics/presentation/analytics_screen.dart';
import 'package:hambro/features/exercises/data/exercise_model.dart';
import 'package:hambro/features/exercises/data/exercise_repository.dart';
import 'package:hambro/features/exercises/presentation/widgets/add_exercise_dialog.dart';
import 'package:hambro/features/routines/data/routine_model.dart';
import 'package:hambro/features/routines/data/routine_repository.dart';
import 'package:hambro/features/routines/presentation/routines_screen.dart';
import 'package:hambro/features/routines/presentation/widgets/create_routine_dialog.dart';
import 'package:hambro/features/workout_session/data/workout_draft_storage.dart';
import 'package:hambro/features/workout_session/data/workout_repository.dart';
import 'package:hambro/features/workout_session/data/workout_session_model.dart';
import 'package:hambro/features/workout_session/data/workout_set_model.dart';
import 'package:hambro/features/workout_session/presentation/active_workout_screen.dart';
import 'package:hambro/features/workout_session/providers/active_workout_provider.dart';

class _TestExerciseRepo implements ExerciseRepository {
  final List<ExerciseModel> _items = [
    ExerciseModel(
      id: 1,
      name: 'Bench Press (Barbell)',
      category: ExerciseCategories.push,
      muscleGroup: MuscleGroups.chest,
      equipment: EquipmentTypes.barbell,
    ),
    ExerciseModel(
      id: 2,
      name: 'Back Squat (Barbell)',
      category: ExerciseCategories.legs,
      muscleGroup: MuscleGroups.quads,
      equipment: EquipmentTypes.barbell,
    ),
  ];
  final _ctrl = StreamController<List<ExerciseModel>>.broadcast();

  @override
  Future<List<ExerciseModel>> getAllExercises() async => List.of(_items);

  @override
  Stream<List<ExerciseModel>> watchExercises({
    String? category,
    String? muscleGroup,
    String? equipment,
    String searchQuery = '',
  }) async* {
    yield List.of(_items);
    yield* _ctrl.stream;
  }

  @override
  Future<ExerciseModel> addCustomExercise({
    required String name,
    required String category,
    required String muscleGroup,
    String equipment = EquipmentTypes.bodyweight,
  }) async {
    final created = ExerciseModel(
      id: _items.length + 1,
      name: name.trim(),
      category: category,
      muscleGroup: muscleGroup,
      equipment: equipment,
      isCustom: true,
    );
    _items.add(created);
    _ctrl.add(List.of(_items));
    return created;
  }

  @override
  Future<bool> deleteCustomExercise(int id) async {
    _items.removeWhere((e) => e.id == id);
    _ctrl.add(List.of(_items));
    return true;
  }
}

class _TestWorkoutRepo implements WorkoutRepository {
  final List<WorkoutSessionModel> _sessions;
  final _ctrl = StreamController<List<WorkoutSessionModel>>.broadcast();

  _TestWorkoutRepo([List<WorkoutSessionModel>? initial])
      : _sessions = List.of(initial ?? const []);

  @override
  Future<WorkoutSessionModel> saveWorkoutSession(
    WorkoutSessionModel session,
  ) async {
    final saved = WorkoutSessionModel(
      id: _sessions.length + 1,
      title: session.title,
      startTime: session.startTime,
      endTime: session.endTime,
      durationSeconds: session.durationSeconds,
      totalVolume: session.totalVolume,
      sets: List.of(session.sets),
    );
    _sessions.insert(0, saved);
    _ctrl.add(List.of(_sessions));
    return saved;
  }

  @override
  Future<List<WorkoutSessionModel>> getAllSessions() async =>
      List.of(_sessions);

  @override
  Stream<List<WorkoutSessionModel>> watchWorkoutHistory() async* {
    yield List.of(_sessions);
    yield* _ctrl.stream;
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
  Future<Map<int, ExercisePreviousMemory>> getPreviousMemoriesForExercises(
    Iterable<int> exerciseIds, {
    DateTime? beforeDate,
  }) async {
    final ids = exerciseIds.toSet();
    final result = <int, ExercisePreviousMemory>{};
    for (final s in _sessions) {
      if (beforeDate != null && !s.startTime.isBefore(beforeDate)) continue;
      for (final id in ids) {
        if (result.containsKey(id)) continue;
        final sets = s.sets
            .where((st) => st.exerciseId == id && st.isCompleted)
            .toList()
          ..sort((a, b) => a.setNumber.compareTo(b.setNumber));
        if (sets.isNotEmpty) {
          final byNum = <int, PreviousSetMemory>{};
          PreviousSetMemory? lastSet;
          for (final st in sets) {
            final mem = PreviousSetMemory(
              weight: st.weight,
              reps: st.reps,
              rpe: st.rpe,
            );
            byNum[st.setNumber] = mem;
            lastSet = mem;
          }
          result[id] = ExercisePreviousMemory(
            exerciseId: id,
            setsByNumber: byNum,
            lastSet: lastSet,
          );
        }
      }
    }
    for (final id in ids) {
      result.putIfAbsent(id, () => ExercisePreviousMemory(exerciseId: id));
    }
    return result;
  }

  @override
  Future<bool> deleteWorkoutSession(int sessionId) async {
    _sessions.removeWhere((s) => s.id == sessionId);
    _ctrl.add(List.of(_sessions));
    return true;
  }
}

class _TestAnalyticsRepo implements AnalyticsRepository {
  final List<BodyMetricModel> _metrics;
  final _ctrl = StreamController<List<BodyMetricModel>>.broadcast();

  _TestAnalyticsRepo([List<BodyMetricModel>? initial])
      : _metrics = List.of(initial ?? const []);

  @override
  Future<BodyMetricModel> saveBodyMetric({
    required double weightKg,
    DateTime? date,
    String? note,
  }) async {
    final created = BodyMetricModel(
      id: _metrics.length + 1,
      date: date ?? DateTime.now(),
      weightKg: weightKg,
      note: note,
    );
    _metrics.add(created);
    _ctrl.add(List.of(_metrics));
    return created;
  }

  @override
  Stream<List<BodyMetricModel>> watchBodyMetrics() async* {
    yield List.of(_metrics);
    yield* _ctrl.stream;
  }

  @override
  Future<bool> deleteBodyMetric(int id) async {
    _metrics.removeWhere((m) => m.id == id);
    _ctrl.add(List.of(_metrics));
    return true;
  }
}

class _TestRoutineRepo implements RoutineRepository {
  final List<RoutineModel> _routines = [
    RoutineModel(
      id: 1,
      name: 'Push Day',
      description: 'Göğüs ve İtme',
      exerciseIds: [1],
      exerciseNames: ['Bench Press (Barbell)'],
      createdAt: DateTime(2026, 1, 1),
    ),
  ];
  final _ctrl = StreamController<List<RoutineModel>>.broadcast();

  @override
  Stream<List<RoutineModel>> watchRoutines() async* {
    yield List.of(_routines);
    yield* _ctrl.stream;
  }

  @override
  Future<RoutineModel> createRoutine({
    required String name,
    String description = '',
    required List<ExerciseModel> exercises,
    List<RoutineExerciseConfig>? exerciseConfigs,
    int restDurationSeconds = RoutineModel.defaultRestDurationSeconds,
  }) async {
    final r = RoutineModel(
      id: _routines.length + 1,
      name: name,
      description: description,
      exerciseIds: exercises.map((e) => e.id).toList(),
      exerciseNames: exercises.map((e) => e.name).toList(),
      restDurationSeconds: restDurationSeconds,
      createdAt: DateTime.now(),
    );
    _routines.add(r);
    _ctrl.add(List.of(_routines));
    return r;
  }

  @override
  Future<RoutineModel> updateRoutine({
    required int id,
    required String name,
    String description = '',
    required List<RoutineExerciseConfig> exerciseConfigs,
    int restDurationSeconds = RoutineModel.defaultRestDurationSeconds,
    DateTime? createdAt,
  }) async {
    final updated = RoutineModel(
      id: id,
      name: name,
      description: description,
      exerciseIds: exerciseConfigs.map((c) => c.exerciseId).toList(),
      exerciseNames: exerciseConfigs.map((c) => c.exerciseName).toList(),
      restDurationSeconds: restDurationSeconds,
      createdAt: createdAt ?? DateTime.now(),
    );
    final idx = _routines.indexWhere((r) => r.id == id);
    if (idx >= 0) _routines[idx] = updated;
    _ctrl.add(List.of(_routines));
    return updated;
  }

  @override
  Future<bool> deleteRoutine(int id) async {
    _routines.removeWhere((r) => r.id == id);
    _ctrl.add(List.of(_routines));
    return true;
  }
}

double _relativeLuminance(Color c) {
  double linearize(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linearize(c.r) +
      0.7152 * linearize(c.g) +
      0.0722 * linearize(c.b);
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = _relativeLuminance(fg);
  final l2 = _relativeLuminance(bg);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Madde 8: Kontrast oranı ve grafik erişilebilirlik özetleri', () {
    test('textPlaceholder ve textSecondary WCAG AA >= 4.5:1 kontrast sağlar', () {
      final placeholderOnVariant =
          _contrastRatio(AppColors.textPlaceholder, AppColors.surfaceVariant);
      final placeholderOnSurface =
          _contrastRatio(AppColors.textPlaceholder, AppColors.surface);
      final secondaryOnVariant =
          _contrastRatio(AppColors.textSecondary, AppColors.surfaceVariant);

      expect(placeholderOnVariant, greaterThanOrEqualTo(4.5));
      expect(placeholderOnSurface, greaterThanOrEqualTo(4.5));
      expect(secondaryOnVariant, greaterThanOrEqualTo(4.5));
    });

    testWidgets('Analiz grafikleri tarih, değer ve birim içeren metin özeti sunar',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final today = DateTime.now();
      final workoutRepo = _TestWorkoutRepo([
        WorkoutSessionModel(
          id: 1,
          title: 'Göğüs Günü',
          startTime: today,
          endTime: today.add(const Duration(minutes: 45)),
          durationSeconds: 2700,
          totalVolume: 800,
          sets: [
            WorkoutSetModel(
              exerciseId: 1,
              exerciseName: 'Bench Press (Barbell)',
              setNumber: 1,
              weight: 80,
              reps: 10,
              rpe: 8.0,
              isCompleted: true,
            ),
          ],
        ),
      ]);
      final analyticsRepo = _TestAnalyticsRepo([
        BodyMetricModel(id: 1, date: today, weightKg: 78.5),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            exerciseRepositoryProvider.overrideWithValue(_TestExerciseRepo()),
            workoutRepositoryProvider.overrideWithValue(workoutRepo),
            analyticsRepositoryProvider.overrideWithValue(analyticsRepo),
            routineRepositoryProvider.overrideWithValue(_TestRoutineRepo()),
            workoutDraftStorageProvider
                .overrideWithValue(MemoryWorkoutDraftStorage()),
          ],
          child: const MaterialApp(home: AnalyticsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('one_rm_accessible_summary')), findsOneWidget);
      final oneRmText = tester
          .widget<Text>(find.byKey(const Key('one_rm_accessible_summary')))
          .data!;
      expect(oneRmText, contains('kg'));
      expect(oneRmText, contains('Rekor'));

      expect(
        find.byKey(const Key('muscle_volume_accessible_summary')),
        findsOneWidget,
      );
      final muscleText = tester
          .widget<Text>(
            find.byKey(const Key('muscle_volume_accessible_summary')),
          )
          .data!;
      expect(muscleText, contains('kg'));
      expect(muscleText, contains('set'));

      await tester.scrollUntilVisible(
        find.byKey(const Key('correlation_accessible_summary')),
        300,
      );
      final corrText = tester
          .widget<Text>(
            find.byKey(const Key('correlation_accessible_summary')),
          )
          .data!;
      expect(corrText, contains('78.5 kg'));
      expect(corrText, contains('800 kg'));
    });
  });

  group('Madde 7: Set girişi erişilebilirlik ve 48x48 dokunma hedefleri', () {
    testWidgets(
      'Dar mobil ekranda (320x568 & 411x914) taşma olmaz, Check ve KG/LBS >= 48x48 ve Semantics etiketlidir',
      (tester) async {
        for (final size in const [Size(411, 914), Size(320, 568)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          final workoutRepo = _TestWorkoutRepo([
            WorkoutSessionModel(
              id: 1,
              title: 'Önceki',
              startTime: DateTime(2026, 3, 10),
              totalVolume: 800,
              sets: [
                WorkoutSetModel(
                  exerciseId: 1,
                  exerciseName: 'Bench Press (Barbell)',
                  setNumber: 1,
                  weight: 80,
                  reps: 10,
                  rpe: 7.5,
                  isCompleted: true,
                ),
              ],
            ),
          ]);

          final container = ProviderContainer(
            overrides: [
              exerciseRepositoryProvider.overrideWithValue(_TestExerciseRepo()),
              workoutRepositoryProvider.overrideWithValue(workoutRepo),
              analyticsRepositoryProvider
                  .overrideWithValue(_TestAnalyticsRepo()),
              routineRepositoryProvider.overrideWithValue(_TestRoutineRepo()),
              workoutDraftStorageProvider
                  .overrideWithValue(MemoryWorkoutDraftStorage()),
            ],
          );

          final notifier = container.read(activeWorkoutProvider.notifier);
          notifier.startWorkout(customTitle: 'Test Oturumu');
          await notifier.addExercise(
            ExerciseModel(
              id: 1,
              name: 'Bench Press (Barbell)',
              category: ExerciseCategories.push,
              muscleGroup: MuscleGroups.chest,
            ),
          );

          final semanticsHandle = tester.ensureSemantics();

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const MaterialApp(home: ActiveWorkoutScreen()),
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));

          expect(tester.takeException(), isNull, reason: 'Viewport $size taşma üretti');

          // 48x48 dokunma hedefleri
          final checkSize = tester.getSize(find.byKey(const Key('check_set_1_0')));
          expect(checkSize.width, greaterThanOrEqualTo(48));
          expect(checkSize.height, greaterThanOrEqualTo(48));

          final kgSize =
              tester.getSize(find.byKey(const Key('session_unit_toggle_1_kg')));
          expect(kgSize.width, greaterThanOrEqualTo(48));
          expect(kgSize.height, greaterThanOrEqualTo(48));

          final lbsSize =
              tester.getSize(find.byKey(const Key('session_unit_toggle_1_lbs')));
          expect(lbsSize.width, greaterThanOrEqualTo(48));
          expect(lbsSize.height, greaterThanOrEqualTo(48));

          // Semantics etiketleri
          expect(
            find.bySemanticsLabel(RegExp(r'Set 1 tamamlandı')),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(RegExp(r'Set 1 ağırlık')),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(RegExp(r'Set 1 tekrar')),
            findsOneWidget,
          );

          semanticsHandle.dispose();
          container.dispose();
        }

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );
  });

  group('Madde 6: 5 viewport x 1.0x/2.0x metin ölçeği taşmasız düzen', () {
    const viewports = [
      Size(320, 568),
      Size(390, 844),
      Size(844, 390),
      Size(650, 420),
      Size(1280, 820),
    ];

    testWidgets(
      'HambroApp tüm 5 viewport ve 1.0x/2.0x yazı ölçeklerinde taşmasız açılır ve yatayda FAQ erişilebilir',
      (tester) async {
        for (final size in viewports) {
          for (final scale in const [1.0, 2.0]) {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;

            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  exerciseRepositoryProvider
                      .overrideWithValue(_TestExerciseRepo()),
                  workoutRepositoryProvider
                      .overrideWithValue(_TestWorkoutRepo()),
                  analyticsRepositoryProvider
                      .overrideWithValue(_TestAnalyticsRepo()),
                  routineRepositoryProvider
                      .overrideWithValue(_TestRoutineRepo()),
                  workoutDraftStorageProvider
                      .overrideWithValue(MemoryWorkoutDraftStorage()),
                ],
                child: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: const HambroApp(),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(
              tester.takeException(),
              isNull,
              reason: 'HambroApp taşma üretti: $size @ ${scale}x',
            );

            // Yatay/desktop ekranlarda NavigationRail içinde FAQ erişilebilir olmalı
            if (size.width >= 600 && scale == 1.0) {
              expect(find.text('FAQ'), findsWidgets);
            }
          }
        }

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );

    testWidgets(
      'AddExerciseDialog ve CreateRoutineDialog dar ve kısa ekranlarda taşmasız açılır',
      (tester) async {
        for (final size in const [Size(320, 568), Size(650, 420)]) {
          for (final scale in const [1.0, 2.0]) {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;

            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  exerciseRepositoryProvider
                      .overrideWithValue(_TestExerciseRepo()),
                  routineRepositoryProvider
                      .overrideWithValue(_TestRoutineRepo()),
                ],
                child: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: const MaterialApp(
                    home: Scaffold(body: AddExerciseDialog()),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'AddExerciseDialog taşma üretti: $size @ ${scale}x',
            );

            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  exerciseRepositoryProvider
                      .overrideWithValue(_TestExerciseRepo()),
                  routineRepositoryProvider
                      .overrideWithValue(_TestRoutineRepo()),
                ],
                child: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: const MaterialApp(
                    home: Scaffold(body: CreateRoutineDialog()),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'CreateRoutineDialog taşma üretti: $size @ ${scale}x',
            );
          }
        }

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );
  });

  group('Madde 5 UI: Çakışma ve iptal onay diyalogları', () {
    testWidgets(
      'Aktif antrenman varken yeni şablon başlatılınca 3 seçenekli çakışma diyaloğu açılır',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer(
          overrides: [
            exerciseRepositoryProvider.overrideWithValue(_TestExerciseRepo()),
            workoutRepositoryProvider.overrideWithValue(_TestWorkoutRepo()),
            routineRepositoryProvider.overrideWithValue(_TestRoutineRepo()),
            workoutDraftStorageProvider
                .overrideWithValue(MemoryWorkoutDraftStorage()),
          ],
        );
        addTearDown(container.dispose);

        container.read(activeWorkoutProvider.notifier).startWorkout(
              customTitle: 'Devam Eden İdman',
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: RoutinesScreen(onRoutineStarted: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('start_routine_button_Push Day')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('routine_conflict_return_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('routine_conflict_append_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('routine_conflict_replace_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Kaydedilmemiş ilerleme varken İptal butonuna basınca onay diyaloğu açılır',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer(
          overrides: [
            exerciseRepositoryProvider.overrideWithValue(_TestExerciseRepo()),
            workoutRepositoryProvider.overrideWithValue(_TestWorkoutRepo()),
            routineRepositoryProvider.overrideWithValue(_TestRoutineRepo()),
            workoutDraftStorageProvider
                .overrideWithValue(MemoryWorkoutDraftStorage()),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(activeWorkoutProvider.notifier);
        notifier.startWorkout(customTitle: 'İptal Testi');
        await notifier.addExercise(
          ExerciseModel(
            id: 1,
            name: 'Bench Press (Barbell)',
            category: ExerciseCategories.push,
            muscleGroup: MuscleGroups.chest,
          ),
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: ActiveWorkoutScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        await tester.tap(find.byKey(const Key('cancel_workout_button')));
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.byKey(const Key('keep_working_out_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('confirm_cancel_workout_button')),
          findsOneWidget,
        );

        // Devam et -> oturum kapanmamalı
        await tester.tap(find.byKey(const Key('keep_working_out_button')));
        await tester.pump(const Duration(milliseconds: 300));
        expect(container.read(activeWorkoutProvider).isActive, isTrue);

        // Tekrar İptal -> Evet, İptal Et -> oturum kapanmalı
        await tester.tap(find.byKey(const Key('cancel_workout_button')));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.byKey(const Key('confirm_cancel_workout_button')));
        await tester.pump(const Duration(milliseconds: 300));
        expect(container.read(activeWorkoutProvider).isActive, isFalse);
      },
    );
  });
}
