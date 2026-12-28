import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_flash.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/widgets/account_fee_card.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_section_rule.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Frais de l'élève » : une carte par frais, deux colonnes dès 760.
class AccountFeesPanel extends StatelessWidget {
  final List<AccountFee> fees;
  final DateTime today;
  final Color Function(String feeKey) feeColor;
  final ValueChanged<AccountFee> onOpenFee;
  final AccountFlash? flash;

  const AccountFeesPanel({
    super.key,
    required this.fees,
    required this.today,
    required this.feeColor,
    required this.onOpenFee,
    this.flash,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CashierPanel(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.finBillRowInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EteeloSectionHead(
              compact: true,
              badgeSize: AppDimensions.finBillAccountHeadBadge,
              subtitleSize: AppTypography.bodySmall.fontSize,
              icon: Icons.layers_outlined,
              tone: AppColors.insOcre,
              soft: AppColors.feeStatusPartialSoft,
              title: l10n.finBillAccountFees,
              subtitle: l10n.finBillAccountFeesHint(fees.length),
            ),
            const CashierSectionRule(),
            if (fees.isEmpty)
              Text(l10n.finBillAccountNoFees)
            else
              LayoutBuilder(
                builder: (context, box) {
                  // Deux colonnes dès que chacune garde sa ligne « Tranche · état ·
                  // montant » : menu ouvert à 1 024, la place suffit déjà.
                  final two =
                      box.maxWidth /
                          MediaQuery.textScalerOf(context).scale(1) >=
                      2 * AppDimensions.finBillAccountFeeCardInlineMin;
                  final cardWidth = two
                      ? (box.maxWidth - AppSpacing.sm + AppSpacing.xs / 2) / 2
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
                        flash: flash,
                      ),
                  ];
                  if (!two) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final c in cards) ...[
                          c,
                          const SizedBox(
                            height: AppSpacing.sm + AppSpacing.xs / 2,
                          ),
                        ],
                      ],
                    );
                  }
                  // Deux par rangée, de même hauteur (maquette).
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < cards.length; i += 2) ...[
                        if (i > 0)
                          const SizedBox(
                            height: AppSpacing.sm + AppSpacing.xs / 2,
                          ),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: cards[i]),
                              const SizedBox(
                                width: AppSpacing.sm + AppSpacing.xs / 2,
                              ),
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
