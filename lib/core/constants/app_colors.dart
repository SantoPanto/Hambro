import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Spor salonu kullanımına uygun yüksek kontrastlı koyu tema renkleri
  static const Color background = Color(0xFF0F1115);
  static const Color surface = Color(0xFF181B22);
  static const Color surfaceVariant = Color(0xFF222731);
  static const Color border = Color(0xFF2D3340);

  // Vurgu renkleri (Enerjik neon yeşil / kehribar / mavi)
  static const Color primary = Color(0xFF10B981); // Emerald Green
  static const Color primaryDark = Color(0xFF059669);
  static const Color accent = Color(0xFF3B82F6); // Electric Blue
  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color danger = Color(0xFFEF4444); // Red

  // Metin renkleri (WCAG AA >= 4.5:1 kontrast doğrulamalı)
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFFA6B0BE);
  // #A6B0BE üzerinde #222731 arka plan kontrast oranı ≈ 6.1:1 (>= 4.5:1)
  static const Color textPlaceholder = Color(0xFF9CA6B5);
}
