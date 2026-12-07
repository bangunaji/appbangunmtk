import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/math_question.dart';
import '../models/practice_settings.dart';
import '../services/question_generator.dart';
import '../theme/app_theme.dart';
import '../widgets/multiplication_memory_panel.dart';
import 'practice_screen.dart';

enum _HomeSection { practice, multiplicationMemory }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _HomeSection _activeSection = _HomeSection.practice;
  PracticeSettings _settings = const PracticeSettings();
  final QuestionGenerator _previewGenerator = QuestionGenerator();
  late MathQuestion _previewQuestion;

  @override
  void initState() {
    super.initState();
    _previewQuestion = _previewGenerator.next(_settings);
  }

  void _updateSettings(PracticeSettings updated) {
    setState(() {
      _settings = updated;
      _previewQuestion = _previewGenerator.next(_settings);
    });
  }

  void _toggleOperation(MathOperation op) {
    final next = Set<MathOperation>.from(_settings.operations);
    if (next.contains(op)) {
      if (next.length == 1) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Minimal satu jenis operasi harus dipilih.'),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
        return;
      }
      next.remove(op);
    } else {
      next.add(op);
    }
    HapticFeedback.selectionClick();
    _updateSettings(_settings.copyWith(operations: next));
  }

  void _applyPreset(ScalePreset preset) {
    HapticFeedback.selectionClick();
    switch (preset) {
      case ScalePreset.satuan:
        _updateSettings(_settings.copyWith(
          firstScale: () => DigitScale.satuan,
          secondScale: () => DigitScale.satuan,
        ));
      case ScalePreset.puluhan:
        _updateSettings(_settings.copyWith(
          firstScale: () => DigitScale.puluhan,
          secondScale: () => DigitScale.puluhan,
        ));
      case ScalePreset.ratusan:
        _updateSettings(_settings.copyWith(
          firstScale: () => DigitScale.ratusan,
          secondScale: () => DigitScale.ratusan,
        ));
      case ScalePreset.ribuan:
        _updateSettings(_settings.copyWith(
          firstScale: () => DigitScale.ribuan,
          secondScale: () => DigitScale.ribuan,
        ));
      case ScalePreset.campurSemua:
        _updateSettings(_settings.copyWith(
          firstScale: () => null,
          secondScale: () => null,
        ));
      case ScalePreset.kustom:
        break;
    }
  }

  void _startPractice() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(settings: _settings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(theme, colors),
                        const SizedBox(height: 16),
                        _buildSectionSwitcher(theme, colors),
                        const SizedBox(height: 18),
                        if (_activeSection == _HomeSection.practice) ...[
                          _buildOperationSection(theme, colors),
                          const SizedBox(height: 18),
                          _buildScaleSection(theme, colors),
                          const SizedBox(height: 18),
                          _buildTimerSection(theme, colors),
                        ] else
                          const MultiplicationMemoryPanel(),
                      ],
                    ),
                  ),
                ),
                if (_activeSection == _HomeSection.practice)
                  _buildBottomStartBar(theme, colors),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, AppColors colors) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryIndigo, AppTheme.secondaryViolet],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryIndigo.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.bolt_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hitung Cepat',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Latih kecepatan & fokus berhitung otak',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.mutedText,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: widget.onToggleTheme,
          tooltip: widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
          icon: Icon(
            widget.isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required ThemeData theme,
    required AppColors colors,
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedText,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildSectionSwitcher(ThemeData theme, AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TopSectionTab(
              icon: Icons.bolt_rounded,
              label: 'Latihan Soal',
              selected: _activeSection == _HomeSection.practice,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _activeSection = _HomeSection.practice);
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _TopSectionTab(
              icon: Icons.menu_book_rounded,
              label: 'Hafalan 1–10',
              selected: _activeSection == _HomeSection.multiplicationMemory,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(
                  () => _activeSection = _HomeSection.multiplicationMemory,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationSection(ThemeData theme, AppColors colors) {
    return _buildSectionCard(
      theme: theme,
      colors: colors,
      icon: Icons.calculate_rounded,
      title: 'Jenis Operasi',
      subtitle: 'Pilih satu latihan atau ketuk beberapa untuk soal campuran',
      child: LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 10.0;
          final tileWidth = (constraints.maxWidth - (spacing * 2)) / 3;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: MathOperation.values.map((op) {
              final isSelected = _settings.operations.contains(op);
              return SizedBox(
                width: tileWidth,
                child: _OperationTile(
                  operation: op,
                  selected: isSelected,
                  onTap: () => _toggleOperation(op),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildScaleSection(ThemeData theme, AppColors colors) {
    final activePreset = _settings.activePreset;

    return _buildSectionCard(
      theme: theme,
      colors: colors,
      icon: Icons.layers_rounded,
      title: 'Tingkat & Campuran Angka',
      subtitle: 'Pilih skala digit atau kombinasikan sesuka Anda',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PresetChip(
                label: 'Satuan',
                hint: '1–9',
                selected: activePreset == ScalePreset.satuan,
                onTap: () => _applyPreset(ScalePreset.satuan),
              ),
              _PresetChip(
                label: 'Puluhan',
                hint: '10–99',
                selected: activePreset == ScalePreset.puluhan,
                onTap: () => _applyPreset(ScalePreset.puluhan),
              ),
              _PresetChip(
                label: 'Ratusan',
                hint: '100–999',
                selected: activePreset == ScalePreset.ratusan,
                onTap: () => _applyPreset(ScalePreset.ratusan),
              ),
              _PresetChip(
                label: 'Ribuan',
                hint: '1rb–9rb',
                selected: activePreset == ScalePreset.ribuan,
                onTap: () => _applyPreset(ScalePreset.ribuan),
              ),
              _PresetChip(
                label: 'Campur Semua',
                hint: 'Acak',
                selected: activePreset == ScalePreset.campurSemua,
                onTap: () => _applyPreset(ScalePreset.campurSemua),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Atur Kombinasi Angka (Kustom)',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _ScaleRowSelector(
                  label: 'Angka 1',
                  selected: _settings.firstScale,
                  onSelect: (scale) {
                    HapticFeedback.selectionClick();
                    _updateSettings(_settings.copyWith(
                      firstScale: () => scale,
                    ));
                  },
                ),
                const SizedBox(height: 10),
                _ScaleRowSelector(
                  label: 'Angka 2',
                  selected: _settings.secondScale,
                  onSelect: (scale) {
                    HapticFeedback.selectionClick();
                    _updateSettings(_settings.copyWith(
                      secondScale: () => scale,
                    ));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Live example preview
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Contoh soal: ',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.mutedText,
                          ),
                        ),
                        TextSpan(
                          text: '${_previewQuestion.expression} = ?',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    setState(() {
                      _previewQuestion = _previewGenerator.next(_settings);
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_settings.operations.contains(MathOperation.percentage) ||
              _settings.operations.contains(MathOperation.division)) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: colors.mutedText,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Pembagian & Persenan menggunakan angka acak penuh; jika desimal, ketik koma (,) maksimal 2 angka di belakang koma.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (_settings.firstScale != _settings.secondScale &&
              _settings.operations.any(
                (o) =>
                    o == MathOperation.addition ||
                    o == MathOperation.subtraction ||
                    o == MathOperation.multiplication,
              )) ...[
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text('Acak posisi kiri & kanan'),
              subtitle: const Text('Misal 245 + 7 dan 7 + 245 bergantian'),
              value: _settings.shuffleOperandOrder,
              onChanged: (val) {
                _updateSettings(_settings.copyWith(shuffleOperandOrder: val));
              },
            ),
          ],
          if (_settings.operations.contains(MathOperation.subtraction)) ...[
            const SizedBox(height: 4),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text('Izinkan hasil negatif (Pengurangan)'),
              subtitle: const Text(
                'Jika mati, angka besar selalu dikurangi angka kecil',
              ),
              value: _settings.allowNegativeSubtraction,
              onChanged: (val) {
                _updateSettings(
                  _settings.copyWith(allowNegativeSubtraction: val),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimerSection(ThemeData theme, AppColors colors) {
    return _buildSectionCard(
      theme: theme,
      colors: colors,
      icon: Icons.timer_rounded,
      title: 'Timer per Soal',
      subtitle: 'Batas waktu menjawab setiap soal (1 hingga 10 menit)',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '${_settings.timerMinutes} Menit',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
            ),
            child: Slider(
              value: _settings.timerMinutes.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '${_settings.timerMinutes} Menit',
              onChanged: (value) {
                final minutes = value.round().clamp(1, 10);
                if (minutes != _settings.timerMinutes) {
                  HapticFeedback.selectionClick();
                  _updateSettings(_settings.copyWith(timerMinutes: minutes));
                }
              },
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(10, (index) {
                final minute = index + 1;
                final selected = _settings.timerMinutes == minute;
                return Padding(
                  padding: EdgeInsets.only(right: minute == 10 ? 0 : 6),
                  child: ChoiceChip(
                    label: Text('${minute}m'),
                    selected: selected,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      _updateSettings(_settings.copyWith(timerMinutes: minute));
                    },
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomStartBar(ThemeData theme, AppColors colors) {
    final opsLabel = _settings.operations.map((o) => o.symbol).join(' ');
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: colors.cardBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Operasi: $opsLabel  •  ${_settings.scaleSummaryLabel}  •  ${_settings.timerMinutes} Menit/Soal',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedText,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryIndigo, AppTheme.secondaryViolet],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryIndigo.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _startPractice,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 26),
                label: const Text(
                  'Mulai Latihan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationTile extends StatelessWidget {
  const _OperationTile({
    required this.operation,
    required this.selected,
    required this.onTap,
  });

  final MathOperation operation;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? theme.colorScheme.primary : colors.cardBorder,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surface,
                    shape: BoxShape.circle,
                    border: selected
                        ? null
                        : Border.all(color: colors.cardBorder),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    operation.symbol,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  operation.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary
              : theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? theme.colorScheme.primary : colors.cardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              hint,
              style: theme.textTheme.labelSmall?.copyWith(
                color: selected
                    ? Colors.white.withValues(alpha: 0.85)
                    : colors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScaleRowSelector extends StatelessWidget {
  const _ScaleRowSelector({
    required this.label,
    required this.selected,
    required this.onSelect,
  });

  final String label;
  final DigitScale? selected;
  final ValueChanged<DigitScale?> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _MiniScalePill(
                text: 'Acak',
                selected: selected == null,
                onTap: () => onSelect(null),
              ),
              ...DigitScale.values.map(
                (scale) => Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: _MiniScalePill(
                    text: scale.label,
                    selected: selected == scale,
                    onTap: () => onSelect(scale),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniScalePill extends StatelessWidget {
  const _MiniScalePill({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.14)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? theme.colorScheme.primary : colors.cardBorder,
          ),
        ),
        child: Text(
          text,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _TopSectionTab extends StatelessWidget {
  const _TopSectionTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : colors.mutedText,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? Colors.white : theme.colorScheme.onSurface,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
