import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le prix d'une branche (R7) : le lauréat, sa classe et sa note. La carte se
/// soulève au survol (M5) ; elle ouvre le détail de l'élève.
class PalmaresPrizeCard extends StatelessWidget {
  final String branch;
  final PalmaresRankedStudent winner;
  final VoidCallback? onOpen;

  const PalmaresPrizeCard({
    super.key,
    required this.branch,
    required this.winner,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final percent = '${ResultsFormat.whole(winner.pourcentage)}%';
    final scaled = MediaQuery.textScalerOf(context).scale(1) > 1;
    return ResultsLift(
      radius: AppDimensions.rdTilePad,
      rise: AppDimensions.rpvPrizeLift,
      child: Semantics(
        button: onOpen != null,
        excludeSemantics: true,
        onTap: onOpen,
        label: l10n.rpvPrizeRow(
          branch,
          winner.eleve.fullName,
          winner.classe ?? '—',
          percent,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.rpvHeadWash, AppColors.surfaceRaised],
              ),
              borderRadius: AppRadius.brLg,
              border: Border.all(color: AppColors.rdNeutralSoft),
            ),
            child: InkWell(
              borderRadius: AppRadius.brLg,
              onTap: onOpen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.rpvPrizeCard,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.rdTilePad,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      ClassStudentAvatar(
                        identity: winner.eleve,
                        size: AppDimensions.rpvPrizeAvatar,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: _texts(scaled)),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        percent,
                        style: AppTypography.rdTab.copyWith(
                          fontSize: AppTypography.titleLarge.fontSize,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rdAlmostInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _texts(bool scaled) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        branch,
        maxLines: scaled ? 2 : 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.rdAlmostInk,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
      Text(
        winner.eleve.fullName,
        maxLines: scaled ? 2 : 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.titleSmall.copyWith(
          color: AppColors.bleuProfond,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
      if (winner.classe case final classe?)
        Text(
          classe,
          style: AppTypography.rdMicro.copyWith(color: AppColors.textMutedAa),
        ),
    ],
  );
}
