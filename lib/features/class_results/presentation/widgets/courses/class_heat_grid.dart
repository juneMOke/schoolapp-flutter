import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cases de la carte de chaleur : une colonne par cours, puis la moyenne.
/// Survoler une case éclaire sa ligne et sa colonne.
class ClassHeatGrid extends StatelessWidget {
  final ClassResults results;
  final List<ClassResultsStudent> rows;
  final ValueNotifier<(int, int)?> hover;
  final double column;
  final double rowHeight;
  final double headHeight;

  const ClassHeatGrid({
    super.key,
    required this.results,
    required this.rows,
    required this.hover,
    required this.column,
    required this.rowHeight,
    required this.headHeight,
  });

  @override
  Widget build(BuildContext context) {
    final courses = results.cours;
    final width = column * (courses.length + 1);
    return SizedBox(
      width: width,
      child: Column(
        children: [
          ValueListenableBuilder<(int, int)?>(
            valueListenable: hover,
            builder: (context, at, _) => _head(context, at?.$2),
          ),
          Stack(
            children: [
              // Les deux bandes, sous les cases.
              ValueListenableBuilder<(int, int)?>(
                valueListenable: hover,
                builder: (context, at, _) => at == null
                    ? const SizedBox.shrink()
                    : _bands(width, at.$1, at.$2),
              ),
              Column(
                children: [
                  for (final (i, s) in rows.indexed) _row(context, i, s),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bands(double width, int row, int col) => SizedBox(
    width: width,
    height: rowHeight * rows.length,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: rowHeight * row,
          height: rowHeight,
          child: const ColoredBox(color: AppColors.rcvHeatBand),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          left: column * col,
          width: column,
          child: const ColoredBox(color: AppColors.rcvHeatBand),
        ),
      ],
    ),
  );

  Widget _head(BuildContext context, int? active) {
    final l10n = AppLocalizations.of(context)!;
    final courses = results.cours;
    // Un seul fond derrière les titres : pas de filet clair entre eux.
    return ColoredBox(
      color: AppColors.terreCuite,
      child: Row(
        children: [
          for (var i = 0; i <= courses.length; i++)
            Container(
              width: column,
              height: headHeight,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs / 2,
              ),
              color: i == courses.length || i == active
                  ? AppColors.rcvHeadDark
                  : null,
              child: Tooltip(
                message: i == courses.length
                    ? l10n.rclColAverage
                    : courses[i].libelle,
                child: Text(
                  i == courses.length
                      ? l10n.rcvColAverage
                      : courses[i].libelleCourt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.rdMicro.copyWith(
                    color: AppColors.surfaceRaised,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, int row, ClassResultsStudent s) {
    final seuil = results.entete.seuil;
    return Container(
      height: rowHeight,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.rdRowLine)),
      ),
      child: Row(
        children: [
          for (final (i, c) in results.cours.indexed)
            MouseRegion(
              onEnter: (_) => hover.value = (row, i),
              onExit: (_) {
                if (hover.value == (row, i)) hover.value = null;
              },
              child: SizedBox(
                width: column,
                child: Center(
                  child: ClassHeatCell(
                    student: s.identite.fullName,
                    course: c.libelle,
                    value: s.parCours[c.ligneBaremeId],
                    seuil: seuil,
                    at: (row, i),
                    hover: hover,
                  ),
                ),
              ),
            ),
          SizedBox(
            width: column,
            child: Text(
              ResultsFormat.rate(s.pourcentage, seuil),
              textAlign: TextAlign.center,
              style: AppTypography.resultsBannerControl.copyWith(
                fontWeight: FontWeight.w700,
                color: ClassRankingCells.scoreInk(s.pourcentage, seuil),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Une case : la note du cours sur sa teinte. Survolée elle grandit ; au
/// doigt, une bulle dit l'élève, le cours et la note.
class ClassHeatCell extends StatelessWidget {
  final String student;
  final String course;
  final double? value;
  final int seuil;
  final (int, int) at;
  final ValueListenable<(int, int)?> hover;

  const ClassHeatCell({
    super.key,
    required this.student,
    required this.course,
    required this.value,
    required this.seuil,
    required this.at,
    required this.hover,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (fill, ink) = ClassResultsFormat.heat(value);
    final text = ResultsFormat.rate(value, seuil);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final label = l10n.rclHeatCellLabel(
      student,
      course,
      value == null ? '—' : l10n.rclPercent(text),
    );
    return Tooltip(
      message: label,
      triggerMode: TooltipTriggerMode.tap,
      waitDuration: AppMotion.actionCooldown,
      child: ValueListenableBuilder<(int, int)?>(
        valueListenable: hover,
        builder: (context, active, child) => AnimatedScale(
          scale: active == at && resultsMotion(context)
              ? AppDimensions.rcvHeatScale
              : 1,
          duration: AppMotion.micro,
          child: child,
        ),
        child: Container(
          width: AppDimensions.rcvHeatCellWidth * scale,
          height: AppDimensions.rcvHeatCellHeight * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(
              AppDimensions.rcvHeatCellRadius,
            ),
          ),
          child: ExcludeSemantics(
            child: Text(
              text,
              style: AppTypography.labelMedium.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
