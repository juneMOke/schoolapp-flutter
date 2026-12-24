import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le titre de la liste, sur son lavis doré.
class PalmaresProclamationHead extends StatelessWidget {
  final PalmaresClassBlock block;
  final String step;

  const PalmaresProclamationHead({
    super.key,
    required this.block,
    required this.step,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.rpvHeadWash, AppColors.surfaceRaised],
        ),
        border: Border(bottom: BorderSide(color: AppColors.rdRowLine)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResultsHeroFrame.isNarrow(context)
              ? AppDimensions.rdTilePad
              : AppSpacing.lg + AppSpacing.xs,
          vertical: AppDimensions.rdTabPad,
        ),
        child: Row(
          children: [
            Container(
              width: AppDimensions.rpvMedallion,
              height: AppDimensions.rpvMedallion,
              decoration: const BoxDecoration(
                color: AppColors.rpvGoldSoft,
                borderRadius: AppRadius.brMd,
              ),
              child: const Icon(
                Icons.workspace_premium_outlined,
                size: AppDimensions.rpvMedallionIcon,
                color: AppColors.rdAlmostInk,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.rpvListTitle(block.classe),
                      style: AppTypography.rdSerif.copyWith(
                        fontSize: AppTypography.titleLarge.fontSize! + 1,
                        color: AppColors.bleuProfond,
                      ),
                    ),
                  ),
                  Text(
                    l10n.rpvListText(
                      [?block.niveau, step].join(' · '),
                      block.elevesClasses,
                    ),
                    style: AppTypography.rdCardNote.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
