import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// L'étape choisie est clôturée (S5) : les notes sont verrouillées ; la
/// direction la rouvre depuis le tableau de bord (I11).
class CoteClosedBanner extends StatelessWidget {
  /// « 1ère période ».
  final String stepName;

  const CoteClosedBanner({super.key, required this.stepName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${l10n.coteClosedBannerLead(stepName)} ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.vertSavane,
            ),
          ),
          TextSpan(text: l10n.coteClosedBannerText),
        ],
      ),
      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
    );
    final action = OutlinedButton.icon(
      onPressed: () => context.go(AppRoutesNames.resultatsTableau),
      icon: const Icon(Icons.arrow_forward_rounded),
      label: Text(l10n.coteClosedBannerAction),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.bleuProfond,
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        side: const BorderSide(color: AppColors.bleuProfond),
        textStyle: AppTypography.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return EteeloEntrance(
      index: 0,
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingM,
            vertical: AppDimensions.spacingS,
          ),
          decoration: BoxDecoration(
            color: AppColors.coteClosedSurface,
            borderRadius: BorderRadius.circular(AppDimensions.rtbGroupRadius),
            border: Border.all(color: AppColors.coteClosedBorder),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final lead = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: AppDimensions.spacingXS / 2),
                    child: Icon(
                      Icons.lock_outline,
                      size: AppDimensions.detailMiniIconSize,
                      color: AppColors.vertSavane,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingS),
                  Expanded(child: text),
                ],
              );
              if (constraints.maxWidth < AppBreakpoints.detailCompactMax) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    lead,
                    const SizedBox(height: AppDimensions.spacingS),
                    action,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: lead),
                  const SizedBox(width: AppDimensions.spacingM),
                  action,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
