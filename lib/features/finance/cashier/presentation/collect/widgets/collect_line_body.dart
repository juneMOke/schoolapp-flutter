import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_amount_field.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_conversion.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_currency_switch.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_deposit_note.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_field_label.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_resize.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_split.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la carte cochée ouvre : « Il paie en », le montant, et la
/// conversion quand la devise payée n'est pas celle du frais (R6).
class CollectLineBody extends StatelessWidget {
  final CollectLine line;
  final CollectOutcome? outcome;
  final int? rateMicros;
  final bool stacked;
  final ValueChanged<String> onPayIn;
  final void Function(int? cents, CollectDriver driver) onTyped;

  const CollectLineBody({
    super.key,
    required this.line,
    required this.outcome,
    required this.rateMicros,
    required this.stacked,
    required this.onPayIn,
    required this.onTyped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rate = rateMicros;
    final converts = line.converted && rate != null;
    // La bascule garde sa place dans l'arbre d'une devise à l'autre : c'est
    // ce qui laisse son curseur glisser (M9).
    return Padding(
      padding: EdgeInsets.fromLTRB(
        stacked
            ? AppDimensions.finCollectHeadPadding
            : AppDimensions.finCollectCheck +
                  AppDimensions.finCollectBodyIndent,
        0,
        AppDimensions.finCollectGap,
        AppDimensions.finCollectGap,
      ),
      child: CollectResize(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _switch(l10n, converts)),
                if (!stacked) ...[
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: converts ? const SizedBox.shrink() : _field(l10n),
                  ),
                ],
              ],
            ),
            if (converts) ...[
              const SizedBox(height: AppSpacing.sm),
              CollectConversion(
                line: line,
                outcome: outcome,
                rateMicros: rate,
                stacked: stacked,
                onTyped: onTyped,
              ),
            ] else if (stacked) ...[
              const SizedBox(height: AppSpacing.sm),
              _field(l10n),
            ],
            if (outcome case final o? when CollectDepositNote.shows(o)) ...[
              const SizedBox(height: AppSpacing.md),
              CollectDepositNote(outcome: o),
            ],
            if (line.splits) ...[
              const SizedBox(height: AppSpacing.md),
              CollectSplit(line: line, outcome: outcome),
            ],
          ],
        ),
      ),
    );
  }

  Widget _switch(AppLocalizations l10n, bool converts) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      CollectFieldLabel(l10n.finCollectPaysIn, roomy: !stacked && !converts),
      CollectCurrencySwitch(
        feeCurrency: line.feeCurrency,
        value: line.payIn,
        canConvert: rateMicros != null,
        onChanged: onPayIn,
      ),
    ],
  );

  Widget _field(AppLocalizations l10n) => CollectAmountField(
    label: l10n.finCollectAmountPaid,
    currency: line.feeCurrency,
    cents: line.typedCents ?? line.remainingCents,
    ink: CollectLook.ink(line.feeCurrency),
    fill: AppColors.surfaceRaised,
    allLabel: l10n.finCollectAll(
      MoneyFormat.compact(Money(line.remainingCents, line.feeCurrency)),
    ),
    allSelected: outcome?.settles ?? false,
    onAll: () => onTyped(null, CollectDriver.value),
    onChanged: (c) => onTyped(c, CollectDriver.value),
  );
}
