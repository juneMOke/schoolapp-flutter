import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le bandeau et les panneaux demandent à la liste.
typedef HrDashAsk = ValueChanged<HrRosterQuery>;

/// Les tuiles du bandeau : effectif, enseignants, dossiers à compléter (quand
/// on les connaît) et ancienneté moyenne. De front dès
/// [AppBreakpoints.sideBySideMin] reçus, deux par deux en dessous (une 7″ en
/// paysage comprise).
class HrDashTiles extends StatelessWidget {
  final HrStaffStats stats;
  final double width;

  /// La question de la liste quand c'est elle qui est affichée ; `null` sur la
  /// vue d'ensemble, où aucune tuile n'est « active ».
  final HrRosterQuery? active;
  final HrDashAsk onAsk;

  const HrDashTiles({
    super.key,
    required this.stats,
    required this.width,
    required this.active,
    required this.onAsk,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final short = HrWindow.isNarrow(context);
    final teachersOn = active?.category == HrCategoryKey.teacher;
    final incompleteOn = active?.incompleteOnly ?? false;
    final dossiers = stats.dossiers;
    final average = stats.averageSeniority;
    final tiles = [
      _tile(
        l10n,
        icon: Icons.groups_outlined,
        label: l10n.hrKpiHeadcount,
        accent: AppColors.finDashTileUsd,
        value: BannerTileValue(stats.headcount, _count),
        detail: _sexes(l10n, short: short),
        onTap: () => onAsk(HrRosterQuery.none),
      ),
      _tile(
        l10n,
        icon: Icons.menu_book_outlined,
        label: l10n.hrKpiTeachers,
        accent: AppColors.orDoux,
        value: BannerTileValue(stats.teachers, _count),
        detail: l10n.hrKpiTeachersSubline(
          stats.teacherPercent,
          stats.headcount - stats.teachers,
        ),
        selected: teachersOn,
        onTap: () => onAsk(
          teachersOn
              ? HrRosterQuery.none
              : const HrRosterQuery(category: HrCategoryKey.teacher),
        ),
      ),
      if (dossiers != null)
        _tile(
          l10n,
          icon: Icons.grid_view_rounded,
          label: short ? l10n.hrDashTileFilesShort : l10n.hrDashTileFiles,
          accent: dossiers.incomplete == 0
              ? AppColors.finDashTileCdf
              : AppColors.finDashTrendDownInk,
          value: BannerTileValue(dossiers.incomplete, _count),
          detail: dossiers.incomplete == 0
              ? l10n.hrDashTileFilesNone
              : l10n.hrDashTileFilesSome,
          selected: incompleteOn,
          onTap: () => onAsk(
            incompleteOn
                ? HrRosterQuery.none
                : const HrRosterQuery(incompleteOnly: true),
          ),
        ),
      _tile(
        l10n,
        icon: Icons.schedule_rounded,
        label: short ? l10n.hrDashTileSeniorityShort : l10n.hrKpiSeniority,
        accent: AppColors.finDashTileCdf,
        value: average == null
            ? BannerTileValue(0, (_) => l10n.hrKpiSeniorityEmpty)
            : BannerTileValue(
                average,
                (v) => l10n.hrKpiSeniorityValue(
                  HrPersonnelLabels.decimal(l10n, v.toDouble()),
                ),
              ),
        detail: _dean(l10n),
      ),
    ];
    final arriving = DashboardMotion.of(context).figuresMove;
    final perRow = width >= AppBreakpoints.sideBySideMin ? tiles.length : 2;
    final gap = short ? AppSpacing.sm : AppSpacing.md;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += perRow) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + perRow && j < tiles.length; j++) ...[
                  if (j > i) SizedBox(width: gap),
                  Expanded(
                    child: DashboardArrival(
                      index: j + 1,
                      enabled: arriving,
                      child: tiles[j],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _count(num value) => formatCount(value.round());

  Widget _tile(
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required Color accent,
    required BannerTileValue value,
    required String detail,
    bool selected = false,
    VoidCallback? onTap,
  }) => BannerTile(
    icon: icon,
    label: label,
    accent: accent,
    values: [value],
    detail: detail,
    onTap: onTap,
    headArrow: true,
    pressable: true,
    selected: selected,
    fitLabel: true,
    semanticsLabel: l10n.finDashTileA11y(
      label,
      value.format(value.value),
      detail,
    ),
  );

  /// « 7 femmes · 7 hommes · 2 nouveaux cette année » ; les sexes non
  /// renseignés se disent : la somme doit retomber sur l'effectif.
  String _sexes(AppLocalizations l10n, {required bool short}) {
    final fresh = stats.newThisYear ?? 0;
    return [
      l10n.hrCountWomen(stats.sexes.women),
      l10n.hrCountMen(stats.sexes.men),
      if (stats.sexes.unknown > 0) l10n.hrCountSexUnknown(stats.sexes.unknown),
      if (fresh > 0) short ? l10n.hrDashNewShort(fresh) : l10n.hrDashNew(fresh),
    ].join(' · ');
  }

  String _dean(AppLocalizations l10n) {
    final dean = stats.dean;
    if (dean == null) return l10n.hrKpiSeniorityNone;
    return l10n.hrKpiSeniorityDean(
      // Nom et post-nom : la place manque pour le prénom.
      [dean.lastName, ?dean.middleName].join(' '),
      l10n.hrSeniorityYears(dean.years),
    );
  }
}
