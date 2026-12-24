import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// L'étape choisie est clôturée (R3) : les notes sont verrouillées ; la
/// direction la rouvre depuis le tableau de bord (I13).
class CoteClosedBanner extends StatelessWidget {
  /// « 1ère période ».
  final String stepName;

  const CoteClosedBanner({super.key, required this.stepName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lead = Row(
      children: [
        const Icon(
          Icons.lock_outline,
          size: AppDimensions.detailMiniIconSize,
          color: AppColors.resultsBannerSaved,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.coteClosedBannerLead(stepName)} ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.resultsBannerSaved,
                  ),
                ),
                TextSpan(text: l10n.coteClosedBannerText),
              ],
            ),
            style: AppTypography.resultsBannerText.copyWith(
              color: AppColors.kubaBannerOn,
            ),
          ),
        ),
      ],
    );
    final action = ResultsBannerButton(
      icon: Icons.arrow_forward_rounded,
      iconAtEnd: true,
      label: l10n.coteClosedBannerAction,
      onPressed: () => context.go(
        AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsTableauId),
      ),
    );
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.resultsBannerClosedSurface,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.resultsBannerClosedLine),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth < AppBreakpoints.coteCourseRailMin
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      lead,
                      const SizedBox(height: AppSpacing.sm),
                      action,
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: lead),
                      const SizedBox(width: AppSpacing.md),
                      action,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
