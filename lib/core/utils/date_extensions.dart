extension DateTimeExtensions on DateTime {
  /// Saat, dakika ve saniyeyi sıfırlayarak sadece gün bazlı DateTime döner.
  DateTime get dateOnly => DateTime(year, month, day);

  /// İki tarihin aynı takvim gününde olup olmadığını kontrol eder.
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
