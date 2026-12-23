import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_allocations.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_cancelled.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps de la fiche (D5) : l'annulation datée, l'élève, le détail du
/// versement et sa répartition par frais.
class ReceiptSheetBody extends StatelessWidget {
  final ReceiptSheetModel model;
  final VoidCallback? onStudentAccount;

  const ReceiptSheetBody({
    super.key,
    required this.model,
    this.onStudentAccount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = model;
    final struck = m.isCancelled;
    final mm = m.method == ReceiptMethod.mobileMoney;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (m.cancellation case final c?) ...[
          ReceiptSheetCancelled(cancellation: c),
          const SizedBox(height: AppDimensions.finReceiptGap),
        ],
        ReceiptSheetStudent(model: m, onStudentAccount: onStudentAccount),
        const SizedBox(height: AppDimensions.finReceiptGap),
        ReceiptSheetLines(
          lines: [
            for (final money in m.received)
              ReceiptSheetLine(
                icon: Icons.payments_outlined,
                label: l10n.finDashAmountPaid,
                value: MoneyFormat.compact(money),
                valueColor: FinDashLook.ink(money.currency),
                struck: struck,
              ),
            ReceiptSheetLine(
              icon: Icons.calendar_today_outlined,
              label: l10n.finDashPaidAt,
              value: l10n.finDashDayAt(
                FinDashLabels.weekdayLong(m.paidAt, l10n),
                FinDashLabels.time(m.paidAt),
              ),
            ),
            ReceiptSheetLine(
              icon: Icons.account_balance_wallet_outlined,
              label: l10n.finDashMethod,
              value: switch (m.method) {
                ReceiptMethod.cash => l10n.finDashMethodCash,
                ReceiptMethod.mobileMoney => l10n.finDashMethodMm,
                ReceiptMethod.other => l10n.finDashMethodOther,
              },
            ),
            if (mm) ...[
              ReceiptSheetLine(
                icon: Icons.phone_android_rounded,
                label: l10n.finDashOperator,
                value: l10n.finDashOperatorName(switch (m.operator) {
                  ReceiptOperator.mpesa => 'MPESA',
                  ReceiptOperator.orangeMoney => 'ORANGE_MONEY',
                  ReceiptOperator.airtelMoney => 'AIRTEL_MONEY',
                  null => '',
                }),
              ),
              if (m.externalReference case final r?)
                ReceiptSheetLine(
                  icon: Icons.tag_rounded,
                  label: l10n.finDashReference,
                  value: r,
                ),
              if (m.payerPhone case final p?)
                ReceiptSheetLine(
                  icon: Icons.call_outlined,
                  label: l10n.finDashPayerPhone,
                  value: p,
                ),
            ],
            if (m.collectedBy case final by?)
              ReceiptSheetLine(
                icon: Icons.person_outline_rounded,
                label: l10n.finDashCollectedByLabel,
                value: by,
              ),
            if (m.convertedFrom case final from? when m.rate != null)
              ReceiptSheetLine(
                icon: Icons.sync_alt_rounded,
                label: l10n.finDashConversion,
                value: l10n.finReceiptConversionValue(
                  FinDashLabels.currencyWord(from, l10n),
                  FinDashLabels.rate(m.rate!),
                ),
              ),
            for (final change in m.changeGiven)
              ReceiptSheetLine(
                icon: Icons.currency_exchange_rounded,
                label: l10n.finDashChangeGiven,
                value: MoneyFormat.compact(change),
                valueColor: FinDashLook.ink(change.currency),
                struck: struck,
              ),
          ],
        ),
        if (m.allocations.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.finReceiptGap),
          ReceiptSheetAllocations(allocations: m.allocations, struck: struck),
        ],
      ],
    );
  }
}
