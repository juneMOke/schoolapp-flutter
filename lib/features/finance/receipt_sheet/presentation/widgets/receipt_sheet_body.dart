import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/helpers/receipt_reason_labels.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_allocations.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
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
          _Cancelled(cancellation: c),
          const SizedBox(height: AppSpacing.md),
        ],
        _Student(model: m, onStudentAccount: onStudentAccount),
        const SizedBox(height: AppSpacing.md),
        ReceiptSheetCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            children: [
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
                  value: l10n.finDashConversionValue(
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
        ),
        // Un bloc par devise de frais réglée (avenant A7).
        for (final e in m.allocationsByCurrency.entries) ...[
          const SizedBox(height: AppSpacing.md),
          ReceiptSheetAllocations(
            currency: e.key,
            allocations: e.value,
            struck: struck,
            showCurrency:
                m.allocationsByCurrency.length > 1 ||
                e.key != m.amount.currency,
          ),
        ],
      ],
    );
  }
}

class _Cancelled extends StatelessWidget {
  final ReceiptCancellation cancellation;

  const _Cancelled({required this.cancellation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = cancellation;
    final reason = receiptReasonText(c.reasonCode, c.reason, l10n);
    final body = AppTypography.bodySmall.copyWith(color: AppColors.textPrimary);
    return ReceiptSheetCard(
      color: AppColors.finDashCancelSoft,
      border: AppColors.finDashCancel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cancel_outlined,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.finDashCancel,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  switch (c.at) {
                    final at? => l10n.finDashCancelledOn(
                      formatLocalDay(SchoolTime.wallClock(at)),
                      FinDashLabels.time(at),
                    ),
                    null => l10n.finDashReceiptCancelled,
                  },
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.finDashCancel,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            [
              if (c.by case final by?) l10n.finDashCancelledBy(by),
              reason == null
                  ? l10n.finDashCancelledWithoutReason
                  : l10n.finDashCancelledReason(reason),
            ].join(' · '),
            style: body,
          ),
          Text(l10n.finDashNoLongerCounted, style: body),
        ],
      ),
    );
  }
}

class _Student extends StatelessWidget {
  final ReceiptSheetModel model;
  final VoidCallback? onStudentAccount;

  const _Student({required this.model, this.onStudentAccount});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = model;
    final place = [?m.classroom, ?m.levelGroup].join(' · ');
    final muted = AppTypography.bodySmall.copyWith(color: AppColors.textMuted);
    final info = Row(
      children: [
        // La même teinte d'identité que sa ligne du journal.
        PersonAvatar(
          firstName: m.firstName ?? '',
          lastName: (m.firstName ?? m.lastName) == null
              ? m.studentName
              : m.lastName ?? '',
          personId: m.studentId ?? m.studentName,
          studentPhotoOf: m.studentId,
          size: AppDimensions.finDashAvatar + 2 * AppSpacing.xs,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.studentName,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              if (place.isNotEmpty)
                Text(
                  place,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              Text(
                m.payerName == null || m.payerName!.trim().isEmpty
                    ? l10n.finDashNoPayer
                    : l10n.finDashPaidBy(m.payerName!),
                style: muted,
              ),
            ],
          ),
        ),
      ],
    );
    final account = onStudentAccount == null
        ? null
        : OutlinedButton.icon(
            onPressed: onStudentAccount,
            icon: const Icon(Icons.person_outline_rounded),
            label: Text(l10n.finDashStudentAccount),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              backgroundColor: AppColors.finDashUsdWash,
            ),
          );
    return ReceiptSheetCard(
      child: LayoutBuilder(
        builder: (context, c) =>
            c.maxWidth < AppDimensions.finDashReceiptMaxWidth * 0.8 ||
                account == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  info,
                  if (account != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    account,
                  ],
                ],
              )
            : Row(
                children: [
                  Expanded(child: info),
                  const SizedBox(width: AppSpacing.sm),
                  account,
                ],
              ),
      ),
    );
  }
}
