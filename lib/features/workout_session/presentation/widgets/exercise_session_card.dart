import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/formulas.dart';
import '../../providers/active_workout_provider.dart';
import '../../providers/rest_timer_provider.dart';
import 'set_row_item.dart';

class ExerciseSessionCard extends ConsumerWidget {
  final ActiveExerciseItem exerciseItem;
  final VoidCallback? onSetCompleted;

  const ExerciseSessionCard({
    super.key,
    required this.exerciseItem,
    this.onSetCompleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(activeWorkoutProvider.notifier);
    final exercise = exerciseItem.exercise;
    final lastMemory = exerciseItem.previousMemory.lastSet;
    final overloadRec = exerciseItem.overloadRecommendation;

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    Widget buildUnitToggle() {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: ['kg', 'lbs'].map((unit) {
            final isSelected = exerciseItem.weightUnit == unit;
            return Semantics(
              button: true,
              selected: isSelected,
              label: '${exercise.name} ağırlık birimi ${unit.toUpperCase()}',
              child: InkWell(
                key: Key('session_unit_toggle_${exercise.id}_$unit'),
                onTap: () => notifier.changeExerciseWeightUnit(
                  exercise.id,
                  unit,
                ),
                borderRadius: BorderRadius.circular(5),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.22)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      unit.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.p16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 460 || textScale >= 1.45;

          return Padding(
            padding: EdgeInsets.all(isCompact ? AppSizes.p12 : AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Kart Başlığı: Egzersiz Adı, Kas Grubu ve Önceki İdman Hafıza Rozeti
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      child: const Icon(
                        Icons.fitness_center_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSizes.p12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: AppSizes.p8,
                            runSpacing: 4,
                            children: [
                              Text(
                                '${exercise.muscleGroup} • ${exercise.equipment}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (lastMemory != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.accent.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Son İdman: ${WorkoutFormulas.formatWeight(WorkoutFormulas.convertWeight(lastMemory.weight, 'kg', exerciseItem.weightUnit))} ${exerciseItem.weightUnit} × ${lastMemory.reps}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!isCompact) ...[
                      const SizedBox(width: AppSizes.p8),
                      buildUnitToggle(),
                    ],
                    // Egzersizi Oturumdan Kaldır Butonu
                    IconButton(
                      constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
                      tooltip: 'Egzersizi Kaldır',
                      onPressed: () => notifier.removeExercise(exercise.id),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (isCompact) ...[
                  const SizedBox(height: AppSizes.p8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: buildUnitToggle(),
                  ),
                ],

                // FAZ 3.1 - Progressive Overload (Aşamalı Yüklenme) Akıllı Öneri Banner'ı
                if (overloadRec != null) ...[
                  const SizedBox(height: AppSizes.p12),
                  Container(
                    key: Key('overload_banner_${exercise.id}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p12,
                      vertical: AppSizes.p8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.45),
                      ),
                    ),
                    child: isCompact
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.trending_up_rounded,
                                    color: AppColors.warning,
                                    size: 18,
                                  ),
                                  const SizedBox(width: AppSizes.p8),
                                  Expanded(
                                    child: Text(
                                      overloadRec.messageForUnit(
                                        exerciseItem.weightUnit,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.p8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  key: Key('apply_overload_${exercise.id}'),
                                  onPressed: () =>
                                      notifier.applyOverloadRecommendation(
                                    exercise.id,
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.warning,
                                    backgroundColor: AppColors.warning
                                        .withValues(alpha: 0.16),
                                  ),
                                  icon: const Icon(
                                    Icons.auto_fix_high_rounded,
                                    size: 14,
                                  ),
                                  label: Text(
                                    overloadRec.badgeLabelForUnit(
                                      exerciseItem.weightUnit,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              const Icon(
                                Icons.trending_up_rounded,
                                color: AppColors.warning,
                                size: 18,
                              ),
                              const SizedBox(width: AppSizes.p8),
                              Expanded(
                                child: Text(
                                  overloadRec
                                      .messageForUnit(exerciseItem.weightUnit),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSizes.p8),
                              TextButton.icon(
                                key: Key('apply_overload_${exercise.id}'),
                                onPressed: () =>
                                    notifier.applyOverloadRecommendation(
                                  exercise.id,
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.warning,
                                  backgroundColor:
                                      AppColors.warning.withValues(alpha: 0.16),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.auto_fix_high_rounded,
                                  size: 14,
                                ),
                                label: Text(
                                  overloadRec.badgeLabelForUnit(
                                    exerciseItem.weightUnit,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],

                const SizedBox(height: AppSizes.p12),

                // Tablo Sütun Başlıkları (Geniş düzende)
                if (!isCompact) ...[
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSizes.p8),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 38,
                          child: Text(
                            'SET',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p8),
                        const Expanded(
                          flex: 3,
                          child: Text(
                            'ÖNCEKİ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p8),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'AĞIRLIK (${exerciseItem.weightUnit.toUpperCase()})',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p8),
                        const Expanded(
                          flex: 3,
                          child: Text(
                            'TEKRAR',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.p8),
                        const SizedBox(
                          width: 48,
                          child: Icon(
                            Icons.done_all_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (exerciseItem.sets.length > 1)
                          const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.p8),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: AppSizes.p8),
                ],

                // Set Satırları
                ...List.generate(exerciseItem.sets.length, (index) {
                  final setItem = exerciseItem.sets[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: SetRowItem(
                      exerciseId: exercise.id,
                      setIndex: index,
                      weightUnit: exerciseItem.weightUnit,
                      setItem: setItem,
                      onWeightChanged: (val) =>
                          notifier.updateSetWeight(exercise.id, index, val),
                      onRepsChanged: (val) =>
                          notifier.updateSetReps(exercise.id, index, val),
                      onRpeChanged: (val) =>
                          notifier.updateSetRpe(exercise.id, index, val),
                      onToggleCompleted: () {
                        final toggleResult =
                            notifier.toggleSetCompletion(exercise.id, index);
                        if (toggleResult == SetToggleResult.invalidReps) {
                          ScaffoldMessenger.of(context)
                            ..clearSnackBars()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Seti tamamlamak için en az 1 tekrar girmelisiniz.',
                                ),
                                backgroundColor: AppColors.warning,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          return;
                        }
                        if (toggleResult == SetToggleResult.completed) {
                          final workoutState = ref.read(activeWorkoutProvider);
                          // Önceden yapılmış antrenman girişi modunda dinlenme sayacı başlamaz
                          if (!workoutState.isBackfillMode) {
                            ref.read(restTimerProvider.notifier).startTimer(
                                  durationSeconds:
                                      workoutState.restDurationSeconds,
                                );
                          }
                          if (onSetCompleted != null) {
                            onSetCompleted!();
                          }
                        }
                      },
                      onDeleteSet: exerciseItem.sets.length > 1
                          ? () =>
                              notifier.removeSetFromExercise(exercise.id, index)
                          : null,
                    ),
                  );
                }),

                const SizedBox(height: AppSizes.p8),

                // Alt Satır: Yeni Set Ekle & Egzersiz Toplam Hacmi
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSizes.p8,
                  runSpacing: AppSizes.p4,
                  children: [
                    TextButton.icon(
                      key: Key('add_set_button_${exercise.id}'),
                      onPressed: () => notifier.addSetToExercise(exercise.id),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Set Ekle'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                    if (exerciseItem.exerciseVolume > 0)
                      Text(
                        'Hacim: ${WorkoutFormulas.formatWeight(exerciseItem.exerciseVolume)} kg',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
