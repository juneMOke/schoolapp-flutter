import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_columns.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le tableau pendant la lecture du mois : ses colonnes sont déjà nommées,
/// huit lignes fantômes tiennent la place des agents.
class RecapSkeleton extends StatelessWidget {
  final bool stacked;

  /// Les colonnes d'argent : pour qui lit la paie, le mois les rendra.
  final bool money;

  const RecapSkeleton({super.key, required this.stacked, required this.money});

  static const _rows = 8;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: AppLocalizations.of(context)!.hrPresRecapLoading,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!stacked) RecapTableHeader(money: money, waiting: true),
          for (var i = 0; i < _rows; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: RecapColumns.padding.add(
                const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              child: stacked ? _agent() : _columns(),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _columns() => RecapColumns(
    agent: _agent(),
    presence: const EteeloSkeletonBox(
      baseColor: AppColors.papier,
      height: AppSpacing.md,
    ),
    absences: const EteeloSkeletonBox(
      baseColor: AppColors.papier,
      width: AppDimensions.hrPresRecapBarWidth,
      height: AppSpacing.xl,
      borderRadius: AppRadius.brPill,
    ),
    figures: [
      for (var i = 0; i < (money ? 3 : 1); i++)
        const EteeloSkeletonBox(
          baseColor: AppColors.papier,
          width: AppDimensions.hrPresRecapBarWidth,
          height: AppSpacing.md,
        ),
    ],
    eye: const Center(
      child: EteeloSkeletonBox(
        baseColor: AppColors.papier,
        width: AppDimensions.rowEyeSquare,
        height: AppDimensions.rowEyeSquare,
      ),
    ),
  );

  static Widget _agent() => const Row(
    spacing: AppSpacing.sm,
    children: [
      EteeloSkeletonBox(
        baseColor: AppColors.papier,
        width: AppDimensions.hrPresRecapAvatar,
        height: AppDimensions.hrPresRecapAvatar,
        borderRadius: AppRadius.brPill,
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.tight,
          children: [
            EteeloSkeletonBox(
              baseColor: AppColors.papier,
              height: AppSpacing.md,
            ),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.5,
              child: EteeloSkeletonBox(
                baseColor: AppColors.papier,
                height: AppSpacing.sm,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
