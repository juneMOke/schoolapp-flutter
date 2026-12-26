import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_rise_on_change.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_change.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_messages.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_choice_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_day_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_info_line.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_synced_text_input.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_fields.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_kind_picker.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La saisie d'un contrat : son statut, ce qu'il paie, à partir de quand — et
/// ce que l'enregistrement en fera pour un agent qui en a déjà un.
class StaffContractEditor extends StatelessWidget {
  final StaffAgentState state;
  final StaffContractDraft contract;
  final ValueChanged<StaffContractDraft Function(StaffContractDraft)> onChanged;

  const StaffContractEditor({
    super.key,
    required this.state,
    required this.contract,
    required this.onChanged,
  });

  /// Changer de statut vide le mode de paie, propre au vacataire ; retoucher
  /// le même ne perd rien.
  void _pick(StaffContractKind kind) => onChanged(
    (d) =>
        kind == d.kind ? d : d.copyWith(kind: () => kind, payMode: () => null),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final errors = StaffContractMessages.of(
      l10n,
      state.visibleContractErrors,
      draft: contract,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StaffContractKindPicker(selected: contract.kind, onChanged: _pick),
        if (errors[StaffContractField.kind] case final error?)
          StaffFieldErrorText(error),
        StaffRiseOnChange(
          value: contract.kind,
          child: contract.kind == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.gridGap),
                    StaffContractPayFields(
                      draft: contract,
                      errors: errors,
                      onChanged: onChanged,
                    ),
                    const SizedBox(height: AppSpacing.gridGap),
                    StaffFieldGrid(columns: 2, children: _period(l10n, errors)),
                    ..._consequences(context, l10n),
                  ],
                ),
        ),
      ],
    );
  }

  List<Widget> _period(
    AppLocalizations l10n,
    Map<StaffContractField, String> errors,
  ) => [
    StaffDayField(
      label: l10n.hrAgentEffectiveFrom,
      value: contract.effectiveFrom,
      required: true,
      errorText: errors[StaffContractField.effectiveFrom],
      onChanged: (v) => onChanged((d) => d.copyWith(effectiveFrom: () => v)),
    ),
    StaffDayField(
      label: l10n.hrAgentEndsOn,
      value: contract.endsOn,
      clearable: true,
      errorText: errors[StaffContractField.endsOn],
      onChanged: (v) => onChanged((d) => d.copyWith(endsOn: () => v)),
    ),
    if (state.contractChange is CorrectStaffContractPeriod)
      StaffFieldSpan(
        span: 2,
        child: StaffSyncedTextInput(
          value: contract.reason,
          label: l10n.hrAgentCorrectionReason,
          placeholder: l10n.hrAgentOptional,
          onChanged: (v) => onChanged((d) => d.copyWith(reason: v)),
        ),
      ),
  ];

  /// La paie d'un mois se calcule sur un seul contrat : le dire avant
  /// d'enregistrer, pas à la paie.
  List<Widget> _consequences(BuildContext context, AppLocalizations l10n) {
    final change = state.contractChange;
    final from = DateTime.tryParse(contract.effectiveFrom ?? '');
    if (state.isCreating || change is NoStaffContractChange || from == null) {
      return const [];
    }
    if (change is CorrectStaffContractPeriod &&
        change.original.effectiveFrom != contract.effectiveFrom) {
      // Seule la fin du contrat en vigueur a bougé.
      final end = contract.endsOn;
      return [
        StaffInfoLine(
          end == null
              ? l10n.hrAgentEndRemoved
              : l10n.hrAgentEndMoved(formatIsoDay(end)),
        ),
      ];
    }
    final resuming = change is NewStaffContractPeriod
        ? StaffContractChanges.resumingAfter(contract, state.contracts)
        : null;
    return [
      if (change is CorrectStaffContractPeriod)
        StaffInfoLine(l10n.hrAgentCorrectionInfo),
      if (resuming != null) ...[
        const SizedBox(height: AppSpacing.md),
        EteeloNotice.warning(
          l10n.hrAgentPreviousResumes(
            formatIsoDay(contract.endsOn!),
            formatIsoDay(resuming.effectiveFrom),
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      EteeloNotice.warning(
        l10n.hrAgentPayWarning(
          MaterialLocalizations.of(context).formatMonthYear(from),
        ),
      ),
    ];
  }
}
