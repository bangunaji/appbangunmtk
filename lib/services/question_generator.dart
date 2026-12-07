import 'dart:math';

import '../models/math_question.dart';
import '../models/practice_settings.dart';

/// Generates randomized arithmetic questions matching [PracticeSettings].
class QuestionGenerator {
  QuestionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;
  MathQuestion? _lastQuestion;

  static const _satuanPercents = [20, 25, 50, 75];
  static const _puluhanPercents = [
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    60,
    70,
    75,
    80,
    90,
  ];
  static const _niceLargePercents = [
    5,
    10,
    12,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    60,
    75,
    80,
    90,
  ];

  MathQuestion next(PracticeSettings settings) {
    assert(settings.operations.isNotEmpty);
    final ops = settings.operations.toList(growable: false);

    // Retry up to a few times so consecutive questions don't repeat identically.
    late MathQuestion candidate;
    for (var attempt = 0; attempt < 6; attempt++) {
      final operation = ops[_random.nextInt(ops.length)];
      candidate = _buildQuestion(settings, operation);
      if (candidate != _lastQuestion) break;
    }

    _lastQuestion = candidate;
    return candidate;
  }

  MathQuestion _buildQuestion(
    PracticeSettings settings,
    MathOperation operation,
  ) {
    var scaleA = settings.firstScale ?? _pickRandomScale();
    var scaleB = settings.secondScale ?? _pickRandomScale();

    if (settings.shuffleOperandOrder &&
        settings.firstScale != settings.secondScale &&
        _random.nextBool()) {
      final temp = scaleA;
      scaleA = scaleB;
      scaleB = temp;
    }

    if (operation == MathOperation.division) {
      return _buildDivisionQuestion(scaleA, scaleB);
    }

    if (operation == MathOperation.percentage) {
      return _buildPercentageQuestion(scaleB);
    }

    var left = scaleA.generateRandom(_random);
    var right = scaleB.generateRandom(_random);

    // Keep subtraction non-negative by default for smoother mental math flow.
    if (operation == MathOperation.subtraction &&
        !settings.allowNegativeSubtraction &&
        left < right) {
      final tempVal = left;
      left = right;
      right = tempVal;

      final tempScale = scaleA;
      scaleA = scaleB;
      scaleB = tempScale;
    }

    return MathQuestion(
      left: left,
      right: right,
      operation: operation,
      leftScale: scaleA,
      rightScale: scaleB,
    );
  }

  MathQuestion _buildDivisionQuestion(
    DigitScale rawScaleA,
    DigitScale rawScaleB,
  ) {
    // Ensure dividend scale is at least as large as divisor scale.
    var scaleDividend = rawScaleA;
    var scaleDivisor = rawScaleB;
    if (scaleDividend.minValue < scaleDivisor.minValue) {
      scaleDividend = rawScaleB;
      scaleDivisor = rawScaleA;
    }

    final minDivisor = max(2, scaleDivisor.minValue);
    final maxDivisor = scaleDividend == scaleDivisor
        ? max(minDivisor, scaleDividend.maxValue ~/ 2)
        : scaleDivisor.maxValue;

    final divisor = minDivisor + _random.nextInt(maxDivisor - minDivisor + 1);
    final minQuotientRaw = (scaleDividend.minValue + divisor - 1) ~/ divisor;
    final maxQuotient = max(minQuotientRaw, scaleDividend.maxValue ~/ divisor);
    final minQuotient =
        (minQuotientRaw == 1 && maxQuotient >= 2) ? 2 : minQuotientRaw;

    final quotient =
        minQuotient + _random.nextInt(maxQuotient - minQuotient + 1);
    final dividend = divisor * quotient;

    return MathQuestion(
      left: dividend,
      right: divisor,
      operation: MathOperation.division,
      leftScale: scaleDividend,
      rightScale: scaleDivisor,
    );
  }

  MathQuestion _buildPercentageQuestion(DigitScale baseScale) {
    final int percent;
    switch (baseScale) {
      case DigitScale.satuan:
        percent = _satuanPercents[_random.nextInt(_satuanPercents.length)];
      case DigitScale.puluhan:
        percent = _puluhanPercents[_random.nextInt(_puluhanPercents.length)];
      case DigitScale.ratusan:
      case DigitScale.ribuan:
        // Bias toward practical mental-math percentages, with occasional general %.
        if (_random.nextInt(4) != 0) {
          percent =
              _niceLargePercents[_random.nextInt(_niceLargePercents.length)];
        } else {
          percent = 1 + _random.nextInt(99);
        }
    }

    final step = 100 ~/ _gcd(percent, 100);
    final minK = (baseScale.minValue + step - 1) ~/ step;
    final maxK = baseScale.maxValue ~/ step;
    final k = minK + _random.nextInt(maxK - minK + 1);
    final base = k * step;

    return MathQuestion(
      left: percent,
      right: base,
      operation: MathOperation.percentage,
      leftScale:
          percent < 10 ? DigitScale.satuan : DigitScale.puluhan,
      rightScale: baseScale,
    );
  }

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a;
  }

  DigitScale _pickRandomScale() {
    const scales = DigitScale.values;
    return scales[_random.nextInt(scales.length)];
  }
}
