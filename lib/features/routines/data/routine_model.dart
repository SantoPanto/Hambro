import 'dart:convert';

import 'package:isar/isar.dart';

part 'routine_model.g.dart';

/// Şablon içindeki tek bir setin varsayılan (önceden tanımlı) değerleri
class RoutineSetTemplate {
  final double? weight;
  final int? reps;
  final double? rpe;

  const RoutineSetTemplate({
    this.weight,
    this.reps,
    this.rpe,
  });

  RoutineSetTemplate copyWith({
    double? weight,
    bool clearWeight = false,
    int? reps,
    bool clearReps = false,
    double? rpe,
    bool clearRpe = false,
  }) {
    return RoutineSetTemplate(
      weight: clearWeight ? null : (weight ?? this.weight),
      reps: clearReps ? null : (reps ?? this.reps),
      rpe: clearRpe ? null : (rpe ?? this.rpe),
    );
  }

  Map<String, dynamic> toJson() => {
        'weight': weight,
        'reps': reps,
        'rpe': rpe,
      };

  factory RoutineSetTemplate.fromJson(Map<String, dynamic> json) {
    return RoutineSetTemplate(
      weight: (json['weight'] as num?)?.toDouble(),
      reps: (json['reps'] as num?)?.toInt(),
      rpe: (json['rpe'] as num?)?.toDouble(),
    );
  }
}

/// Şablon içindeki bir egzersizin varsayılan set/ağırlık/tekrar/RPE ve ağırlık birimi yapılandırması
class RoutineExerciseConfig {
  final int exerciseId;
  final String exerciseName;
  final String weightUnit; // 'kg' veya 'lbs'
  final List<RoutineSetTemplate> sets;

  const RoutineExerciseConfig({
    required this.exerciseId,
    required this.exerciseName,
    this.weightUnit = 'kg',
    this.sets = const [
      RoutineSetTemplate(),
      RoutineSetTemplate(),
      RoutineSetTemplate(),
    ],
  });

  RoutineExerciseConfig copyWith({
    int? exerciseId,
    String? exerciseName,
    String? weightUnit,
    List<RoutineSetTemplate>? sets,
  }) {
    return RoutineExerciseConfig(
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      weightUnit: weightUnit ?? this.weightUnit,
      sets: sets ?? this.sets,
    );
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'exerciseName': exerciseName,
        'weightUnit': weightUnit,
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  factory RoutineExerciseConfig.fromJson(Map<String, dynamic> json) {
    final rawSets = (json['sets'] as List<dynamic>?) ?? const [];
    final unit = (json['weightUnit'] as String?) == 'lbs' ? 'lbs' : 'kg';
    return RoutineExerciseConfig(
      exerciseId: (json['exerciseId'] as num?)?.toInt() ?? 0,
      exerciseName: (json['exerciseName'] as String?) ?? '',
      weightUnit: unit,
      sets: rawSets
          .map(
            (e) => RoutineSetTemplate.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }
}

/// FAZ 3.2 - Kullanıcının tek tuşla antrenman başlatabilmesi için
/// oluşturduğu Şablon (Routine) Isar koleksiyonu.
@collection
class RoutineModel {
  static const int defaultRestDurationSeconds = 90;
  static const int maxRestDurationSeconds = 600; // 10 dakika

  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value, caseSensitive: false)
  late String name;

  late String description;

  /// Şablonda yer alan egzersizlerin ID listesi
  List<int> exerciseIds;

  /// Hızlı önizleme için egzersiz isimleri
  List<String> exerciseNames;

  /// Her egzersiz için önceden tanımlanmış set/ağırlık/tekrar/RPE değerlerinin JSON gösterimi
  String exerciseConfigsJson;

  /// Şablon için varsayılan dinlenme süresi (saniye, en fazla 600 sn = 10 dk)
  int restDurationSeconds;

  DateTime createdAt;

  RoutineModel({
    this.id = Isar.autoIncrement,
    required this.name,
    this.description = '',
    this.exerciseIds = const [],
    this.exerciseNames = const [],
    this.exerciseConfigsJson = '',
    this.restDurationSeconds = defaultRestDurationSeconds,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Eski kayıtlarda 0 olabileceği için güvenli (1..600 sn) dinlenme süresi döner.
  @ignore
  int get effectiveRestDurationSeconds => restDurationSeconds > 0
      ? restDurationSeconds.clamp(1, maxRestDurationSeconds)
      : defaultRestDurationSeconds;

  @ignore
  String get formattedRestDuration {
    final total = effectiveRestDurationSeconds;
    final mins = total ~/ 60;
    final secs = total % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Kayıtlı JSON'dan her egzersizin varsayılan set şablonlarını döner.
  /// Eski kayıtlarda JSON boşsa exerciseIds/exerciseNames üzerinden 3'er boş set üretir.
  @ignore
  List<RoutineExerciseConfig> get exerciseConfigs {
    if (exerciseConfigsJson.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(exerciseConfigsJson) as List<dynamic>;
        return decoded
            .map(
              (e) => RoutineExerciseConfig.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
      } catch (_) {
        // Bozuk JSON varsa geriye dönük varsayılan listeye düş
      }
    }

    return List.generate(exerciseIds.length, (i) {
      final exName = i < exerciseNames.length ? exerciseNames[i] : 'Egzersiz';
      return RoutineExerciseConfig(
        exerciseId: exerciseIds[i],
        exerciseName: exName,
      );
    });
  }

  /// Yapılandırma listesini JSON string'e çevirir.
  static String encodeConfigs(List<RoutineExerciseConfig> configs) {
    return jsonEncode(configs.map((c) => c.toJson()).toList());
  }

  /// Belirli bir egzersiz için kayıtlı yapılandırmayı döner.
  RoutineExerciseConfig? configForExercise(int exerciseId, String name) {
    final configs = exerciseConfigs;
    for (final c in configs) {
      if (c.exerciseId == exerciseId) return c;
    }
    for (final c in configs) {
      if (c.exerciseName.toLowerCase() == name.toLowerCase()) return c;
    }
    return null;
  }
}
