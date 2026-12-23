import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_tile.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_courses.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_periods.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps de la fiche : trois chiffres, les périodes, les cours.
class ClassSheetBody extends StatelessWidget {
  final ClassResultsSheet sheet;

  const ClassSheetBody({super.key, required this.sheet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final eleve = sheet.eleve;
    if (eleve.nonClasse) return _unranked(l10n);
    final seuil = sheet.entete.seuil;
    final since = sheet.entete.comparaison?.code;
    String points(double? v) {
      if (v == null) return '—';
      final p = ResultsFormat.deltaPoints(v);
      return l10n.rtbDeltaPts(p > 0 ? '+$p' : '$p');
    }

    Color sign(double? v) => v == null || v.round() == 0
        ? AppColors.textSecondary
        : v < 0
        ? AppColors.rdLateInk
        : AppColors.rdReadyInk;
    final delta = eleve.evolution?.deltaPts;
    final tiles = [
      ClassSheetTile(
        label: l10n.rcvSheetAverage,
        value: eleve.pourcentage == null
            ? '—'
            : l10n.rclPercent(
                ClassRankingCells.whole(eleve.pourcentage, seuil),
              ),
        ink: eleve.pourcentage == null
            ? AppColors.textSecondary
            : resultsRateInk(eleve.pourcentage!, seuil),
      ),
      ClassSheetTile(
        label: l10n.rclSheetGap,
        value: points(eleve.ecartClasse),
        ink: sign(eleve.ecartClasse),
      ),
      ClassSheetTile(
        label: since == null ? l10n.rcvNoComparison : l10n.rcvSheetSince(since),
        value: points(delta),
        ink: sign(delta),
      ),
    ];
    const gap = SizedBox(height: AppSpacing.md);
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtRiseIn(
          delay: AppMotion.panelStep,
          child: ClassSheetPeriods(sheet: sheet),
        ),
        gap,
        EtRiseIn(
          delay: AppMotion.panelStep * 2,
          child: ClassSheetStrengths(sheet: sheet),
        ),
      ],
    );
    final courses = EtRiseIn(
      delay: AppMotion.panelStep * 3,
      child: ClassSheetCourses(sheet: sheet),
    );
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [for (final t in tiles) Expanded(child: t)],
            ),
          ),
          gap,
          if (constraints.maxWidth >= AppBreakpoints.classSheetColumnsMin)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: courses),
              ],
            )
          else ...[
            left,
            gap,
            courses,
          ],
        ],
      ),
    );
  }

  Widget _unranked(AppLocalizations l10n) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.rdLockSoft,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.rdLockLine),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppDimensions.rdTilePad),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: AppDimensions.rdMedallionIcon,
            color: AppColors.rdLockInk,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.rcvSheetUnranked,
              style: AppTypography.resultsBannerText.copyWith(
                color: AppColors.rdLockInk,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// L'encre d'un pourcentage en texte : plus soutenue que la teinte des
/// barres, pour rester lisible sur le blanc.
Color resultsRateInk(double value, int seuil) => value < seuil
    ? AppColors.rdLateInk
    : value >= seuil + 20
    ? AppColors.rdReadyInk
    : AppColors.rdAlmostInk;
