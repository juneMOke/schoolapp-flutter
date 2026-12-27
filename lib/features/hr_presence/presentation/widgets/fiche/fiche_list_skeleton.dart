import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste pendant sa lecture : l'en-tête et le pied crème, sept lignes
/// fantômes entre les deux.
class FicheListSkeleton extends StatelessWidget {
  final bool narrow;

  const FicheListSkeleton({super.key, required this.narrow});

  static const _rows = 7;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: AppLocalizations.of(context)!.hrPresenceProfilesLoading,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ColoredBox(
            color: AppColors.papier,
            child: SizedBox(height: AppSpacing.xl),
          ),
          for (var i = 0; i < _rows; i++) ...[
            const Divider(height: 1, color: AppColors.border),
            _row(),
          ],
          const Divider(height: 1, color: AppColors.border),
          _foot(),
        ],
      ),
    ),
  );

  Widget _row() => Container(
    height: AppDimensions.hrPresFileRowMin,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    child: Row(
      spacing: AppSpacing.xl,
      children: [
        const Expanded(flex: 32, child: _bar),
        if (!narrow) ...[
          const Expanded(flex: 22, child: _bar),
          const Expanded(flex: 16, child: _bar),
          const Expanded(flex: 16, child: _bar),
        ],
        const Expanded(flex: 13, child: _bar),
      ],
    ),
  );

  static const _bar = EteeloSkeletonBox(
    height: AppSpacing.md,
    baseColor: AppColors.papier,
  );

  Widget _foot() => Container(
    color: AppColors.papier,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: const Row(
      spacing: AppSpacing.sm,
      children: [
        EteeloSkeletonBox(
          width: AppDimensions.hrPresRecapBarWidth,
          height: AppSpacing.md,
        ),
        Spacer(),
        _square,
        _square,
        _square,
      ],
    ),
  );

  static const _square = EteeloSkeletonBox(
    width: AppDimensions.rowEyeSquare,
    height: AppDimensions.rowEyeSquare,
  );
}
