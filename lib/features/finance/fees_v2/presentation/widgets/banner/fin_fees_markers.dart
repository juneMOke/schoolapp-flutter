import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_currency_order.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/banner/fin_fees_marker_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre repères d'une classe (R7) : total de l'année, à payer à
/// l'inscription, déjà échu, prochaine échéance. Quatre de front dès 760,
/// deux par ligne en dessous.
class FinFeesMarkers extends StatelessWidget {
  final List<ClassFee> fees;
  final DateTime? yearStart;
  final DateTime today;
  final int countKey;

  /// Retrouve un frais (et une de ses échéances) dans la page (M3).
  final void Function(String feeItemId, int? rank) onFind;

  const FinFeesMarkers({
    super.key,
    required this.fees,
    required this.yearStart,
    required this.today,
    required this.onFind,
    this.countKey = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = FeeScheduleRules.total(fees);
    final atEnrollment = FeeScheduleRules.atEnrollment(fees, yearStart);
    final due = FeeScheduleRules.dueBy(fees, today);
    final next = FeeScheduleRules.next(fees, today);
    final firstFee = fees.isEmpty ? null : fees.first.item.id;
    final start = yearStart;
    String? firstWhere(bool Function(FeeInstallment i) test) {
      for (final f in fees) {
        if (f.installments.any(test)) return f.item.id;
      }
      return null;
    }

    final enrollmentFee = start == null
        ? null
        : firstWhere((i) => i.dueDay != null && !i.dueDay!.isAfter(start));
    final dueFee = firstWhere((i) => FeeScheduleRules.isDue(i, today));
    List<Widget> tilesFor(bool compact) => [
      FinFeesMarkerTile(
        compact: compact,
        icon: Icons.receipt_long_outlined,
        tone: AppColors.finFeesMarkerTotal,
        label: l10n.finFeesMarkerTotal,
        amounts: _amounts(total),
        detail: l10n.finFeesMarkerTotalDetail(
          fees.length,
          FeeScheduleRules.installmentCount(fees),
        ),
        countKey: countKey,
        onTap: firstFee == null ? null : () => onFind(firstFee, null),
      ),
      FinFeesMarkerTile(
        compact: compact,
        icon: Icons.person_add_alt_outlined,
        tone: AppColors.finFeesMarkerEnrollment,
        label: l10n.finFeesMarkerEnrollment,
        amounts: _amounts(atEnrollment),
        detail: l10n.finFeesMarkerEnrollmentDetail,
        countKey: countKey,
        onTap: enrollmentFee == null ? null : () => onFind(enrollmentFee, null),
      ),
      FinFeesMarkerTile(
        compact: compact,
        icon: Icons.error_outline_rounded,
        tone: AppColors.finFeesMarkerDue,
        label: l10n.finFeesMarkerDue(FinFeesText.dayMonth(today)),
        amounts: _amounts(due),
        detail: l10n.finFeesMarkerDueDetail,
        countKey: countKey,
        onTap: dueFee == null ? null : () => onFind(dueFee, null),
      ),
      FinFeesMarkerTile(
        compact: compact,
        icon: Icons.event_outlined,
        tone: AppColors.finFeesMarkerNext,
        label: l10n.finFeesMarkerNext,
        text: next == null
            ? l10n.finFeesYearOver
            : FinFeesText.day(next.installment.dueDay!),
        detail: next == null
            ? ''
            : l10n.finFeesMarkerNextDetail(
                next.fee.item.name,
                next.installment.rank,
                FinFeesText.money(next.amount),
              ),
        onTap: next == null
            ? null
            : () => onFind(next.fee.item.id, next.installment.rank),
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final perRow = c.maxWidth >= AppBreakpoints.detailCompactMax ? 4 : 2;
        final tiles = tilesFor(c.maxWidth < AppBreakpoints.dataTableCardsMax);
        final rows = <Widget>[];
        for (var i = 0; i < tiles.length; i += perRow) {
          if (rows.isNotEmpty) {
            rows.add(const SizedBox(height: AppDimensions.finFeesMarkerGap));
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + perRow; j++) ...[
                    if (j > i)
                      const SizedBox(width: AppDimensions.finFeesMarkerGap),
                    Expanded(child: tiles[j]),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }

  static List<Money> _amounts(MoneyBag bag) => FeeCurrencyOrder.entries(bag);
}
