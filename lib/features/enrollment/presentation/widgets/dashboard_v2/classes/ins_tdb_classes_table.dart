import 'dart:math' as math;

import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart' as tokens;
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_cells.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_cycle_block.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_row_layout.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau de l'effectif par classe : en-tête, un bloc par cycle, les
/// non-affectés en dernier, puis « Total école » (R6). Sous sa largeur
/// minimale, il défile de côté.
class InsTdbClassesTable extends StatelessWidget {
  final EnrollmentClassesTable table;
  final InsTdbRowLayout layout;
  final Set<String> openCycles;
  final ValueChanged<String> onToggle;
  final ValueChanged<ClassRow> onClass;

  const InsTdbClassesTable({
    super.key,
    required this.table,
    required this.layout,
    required this.openCycles,
    required this.onToggle,
    required this.onClass,
  });

  static int _max(Iterable<RowCounts> rows) =>
      rows.fold(0, (m, c) => math.max(m, math.max(c.girls, c.boys)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unassigned = table.unassigned;
    // Les cycles entre eux, les classes entre elles : une classe de 20
    // n'a pas la barre d'un cycle de 200.
    final cycleScale = _max([
      for (final c in table.cycles) c.totals,
      ?unassigned,
    ]);
    final classScale = _max([
      for (final c in table.cycles)
        for (final k in c.classes) k.counts,
    ]);
    Widget body(InsTdbRowLayout layout) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(layout: layout),
        const Divider(height: AppSpacing.md),
        // À l'arrivée (M1), les lignes entrent l'une après l'autre.
        for (final (rank, cycle) in table.cycles.indexed) ...[
          DashboardArrival(
            key: ValueKey(cycle.cycleId),
            index: rank,
            child: InsTdbCycleBlock(
              layout: layout,
              tone: cycleColorForCode(cycle.code ?? ''),
              label: cycle.label,
              meta: layout.compact
                  ? l10n.insTdbCycleClasses(cycle.classCount)
                  : l10n.insTdbCycleMeta(
                      l10n.insTdbCycleClasses(cycle.classCount),
                      cycle.percentOfSchool,
                    ),
              totals: cycle.totals,
              classes: cycle.classes,
              open: openCycles.contains(cycle.cycleId),
              cycleScale: cycleScale,
              classScale: classScale,
              onToggle: () => onToggle(cycle.cycleId),
              onClass: onClass,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (unassigned != null) ...[
          DashboardArrival(
            index: table.cycles.length,
            child: InsTdbCycleBlock(
              layout: layout,
              tone: AppColors.textMuted,
              label: l10n.insTdbUnassigned,
              meta: l10n.insTdbUnassignedHint,
              totals: unassigned,
              classes: const [],
              open: false,
              cycleScale: cycleScale,
              classScale: classScale,
              onToggle: null,
              onClass: onClass,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        DashboardArrival(
          index: table.cycles.length + (unassigned == null ? 0 : 1),
          child: _SchoolTotal(layout: layout, counts: table.school),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= layout.minWidth) {
          return body(layout.fitted(constraints.maxWidth));
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: layout.minWidth, child: body(layout)),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final InsTdbRowLayout layout;
  const _Header({required this.layout});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    TextStyle style(Color color) => AppTextStyles.caption.copyWith(
      color: color,
      fontWeight: FontWeight.w600,
    );
    // Un en-tête rétrécit plutôt que d'être rogné (« Garçons » à 360).
    Widget text(String s, Color color) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(s, maxLines: 1, softWrap: false, style: style(color)),
    );
    return layout.row(
      label: Text(
        layout.compact
            ? l10n.insTdbColCycleClassShort
            : l10n.insTdbColCycleClass,
        style: style(AppColors.textSecondary),
      ),
      mirror: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: text(l10n.insTdbColGirls, insTdbGirlsColor)),
          Expanded(child: text(l10n.insTdbColBoys, insTdbBoysColor)),
        ],
      ),
      counts: [
        for (final c in layout.shown)
          text(c.label(l10n), AppColors.textSecondary),
      ],
    );
  }
}

/// « Total école », bleu profond (R6).
class _SchoolTotal extends StatelessWidget {
  final InsTdbRowLayout layout;
  final RowCounts counts;
  const _SchoolTotal({required this.layout, required this.counts});

  static int _percent(int part, int total) =>
      total == 0 ? 0 : (part * 100 / total).round();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final girls = formatCount(counts.girls);
    final boys = formatCount(counts.boys);
    TextStyle on(Color color) => AppTextStyles.bodyStrong.copyWith(
      color: color,
      fontSize: AppDimensions.insTdbPointText,
      fontFeatures: AppTextStyles.tabularFigures,
    );
    Widget half(String s, Color color) => Expanded(
      child: Text(
        s,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.fade,
        textAlign: TextAlign.center,
        style: on(color),
      ),
    );
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.bleuProfond,
        borderRadius: AppRadius.brMd,
      ),
      child: layout.row(
        label: Text(
          layout.compact ? l10n.insTdbSchoolTotalShort : l10n.insTdbSchoolTotal,
          style: AppTextStyles.bodyStrong.copyWith(
            color: AppColors.surfaceRaised,
          ),
        ),
        mirror: Row(
          children: [
            half(
              layout.compact
                  ? girls
                  : l10n.insTdbSchoolGirls(
                      girls,
                      _percent(counts.girls, counts.total),
                    ),
              tokens.AppColors.enrollmentBannerGaugeGirls,
            ),
            half(
              layout.compact
                  ? boys
                  : l10n.insTdbSchoolBoys(
                      boys,
                      _percent(counts.boys, counts.total),
                    ),
              tokens.AppColors.enrollmentBannerGaugeNew,
            ),
          ],
        ),
        counts: [
          for (final c in layout.shown)
            Text(
              c.valueOf(counts) == 0
                  ? l10n.insTdbNone
                  : formatCount(c.valueOf(counts) ?? 0),
              maxLines: 1,
              softWrap: false,
              style: on(AppColors.surfaceRaised).copyWith(
                fontSize: c == InsTdbCountColumn.total
                    ? AppDimensions.insTdbCycleTotal
                    : AppDimensions.insTdbCellNumber,
              ),
            ),
        ],
      ),
    );
  }
}
