import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hambro/app.dart';
import 'package:hambro/core/constants/default_exercises.dart';
import 'package:hambro/features/analytics/data/analytics_repository.dart';
import 'package:hambro/features/analytics/data/body_metric_model.dart';
import 'package:hambro/features/analytics/providers/analytics_provider.dart';
import 'package:hambro/features/exercises/data/exercise_model.dart';
import 'package:hambro/features/exercises/providers/exercise_provider.dart';
import 'package:hambro/features/routines/data/routine_model.dart';
import 'package:hambro/features/routines/data/routine_repository.dart';
import 'package:hambro/features/routines/providers/routine_provider.dart';
import 'package:hambro/features/workout_session/data/workout_repository.dart';
import 'package:hambro/features/workout_session/data/workout_session_model.dart';
import 'package:hambro/features/workout_session/data/workout_set_model.dart';
import 'package:hambro/features/workout_session/providers/active_workout_provider.dart';

class _FakeWorkoutRepository implements WorkoutRepository {
  final List<WorkoutSessionModel> savedSessions = [];

  @override
  Future<ExercisePreviousMemory> getPreviousMemoryForExercise(
    int exerciseId, {
    DateTime? beforeDate,
  }) async {
    if (exerciseId == 1) {
      const prevSet = PreviousSetMemory(weight: 82.5, reps: 8, rpe: 8.0);
      return const ExercisePreviousMemory(
        exerciseId: 1,
        setsByNumber: {1: prevSet, 2: prevSet, 3: prevSet},
        lastSet: prevSet,
      );
    }
    return ExercisePreviousMemory(exerciseId: exerciseId);
  }

  @override
  Future<Map<int, ExercisePreviousMemory>> getPreviousMemoriesForExercises(
    Iterable<int> exerciseIds, {
    DateTime? beforeDate,
  }) async {
    final map = <int, ExercisePreviousMemory>{};
    for (final id in exerciseIds) {
      map[id] = await getPreviousMemoryForExercise(id, beforeDate: beforeDate);
    }
    return map;
  }

  @override
  Future<WorkoutSessionModel> saveWorkoutSession(
    WorkoutSessionModel session,
  ) async {
    if (session.id < 0) {
      session.id = savedSessions.length + 1;
    }
    savedSessions.add(session);
    return session;
  }

  @override
  Stream<List<WorkoutSessionModel>> watchWorkoutHistory() {
    return Stream.value(List<WorkoutSessionModel>.from(savedSessions));
  }

  @override
  Future<List<WorkoutSessionModel>> getAllSessions() async => savedSessions;

  @override
  Future<bool> deleteWorkoutSession(int id) async {
    savedSessions.removeWhere((s) => s.id == id);
    return true;
  }
}

class _FakeAnalyticsRepository implements AnalyticsRepository {
  final List<BodyMetricModel> metrics = [];

  @override
  Stream<List<BodyMetricModel>> watchBodyMetrics() {
    return Stream.value(metrics);
  }

  @override
  Future<BodyMetricModel> saveBodyMetric({
    required double weightKg,
    DateTime? date,
    String? note,
  }) async {
    final record = BodyMetricModel(
      id: metrics.length + 1,
      date: date ?? DateTime.now(),
      weightKg: weightKg,
      note: note,
    );
    metrics.add(record);
    return record;
  }

  @override
  Future<bool> deleteBodyMetric(int id) async {
    metrics.removeWhere((m) => m.id == id);
    return true;
  }
}

class _FakeRoutineRepository implements RoutineRepository {
  final List<RoutineModel> routines = [];

  @override
  Stream<List<RoutineModel>> watchRoutines() {
    return Stream.value(List<RoutineModel>.from(routines));
  }

  @override
  Future<RoutineModel> createRoutine({
    required String name,
    String description = '',
    required List<ExerciseModel> exercises,
    List<RoutineExerciseConfig>? exerciseConfigs,
    int restDurationSeconds = RoutineModel.defaultRestDurationSeconds,
  }) async {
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
      id: routines.length + 1,
      name: name.trim(),
      description: description.trim(),
      exerciseIds: configs.map((e) => e.exerciseId).toList(),
      exerciseNames: configs.map((e) => e.exerciseName).toList(),
      exerciseConfigsJson: RoutineModel.encodeConfigs(configs),
      restDurationSeconds: restDurationSeconds,
    );
    routines.add(routine);
    return routine;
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
      name: name.trim(),
      description: description.trim(),
      exerciseIds: exerciseConfigs.map((e) => e.exerciseId).toList(),
      exerciseNames: exerciseConfigs.map((e) => e.exerciseName).toList(),
      exerciseConfigsJson: RoutineModel.encodeConfigs(exerciseConfigs),
      restDurationSeconds: restDurationSeconds,
      createdAt: createdAt,
    );
    final idx = routines.indexWhere((r) => r.id == id);
    if (idx != -1) {
      routines[idx] = updated;
    } else {
      routines.add(updated);
    }
    return updated;
  }

  @override
  Future<bool> deleteRoutine(int id) async {
    routines.removeWhere((r) => r.id == id);
    return true;
  }
}

void main() {
  final allInitial = DefaultExercises.initialExercises;
  final sampleExercises = List.generate(allInitial.length, (index) {
    final ex = allInitial[index];
    return ExerciseModel(
      id: index + 1,
      name: ex.name,
      category: ex.category,
      muscleGroup: ex.muscleGroup,
      equipment: ex.equipment,
    );
  });

  testWidgets(
    'Genişletilmiş egzersiz kütüphanesi (Incline Chest Press dahil) ve arama testi',
    (WidgetTester tester) async {
      final fakeWorkoutRepo = _FakeWorkoutRepository();
      final fakeAnalyticsRepo = _FakeAnalyticsRepository();
      final fakeRoutineRepo = _FakeRoutineRepository();

      expect(sampleExercises.length, greaterThanOrEqualTo(170));
      expect(
        sampleExercises.map((e) => e.name.toLowerCase()).toSet().length,
        equals(sampleExercises.length),
      );
      expect(
        sampleExercises.any((e) => e.name == 'Incline Chest Press'),
        isTrue,
      );
      expect(
        sampleExercises.any((e) => e.name == 'Machine Decline Chest Press'),
        isTrue,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            workoutRepositoryProvider.overrideWithValue(fakeWorkoutRepo),
            analyticsRepositoryProvider.overrideWithValue(fakeAnalyticsRepo),
            routineRepositoryProvider.overrideWithValue(fakeRoutineRepo),
            workoutHistoryProvider.overrideWith(
              (ref) => Stream.value(const <WorkoutSessionModel>[]),
            ),
            bodyMetricsStreamProvider.overrideWith(
              (ref) => Stream.value(const <BodyMetricModel>[]),
            ),
            routinesStreamProvider.overrideWith(
              (ref) => Stream.value(const <RoutineModel>[]),
            ),
            allExercisesProvider.overrideWith(
              (ref) => Stream.value(sampleExercises),
            ),
            filteredExercisesProvider.overrideWith((ref) {
              final filter = ref.watch(exerciseFilterProvider);
              final filtered = sampleExercises.where((ex) {
                final matchesCategory =
                    filter.selectedCategory == ExerciseCategories.all ||
                        ex.category == filter.selectedCategory;
                final matchesMuscle =
                    filter.selectedMuscleGroup == MuscleGroups.all ||
                        ex.muscleGroup == filter.selectedMuscleGroup;
                final matchesEquipment =
                    filter.selectedEquipment == EquipmentTypes.all ||
                        ex.equipment == filter.selectedEquipment;
                final matchesQuery = filter.searchQuery.isEmpty ||
                    ex.name
                        .toLowerCase()
                        .contains(filter.searchQuery.toLowerCase());
                return matchesCategory &&
                    matchesMuscle &&
                    matchesEquipment &&
                    matchesQuery;
              }).toList();
              return Stream.value(filtered);
            }),
          ],
          child: const HambroApp(),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Egzersizler'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('exercise_search_input')),
        'Incline Chest',
      );
      await tester.pumpAndSettle();
      expect(find.text('Incline Chest Press'), findsOneWidget);

      // Egzersiz detay sayfasını aç ve kas grupları + nasıl yapılır rehberini doğrula
      await tester.tap(find.text('Incline Chest Press'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('exercise_detail_muscles_card')), findsOneWidget);
      expect(find.text('Çalıştırdığı Kas Grupları'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Nasıl Yapılır? (Adım Adım)'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Nasıl Yapılır? (Adım Adım)'), findsOneWidget);

      // Geri dön
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Analiz sekmesinde arama destekli egzersiz seçicisini doğrula
      await tester.tap(find.text('Analiz'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('one_rm_exercise_selector')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('one_rm_exercise_search_input')),
        'Machine Decline',
      );
      await tester.pumpAndSettle();

      final declineEx = sampleExercises.firstWhere(
        (e) => e.name == 'Machine Decline Chest Press',
      );
      await tester.tap(find.byKey(Key('one_rm_pick_ex_${declineEx.id}')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Machine Decline Chest Press'), findsOneWidget);

      // FAQ sekmesini aç ve bölümleri doğrula
      await tester.tap(find.text('FAQ'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('faq_volume_card')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('faq_sets_reps_card')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('faq_sets_reps_card')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('faq_rpe_rir_card')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('faq_rpe_rir_card')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('faq_epley_brzycki_card')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('faq_epley_brzycki_card')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('faq_usage_guide_card')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('faq_usage_guide_card')), findsOneWidget);
    },
  );

  testWidgets(
    'Şablon oluşturma (sağ panel unselect + ağırlık/tekrar/RPE), düzenleme, otomatik yükleme ve bitirirken güncelleme uyarısı testi',
    (WidgetTester tester) async {
      // Geniş masaüstü görünümü (iki panelli diyalog testi için)
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeWorkoutRepo = _FakeWorkoutRepository();
      final fakeAnalyticsRepo = _FakeAnalyticsRepository();
      final fakeRoutineRepo = _FakeRoutineRepository();

      final benchEx = sampleExercises.firstWhere(
        (e) => e.name == 'Barbell Bench Press',
      );
      final inclineChestEx = sampleExercises.firstWhere(
        (e) => e.name == 'Incline Chest Press',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            workoutRepositoryProvider.overrideWithValue(fakeWorkoutRepo),
            analyticsRepositoryProvider.overrideWithValue(fakeAnalyticsRepo),
            routineRepositoryProvider.overrideWithValue(fakeRoutineRepo),
            workoutHistoryProvider.overrideWith(
              (ref) => fakeWorkoutRepo.watchWorkoutHistory(),
            ),
            bodyMetricsStreamProvider.overrideWith(
              (ref) => Stream.value(fakeAnalyticsRepo.metrics),
            ),
            routinesStreamProvider.overrideWith(
              (ref) => fakeRoutineRepo.watchRoutines(),
            ),
            allExercisesProvider.overrideWith(
              (ref) => Stream.value(sampleExercises),
            ),
            filteredExercisesProvider.overrideWith(
              (ref) => Stream.value(sampleExercises),
            ),
          ],
          child: const HambroApp(),
        ),
      );

      await tester.pumpAndSettle();

      // 1. Şablonlar sekmesine geç ve yeni şablon oluştur
      await tester.tap(find.text('Şablonlar'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('open_create_routine_dialog_button')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('routine_name_input')),
        'Göğüs Günü',
      );

      // Sol panelden 2 egzersiz seç: Barbell Bench Press ve Incline Chest Press
      await tester.enterText(
        find.byKey(const Key('routine_exercise_search_input')),
        'Barbell Bench Press',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('routine_select_ex_${benchEx.id}')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('routine_exercise_search_input')),
        'Incline Chest Press',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(Key('routine_select_ex_${inclineChestEx.id}')),
      );
      await tester.pumpAndSettle();

      // Sağ panelde ikisinin de göründüğünü doğrula:
      // 1. Sıra değiştirme testi: Incline Chest Press'i yukarı taşı -> 1. sıraya geçmeli!
      expect(
        find.byKey(Key('selected_routine_card_${benchEx.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(Key('selected_routine_card_${inclineChestEx.id}')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(Key('move_up_routine_ex_${inclineChestEx.id}')),
      );
      await tester.pumpAndSettle();

      // 2. Birim dönüşümü testi (kg -> lbs -> kg):
      // Incline Chest Press için 1. sete Ağırlık=100 kg gir, LBS'ye çevir (220.5), sonra tekrar KG'ye çevir (100)
      await tester.enterText(
        find.byKey(Key('routine_weight_${inclineChestEx.id}_0')),
        '100',
      );
      await tester.pump();

      await tester.tap(
        find.byKey(Key('routine_unit_toggle_${inclineChestEx.id}_lbs')),
      );
      await tester.pumpAndSettle();
      expect(find.text('220.5'), findsOneWidget);

      await tester.tap(
        find.byKey(Key('routine_unit_toggle_${inclineChestEx.id}_kg')),
      );
      await tester.pumpAndSettle();
      expect(find.text('100'), findsOneWidget);

      // Barbell Bench Press'i sağ panelden UNSELECT et
      await tester.tap(find.byKey(Key('unselect_routine_ex_${benchEx.id}')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(Key('selected_routine_card_${benchEx.id}')),
        findsNothing,
      );

      // Incline Chest Press için 1. sete Ağırlık=10, Tekrar=12, RPE=8 gir
      await tester.enterText(
        find.byKey(Key('routine_weight_${inclineChestEx.id}_0')),
        '10',
      );
      await tester.enterText(
        find.byKey(Key('routine_reps_${inclineChestEx.id}_0')),
        '12',
      );
      await tester.enterText(
        find.byKey(Key('routine_rpe_${inclineChestEx.id}_0')),
        '8',
      );
      await tester.pump();

      // Dinlenme süresi üst sınırı (10 dk) testi: 11 dk gir -> hata mesajı çıkmalı
      await tester.enterText(
        find.byKey(const Key('routine_rest_minutes_input')),
        '11',
      );
      await tester.enterText(
        find.byKey(const Key('routine_rest_seconds_input')),
        '00',
      );
      await tester.tap(find.byKey(const Key('save_routine_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Dinlenme süresi en fazla 10 dakika (10:00) olabilir.'),
        findsOneWidget,
      );

      // Geçerli dinlenme süresi (2 dk 00 sn = 120 sn) gir ve kaydet
      await tester.enterText(
        find.byKey(const Key('routine_rest_minutes_input')),
        '2',
      );
      await tester.enterText(
        find.byKey(const Key('routine_rest_seconds_input')),
        '00',
      );
      await tester.tap(find.byKey(const Key('save_routine_button')));
      await tester.pumpAndSettle();

      expect(fakeRoutineRepo.routines.length, equals(1));
      expect(
        fakeRoutineRepo.routines.first.effectiveRestDurationSeconds,
        equals(120),
      );
      expect(
        fakeRoutineRepo.routines.first.exerciseConfigs.first.sets.first.weight,
        equals(10.0),
      );

      // 2. Şablon Düzenle (Edit) butonunu test et: Adını "Göğüs Günü Pro" yap
      await tester.tap(
        find.byKey(const Key('edit_routine_button_Göğüs Günü')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('routine_name_input')),
        'Göğüs Günü Pro',
      );
      await tester.tap(find.byKey(const Key('save_routine_button')));
      await tester.pumpAndSettle();

      expect(fakeRoutineRepo.routines.first.name, equals('Göğüs Günü Pro'));

      // 3. Şablonla Başlat -> Ağırlığın otomatik olarak "10" kg geldiğini doğrula!
      await tester.tap(
        find.byKey(const Key('start_routine_button_Göğüs Günü Pro')),
      );
      await tester.pumpAndSettle();

      final initialWeightField = tester.widget<TextField>(
        find.byKey(Key('weight_input_${inclineChestEx.id}_0')),
      );
      expect(initialWeightField.controller?.text, equals('10'));

      // 4. Antrenmanda ağırlığı 10'dan 15'e değiştir, 1. seti tamamla (Dinlenme sayacı başlasın)
      await tester.enterText(
        find.byKey(Key('weight_input_${inclineChestEx.id}_0')),
        '15',
      );
      await tester.pump();

      await tester.tap(find.byKey(Key('check_set_${inclineChestEx.id}_0')));
      await tester.pump();
      expect(find.byKey(const Key('floating_rest_timer_banner')), findsOneWidget);
      // Şablondan gelen 2:00 dinlenme süresini ve "Dinlenmeyi Bitir" butonunu doğrula
      expect(find.text('02:00'), findsOneWidget);
      expect(find.text('Dinlenmeyi Bitir'), findsOneWidget);

      await tester.tap(find.byKey(const Key('finish_workout_button')));
      await tester.pumpAndSettle();

      // Uyarı diyaloğunun çıktığını doğrula
      expect(
        find.text(
          'Şablonlarda değişiklik yaptınız bu değişiklikler kaydedilsin mi?',
        ),
        findsOneWidget,
      );

      // Önce 3. seçenek (Vazgeç) -> Antrenmana devam edilmeli
      await tester.tap(find.byKey(const Key('finish_cancel_dialog_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('finish_workout_button')), findsOneWidget);
      expect(fakeWorkoutRepo.savedSessions.length, equals(0));

      // Tekrar "Bitir" -> 1. seçenek (Şablonu Güncelle ve Bitir)
      await tester.tap(find.byKey(const Key('finish_workout_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('finish_update_routine_button')));
      await tester.pumpAndSettle();

      // Şablonun yeni ağırlık (15.0 kg) ile güncellendiğini, antrenmanın kaydedildiğini
      // ve DİNLENME ZAMANLAYICISININ (FloatingRestTimer) OTOMATİK KAPANDIĞINI doğrula!
      expect(fakeWorkoutRepo.savedSessions.length, equals(1));
      expect(
        fakeRoutineRepo.routines.first.exerciseConfigs.first.sets.first.weight,
        equals(15.0),
      );
      expect(find.byKey(const Key('floating_rest_timer_banner')), findsNothing);

      // 5. Geçmiş antrenmanlar bölümünden silme + "emin misiniz?" uyarısı testi
      final savedId = fakeWorkoutRepo.savedSessions.first.id;
      await tester.tap(find.byKey(Key('delete_history_session_$savedId')));
      await tester.pumpAndSettle();

      expect(find.textContaining('emin misiniz?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_delete_session_button')));
      await tester.pumpAndSettle();

      expect(fakeWorkoutRepo.savedSessions, isEmpty);
      expect(
        find.text('Henüz tamamlanmış bir antrenman bulunmuyor.'),
        findsOneWidget,
      );

      // 6. "Önceden Yapılmış Bir Antrenman Gir" testi (şablondan seç, dinlenme sayacı çıkmamalı!)
      await tester.tap(find.byKey(const Key('start_past_workout_button')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('past_workout_routine_Göğüs Günü Pro')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('backfill_mode_badge')), findsOneWidget);

      // Set tamamlandığında dinlenme süresi pop-up'ı ÇIKMAMALI
      await tester.tap(find.byKey(Key('check_set_${inclineChestEx.id}_0')));
      await tester.pump();
      expect(find.byKey(const Key('floating_rest_timer_banner')), findsNothing);

      // Kaydet butonuna bas ve geçmiş antrenmanın eklendiğini doğrula
      await tester.tap(find.byKey(const Key('finish_workout_button')));
      await tester.pumpAndSettle();
      expect(fakeWorkoutRepo.savedSessions.length, equals(1));
    },
  );
}
