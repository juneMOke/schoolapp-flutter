import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_texts.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_choice_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_info_line.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_synced_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le statut choisi demande de payer, dans un panneau à sa teinte :
/// mode et montant d'un vacataire, salaire d'un permanent, matricule SECOPE et
/// prime d'un conventionné.
class StaffContractPayFields extends StatelessWidget {
  final StaffContractDraft draft;
  final Map<StaffContractField, String> errors;
  final ValueChanged<StaffContractDraft Function(StaffContractDraft)> onChanged;

  const StaffContractPayFields({
    super.key,
    required this.draft,
    required this.errors,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = StaffContractTone.of(draft.kind);
    // Le montant d'un vacataire attend de savoir s'il se paie à l'heure ou au
    // forfait : le même chiffre ne veut pas dire la même chose.
    final asksAmount =
        draft.needsAmount && (!draft.isVacataire || draft.payMode != null);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gridGap),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: tone.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StaffFieldGrid(
            columns: draft.isVacataire ? 2 : 3,
            children: [
              if (draft.isVacataire) _mode(l10n),
              if (asksAmount) ...[
                _amount(l10n),
                _currency(
                  l10n.staffFieldCurrency,
                  draft.currency,
                  (code) => onChanged((d) => d.copyWith(currency: code)),
                ),
              ],
              if (draft.isConventionne) ..._conventionne(l10n),
            ],
          ),
          if (draft.payMode == StaffPayMode.hourly && draft.isVacataire)
            StaffInfoLine(l10n.hrAgentHoursInfo, color: tone.ink),
        ],
      ),
    );
  }

  Widget _mode(AppLocalizations l10n) => StaffChoiceField<StaffPayMode>(
    label: l10n.hrAgentPayMode,
    required: true,
    value: draft.payMode,
    errorText: errors[StaffContractField.payMode],
    options: {
      for (final mode in StaffPayMode.values)
        mode: StaffContractTexts.mode(l10n, mode),
    },
    onChanged: (mode) => onChanged((d) => d.copyWith(payMode: () => mode)),
  );

  Widget _amount(AppLocalizations l10n) => StaffSyncedTextInput(
    value: draft.amount,
    label: StaffContractTexts.amountLabel(l10n, draft.kind, draft.payMode),
    required: true,
    keyboardType: EteeloTextInputType.number,
    capitalization: EteeloTextCapitalization.none,
    errorText: errors[StaffContractField.amount],
    onChanged: (v) => onChanged((d) => d.copyWith(amount: v)),
  );

  List<Widget> _conventionne(AppLocalizations l10n) => [
    StaffSyncedTextInput(
      value: draft.secopeNumber,
      label: l10n.staffFieldSecope,
      required: true,
      capitalization: EteeloTextCapitalization.none,
      errorText: errors[StaffContractField.secope],
      onChanged: (v) => onChanged((d) => d.copyWith(secopeNumber: v)),
    ),
    StaffSyncedTextInput(
      value: draft.bonus,
      label: l10n.hrAgentBonus,
      placeholder: l10n.hrAgentOptional,
      keyboardType: EteeloTextInputType.number,
      capitalization: EteeloTextCapitalization.none,
      errorText: errors[StaffContractField.bonus],
      onChanged: (v) => onChanged((d) => d.copyWith(bonus: v)),
    ),
    _currency(
      l10n.staffFieldBonusCurrency,
      draft.bonusCurrency,
      (code) => onChanged((d) => d.copyWith(bonusCurrency: code)),
    ),
  ];

  /// Dollar ou franc. Un ancien contrat tenu dans une autre devise la garde
  /// au choix : la retirer changerait son montant en silence.
  Widget _currency(
    String label,
    String selected,
    ValueChanged<String> onSelected,
  ) => StaffChoiceField<String>(
    label: label,
    value: selected,
    options: {
      for (final code in {CurrencyCode.usd, CurrencyCode.cdf, selected})
        code: '$code (${MoneyFormat.symbolOf(code)})',
    },
    onChanged: onSelected,
  );
}
