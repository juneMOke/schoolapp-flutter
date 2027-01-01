import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_declaration_delay.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';

/// Le motif, le type, la date et qui l'a déclarée.
class ExpenseVisaIdentity extends StatelessWidget {
  final Expense expense;
  final ExpenseType? type;

  /// Aucune photo du bon : cela se dit, et le visa est fermé.
  final bool missing;

  /// L'accord reçu, tel que la caisse l'a écrit.
  final String? note;

  const ExpenseVisaIdentity({
    super.key,
    required this.expense,
    required this.type,
    required this.missing,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final late = ExpenseDeclarationDelay.days(expense) ?? 0;
    final by = expense.recordedByName ?? l10n.expenseNoValue;
    final small = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs / 2,
      children: [
        Text(
          expense.title,
          style: AppTypography.depAction.copyWith(color: AppColors.financeInk),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ExpenseTypeTag(type: type, small: true, plain: true),
            Text(
              [
                MaterialLocalizations.of(
                  context,
                ).formatCompactDate(expense.paidOn ?? expense.expenseDate),
                expense.number ?? l10n.expenseNumberPending,
              ].join(' · '),
              style: small.copyWith(color: AppColors.textMutedAa),
            ),
          ],
        ),
        Text(
          late == 0
              ? l10n.depValDeclaredSameDay(by)
              : l10n.depValDeclaredLate(by, late),
          style: small,
        ),
        if (note case final note?)
          Text(
            l10n.depValAgreement(note),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: small.copyWith(color: AppColors.financeInk),
          ),
        if (missing)
          Text(
            l10n.depValNoPhoto,
            style: small.copyWith(
              color: AppColors.feeStatusDue,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// Le montant, et depuis quand elle attend.
class ExpenseVisaAmount extends StatelessWidget {
  final Expense expense;

  /// `null` : elle n'attend plus.
  final ExpenseAge? age;

  const ExpenseVisaAmount({
    super.key,
    required this.expense,
    required this.age,
  });

  @override
  Widget build(BuildContext context) {
    final age = this.age;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          ExpenseRegisterLabels.amount(expense.amountInCents, expense.currency),
          style: AppTypography.depAction.copyWith(
            fontSize: 16,
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (age != null)
          Text(
            AppLocalizations.of(context)!.depValAgo(age.days),
            style: AppTypography.bodySmall.copyWith(
              color: age.isLate
                  ? AppColors.feeStatusDue
                  : AppColors.textMutedAa,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// « Visée · qui, quand », ou le motif du signalement.
class ExpenseVisaVerdict extends StatelessWidget {
  final Expense expense;

  const ExpenseVisaVerdict({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final flagged = expense.visaStatus == ExpenseVisaStatus.flagged;
    final at = expense.visaAt?.toLocal();
    final date = at == null
        ? l10n.expenseNoValue
        : MaterialLocalizations.of(context).formatCompactDate(at);
    final who = expense.visaByName ?? l10n.expenseNoValue;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: flagged
            ? AppColors.feeStatusDueSoft
            : AppColors.feeStatusPaidSoft,
        borderRadius: AppRadius.brSm,
      ),
      child: Text(
        flagged
            ? l10n.depValFlaggedBy(
                expense.flagReason ?? l10n.expenseVisaFlagged,
                who,
                date,
              )
            : l10n.depValVisaedBy(who, date),
        style: AppTypography.bodySmall.copyWith(
          color: flagged ? AppColors.feeStatusDue : AppColors.feeStatusPaid,
        ),
      ),
    );
  }
}
