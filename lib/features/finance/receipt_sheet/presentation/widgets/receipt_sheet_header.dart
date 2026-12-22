import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête sombre de la fiche : « Détail du paiement · caisse francs »,
/// le montant (barré une fois annulé), le statut, le numéro du reçu.
class ReceiptSheetHeader extends StatelessWidget {
  final ReceiptSheetModel model;
  final VoidCallback onClose;

  const ReceiptSheetHeader({
    super.key,
    required this.model,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = model;
    final cancelled = m.isCancelled;
    final title = m.method == ReceiptMethod.mobileMoney
        ? l10n.finDashReceiptTitleMm
        : l10n.finDashReceiptTitle(
            [
              for (final money in m.received)
                switch (money.currency) {
                  'CDF' => l10n.finDashCurrencyCdf,
                  'USD' => l10n.finDashCurrencyUsd,
                  final c => c,
                },
            ].join(' · '),
          );
    final strike = cancelled ? TextDecoration.lineThrough : null;
    return KubaBanner(
      stripe: false,
      goldFilet: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.orDoux,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      m.received.map(MoneyFormat.compact).join(' · '),
                      style: AppTypography.headlineLarge.copyWith(
                        color: cancelled
                            ? AppColors.kubaBannerOnMuted
                            : AppColors.kubaBannerOn,
                        decoration: strike,
                        decorationColor: AppColors.finDashCancel,
                        decorationThickness: 2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    _Status(cancelled: cancelled),
                  ],
                ),
                if (m.receiptNumber case final n?) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.finDashReceiptNumber(n),
                    style: AppTextStyles.identifier.copyWith(
                      color: AppColors.kubaBannerOnMuted,
                      decoration: strike,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.finDashClose,
            onPressed: onClose,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.kubaBannerTile,
              foregroundColor: AppColors.kubaBannerOn,
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
            ),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _Status extends StatelessWidget {
  final bool cancelled;

  const _Status({required this.cancelled});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = cancelled ? AppColors.blancCasse : AppColors.finDashTrendUpInk;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cancelled
            ? AppColors.finDashCancel
            : AppColors.finDashTrendUpFill,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              cancelled
                  ? Icons.cancel_outlined
                  : Icons.check_circle_outline_rounded,
              size: AppDimensions.detailMiniIconSize,
              color: ink,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              cancelled
                  ? l10n.finDashReceiptCancelled
                  : l10n.finDashReceiptValid,
              style: AppTypography.labelMedium.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
