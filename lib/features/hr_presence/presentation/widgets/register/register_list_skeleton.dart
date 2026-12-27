import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_head.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_skeleton.dart';

/// La liste détaillée en train de se lire : l'en-tête en vrai, puis l'agent,
/// le bloc de statut et la justification à venir.
class RegisterListSkeleton extends StatelessWidget {
  final bool stacked;

  const RegisterListSkeleton({super.key, required this.stacked});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
    ),
    child: ClipRRect(
      borderRadius: AppRadius.brCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!stacked) const RegisterListHeader(),
          for (var i = 0; i < AppDimensions.hrPresRegGhostRows; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: stacked ? _stacked() : _columns(),
            ),
          ],
        ],
      ),
    ),
  );

  static const _segment = EteeloSkeletonBox(
    height: AppDimensions.minTouchTarget,
    borderRadius: AppRadius.brMd,
  );

  Widget _stacked() => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [GhostIdentity(), _segment],
  );

  Widget _columns() => const Row(
    spacing: AppSpacing.sm,
    children: [
      Expanded(flex: 5, child: GhostIdentity()),
      SizedBox(width: AppDimensions.hrPresRegStatusColumn, child: _segment),
      Expanded(
        flex: 4,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.6,
          child: EteeloSkeletonBox(height: AppSpacing.md),
        ),
      ),
    ],
  );
}
