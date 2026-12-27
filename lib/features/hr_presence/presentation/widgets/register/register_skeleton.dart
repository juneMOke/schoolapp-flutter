import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_skeleton.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le registre en train de se lire, à la forme de l'affichage choisi : la file
/// a ses deux panneaux (ses onglets quand la page est étroite), la liste son
/// en-tête et ses trois colonnes.
class RegisterSkeleton extends StatelessWidget {
  final double width;
  final bool list;

  const RegisterSkeleton({super.key, required this.width, required this.list});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: AppLocalizations.of(context)!.hrPresRegLoading,
    child: ExcludeSemantics(
      child: list
          ? RegisterListSkeleton(
              stacked: width < AppBreakpoints.hrRegisterPhoneMax,
            )
          : _arrivals(context),
    ),
  );

  Widget _arrivals(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = width < AppBreakpoints.hrRegisterPhoneMax;
    final toMark = RegisterPanel(
      icon: Icons.front_hand_outlined,
      title: l10n.hrPresRegToMark,
      count: null,
      color: AppColors.presenceMarkNone,
      soft: AppColors.presenceMarkNoneSoft,
      child: Column(
        children: [
          for (var i = 0; i < AppDimensions.hrPresRegGhostRows; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _GhostToMark(compact: compact),
          ],
        ],
      ),
    );
    if (width < AppBreakpoints.hrRegisterTwoColumnsMin) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          const EteeloSkeletonBox(
            width: AppDimensions.hrPresRegStatusColumn,
            height: AppDimensions.minTouchTarget,
            borderRadius: AppRadius.brMd,
          ),
          toMark,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.gridGap,
      children: [
        Expanded(flex: 10, child: toMark),
        Expanded(
          flex: 11,
          child: RegisterPanel(
            icon: Icons.login_rounded,
            title: l10n.hrPresRegArrived,
            count: null,
            color: AppColors.presenceMarkPresent,
            soft: AppColors.presenceMarkPresentSoft,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  for (var i = 0; i < AppDimensions.hrPresRegGhostArrivals; i++)
                    const _GhostArrival(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Un nom et sa fonction, à venir.
class GhostIdentity extends StatelessWidget {
  final double avatar;

  const GhostIdentity({super.key, this.avatar = AppDimensions.hrPresRegAvatar});

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.md,
    children: [
      EteeloSkeletonBox(
        width: avatar,
        height: avatar,
        borderRadius: AppRadius.brPill,
      ),
      const Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.tight,
          children: [
            FractionallySizedBox(
              widthFactor: 0.8,
              child: EteeloSkeletonBox(height: AppSpacing.md),
            ),
            FractionallySizedBox(
              widthFactor: 0.5,
              child: EteeloSkeletonBox(height: AppSpacing.sm),
            ),
          ],
        ),
      ),
    ],
  );
}

class _GhostToMark extends StatelessWidget {
  final bool compact;

  const _GhostToMark({required this.compact});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? AppSpacing.md : AppSpacing.lg,
      vertical: AppSpacing.sm,
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: GhostIdentity(
            avatar: compact
                ? AppDimensions.hrPresRegAvatarSmall
                : AppDimensions.hrPresRegAvatar,
          ),
        ),
        for (final width in [
          compact
              ? AppDimensions.minTouchTarget
              : AppDimensions.hrPresRegGhostButton,
          AppDimensions.hrPresRegGhostButton,
        ])
          EteeloSkeletonBox(
            width: width,
            height: AppDimensions.minTouchTarget,
            borderRadius: AppRadius.brMd,
          ),
      ],
    ),
  );
}

class _GhostArrival extends StatelessWidget {
  const _GhostArrival();

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.sm,
    children: [
      const EteeloSkeletonBox(
        width: AppDimensions.hrPresRegHourWidth,
        height: AppSpacing.lg,
      ),
      const EteeloSkeletonBox(
        width: AppDimensions.hrPresRegDot,
        height: AppDimensions.hrPresRegDot,
        borderRadius: AppRadius.brPill,
      ),
      Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            spacing: AppSpacing.lg,
            children: [
              Expanded(
                child: GhostIdentity(
                  avatar: AppDimensions.hrPresRegAvatarSmall,
                ),
              ),
              EteeloSkeletonBox(
                width: AppDimensions.hrPresRegAvatarSmall,
                height: AppDimensions.hrPresRegAvatarSmall,
              ),
              EteeloSkeletonBox(
                width: AppDimensions.hrPresRegAvatarSmall,
                height: AppDimensions.hrPresRegAvatarSmall,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
