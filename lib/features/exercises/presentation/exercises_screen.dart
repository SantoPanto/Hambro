import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../data/exercise_model.dart';
import '../data/exercise_repository.dart';
import '../providers/exercise_provider.dart';
import 'exercise_detail_screen.dart';
import 'widgets/add_exercise_dialog.dart';

class ExercisesScreen extends ConsumerStatefulWidget {
  /// Antrenman oturumu içerisinden egzersiz seçmek için kullanıldığında tetiklenir.
  final ValueChanged<ExerciseModel>? onExerciseSelected;

  const ExercisesScreen({
    super.key,
    this.onExerciseSelected,
  });

  @override
  ConsumerState<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddExerciseDialog() async {
    final created = await showDialog<ExerciseModel>(
      context: context,
      builder: (_) => const AddExerciseDialog(),
    );

    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${created.name}" egzersiz kütüphanesine eklendi.'),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case ExerciseCategories.push:
        return AppColors.primary;
      case ExerciseCategories.pull:
        return AppColors.accent;
      case ExerciseCategories.legs:
        return AppColors.warning;
      case ExerciseCategories.arms:
        return const Color(0xFFEC4899);
      case ExerciseCategories.core:
        return const Color(0xFFA855F7);
      case ExerciseCategories.fullBody:
        return const Color(0xFF14B8A6);
      case ExerciseCategories.cardio:
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(exerciseFilterProvider);
    final filterNotifier = ref.read(exerciseFilterProvider.notifier);
    final exercisesAsync = ref.watch(filteredExercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Egzersiz Kütüphanesi'),
        actions: [
          // Liste / Izgara (ListView / GridView) Görünüm Değiştirici
          IconButton(
            key: const Key('toggle_view_mode_button'),
            tooltip:
                filterState.isGridView ? 'Liste Görünümü' : 'Izgara Görünümü',
            onPressed: filterNotifier.toggleViewMode,
            icon: Icon(
              filterState.isGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSizes.p8),
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.p16),
            child: ElevatedButton.icon(
              key: const Key('open_add_exercise_dialog_button'),
              onPressed: _openAddExerciseDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Özel Egzersiz'),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Arama ve Filtre Paneli
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p16,
              AppSizes.p8,
              AppSizes.p16,
              AppSizes.p12,
            ),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(
                bottom: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Hızlı Arama Çubuğu
                TextField(
                  key: const Key('exercise_search_input'),
                  controller: _searchController,
                  onChanged: filterNotifier.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Egzersiz ara (Örn: Squat, Bench Press, Row)...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: filterState.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              filterNotifier.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSizes.p12),

                // 2. Ana Kategori Filtreleri (Tümü / İtme / Çekme / Bacak / Merkez)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ExerciseCategories.all,
                      ...ExerciseCategories.values,
                    ].map((category) {
                      final isSelected =
                          filterState.selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSizes.p8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (_) =>
                              filterNotifier.setCategory(category),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSizes.p8),

                // 3. Doğrudan Kas Grubu Filtreleri
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      MuscleGroups.all,
                      ...MuscleGroups.values,
                    ].map((muscle) {
                      final isSelected =
                          filterState.selectedMuscleGroup == muscle;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSizes.p8),
                        child: FilterChip(
                          label: Text(
                            muscle,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (_) =>
                              filterNotifier.setMuscleGroup(muscle),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSizes.p8),

                // 4. Ekipman Filtreleri ve Aktif Filtre Temizleme
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            EquipmentTypes.all,
                            ...EquipmentTypes.values,
                          ].map((equipment) {
                            final isSelected =
                                filterState.selectedEquipment == equipment;
                            return Padding(
                              padding: const EdgeInsets.only(right: AppSizes.p8),
                              child: FilterChip(
                                key: Key('equipment_filter_$equipment'),
                                label: Text(
                                  equipment,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isSelected
                                        ? AppColors.accent
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                selected: isSelected,
                                selectedColor:
                                    AppColors.accent.withValues(alpha: 0.18),
                                onSelected: (_) =>
                                    filterNotifier.setEquipment(equipment),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    if (filterState.hasActiveFilters)
                      TextButton.icon(
                        key: const Key('clear_exercise_filters_button'),
                        onPressed: () {
                          _searchController.clear();
                          filterNotifier.resetFilters();
                        },
                        icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                        label: const Text('Temizle'),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Egzersiz Listesi (ListView veya Responsive GridView)
          Expanded(
            child: exercisesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(
                  'Veritabanı hatası: $err',
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
              data: (exercises) {
                if (exercises.isEmpty) {
                  return _buildEmptyState(filterNotifier);
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(1.0);
                    final isDesktop =
                        constraints.maxWidth >= AppSizes.mobileBreakpoint;
                    final useGrid = (filterState.isGridView || isDesktop) &&
                        constraints.maxWidth >= 700 &&
                        textScale < 1.5;

                    if (useGrid) {
                      final crossAxisCount = constraints.maxWidth >=
                              AppSizes.desktopBreakpoint
                          ? 3
                          : 2;

                      return GridView.builder(
                        padding: const EdgeInsets.all(AppSizes.p16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: AppSizes.p12,
                          crossAxisSpacing: AppSizes.p12,
                          mainAxisExtent: 136 * textScale.clamp(1.0, 1.5),
                        ),
                        itemCount: exercises.length,
                        itemBuilder: (context, index) {
                          return _buildExerciseCard(exercises[index]);
                        },
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSizes.p16),
                      itemCount: exercises.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSizes.p8),
                      itemBuilder: (context, index) {
                        return _buildExerciseCard(exercises[index]);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(ExerciseModel exercise) {
    final categoryColor = _getCategoryColor(exercise.category);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        onTap: widget.onExerciseSelected != null
            ? () => widget.onExerciseSelected!(exercise)
            : () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExerciseDetailScreen(exercise: exercise),
                  ),
                );
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p12,
          ),
          child: Row(
            children: [
              // Sol Kategori İkonu / Renk Şeridi
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Icon(
                  Icons.fitness_center_rounded,
                  color: categoryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSizes.p12),

              // Egzersiz Bilgileri
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            exercise.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (exercise.isCustom) ...[
                          const SizedBox(width: AppSizes.p8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'ÖZEL',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: AppSizes.p8,
                      runSpacing: 4,
                      children: [
                        _buildBadge(
                          text: exercise.muscleGroup,
                          color: AppColors.primary,
                        ),
                        _buildBadge(
                          text: exercise.category,
                          color: categoryColor,
                        ),
                        _buildBadge(
                          text: exercise.equipment,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Özel Egzersiz Silme veya Seçim Aksiyonu
              if (exercise.isCustom && widget.onExerciseSelected == null)
                IconButton(
                  tooltip: 'Özel Egzersizi Sil',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  onPressed: () async {
                    await ref
                        .read(exerciseRepositoryProvider)
                        .deleteCustomExercise(exercise.id);
                  },
                )
              else if (widget.onExerciseSelected != null)
                const Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.primary,
                  size: 22,
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge({required String text, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEmptyState(ExerciseFilterNotifier filterNotifier) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.p16),
            const Text(
              'Aradığınız kriterlere uygun egzersiz bulunamadı.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            const Text(
              'Filtreleri temizleyebilir veya kendi özel egzersizinizi hemen ekleyebilirsiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.p16),
            Wrap(
              spacing: AppSizes.p12,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    filterNotifier.resetFilters();
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Filtreleri Sıfırla'),
                ),
                ElevatedButton.icon(
                  onPressed: _openAddExerciseDialog,
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Özel Egzersiz Ekle'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
