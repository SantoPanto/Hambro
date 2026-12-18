import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/analytics/data/body_metric_model.dart';
import '../../features/exercises/data/exercise_model.dart';
import '../../features/routines/data/routine_model.dart';
import '../../features/workout_session/data/workout_session_model.dart';
import '../constants/default_exercises.dart';

final isarServiceProvider = Provider<IsarService>((ref) {
  throw UnimplementedError('IsarService main.dart içinde başlatılmalıdır.');
});

enum DatabaseStartupStage { locateDirectory, openDatabase, prepareDatabase }

class DatabaseStartupException implements Exception {
  final DatabaseStartupStage stage;
  final String? directory;
  final Object cause;

  const DatabaseStartupException(this.stage, this.cause, {this.directory});

  @override
  String toString() => 'DatabaseStartupException (${stage.name}): $cause';
}

class IsarService {
  static const String dbName = 'hambro_db';
  static const String metaFileName = 'hambro_meta.json';

  final Isar isar;

  IsarService(this.isar);

  /// Yerel veritabanını açar ve açılış hatalarını veri dosyalarını silmeden bildirir.
  static Future<IsarService> init({String? customDirectory}) async {
    var stage = DatabaseStartupStage.locateDirectory;
    String? directory;

    final schemas = <CollectionSchema<dynamic>>[
      ExerciseModelSchema,
      WorkoutSessionModelSchema,
      BodyMetricModelSchema,
      RoutineModelSchema,
    ];

    try {
      directory =
          customDirectory ?? (await getApplicationDocumentsDirectory()).path;
      stage = DatabaseStartupStage.openDatabase;
      final isar =
          Isar.getInstance(dbName) ??
          await Isar.open(schemas, directory: directory, name: dbName);
      stage = DatabaseStartupStage.prepareDatabase;
      final service = IsarService(isar);
      await service._seedInitialDataIfNeeded();
      return service;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        DatabaseStartupException(stage, error, directory: directory),
        stackTrace,
      );
    }
  }

  File? get _metaFile {
    final dir = isar.directory;
    if (dir == null || dir.isEmpty) return null;
    return File('$dir${Platform.pathSeparator}$metaFileName');
  }

  Future<bool> _hasDefaultRoutinesBeenSeeded() async {
    final file = _metaFile;
    if (file == null) return false;
    try {
      if (!await file.exists()) return false;
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> &&
          decoded['defaultRoutinesSeeded'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _markDefaultRoutinesSeeded() async {
    final file = _metaFile;
    if (file == null) return;
    try {
      Map<String, dynamic> payload = <String, dynamic>{};
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic>) {
          payload = Map<String, dynamic>.from(decoded);
        }
      }
      if (payload['defaultRoutinesSeeded'] == true) return;
      payload['defaultRoutinesSeeded'] = true;
      await file.writeAsString(jsonEncode(payload), flush: true);
    } catch (_) {
      // Metadata yazılamazsa açılışı kesme
    }
  }

  /// Veritabanı ilk kez oluşturulmuşsa veya yeni varsayılan egzersizler eklendiyse
  /// eksik olanları (mevcut verileri bozmadan) ekler ve ilk kurulumda hazır şablonları oluşturur.
  /// Kullanıcı tüm şablonları bilerek sildiyse yeniden açılışta varsayılan şablonlar geri getirilmez.
  Future<void> _seedInitialDataIfNeeded() async {
    final existingExercises = await isar.exerciseModels.where().findAll();
    final isFreshInstall = existingExercises.isEmpty;
    final existingNames = existingExercises
        .map((e) => e.name.trim().toLowerCase())
        .toSet();

    final missingDefaults = DefaultExercises.initialExercises
        .where((e) => !existingNames.contains(e.name.trim().toLowerCase()))
        .toList();

    if (missingDefaults.isNotEmpty) {
      await isar.writeTxn(() async {
        await isar.exerciseModels.putAll(missingDefaults);
      });
    }

    final alreadySeeded = await _hasDefaultRoutinesBeenSeeded();
    final routineCount = await isar.routineModels.count();

    if (alreadySeeded) {
      return;
    }

    if (routineCount > 0 || !isFreshInstall) {
      // Mevcut veritabanında şablonlar zaten oluşturulmuş (veya kullanıcı tarafından silinmiş)
      await _markDefaultRoutinesSeeded();
      return;
    }

    final allExercises = await isar.exerciseModels.where().findAll();
    final pushEx = allExercises
        .where((e) => e.category == ExerciseCategories.push)
        .take(4)
        .toList();
    final pullEx = allExercises
        .where((e) => e.category == ExerciseCategories.pull)
        .take(4)
        .toList();
    final legEx = allExercises
        .where((e) => e.category == ExerciseCategories.legs)
        .take(4)
        .toList();

    final initialRoutines = <RoutineModel>[
      if (pushEx.isNotEmpty)
        RoutineModel(
          name: 'Push (İtme Günü)',
          description: 'Göğüs, Omuz ve Triceps odaklı temel itme şablonu',
          exerciseIds: pushEx.map((e) => e.id).toList(),
          exerciseNames: pushEx.map((e) => e.name).toList(),
        ),
      if (pullEx.isNotEmpty)
        RoutineModel(
          name: 'Pull (Çekme Günü)',
          description: 'Sırt, Arka Omuz ve Biceps odaklı çekme şablonu',
          exerciseIds: pullEx.map((e) => e.id).toList(),
          exerciseNames: pullEx.map((e) => e.name).toList(),
        ),
      if (legEx.isNotEmpty)
        RoutineModel(
          name: 'Ağır Bacak Günü',
          description: 'Quads, Hamstrings ve Kalça odaklı alt vücut şablonu',
          exerciseIds: legEx.map((e) => e.id).toList(),
          exerciseNames: legEx.map((e) => e.name).toList(),
        ),
    ];

    if (initialRoutines.isNotEmpty) {
      await isar.writeTxn(() async {
        await isar.routineModels.putAll(initialRoutines);
      });
    }
    await _markDefaultRoutinesSeeded();
  }
}
