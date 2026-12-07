import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/math_question.dart';
import '../models/practice_settings.dart';
import '../models/session_stats.dart';
import '../services/question_generator.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_animations.dart';
import '../widgets/numeric_keypad.dart';
import 'summary_screen.dart';

enum _FeedbackState { none, correct, wrong, timeout }

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.settings,
  });

  final PracticeSettings settings;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen>
    with TickerProviderStateMixin {
  final QuestionGenerator _generator = QuestionGenerator();
  final SessionStats _stats = SessionStats();
  final FocusNode _keyboardFocusNode = FocusNode();

  late MathQuestion _question;
  int _questionNumber = 1;
  String _input = '';
  bool _isNegative = false;
  _FeedbackState _feedback = _FeedbackState.none;
  bool _isTransitioning = false;

  // Timer state per question
  Timer? _tickTimer;
  Timer? _advanceTimer;
  late DateTime _questionStartedAt;
  late Duration _remaining;

  // Animation controllers
  late final AnimationController _shakeController;
  late final AnimationController _sparkleController;
  late final AnimationController _badgeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _badgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _loadQuestion(first: true);
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _advanceTimer?.cancel();
    _shakeController.dispose();
    _sparkleController.dispose();
    _badgeController.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _loadQuestion({bool first = false}) {
    _tickTimer?.cancel();
    _advanceTimer?.cancel();

    final nextQuestion = _generator.next(widget.settings);
    final totalDuration = widget.settings.questionDuration;

    setState(() {
      _question = nextQuestion;
      if (!first) {
        _questionNumber++;
      }
      _input = '';
      _isNegative = false;
      _feedback = _FeedbackState.none;
      _isTransitioning = false;
      _questionStartedAt = DateTime.now();
      _remaining = totalDuration;
    });

    _badgeController.reset();
    _sparkleController.reset();
    _shakeController.reset();

    _tickTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _isTransitioning) return;
      final elapsed = DateTime.now().difference(_questionStartedAt);
      final left = totalDuration - elapsed;
      if (left <= Duration.zero) {
        setState(() {
          _remaining = Duration.zero;
        });
        _handleTimeout();
      } else {
        setState(() {
          _remaining = left;
        });
      }
    });
  }

  void _onDigit(String digit) {
    if (_isTransitioning) return;
    if (_input.length >= 12) return;

    setState(() {
      if (_input == '0') {
        _input = digit;
      } else {
        _input += digit;
      }
    });
  }

  void _onDecimal() {
    if (_isTransitioning) return;
    if (_input.contains(',') || _input.length >= 11) return;

    setState(() {
      if (_input.isEmpty) {
        _input = '0,';
      } else {
        _input += ',';
      }
    });
  }

  void _onBackspace() {
    if (_isTransitioning) return;
    if (_input.isEmpty) {
      if (_isNegative) {
        setState(() => _isNegative = false);
      }
      return;
    }
    setState(() {
      _input = _input.substring(0, _input.length - 1);
      if (_input.isEmpty) {
        _isNegative = false;
      }
    });
  }

  void _onClear() {
    if (_isTransitioning) return;
    setState(() {
      _input = '';
      _isNegative = false;
    });
  }

  void _onToggleNegative() {
    if (_isTransitioning) return;
    setState(() {
      _isNegative = !_isNegative;
    });
  }

  double? _parseCurrentAnswer() {
    if (_input.isEmpty || _input.endsWith(',')) return null;
    final normalized = _input.replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == null) return null;
    return _isNegative ? -value : value;
  }

  void _submitAnswer() {
    if (_isTransitioning) return;
    final userAnswer = _parseCurrentAnswer();
    if (userAnswer == null) return;

    _tickTimer?.cancel();
    final elapsed = DateTime.now().difference(_questionStartedAt);
    final isCorrect = _question.isCorrectAnswer(userAnswer);

    _stats.record(
      QuestionAttempt(
        question: _question,
        userAnswer: userAnswer,
        isCorrect: isCorrect,
        timedOut: false,
        elapsed: elapsed,
      ),
    );

    setState(() {
      _isTransitioning = true;
      _feedback = isCorrect ? _FeedbackState.correct : _FeedbackState.wrong;
    });

    _badgeController.forward(from: 0);
    if (isCorrect) {
      HapticFeedback.mediumImpact();
      _sparkleController.forward(from: 0);
      _advanceTimer = Timer(const Duration(milliseconds: 820), () {
        if (mounted) _loadQuestion();
      });
    } else {
      HapticFeedback.heavyImpact();
      _shakeController.forward(from: 0);
      _advanceTimer = Timer(const Duration(milliseconds: 1200), () {
        if (mounted) _loadQuestion();
      });
    }
  }

  void _handleTimeout() {
    if (_isTransitioning) return;
    _tickTimer?.cancel();
    HapticFeedback.heavyImpact();

    _stats.record(
      QuestionAttempt(
        question: _question,
        userAnswer: null,
        isCorrect: false,
        timedOut: true,
        elapsed: widget.settings.questionDuration,
      ),
    );

    setState(() {
      _isTransitioning = true;
      _feedback = _FeedbackState.timeout;
    });

    _badgeController.forward(from: 0);
    _shakeController.forward(from: 0);
    _advanceTimer = Timer(const Duration(milliseconds: 1350), () {
      if (mounted) _loadQuestion();
    });
  }

  void _stopSession() {
    _tickTimer?.cancel();
    _advanceTimer?.cancel();
    HapticFeedback.mediumImpact();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SummaryScreen(
          settings: widget.settings,
          stats: _stats,
        ),
      ),
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    final digitMap = <LogicalKeyboardKey, String>{
      LogicalKeyboardKey.digit0: '0',
      LogicalKeyboardKey.numpad0: '0',
      LogicalKeyboardKey.digit1: '1',
      LogicalKeyboardKey.numpad1: '1',
      LogicalKeyboardKey.digit2: '2',
      LogicalKeyboardKey.numpad2: '2',
      LogicalKeyboardKey.digit3: '3',
      LogicalKeyboardKey.numpad3: '3',
      LogicalKeyboardKey.digit4: '4',
      LogicalKeyboardKey.numpad4: '4',
      LogicalKeyboardKey.digit5: '5',
      LogicalKeyboardKey.numpad5: '5',
      LogicalKeyboardKey.digit6: '6',
      LogicalKeyboardKey.numpad6: '6',
      LogicalKeyboardKey.digit7: '7',
      LogicalKeyboardKey.numpad7: '7',
      LogicalKeyboardKey.digit8: '8',
      LogicalKeyboardKey.numpad8: '8',
      LogicalKeyboardKey.digit9: '9',
      LogicalKeyboardKey.numpad9: '9',
    };

    if (digitMap.containsKey(key)) {
      _onDigit(digitMap[key]!);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.comma ||
        key == LogicalKeyboardKey.period ||
        key == LogicalKeyboardKey.numpadDecimal) {
      _onDecimal();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _onBackspace();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.delete || key == LogicalKeyboardKey.escape) {
      _onClear();
      return KeyEventResult.handled;
    }
    if ((key == LogicalKeyboardKey.minus ||
            key == LogicalKeyboardKey.numpadSubtract) &&
        widget.settings.allowNegativeSubtraction) {
      _onToggleNegative();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _submitAnswer();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String _formatCountdown(Duration d) {
    final totalSeconds = (d.inMilliseconds / 1000).ceil().clamp(0, 3600);
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final totalMs = widget.settings.questionDuration.inMilliseconds;
    final progress = (_remaining.inMilliseconds / totalMs).clamp(0.0, 1.0);

    final Color timerColor;
    if (_remaining.inSeconds <= 10) {
      timerColor = colors.danger;
    } else if (_remaining.inSeconds <= 20) {
      timerColor = colors.warning;
    } else {
      timerColor = theme.colorScheme.primary;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _stopSession();
        }
      },
      child: Focus(
        focusNode: _keyboardFocusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  children: [
                    _buildTopBar(theme, colors, timerColor, progress),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildStatsStrip(theme, colors),
                            const SizedBox(height: 16),
                            Flexible(
                              child: _buildQuestionCard(theme, colors),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    NumericKeypad(
                      onDigit: _onDigit,
                      onDecimal: _onDecimal,
                      onBackspace: _onBackspace,
                      onClear: _onClear,
                      onSubmit: _submitAnswer,
                      onToggleNegative: _onToggleNegative,
                      showNegativeKey: widget.settings.allowNegativeSubtraction,
                      canSubmit: _input.isNotEmpty && !_input.endsWith(','),
                      enabled: !_isTransitioning,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(
    ThemeData theme,
    AppColors colors,
    Color timerColor,
    double progress,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        children: [
          Row(
            children: [
              // Question counter pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colors.cardBorder),
                ),
                child: Text(
                  'Soal #$_questionNumber',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const Spacer(),
              // Countdown pill
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: timerColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: timerColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timer_outlined, size: 17, color: timerColor),
                    const SizedBox(width: 5),
                    Text(
                      _formatCountdown(_remaining),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: timerColor,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Stop button
              FilledButton.tonalIcon(
                onPressed: _stopSession,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.dangerSoft,
                  foregroundColor: colors.danger,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: const Icon(Icons.stop_rounded, size: 18),
                label: const Text(
                  'Stop',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: colors.cardBorder.withValues(alpha: 0.6),
              valueColor: AlwaysStoppedAnimation<Color>(timerColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsStrip(ThemeData theme, AppColors colors) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        _MiniStatBadge(
          icon: Icons.check_circle_rounded,
          color: colors.success,
          label: '${_stats.correctCount} Benar',
        ),
        _MiniStatBadge(
          icon: Icons.cancel_rounded,
          color: colors.danger,
          label: '${_stats.wrongCount} Salah',
        ),
        _MiniStatBadge(
          icon: Icons.local_fire_department_rounded,
          color: colors.warning,
          label: 'Streak ${_stats.currentStreak}',
        ),
      ],
    );
  }

  Widget _buildQuestionCard(ThemeData theme, AppColors colors) {
    final Color cardBorderColor;
    final Color cardTint;
    switch (_feedback) {
      case _FeedbackState.none:
        cardBorderColor = colors.cardBorder;
        cardTint = theme.colorScheme.surface;
      case _FeedbackState.correct:
        cardBorderColor = colors.success;
        cardTint = Color.lerp(
          theme.colorScheme.surface,
          colors.successSoft,
          0.45,
        )!;
      case _FeedbackState.wrong:
      case _FeedbackState.timeout:
        cardBorderColor = colors.danger;
        cardTint = Color.lerp(
          theme.colorScheme.surface,
          colors.dangerSoft,
          0.45,
        )!;
    }

    final displayAnswer = _input.isEmpty
        ? (_isNegative ? '−' : '?')
        : '${_isNegative ? '−' : ''}$_input';

    return Stack(
      alignment: Alignment.center,
      children: [
        ShakeTransition(
          animation: _shakeController,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            decoration: BoxDecoration(
              color: cardTint,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: cardBorderColor,
                width: _feedback == _FeedbackState.none ? 1.2 : 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (_feedback == _FeedbackState.correct
                          ? colors.success
                          : _feedback == _FeedbackState.none
                              ? Colors.black
                              : colors.danger)
                      .withValues(alpha: _feedback == _FeedbackState.none ? 0.04 : 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) {
                return FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.06, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                );
              },
              child: Column(
                key: ValueKey<int>(_questionNumber),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _question.scaleTag,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _question.expression,
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Answer display box
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    constraints: const BoxConstraints(minWidth: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _feedback == _FeedbackState.none
                            ? theme.colorScheme.primary.withValues(
                                alpha: _input.isEmpty ? 0.3 : 0.85,
                              )
                            : cardBorderColor,
                        width: 1.8,
                      ),
                    ),
                    child: Text(
                      displayAnswer,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _input.isEmpty && !_isNegative
                            ? colors.mutedText.withValues(alpha: 0.5)
                            : theme.colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 36,
                    child: _buildFeedbackBanner(theme, colors),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: SparkleBurstOverlay(
            progress: _sparkleController,
            color: colors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackBanner(ThemeData theme, AppColors colors) {
    if (_feedback == _FeedbackState.none) {
      final hint = _question.mayHaveDecimal
          ? 'Jika desimal, gunakan koma (,) maks 2 angka'
          : 'Ketik jawaban lalu tekan Jawab';
      return Center(
        child: Text(
          hint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
        ),
      );
    }

    final isCorrect = _feedback == _FeedbackState.correct;
    final color = isCorrect ? colors.success : colors.danger;
    final text = switch (_feedback) {
      _FeedbackState.correct => 'Benar! Hebat!',
      _FeedbackState.wrong =>
        'Salah • Jawaban: ${_question.formattedCorrectAnswer}',
      _FeedbackState.timeout =>
        'Waktu habis • Jawaban: ${_question.formattedCorrectAnswer}',
      _FeedbackState.none => '',
    };

    return ScaleTransition(
      scale: CurvedAnimation(
        parent: _badgeController,
        curve: Curves.elasticOut,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCorrect ? Icons.check_circle_rounded : Icons.error_rounded,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: theme.textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStatBadge extends StatelessWidget {
  const _MiniStatBadge({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
