import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_split_wrap.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_header.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous le titre de l'ordre : d'où il vient, le net, ce qui est sorti.
class SalaryOrderHeader extends StatelessWidget {
  final SalaryOrder order;

  const SalaryOrderHeader({super.key, required this.order});

  /// D'où l'ordre vient, sous le titre.
  static String hintOf(BuildContext context, SalaryOrder order) {
    final l10n = AppLocalizations.of(context)!;
    final header = order.view.header;
    final validatedAt = header?.validatedAt;
    if (!order.isValidated) return l10n.depSalOrderIndicative;
    return validatedAt == null
        ? l10n.depSalSubOrders
        : l10n.depSalOrderFrom(
            PayrollLabels.day(context, validatedAt),
            header?.validatedBy ?? l10n.expenseNoValue,
          );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      for (final (net, currency) in SalaryLabels.parts(order.net))
        LayoutBuilder(
          builder: (context, box) {
            final l10n = AppLocalizations.of(context)!;
            final amount = _net(l10n, Money(net, currency));
            final pill = _status();
            final progress = order.isValidated
                ? _progress(l10n, currency)
                : null;
            if (box.maxWidth < AppBreakpoints.dialogCompactMax) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  ExpenseSplitWrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    start: amount,
                    end: pill,
                  ),
                  ?progress,
                ],
              );
            }
            return Row(
              spacing: AppSpacing.gridGap,
              children: [
                amount,
                if (progress != null)
                  Expanded(child: progress)
                else
                  const Spacer(),
                pill,
              ],
            );
          },
        ),
    ],
  );

  Widget _net(AppLocalizations l10n, Money net) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(MoneyFormat.format(net), style: AppTypography.depDialogAmount),
      Text(
        l10n.depSalOrderRef(
          order.isValidated ? l10n.depSalNetOrdered : l10n.depSalNetPreparing,
          order.agents.length,
        ),
        style: ExpenseDialogHeader.soft,
      ),
    ],
  );

  Widget _status() => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xs / 2),
      child: SalaryStatusPill(status: order.status),
    ),
  );

  Widget _progress(AppLocalizations l10n, String currency) {
    final progress = order.progressIn(currency);
    // Arrondi vers le bas : « 100 % » ne se dit que lorsque tout est versé.
    final percent = (progress * 100).floor();
    final paid = Money(order.paid[currency] ?? 0, currency);
    final style = AppTypography.depControl.copyWith(
      color: AppColors.kubaBannerOn,
      fontSize: 12,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.depSalOrderPaid(MoneyFormat.format(paid)),
                style: style,
              ),
            ),
            Text(l10n.depSalPercent(percent), style: style),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: AppRadius.brPill,
          child: LinearProgressIndicator(
            value: progress,
            minHeight: AppDimensions.depTdbShareBar,
            backgroundColor: AppColors.kubaBannerTile,
            color: progress >= 1
                ? AppColors.depTileDisbursed
                : AppColors.orDoux,
          ),
        ),
      ],
    );
  }
}
