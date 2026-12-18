import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/workout_draft_storage.dart';

/// Dinlenme zamanlayıcısının (Rest Timer) anlık durumu
class RestTimerState {
  final bool isRunning;
  final bool isPaused;
  final int totalSeconds;
  final int remainingSeconds;
  final int defaultDurationSeconds;
  final DateTime? targetEndTime;

  const RestTimerState({
    this.isRunning = false,
    this.isPaused = false,
    this.totalSeconds = 90,
    this.remainingSeconds = 0,
    this.defaultDurationSeconds = 90,
    this.targetEndTime,
  });

  double get progress {
    if (totalSeconds <= 0) return 0.0;
    return (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'isRunning': isRunning,
        'isPaused': isPaused,
        'totalSeconds': totalSeconds,
        'remainingSeconds': remainingSeconds,
        'defaultDurationSeconds': defaultDurationSeconds,
        'targetEndTime': targetEndTime?.toIso8601String(),
      };

  RestTimerState copyWith({
    bool? isRunning,
    bool? isPaused,
    int? totalSeconds,
    int? remainingSeconds,
    int? defaultDurationSeconds,
    DateTime? targetEndTime,
  }) {
    return RestTimerState(
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      defaultDurationSeconds:
          defaultDurationSeconds ?? this.defaultDurationSeconds,
      targetEndTime: targetEndTime ?? this.targetEndTime,
    );
  }
}

/// UI'ı dondurmayan, arka planda (wall-clock tabanlı) çalışabilen ve yeniden açılışta
/// durumunu geri yükleyebilen Dinlenme Zamanlayıcısı Yöneticisi.
class RestTimerNotifier extends StateNotifier<RestTimerState> {
  final WorkoutDraftStorage? _draftStorage;
  final DateTime Function() _now;
  Timer? _ticker;

  RestTimerNotifier({
    WorkoutDraftStorage? draftStorage,
    DateTime Function()? now,
  })  : _draftStorage = draftStorage, // ignore: prefer_initializing_formals
        _now = now ?? DateTime.now,
        super(const RestTimerState());

  /// Uygulama yeniden açıldığında kayıtlı dinlenme zamanlayıcısını geri yükler.
  Future<void> restoreDraft() async {
    final storage = _draftStorage;
    if (storage == null) return;

    final data = await storage.loadRestTimerDraft();
    if (data == null || data['isRunning'] != true) return;

    final isPaused = data['isPaused'] == true;
    final totalSeconds = (data['totalSeconds'] as num?)?.toInt() ?? 90;
    final defaultDuration =
        (data['defaultDurationSeconds'] as num?)?.toInt() ?? 90;
    final savedRemaining = (data['remainingSeconds'] as num?)?.toInt() ?? 0;
    final targetStr = data['targetEndTime'] as String?;
    final target = targetStr != null ? DateTime.tryParse(targetStr) : null;

    if (isPaused) {
      if (savedRemaining <= 0) {
        await storage.clearRestTimerDraft();
        return;
      }
      state = RestTimerState(
        isRunning: true,
        isPaused: true,
        totalSeconds: totalSeconds,
        remainingSeconds: savedRemaining,
        defaultDurationSeconds: defaultDuration,
      );
      return;
    }

    if (target == null) {
      await storage.clearRestTimerDraft();
      return;
    }

    final diffSeconds = target.difference(_now()).inSeconds;
    if (diffSeconds <= 0) {
      await storage.clearRestTimerDraft();
      return;
    }

    state = RestTimerState(
      isRunning: true,
      isPaused: false,
      totalSeconds: totalSeconds,
      remainingSeconds: diffSeconds,
      defaultDurationSeconds: defaultDuration,
      targetEndTime: target,
    );
    _startTicker();
  }

  /// Arka plandan öne dönüldüğünde kalan süreyi anında senkronize eder.
  void syncWithClock() {
    if (!state.isRunning || state.isPaused) return;
    final target = state.targetEndTime;
    if (target == null) return;

    final diffSeconds = target.difference(_now()).inSeconds;
    if (diffSeconds <= 0) {
      stopTimer();
    } else if (diffSeconds != state.remainingSeconds) {
      state = state.copyWith(remainingSeconds: diffSeconds);
    }
  }

  void _persist() {
    final storage = _draftStorage;
    if (storage == null) return;
    if (state.isRunning) {
      unawaited(storage.saveRestTimerDraft(state.toJson()));
    } else {
      unawaited(storage.clearRestTimerDraft());
    }
  }

  /// Bir set tamamlandığında otomatik (veya manuel) olarak geri sayımı başlatır.
  void startTimer({int? durationSeconds}) {
    final duration = durationSeconds ?? state.defaultDurationSeconds;
    final target = _now().add(Duration(seconds: duration));

    state = state.copyWith(
      isRunning: true,
      isPaused: false,
      totalSeconds: duration,
      remainingSeconds: duration,
      targetEndTime: target,
    );

    _persist();
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !state.isRunning || state.isPaused) return;
      syncWithClock();
    });
  }

  /// Süreye saniye ekler veya çıkarır (+15 sn / -15 sn)
  void adjustTime(int deltaSeconds) {
    if (!state.isRunning) return;

    final nextRemaining = (state.remainingSeconds + deltaSeconds).clamp(0, 600);
    if (nextRemaining <= 0) {
      stopTimer();
      return;
    }

    final nextTotal =
        nextRemaining > state.totalSeconds ? nextRemaining : state.totalSeconds;
    final nextTarget = _now().add(Duration(seconds: nextRemaining));

    state = state.copyWith(
      remainingSeconds: nextRemaining,
      totalSeconds: nextTotal,
      targetEndTime: nextTarget,
    );
    _persist();
  }

  /// Zamanlayıcıyı duraklatır veya devam ettirir
  void togglePause() {
    if (!state.isRunning) return;

    if (state.isPaused) {
      final resumedTarget =
          _now().add(Duration(seconds: state.remainingSeconds));
      state = state.copyWith(
        isPaused: false,
        targetEndTime: resumedTarget,
      );
      _startTicker();
    } else {
      state = state.copyWith(isPaused: true);
    }
    _persist();
  }

  /// Varsayılan dinlenme süresini değiştirir (Örn: 60s, 90s, 120s, 180s)
  void setDefaultDuration(int seconds) {
    if (seconds <= 0) return;
    state = state.copyWith(defaultDurationSeconds: seconds);
    if (state.isRunning) {
      startTimer(durationSeconds: seconds);
    }
  }

  /// Zamanlayıcıyı sıfırlar ve kapatır ("Dinlenmeyi Bitir" butonu)
  void stopTimer() {
    _ticker?.cancel();
    state = RestTimerState(
      isRunning: false,
      isPaused: false,
      totalSeconds: state.defaultDurationSeconds,
      remainingSeconds: 0,
      defaultDurationSeconds: state.defaultDurationSeconds,
    );
    _persist();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

final restTimerProvider =
    StateNotifierProvider<RestTimerNotifier, RestTimerState>((ref) {
  final storage = ref.watch(workoutDraftStorageProvider);
  return RestTimerNotifier(draftStorage: storage);
});
