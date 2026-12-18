import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/isar_service.dart';

/// Aktif antrenman taslağını ve dinlenme zamanlayıcısı durumunu
/// uygulama yeniden açıldığında geri yüklemek üzere yerel diske JSON olarak saklar.
abstract class WorkoutDraftStorage {
  Future<void> saveWorkoutDraft(Map<String, dynamic> data);
  Future<Map<String, dynamic>?> loadWorkoutDraft();
  Future<void> clearWorkoutDraft();

  Future<void> saveRestTimerDraft(Map<String, dynamic> data);
  Future<Map<String, dynamic>?> loadRestTimerDraft();
  Future<void> clearRestTimerDraft();
}

class FileWorkoutDraftStorage implements WorkoutDraftStorage {
  final String directoryPath;

  FileWorkoutDraftStorage(this.directoryPath);

  File get _workoutFile =>
      File('$directoryPath${Platform.pathSeparator}active_workout_draft.json');

  File get _restTimerFile =>
      File('$directoryPath${Platform.pathSeparator}rest_timer_draft.json');

  @override
  Future<void> saveWorkoutDraft(Map<String, dynamic> data) async {
    try {
      await _workoutFile.writeAsString(jsonEncode(data), flush: true);
    } catch (_) {
      // Disk erişimi geçici olarak başarısızsa UI akışını kesme
    }
  }

  @override
  Future<Map<String, dynamic>?> loadWorkoutDraft() async {
    try {
      if (!await _workoutFile.exists()) return null;
      final raw = await _workoutFile.readAsString();
      if (raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<void> clearWorkoutDraft() async {
    try {
      if (await _workoutFile.exists()) {
        await _workoutFile.delete();
      }
    } catch (_) {}
  }

  @override
  Future<void> saveRestTimerDraft(Map<String, dynamic> data) async {
    try {
      await _restTimerFile.writeAsString(jsonEncode(data), flush: true);
    } catch (_) {}
  }

  @override
  Future<Map<String, dynamic>?> loadRestTimerDraft() async {
    try {
      if (!await _restTimerFile.exists()) return null;
      final raw = await _restTimerFile.readAsString();
      if (raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<void> clearRestTimerDraft() async {
    try {
      if (await _restTimerFile.exists()) {
        await _restTimerFile.delete();
      }
    } catch (_) {}
  }
}

class MemoryWorkoutDraftStorage implements WorkoutDraftStorage {
  Map<String, dynamic>? _workoutData;
  Map<String, dynamic>? _restTimerData;

  @override
  Future<void> saveWorkoutDraft(Map<String, dynamic> data) async {
    _workoutData = Map<String, dynamic>.from(data);
  }

  @override
  Future<Map<String, dynamic>?> loadWorkoutDraft() async =>
      _workoutData != null ? Map<String, dynamic>.from(_workoutData!) : null;

  @override
  Future<void> clearWorkoutDraft() async {
    _workoutData = null;
  }

  @override
  Future<void> saveRestTimerDraft(Map<String, dynamic> data) async {
    _restTimerData = Map<String, dynamic>.from(data);
  }

  @override
  Future<Map<String, dynamic>?> loadRestTimerDraft() async =>
      _restTimerData != null
          ? Map<String, dynamic>.from(_restTimerData!)
          : null;

  @override
  Future<void> clearRestTimerDraft() async {
    _restTimerData = null;
  }
}

final workoutDraftStorageProvider = Provider<WorkoutDraftStorage>((ref) {
  try {
    final isarService = ref.watch(isarServiceProvider);
    final dir = isarService.isar.directory;
    if (dir != null && dir.isNotEmpty) {
      return FileWorkoutDraftStorage(dir);
    }
  } catch (_) {
    // Test ortamında IsarService override edilmemiş olabilir
  }
  return MemoryWorkoutDraftStorage();
});
