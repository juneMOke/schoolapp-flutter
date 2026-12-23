import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_medal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'élève en tête de sa fiche : photo cerclée de son rang, nom, pastilles
/// et l'anneau de sa moyenne.
class ClassSheetStudent extends StatelessWidget {
  final ClassResultsIdentity identity;
  final ClassResultsHeader? header;
  final ClassResultsStudent? student;
  final ClassResultsSheet? sheet;

  const ClassSheetStudent({
    super.key,
    required this.identity,
    required this.header,
    required this.student,
    required this.sheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seuil = header?.seuil ?? 50;
    final eleve = sheet?.eleve;
    final unranked = student?.nonClasse ?? eleve?.nonClasse ?? false;
    final percent = student?.pourcentage ?? eleve?.pourcentage;
    final place = student?.place ?? eleve?.place;
    final mention = student?.mention ?? eleve?.mention;
    final evolution = student?.evolution ?? eleve?.evolution;
    final since = header?.comparaison?.code;
    final moves = evolution?.deltaPlaces ?? 0;
    final ring = ResultsMedal.colorsOf(unranked ? 0 : place ?? 0);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.rdPodiumRing),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors:
                  ring ??
                  const [
                    AppColors.resultsBannerLine,
                    AppColors.resultsBannerLine,
                  ],
            ),
          ),
          child: ClassStudentAvatar(
            identity: identity,
            size: AppDimensions.rcvSheetAvatar - 2 * AppDimensions.rdPodiumRing,
          ),
        ),
        const SizedBox(width: AppDimensions.rdTilePad),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  identity.fullName,
                  style: AppTypography.rdSerif.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if (unranked)
                    _Pill(text: l10n.rclUnranked)
                  else if (place != null)
                    _Pill(
                      text: l10n.rcvSheetRank(
                        place,
                        eleve?.classes ?? header?.elevesClasses ?? 0,
                      ),
                    ),
                  if (!unranked && mention != null)
                    _Pill(
                      text: ResultsMentionLook.label(l10n, mention),
                      ink: AppColors.rcvMentionInk,
                      fill: AppColors.rcvMentionVeil,
                    ),
                  if (!unranked && moves != 0 && since != null)
                    _Pill(
                      text:
                          '${moves > 0 ? '▲' : '▼'} '
                          '${l10n.rcvSheetMove(moves.abs(), since)}',
                      ink: moves > 0
                          ? AppColors.rdTileUp
                          : AppColors.resultsBannerDanger,
                    ),
                ],
              ),
            ],
          ),
        ),
        if (!unranked && percent != null) ...[
          const SizedBox(width: AppSpacing.md),
          SizedBox.square(
            dimension: AppDimensions.rcvSheetRing,
            child: CustomPaint(
              painter: ResultsRingPainter(
                fraction: percent / 100,
                color: resultsRateTone(percent, seuil),
                stroke: AppDimensions.rdRingDialogStroke,
                track: AppColors.rdTileTrack,
              ),
              child: Center(
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    '${ClassRankingCells.whole(percent, seuil)}%',
                    style: AppTypography.rdFriseValue.copyWith(
                      fontSize: AppTypography.titleMedium.fontSize! + 1,
                      color: AppColors.kubaBannerOn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color ink;
  final Color fill;

  const _Pill({
    required this.text,
    this.ink = AppColors.kubaBannerOn,
    this.fill = AppColors.rdTileTrack,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.rdFriseGap,
        vertical: AppSpacing.xs / 2 + 1,
      ),
      child: Text(
        text,
        style: AppTypography.labelMedium.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    ),
  );
}
