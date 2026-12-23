import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_row_frame.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_rubrique.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_zone_rows.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_percent_meter.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _padding = EdgeInsets.only(
  left: AppSpacing.xs,
  right: AppDimensions.coteGridEdge,
);

/// La colonne de droite : le total de la portée, ligne par ligne.
class CoteGridTotalZone extends StatelessWidget {
  final CoteGridContext grid;

  const CoteGridTotalZone({super.key, required this.grid});

  @override
  Widget build(BuildContext context) {
    final heights = grid.heights;
    return CoteStudentBuilder(
      studentId: grid.studentId,
      builder: (context, state) {
        final calc = state.calcs[grid.studentId]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: grid.rowsTop),
            for (final row in grid.rows)
              coteRowReveal(row, switch (row) {
                final CoteRubriqueRow r => CoteRubriqueStrip(
                  row: r,
                  grid: grid,
                  child: r.showsSum ? _bandTotal(calc, r) : null,
                ),
                final CoteCourseRow r => _courseTotal(calc, r),
              }),
            Container(
              height: heights.maxima,
              color: AppColors.blancCasse,
              padding: _padding,
              alignment: Alignment.centerRight,
              child: Text(
                formatCentis(calc.maxScope),
                maxLines: 1,
                style: coteFigureStyle(
                  AppColors.textMutedAa,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            _grandTotal(AppLocalizations.of(context)!, calc),
            if (grid.showsGroups)
              Container(height: heights.percent, color: AppColors.bleuArdoise),
          ],
        );
      },
    );
  }

  Widget _bandTotal(CoteEleveCalc calc, CoteRubriqueRow row) {
    var total = 0, filled = 0, scope = 0;
    for (final cours in row.rubrique.allCours) {
      final part = calc.cours[cours.coursId];
      if (part == null) continue;
      total += part.total;
      filled += part.maxFilled;
      scope += part.maxScope;
    }
    return Container(
      padding: _padding,
      alignment: Alignment.centerRight,
      child: CoteTotalValue(
        obtained: formatCentis(total),
        max: formatCentis(scope),
        percent: roundedPercent(total, filled),
        obtainedInk: row.tone.ink,
        percentInk: cotePercentInk(total, filled),
        band: true,
        dense: grid.metrics.dense,
      ),
    );
  }

  Widget _courseTotal(CoteEleveCalc calc, CoteCourseRow row) {
    final part = calc.cours[row.cours.coursId];
    return CoteCourseRowFrame(
      row: row,
      grid: grid,
      padding: _padding,
      alignment: Alignment.centerRight,
      child: CoteTotalValue(
        obtained: formatCentis(part?.total ?? 0),
        max: formatCentis(part?.maxScope ?? 0),
        percent: part?.pct,
        percentInk: part == null
            ? null
            : cotePercentInk(part.total, part.maxFilled),
        dense: grid.metrics.dense,
      ),
    );
  }

  Widget _grandTotal(AppLocalizations l10n, CoteEleveCalc calc) {
    final percent = calc.pct;
    return Container(
      height: grid.heights.total,
      color: AppColors.bleuProfond,
      padding: _padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              formatCentis(calc.total),
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: coteDarkRowStyle().copyWith(
                fontSize: AppDimensions.coteGrandTotalSize,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: const BoxDecoration(
              color: AppColors.orDoux,
              borderRadius: AppRadius.brPill,
            ),
            child: Text(
              percent == null ? '—' : l10n.cotePercent(percent),
              maxLines: 1,
              style: coteFigureStyle(
                AppColors.bleuProfond,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
