class WorkoutFormulas {
  WorkoutFormulas._();

  static const double kgToLbsFactor = 2.2046226218;

  /// Kilogram değerini Pound (lbs) birimine dönüştürür.
  static double kgToLbs(double kg) => kg * kgToLbsFactor;

  /// Pound (lbs) değerini Kilogram (kg) birimine dönüştürür.
  static double lbsToKg(double lbs) => lbs / kgToLbsFactor;

  /// Verilen ağırlığı [fromUnit] biriminden [toUnit] birimine ('kg' <-> 'lbs') dönüştürür.
  static double convertWeight(double value, String fromUnit, String toUnit) {
    if (fromUnit == toUnit || value <= 0) return value;
    if (fromUnit == 'kg' && toUnit == 'lbs') {
      return kgToLbs(value);
    }
    if (fromUnit == 'lbs' && toUnit == 'kg') {
      return lbsToKg(value);
    }
    return value;
  }

  /// Herhangi bir birimdeki ağırlığı standart kilogram (kg) cinsine çevirir.
  static double toKg(double value, String unit) {
    if (value <= 0) return 0.0;
    return unit == 'lbs' ? lbsToKg(value) : value;
  }

  /// Tek bir setin hacmini (Volume = Ağırlık x Tekrar) hesaplar.
  static double calculateSetVolume(double weight, int reps) {
    if (weight <= 0 || reps <= 0) return 0.0;
    return weight * reps;
  }

  /// Epley Formülü ile tahmini 1RM (One Rep Max) hesaplar:
  /// 1RM = Ağırlık * (1 + Tekrar / 30)
  static double calculateEpley1RM(double weight, int reps) {
    if (weight <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weight;
    return weight * (1 + reps / 30.0);
  }

  /// Brzycki Formülü ile tahmini 1RM hesaplar:
  /// 1RM = Ağırlık * (36 / (37 - Tekrar))
  static double calculateBrzycki1RM(double weight, int reps) {
    if (weight <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weight;
    final denominator = 37 - reps.clamp(1, 36);
    return weight * (36.0 / denominator);
  }

  /// Ağırlık değerini gereksiz ondalık sıfırlar olmadan metne dönüştürür (Örn: 80.0 -> "80", 82.5 -> "82.5")
  static String formatWeight(double weight) {
    final rounded = double.parse(weight.toStringAsFixed(1));
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toStringAsFixed(1);
  }
}
