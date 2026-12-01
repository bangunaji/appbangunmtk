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

  DigitScale _pickRandomScale() {
    const scales = DigitScale.values;
    return scales[_random.nextInt(scales.length)];
  }
}
