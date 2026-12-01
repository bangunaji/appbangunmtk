import 'practice_settings.dart';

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

  int get correctAnswer {
    switch (operation) {
      case MathOperation.addition:
        return left + right;
      case MathOperation.subtraction:
        return left - right;
      case MathOperation.multiplication:
        return left * right;
    }
  }

  String get expression => '$left ${operation.symbol} $right';

  String get scaleTag {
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
