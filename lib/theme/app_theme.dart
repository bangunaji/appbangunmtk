import 'package:flutter/material.dart';

/// Semantic color tokens beyond standard ColorScheme.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.cardBorder,
    required this.mutedText,
    required this.keypadSurface,
    required this.keypadKey,
  });

  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color cardBorder;
  final Color mutedText;
  final Color keypadSurface;
  final Color keypadKey;

  static const light = AppColors(
    success: Color(0xFF10B981),
    successSoft: Color(0xFFD1FAE5),
    danger: Color(0xFFEF4444),
    dangerSoft: Color(0xFFFEE2E2),
    warning: Color(0xFFF59E0B),
    cardBorder: Color(0xFFE2E8F0),
    mutedText: Color(0xFF64748B),
    keypadSurface: Color(0xFFF1F5F9),
    keypadKey: Color(0xFFFFFFFF),
  );

  static const dark = AppColors(
    success: Color(0xFF34D399),
    successSoft: Color(0xFF064E3B),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF7F1D1D),
    warning: Color(0xFFFBBF24),
    cardBorder: Color(0xFF1E293B),
    mutedText: Color(0xFF94A3B8),
    keypadSurface: Color(0xFF0B1120),
    keypadKey: Color(0xFF1E293B),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? successSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? cardBorder,
    Color? mutedText,
    Color? keypadSurface,
    Color? keypadKey,
  }) {
    return AppColors(
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warning: warning ?? this.warning,
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
      keypadSurface: keypadSurface ?? this.keypadSurface,
      keypadKey: keypadKey ?? this.keypadKey,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      keypadSurface: Color.lerp(keypadSurface, other.keypadSurface, t)!,
      keypadKey: Color.lerp(keypadKey, other.keypadKey, t)!,
    );
  }
}

class AppTheme {
  static const primaryIndigo = Color(0xFF4F46E5);
  static const secondaryViolet = Color(0xFF6366F1);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primaryIndigo,
      brightness: Brightness.light,
      primary: primaryIndigo,
      secondary: secondaryViolet,
      surface: const Color(0xFFFFFFFF),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      extensions: const [AppColors.light],
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: secondaryViolet,
      brightness: Brightness.dark,
      primary: const Color(0xFF818CF8),
      secondary: secondaryViolet,
      surface: const Color(0xFF131C31),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      extensions: const [AppColors.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
    );
  }
}

extension ThemeColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
