import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitung_cepat/main.dart';
import 'package:hitung_cepat/models/math_question.dart';
import 'package:hitung_cepat/models/practice_settings.dart';
import 'package:hitung_cepat/models/session_stats.dart';
import 'package:hitung_cepat/screens/practice_screen.dart';
import 'package:hitung_cepat/services/question_generator.dart';
import 'package:hitung_cepat/widgets/numeric_keypad.dart';

void main() {
  group('QuestionGenerator', () {
    test('generates numbers within exact digit scale bounds', () {
      final generator = QuestionGenerator(random: Random(42));

      for (final scale in DigitScale.values) {
        final settings = PracticeSettings(
          operations: const {MathOperation.addition},
          firstScale: scale,
          secondScale: scale,
        );
        for (var i = 0; i < 40; i++) {
          final q = generator.next(settings);
          expect(q.left, inInclusiveRange(scale.minValue, scale.maxValue));
          expect(q.right, inInclusiveRange(scale.minValue, scale.maxValue));
          expect(q.correctAnswer, q.left + q.right);
        }
      }
    });

    test('supports mixed scales like ratusan and satuan without negative subtraction', () {
      final generator = QuestionGenerator(random: Random(7));
      const settings = PracticeSettings(
        operations: {MathOperation.subtraction},
        firstScale: DigitScale.satuan,
        secondScale: DigitScale.ratusan,
        shuffleOperandOrder: false,
        allowNegativeSubtraction: false,
      );

      for (var i = 0; i < 30; i++) {
        final q = generator.next(settings);
        expect(q.left, greaterThanOrEqualTo(q.right));
        expect(q.correctAnswer, greaterThanOrEqualTo(0));
        expect(q.correctAnswer, q.left - q.right);
      }
    });

    test('supports all operations including division and percentage in mixed mode', () {
      final generator = QuestionGenerator(random: Random(99));
      const settings = PracticeSettings(
        operations: {
          MathOperation.addition,
          MathOperation.subtraction,
          MathOperation.multiplication,
          MathOperation.division,
          MathOperation.percentage,
        },
        firstScale: null,
        secondScale: null,
      );

      final seenOps = <MathOperation>{};
      for (var i = 0; i < 120; i++) {
        final q = generator.next(settings);
        seenOps.add(q.operation);
        switch (q.operation) {
          case MathOperation.addition:
            expect(q.correctAnswer, q.left + q.right);
          case MathOperation.subtraction:
            expect(q.correctAnswer, q.left - q.right);
          case MathOperation.multiplication:
            expect(q.correctAnswer, q.left * q.right);
          case MathOperation.division:
            expect(q.right, greaterThanOrEqualTo(2));
            expect(q.correctAnswer, ((q.left / q.right) * 100).round() / 100.0);
          case MathOperation.percentage:
            expect(q.correctAnswer, (q.left * q.right) / 100.0);
            expect(q.expression, '${q.left}% dari ${q.right}');
        }
      }
      expect(seenOps, containsAll(MathOperation.values));
    });

    test('generates truly random division including decimals across every scale', () {
      final generator = QuestionGenerator(random: Random(12));
      var sawDecimal = false;
      for (final scale in DigitScale.values) {
        final settings = PracticeSettings(
          operations: const {MathOperation.division},
          firstScale: scale,
          secondScale: scale,
        );
        for (var i = 0; i < 30; i++) {
          final q = generator.next(settings);
          expect(q.left, inInclusiveRange(scale.minValue, scale.maxValue));
          expect(q.right, inInclusiveRange(scale.minValue, scale.maxValue));
          expect(q.correctAnswer, ((q.left / q.right) * 100).round() / 100.0);
          if (q.left % q.right != 0) {
            sawDecimal = true;
          }
        }
      }
      expect(sawDecimal, isTrue);
    });

    test('generates truly random percentage including decimals across every scale', () {
      final generator = QuestionGenerator(random: Random(34));
      var sawDecimal = false;
      for (final scale in DigitScale.values) {
        final settings = PracticeSettings(
          operations: const {MathOperation.percentage},
          firstScale: scale,
          secondScale: scale,
        );
        for (var i = 0; i < 30; i++) {
          final q = generator.next(settings);
          expect(q.right, inInclusiveRange(scale.minValue, scale.maxValue));
          expect(q.correctAnswer, (q.left * q.right) / 100.0);
          if ((q.left * q.right) % 100 != 0) {
            sawDecimal = true;
          }
        }
      }
      expect(sawDecimal, isTrue);
    });

    test('formats decimal numbers cleanly with comma separator', () {
      expect(formatMathNumber(12.0), '12');
      expect(formatMathNumber(3.5), '3,5');
      expect(formatMathNumber(3.33), '3,33');
      expect(formatMathNumber(0.25), '0,25');
      expect(formatMathNumber(-4.5), '−4,5');

      const q = MathQuestion(
        left: 10,
        right: 3,
        operation: MathOperation.division,
        leftScale: DigitScale.puluhan,
        rightScale: DigitScale.satuan,
      );
      expect(q.formattedCorrectAnswer, '3,33');
      expect(q.isCorrectAnswer(3.33), isTrue);
      expect(q.isCorrectAnswer(3.3), isFalse);
    });

    test('clamps timerMinutes between 1 and 10', () {
      const base = PracticeSettings(timerMinutes: 5);
      expect(base.copyWith(timerMinutes: 0).timerMinutes, 1);
      expect(base.copyWith(timerMinutes: 15).timerMinutes, 10);
      expect(base.copyWith(timerMinutes: 7).timerMinutes, 7);
    });
  });

  group('SessionStats', () {
    test('tracks accuracy, streaks, and timeouts', () {
      final generator = QuestionGenerator(random: Random(1));
      final q = generator.next(const PracticeSettings());
      final stats = SessionStats();

      stats.record(QuestionAttempt(
        question: q,
        userAnswer: q.correctAnswer,
        isCorrect: true,
        timedOut: false,
        elapsed: const Duration(seconds: 2),
      ));
      stats.record(QuestionAttempt(
        question: q,
        userAnswer: q.correctAnswer,
        isCorrect: true,
        timedOut: false,
        elapsed: const Duration(seconds: 4),
      ));
      stats.record(QuestionAttempt(
        question: q,
        userAnswer: q.correctAnswer + 1,
        isCorrect: false,
        timedOut: false,
        elapsed: const Duration(seconds: 3),
      ));

      expect(stats.totalAnswered, 3);
      expect(stats.correctCount, 2);
      expect(stats.wrongCount, 1);
      expect(stats.bestStreak, 2);
      expect(stats.currentStreak, 0);
      expect(stats.accuracyPercent, closeTo(66.67, 0.1));
    });
  });

  group('App Widget Flow', () {
    testWidgets('configures settings on HomeScreen and plays endless loop until Stop',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const HitungCepatApp());

      expect(find.text('Hitung Cepat'), findsOneWidget);
      expect(find.text('Penjumlahan'), findsOneWidget);
      expect(find.text('Pengurangan'), findsOneWidget);
      expect(find.text('Perkalian'), findsOneWidget);
      expect(find.text('Pembagian'), findsOneWidget);
      expect(find.text('Persenan'), findsOneWidget);
      expect(find.text('Mulai Latihan'), findsOneWidget);

      // Verify dedicated 1-10 multiplication memorization panel (read-only)
      await tester.tap(find.text('Hafalan 1–10'));
      await tester.pumpAndSettle();
      expect(find.text('Hafalan Perkalian 1 – 10'), findsOneWidget);
      expect(find.text('Mulai Latihan'), findsNothing);

      await tester.ensureVisible(find.text('× 7'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('× 7'));
      await tester.pumpAndSettle();
      expect(find.text('Perkalian 7'), findsOneWidget);
      expect(find.text('70'), findsOneWidget);

      await tester.ensureVisible(find.text('Tabel Matriks 10×10'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tabel Matriks 10×10'));
      await tester.pumpAndSettle();
      expect(find.text('100'), findsOneWidget);

      // Switch back to Latihan Soal
      await tester.ensureVisible(find.text('Latihan Soal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Latihan Soal'));
      await tester.pumpAndSettle();
      expect(find.text('Mulai Latihan'), findsOneWidget);

      // Select Satuan preset and 2m timer
      await tester.tap(find.text('Satuan').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('2m'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2m'));
      await tester.pumpAndSettle();
      expect(find.text('2 Menit'), findsOneWidget);

      // Start practice
      await tester.tap(find.text('Mulai Latihan'));
      await tester.pumpAndSettle();

      expect(find.byType(PracticeScreen), findsOneWidget);
      expect(find.text('Soal #1'), findsOneWidget);
      expect(find.text('02:00'), findsOneWidget);

      // Type decimal answer using comma key on NumericKeypad and submit
      final key9 = find.descendant(
        of: find.byType(NumericKeypad),
        matching: find.text('9'),
      );
      final keyComma = find.descendant(
        of: find.byType(NumericKeypad),
        matching: find.text(','),
      );
      expect(keyComma, findsOneWidget);
      await tester.tap(key9);
      await tester.pump();
      await tester.tap(keyComma);
      await tester.pump();
      await tester.tap(key9);
      await tester.pump();
      expect(find.text('9,9'), findsOneWidget);
      await tester.tap(find.text('Jawab'));
      await tester.pump(const Duration(milliseconds: 100));

      // Feedback banner should appear
      final foundFeedback =
          find.textContaining('Salah').evaluate().isNotEmpty ||
              find.textContaining('Benar').evaluate().isNotEmpty;
      expect(foundFeedback, isTrue);

      // Advance past feedback transition to Soal #2
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pumpAndSettle();
      expect(find.text('Soal #2'), findsOneWidget);

      // Stop session and verify SummaryScreen
      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Soal (1)'), findsOneWidget);
      expect(find.text('Latihan Lagi'), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);
    });
  });
}
