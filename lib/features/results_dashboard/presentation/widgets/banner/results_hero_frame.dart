import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le cadre des bandeaux v2 de Résultats : le titre à gauche, les boutons à
/// droite (dessous au téléphone), puis les blocs de la page.
class ResultsHeroFrame extends StatelessWidget {
  final Widget head;
  final List<Widget> actions;

  /// Au téléphone, les boutons prennent toute la largeur, l'un sous l'autre.
  final bool stackActions;
  final List<Widget> blocks;

  /// La largeur sous laquelle les boutons passent sous le titre.
  final double inlineMin;

  const ResultsHeroFrame({
    super.key,
    required this.head,
    required this.blocks,
    this.actions = const [],
    this.stackActions = false,
    this.inlineMin = 0,
  });

  /// La disposition étroite se mesure sur la fenêtre (spec §04.1).
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return EtRiseIn(
      duration: AppMotion.emphasis,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: AppRadius.brCard,
          boxShadow: AppElevation.shadowRaised,
        ),
        child: KubaBanner(
          stripe: false,
          goldFilet: true,
          side: narrow ? AppSpacing.lg : AppDimensions.rdSide,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppDimensions.rdHeroTop),
              LayoutBuilder(
                builder: (context, constraints) =>
                    _top(narrow || constraints.maxWidth < inlineMin, narrow),
              ),
              for (final block in blocks) ...[
                const SizedBox(height: AppDimensions.rdHeroGap - 1),
                block,
              ],
              const SizedBox(height: AppSpacing.xs / 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _top(bool below, bool narrow) => below
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              if (stackActions && narrow)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: actions,
                )
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: actions,
                ),
            ],
          ],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: head),
            const SizedBox(width: AppSpacing.lg),
            for (final (i, action) in actions.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              action,
            ],
          ],
        );
}

/// Le titre d'un bandeau : sur-titre or, titre à empattement, une phrase.
class ResultsHeroHead extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String status;

  const ResultsHeroHead({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.status,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        style: AppTypography.resultsBannerControl.copyWith(
          color: AppColors.orDoux,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Semantics(
        header: true,
        child: Text(
          title,
          style:
              (ResultsHeroFrame.isNarrow(context)
                      ? AppTypography.rdHeroTitleCompact
                      : AppTypography.rdHeroTitle)
                  .copyWith(color: AppColors.kubaBannerOn),
        ),
      ),
      if (status.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          status,
          style: AppTypography.resultsBannerText.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
      ],
    ],
  );
}
