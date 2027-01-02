import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Acompte : il restera 6 000 FC sur cette tranche. » : ce que le montant
/// tapé laisse à payer. La carte d'un frais réparti parle du frais entier,
/// le détail par tranche se lit dessous.
class CollectDepositNote extends StatelessWidget {
  final CollectOutcome outcome;

  const CollectDepositNote({super.key, required this.outcome});

  /// Un montant nul ou refusé n'est pas un acompte.
  static bool shows(CollectOutcome? o) =>
      o != null && o.allocationCents > 0 && !o.settles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = outcome.line;
    final left = MoneyFormat.compact(
      Money(line.remainingCents - outcome.allocationCents, line.feeCurrency),
    );
    return EtRiseIn(
      offset: const Offset(0, -AppSpacing.xs),
      duration: AppMotion.entrance,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xs / 2,
          vertical: AppSpacing.xs + AppSpacing.xs / 2,
        ),
        decoration: const BoxDecoration(
          color: AppColors.feeStatusPartialSoft,
          borderRadius: AppRadius.brSm,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.schedule,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.feeStatusPartialInk,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                line.splits
                    ? l10n.finCollectDepositLeftFee(left)
                    : l10n.finCollectDepositLeft(left),
                style: CollectLook.text(
                  AppColors.feeStatusPartialInk,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
