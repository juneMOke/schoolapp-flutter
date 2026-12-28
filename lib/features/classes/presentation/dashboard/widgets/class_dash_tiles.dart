import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cinq tuiles du bandeau ; étroit, « Classes » s'efface (R2).
class ClassDashTiles extends StatelessWidget {
  final ClassDashFigures figures;
  final bool isCurrentYear;

  /// L'effectif de l'an dernier ; `null` : rien à comparer.
  final int? lastYearStudents;
  final VoidCallback onTable;
  final VoidCallback onInactives;

  const ClassDashTiles({
    super.key,
    required this.figures,
    required this.isCurrentYear,
    required this.lastYearStudents,
    required this.onTable,
    required this.onInactives,
  });

  String? _leadNote(AppLocalizations l10n) {
    if (!isCurrentYear) return l10n.clsDashYearClosed;
    final before = lastYearStudents;
    if (before == null) return null;
    final delta = figures.load.total - before;
    if (delta == 0) return l10n.clsDashStable;
    final sign = delta > 0 ? '+' : '−';
    return l10n.clsDashVsLastYear('$sign${formatCount(delta.abs())}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final load = figures.load;
    String share(int part) =>
        l10n.clsDashShareOfActives(ClassDashFigures.percent(part, load.total));
    final lead = ClassDashTile(
      icon: Icons.groups_outlined,
      label: l10n.clsDashActives,
      value: load.total,
      note: _leadNote(l10n),
      lead: true,
      onTap: onTable,
    );
    final girls = ClassDashTile(
      icon: Icons.person_outline,
      label: l10n.clsDashGirls,
      value: load.girls,
      note: share(load.girls),
      ink: AppColors.clsDashBannerGirls,
    );
    final boys = ClassDashTile(
      icon: Icons.person_outline,
      label: l10n.clsDashBoys,
      value: load.boys,
      note: share(load.boys),
      ink: AppColors.clsDashBannerBoys,
    );
    final none = figures.inactive == 0;
    final inactive = ClassDashTile(
      icon: Icons.person_off_outlined,
      label: l10n.clsDashInactives,
      value: figures.inactive,
      note: none ? l10n.clsDashNoInactive : l10n.clsDashSeeStudents,
      ink: AppColors.syncWarningOnDark,
      onTap: none ? null : onInactives,
    );
    final classes = ClassDashTile(
      icon: Icons.grid_view_outlined,
      label: l10n.clsDashClasses,
      value: figures.classCount,
      note: l10n.clsDashInCycles(figures.cycles.length),
      onTap: onTable,
    );
    if (classDashNarrow(context)) {
      return _rows([
        [lead],
        [girls, boys],
        [inactive, null],
      ]);
    }
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth < AppBreakpoints.clsDashTilesOneRowMin
          ? _rows([
              [lead, girls, boys],
              [inactive, classes, null],
            ])
          : _rows([
              [lead, girls, boys, inactive, classes],
            ]),
    );
  }

  static const _leadFlex = 7;
  static const _flex = 6;

  Widget _rows(List<List<Widget?>> rows) {
    final wide = rows.length == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.tight,
      children: [
        for (final row in rows)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.tight,
              children: [
                for (final (i, tile) in row.indexed)
                  Expanded(
                    flex: wide && i == 0 ? _leadFlex : _flex,
                    child: tile ?? const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
