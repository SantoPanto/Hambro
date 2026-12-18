import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/formulas.dart';
import '../../data/analytics_repository.dart';
import '../../providers/analytics_provider.dart';

/// FAZ 2.4 - Vücut ağırlığı girişi ve antrenman hacmiyle üst üste (korelasyonlu)
/// fl_chart çizgi grafiği düzeni.
class BodyWeightCorrelationCard extends ConsumerStatefulWidget {
  const BodyWeightCorrelationCard({super.key});

  @override
  ConsumerState<BodyWeightCorrelationCard> createState() =>
      _BodyWeightCorrelationCardState();
}

class _BodyWeightCorrelationCardState
    extends ConsumerState<BodyWeightCorrelationCard> {
  final _weightController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveBodyWeight() async {
    final normalized = _weightController.text.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen geçerli bir vücut ağırlığı (kg) girin.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    await ref.read(analyticsRepositoryProvider).saveBodyMetric(
          weightKg: parsed,
        );
    _weightController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Vücut ağırlığı (${WorkoutFormulas.formatWeight(parsed)} kg) kaydedildi.',
          ),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final correlationPoints = ref.watch(bodyWeightCorrelationProvider);
    final bodyMetricsAsync = ref.watch(bodyMetricsStreamProvider);
    final latestMetric = bodyMetricsAsync.valueOrNull?.lastOrNull;
    final latestWeight = latestMetric?.weightKg;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final dateFmt = DateFormat('dd.MM.yyyy');
    final latestPoint =
        correlationPoints.isEmpty ? null : correlationPoints.last;
    final accessibleSummary = latestPoint == null
        ? 'Korelasyon Özeti: Henüz vücut ağırlığı veya antrenman hacmi kaydı yok.'
        : 'Korelasyon Özeti (${dateFmt.format(latestPoint.date)}): '
            'Vücut ağırlığı ${latestWeight != null ? '${WorkoutFormulas.formatWeight(latestWeight)} kg' : 'girilmedi'}, '
            'günlük hacim ${WorkoutFormulas.formatWeight(latestPoint.workoutVolumeKg)} kg.';

    return Card(
      key: const Key('body_weight_correlation_card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Başlık ve Lejant
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSizes.p12,
              runSpacing: AppSizes.p8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vücut Ağırlığı ve Antrenman Hacmi Korelasyonu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      latestWeight != null
                          ? 'Güncel Vücut Ağırlığı: ${WorkoutFormulas.formatWeight(latestWeight)} kg'
                          : 'Vücut ağırlığınızı girerek antrenman hacmiyle korelasyonunu izleyin',
                      key: const Key('current_body_weight_label'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: AppSizes.p12,
                  runSpacing: AppSizes.p4,
                  children: const [
                    _LegendItem(
                      color: AppColors.accent,
                      label: 'Vücut Ağırlığı (kg)',
                    ),
                    _LegendItem(
                      color: AppColors.primary,
                      label: 'Antrenman Hacmi',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p16),

            // Hızlı Vücut Ağırlığı Giriş Satırı (Responsive)
            LayoutBuilder(
              builder: (context, constraints) {
                final stackInput =
                    constraints.maxWidth < 380 || textScale >= 1.45;
                final inputField = TextField(
                  key: const Key('body_weight_input'),
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*[.,]?\d{0,2}'),
                    ),
                  ],
                  onSubmitted: (_) => _saveBodyWeight(),
                  decoration: const InputDecoration(
                    hintText: 'Bugünkü vücut ağırlığınız (Örn: 78.5 kg)...',
                    prefixIcon: Icon(
                      Icons.monitor_weight_outlined,
                      size: 18,
                      color: AppColors.accent,
                    ),
                  ),
                );
                final saveBtn = ElevatedButton.icon(
                  key: const Key('save_body_weight_button'),
                  onPressed: _saveBodyWeight,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Kaydet'),
                );

                if (stackInput) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      inputField,
                      const SizedBox(height: AppSizes.p8),
                      saveBtn,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: inputField),
                    const SizedBox(width: AppSizes.p12),
                    saveBtn,
                  ],
                );
              },
            ),
            const SizedBox(height: AppSizes.p20),

            // Üst Üste (Korelasyonlu) Çizgi Grafik (Erişilebilir Semantics etiketli)
            Semantics(
              label: accessibleSummary,
              child: SizedBox(
                height: 220,
                child: correlationPoints.isEmpty
                    ? const Center(
                        child: Text(
                          'Korelasyon grafiği için vücut ağırlığı veya antrenman verisi girin.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : _buildCorrelationChart(correlationPoints),
              ),
            ),
            if (correlationPoints.isNotEmpty) ...[
              const SizedBox(height: AppSizes.p12),
              Text(
                accessibleSummary,
                key: const Key('correlation_accessible_summary'),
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

  Widget _buildCorrelationChart(List<BodyCorrelationPoint> points) {
    // Vücut ağırlığı ve antrenman hacmini aynı Y ekseninde (0..100 normalize ölçekte)
    // üst üste çizip tooltip'te gerçek değerlerini gösteriyoruz.
    final weights = points
        .where((p) => p.bodyWeightKg != null && p.bodyWeightKg! > 0)
        .map((p) => p.bodyWeightKg!)
        .toList();
    final minW = weights.isEmpty
        ? 50.0
        : weights.reduce((a, b) => a < b ? a : b) - 2.0;
    final maxW = weights.isEmpty
        ? 100.0
        : weights.reduce((a, b) => a > b ? a : b) + 2.0;

    final maxV = points
        .map((p) => p.workoutVolumeKg)
        .fold<double>(0.0, (a, b) => a > b ? a : b);

    double normalizeWeight(double w) {
      if (maxW <= minW) return 50.0;
      return ((w - minW) / (maxW - minW) * 80.0) + 10.0;
    }

    double normalizeVolume(double v) {
      if (maxV <= 0) return 10.0;
      return ((v / maxV) * 80.0) + 10.0;
    }

    final weightSpots = <FlSpot>[];
    final volumeSpots = <FlSpot>[];

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      if (p.bodyWeightKg != null && p.bodyWeightKg! > 0) {
        weightSpots.add(FlSpot(i.toDouble(), normalizeWeight(p.bodyWeightKg!)));
      }
      volumeSpots.add(FlSpot(i.toDouble(), normalizeVolume(p.workoutVolumeKg)));
    }

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (points.length - 1).toDouble().clamp(1.0, double.infinity),
        minY: 0,
        maxY: 100,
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
              interval: 25,
              getTitlesWidget: (value, _) {
                final mappedWeight = minW + ((value - 10.0) / 80.0) * (maxW - minW);
                return Text(
                  '${mappedWeight.toStringAsFixed(0)}kg',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                );
              },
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
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat('dd/MM').format(points[idx].date),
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
                if (spot.barIndex == 0) {
                  return LineTooltipItem(
                    'Hacim: ${WorkoutFormulas.formatWeight(p.workoutVolumeKg)} kg',
                    const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                } else {
                  return LineTooltipItem(
                    'Kilo: ${p.bodyWeightKg != null ? WorkoutFormulas.formatWeight(p.bodyWeightKg!) : "-"} kg',
                    const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                }
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          // 1. Antrenman Hacmi Çizgisi (Yeşil)
          LineChartBarData(
            spots: volumeSpots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: AppColors.primary,
            barWidth: 2.5,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withValues(alpha: 0.10),
            ),
          ),
          // 2. Vücut Ağırlığı Çizgisi (Mavi)
          if (weightSpots.isNotEmpty)
            LineChartBarData(
              spots: weightSpots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: AppColors.accent,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
