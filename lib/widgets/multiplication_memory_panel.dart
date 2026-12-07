import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

enum _MemoryViewMode { perNumber, matrix }

/// Dedicated read-only reference panel for memorizing multiplication tables 1–10.
class MultiplicationMemoryPanel extends StatefulWidget {
  const MultiplicationMemoryPanel({super.key});

  @override
  State<MultiplicationMemoryPanel> createState() =>
      _MultiplicationMemoryPanelState();
}

class _MultiplicationMemoryPanelState extends State<MultiplicationMemoryPanel> {
  _MemoryViewMode _viewMode = _MemoryViewMode.perNumber;

  /// `1..10` for a single table, or `null` to show all 1–10 tables at once.
  int? _selectedBase = 1;

  /// Selected cell in the 10×10 matrix view.
  int _matrixRow = 1;
  int _matrixCol = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoHeader(theme, colors),
        const SizedBox(height: 14),
        _buildViewModeSwitcher(theme, colors),
        const SizedBox(height: 14),
        if (_viewMode == _MemoryViewMode.perNumber)
          _buildPerNumberView(theme, colors)
        else
          _buildMatrixView(theme, colors),
      ],
    );
  }

  Widget _buildInfoHeader(ThemeData theme, AppColors colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryIndigo.withValues(alpha: 0.12),
            AppTheme.secondaryViolet.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: theme.colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hafalan Perkalian 1 – 10',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Panel khusus untuk diingat & dibaca santai (bukan latihan soal)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeSwitcher(ThemeData theme, AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTabButton(
              icon: Icons.view_agenda_outlined,
              label: 'Per Angka (1–10)',
              selected: _viewMode == _MemoryViewMode.perNumber,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _viewMode = _MemoryViewMode.perNumber);
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeTabButton(
              icon: Icons.grid_on_rounded,
              label: 'Tabel Matriks 10×10',
              selected: _viewMode == _MemoryViewMode.matrix,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _viewMode = _MemoryViewMode.matrix);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerNumberView(ThemeData theme, AppColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Semua'),
              selected: _selectedBase == null,
              showCheckmark: false,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                setState(() => _selectedBase = null);
              },
            ),
            for (var n = 1; n <= 10; n++)
              ChoiceChip(
                label: Text('× $n'),
                selected: _selectedBase == n,
                showCheckmark: false,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedBase = n);
                },
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (_selectedBase != null)
          _buildSingleTableCard(theme, colors, _selectedBase!)
        else
          _buildAllTablesGrid(theme, colors),
      ],
    );
  }

  Widget _buildSingleTableCard(ThemeData theme, AppColors colors, int base) {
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
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: base > 1
                    ? () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedBase = base - 1);
                      }
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Perkalian sebelumnya',
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Perkalian $base',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '$base × 1 sampai $base × 10',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: base < 10
                    ? () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedBase = base + 1);
                      }
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Perkalian berikutnya',
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 1; i <= 10; i++)
            Container(
              margin: EdgeInsets.only(bottom: i == 10 ? 0 : 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: i.isOdd
                    ? theme.scaffoldBackgroundColor
                    : theme.colorScheme.primary.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$base  ×  $i',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Text(
                    '=',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.mutedText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    constraints: const BoxConstraints(minWidth: 46),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${base * i}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAllTablesGrid(ThemeData theme, AppColors colors) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 420 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 10,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 276,
          ),
          itemBuilder: (context, index) {
            final base = index + 1;
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedBase = base);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Perkalian $base',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.open_in_full_rounded,
                          size: 14,
                          color: colors.mutedText,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (var i = 1; i <= 10; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$base × $i',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              '${base * i}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMatrixView(ThemeData theme, AppColors colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Highlight callout for tapped cell
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$_matrixRow  ×  $_matrixCol  =  ',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  '${_matrixRow * _matrixCol}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Ketuk angka di tabel untuk menyorot perkalian',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedText,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              children: [
                // Header row
                Row(
                  children: [
                    _matrixHeaderCell(theme, colors, '×', isCorner: true),
                    for (var col = 1; col <= 10; col++)
                      _matrixHeaderCell(
                        theme,
                        colors,
                        '$col',
                        highlighted: col == _matrixCol,
                      ),
                  ],
                ),
                for (var row = 1; row <= 10; row++)
                  Row(
                    children: [
                      _matrixHeaderCell(
                        theme,
                        colors,
                        '$row',
                        highlighted: row == _matrixRow,
                      ),
                      for (var col = 1; col <= 10; col++)
                        _buildMatrixValueCell(theme, colors, row, col),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _matrixHeaderCell(
    ThemeData theme,
    AppColors colors,
    String text, {
    bool isCorner = false,
    bool highlighted = false,
  }) {
    return Container(
      width: 34,
      height: 32,
      margin: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        color: isCorner
            ? theme.colorScheme.primary
            : highlighted
                ? theme.colorScheme.primary.withValues(alpha: 0.2)
                : theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(7),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: isCorner
              ? Colors.white
              : highlighted
                  ? theme.colorScheme.primary
                  : colors.mutedText,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _buildMatrixValueCell(
    ThemeData theme,
    AppColors colors,
    int row,
    int col,
  ) {
    final isExact = row == _matrixRow && col == _matrixCol;
    final isLine = row == _matrixRow || col == _matrixCol;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _matrixRow = row;
          _matrixCol = col;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 34,
        height: 32,
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: isExact
              ? theme.colorScheme.primary
              : isLine
                  ? theme.colorScheme.primary.withValues(alpha: 0.1)
                  : theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: isExact
                ? theme.colorScheme.primary
                : colors.cardBorder.withValues(alpha: 0.6),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '${row * col}',
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: isExact ? FontWeight.w800 : FontWeight.w600,
            color: isExact ? Colors.white : theme.colorScheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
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
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? Colors.white : colors.mutedText,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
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
