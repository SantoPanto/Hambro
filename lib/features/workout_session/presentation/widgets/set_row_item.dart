import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/formulas.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../providers/active_workout_provider.dart';

class SetRowItem extends StatelessWidget {
  final int exerciseId;
  final int setIndex;
  final String weightUnit;
  final ActiveSetItem setItem;
  final ValueChanged<String> onWeightChanged;
  final ValueChanged<String> onRepsChanged;
  final ValueChanged<double> onRpeChanged;
  final VoidCallback onToggleCompleted;
  final VoidCallback? onDeleteSet;

  const SetRowItem({
    super.key,
    required this.exerciseId,
    required this.setIndex,
    this.weightUnit = 'kg',
    required this.setItem,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onRpeChanged,
    required this.onToggleCompleted,
    this.onDeleteSet,
  });

  Color _getRpeColor(double? rpe) {
    if (rpe == null) return AppColors.textSecondary;
    if (rpe <= 7.0) return AppColors.primary;
    if (rpe <= 8.5) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final prev = setItem.previousMemory;
    final hasPrev = prev != null && (prev.weight > 0 || prev.reps > 0);
    final prevWeightInUnit = hasPrev
        ? WorkoutFormulas.convertWeight(prev.weight, 'kg', weightUnit)
        : 0.0;
    final prevLabel = hasPrev
        ? '${WorkoutFormulas.formatWeight(prevWeightInUnit)} $weightUnit × ${prev.reps}'
        : '—';

    final currentRpe = setItem.rpe;
    final sliderValue = (currentRpe ?? 7.5).clamp(1.0, 10.0);
    final rpeColor = _getRpeColor(currentRpe);
    final rirValue = currentRpe != null ? (10.0 - currentRpe) : null;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final weightSemanticLabel =
        'Set ${setItem.setNumber} ağırlık ($weightUnit)${hasPrev ? ', önceki $prevLabel' : ''}';
    final repsSemanticLabel =
        'Set ${setItem.setNumber} tekrar${hasPrev ? ', önceki $prevLabel' : ''}';
    final checkSemanticLabel = 'Set ${setItem.setNumber} tamamlandı';

    Widget buildWeightField() {
      return FocusTraversalOrder(
        order: const NumericFocusOrder(1),
        child: SetNumericInputField(
          fieldKey: Key('weight_input_${exerciseId}_$setIndex'),
          value: setItem.weightText,
          placeholder: setItem.weightPlaceholderForUnit(weightUnit),
          semanticLabel: weightSemanticLabel,
          isDecimal: true,
          isCompleted: setItem.isCompleted,
          textInputAction: TextInputAction.next,
          onChanged: onWeightChanged,
        ),
      );
    }

    Widget buildRepsField() {
      return FocusTraversalOrder(
        order: const NumericFocusOrder(2),
        child: SetNumericInputField(
          fieldKey: Key('reps_input_${exerciseId}_$setIndex'),
          value: setItem.repsText,
          placeholder: setItem.repsPlaceholder,
          semanticLabel: repsSemanticLabel,
          isDecimal: false,
          isCompleted: setItem.isCompleted,
          textInputAction: TextInputAction.next,
          onChanged: onRepsChanged,
        ),
      );
    }

    Widget buildCheckButton() {
      return FocusTraversalOrder(
        order: const NumericFocusOrder(3),
        child: Semantics(
          button: true,
          checked: setItem.isCompleted,
          label: checkSemanticLabel,
          child: InkWell(
            key: Key('check_set_${exerciseId}_$setIndex'),
            onTap: onToggleCompleted,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 48,
              ),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: setItem.isCompleted
                        ? AppColors.primary
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: setItem.isCompleted
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: setItem.isCompleted
                        ? Colors.black
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget? buildDeleteButton() {
      if (onDeleteSet == null) return null;
      return IconButton(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        padding: EdgeInsets.zero,
        tooltip: 'Seti Kaldır',
        onPressed: onDeleteSet,
        icon: const Icon(
          Icons.remove_circle_outline_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
      );
    }

    Widget buildRpeSection({required bool isCompact}) {
      final rpeBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: rpeColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          currentRpe != null
              ? 'RPE ${WorkoutFormulas.formatWeight(currentRpe)} (${WorkoutFormulas.formatWeight(rirValue!)} RIR)'
              : 'RPE / RIR (1-10)',
          key: Key('rpe_badge_${exerciseId}_$setIndex'),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: rpeColor,
          ),
        ),
      );

      final slider = FocusTraversalOrder(
        order: const NumericFocusOrder(4),
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            activeTrackColor: rpeColor,
            thumbColor: rpeColor,
            inactiveTrackColor: AppColors.border,
          ),
          child: Slider(
            key: Key('rpe_slider_${exerciseId}_$setIndex'),
            value: sliderValue,
            min: 1.0,
            max: 10.0,
            divisions: 18,
            label:
                'RPE ${WorkoutFormulas.formatWeight(sliderValue)} (${WorkoutFormulas.formatWeight(10.0 - sliderValue)} RIR)',
            onChanged: onRpeChanged,
          ),
        ),
      );

      if (isCompact) {
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              rpeBadge,
              slider,
            ],
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(top: 4, left: 46, right: 4),
        child: Row(
          children: [
            rpeBadge,
            Expanded(child: slider),
          ],
        ),
      );
    }

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 420 || textScale >= 1.45;
          final deleteButton = buildDeleteButton();

          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p8,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: setItem.isCompleted
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isCompact) ...[
                  // Dar ekran / yüksek yazı ölçeği: 2 satırlı taşmasız düzen
                  Row(
                    children: [
                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: setItem.isCompleted
                              ? AppColors.primary
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Set ${setItem.setNumber}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: setItem.isCompleted
                                ? Colors.black
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),
                      Expanded(
                        child: Text(
                          'Önceki: $prevLabel',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: hasPrev
                                ? AppColors.textSecondary
                                : AppColors.textPlaceholder,
                          ),
                        ),
                      ),
                      ?deleteButton,
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ağırlık (${weightUnit.toUpperCase()})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            buildWeightField(),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tekrar',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            buildRepsField(),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),
                      buildCheckButton(),
                    ],
                  ),
                ] else
                  Row(
                    children: [
                      // 1. Set Numarası
                      SizedBox(
                        width: 38,
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: setItem.isCompleted
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${setItem.setNumber}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: setItem.isCompleted
                                  ? Colors.black
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),

                      // 2. Önceki Set Özeti (Referans Etiketi)
                      Expanded(
                        flex: 3,
                        child: Text(
                          prevLabel,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: hasPrev
                                ? AppColors.textSecondary
                                : AppColors.textPlaceholder,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),

                      // 3. Ağırlık (KG/LBS) Kutucuğu
                      Expanded(flex: 3, child: buildWeightField()),
                      const SizedBox(width: AppSizes.p8),

                      // 4. Tekrar Kutucuğu
                      Expanded(flex: 3, child: buildRepsField()),
                      const SizedBox(width: AppSizes.p8),

                      // 5. Tamamlandı (Check) Butonu (48x48 dokunma alanı)
                      buildCheckButton(),

                      // 6. Set Silme İkonu (Birden fazla set varsa)
                      ?deleteButton,
                    ],
                  ),

                // FAZ 2.2 - RPE / RIR (1-10 Zorluk Derecesi) Kaydırmalı Slider Alanı
                buildRpeSection(isCompact: isCompact),
              ],
            ),
          );
        },
      ),
    );
  }
}
