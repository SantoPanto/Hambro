import 'package:isar/isar.dart';

import 'workout_set_model.dart';

part 'workout_session_model.g.dart';

/// Tamamlanan bir antrenman oturumunu temsil eden Isar koleksiyonu.
@collection
class WorkoutSessionModel {
  Id id = Isar.autoIncrement;

  late String title;

  @Index()
  late DateTime startTime;

  DateTime? endTime;

  int durationSeconds;

  /// Oturumdaki tamamlanmış tüm setlerin toplam hacmi (Ağırlık x Tekrar)
  double totalVolume;

  /// Oturumda yapılan tüm setler
  List<WorkoutSetModel> sets;

  WorkoutSessionModel({
    this.id = Isar.autoIncrement,
    this.title = 'Antrenman Oturumu',
    DateTime? startTime,
    this.endTime,
    this.durationSeconds = 0,
    this.totalVolume = 0.0,
    this.sets = const [],
  }) : startTime = startTime ?? DateTime.now();
}
