import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_amount_field.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_conversion.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_currency_switch.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une tranche ouverte (R5, R6) : case, libellé, échéance ; à droite « réglé
/// en entier » / « acompte » (cochée) ou « reste à payer ». Cochée, elle
/// s'ouvre sur « Il paie en » et le montant (M8).
class CollectLineCard extends StatelessWidget {
  final CollectLine line;
  final CollectOutcome? outcome;
  final Color edge;
  final DateTime today;
  final int? rateMicros;

  /// Carte étroite (téléphone, texte agrandi) : les champs s'empilent.
  final bool stacked;
  final VoidCallback onToggle;
  final ValueChanged<String> onPayIn;
  final void Function(int? cents, CollectDriver driver) onTyped;

  const CollectLineCard({
    super.key,
    required this.line,
    required this.outcome,
    required this.edge,
    required this.today,
    required this.rateMicros,
    required this.stacked,
    required this.onToggle,
    required this.onPayIn,
    required this.onTyped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final checked = line.checked;
    final duration = etDuration(context, AppMotion.standard);
    return AnimatedContainer(
      duration: duration,
      curve: AppMotion.outCurve,
      decoration: BoxDecoration(
        color: checked ? edge.withValues(alpha: 0.04) : AppColors.surface,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: checked ? edge.withValues(alpha: 0.55) : AppColors.border,
        ),
        // M8 : la ligne cochée prend une ombre.
        boxShadow: [
          if (checked)
            const BoxShadow(
              color: AppColors.rtbPanelShadow,
              blurRadius: AppSpacing.md,
              offset: Offset(0, AppSpacing.xs),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brMd,
        child: Stack(
          children: [
            // M8 : la bande du frais s'élargit de 4 à 6.
            AnimatedPositioned(
              duration: etDuration(context, AppMotion.entrance),
              curve: AppMotion.outCurve,
              left: 0,
              top: 0,
              bottom: 0,
              width: checked
                  ? AppDimensions.finCollectEdgeChecked
                  : AppDimensions.finBillAccountEdge,
              child: ColoredBox(color: edge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md + AppDimensions.finBillAccountEdge,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _head(context, l10n),
                  EteeloDisclosure(open: checked, child: _body(l10n)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _head(BuildContext context, AppLocalizations l10n) {
    final i = line.installment;
    final fee = line.fee;
    final title = fee.installments.length > 1
        ? '${fee.name} · ${i.label}'
        : fee.name;
    final day = AccountText.dayOf(i.dueAt);
    final chip = day == null
        ? null
        : line.due
        ? l10n.finCollectDueOn(AccountText.shortDay(day, l10n))
        : l10n.finCollectDueAt(
            AccountText.shortDay(day, l10n),
            AccountText.until(day, today, l10n),
          );
    final o = outcome;
    final settles = o?.settles ?? false;
    final caption = !line.checked
        ? l10n.finCollectRemaining
        : settles
        ? l10n.finCollectSettledWhole
        : l10n.finCollectDeposit;
    final amount = line.checked && o != null
        ? o.allocationCents
        : line.remainingCents;
    final amountInk = !line.checked
        ? AppColors.error
        : settles
        ? AppColors.feeStatusPaid
        : AppColors.feeStatusPartial;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.square(
          dimension: AppDimensions.minTouchTarget,
          // M8 : la case rebondit (sans rebond en mouvement réduit).
          child: EtBump(
            trigger: line.checked,
            child: Checkbox(
              value: line.checked,
              onChanged: (_) => onToggle(),
              activeColor: edge,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          flex: 3,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (chip != null) ...[
                    const SizedBox(height: AppSpacing.xs / 2),
                    _Chip(text: chip, late: line.due),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          flex: 2,
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    caption,
                    textAlign: TextAlign.end,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    MoneyFormat.compact(Money(amount, line.feeCurrency)),
                    textAlign: TextAlign.end,
                    style: AppTypography.titleMedium.copyWith(
                      color: amountInk,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _body(AppLocalizations l10n) {
    final label = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
    );
    final switcher = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Text(l10n.finCollectPaysIn, style: label),
        ),
        CollectCurrencySwitch(
          feeCurrency: line.feeCurrency,
          value: line.payIn,
          canConvert: rateMicros != null,
          onChanged: onPayIn,
        ),
      ],
    );
    final rate = rateMicros;
    if (line.converted && rate != null) {
      return Padding(
        padding: EdgeInsets.only(
          left: stacked ? 0 : AppDimensions.minTouchTarget,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            stacked
                ? switcher
                : Row(
                    children: [
                      Expanded(child: switcher),
                      const Spacer(),
                    ],
                  ),
            const SizedBox(height: AppSpacing.md),
            CollectConversion(
              line: line,
              outcome: outcome,
              rateMicros: rate,
              stacked: stacked,
              onTyped: onTyped,
            ),
          ],
        ),
      );
    }
    final all = MoneyFormat.compact(
      Money(line.remainingCents, line.feeCurrency),
    );
    final field = CollectAmountField(
      label: l10n.finCollectAmountPaid,
      currency: line.feeCurrency,
      cents: line.typedCents ?? line.remainingCents,
      allLabel: l10n.finCollectAll(all),
      onAll: () => onTyped(null, CollectDriver.value),
      onChanged: (c) => onTyped(c, CollectDriver.value),
    );
    return Padding(
      padding: EdgeInsets.only(
        left: stacked ? 0 : AppDimensions.minTouchTarget,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                switcher,
                const SizedBox(height: AppSpacing.sm),
                field,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: switcher),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: field),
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
    final ink = late ? AppColors.error : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: late ? AppColors.gestureDangerSoft : AppColors.surfaceAlt,
        borderRadius: AppRadius.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            late ? Icons.error_outline : Icons.calendar_today_outlined,
            size: AppDimensions.detailMiniIconSize,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              text,
              style: AppTypography.labelSmall.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
