import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_mention_look.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le détail d'un élève : chaque branche sur son maximum, puis le total. La
/// barre s'efface au téléphone. Les branches arrivent l'une après l'autre
/// (M4), rejouées à chaque élève.
class PalmaresSheetTable extends StatelessWidget {
  final Palmares grid;
  final PalmaresEleve student;

  const PalmaresSheetTable({
    super.key,
    required this.grid,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bars = !ResultsSheetFrame.isSheet(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final seuil = grid.entete.seuil;
    final look = palmaresMentionLook(student.mention);
    TextStyle text(Color color, FontWeight weight) =>
        AppTypography.resultsBannerControl.copyWith(
          color: color,
          fontWeight: weight,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    Widget row({
      required Widget name,
      required String points,
      required String percent,
      required TextStyle pointsStyle,
      required TextStyle percentStyle,
      required double height,
      Widget? bar,
    }) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.rdTilePad,
        ),
        child: Row(
          children: [
            Expanded(child: name),
            SizedBox(
              width: AppDimensions.rpvSheetPoints * scale,
              child: Text(points, textAlign: TextAlign.end, style: pointsStyle),
            ),
            if (bars) ...[
              const SizedBox(width: AppSpacing.md),
              SizedBox(width: AppDimensions.rpvSheetBar, child: bar),
            ],
            SizedBox(
              width: AppDimensions.rpvSheetPercent * scale,
              child: Text(
                percent,
                textAlign: TextAlign.end,
                style: percentStyle,
              ),
            ),
          ],
        ),
      ),
    );
    final head = text(AppColors.textOnDark, FontWeight.w600);
    return Container(
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.rdNeutralCell),
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: AppColors.terreCuite,
            child: row(
              name: Text(l10n.rpvColBranch, style: head),
              points: l10n.rpvColPoints,
              percent: '%',
              pointsStyle: head,
              percentStyle: head,
              height: AppDimensions.rpvSheetHead,
            ),
          ),
          for (final (i, b) in grid.branches.indexed)
            EtRiseIn(
              key: ValueKey((student.studentId, b.ligneId)),
              delay: AppMotion.groupStagger * i,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.rdRowLine),
                  ),
                ),
                child: _branch(b, seuil, row, text),
              ),
            ),
          ColoredBox(
            color: AppColors.rpvTotalWash,
            child: row(
              name: Text(
                l10n.rpvColTotal,
                style: text(AppColors.bleuProfond, FontWeight.w700),
              ),
              points: _points(student.total, student.max),
              percent: ResultsFormat.rate(student.pourcentage, seuil),
              pointsStyle: text(AppColors.bleuProfond, FontWeight.w700),
              percentStyle: text(
                student.mention == null ? AppColors.rdLate : look.ink,
                FontWeight.w700,
              ),
              height: AppDimensions.rpvSheetTotal,
              bar: student.nonClasse
                  ? null
                  : Text(
                      ResultsMentionLook.label(l10n, student.mention),
                      style: AppTypography.labelMedium.copyWith(
                        color: look.ink,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _branch(
    PalmaresBranche b,
    int seuil,
    Widget Function({
      required Widget name,
      required String points,
      required String percent,
      required TextStyle pointsStyle,
      required TextStyle percentStyle,
      required double height,
      Widget? bar,
    })
    row,
    TextStyle Function(Color, FontWeight) text,
  ) {
    final cell = student.caseOf(b.ligneId);
    final pct = cell.pourcentage;
    final tone = resultsRateTone(pct, seuil);
    return row(
      name: Text(
        b.libelle,
        style: text(AppColors.textPrimary, FontWeight.w500),
      ),
      points: cell.counted
          ? _points(cell.total, cell.max ?? b.max)
          : PalmaresFormat.dash,
      percent: ResultsFormat.rate(pct, seuil),
      pointsStyle: text(AppColors.textPrimary, FontWeight.w500),
      percentStyle: text(tone, FontWeight.w700),
      height: AppDimensions.rpvSheetRow,
      bar: ResultsGauge(percent: pct, color: tone),
    );
  }

  static String _points(double? total, double? max) => total == null
      ? PalmaresFormat.dash
      : max == null
      ? PalmaresFormat.score(total)
      : '${PalmaresFormat.score(total)} / ${PalmaresFormat.score(max)}';
}
