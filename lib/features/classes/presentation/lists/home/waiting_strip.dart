import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « {n} élèves en attente de classe », et la porte de la Répartition.
class WaitingStrip extends StatelessWidget {
  final int count;
  final VoidCallback onOpen;

  const WaitingStrip({super.key, required this.count, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: AppDimensions.clsListMedallion,
          height: AppDimensions.clsListMedallion,
          decoration: const BoxDecoration(
            color: AppColors.clsListWaitingSoft,
            borderRadius: AppRadius.brSm,
          ),
          child: const Icon(
            Icons.person_add_alt,
            size: AppDimensions.hrInsightIconSize,
            color: AppColors.clsListWaitingInk,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.clsListWaitingTitle(count),
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.clsListWaitingBody,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final button = KubaButton(
      label: l10n.clsListOpenDistribution,
      icon: Icons.arrow_forward,
      tone: KubaButtonTone.outline,
      height: AppDimensions.minTouchTarget,
      onPressed: onOpen,
    );
    return EteeloDashedContainer(
      backgroundColor: AppColors.clsListWaitingFill,
      borderColor: AppColors.orDoux,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: ListsEnv.isNarrow(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [text, button],
            )
          : Row(
              spacing: AppSpacing.lg,
              children: [
                Expanded(child: text),
                button,
              ],
            ),
    );
  }
}
