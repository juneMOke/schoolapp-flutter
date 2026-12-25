import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_row_scope.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une page du journal, par vente ou par élève (R10) : une table, ou des
/// fiches sous 600 (Q9).
class ShopJournalTable extends StatelessWidget {
  final List<ShopJournalRow> rows;
  final ShopJournalView view;
  final ShopRowFlash? flash;
  final ValueChanged<String> onOpen;

  const ShopJournalTable({
    super.key,
    required this.rows,
    required this.view,
    required this.onOpen,
    this.flash,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth < AppBreakpoints.dataTableCardsMax
        ? _cards(context)
        : _table(context),
  );

  EteeloColumnTableRow _row(
    ShopJournalRow row,
    List<double?> widths,
    List<Widget> cells,
  ) {
    final id = row.saleId;
    final color = flash?.colorFor(id);
    return EteeloColumnTableRow(
      widths: widths,
      onTap: id == null ? null : () => onOpen(id),
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      flash: color,
      flashTrigger: color == null ? null : flash,
      cells: cells,
    );
  }

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bySale = view == ShopJournalView.sale;
    final widths = bySale
        ? AppDimensions.shopJournalSaleWidths
        : AppDimensions.shopJournalStudentWidths;
    return EteeloColumnTable(
      minWidth: AppDimensions.shopJournalMinWidth,
      widths: widths,
      tone: ListingTones.financeTable,
      endAligned: bySale ? const {4} : const {},
      headers: bySale
          ? [
              l10n.shopJournalColPayer,
              l10n.shopJournalColSoldAt,
              l10n.shopJournalColSale,
              l10n.shopJournalColItems,
              l10n.shopJournalColAmount,
              '',
            ]
          : [
              l10n.finDashColStudent,
              l10n.shopJournalColItems,
              l10n.shopJournalColDelivery,
              '',
            ],
      rowCount: rows.length,
      row: (context, i) => _row(rows[i], widths, switch (rows[i]) {
        final ShopSaleRow r => _saleCells(r, l10n),
        final ShopStudentRow r => [
          _person(r, l10n),
          _items(r, l10n),
          Align(alignment: AlignmentDirectional.centerStart, child: _pill(r)),
          _eye(r, l10n),
        ],
      }),
    );
  }

  List<Widget> _saleCells(ShopSaleRow r, AppLocalizations l10n) => [
    _person(r, l10n),
    _pair(
      ShopDashLabels.day(r.soldAt),
      DashLabels.time(r.soldAt),
      AppColors.financeBodyInk,
    ),
    _pair(
      r.receiptNumber == null
          ? l10n.shopJournalNoNumber
          : ShopDashLabels.shortNumber(r.receiptNumber!),
      l10n.finDashMethodCash,
      AppColors.financeInk,
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [_items(r, l10n), _pill(r)],
    ),
    ShopAmounts(
      amounts: r.collected,
      struck: r.isCancelled,
      changeGiven: r.changeGiven,
    ),
    _eye(r, l10n),
  ];

  /// Deux lignes serrées : la valeur, puis son détail en gris.
  Widget _pair(String value, String detail, Color ink) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.calendarRowTitleSmall.copyWith(
            color: ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          detail,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
      ],
    ),
  );

  Widget _person(ShopJournalRow row, AppLocalizations l10n) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
    child: switch (row) {
      final ShopSaleRow r => ShopPerson(
        name: r.payerName ?? l10n.shopJournalWalkIn,
        subtitle: r.students.isEmpty
            ? null
            : l10n.shopJournalFor(r.students.join(', ')),
        faded: r.payerName == null,
        struck: r.isCancelled,
      ),
      final ShopStudentRow r => ShopPerson(
        name: r.fullName,
        subtitle: r.classLabel,
        studentId: r.studentId,
      ),
    },
  );

  Widget _items(ShopJournalRow row, AppLocalizations l10n) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
    child: Text(
      row.items.map((i) => ShopDashLabels.item(i, l10n)).join(', '),
      style: AppTypography.finance.copyWith(color: AppColors.financeBodyInk),
    ),
  );

  Widget _pill(ShopJournalRow row) => switch (row) {
    final ShopSaleRow r => ShopStatusPill(
      status: r.status,
      remaining: r.remaining,
    ),
    _ => ShopStatusPill(
      status: row.remaining > 0 ? SaleStatus.toDeliver : SaleStatus.delivered,
      remaining: row.remaining,
      whole: true,
    ),
  };

  Widget _eye(ShopJournalRow row, AppLocalizations l10n) {
    final id = row.saleId;
    if (id == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: EteeloRowEyeButton(
        tooltip: switch (row) {
          final ShopSaleRow r => l10n.shopJournalOpen(
            r.receiptNumber ?? l10n.shopJournalNoNumber,
          ),
          final ShopStudentRow r => l10n.shopJournalOpenLast(r.fullName),
        },
        onPressed: () => onOpen(id),
      ),
    );
  }

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = ListingTones.financeTable;
    return DecoratedBox(
      decoration: tone.frame,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed)
            EteeloColumnRowScope(
              zebra: i.isOdd ? tone.zebra : null,
              child: _row(row, const [null], [_card(row, l10n)]),
            ),
        ],
      ),
    );
  }

  Widget _card(ShopJournalRow row, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Row(
        children: [
          Expanded(
            flex: AppDimensions.finDashCardInfoFlex,
            child: _person(row, l10n),
          ),
          if (row is ShopSaleRow)
            Expanded(
              flex: AppDimensions.finDashCardAmountFlex,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ShopAmounts(
                  amounts: row.collected,
                  struck: row.isCancelled,
                  changeGiven: row.changeGiven,
                ),
              ),
            ),
        ],
      ),
      _items(row, l10n),
      Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _pill(row),
                if (row is ShopSaleRow)
                  Text(
                    [
                      DashLabels.shortDay(row.soldAt),
                      DashLabels.time(row.soldAt),
                      if (row.receiptNumber case final n?)
                        ShopDashLabels.shortNumber(n),
                    ].join(' · '),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
              ],
            ),
          ),
          _eye(row, l10n),
        ],
      ),
    ],
  );
}
