import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../data/exercise_model.dart';
import '../../data/exercise_repository.dart';

class AddExerciseDialog extends ConsumerStatefulWidget {
  const AddExerciseDialog({super.key});

  @override
  ConsumerState<AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends ConsumerState<AddExerciseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String _selectedCategory = ExerciseCategories.push;
  String _selectedMuscleGroup = MuscleGroups.chest;
  String _selectedEquipment = EquipmentTypes.barbell;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Kas grubu seçildiğinde ilgili ana kategoriyi otomatik önerir (sürtünmesiz deneyim).
  void _onMuscleGroupChanged(String? muscle) {
    if (muscle == null) return;
    setState(() {
      _selectedMuscleGroup = muscle;
      if (muscle == MuscleGroups.chest || muscle == MuscleGroups.shoulders) {
        _selectedCategory = ExerciseCategories.push;
      } else if (muscle == MuscleGroups.back ||
          muscle == MuscleGroups.traps ||
          muscle == MuscleGroups.lowerBack) {
        _selectedCategory = ExerciseCategories.pull;
      } else if (muscle == MuscleGroups.biceps ||
          muscle == MuscleGroups.triceps ||
          muscle == MuscleGroups.forearms) {
        _selectedCategory = ExerciseCategories.arms;
      } else if (muscle == MuscleGroups.quads ||
          muscle == MuscleGroups.hamstrings ||
          muscle == MuscleGroups.glutes ||
          muscle == MuscleGroups.calves) {
        _selectedCategory = ExerciseCategories.legs;
      } else if (muscle == MuscleGroups.abs ||
          muscle == MuscleGroups.obliques) {
        _selectedCategory = ExerciseCategories.core;
      } else if (muscle == MuscleGroups.fullBody) {
        _selectedCategory = ExerciseCategories.fullBody;
      } else if (muscle == MuscleGroups.cardio) {
        _selectedCategory = ExerciseCategories.cardio;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _errorMessage = null;
      _isSubmitting = true;
    });

    try {
      final repo = ref.read(exerciseRepositoryProvider);
      final created = await repo.addCustomExercise(
        name: _nameController.text,
        category: _selectedCategory,
        muscleGroup: _selectedMuscleGroup,
        equipment: _selectedEquipment,
      );
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e
              .toString()
              .replaceAll('Bad state: ', '')
              .replaceAll('Invalid argument(s): ', '');
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isCompact = screenSize.width < 420 || screenSize.height < 520;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: EdgeInsets.all(isCompact ? AppSizes.p12 : AppSizes.p24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 460,
          maxHeight: screenSize.height * 0.9,
        ),
        child: Padding(
          padding: EdgeInsets.all(isCompact ? AppSizes.p16 : AppSizes.p24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSizes.p8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      child: const Icon(
                        Icons.fitness_center_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSizes.p12),
                    const Expanded(
                      child: Text(
                        'Özel Egzersiz Ekle',
                        style: TextStyle(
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
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p16),

                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Egzersiz Adı
                        const Text(
                          'Egzersiz Adı',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p8),
                        TextFormField(
                          key: const Key('custom_exercise_name_input'),
                          controller: _nameController,
                          autofocus: true,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: const InputDecoration(
                            hintText: 'Örn: Zercher Squat, Arnold Press...',
                            prefixIcon: Icon(
                              Icons.edit_note_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Lütfen bir egzersiz adı girin.';
                            }
                            if (value.trim().length < 2) {
                              return 'Egzersiz adı en az 2 karakter olmalıdır.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSizes.p16),

                        // Hedef Kas Grubu Seçimi
                        const Text(
                          'Hedef Kas Grubu',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p8),
                        DropdownButtonFormField<String>(
                          key: const Key('custom_exercise_muscle_dropdown'),
                          isExpanded: true,
                          initialValue: _selectedMuscleGroup,
                          dropdownColor: AppColors.surfaceVariant,
                          items: MuscleGroups.values
                              .map(
                                (muscle) => DropdownMenuItem(
                                  value: muscle,
                                  child: Text(muscle),
                                ),
                              )
                              .toList(),
                          onChanged: _onMuscleGroupChanged,
                        ),
                        const SizedBox(height: AppSizes.p16),

                        // Kategori (İtme / Çekme / Bacak / Merkez)
                        const Text(
                          'Hareket Kategorisi',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p8),
                        DropdownButtonFormField<String>(
                          key: ValueKey('cat_$_selectedCategory'),
                          isExpanded: true,
                          initialValue: _selectedCategory,
                          dropdownColor: AppColors.surfaceVariant,
                          items: ExerciseCategories.values
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedCategory = value);
                            }
                          },
                        ),
                        const SizedBox(height: AppSizes.p16),

                        // Ekipman Seçimi
                        const Text(
                          'Ekipman',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p8),
                        DropdownButtonFormField<String>(
                          key: const Key('custom_exercise_equipment_dropdown'),
                          isExpanded: true,
                          initialValue: _selectedEquipment,
                          dropdownColor: AppColors.surfaceVariant,
                          items: EquipmentTypes.values
                              .map(
                                (eq) => DropdownMenuItem(
                                  value: eq,
                                  child: Text(eq),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedEquipment = value);
                            }
                          },
                        ),

                        if (_errorMessage != null) ...[
                          const SizedBox(height: AppSizes.p12),
                          Container(
                            padding: const EdgeInsets.all(AppSizes.p12),
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusSm),
                              border: Border.all(color: AppColors.danger),
                            ),
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: AppColors.danger,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSizes.p16),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSizes.p12,
                  runSpacing: AppSizes.p8,
                  children: [
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text(
                        'İptal',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    ElevatedButton.icon(
                      key: const Key('save_custom_exercise_button'),
                      onPressed: _isSubmitting ? null : _submit,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        _isSubmitting ? 'Kaydediliyor...' : 'Egzersizi Kaydet',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
