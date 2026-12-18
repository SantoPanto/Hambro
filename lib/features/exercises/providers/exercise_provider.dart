import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/exercise_model.dart';
import '../data/exercise_repository.dart';

/// Egzersiz ekranındaki aktif filtre ve görünüm durumu
class ExerciseFilterState {
  final String selectedCategory;
  final String selectedMuscleGroup;
  final String selectedEquipment;
  final String searchQuery;
  final bool isGridView;

  const ExerciseFilterState({
    this.selectedCategory = ExerciseCategories.all,
    this.selectedMuscleGroup = MuscleGroups.all,
    this.selectedEquipment = EquipmentTypes.all,
    this.searchQuery = '',
    this.isGridView = false,
  });

  bool get hasActiveFilters =>
      selectedCategory != ExerciseCategories.all ||
      selectedMuscleGroup != MuscleGroups.all ||
      selectedEquipment != EquipmentTypes.all ||
      searchQuery.trim().isNotEmpty;

  ExerciseFilterState copyWith({
    String? selectedCategory,
    String? selectedMuscleGroup,
    String? selectedEquipment,
    String? searchQuery,
    bool? isGridView,
  }) {
    return ExerciseFilterState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedMuscleGroup: selectedMuscleGroup ?? this.selectedMuscleGroup,
      selectedEquipment: selectedEquipment ?? this.selectedEquipment,
      searchQuery: searchQuery ?? this.searchQuery,
      isGridView: isGridView ?? this.isGridView,
    );
  }
}

class ExerciseFilterNotifier extends StateNotifier<ExerciseFilterState> {
  ExerciseFilterNotifier() : super(const ExerciseFilterState());

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setMuscleGroup(String muscleGroup) {
    state = state.copyWith(selectedMuscleGroup: muscleGroup);
  }

  void setEquipment(String equipment) {
    state = state.copyWith(selectedEquipment: equipment);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleViewMode() {
    state = state.copyWith(isGridView: !state.isGridView);
  }

  void resetFilters() {
    state = ExerciseFilterState(isGridView: state.isGridView);
  }
}

final exerciseFilterProvider =
    StateNotifierProvider<ExerciseFilterNotifier, ExerciseFilterState>((ref) {
  return ExerciseFilterNotifier();
});

/// Filtresiz tüm egzersizleri Isar'dan canlı (Stream) döner.
/// Şablon oluşturma, şablon başlatma ve analiz ekranlarında kullanılır.
final allExercisesProvider = StreamProvider<List<ExerciseModel>>((ref) {
  final repository = ref.watch(exerciseRepositoryProvider);
  return repository.watchExercises();
});

/// Seçili kategori, kas grubu, ekipman ve arama metnine göre Isar'dan canlı (Stream) egzersiz listesi döner.
final filteredExercisesProvider = StreamProvider<List<ExerciseModel>>((ref) {
  final repository = ref.watch(exerciseRepositoryProvider);
  final filter = ref.watch(exerciseFilterProvider);

  return repository.watchExercises(
    category: filter.selectedCategory,
    muscleGroup: filter.selectedMuscleGroup,
    equipment: filter.selectedEquipment,
    searchQuery: filter.searchQuery,
  );
});
