import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/formulas.dart';
import '../../exercises/providers/exercise_provider.dart';
import '../../workout_session/providers/active_workout_provider.dart';
import '../../workout_session/providers/rest_timer_provider.dart';
import '../data/routine_model.dart';
import '../data/routine_repository.dart';
import '../providers/routine_provider.dart';
import 'widgets/create_routine_dialog.dart';

/// FAZ 3.2 - Şablon (Routine) Oluşturma, Düzenleme ve Tek Tuşla Oturum Başlatma Ekranı
class RoutinesScreen extends ConsumerWidget {
  final VoidCallback onRoutineStarted;

  const RoutinesScreen({
    super.key,
    required this.onRoutineStarted,
  });

  Future<void> _openCreateOrEditRoutineDialog(
    BuildContext context,
    WidgetRef ref, {
    RoutineModel? existingRoutine,
  }) async {
    final saved = await showDialog<RoutineModel>(
      context: context,
      builder: (_) => CreateRoutineDialog(existingRoutine: existingRoutine),
    );

    if (saved != null) {
      ref.invalidate(routinesStreamProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existingRoutine != null
                  ? '"${saved.name}" şablonu güncellendi.'
                  : '"${saved.name}" şablonu oluşturuldu.',
            ),
            backgroundColor: AppColors.primaryDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _startRoutine(
    BuildContext context,
    WidgetRef ref,
    RoutineModel routine,
  ) async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final activeState = ref.read(activeWorkoutProvider);
    final exercises = ref.read(allExercisesProvider).valueOrNull ?? const [];

    // Madde 5: Aktif bir antrenman varken üzerine doğrudan yazma — kullanıcı kararını al!
    if (activeState.isActive) {
      final decision = await showDialog<String>(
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
                  color: AppColors.warning,
                  size: 22,
                ),
                SizedBox(width: AppSizes.p8),
                Expanded(
                  child: Text(
                    'Devam Eden Antrenman Var',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              '"${activeState.title}" oturumu şu anda aktif. "${routine.name}" şablonuyla ne yapmak istersiniz?',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
            actionsOverflowButtonSpacing: AppSizes.p8,
            actions: [
              TextButton(
                key: const Key('routine_conflict_return_button'),
                onPressed: () => Navigator.of(dialogContext).pop('return'),
                child: const Text('Mevcut Oturuma Dön'),
              ),
              OutlinedButton(
                key: const Key('routine_conflict_append_button'),
                onPressed: () => Navigator.of(dialogContext).pop('append'),
                child: const Text('Hareketleri Ekle'),
              ),
              ElevatedButton(
                key: const Key('routine_conflict_replace_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(dialogContext).pop('replace'),
                child: const Text('Yenisini Başlat'),
              ),
            ],
          );
        },
      );

      if (decision == null) return;
      if (decision == 'return') {
        onRoutineStarted();
        return;
      }
      if (decision == 'append') {
        await ref
            .read(activeWorkoutProvider.notifier)
            .appendExercisesFromRoutine(routine, exercises);
        onRoutineStarted();
        return;
      }
      // decision == 'replace' -> dinlenme sayacını kapat ve yeni oturum başlat
      ref.read(restTimerProvider.notifier).stopTimer();
    }

    await ref
        .read(activeWorkoutProvider.notifier)
        .startWorkoutFromRoutine(routine, exercises);
    onRoutineStarted();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routinesAsync = ref.watch(routinesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrenman Şablonları (Routines)'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.p16),
            child: ElevatedButton.icon(
              key: const Key('open_create_routine_dialog_button'),
              onPressed: () => _openCreateOrEditRoutineDialog(context, ref),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Yeni Şablon'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: routinesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Text(
                'Şablonlar yüklenemedi: $err',
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
            data: (routines) {
              if (routines.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.p24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.playlist_add_rounded,
                          size: 52,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: AppSizes.p16),
                        const Text(
                          'Henüz Bir Antrenman Şablonunuz Yok',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p8),
                        const Text(
                          '"Push", "Pull", "Ağır Bacak Günü" gibi şablonlar oluşturarak tek tuşla tüm hareketlerinizle oturumu başlatabilirsiniz.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSizes.p20),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _openCreateOrEditRoutineDialog(context, ref),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('İlk Şablonunu Oluştur'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p16,
                  AppSizes.p16,
                  AppSizes.p16,
                  96,
                ),
                itemCount: routines.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSizes.p12),
                itemBuilder: (context, index) {
                  final routine = routines[index];
                  return _buildRoutineCard(context, ref, routine);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRoutineCard(
    BuildContext context,
    WidgetRef ref,
    RoutineModel routine,
  ) {
    final configs = routine.exerciseConfigs;

    return Card(
      key: Key('routine_card_${routine.name}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSizes.p12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  ),
                  child: const Icon(
                    Icons.layers_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routine.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Dinlenme: ${routine.formattedRestDuration}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      if (routine.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          routine.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  key: Key('edit_routine_button_${routine.name}'),
                  tooltip: 'Şablonu Düzenle',
                  onPressed: () => _openCreateOrEditRoutineDialog(
                    context,
                    ref,
                    existingRoutine: routine,
                  ),
                  icon: const Icon(
                    Icons.edit_rounded,
                    size: 20,
                    color: AppColors.accent,
                  ),
                ),
                IconButton(
                  tooltip: 'Şablonu Sil',
                  onPressed: () async {
                    await ref
                        .read(routineRepositoryProvider)
                        .deleteRoutine(routine.id);
                    ref.invalidate(routinesStreamProvider);
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p16),

            // Şablondaki Hareket Rozetleri (Varsayılan ağırlık/tekrar/RPE özetleriyle)
            Wrap(
              spacing: AppSizes.p8,
              runSpacing: AppSizes.p8,
              children: List.generate(configs.length, (i) {
                final c = configs[i];
                final firstSetWithData = c.sets.where(
                  (s) => s.weight != null || s.reps != null || s.rpe != null,
                ).firstOrNull;

                var suffix = '';
                if (firstSetWithData != null) {
                  final parts = <String>[];
                  if (firstSetWithData.weight != null) {
                    parts.add(
                      '${WorkoutFormulas.formatWeight(firstSetWithData.weight!)}${c.weightUnit}',
                    );
                  }
                  if (firstSetWithData.reps != null) {
                    parts.add('${firstSetWithData.reps}t');
                  }
                  if (firstSetWithData.rpe != null) {
                    parts.add(
                      'RPE ${WorkoutFormulas.formatWeight(firstSetWithData.rpe!)}',
                    );
                  }
                  suffix = ' (${c.sets.length}× ${parts.join(' ')})';
                }

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '${i + 1}. ${c.exerciseName}$suffix',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSizes.p16),

            // Tek Tuşla Oturumu Tüm Hareketleriyle Başlat Butonu
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                key: Key('start_routine_button_${routine.name}'),
                onPressed: () => _startRoutine(context, ref, routine),
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: Text(
                  'Şablonla Başlat (${configs.length} Hareket)',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
