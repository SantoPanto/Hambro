import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/formulas.dart';
import '../../exercises/data/exercise_model.dart';
import '../../exercises/presentation/exercises_screen.dart';
import '../../exercises/providers/exercise_provider.dart';
import '../../routines/data/routine_model.dart';
import '../../routines/data/routine_repository.dart';
import '../../routines/providers/routine_provider.dart';
import '../data/workout_repository.dart';
import '../data/workout_session_model.dart';
import '../data/workout_set_model.dart';
import '../providers/active_workout_provider.dart';
import '../providers/rest_timer_provider.dart';
import 'widgets/exercise_session_card.dart';

class ActiveWorkoutScreen extends ConsumerWidget {
  final VoidCallback? onSetCompleted;

  const ActiveWorkoutScreen({
    super.key,
    this.onSetCompleted,
  });

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mStr:$sStr';
    }
    return '$mStr:$sStr';
  }

  Future<void> _openExercisePicker(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: ExercisesScreen(
            onExerciseSelected: (ExerciseModel selected) async {
              await ref
                  .read(activeWorkoutProvider.notifier)
                  .addExercise(selected);
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
            },
          ),
        );
      },
    );
  }

  /// Aktif antrenman esnasında kayıtlı şablonlardan (Routines) egzersiz yüklemek için seçim penceresi
  Future<void> _openRoutinePicker(BuildContext context, WidgetRef ref) async {
    final routines = ref.read(routinesStreamProvider).valueOrNull ?? const [];
    final allExercises = ref.read(allExercisesProvider).valueOrNull ?? const [];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.72,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.layers_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: AppSizes.p12),
                    const Expanded(
                      child: Text(
                        'Şablondan Antrenman / Egzersiz Yükle',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p12),
                if (routines.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSizes.p24),
                    child: Text(
                      'Henüz kayıtlı bir şablonunuz yok. Şablonlar sekmesinden yeni şablon oluşturabilirsiniz.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: routines.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSizes.p8),
                      itemBuilder: (context, index) {
                        final routine = routines[index];
                        return Card(
                          margin: EdgeInsets.zero,
                          color: AppColors.background,
                          child: ListTile(
                            key: Key('workout_sheet_routine_${routine.name}'),
                            leading: Container(
                              padding: const EdgeInsets.all(AppSizes.p8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.14),
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusSm),
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                            title: Text(
                              routine.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '${routine.exerciseNames.length} hareket: ${routine.exerciseNames.join(', ')}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            onTap: () async {
                              await ref
                                  .read(activeWorkoutProvider.notifier)
                                  .appendExercisesFromRoutine(
                                    routine,
                                    allExercises,
                                  );
                              if (sheetContext.mounted) {
                                Navigator.of(sheetContext).pop();
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleCancelWorkout(BuildContext context, WidgetRef ref) async {
    final workoutState = ref.read(activeWorkoutProvider);
    final notifier = ref.read(activeWorkoutProvider.notifier);

    if (workoutState.hasUnsavedProgress) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              side: const BorderSide(color: AppColors.border),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  size: 22,
                ),
                SizedBox(width: AppSizes.p8),
                Expanded(
                  child: Text(
                    'Antrenmanı İptal Et?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            content: const Text(
              'Devam eden antrenmandaki kaydedilmemiş egzersiz ve setler silinecektir. İptal etmek istediğinize emin misiniz?',
              style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
            ),
            actions: [
              TextButton(
                key: const Key('keep_working_out_button'),
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Antrenmana Devam Et'),
              ),
              ElevatedButton(
                key: const Key('confirm_cancel_workout_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Evet, İptal Et'),
              ),
            ],
          );
        },
      );

      if (confirmed != true) return;
    }

    ref.read(restTimerProvider.notifier).stopTimer();
    notifier.cancelWorkout();
  }

  Future<void> _handleFinishWorkout(BuildContext context, WidgetRef ref) async {
    final workoutState = ref.read(activeWorkoutProvider);
    final notifier = ref.read(activeWorkoutProvider.notifier);

    // Şablon seçilerek yapılan antrenmanda değişiklik yapıldıysa 3 seçenekli onay diyaloğu göster
    if (workoutState.hasRoutineChanges && workoutState.sourceRoutine != null) {
      final choice = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              side: const BorderSide(color: AppColors.border),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.save_as_rounded,
                  color: AppColors.warning,
                  size: 22,
                ),
                SizedBox(width: AppSizes.p8),
                Expanded(
                  child: Text(
                    'Şablon Güncelleme',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            content: const Text(
              'Şablonlarda değişiklik yaptınız bu değişiklikler kaydedilsin mi?',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
            actionsAlignment: MainAxisAlignment.end,
            actionsOverflowButtonSpacing: AppSizes.p8,
            actions: [
              TextButton(
                key: const Key('finish_cancel_dialog_button'),
                onPressed: () => Navigator.of(dialogContext).pop('cancel'),
                child: const Text(
                  'Vazgeç',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              OutlinedButton(
                key: const Key('finish_keep_old_routine_button'),
                onPressed: () => Navigator.of(dialogContext).pop('keep'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                ),
                child: const Text('Eski Değerleri Koru ve Bitir'),
              ),
              ElevatedButton.icon(
                key: const Key('finish_update_routine_button'),
                onPressed: () => Navigator.of(dialogContext).pop('update'),
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text('Şablonu Güncelle ve Bitir'),
              ),
            ],
          );
        },
      );

      // 3. Seçenek: Vazgeç (veya diyalog dışına tıklama) -> Antrenmana devam et
      if (choice == null || choice == 'cancel') {
        return;
      }

      // 1. Seçenek: Şablonu yeni değerlerle güncelle ve antrenmanı sonlandır
      if (choice == 'update') {
        final orig = workoutState.sourceRoutine!;
        final updatedConfigs = workoutState.toRoutineExerciseConfigs();
        if (updatedConfigs.isNotEmpty) {
          await ref.read(routineRepositoryProvider).updateRoutine(
                id: orig.id,
                name: orig.name,
                description: orig.description,
                exerciseConfigs: updatedConfigs,
                restDurationSeconds: orig.effectiveRestDurationSeconds,
                createdAt: orig.createdAt,
              );
          ref.invalidate(routinesStreamProvider);
        }
      }
      // 2. Seçenek ('keep'): Şablonda eski değerleri tut ve antrenmanı sonlandır
    }

    // Antrenman sonlandırılırken aktif dinlenme sayacı pop-up'ını kapat
    ref.read(restTimerProvider.notifier).stopTimer();
    final savedSession = await notifier.finishWorkout();
    ref.invalidate(workoutHistoryProvider);

    if (savedSession != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Antrenman kaydedildi! Toplam Hacim: ${WorkoutFormulas.formatWeight(savedSession.totalVolume)} kg (${savedSession.sets.length} set)',
          ),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// "Önceden yapılmış bir antrenman gir" penceresi:
  /// Tarih seçimi + Hareket havuzundan veya kayıtlı şablonlardan başlatma (dinlenme süresi olmadan).
  Future<void> _openPastWorkoutDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final routines = ref.read(routinesStreamProvider).valueOrNull ?? const [];
    final allExercises = ref.read(allExercisesProvider).valueOrNull ?? const [];
    final notifier = ref.read(activeWorkoutProvider.notifier);

    DateTime selectedDate = DateTime.now().subtract(const Duration(days: 1));
    String customTitle = '';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final formattedDate = DateFormat('dd.MM.yyyy').format(selectedDate);
            return Dialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSizes.p8),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusSm),
                            ),
                            child: const Icon(
                              Icons.edit_calendar_rounded,
                              color: AppColors.accent,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p12),
                          const Expanded(
                            child: Text(
                              'Önceden Yapılmış Antrenman Gir',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p8),
                      const Text(
                        'Önceden tamamladığınız bir antrenmanı kronometre ve dinlenme sayacı olmadan geçmiş tarihe kaydedin.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p16),

                      // Tarih Seçici Satırı
                      InkWell(
                        key: const Key('past_workout_date_picker_button'),
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() {
                              selectedDate = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                12,
                                0,
                              );
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p12,
                            vertical: AppSizes.p12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusSm),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 18,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: AppSizes.p12),
                              Expanded(
                                child: Text(
                                  'Antrenman Tarihi: $formattedDate',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const Text(
                                'Değiştir',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p12),

                      // İsteğe Bağlı Başlık
                      TextField(
                        key: const Key('past_workout_title_input'),
                        onChanged: (val) => customTitle = val,
                        decoration: const InputDecoration(
                          labelText: 'Antrenman Adı (İsteğe Bağlı)',
                          hintText: 'Örn: Dünkü İtme Antrenmanı...',
                          prefixIcon: Icon(
                            Icons.title_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p16),

                      // Seçenek 1: Hareket Havuzundan Seçerek Başla
                      ElevatedButton.icon(
                        key: const Key('past_workout_from_pool_button'),
                        onPressed: () {
                          ref.read(restTimerProvider.notifier).stopTimer();
                          notifier.startPastWorkout(
                            workoutDate: selectedDate,
                            customTitle: customTitle,
                          );
                          Navigator.of(dialogContext).pop();
                        },
                        icon: const Icon(Icons.fitness_center_rounded, size: 18),
                        label: const Text('Hareket Havuzundan Seçerek Gir'),
                      ),

                      if (routines.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.p16),
                        const Text(
                          'veya Kayıtlı Şablondan Seç:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p8),
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: routines.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 6),
                            itemBuilder: (context, index) {
                              final routine = routines[index];
                              return Card(
                                margin: EdgeInsets.zero,
                                color: AppColors.background,
                                child: ListTile(
                                  key: Key(
                                    'past_workout_routine_${routine.name}',
                                  ),
                                  dense: true,
                                  leading: const Icon(
                                    Icons.layers_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  title: Text(
                                    routine.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${routine.exerciseNames.length} hareket: ${routine.exerciseNames.join(', ')}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                  onTap: () async {
                                    ref
                                        .read(restTimerProvider.notifier)
                                        .stopTimer();
                                    await notifier.startPastWorkoutFromRoutine(
                                      routine: routine,
                                      availableExercises: allExercises,
                                      workoutDate: selectedDate,
                                      customTitle: customTitle,
                                    );
                                    if (dialogContext.mounted) {
                                      Navigator.of(dialogContext).pop();
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutState = ref.watch(activeWorkoutProvider);
    final notifier = ref.read(activeWorkoutProvider.notifier);

    if (!workoutState.isActive) {
      return _buildIdleView(context, ref, notifier);
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final compactActions = screenWidth < 430 || textScale >= 1.45;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              workoutState.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                if (workoutState.isBackfillMode) ...[
                  InkWell(
                    onTap: () async {
                      final current = workoutState.startTime ?? DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: current,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        await notifier.updateBackfillDate(
                          DateTime(picked.year, picked.month, picked.day, 12),
                        );
                      }
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_calendar_rounded,
                          size: 14,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Geçmiş: ${DateFormat('dd.MM.yyyy').format(workoutState.startTime ?? DateTime.now())}',
                          key: const Key('backfill_mode_badge'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const Icon(
                    Icons.timer_outlined,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  _WorkoutElapsedTimerText(
                    startTime: workoutState.startTime,
                  ),
                ],
                const SizedBox(width: AppSizes.p8),
                Flexible(
                  child: Text(
                    'Toplam: ${WorkoutFormulas.formatWeight(workoutState.totalVolume)} kg • ${workoutState.completedSetsCount} set',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('open_routine_picker_in_workout_button'),
            tooltip: 'Şablondan Egzersiz Yükle',
            onPressed: () => _openRoutinePicker(context, ref),
            icon: const Icon(Icons.layers_rounded, color: AppColors.accent),
          ),
          if (compactActions) ...[
            IconButton(
              key: const Key('cancel_workout_button'),
              tooltip: 'Antrenmanı İptal Et',
              onPressed: () => _handleCancelWorkout(context, ref),
              icon: const Icon(Icons.close_rounded, color: AppColors.danger),
            ),
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.p8),
              child: IconButton.filled(
                key: const Key('finish_workout_button'),
                tooltip: workoutState.isBackfillMode ? 'Kaydet' : 'Bitir',
                onPressed: () => _handleFinishWorkout(context, ref),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                ),
                icon: Icon(
                  workoutState.isBackfillMode
                      ? Icons.save_rounded
                      : Icons.flag_rounded,
                  size: 18,
                ),
              ),
            ),
          ] else ...[
            TextButton(
              key: const Key('cancel_workout_button'),
              onPressed: () => _handleCancelWorkout(context, ref),
              child: const Text(
                'İptal',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
            const SizedBox(width: AppSizes.p8),
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.p16),
              child: ElevatedButton.icon(
                key: const Key('finish_workout_button'),
                onPressed: () => _handleFinishWorkout(context, ref),
                icon: Icon(
                  workoutState.isBackfillMode
                      ? Icons.save_rounded
                      : Icons.flag_rounded,
                  size: 18,
                ),
                label: Text(workoutState.isBackfillMode ? 'Kaydet' : 'Bitir'),
              ),
            ),
          ],
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: workoutState.exercises.isEmpty
              ? _buildEmptyActiveSession(context, ref)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.p16,
                    AppSizes.p16,
                    AppSizes.p16,
                    96,
                  ),
                  children: [
                    ...workoutState.exercises.map(
                      (item) => ExerciseSessionCard(
                        exerciseItem: item,
                        onSetCompleted: onSetCompleted,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('add_exercise_to_session_button'),
                            onPressed: () => _openExercisePicker(context, ref),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSizes.p16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusMd),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'Egzersiz Ekle',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openRoutinePicker(context, ref),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.accent,
                              side: const BorderSide(color: AppColors.accent),
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSizes.p16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusMd),
                              ),
                            ),
                            icon: const Icon(Icons.layers_rounded),
                            label: const Text(
                              'Şablondan Ekle',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /// Oturum başlamadığında gösterilen "Başla" ekranı, Şablon Seçim Bölümü ve Detaylı Geçmiş Antrenmanlar
  Widget _buildIdleView(
    BuildContext context,
    WidgetRef ref,
    ActiveWorkoutNotifier notifier,
  ) {
    final historyAsync = ref.watch(workoutHistoryProvider);
    final routinesAsync = ref.watch(routinesStreamProvider);
    final allExercises = ref.watch(allExercisesProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrenman Oturumu'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p16,
              AppSizes.p16,
              AppSizes.p16,
              96,
            ),
            children: [
              // 1. Hızlı Başlangıç Kartı
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSizes.p12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusMd),
                            ),
                            child: const Icon(
                              Icons.bolt_rounded,
                              color: AppColors.primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Yeni Antrenmana Hazır mısın?',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Boş bir oturum başlatın veya aşağıdan kayıtlı bir şablonunuzu seçerek tek tuşla başlayın.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          key: const Key('start_workout_button'),
                          onPressed: () => notifier.startWorkout(),
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: const Text(
                            'Boş Antrenmana Başla',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.p16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const Key('start_past_workout_button'),
                          onPressed: () =>
                              _openPastWorkoutDialog(context, ref),
                          icon: const Icon(
                            Icons.edit_calendar_rounded,
                            size: 20,
                          ),
                          label: const Text(
                            'Önceden Yapılmış Bir Antrenman Gir',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accent,
                            side: const BorderSide(color: AppColors.accent),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.p12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusSm),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p24),

              // 2. Şablonlardan Hızlı Başlat Bölümü
              const Row(
                children: [
                  Icon(
                    Icons.layers_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: AppSizes.p8),
                  Expanded(
                    child: Text(
                      'Şablonla Hızlı Başla',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p12),

              routinesAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSizes.p16),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Text(
                  'Şablonlar yüklenemedi: $err',
                  style: const TextStyle(color: AppColors.danger),
                ),
                data: (routines) {
                  if (routines.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.p16),
                        child: Row(
                          children: const [
                            Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            SizedBox(width: AppSizes.p12),
                            Expanded(
                              child: Text(
                                'Henüz kayıtlı şablon yok. Şablonlar sekmesinden kendi rutinlerinizi oluşturabilirsiniz.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    height: 146,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: routines.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSizes.p12),
                      itemBuilder: (context, index) {
                        final routine = routines[index];
                        return _buildQuickRoutineCard(
                          routine: routine,
                          onStart: () => notifier.startWorkoutFromRoutine(
                            routine,
                            allExercises,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSizes.p24),

              // 3. Detaylı Geçmiş Antrenmanlar Başlığı
              const Row(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: AppColors.accent,
                  ),
                  SizedBox(width: AppSizes.p8),
                  Expanded(
                    child: Text(
                      'Geçmiş Antrenmanlar ve Set Detayları',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p12),

              historyAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSizes.p24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Text(
                  'Geçmiş yüklenemedi: $err',
                  style: const TextStyle(color: AppColors.danger),
                ),
                data: (sessions) {
                  if (sessions.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.p24),
                        child: Column(
                          children: const [
                            Icon(
                              Icons.history_rounded,
                              size: 40,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(height: AppSizes.p12),
                            Text(
                              'Henüz tamamlanmış bir antrenman bulunmuyor.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: List.generate(sessions.length, (index) {
                      return _buildHistoryCard(
                        context,
                        ref,
                        sessions[index],
                        initiallyExpanded: index == 0,
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickRoutineCard({
    required RoutineModel routine,
    required VoidCallback onStart,
  }) {
    return SizedBox(
      width: 240,
      child: Card(
        key: Key('workout_quick_routine_${routine.name}'),
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          onTap: onStart,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        routine.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Text(
                    routine.exerciseNames.join(' • '),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${routine.exerciseNames.length} hareket',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyActiveSession(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.fitness_center_rounded,
              size: 52,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.p16),
            const Text(
              'Oturum Başladı!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            const Text(
              'Set, tekrar ve ağırlık girmek için egzersiz seçin veya kayıtlı bir şablonunuzu yükleyin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.p20),
            Wrap(
              spacing: AppSizes.p12,
              runSpacing: AppSizes.p12,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  key: const Key('add_first_exercise_button'),
                  onPressed: () => _openExercisePicker(context, ref),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Egzersiz Seç'),
                ),
                OutlinedButton.icon(
                  key: const Key('load_routine_in_empty_session_button'),
                  onPressed: () => _openRoutinePicker(context, ref),
                  icon: const Icon(Icons.layers_rounded),
                  label: const Text('Şablon Seç'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndDeleteSession(
    BuildContext context,
    WidgetRef ref,
    WorkoutSessionModel session,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            side: const BorderSide(color: AppColors.border),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.danger,
                size: 22,
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: Text(
                  'Antrenmanı Sil',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            '"${session.title}" antrenmanını kalıcı olarak silmek istediğinizden emin misiniz?\n\nBu işlem antrenmanı geçmişten, ısı haritasından ve tüm analiz grafiklerinden kaldıracaktır.',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          actions: [
            TextButton(
              key: const Key('cancel_delete_session_button'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Vazgeç',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton.icon(
              key: const Key('confirm_delete_session_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: const Text('Evet, Sil'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(workoutRepositoryProvider).deleteWorkoutSession(session.id);
      ref.invalidate(workoutHistoryProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${session.title}" tüm kayıtlardan silindi.'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Geçmiş antrenman oturumunu yapılan her egzersiz ve set bazlı
  /// (kaç kilo × kaç tekrar, RPE, egzersiz hacmi) detaylarıyla gösterir.
  Widget _buildHistoryCard(
    BuildContext context,
    WidgetRef ref,
    WorkoutSessionModel session, {
    bool initiallyExpanded = false,
  }) {
    final dateStr = DateFormat('dd.MM.yyyy • HH:mm').format(session.startTime);

    // Setleri egzersiz adına göre sırayı koruyarak grupla
    final groupedSets = <String, List<WorkoutSetModel>>{};
    for (final s in session.sets) {
      final key = s.exerciseName.isNotEmpty ? s.exerciseName : 'Egzersiz';
      groupedSets.putIfAbsent(key, () => []).add(s);
    }

    return Card(
      key: Key('history_session_card_${session.id}'),
      margin: const EdgeInsets.only(bottom: AppSizes.p12),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: ThemeData.dark().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p8,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSizes.p16,
            0,
            AppSizes.p16,
            AppSizes.p16,
          ),
          iconColor: AppColors.primary,
          collapsedIconColor: AppColors.textSecondary,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  session.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${WorkoutFormulas.formatWeight(session.totalVolume)} kg',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: Key('delete_history_session_${session.id}'),
                tooltip: 'Antrenmanı Sil',
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    _confirmAndDeleteSession(context, ref, session),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '$dateStr • ${groupedSets.length} hareket • ${session.sets.length} set • ${_formatDuration(session.durationSeconds)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          children: [
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: AppSizes.p12),
            if (groupedSets.isEmpty)
              const Text(
                'Bu antrenmanda kaydedilmiş set bulunmuyor.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              )
            else
              ...groupedSets.entries.map((entry) {
                final exerciseName = entry.key;
                final sets = entry.value;
                final muscleGroup = sets.first.muscleGroup;
                final exVolume = sets.fold<double>(
                  0.0,
                  (sum, s) => sum + (s.weight * s.reps),
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: AppSizes.p12),
                  padding: const EdgeInsets.all(AppSizes.p12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Egzersiz Başlığı ve Egzersiz Hacmi
                      Row(
                        children: [
                          const Icon(
                            Icons.fitness_center_rounded,
                            size: 15,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSizes.p8),
                          Expanded(
                            child: Text(
                              exerciseName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (muscleGroup.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: AppSizes.p8),
                              child: Text(
                                muscleGroup,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          Text(
                            '${WorkoutFormulas.formatWeight(exVolume)} kg',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p8),

                      // Her Setin Ağırlık × Tekrar ve RPE Detayı
                      ...sets.map((s) {
                        final weightStr = WorkoutFormulas.formatWeight(s.weight);
                        final setVolStr =
                            WorkoutFormulas.formatWeight(s.weight * s.reps);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Set ${s.setNumber}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSizes.p12),
                              Expanded(
                                child: Text(
                                  '$weightStr kg × ${s.reps} tekrar',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (s.rpe != null)
                                Container(
                                  margin:
                                      const EdgeInsets.only(right: AppSizes.p8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.warning.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'RPE ${WorkoutFormulas.formatWeight(s.rpe!)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warning,
                                    ),
                                  ),
                                ),
                              Text(
                                '($setVolStr kg)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

/// Madde 11: Saniyelik güncellemeyi yalnızca süre göstergesi dinler;
/// süreyi her zaman oturum başlangıç zamanından (wall-clock) hesaplar.
class _WorkoutElapsedTimerText extends StatefulWidget {
  final DateTime? startTime;

  const _WorkoutElapsedTimerText({required this.startTime});

  @override
  State<_WorkoutElapsedTimerText> createState() =>
      _WorkoutElapsedTimerTextState();
}

class _WorkoutElapsedTimerTextState extends State<_WorkoutElapsedTimerText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mStr:$sStr';
    }
    return '$mStr:$sStr';
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.startTime;
    final elapsed = start != null
        ? DateTime.now().difference(start).inSeconds.clamp(0, 86400 * 7)
        : 0;
    return Text(
      _format(elapsed),
      key: const Key('workout_elapsed_timer_text'),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}
