import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/helpers/receipt_reason_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le versement qu'on corrige, au-dessus de la saisie : « sera annulé », ce
/// qu'il avait fait entrer, quand, et le motif choisi dans la fiche.
class CollectOriginCard extends StatelessWidget {
  final CollectCorrection correction;

  const CollectOriginCard({super.key, required this.correction});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final at = SchoolTime.wallClock(correction.paidAt);
    final reason = receiptReasonText(
      correction.reason.code,
      correction.detail,
      l10n,
    );
    final small = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.finReceiptErrorWash,
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        border: Border.all(color: AppColors.finReceiptCancelBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.finCollectHeadPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.edit_outlined,
              size: AppSpacing.lg,
              color: AppColors.finDashCancel,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.paymentCorrectionOriginLabel,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.finDashCancel,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    CollectLook.sum(correction.amounts.entries),
                    style: CollectLook.serif(
                      AppColors.financeInk,
                      AppDimensions.finCollectStepTitle,
                    ),
                  ),
                  Text(
                    l10n.finCorrectReceivedOn(
                      AccountText.shortDay(at, l10n),
                      AccountText.time(at, l10n),
                    ),
                    style: small,
                  ),
                  if (reason != null)
                    Text(l10n.finCorrectMotive(reason), style: small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
