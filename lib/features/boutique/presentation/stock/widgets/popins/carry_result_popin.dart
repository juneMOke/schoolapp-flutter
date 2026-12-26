import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la reprise a fait, et ce qu'elle laisse à l'école : les prix à
/// saisir et les articles laissés de côté, chacun avec sa raison.
class CarryResultPopin extends StatelessWidget {
  final CatalogCarryOver result;
  final String yearName;

  const CarryResultPopin({
    super.key,
    required this.result,
    required this.yearName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.finance.copyWith(color: AppColors.financeInk);
    return KubaPopin(
      overtitle: l10n.boutiqueStockPopinOvertitle,
      title: l10n.boutiqueStockCarryDone(result.copied),
      head: [PopinIntro(l10n.boutiqueStockCarryMessage(yearName))],
      width: AppDimensions.boutiqueStockGesturePopin,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (result.missingPrices > 0)
            StockNote.tone(
              EtTone.warn,
              icon: Icons.sell_outlined,
              text: l10n.boutiqueStockCarryMissing(result.missingPrices),
            ),
          if (result.skipped.isNotEmpty)
            KubaPopinCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    l10n.boutiqueStockCarrySkipped,
                    style: style.copyWith(fontWeight: FontWeight.w700),
                  ),
                  for (final (code, reason) in result.skipped)
                    Text('$code · ${_reason(reason, l10n)}', style: style),
                ],
              ),
            ),
          if (result.missingPrices == 0 && result.skipped.isEmpty)
            StockNote.tone(
              EtTone.ok,
              icon: Icons.check_rounded,
              text: l10n.boutiqueStockCarryDone(result.copied),
            ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.boutiqueStockClose,
          tone: KubaButtonTone.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  static String _reason(CarrySkipReason reason, AppLocalizations l10n) =>
      switch (reason) {
        CarrySkipReason.alreadyInYear => l10n.boutiqueStockCarrySkipAlready,
        CarrySkipReason.codeTaken => l10n.boutiqueStockCarrySkipCode,
        CarrySkipReason.noLevelMatched => l10n.boutiqueStockCarrySkipLevels,
        CarrySkipReason.unknown => l10n.boutiqueStockCarrySkipOther,
      };
}
