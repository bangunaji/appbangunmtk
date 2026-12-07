import 'package:flutter/material.dart';

import '../models/math_question.dart';
import '../models/practice_settings.dart';
import '../models/session_stats.dart';
import '../theme/app_theme.dart';
import 'practice_screen.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({
    super.key,
    required this.settings,
    required this.stats,
  });

  final PracticeSettings settings;
  final SessionStats stats;

  String _formatAverage(Duration d) {
    final secs = d.inMilliseconds / 1000.0;
    if (secs < 60) {
      return '${secs.toStringAsFixed(1)} dtk';
    }
    final mins = d.inMinutes;
    final rem = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$rem mnt';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final accuracy = stats.accuracyPercent;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroCard(theme, colors, accuracy),
                        const SizedBox(height: 18),
                        _buildMetricsGrid(theme, colors, accuracy),
                        const SizedBox(height: 22),
                        Text(
                          'Riwayat Soal (${stats.totalAnswered})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (stats.attempts.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: colors.cardBorder),
                            ),
                            child: Text(
                              'Belum ada soal yang diselesaikan pada sesi ini.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.mutedText,
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: stats.attempts.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              // Show most recent first.
                              final attempt = stats.attempts[
                                  stats.attempts.length - 1 - index];
                              return _AttemptRow(
                                number: stats.attempts.length - index,
                                attempt: attempt,
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                _buildBottomActions(context, theme, colors),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(ThemeData theme, AppColors colors, double accuracy) {
    final String headline;
    final String message;
    final IconData icon;

    if (stats.totalAnswered == 0) {
      headline = 'Sesi Dihentikan';
      message = 'Siap kapan saja untuk mulai melatih kecepatan berhitung!';
      icon = Icons.pause_circle_outline_rounded;
    } else if (accuracy >= 85) {
      headline = 'Luar Biasa!';
      message = 'Fokus dan ketepatan berhitung Anda sangat tajam.';
      icon = Icons.emoji_events_rounded;
    } else if (accuracy >= 60) {
      headline = 'Kerja Bagus!';
      message = 'Terus berlatih agar refleks berhitung makin cepat.';
      icon = Icons.trending_up_rounded;
    } else {
      headline = 'Tetap Semangat!';
      message = 'Setiap latihan memperkuat daya ingat dan ketelitian.';
      icon = Icons.psychology_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryIndigo, AppTheme.secondaryViolet],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryIndigo.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(
    ThemeData theme,
    AppColors colors,
    double accuracy,
  ) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Total Dijawab',
                  value: '${stats.totalAnswered}',
                  sublabel:
                      '${stats.correctCount} benar • ${stats.wrongCount} salah',
                  icon: Icons.fact_check_rounded,
                  accent: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Akurasi',
                  value: '${accuracy.toStringAsFixed(0)}%',
                  sublabel: stats.timeoutCount > 0
                      ? '${stats.timeoutCount} habis waktu'
                      : 'Ketepatan jawaban',
                  icon: Icons.track_changes_rounded,
                  accent: colors.success,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Streak Terbaik',
                  value: '${stats.bestStreak}',
                  sublabel: 'Benar beruntun',
                  icon: Icons.local_fire_department_rounded,
                  accent: colors.warning,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Rata-rata Waktu',
                  value: _formatAverage(stats.averageResponseTime),
                  sublabel: 'Per soal',
                  icon: Icons.speed_rounded,
                  accent: AppTheme.secondaryViolet,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    ThemeData theme,
    AppColors colors,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: colors.cardBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Pengaturan'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => PracticeScreen(settings: settings),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.replay_rounded),
              label: const Text(
                'Latihan Lagi',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.sublabel,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final String sublabel;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sublabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.mutedText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AttemptRow extends StatelessWidget {
  const _AttemptRow({
    required this.number,
    required this.attempt,
  });

  final int number;
  final QuestionAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final statusColor = attempt.isCorrect ? colors.success : colors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              attempt.isCorrect ? Icons.check_rounded : Icons.close_rounded,
              size: 18,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#$number  ${attempt.question.expression} = ${attempt.question.formattedCorrectAnswer}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  attempt.timedOut
                      ? 'Waktu habis'
                      : attempt.isCorrect
                          ? 'Dijawab dalam ${(attempt.elapsed.inMilliseconds / 1000).toStringAsFixed(1)} dtk'
                          : 'Jawaban Anda: ${attempt.userAnswer != null ? formatMathNumber(attempt.userAnswer!) : '-'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: attempt.isCorrect ? colors.mutedText : statusColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
