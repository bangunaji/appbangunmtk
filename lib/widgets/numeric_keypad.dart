import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Custom mobile numeric keypad built for fast mental-math entry.
class NumericKeypad extends StatelessWidget {
  const NumericKeypad({
    super.key,
    required this.onDigit,
    required this.onDecimal,
    required this.onBackspace,
    required this.onClear,
    required this.onSubmit,
    this.onToggleNegative,
    this.showNegativeKey = false,
    this.canSubmit = false,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDecimal;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onSubmit;
  final VoidCallback? onToggleNegative;
  final bool showNegativeKey;
  final bool canSubmit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: colors.keypadSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: colors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRow(context, ['1', '2', '3']),
            const SizedBox(height: 8),
            _buildRow(context, ['4', '5', '6']),
            const SizedBox(height: 8),
            _buildRow(context, ['7', '8', '9']),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ActionKey(
                    label: ',',
                    tooltip: 'Koma desimal',
                    enabled: enabled,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onDecimal();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DigitKey(
                    digit: '0',
                    enabled: enabled,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onDigit('0');
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionKey(
                    icon: Icons.backspace_outlined,
                    tooltip: 'Hapus satu karakter',
                    enabled: enabled,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onBackspace();
                    },
                    onLongPress: enabled
                        ? () {
                            HapticFeedback.mediumImpact();
                            onClear();
                          }
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 64,
                  child: _ActionKey(
                    label: 'C',
                    tooltip: 'Hapus semua',
                    enabled: enabled,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onClear();
                    },
                  ),
                ),
                if (showNegativeKey) ...[
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 64,
                    child: _ActionKey(
                      label: '±',
                      tooltip: 'Tanda negatif',
                      enabled: enabled,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onToggleNegative?.call();
                      },
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: _SubmitKey(
                      enabled: enabled && canSubmit,
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        onSubmit();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<String> digits) {
    return Row(
      children: [
        for (var i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _DigitKey(
              digit: digits[i],
              enabled: enabled,
              onTap: () {
                HapticFeedback.lightImpact();
                onDigit(digits[i]);
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({
    required this.digit,
    required this.enabled,
    required this.onTap,
  });

  final String digit;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Material(
      color: colors.keypadKey,
      borderRadius: BorderRadius.circular(14),
      elevation: 0.5,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? onTap : null,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.cardBorder.withValues(alpha: 0.8)),
          ),
          child: Text(
            digit,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionKey extends StatelessWidget {
  const _ActionKey({
    this.label,
    this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
    this.onLongPress,
  });

  final String? label;
  final IconData? icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: theme.colorScheme.surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          onLongPress: onLongPress,
          child: Container(
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.cardBorder),
            ),
            child: icon != null
                ? Icon(icon, size: 22, color: theme.colorScheme.onSurface)
                : Text(
                    label ?? '',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _SubmitKey extends StatelessWidget {
  const _SubmitKey({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: enabled ? 1.0 : 0.45,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
                  colors: [AppTheme.primaryIndigo, AppTheme.secondaryViolet],
                )
              : null,
          color: enabled ? null : colors.mutedText.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: enabled ? onTap : null,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_rounded, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  'Jawab',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
