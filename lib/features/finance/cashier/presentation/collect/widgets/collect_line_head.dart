import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_check.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La tête d'un frais : case, nom, échéance, déjà versé ; à droite ce
/// qu'il en reste ou ce qui se règle. Toute la tête coche.
class CollectLineHead extends StatelessWidget {
  final CollectLine line;
  final CollectOutcome? outcome;
  final Color edge;
  final DateTime today;
  final VoidCallback onToggle;

  const CollectLineHead({
    super.key,
    required this.line,
    required this.outcome,
    required this.edge,
    required this.today,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      checked: line.checked,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppDimensions.finCollectHeadPadding,
            AppSpacing.md,
            AppDimensions.finCollectGap,
            line.checked ? AppSpacing.xs + AppSpacing.xs / 2 : AppSpacing.md,
          ),
          child: Row(
            children: [
              CollectCheck(checked: line.checked, color: edge),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 3, child: _name(l10n)),
              const SizedBox(width: AppSpacing.sm),
              Flexible(flex: 2, child: _amount(l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _name(AppLocalizations l10n) {
    final day = AccountText.dayOf(line.installments.first.dueAt);
    final chip = day == null
        ? null
        : line.due
        ? l10n.finCollectDueOn(AccountText.shortDay(day, l10n))
        : l10n.finCollectDueAt(
            AccountText.shortDay(day, l10n),
            AccountText.until(day, today, l10n),
          );
    final paid = line.splits
        ? line.fee.paidCents
        : line.installments.single.paidCents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          CollectLook.title(line, l10n),
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs / 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (chip != null) _Chip(text: chip, late: line.due),
            if (paid > 0)
              Text(
                l10n.finCollectAlreadyPaid(
                  MoneyFormat.compact(Money(paid, line.feeCurrency)),
                ),
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.feeStatusPaid,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _amount(AppLocalizations l10n) {
    final o = outcome;
    final settles = o?.settles ?? false;
    final caption = !line.checked
        ? l10n.finCollectRemaining
        : settles
        ? l10n.finCollectSettledWhole
        : line.splits
        ? l10n.finCollectOutOf(
            MoneyFormat.compact(Money(line.remainingCents, line.feeCurrency)),
          )
        : l10n.finCollectDeposit;
    final cents = line.checked && o != null
        ? o.allocationCents
        : line.remainingCents;
    final ink = !line.checked
        ? AppColors.error
        : settles
        ? AppColors.feeStatusPaid
        : AppColors.feeStatusPartial;
    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            caption,
            textAlign: TextAlign.end,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            MoneyFormat.compact(Money(cents, line.feeCurrency)),
            textAlign: TextAlign.end,
            style: AppTypography.titleMedium.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool late;

  const _Chip({required this.text, required this.late});

  @override
  Widget build(BuildContext context) {
    final ink = late
        ? AppColors.finCollectLateInk
        : AppColors.finCollectNextInk;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 4,
      ),
      decoration: BoxDecoration(
        color: late ? AppColors.gestureDangerSoft : AppColors.finCollectSwitch,
        borderRadius: AppRadius.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            late ? Icons.error_outline : Icons.calendar_today_outlined,
            size: AppDimensions.finCollectChipIcon,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              text,
              style: AppTypography.labelSmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
