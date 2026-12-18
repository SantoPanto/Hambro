import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/database/isar_service.dart';
import '../../../core/utils/date_extensions.dart';
import 'body_metric_model.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return AnalyticsRepository(isarService.isar);
});

class AnalyticsRepository {
  final Isar _isar;

  AnalyticsRepository(this._isar);

  /// Vücut ağırlığı kayıtlarını tarihe göre artan sırada canlı (Stream) izler.
  Stream<List<BodyMetricModel>> watchBodyMetrics() {
    return _isar.bodyMetricModels.where().sortByDate().watch(
          fireImmediately: true,
        );
  }

  /// Yeni vücut ağırlığı ölçümü ekler (Aynı günde ölçüm varsa günceller).
  Future<BodyMetricModel> saveBodyMetric({
    required double weightKg,
    DateTime? date,
    String? note,
  }) async {
    if (weightKg <= 0) {
      throw ArgumentError('Geçerli bir vücut ağırlığı girin.');
    }

    final targetDate = (date ?? DateTime.now()).dateOnly;
    final allMetrics = await _isar.bodyMetricModels.where().findAll();
    final existingOnDay = allMetrics
        .where((m) => m.date.isSameDay(targetDate))
        .firstOrNull;

    final record = BodyMetricModel(
      id: existingOnDay?.id ?? Isar.autoIncrement,
      date: targetDate,
      weightKg: weightKg,
      note: note,
    );

    await _isar.writeTxn(() async {
      await _isar.bodyMetricModels.put(record);
    });

    return record;
  }

  /// Bir vücut ağırlığı ölçümünü siler.
  Future<bool> deleteBodyMetric(Id id) {
    return _isar.writeTxn(() async {
      return _isar.bodyMetricModels.delete(id);
    });
  }
}
