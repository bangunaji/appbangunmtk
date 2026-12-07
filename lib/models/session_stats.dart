import 'math_question.dart';

/// Records the outcome of a single answered (or timed-out) question.
class QuestionAttempt {
  const QuestionAttempt({
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
    required this.timedOut,
    required this.elapsed,
  });

  final MathQuestion question;
  final double? userAnswer;
  final bool isCorrect;
  final bool timedOut;
  final Duration elapsed;
}

/// Aggregated statistics for the active or completed practice session.
class SessionStats {
  SessionStats();

  final List<QuestionAttempt> attempts = [];
  int currentStreak = 0;
  int bestStreak = 0;

  int get totalAnswered => attempts.length;

  int get correctCount => attempts.where((a) => a.isCorrect).length;

  int get wrongCount => attempts.where((a) => !a.isCorrect).length;

  int get timeoutCount => attempts.where((a) => a.timedOut).length;

  double get accuracyPercent {
    if (attempts.isEmpty) return 0;
    return (correctCount / attempts.length) * 100;
  }

  Duration get averageResponseTime {
    if (attempts.isEmpty) return Duration.zero;
    final totalMs = attempts.fold<int>(
      0,
      (sum, item) => sum + item.elapsed.inMilliseconds,
    );
    return Duration(milliseconds: (totalMs / attempts.length).round());
  }

  void record(QuestionAttempt attempt) {
    attempts.add(attempt);
    if (attempt.isCorrect) {
      currentStreak++;
      if (currentStreak > bestStreak) {
        bestStreak = currentStreak;
      }
    } else {
      currentStreak = 0;
    }
  }
}
