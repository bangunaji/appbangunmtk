import 'dart:math';

/// Supported arithmetic operations for brain training.
enum MathOperation {
  addition,
  subtraction,
  multiplication,
  division,
  percentage;

  String get symbol {
    switch (this) {
      case MathOperation.addition:
        return '+';
      case MathOperation.subtraction:
        return '−';
      case MathOperation.multiplication:
        return '×';
      case MathOperation.division:
        return '÷';
      case MathOperation.percentage:
        return '%';
    }
  }

  String get label {
    switch (this) {
      case MathOperation.addition:
        return 'Penjumlahan';
      case MathOperation.subtraction:
        return 'Pengurangan';
      case MathOperation.multiplication:
        return 'Perkalian';
      case MathOperation.division:
        return 'Pembagian';
      case MathOperation.percentage:
        return 'Persenan';
    }
  }
}

/// Digit magnitude tiers for operands.
enum DigitScale {
  satuan,
  puluhan,
  ratusan,
  ribuan;

  String get label {
    switch (this) {
      case DigitScale.satuan:
        return 'Satuan';
      case DigitScale.puluhan:
        return 'Puluhan';
      case DigitScale.ratusan:
        return 'Ratusan';
      case DigitScale.ribuan:
        return 'Ribuan';
    }
  }

  String get rangeHint {
    switch (this) {
      case DigitScale.satuan:
        return '1–9';
      case DigitScale.puluhan:
        return '10–99';
      case DigitScale.ratusan:
        return '100–999';
      case DigitScale.ribuan:
        return '1.000–9.999';
    }
  }

  int get minValue {
    switch (this) {
      case DigitScale.satuan:
        return 1;
      case DigitScale.puluhan:
        return 10;
      case DigitScale.ratusan:
        return 100;
      case DigitScale.ribuan:
        return 1000;
    }
  }

  int get maxValue {
    switch (this) {
      case DigitScale.satuan:
        return 9;
      case DigitScale.puluhan:
        return 99;
      case DigitScale.ratusan:
        return 999;
      case DigitScale.ribuan:
        return 9999;
    }
  }

  /// Generates a random integer within this scale's inclusive bounds.
  int generateRandom(Random random) {
    return minValue + random.nextInt(maxValue - minValue + 1);
  }
}

/// Preset options for quick configuration on the home screen.
enum ScalePreset {
  satuan,
  puluhan,
  ratusan,
  ribuan,
  campurSemua,
  kustom,
}

/// Immutable practice configuration chosen by the user.
class PracticeSettings {
  const PracticeSettings({
    this.operations = const {MathOperation.addition},
    this.firstScale = DigitScale.puluhan,
    this.secondScale = DigitScale.puluhan,
    this.shuffleOperandOrder = true,
    this.allowNegativeSubtraction = false,
    this.timerMinutes = 1,
  }) : assert(timerMinutes >= 1 && timerMinutes <= 10);

  /// Selected operations (at least one must remain active).
  final Set<MathOperation> operations;

  /// Scale for first operand; `null` means pick randomly from all scales.
  final DigitScale? firstScale;

  /// Scale for second operand; `null` means pick randomly from all scales.
  final DigitScale? secondScale;

  /// When mixing two different scales (e.g. Satuan & Ratusan), randomly swap
  /// left and right order so the user practices both directions.
  final bool shuffleOperandOrder;

  /// Whether subtraction questions can result in negative integers.
  final bool allowNegativeSubtraction;

  /// Countdown duration per question in minutes (1..10).
  final int timerMinutes;

  Duration get questionDuration => Duration(minutes: timerMinutes);

  ScalePreset get activePreset {
    if (firstScale == null && secondScale == null) {
      return ScalePreset.campurSemua;
    }
    if (firstScale != null && firstScale == secondScale) {
      switch (firstScale!) {
        case DigitScale.satuan:
          return ScalePreset.satuan;
        case DigitScale.puluhan:
          return ScalePreset.puluhan;
        case DigitScale.ratusan:
          return ScalePreset.ratusan;
        case DigitScale.ribuan:
          return ScalePreset.ribuan;
      }
    }
    return ScalePreset.kustom;
  }

  String get scaleSummaryLabel {
    if (firstScale == null && secondScale == null) {
      return 'Campur Semua Skala';
    }
    if (firstScale != null && firstScale == secondScale) {
      return '${firstScale!.label} (${firstScale!.rangeHint})';
    }
    final firstLabel = firstScale?.label ?? 'Acak';
    final secondLabel = secondScale?.label ?? 'Acak';
    return '$firstLabel & $secondLabel';
  }

  PracticeSettings copyWith({
    Set<MathOperation>? operations,
    DigitScale? Function()? firstScale,
    DigitScale? Function()? secondScale,
    bool? shuffleOperandOrder,
    bool? allowNegativeSubtraction,
    int? timerMinutes,
  }) {
    return PracticeSettings(
      operations: operations ?? this.operations,
      firstScale: firstScale != null ? firstScale() : this.firstScale,
      secondScale: secondScale != null ? secondScale() : this.secondScale,
      shuffleOperandOrder: shuffleOperandOrder ?? this.shuffleOperandOrder,
      allowNegativeSubtraction:
          allowNegativeSubtraction ?? this.allowNegativeSubtraction,
      timerMinutes: (timerMinutes ?? this.timerMinutes).clamp(1, 10),
    );
  }
}
