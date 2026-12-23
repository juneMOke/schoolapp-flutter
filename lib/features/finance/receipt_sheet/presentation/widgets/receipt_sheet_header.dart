import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_square_close.dart';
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
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.kubaBannerStart,
            AppColors.kubaBannerMid,
            AppColors.bleuArdoise,
          ],
        ),
      ),
      child: Stack(
        children: [
          _Halo(cancelled: cancelled),
          const KubaPatternLayer(),
          const _Filet(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.finReceiptHeadH,
              AppDimensions.finReceiptInset,
              0,
              AppSpacing.md - 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.orDoux,
                        ),
                      ),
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
                              decorationThickness:
                                  AppDimensions.finReceiptStrike,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          _Status(cancelled: cancelled),
                        ],
                      ),
                      if (m.receiptNumber case final n?) ...[
                        const SizedBox(height: AppSpacing.xs / 2),
                        Text(
                          l10n.finDashReceiptNumber(n),
                          style: AppTextStyles.identifier.copyWith(
                            color: AppColors.kubaBannerOnMuted,
                            decoration: strike,
                            decorationColor: AppColors.finDashCancel,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Au-dessus du texte : sa place est réservée ici, sa zone de
                // 48 dp déborde sur la marge haute.
                const SizedBox(
                  width: AppDimensions.minTouchTarget + AppSpacing.sm,
                ),
              ],
            ),
          ),
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.sm + 2,
            child: ReceiptSquareClose(
              onClose: onClose,
              fill: AppColors.kubaBannerTile,
              ink: AppColors.kubaBannerOn,
              size: AppDimensions.finReceiptClose,
            ),
          ),
        ],
      ),
    );
  }
}

/// La lueur du coin droit : verte, rouge une fois le versement annulé.
class _Halo extends StatelessWidget {
  final bool cancelled;

  const _Halo({required this.cancelled});

  @override
  Widget build(BuildContext context) {
    final tint = cancelled
        ? AppColors.finReceiptHaloCancelled
        : AppColors.finReceiptHalo;
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: AppDimensions.finReceiptHaloRadius,
            colors: [tint, tint.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// Le filet or en tête, qui s'efface vers la droite.
class _Filet extends StatelessWidget {
  const _Filet();

  @override
  Widget build(BuildContext context) => Positioned(
    top: 0,
    left: 0,
    right: 0,
    height: AppDimensions.insBannerFiletHeight,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.orDoux, AppColors.orDoux.withValues(alpha: 0)],
          stops: const [0, AppDimensions.insSectionFiletFadeStop],
        ),
      ),
    ),
  );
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
              size: AppDimensions.finDashMethodIcon,
              color: ink,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              cancelled
                  ? l10n.finDashReceiptCancelled
                  : l10n.finDashReceiptValid,
              style: AppTypography.labelSmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
