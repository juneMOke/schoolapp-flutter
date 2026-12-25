import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/prizes/palmares_prize_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les prix par branche (R7) : le lauréat de chaque cours, tous les ex æquo.
/// Le serveur les décerne à la classe ou au niveau seulement.
class PalmaresBranchPrizes extends StatelessWidget {
  final PalmaresBranches prizes;
  final ValueChanged<PalmaresRankedStudent> onStudent;

  const PalmaresBranchPrizes({
    super.key,
    required this.prizes,
    required this.onStudent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grids = [
      for (final g in prizes.grilles)
        (
          classes: [for (final c in g.classes) c.classe].join(', '),
          won: [
            for (final b in g.branches)
              for (final w in b.laureats) (branch: b.libelle, winner: w),
          ],
        ),
    ].where((g) => g.won.isNotEmpty).toList();
    if (grids.isEmpty) {
      return Text(
        l10n.rpvBranchPrizesNone,
        style: AppTypography.rdCardNote.copyWith(color: AppColors.textMutedAa),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final columns = width >= AppBreakpoints.palmaresPrizeFourMin
            ? 4
            : width >= AppBreakpoints.palmaresPrizeTwoMin
            ? 2
            : 1;
        const gap = AppDimensions.rdFriseGap;
        final cell = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, g) in grids.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.lg),
              if (grids.length > 1) ...[
                Text(
                  g.classes,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (j, w) in g.won.indexed)
                    SizedBox(
                      width: cell,
                      child: ResultsCascade(
                        index: j,
                        child: PalmaresPrizeCard(
                          branch: w.branch,
                          winner: w.winner,
                          onOpen: w.winner.classroomId == null
                              ? null
                              : () => onStudent(w.winner),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
