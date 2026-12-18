import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import 'widgets/body_weight_correlation_chart.dart';
import 'widgets/muscle_volume_chart.dart';
import 'widgets/one_rm_chart.dart';

/// FAZ 2 - İleri Düzey İzleme ve Analiz Ekranı
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İleri Düzey Analiz ve Metrikler'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p16,
              AppSizes.p12,
              AppSizes.p16,
              96,
            ),
            children: const [
              // 1. 1RM (One Rep Max) Tahmini Çizgi Grafiği (Epley / Brzycki)
              OneRmChartCard(),
              SizedBox(height: AppSizes.p16),

              // 2. Haftalık Kas Grubu Başına Kaldırılan Tonaj (Volume) Grafiği
              MuscleVolumeChartCard(),
              SizedBox(height: AppSizes.p16),

              // 3. Vücut Ağırlığı Takibi ve Antrenman Hacmi Korelasyon Grafiği
              BodyWeightCorrelationCard(),
            ],
          ),
        ),
      ),
    );
  }
}
