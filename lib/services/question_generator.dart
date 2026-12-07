import 'dart:math';

import '../models/math_question.dart';
import '../models/practice_settings.dart';

/// Generates randomized arithmetic questions matching [PracticeSettings].
class QuestionGenerator {
  QuestionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;
  MathQuestion? _lastQuestion;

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
      return _buildPercentageQuestion(settings.firstScale, scaleB);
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
    // Keep dividend scale at least as large as divisor scale so quotients stay >= 0.1.
    var scaleDividend = rawScaleA;
    var scaleDivisor = rawScaleB;
    if (scaleDividend.minValue < scaleDivisor.minValue) {
      scaleDividend = rawScaleB;
      scaleDivisor = rawScaleA;
    }

    final dividend = scaleDividend.generateRandom(_random);
    final minDivisor = max(2, scaleDivisor.minValue);
    final divisor =
        minDivisor + _random.nextInt(scaleDivisor.maxValue - minDivisor + 1);

    return MathQuestion(
      left: dividend,
      right: divisor,
      operation: MathOperation.division,
      leftScale: scaleDividend,
      rightScale: scaleDivisor,
    );
  }

  MathQuestion _buildPercentageQuestion(
    DigitScale? firstScaleSetting,
    DigitScale baseScale,
  ) {
    final int percent;
    if (firstScaleSetting == DigitScale.satuan) {
      percent = 1 + _random.nextInt(9);
    } else if (firstScaleSetting == null) {
      percent = 1 + _random.nextInt(99);
    } else {
      percent = 10 + _random.nextInt(90);
    }

    final base = baseScale.generateRandom(_random);

    return MathQuestion(
      left: percent,
      right: base,
      operation: MathOperation.percentage,
      leftScale: percent < 10 ? DigitScale.satuan : DigitScale.puluhan,
      rightScale: baseScale,
    );
  }

  DigitScale _pickRandomScale() {
    const scales = DigitScale.values;
    return scales[_random.nextInt(scales.length)];
  }
}
