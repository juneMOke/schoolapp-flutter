import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_validator.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes des refus d'un champ de contrat.
abstract final class StaffContractMessages {
  static Map<StaffContractField, String> of(
    AppLocalizations l10n,
    Map<StaffContractField, StaffContractError> errors, {
    required StaffContractDraft draft,
  }) => {
    for (final entry in errors.entries)
      entry.key: switch (entry.value) {
        StaffContractError.required => switch (entry.key) {
          StaffContractField.amount => _amountRequired(l10n, draft),
          StaffContractField.secope => l10n.hrAgentSecopeRequired,
          _ => l10n.staffFieldRequired,
        },
        StaffContractError.amountInvalid => l10n.staffContractAmountInvalid,
        StaffContractError.endBeforeStart => l10n.staffContractEndBeforeStart,
      },
  };

  static String _amountRequired(
    AppLocalizations l10n,
    StaffContractDraft draft,
  ) => switch ((draft.kind, draft.payMode)) {
    (StaffContractKind.vacataire, StaffPayMode.hourly) =>
      l10n.hrAgentRateRequired,
    (StaffContractKind.vacataire, _) => l10n.hrAgentFlatRequired,
    _ => l10n.hrAgentSalaryRequired,
  };
}
