import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_amount_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Calculer la monnaie à rendre » (Q5) : replié par défaut, il demande
/// l'argent posé dans chaque devise. Rien ne part au serveur (§2.5).
class CollectGiven extends StatefulWidget {
  final MoneyBag due;
  final Map<String, int> given;
  final void Function(String currency, int? cents) onGiven;

  const CollectGiven({
    super.key,
    required this.due,
    required this.given,
    required this.onGiven,
  });

  @override
  State<CollectGiven> createState() => _CollectGivenState();
}

class _CollectGivenState extends State<CollectGiven> {
  late bool _open = widget.given.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _open,
          child: TextButton.icon(
            onPressed: () => setState(() => _open = !_open),
            icon: Icon(
              _open ? Icons.expand_less : Icons.expand_more,
              size: AppDimensions.finCollectHeadPadding,
            ),
            label: Text(l10n.finCollectGivenOpen),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.bleuArdoise,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.zero,
              textStyle: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        EteeloDisclosure(
          open: _open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final m in CollectLook.ordered(widget.due.entries))
                _field(l10n, m, widget.given[m.currency]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(AppLocalizations l10n, Money due, int? given) {
    final diff = given == null ? 0 : given - due.amountInCents;
    String text(int cents) => MoneyFormat.compact(Money(cents, due.currency));
    return Padding(
      key: ValueKey(due.currency),
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CollectAmountField(
            label: l10n.finCollectGiven,
            currency: due.currency,
            cents: given,
            ink: CollectLook.ink(due.currency),
            onChanged: (c) => widget.onGiven(due.currency, c),
          ),
          if (diff != 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                diff > 0
                    ? '${l10n.finCollectChangeDue} · ${text(diff)}'
                    : l10n.finCollectGivenShort(text(-diff)),
                style: CollectLook.text(
                  diff > 0 ? AppColors.terreCuite : AppColors.error,
                  weight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
