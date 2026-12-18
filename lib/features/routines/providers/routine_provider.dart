import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/routine_model.dart';
import '../data/routine_repository.dart';

/// Kayıtlı antrenman şablonlarını (Routines) canlı olarak dinleyen StreamProvider
final routinesStreamProvider = StreamProvider<List<RoutineModel>>((ref) {
  final repo = ref.watch(routineRepositoryProvider);
  return repo.watchRoutines();
});
