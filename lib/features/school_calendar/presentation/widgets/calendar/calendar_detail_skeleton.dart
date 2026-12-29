import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// L'attente d'un calendrier : la place du bandeau, de la barre d'outils et
/// de la vue.
class CalendarDetailSkeleton extends StatelessWidget {
  final String semanticsLabel;

  const CalendarDetailSkeleton({super.key, required this.semanticsLabel});

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel,
    liveRegion: true,
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          EteeloSkeletonBox(
            height: AppDimensions.agdYearSkeletonHero,
            borderRadius: AppRadius.brCard,
          ),
          _ToolsSkeleton(),
          EteeloSkeletonBox(
            height: AppDimensions.agdYearSkeletonView,
            borderRadius: AppRadius.brCard,
          ),
        ],
      ),
    ),
  );
}

/// Une carte blanche à deux lignes, puis quatre pastilles.
class _ToolsSkeleton extends StatelessWidget {
  const _ToolsSkeleton();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppDimensions.agdYearToolsRadius),
      border: Border.all(color: AppColors.border),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        FractionallySizedBox(
          widthFactor: AppDimensions.agdYearSkeletonShort,
          child: EteeloSkeletonBox(height: AppSpacing.sm),
        ),
        FractionallySizedBox(
          widthFactor: AppDimensions.agdYearSkeletonLong,
          child: EteeloSkeletonBox(height: AppSpacing.sm),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _PillSkeleton(),
            _PillSkeleton(),
            _PillSkeleton(),
            _PillSkeleton(),
          ],
        ),
      ],
    ),
  );
}

class _PillSkeleton extends StatelessWidget {
  const _PillSkeleton();

  @override
  Widget build(BuildContext context) => const EteeloSkeletonBox(
    width: AppDimensions.agdYearSkeletonPill,
    height: AppSpacing.xl,
    borderRadius: AppRadius.brPill,
  );
}
