import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rappel de la prochaine étape à sceller (spec D3), quand l'étape
/// choisie n'est pas celle-là : « Préparer le scellement » la choisit.
class BulletinsNextBanner extends StatelessWidget {
  final BulletinUnite next;
  final VoidCallback onPrepare;

  const BulletinsNextBanner({
    super.key,
    required this.next,
    required this.onPrepare,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = BulletinsFormat.uniteAvecExamen(l10n, next);
    final incomplets = next.bulletinsIncomplets;
    final detail = incomplets != null && incomplets > 0
        ? l10n.bulletinsNextIncomplete(incomplets)
        : l10n.bulletinsNextReady;
    final text = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.bulletinsNextLead(name),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: ' $detail'),
        ],
      ),
      style: AppTextStyles.body.copyWith(color: AppColors.rtbCurrentText),
    );
    final action = EteeloButton.secondary(
      label: l10n.bulletinsNextPrepare,
      icon: Icons.arrow_forward,
      fullWidth: false,
      onPressed: onPrepare,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < AppBreakpoints.classResultsCardsMax;
        return Container(
          padding: const EdgeInsets.all(AppDimensions.spacingM),
          decoration: BoxDecoration(
            color: AppColors.rtbCurrentSoft,
            borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
            border: Border.all(color: AppColors.rtbCurrentBorder),
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: AppDimensions.spacingM,
                      color: AppColors.warningInk,
                    ),
                    const SizedBox(height: AppDimensions.spacingS),
                    text,
                    const SizedBox(height: AppDimensions.spacingM),
                    action,
                  ],
                )
              : Row(
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: AppDimensions.spacingM,
                      color: AppColors.warningInk,
                    ),
                    const SizedBox(width: AppDimensions.spacingS),
                    Expanded(child: text),
                    const SizedBox(width: AppDimensions.spacingM),
                    action,
                  ],
                ),
        );
      },
    );
  }
}
