import 'practice_settings.dart';

/// Formats a numeric answer cleanly in Indonesian notation (comma decimal, no
/// trailing zeros when whole).
String formatMathNumber(double value) {
  final scaled = (value * 100).round();
  if (scaled == 0) return '0';

  final isNegative = scaled < 0;
  final absScaled = scaled.abs();
  final whole = absScaled ~/ 100;
  final frac = absScaled % 100;
  final sign = isNegative ? '−' : '';

  if (frac == 0) {
    return '$sign$whole';
  }
  final fracStr = frac.toString().padLeft(2, '0').replaceFirst(RegExp(r'0+$'), '');
  return '$sign$whole,$fracStr';
}

/// Represents a single generated arithmetic problem.
class MathQuestion {
  const MathQuestion({
    required this.left,
    required this.right,
    required this.operation,
    required this.leftScale,
    required this.rightScale,
  });

  final int left;
  final int right;
  final MathOperation operation;
  final DigitScale leftScale;
  final DigitScale rightScale;

  /// Exact answer (rounded to 2 decimal places for division).
  double get correctAnswer {
    switch (operation) {
      case MathOperation.addition:
        return (left + right).toDouble();
      case MathOperation.subtraction:
        return (left - right).toDouble();
      case MathOperation.multiplication:
        return (left * right).toDouble();
      case MathOperation.division:
        return ((left / right) * 100).round() / 100.0;
      case MathOperation.percentage:
        return (left * right) / 100.0;
    }
  }

  String get formattedCorrectAnswer => formatMathNumber(correctAnswer);

  bool isCorrectAnswer(double userAnswer) {
    return (userAnswer - correctAnswer).abs() < 1e-4;
  }

  bool get mayHaveDecimal =>
      operation == MathOperation.division ||
      operation == MathOperation.percentage;

  String get expression {
    if (operation == MathOperation.percentage) {
      return '$left% dari $right';
    }
    return '$left ${operation.symbol} $right';
  }

  String get scaleTag {
    if (operation == MathOperation.percentage) {
      return '${operation.label} • ${rightScale.label}';
    }
    if (leftScale == rightScale) {
      return '${leftScale.label} • ${operation.label}';
    }
    return '${leftScale.label} ${operation.symbol} ${rightScale.label}';
  }

  @override
  bool operator ==(Object other) {
    return other is MathQuestion &&
        other.left == left &&
        other.right == right &&
        other.operation == operation;
  }

  @override
  int get hashCode => Object.hash(left, right, operation);
}
