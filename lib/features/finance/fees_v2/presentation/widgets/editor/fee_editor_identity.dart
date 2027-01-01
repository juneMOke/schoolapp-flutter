import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_currency_switch.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'identité du frais : nom, montant total, devise (une seule), nature.
/// La nature (le `feeCode` du contrat) n'est pas sur la maquette : elle
/// prend la place libre à côté de la devise.
class FeeEditorIdentity extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController total;
  final String currency;
  final String? feeCode;
  final List<FeeNature> natures;

  /// Une nature ne change pas une fois le frais créé (elle range ses
  /// créances) ; la devise non plus une fois facturé (le serveur le dit).
  final bool natureLocked;
  final ValueChanged<String> onCurrency;
  final ValueChanged<String> onNature;

  const FeeEditorIdentity({
    super.key,
    required this.name,
    required this.total,
    required this.currency,
    required this.feeCode,
    required this.natures,
    required this.natureLocked,
    required this.onCurrency,
    required this.onNature,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = MoneyFormat.symbolOf(currency);
    final nameField = EteeloTextInput(
      controller: name,
      label: l10n.finFeesEditorName,
      placeholder: l10n.finFeesEditorNameHint,
      capitalization: EteeloTextCapitalization.sentence,
    );
    final totalField = EteeloTextInput(
      controller: total,
      label: l10n.finFeesEditorTotal(symbol),
      placeholder: '0',
      keyboardType: EteeloTextInputType.number,
    );
    final currencyField = FeeCurrencySwitch(
      label: l10n.finFeesEditorCurrency,
      value: currency,
      onChanged: onCurrency,
      options: [
        (CurrencyCode.usd, l10n.finFeesEditorUsd),
        (CurrencyCode.cdf, l10n.finFeesEditorCdf),
      ],
    );
    final natureField = EteeloSelectInput<String>(
      label: l10n.finFeesEditorNature,
      minWidth: 0,
      readOnly: natureLocked,
      items: [
        for (final n in natures)
          EteeloSelectItem(value: n.code, label: n.label),
      ],
      value: feeCode,
      onChanged: (v) {
        if (v != null) onNature(v);
      },
    );
    return FeeEditorSection(
      child: LayoutBuilder(
        builder: (context, c) {
          final narrow = c.maxWidth < AppBreakpoints.dialogCompactMax;
          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                nameField,
                const SizedBox(height: AppSpacing.md),
                totalField,
                const SizedBox(height: AppSpacing.md),
                currencyField,
                const SizedBox(height: AppSpacing.md),
                natureField,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: nameField),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 2, child: totalField),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: currencyField),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 2, child: natureField),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
