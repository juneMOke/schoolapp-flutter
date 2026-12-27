import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';

/// Le chargement d'une page : ses blocs en fantômes, deux par rangée, puis un
/// bloc sur toute la largeur quand [wide] (l'évolution, le rapport du jour).
class TreasuryBlocksSkeleton extends StatelessWidget {
  final int rows;
  final bool wide;
  final String semanticsLabel;

  const TreasuryBlocksSkeleton({
    super.key,
    this.rows = 1,
    this.wide = false,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) const SizedBox(height: AppSpacing.lg),
          const Row(
            children: [
              Expanded(child: _Block()),
              SizedBox(width: AppSpacing.lg),
              Expanded(child: _Block()),
            ],
          ),
        ],
        if (wide) ...[
          if (rows > 0) const SizedBox(height: AppSpacing.lg),
          const _Block(),
        ],
      ],
    ),
  );
}

/// Une carte : son icône et son titre, un chiffre, deux lignes.
class _Block extends StatelessWidget {
  const _Block();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppDimensions.treasuryPanelRadius),
      border: Border.all(color: AppColors.border),
      boxShadow: TreasuryTones.cardShadow,
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            EteeloSkeletonBox(
              width: AppDimensions.treasurySkeletonIcon,
              height: AppDimensions.treasurySkeletonIcon,
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(child: _Line(share: 0.45)),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        _Line(share: 0.62, height: AppDimensions.treasurySkeletonFigure),
        SizedBox(height: AppSpacing.md),
        _Line(share: 0.86),
        SizedBox(height: AppSpacing.md),
        _Line(share: 0.7),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  final double share;
  final double height;

  const _Line({
    required this.share,
    this.height = AppDimensions.treasurySkeletonLine,
  });

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: share,
    alignment: AlignmentDirectional.centerStart,
    child: EteeloSkeletonBox(height: height),
  );
}
