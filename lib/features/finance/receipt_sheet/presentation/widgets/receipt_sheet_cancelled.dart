import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/helpers/receipt_reason_labels.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Versement annulé le 05/09/2026 à 12h16 » : qui, pourquoi, et ce que
/// cela change.
class ReceiptSheetCancelled extends StatelessWidget {
  final ReceiptCancellation cancellation;

  const ReceiptSheetCancelled({super.key, required this.cancellation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = cancellation;
    final reason = receiptReasonText(c.reasonCode, c.reason, l10n);
    final body = AppTypography.bodySmall.copyWith(color: AppColors.financeInk);
    final why = reason == null
        ? l10n.finDashCancelledWithoutReason
        : l10n.finDashCancelledReason(reason);
    return ReceiptSheetCard(
      color: AppColors.finDashCancelSoft,
      border: AppColors.finReceiptCancelBorder,
      edge: AppColors.finDashCancel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cancel_outlined,
                size: AppDimensions.finReceiptButtonIcon,
                color: AppColors.finDashCancel,
              ),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Text(
                  switch (c.at) {
                    final at? => l10n.finDashCancelledOn(
                      formatLocalDay(SchoolTime.wallClock(at)),
                      FinDashLabels.time(at),
                    ),
                    null => l10n.finDashReceiptCancelled,
                  },
                  style: AppTypography.finance.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.finDashCancel,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text.rich(_who(c.by, why, l10n), style: body),
          Text(l10n.finDashNoLongerCounted, style: body),
        ],
      ),
    );
  }

  /// « Par **Ilunga Céline** · motif : « … » » : le nom ressort.
  static TextSpan _who(String? by, String why, AppLocalizations l10n) {
    if (by == null) return TextSpan(text: why);
    final sentence = l10n.finDashCancelledBy(by);
    final at = sentence.indexOf(by);
    return TextSpan(
      children: [
        TextSpan(text: sentence.substring(0, at)),
        TextSpan(
          text: by,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: '${sentence.substring(at + by.length)} · $why'),
      ],
    );
  }
}
