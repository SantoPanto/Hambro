import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/formulas.dart';
import '../../../exercises/data/exercise_model.dart';
import '../../../exercises/providers/exercise_provider.dart';
import '../../data/routine_model.dart';
import '../../data/routine_repository.dart';

class _EditableRoutineSet {
  String weightText;
  String repsText;
  String rpeText;

  _EditableRoutineSet({
    this.weightText = '',
    this.repsText = '',
    this.rpeText = '',
  });

  RoutineSetTemplate toTemplate() {
    final w = double.tryParse(weightText.trim().replaceAll(',', '.'));
    final r = int.tryParse(repsText.trim());
    final rpeVal = double.tryParse(rpeText.trim().replaceAll(',', '.'));
    return RoutineSetTemplate(
      weight: (w != null && w > 0) ? w : null,
      reps: (r != null && r > 0) ? r : null,
      rpe: (rpeVal != null && rpeVal >= 1 && rpeVal <= 10) ? rpeVal : null,
    );
  }
}

class _EditableRoutineExercise {
  final int exerciseId;
  final String exerciseName;
  String weightUnit; // 'kg' veya 'lbs'
  final List<_EditableRoutineSet> sets;

  _EditableRoutineExercise({
    required this.exerciseId,
    required this.exerciseName,
    this.weightUnit = 'kg',
    required this.sets,
  });

  RoutineExerciseConfig toConfig() {
    return RoutineExerciseConfig(
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      weightUnit: weightUnit,
      sets: sets.map((s) => s.toTemplate()).toList(),
    );
  }
}

class CreateRoutineDialog extends ConsumerStatefulWidget {
  /// Null ise yeni şablon oluşturulur; doluysa mevcut şablon düzenlenir.
  final RoutineModel? existingRoutine;

  const CreateRoutineDialog({
    super.key,
    this.existingRoutine,
  });

  @override
  ConsumerState<CreateRoutineDialog> createState() =>
      _CreateRoutineDialogState();
}

class _CreateRoutineDialogState extends ConsumerState<CreateRoutineDialog> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _exerciseSearchController = TextEditingController();
  final _restMinutesController = TextEditingController();
  final _restSecondsController = TextEditingController();

  final List<_EditableRoutineExercise> _selectedExercises = [];
  String _searchQuery = '';
  String _selectedCategory = ExerciseCategories.all;
  String? _errorMessage;
  bool _isSaving = false;
  int _compactTabIndex = 0; // 0: Egzersiz Seç, 1: Seçilenler

  bool get _isEditing => widget.existingRoutine != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRoutine;
    final initialRest = existing?.effectiveRestDurationSeconds ??
        RoutineModel.defaultRestDurationSeconds;
    _restMinutesController.text = (initialRest ~/ 60).toString();
    _restSecondsController.text = (initialRest % 60).toString().padLeft(2, '0');

    if (existing != null) {
      _nameController.text = existing.name;
      _descController.text = existing.description;
      for (final config in existing.exerciseConfigs) {
        final editableSets = config.sets.isEmpty
            ? [_EditableRoutineSet()]
            : config.sets.map((s) {
                return _EditableRoutineSet(
                  weightText:
                      s.weight != null ? WorkoutFormulas.formatWeight(s.weight!) : '',
                  repsText: s.reps != null ? s.reps.toString() : '',
                  rpeText:
                      s.rpe != null ? WorkoutFormulas.formatWeight(s.rpe!) : '',
                );
              }).toList();

        _selectedExercises.add(
          _EditableRoutineExercise(
            exerciseId: config.exerciseId,
            exerciseName: config.exerciseName,
            weightUnit: config.weightUnit,
            sets: editableSets,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _exerciseSearchController.dispose();
    _restMinutesController.dispose();
    _restSecondsController.dispose();
    super.dispose();
  }

  void _setRestPreset(int totalSeconds) {
    final clamped = totalSeconds.clamp(1, RoutineModel.maxRestDurationSeconds);
    setState(() {
      _restMinutesController.text = (clamped ~/ 60).toString();
      _restSecondsController.text = (clamped % 60).toString().padLeft(2, '0');
      _errorMessage = null;
    });
  }

  int? _parseAndValidateRestSeconds() {
    final mins = int.tryParse(_restMinutesController.text.trim()) ?? 0;
    final secs = int.tryParse(_restSecondsController.text.trim()) ?? 0;
    if (secs >= 60) {
      setState(() {
        _errorMessage = 'Saniye değeri 0 ile 59 arasında olmalıdır.';
      });
      return null;
    }
    final total = (mins * 60) + secs;
    if (total <= 0) {
      setState(() {
        _errorMessage = 'Dinlenme süresi en az 1 saniye olmalıdır.';
      });
      return null;
    }
    if (total > RoutineModel.maxRestDurationSeconds) {
      setState(() {
        _errorMessage =
            'Dinlenme süresi en fazla 10 dakika (10:00) olabilir.';
      });
      return null;
    }
    return total;
  }

  void _toggleExercise(ExerciseModel exercise) {
    setState(() {
      final exists =
          _selectedExercises.any((e) => e.exerciseId == exercise.id);
      if (exists) {
        _selectedExercises.removeWhere((e) => e.exerciseId == exercise.id);
      } else {
        _selectedExercises.add(
          _EditableRoutineExercise(
            exerciseId: exercise.id,
            exerciseName: exercise.name,
            sets: [
              _EditableRoutineSet(),
              _EditableRoutineSet(),
              _EditableRoutineSet(),
            ],
          ),
        );
      }
    });
  }

  void _unselectExercise(int exerciseId) {
    setState(() {
      _selectedExercises.removeWhere((e) => e.exerciseId == exerciseId);
    });
  }

  void _reorderExercises(int oldIndex, int newIndex) {
    setState(() {
      final moved = _selectedExercises.removeAt(oldIndex);
      _selectedExercises.insert(newIndex, moved);
    });
  }

  void _moveExercise(int fromIndex, int toIndex) {
    if (toIndex < 0 || toIndex >= _selectedExercises.length) return;
    setState(() {
      final moved = _selectedExercises.removeAt(fromIndex);
      _selectedExercises.insert(toIndex, moved);
    });
  }

  /// Egzersiz ağırlık birimini (kg <-> lbs) değiştirir ve önceden girili tüm ağırlıkları
  /// otomatik olarak yeni birime dönüştürür.
  void _changeExerciseUnit(int exerciseIndex, String newUnit) {
    final item = _selectedExercises[exerciseIndex];
    if (item.weightUnit == newUnit) return;

    final oldUnit = item.weightUnit;
    setState(() {
      item.weightUnit = newUnit;
      for (final s in item.sets) {
        final raw = double.tryParse(s.weightText.trim().replaceAll(',', '.'));
        if (raw != null && raw > 0) {
          final converted =
              WorkoutFormulas.convertWeight(raw, oldUnit, newUnit);
          s.weightText = WorkoutFormulas.formatWeight(converted);
        }
      }
    });
  }

  void _addSetToSelected(int exerciseIndex) {
    setState(() {
      final currentSets = _selectedExercises[exerciseIndex].sets;
      // Sürtünmesiz deneyim: son setin değerlerini yeni sete kopyala
      final last = currentSets.isNotEmpty ? currentSets.last : null;
      currentSets.add(
        _EditableRoutineSet(
          weightText: last?.weightText ?? '',
          repsText: last?.repsText ?? '',
          rpeText: last?.rpeText ?? '',
        ),
      );
    });
  }

  void _removeSetFromSelected(int exerciseIndex, int setIndex) {
    setState(() {
      final currentSets = _selectedExercises[exerciseIndex].sets;
      if (currentSets.length > 1) {
        currentSets.removeAt(setIndex);
      }
    });
  }

  Future<void> _saveRoutine() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Lütfen şablon adını girin.');
      return;
    }
    if (_selectedExercises.isEmpty) {
      setState(() => _errorMessage = 'Lütfen en az 1 egzersiz seçin.');
      return;
    }
    final restSeconds = _parseAndValidateRestSeconds();
    if (restSeconds == null) return;

    setState(() {
      _errorMessage = null;
      _isSaving = true;
    });

    try {
      final configs = _selectedExercises.map((e) => e.toConfig()).toList();
      final repo = ref.read(routineRepositoryProvider);

      RoutineModel saved;
      if (_isEditing) {
        saved = await repo.updateRoutine(
          id: widget.existingRoutine!.id,
          name: _nameController.text,
          description: _descController.text,
          exerciseConfigs: configs,
          restDurationSeconds: restSeconds,
          createdAt: widget.existingRoutine!.createdAt,
        );
      } else {
        final exerciseModels = _selectedExercises
            .map(
              (e) => ExerciseModel(
                id: e.exerciseId,
                name: e.exerciseName,
                category: '',
                muscleGroup: '',
              ),
            )
            .toList();
        saved = await repo.createRoutine(
          name: _nameController.text,
          description: _descController.text,
          exercises: exerciseModels,
          exerciseConfigs: configs,
          restDurationSeconds: restSeconds,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(allExercisesProvider);
    final screenSize = MediaQuery.sizeOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isCompactViewport =
        screenSize.width < 680 || screenSize.height < 620 || textScale >= 1.4;

    Widget buildNameDescSection() {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 560 && textScale < 1.4;
          final nameField = TextField(
            key: const Key('routine_name_input'),
            controller: _nameController,
            autofocus: !_isEditing,
            decoration: const InputDecoration(
              labelText: 'Şablon Adı',
              hintText: 'Örn: Ağır Bacak Günü, Push, Üst Vücut...',
              prefixIcon: Icon(
                Icons.bookmark_border_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          );
          final descField = TextField(
            key: const Key('routine_description_input'),
            controller: _descController,
            decoration: const InputDecoration(
              labelText: 'Kısa Açıklama (İsteğe Bağlı)',
              hintText: 'Örn: Göğüs, Omuz ve Triceps hipertrofi...',
              prefixIcon: Icon(
                Icons.notes_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(flex: 5, child: nameField),
                const SizedBox(width: AppSizes.p12),
                Expanded(flex: 6, child: descField),
              ],
            );
          }
          return Column(
            children: [
              nameField,
              const SizedBox(height: AppSizes.p8),
              descField,
            ],
          );
        },
      );
    }

    Widget buildRestDurationSection() {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p12,
          vertical: AppSizes.p8,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: AppColors.border),
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSizes.p12,
          runSpacing: AppSizes.p8,
          children: [
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Dinlenme Süresi (Maks. 10 dk):',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                SizedBox(
                  width: 50,
                  height: 36,
                  child: TextField(
                    key: const Key('routine_rest_minutes_input'),
                    controller: _restMinutesController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'dk',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                    ),
                  ),
                ),
                const Text(
                  'dk :',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(
                  width: 50,
                  height: 36,
                  child: TextField(
                    key: const Key('routine_rest_seconds_input'),
                    controller: _restSecondsController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'sn',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                    ),
                  ),
                ),
                const Text(
                  'sn',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final preset in const [
                  (60, '1 dk'),
                  (90, '1:30'),
                  (120, '2 dk'),
                  (180, '3 dk'),
                ])
                  ActionChip(
                    label: Text(
                      preset.$2,
                      style: const TextStyle(fontSize: 11),
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _setRestPreset(preset.$1),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.all(isCompactViewport ? AppSizes.p8 : AppSizes.p16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 980,
          maxHeight: screenSize.height * 0.92,
        ),
        child: Padding(
          padding: EdgeInsets.all(isCompactViewport ? AppSizes.p12 : AppSizes.p20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Diyalog Başlığı
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSizes.p8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: Icon(
                      _isEditing
                          ? Icons.edit_note_rounded
                          : Icons.playlist_add_check_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Text(
                      _isEditing
                          ? 'Antrenman Şablonunu Düzenle'
                          : 'Yeni Antrenman Şablonu (Routine)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p12),

              if (isCompactViewport) ...[
                // Dar / kısa / büyük metinli ekranlar: kaydırılabilir tek akış + sekme geçişi
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildNameDescSection(),
                        const SizedBox(height: AppSizes.p12),
                        buildRestDurationSection(),
                        const SizedBox(height: AppSizes.p12),
                        Wrap(
                          spacing: AppSizes.p8,
                          runSpacing: AppSizes.p8,
                          children: [
                            ChoiceChip(
                              key: const Key('routine_compact_tab_picker'),
                              label: const Text('Egzersiz Seç'),
                              selected: _compactTabIndex == 0,
                              onSelected: (_) =>
                                  setState(() => _compactTabIndex = 0),
                            ),
                            ChoiceChip(
                              key: const Key('routine_compact_tab_selected'),
                              label: Text(
                                'Seçilenler (${_selectedExercises.length})',
                              ),
                              selected: _compactTabIndex == 1,
                              onSelected: (_) =>
                                  setState(() => _compactTabIndex = 1),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.p12),
                        SizedBox(
                          height: 280,
                          child: _compactTabIndex == 0
                              ? _buildExercisePickerPane(exercisesAsync)
                              : _buildSelectedExercisesPane(),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                buildNameDescSection(),
                const SizedBox(height: AppSizes.p12),
                buildRestDurationSection(),
                const SizedBox(height: AppSizes.p12),

                // Ana İçerik: Sol (Egzersiz Kütüphanesi & Arama) + Sağ (Seçilen İdmanlar & Set/Ağırlık/Tekrar/RPE)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildExercisePickerPane(exercisesAsync),
                      ),
                      const SizedBox(width: AppSizes.p16),
                      Expanded(
                        flex: 6,
                        child: _buildSelectedExercisesPane(),
                      ),
                    ],
                  ),
                ),
              ],

              if (_errorMessage != null) ...[
                const SizedBox(height: AppSizes.p8),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 12,
                  ),
                ),
              ],

              const SizedBox(height: AppSizes.p12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSizes.p12,
                runSpacing: AppSizes.p8,
                children: [
                  TextButton(
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(),
                    child: const Text(
                      'İptal',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  ElevatedButton.icon(
                    key: const Key('save_routine_button'),
                    onPressed: _isSaving ? null : _saveRoutine,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(
                      _isEditing ? 'Değişiklikleri Kaydet' : 'Şablonu Kaydet',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// SOL PANEL: Egzersiz Arama, Kategori Filtresi ve Seçim Listesi
  Widget _buildExercisePickerPane(AsyncValue<List<ExerciseModel>> exercisesAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Egzersiz Seç',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSizes.p8),

        // Arama Çubuğu
        TextField(
          key: const Key('routine_exercise_search_input'),
          controller: _exerciseSearchController,
          onChanged: (value) {
            setState(() => _searchQuery = value.trim().toLowerCase());
          },
          decoration: InputDecoration(
            hintText: 'Egzersiz, kas grubu veya ekipman ara...',
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 16),
                    onPressed: () {
                      _exerciseSearchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: AppSizes.p8),

        // Hızlı Kategori Filtreleri
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ExerciseCategories.all,
              ...ExerciseCategories.values,
            ].map((category) {
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(
                    category,
                    style: const TextStyle(fontSize: 11),
                  ),
                  selected: isSelected,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSizes.p8),

        // Egzersiz Listesi
        Expanded(
          child: Material(
            color: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: exercisesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Hata: $err')),
              data: (exercises) {
                final filtered = exercises.where((ex) {
                  final matchesCategory =
                      _selectedCategory == ExerciseCategories.all ||
                          ex.category == _selectedCategory;
                  if (!matchesCategory) return false;

                  if (_searchQuery.isEmpty) return true;
                  return ex.name.toLowerCase().contains(_searchQuery) ||
                      ex.muscleGroup.toLowerCase().contains(_searchQuery) ||
                      ex.category.toLowerCase().contains(_searchQuery) ||
                      ex.equipment.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSizes.p16),
                      child: Text(
                        'Aramanızla eşleşen egzersiz bulunamadı.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const Divider(color: AppColors.border, height: 1),
                  itemBuilder: (context, index) {
                    final ex = filtered[index];
                    final selectedOrder = _selectedExercises.indexWhere(
                      (e) => e.exerciseId == ex.id,
                    );
                    final isSelected = selectedOrder != -1;

                    return CheckboxListTile(
                      key: Key('routine_select_ex_${ex.id}'),
                      value: isSelected,
                      activeColor: AppColors.primary,
                      checkColor: Colors.black,
                      dense: true,
                      onChanged: (_) => _toggleExercise(ex),
                      title: Text(
                        ex.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${ex.muscleGroup} • ${ex.equipment}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// SAĞ PANEL: Seçilen İdmanlar (Kolayca Unselect + Ağırlık / Tekrar / RPE Varsayılan Değerleri)
  Widget _buildSelectedExercisesPane() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Seçilen İdmanlar (${_selectedExercises.length}) • Varsayılan Değerler',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            if (_selectedExercises.isNotEmpty) ...[
              const SizedBox(width: AppSizes.p8),
              TextButton(
                onPressed: () => setState(() => _selectedExercises.clear()),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Tümünü Kaldır',
                  style: TextStyle(fontSize: 12, color: AppColors.danger),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSizes.p8),
        Expanded(
          child: Container(
            key: const Key('selected_routine_exercises_pane'),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              border: Border.all(color: AppColors.border),
            ),
            child: _selectedExercises.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSizes.p20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.playlist_add_rounded,
                            size: 36,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: AppSizes.p8),
                          Text(
                            'Soldan egzersiz seçtiğinizde burada listelenir.\nBuradan kolayca kaldırabilir ve başlangıç Ağırlık / Tekrar / RPE değerlerini girebilirsiniz.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.all(AppSizes.p12),
                    buildDefaultDragHandles: false,
                    itemCount: _selectedExercises.length,
                    onReorderItem: _reorderExercises,
                    itemBuilder: (context, exIdx) {
                      final item = _selectedExercises[exIdx];
                      return Padding(
                        key: ValueKey('reorder_routine_ex_${item.exerciseId}'),
                        padding: const EdgeInsets.only(bottom: AppSizes.p12),
                        child: _buildSelectedExerciseConfigCard(item, exIdx),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedExerciseConfigCard(
    _EditableRoutineExercise item,
    int exIdx,
  ) {
    return Container(
      key: Key('selected_routine_card_${item.exerciseId}'),
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Başlık: Sürükle Tutamacı + Sıra + Ad + Birim (kg/lbs) + Yukarı/Aşağı + Unselect
          Row(
            children: [
              ReorderableDragStartListener(
                index: exIdx,
                child: const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.primary,
                child: Text(
                  '${exIdx + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Expanded(
                child: Text(
                  item.exerciseName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // kg / lbs Birim Seçici (Otomatik dönüşüm destekli)
              _WeightUnitToggle(
                key: Key('routine_unit_toggle_${item.exerciseId}'),
                selectedUnit: item.weightUnit,
                onChanged: (unit) => _changeExerciseUnit(exIdx, unit),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: Key('move_up_routine_ex_${item.exerciseId}'),
                tooltip: 'Yukarı Taşı',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed:
                    exIdx > 0 ? () => _moveExercise(exIdx, exIdx - 1) : null,
                icon: const Icon(Icons.arrow_upward_rounded, size: 16),
              ),
              IconButton(
                key: Key('move_down_routine_ex_${item.exerciseId}'),
                tooltip: 'Aşağı Taşı',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: exIdx < _selectedExercises.length - 1
                    ? () => _moveExercise(exIdx, exIdx + 1)
                    : null,
                icon: const Icon(Icons.arrow_downward_rounded, size: 16),
              ),
              IconButton(
                key: Key('unselect_routine_ex_${item.exerciseId}'),
                tooltip: 'Şablondan Kaldır',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: () => _unselectExercise(item.exerciseId),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p8),

          // Sütun Başlıkları (Set | Ağırlık (KG/LBS) | Tekrar | RPE)
          Row(
            children: [
              const SizedBox(
                width: 36,
                child: Text(
                  'SET',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'AĞIRLIK (${item.weightUnit.toUpperCase()})',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'TEKRAR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'RPE (1-10)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 30),
            ],
          ),
          const SizedBox(height: 6),

          // Set Değer Satırları
          ...List.generate(item.sets.length, (setIdx) {
            final setObj = item.sets[setIdx];
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${setIdx + 1}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactTemplateField(
                      key: Key('routine_weight_${item.exerciseId}_$setIdx'),
                      initialValue: setObj.weightText,
                      hintText: item.weightUnit,
                      isDecimal: true,
                      onChanged: (v) => setObj.weightText = v,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactTemplateField(
                      key: Key('routine_reps_${item.exerciseId}_$setIdx'),
                      initialValue: setObj.repsText,
                      hintText: 'tekrar',
                      isDecimal: false,
                      onChanged: (v) => setObj.repsText = v,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactTemplateField(
                      key: Key('routine_rpe_${item.exerciseId}_$setIdx'),
                      initialValue: setObj.rpeText,
                      hintText: 'RPE',
                      isDecimal: true,
                      onChanged: (v) => setObj.rpeText = v,
                    ),
                  ),
                  SizedBox(
                    width: 30,
                    child: item.sets.length > 1
                        ? IconButton(
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Seti Sil',
                            onPressed: () =>
                                _removeSetFromSelected(exIdx, setIdx),
                            icon: const Icon(
                              Icons.remove_circle_outline_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            );
          }),

          // Set Ekle Butonu
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _addSetToSelected(exIdx),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const Text(
                'Set Ekle',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightUnitToggle extends StatelessWidget {
  final String selectedUnit;
  final ValueChanged<String> onChanged;

  const _WeightUnitToggle({
    super.key,
    required this.selectedUnit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['kg', 'lbs'].map((unit) {
          final isSelected = selectedUnit == unit;
          return InkWell(
            key: Key('${key != null ? (key as ValueKey).value : 'unit'}_$unit'),
            onTap: () => onChanged(unit),
            borderRadius: BorderRadius.circular(5),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                unit.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CompactTemplateField extends StatefulWidget {
  final String initialValue;
  final String hintText;
  final bool isDecimal;
  final ValueChanged<String> onChanged;

  const _CompactTemplateField({
    super.key,
    required this.initialValue,
    required this.hintText,
    required this.isDecimal,
    required this.onChanged,
  });

  @override
  State<_CompactTemplateField> createState() => _CompactTemplateFieldState();
}

class _CompactTemplateFieldState extends State<_CompactTemplateField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant _CompactTemplateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.initialValue,
        selection: TextSelection.collapsed(offset: widget.initialValue.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(
          decimal: widget.isDecimal,
        ),
        inputFormatters: [
          if (widget.isDecimal)
            FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d{0,2}'))
          else
            FilteringTextInputFormatter.digitsOnly,
        ],
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(
            fontSize: 11,
            color: AppColors.textPlaceholder,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 6,
          ),
        ),
      ),
    );
  }
}
