import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page du journal : une table (élève, perçu le, reçu, réglé, perçu, œil)
/// qui devient des cartes sous 760 (A8). Une ligne annulée est barrée ; la
/// ligne qu'on vient d'annuler clignote en rouge (M8).
class FinJournalTable extends StatelessWidget {
  final List<FinJournalLine> lines;
  final ValueChanged<FinJournalLine> onLine;

  /// La ligne à faire clignoter, et ce qui relance l'éclat.
  final String? flashPaymentId;
  final Object? flashTrigger;

  const FinJournalTable({
    super.key,
    required this.lines,
    required this.onLine,
    this.flashPaymentId,
    this.flashTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const widths = AppDimensions.finDashJournalWidths;
    final muted = AppTypography.bodySmall.copyWith(color: AppColors.textMuted);
    return EteeloColumnTable(
      minWidth: AppDimensions.finDashJournalMinWidth,
      widths: widths,
      tone: ListingTones.tableLight,
      cardsBelow: AppBreakpoints.detailCompactMax,
      endAligned: const {4, 5},
      headers: [
        l10n.finDashColStudent,
        l10n.finDashColPaidAt,
        l10n.finDashColReceipt,
        l10n.finDashColSettled,
        l10n.finDashColAmount,
        '',
      ],
      rowCount: lines.length,
      row: (context, i) {
        final line = lines[i];
        final by = line.collectedBy;
        final sub = [
          ?line.classroom,
          if (by != null) l10n.finDashCollectedBy(by),
        ].join(' · ');
        final cancelled = line.isCancelled;
        final converted = line.isConverted && line.rate != null;
        return EteeloColumnTableRow(
          widths: widths,
          onTap: () => onLine(line),
          hoverBackground: AppColors.rowHoverWarm,
          flash: line.paymentId == flashPaymentId
              ? AppColors.finDashCancelSoft
              : null,
          flashTrigger: line.paymentId == flashPaymentId ? flashTrigger : null,
          cells: [
            Row(
              children: [
                FinAvatar(name: line.displayName),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.displayName,
                        style: AppTypography.titleSmall.copyWith(
                          color: cancelled
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                          decoration: cancelled
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (sub.isNotEmpty) Text(sub, style: muted),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  FinDashLabels.shortDay(line.paidAt),
                  style: AppTypography.bodyMedium,
                ),
                Text(FinDashLabels.time(line.paidAt), style: muted),
              ],
            ),
            Text(
              line.receiptNumber ?? l10n.finDashNoReceiptNumber,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.bleuProfond,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            FinFeePills(line: line),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FinLineAmount(line: line),
                if (converted)
                  Text(
                    l10n.finDashConverted(FinDashLabels.rate(line.rate!)),
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.finDashPartialInk,
                    ),
                  ),
              ],
            ),
            FinEyeButton(
              tooltip: l10n.finDashOpenReceipt(line.receiptNumber ?? ''),
              onPressed: () => onLine(line),
            ),
          ],
        );
      },
    );
  }
}
