import 'package:isar/isar.dart';

part 'body_metric_model.g.dart';

/// Kullanıcının vücut ağırlığı ve metrik takibi için Isar koleksiyonu (Faz 2.4).
@collection
class BodyMetricModel {
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime date;

  /// Vücut ağırlığı (kg)
  late double weightKg;

  /// Opsiyonel kısa not (Örn: "Sabah aç karnına")
  String? note;

  BodyMetricModel({
    this.id = Isar.autoIncrement,
    DateTime? date,
    required this.weightKg,
    this.note,
  }) : date = date ?? DateTime.now();
}
