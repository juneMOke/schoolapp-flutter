import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Prochaine étape à sceller : … » (R5), quand l'étape choisie n'est pas
/// celle-là.
class BulletinsNextLine extends StatelessWidget {
  final BulletinUnite next;
  final VoidCallback onPrepare;

  const BulletinsNextLine({
    super.key,
    required this.next,
    required this.onPrepare,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final started = next.etat != BulletinUniteEtat.aVenir;
    final missing = next.bulletinsIncomplets ?? 0;
    final detail = !started
        ? l10n.bulletinsNextNotStarted
        : missing > 0
        ? l10n.bulletinsNextIncomplete(missing)
        : l10n.bulletinsNextReady;
    final text = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.bulletinsNextLead(
              BulletinsFormat.uniteAvecExamen(l10n, next),
            ),
            style: const TextStyle(
              color: AppColors.resultsBannerWarning,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' $detail'),
        ],
      ),
      style: AppTypography.resultsBannerText.copyWith(
        color: AppColors.kubaBannerOn,
        height: 1.3,
      ),
    );
    const icon = Icon(
      Icons.lock_outline_rounded,
      size: AppSpacing.lg,
      color: AppColors.resultsBannerWarning,
    );
    // Rien ne se prépare avant que l'étape commence.
    final action = !started
        ? null
        : ResultsBannerButton(
            icon: Icons.arrow_forward_rounded,
            label: l10n.bulletinsNextPrepare,
            iconAtEnd: true,
            onPressed: onPrepare,
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.rdFriseSelectedVeil,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.rdFriseShadow),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.rdTilePad,
          vertical: AppDimensions.rdFriseGap - 1,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth < AppBreakpoints.dialogCompactMax
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [icon, text, ?action],
                )
              : Row(
                  children: [
                    icon,
                    const SizedBox(width: AppDimensions.rdFriseGap),
                    Expanded(child: text),
                    if (action != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      action,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
