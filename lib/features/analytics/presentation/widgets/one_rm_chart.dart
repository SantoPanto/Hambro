import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/formulas.dart';
import '../../../exercises/data/exercise_model.dart';
import '../../../exercises/providers/exercise_provider.dart';
import '../../../workout_session/providers/active_workout_provider.dart';
import '../../providers/analytics_provider.dart';

/// FAZ 2.1 - Epley ve Brzycki formülleriyle 1RM (One Rep Max) gelişimini
/// fl_chart çizgi grafiği üzerinden gösteren kart (Yazı ile aramalı egzersiz seçicili).
class OneRmChartCard extends ConsumerWidget {
  const OneRmChartCard({super.key});

  Future<void> _openSearchableExercisePicker(
    BuildContext context,
    WidgetRef ref,
    List<ExerciseModel> exercises,
    int? currentSelectedId,
    Set<int> exerciseIdsWithData,
  ) async {
    final pickedId = await showDialog<int>(
      context: context,
      builder: (_) => _SearchableExercisePickerDialog(
        exercises: exercises,
        currentSelectedId: currentSelectedId,
        exerciseIdsWithData: exerciseIdsWithData,
      ),
    );

    if (pickedId != null) {
      ref.read(selectedAnalyticsExerciseIdProvider.notifier).state = pickedId;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercisesAsync = ref.watch(allExercisesProvider);
    final historyAsync = ref.watch(workoutHistoryProvider);
    final selectedExId = ref.watch(selectedAnalyticsExerciseIdProvider);
    final selectedFormula = ref.watch(selectedOneRmFormulaProvider);
    final points = ref.watch(oneRmProgressionProvider);

    final exercises = exercisesAsync.valueOrNull ?? const <ExerciseModel>[];
    final sessions = historyAsync.valueOrNull ?? const [];

    final exerciseIdsWithData = <int>{};
    for (final s in sessions) {
      for (final setItem in s.sets) {
        if (setItem.isCompleted && setItem.weight > 0 && setItem.reps > 0) {
          exerciseIdsWithData.add(setItem.exerciseId);
        }
      }
    }

    int? effectiveExId = selectedExId;
    if (effectiveExId == null && exerciseIdsWithData.isNotEmpty) {
      effectiveExId = exerciseIdsWithData.first;
    }
    effectiveExId ??= exercises.firstOrNull?.id;

    final selectedExercise =
        exercises.where((e) => e.id == effectiveExId).firstOrNull;

    final maxOneRmPoint = points.isEmpty
        ? null
        : points.reduce(
            (a, b) => a.estimatedOneRm >= b.estimatedOneRm ? a : b,
          );
    final maxOneRm = maxOneRmPoint?.estimatedOneRm ?? 0.0;
    final latestPoint = points.isEmpty ? null : points.last;
    final latestOneRm = latestPoint?.estimatedOneRm ?? 0.0;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final dateFmt = DateFormat('dd.MM.yyyy');
    final accessibleSummary = points.isEmpty
        ? '1RM Özeti: Seçili egzersiz için veri yok.'
        : '1RM Özeti (${selectedFormula.label}): Rekor ${WorkoutFormulas.formatWeight(maxOneRm)} kg (${dateFmt.format(maxOneRmPoint!.date)}), '
            'Son ${WorkoutFormulas.formatWeight(latestOneRm)} kg (${dateFmt.format(latestPoint!.date)}).';

    return Card(
      key: const Key('one_rm_chart_card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Başlık ve Formül Seçici (Epley / Brzycki)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSizes.p12,
              runSpacing: AppSizes.p8,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1RM (One Rep Max) Tahmini ve Gelişimi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Ağırlık ve tekrardan maksimum tek tekrar kapasitesi analizi',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: AppSizes.p8,
                  runSpacing: AppSizes.p4,
                  children: OneRmFormulaType.values.map((formula) {
                    final isSelected = selectedFormula == formula;
                    return ChoiceChip(
                      key: Key('formula_chip_${formula.name}'),
                      label: Text(
                        formula.label,
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: isSelected,
                      onSelected: (_) {
                        ref
                            .read(selectedOneRmFormulaProvider.notifier)
                            .state = formula;
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p16),

            // Arama Destekli Egzersiz Seçici ve Özet 1RM Rozetleri (Responsive)
            LayoutBuilder(
              builder: (context, constraints) {
                final stackSelector =
                    constraints.maxWidth < 420 || textScale >= 1.45;
                final selectorWidget = InkWell(
                  key: const Key('one_rm_exercise_selector'),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  onTap: exercises.isEmpty
                      ? null
                      : () => _openSearchableExercisePicker(
                            context,
                            ref,
                            exercises,
                            effectiveExId,
                            exerciseIdsWithData,
                          ),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Analiz Edilen Egzersiz (Aramak için dokun)',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      suffixIcon: Icon(
                        Icons.arrow_drop_down_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    child: Text(
                      selectedExercise != null
                          ? '${selectedExercise.name} (${selectedExercise.muscleGroup})'
                          : 'Egzersiz seçin...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                );

                final recordBadge = points.isEmpty
                    ? null
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p12,
                          vertical: AppSizes.p8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusSm),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: stackSelector
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'REKOR 1RM',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '${WorkoutFormulas.formatWeight(maxOneRm)} kg',
                              key: const Key('best_one_rm_value'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              'Son: ${WorkoutFormulas.formatWeight(latestOneRm)} kg',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );

                if (stackSelector) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      selectorWidget,
                      if (recordBadge != null) ...[
                        const SizedBox(height: AppSizes.p12),
                        recordBadge,
                      ],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: selectorWidget),
                    if (recordBadge != null) ...[
                      const SizedBox(width: AppSizes.p12),
                      recordBadge,
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSizes.p20),

            // fl_chart Çizgi Grafiği (Erişilebilir Semantics etiketli)
            Semantics(
              label: accessibleSummary,
              child: SizedBox(
                height: 220,
                child: points.isEmpty
                    ? const Center(
                        child: Text(
                          'Seçili egzersiz için henüz tamamlanmış set verisi bulunmuyor.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : _buildLineChart(points),
              ),
            ),
            if (points.isNotEmpty) ...[
              const SizedBox(height: AppSizes.p12),
              Text(
                accessibleSummary,
                key: const Key('one_rm_accessible_summary'),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart(List<OneRmDataPoint> points) {
    final spots = List.generate(points.length, (i) {
      return FlSpot(i.toDouble(), points[i].estimatedOneRm);
    });

    final values = points.map((p) => p.estimatedOneRm).toList();
    final minVal = values.reduce((a, b) => a < b ? a : b);
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final padding = ((maxVal - minVal) * 0.25).clamp(5.0, 50.0);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (points.length - 1).toDouble().clamp(1.0, double.infinity),
        minY: (minVal - padding).clamp(0.0, double.infinity),
        maxY: maxVal + padding,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.border,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, _) => Text(
                '${value.toInt()}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 28,
              getTitlesWidget: (value, _) {
                final idx = value.toInt();
                if (idx < 0 || idx >= points.length) {
                  return const SizedBox.shrink();
                }
                final dateStr = DateFormat('dd/MM').format(points[idx].date);
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.toInt().clamp(0, points.length - 1);
                final p = points[idx];
                final rpeText = p.rpe != null
                    ? '\nRPE: ${WorkoutFormulas.formatWeight(p.rpe!)}'
                    : '';
                return LineTooltipItem(
                  '1RM: ${WorkoutFormulas.formatWeight(p.estimatedOneRm)} kg\n'
                  'Set: ${WorkoutFormulas.formatWeight(p.bestWeight)}kg × ${p.bestReps}$rpeText',
                  const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: AppColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withValues(alpha: 0.14),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchableExercisePickerDialog extends StatefulWidget {
  final List<ExerciseModel> exercises;
  final int? currentSelectedId;
  final Set<int> exerciseIdsWithData;

  const _SearchableExercisePickerDialog({
    required this.exercises,
    required this.currentSelectedId,
    required this.exerciseIdsWithData,
  });

  @override
  State<_SearchableExercisePickerDialog> createState() =>
      _SearchableExercisePickerDialogState();
}

class _SearchableExercisePickerDialogState
    extends State<_SearchableExercisePickerDialog> {
  final _searchController = TextEditingController();
  late final List<ExerciseModel> _sortedExercises;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _sortedExercises = [...widget.exercises]..sort((a, b) {
        final aHas = widget.exerciseIdsWithData.contains(a.id) ? 0 : 1;
        final bHas = widget.exerciseIdsWithData.contains(b.id) ? 0 : 1;
        if (aHas != bHas) return aHas.compareTo(bHas);
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _sortedExercises.where((ex) {
      if (_query.isEmpty) return true;
      return ex.name.toLowerCase().contains(_query) ||
          ex.muscleGroup.toLowerCase().contains(_query) ||
          ex.category.toLowerCase().contains(_query) ||
          ex.equipment.toLowerCase().contains(_query);
    }).toList();

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: AppSizes.p8),
                  const Expanded(
                    child: Text(
                      'Analiz Edilecek Egzersizi Seç',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p12),
              TextField(
                key: const Key('one_rm_exercise_search_input'),
                controller: _searchController,
                autofocus: true,
                onChanged: (val) {
                  setState(() => _query = val.trim().toLowerCase());
                },
                decoration: InputDecoration(
                  hintText: 'Egzersiz, kas grubu veya ekipman yazın...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppSizes.p12),
              Expanded(
                child: Material(
                  color: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'Aramanızla eşleşen egzersiz bulunamadı.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const Divider(
                            color: AppColors.border,
                            height: 1,
                          ),
                          itemBuilder: (context, index) {
                            final ex = filtered[index];
                            final isSelected =
                                ex.id == widget.currentSelectedId;
                            final hasData =
                                widget.exerciseIdsWithData.contains(ex.id);

                            return ListTile(
                              key: Key('one_rm_pick_ex_${ex.id}'),
                              dense: true,
                              selected: isSelected,
                              selectedTileColor:
                                  AppColors.primary.withValues(alpha: 0.14),
                              leading: Icon(
                                Icons.fitness_center_rounded,
                                size: 18,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                              title: Text(
                                ex.name,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                '${ex.muscleGroup} • ${ex.equipment}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: hasData
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'Veri Var',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    )
                                  : null,
                              onTap: () => Navigator.of(context).pop(ex.id),
                            );
                          },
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
