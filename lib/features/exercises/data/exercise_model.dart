import 'package:isar/isar.dart';

part 'exercise_model.g.dart';

/// Egzersiz Ana Kategorileri (Hareket Paternleri & Antrenman Türleri)
class ExerciseCategories {
  ExerciseCategories._();

  static const String all = 'Tümü';
  static const String push = 'İtme (Push)';
  static const String pull = 'Çekme (Pull)';
  static const String legs = 'Bacak (Legs)';
  static const String arms = 'Kol (Arms)';
  static const String core = 'Merkez (Core)';
  static const String fullBody = 'Tüm Vücut (Full Body)';
  static const String cardio = 'Kardiyo & Kondisyon';

  static const List<String> values = [
    push,
    pull,
    legs,
    arms,
    core,
    fullBody,
    cardio,
  ];
}

/// Hedef Kas Grupları
class MuscleGroups {
  MuscleGroups._();

  static const String all = 'Tüm Kaslar';
  static const String chest = 'Göğüs';
  static const String back = 'Sırt';
  static const String traps = 'Trapez';
  static const String lowerBack = 'Bel / Alt Sırt';
  static const String shoulders = 'Omuz';
  static const String biceps = 'Biceps';
  static const String triceps = 'Triceps';
  static const String forearms = 'Ön Kol (Forearms)';
  static const String quads = 'Ön Bacak (Quads)';
  static const String hamstrings = 'Arka Bacak (Hamstrings)';
  static const String glutes = 'Kalça (Glutes)';
  static const String calves = 'Baldır (Calves)';
  static const String abs = 'Karın (Abs)';
  static const String obliques = 'Yan Karın (Obliques)';
  static const String fullBody = 'Tüm Vücut';
  static const String cardio = 'Kardiyo';

  static const List<String> values = [
    chest,
    back,
    traps,
    lowerBack,
    shoulders,
    biceps,
    triceps,
    forearms,
    quads,
    hamstrings,
    glutes,
    calves,
    abs,
    obliques,
    fullBody,
    cardio,
  ];
}

/// Ekipman Tipleri
class EquipmentTypes {
  EquipmentTypes._();

  static const String all = 'Tüm Ekipmanlar';
  static const String barbell = 'Barbell (Halter)';
  static const String dumbbell = 'Dumbbell (Dambıl)';
  static const String machine = 'Makine';
  static const String cable = 'Kablo (Cable)';
  static const String bodyweight = 'Vücut Ağırlığı';
  static const String kettlebell = 'Kettlebell';
  static const String smithMachine = 'Smith Machine';
  static const String cardioMachine = 'Kardiyo Makinesi';

  static const List<String> values = [
    barbell,
    dumbbell,
    machine,
    cable,
    bodyweight,
    kettlebell,
    smithMachine,
    cardioMachine,
  ];
}

@collection
class ExerciseModel {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value, caseSensitive: false)
  late String name;

  @Index()
  late String category;

  @Index()
  late String muscleGroup;

  late String equipment;

  bool isCustom;

  DateTime createdAt;

  ExerciseModel({
    this.id = Isar.autoIncrement,
    required this.name,
    required this.category,
    required this.muscleGroup,
    this.equipment = EquipmentTypes.barbell,
    this.isCustom = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
