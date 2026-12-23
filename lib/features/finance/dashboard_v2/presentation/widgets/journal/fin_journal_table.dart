import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_row_scope.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page du journal : une table (élève, perçu le, reçu, réglé, perçu, œil)
/// qui devient une liste de fiches sous 760 (A8, maquette 22). Une ligne
/// annulée est barrée ; la ligne dont on ferme le reçu reçoit un éclat (M6,
/// rouge si on vient de l'annuler, M8). Survol : fond chaud, œil plein qui
/// grossit ; focus : contour or doux (M9).
class FinJournalTable extends StatelessWidget {
  final List<FinJournalLine> lines;
  final ValueChanged<FinJournalLine> onLine;
  final Map<String, Color> feeColors;
  final FinLineFlash? flash;

  const FinJournalTable({
    super.key,
    required this.lines,
    required this.onLine,
    this.feeColors = const {},
    this.flash,
  });

  EteeloColumnTableRow _row(
    BuildContext context,
    FinJournalLine line,
    List<double?> widths,
    List<Widget> cells,
  ) => EteeloColumnTableRow(
    widths: widths,
    onTap: () => onLine(line),
    hoverBackground: AppColors.rowHoverWarm,
    focusOutline: AppColors.orDoux,
    flash: flash?.colorFor(line),
    flashTrigger: flash?.colorFor(line) == null ? null : flash,
    cells: cells,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth < AppBreakpoints.detailCompactMax
        ? _cards(context)
        : _table(context),
  );

  Widget _cards(BuildContext context) {
    final tone = ListingTones.financeTable;
    return DecoratedBox(
      decoration: tone.frame,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, line) in lines.indexed)
            EteeloColumnRowScope(
              zebra: i.isOdd ? tone.zebra : null,
              child: Builder(
                builder: (context) => _row(
                  context,
                  line,
                  const [null],
                  [
                    FinJournalCard(
                      line: line,
                      feeColors: feeColors,
                      onOpen: () => onLine(line),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const widths = AppDimensions.finDashJournalWidths;
    final muted = AppTypography.bodySmall.copyWith(color: AppColors.textMuted);
    return EteeloColumnTable(
      minWidth: AppDimensions.finDashJournalMinWidth,
      widths: widths,
      tone: ListingTones.financeTable,
      endAligned: const {4},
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
        return _row(context, line, widths, [
          Row(
            children: [
              FinLineAvatar(line: line),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FinLineName(line: line),
                    if (sub.isNotEmpty) Text(sub, style: muted),
                  ],
                ),
              ),
              // Une marge avant « Perçu le », que le texte ×1,3 ne colle pas.
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                FinDashLabels.shortDay(line.paidAt),
                style: AppTypography.calendarRowTitleSmall.copyWith(
                  color: AppColors.financeBodyInk,
                ),
              ),
              FinLineTime(line: line),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: FinReceiptNumber(line: line),
            ),
          ),
          FinFeePills(line: line, colors: feeColors),
          FinLineAmount(line: line),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: EteeloRowEyeButton(
              tooltip: l10n.finDashOpenReceipt(line.receiptNumber ?? ''),
              onPressed: () => onLine(line),
            ),
          ),
        ]);
      },
    );
  }
}
