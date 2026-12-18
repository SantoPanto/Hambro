import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../data/exercise_model.dart';
import '../domain/exercise_guide.dart';

/// Egzersiz kütüphanesinde bir harekete tıklandığında açılan,
/// çalıştırdığı kas gruplarını ve adım adım yapılış rehberini gösteren detay sayfası.
class ExerciseDetailScreen extends StatelessWidget {
  final ExerciseModel exercise;

  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    final guide = ExerciseGuideEngine.forExercise(exercise);

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            key: const Key('exercise_detail_scroll_view'),
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p16,
              AppSizes.p12,
              AppSizes.p16,
              AppSizes.p32,
            ),
            children: [
              // 1. Özet & Etiketler Kartı
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p20),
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
                              Icons.fitness_center_rounded,
                              color: AppColors.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exercise.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: AppSizes.p8,
                                  runSpacing: 6,
                                  children: [
                                    _InfoChip(
                                      label: exercise.muscleGroup,
                                      color: AppColors.primary,
                                    ),
                                    _InfoChip(
                                      label: exercise.category,
                                      color: AppColors.accent,
                                    ),
                                    _InfoChip(
                                      label: exercise.equipment,
                                      color: AppColors.warning,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p16),
                      Text(
                        guide.overview,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p16),

              // 2. Çalıştırdığı Bölgeler (Anatomi)
              Card(
                key: const Key('exercise_detail_muscles_card'),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.accessibility_new_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          SizedBox(width: AppSizes.p8),
                          Text(
                            'Çalıştırdığı Kas Grupları',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p16),
                      const Text(
                        'BİRİNCİL HEDEF KASLAR',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.7,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p8),
                      Wrap(
                        spacing: AppSizes.p8,
                        runSpacing: AppSizes.p8,
                        children: guide.primaryMuscles
                            .map(
                              (m) => _InfoChip(
                                label: m,
                                color: AppColors.primary,
                                isLarge: true,
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: AppSizes.p16),
                      const Text(
                        'İKİNCİL / YARDIMCI KASLAR',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.7,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p8),
                      Wrap(
                        spacing: AppSizes.p8,
                        runSpacing: AppSizes.p8,
                        children: guide.secondaryMuscles
                            .map(
                              (m) => _InfoChip(
                                label: m,
                                color: AppColors.accent,
                                isLarge: true,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p16),

              // 3. Tekrar Aralığı & Nefes Tekniği
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 560;
                  final repCard = Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.p16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.repeat_rounded,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          const SizedBox(width: AppSizes.p12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Önerilen Tekrar Aralığı',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  guide.recommendedRepRange,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                  final breathCard = Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.p16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.air_rounded,
                            color: AppColors.accent,
                            size: 20,
                          ),
                          const SizedBox(width: AppSizes.p12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Nefes Tekniği',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  guide.breathingCue,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: repCard),
                        const SizedBox(width: AppSizes.p12),
                        Expanded(child: breathCard),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      repCard,
                      const SizedBox(height: AppSizes.p12),
                      breathCard,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSizes.p16),

              // 4. Adım Adım Nasıl Yapılır?
              Card(
                key: const Key('exercise_detail_steps_card'),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.format_list_numbered_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          SizedBox(width: AppSizes.p8),
                          Text(
                            'Nasıl Yapılır? (Adım Adım)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p16),
                      ...List.generate(guide.steps.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.p12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor:
                                    AppColors.primary.withValues(alpha: 0.18),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSizes.p12),
                              Expanded(
                                child: Text(
                                  guide.steps[index],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.45,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p16),

              // 5. Profesyonel Form İpuçları & Kaçınılması Gereken Hatalar
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          SizedBox(width: AppSizes.p8),
                          Text(
                            'Profesyonel Form İpuçları',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p12),
                      ...guide.proTips.map(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.p8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 17,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSizes.p8),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.45,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.p16),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: AppSizes.p16),
                      const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.danger,
                            size: 20,
                          ),
                          SizedBox(width: AppSizes.p8),
                          Text(
                            'Kaçınılması Gereken Yaygın Hatalar',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p12),
                      ...guide.commonMistakes.map(
                        (mistake) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.p8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.cancel_outlined,
                                size: 17,
                                color: AppColors.danger,
                              ),
                              const SizedBox(width: AppSizes.p8),
                              Expanded(
                                child: Text(
                                  mistake,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.45,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isLarge;

  const _InfoChip({
    required this.label,
    required this.color,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 12 : 8,
        vertical: isLarge ? 6 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: isLarge ? 12 : 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
