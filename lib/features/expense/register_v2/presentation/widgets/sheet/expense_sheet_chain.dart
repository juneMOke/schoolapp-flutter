import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_declaration_delay.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_status_visuals.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le circuit en trois cases. Une demande : demandée, décidée, payée. Une
/// déclaration : payée, déclarée, visée — l'argent est sorti d'abord.
class ExpenseSheetChain extends StatelessWidget {
  final Expense expense;

  const ExpenseSheetChain({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final steps = expense.isDeclaration
        ? _declaration(l10n, dates)
        : _request(l10n, dates);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: _Cell(step: steps[i], divided: i > 0),
              ),
          ],
        ),
      ),
    );
  }

  static String _joined(AppLocalizations l10n, String? day, String? who) =>
      day == null
      ? l10n.expenseNoValue
      : who == null
      ? day
      : l10n.expenseJoin(day, who);

  List<_Step> _request(AppLocalizations l10n, MaterialLocalizations dates) {
    final status = expense.status;
    final aside =
        status == ExpenseStatus.refused || status == ExpenseStatus.retracted;
    final decided = status == ExpenseStatus.approved || expense.isPaid;
    final paidOn = expense.paidOn;
    final decidedAt = expense.decidedAt?.toLocal();
    return [
      _Step(
        label: l10n.expenseChainRequested,
        icon: Icons.send_outlined,
        detail: _joined(
          l10n,
          dates.formatCompactDate(
            expense.submittedAt?.toLocal() ?? expense.expenseDate,
          ),
          expense.recordedByName,
        ),
        tone: _Tone.done,
      ),
      _Step(
        label: expenseStatusLabel(
          l10n,
          aside ? status : ExpenseStatus.approved,
        ),
        icon: aside
            ? expenseStatusVisuals(status).icon
            : Icons.how_to_reg_outlined,
        detail: decided || aside
            ? _joined(
                l10n,
                decidedAt == null ? null : dates.formatCompactDate(decidedAt),
                expense.decidedByName,
              )
            : l10n.expenseChainAwaiting,
        tone: aside
            ? _Tone.adverse
            : decided
            ? _Tone.done
            : _Tone.waiting,
      ),
      _Step(
        label: expenseStatusLabel(l10n, ExpenseStatus.paid),
        icon: Icons.check_circle_outline,
        detail: expense.isPaid
            ? _joined(
                l10n,
                paidOn == null ? null : dates.formatCompactDate(paidOn),
                expenseFundingLabel(l10n, expense.fundingSource),
              )
            : aside
            ? l10n.expenseChainNeverPaid
            : l10n.expenseChainAwaiting,
        tone: expense.isPaid
            ? _Tone.done
            : aside
            ? _Tone.unreachable
            : _Tone.waiting,
      ),
    ];
  }

  List<_Step> _declaration(AppLocalizations l10n, MaterialLocalizations dates) {
    final paidOn = expense.paidOn ?? expense.expenseDate;
    // La réception par le serveur, comme l'encart « déclarée N jours après » :
    // la date du poste dirait « le jour même » d'un envoi tardif.
    final declaredAt = (expense.voucher?.uploadedAt ?? expense.submittedAt)
        ?.toLocal();
    final late = ExpenseDeclarationDelay.days(expense);
    final sameDay = late == null
        ? declaredAt == null || DateUtils.isSameDay(declaredAt, paidOn)
        : late == 0;
    final visa = expense.visaStatus;
    final visaAt = expense.visaAt?.toLocal();
    final cancelled = expense.isCancelledDeclaration;
    return [
      _Step(
        label: expenseStatusLabel(l10n, ExpenseStatus.paid),
        icon: Icons.payments_outlined,
        detail: _joined(
          l10n,
          dates.formatCompactDate(paidOn),
          expenseFundingLabel(l10n, expense.fundingSource),
        ),
        tone: cancelled ? _Tone.unreachable : _Tone.done,
      ),
      _Step(
        label: l10n.depSheetChainDeclared,
        icon: Icons.receipt_long_outlined,
        detail: sameDay
            ? _joined(
                l10n,
                dates.formatCompactDate(paidOn),
                l10n.depSheetChainSameDay,
              )
            : dates.formatCompactDate(declaredAt!),
        tone: cancelled ? _Tone.unreachable : _Tone.done,
      ),
      if (cancelled)
        _Step(
          label: l10n.depRegCancelled,
          icon: Icons.block,
          detail: l10n.expenseNoValue,
          tone: _Tone.adverse,
        )
      else
        _Step(
          label: visa == null || visa == ExpenseVisaStatus.pending
              ? l10n.depSheetChainToVisa
              : visa == ExpenseVisaStatus.flagged
              ? l10n.expenseVisaFlagged
              : l10n.expenseVisaVisaed,
          icon: visa == ExpenseVisaStatus.flagged
              ? Icons.flag_outlined
              : Icons.approval_outlined,
          detail: visaAt == null
              ? l10n.depSheetChainByManager
              : _joined(
                  l10n,
                  dates.formatCompactDate(visaAt),
                  expense.visaByName,
                ),
          tone: switch (visa) {
            ExpenseVisaStatus.visaed => _Tone.done,
            ExpenseVisaStatus.flagged => _Tone.adverse,
            _ => _Tone.next,
          },
        ),
    ];
  }
}

enum _Tone {
  done(AppColors.feeStatusPaid, AppColors.feeStatusPaidSoft),
  next(AppColors.feeStatusPartialInk, AppColors.feeStatusPartialSoft),
  adverse(AppColors.feeStatusDue, AppColors.feeStatusDueSoft),
  waiting(AppColors.textMuted, AppColors.surfaceAlt),
  unreachable(AppColors.textMuted, AppColors.surfaceAlt);

  final Color ink;
  final Color soft;

  const _Tone(this.ink, this.soft);
}

class _Step {
  final String label;
  final IconData icon;
  final String detail;
  final _Tone tone;

  const _Step({
    required this.label,
    required this.icon,
    required this.detail,
    required this.tone,
  });
}

class _Cell extends StatelessWidget {
  final _Step step;
  final bool divided;

  const _Cell({required this.step, required this.divided});

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: step.tone == _Tone.unreachable
        ? AppDimensions.expenseChainDimmedOpacity
        : 1,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gridGap,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: step.tone.soft,
        border: divided
            ? const Border(left: BorderSide(color: AppColors.border))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.tight,
            children: [
              Icon(
                step.tone == _Tone.waiting ? Icons.circle_outlined : step.icon,
                size: AppDimensions.depRowActionIcon,
                color: step.tone.ink,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  step.label,
                  style: AppTypography.depAction.copyWith(
                    fontWeight: FontWeight.w500,
                    color: step.tone.ink,
                  ),
                ),
              ),
            ],
          ),
          Text(
            step.detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.depMicro.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
