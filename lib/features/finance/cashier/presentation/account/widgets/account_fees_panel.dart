import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_fee_card.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Frais de l'élève » : une carte par frais, deux colonnes dès 760.
class AccountFeesPanel extends StatelessWidget {
  final List<AccountFee> fees;
  final DateTime today;
  final Color Function(String feeKey) feeColor;
  final ValueChanged<AccountFee> onOpenFee;

  const AccountFeesPanel({
    super.key,
    required this.fees,
    required this.today,
    required this.feeColor,
    required this.onOpenFee,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CashierPanel(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloSectionHead(
              icon: Icons.layers_outlined,
              tone: AppColors.insOcre,
              soft: AppColors.feeStatusPartialSoft,
              title: l10n.finBillAccountFees,
              subtitle: l10n.finBillAccountFeesHint(fees.length),
            ),
            const Divider(height: AppSpacing.xl, color: AppColors.border),
            if (fees.isEmpty)
              Text(l10n.finBillAccountNoFees)
            else
              LayoutBuilder(
                builder: (context, box) {
                  final two = box.maxWidth >= AppBreakpoints.detailCompactMax;
                  final cardWidth = two
                      ? (box.maxWidth - AppSpacing.md) / 2
                      : box.maxWidth;
                  final scale = MediaQuery.textScalerOf(context).scale(1);
                  final compact =
                      cardWidth / scale <
                      AppDimensions.finBillAccountFeeCardInlineMin;
                  final cards = [
                    for (final f in fees)
                      AccountFeeCard(
                        fee: f,
                        edge: feeColor(f.key),
                        today: today,
                        onOpen: () => onOpenFee(f),
                        compact: compact,
                      ),
                  ];
                  if (!two) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final c in cards) ...[
                          c,
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    );
                  }
                  // Deux par rangée, de même hauteur (maquette).
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < cards.length; i += 2) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.md),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: cards[i]),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: i + 1 < cards.length
                                    ? cards[i + 1]
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
