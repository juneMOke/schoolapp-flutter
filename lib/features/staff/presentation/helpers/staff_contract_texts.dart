import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots d'un contrat sur la page agent : son titre long, sa phrase, et
/// comment son montant se dit.
abstract final class StaffContractTexts {
  static String title(AppLocalizations l10n, StaffContractKind? kind) =>
      switch (kind) {
        StaffContractKind.permanent => l10n.staffContractPermanent,
        StaffContractKind.vacataire => l10n.hrAgentVacataire,
        StaffContractKind.conventionne => l10n.staffContractConventionne,
        null => l10n.staffContractNone,
      };

  static String phrase(AppLocalizations l10n, StaffContractKind kind) =>
      switch (kind) {
        StaffContractKind.permanent => l10n.hrAgentPermanentPhrase,
        StaffContractKind.vacataire => l10n.hrAgentVacatairePhrase,
        StaffContractKind.conventionne => l10n.hrAgentConventionnePhrase,
      };

  static String mode(AppLocalizations l10n, StaffPayMode mode) =>
      switch (mode) {
        StaffPayMode.hourly => l10n.hrAgentHours,
        StaffPayMode.monthlyFlat => l10n.hrAgentFlat,
      };

  static String amountLabel(
    AppLocalizations l10n,
    StaffContractKind? kind,
    StaffPayMode? mode,
  ) => switch ((kind, mode)) {
    (StaffContractKind.vacataire, StaffPayMode.hourly) =>
      l10n.hrAgentHourlyRate,
    (StaffContractKind.vacataire, _) => l10n.hrAgentFlat,
    _ => l10n.hrAgentSalary,
  };

  /// « 320,00 $ », « 6,00 $ / heure » — `null` si le contrat n'en a pas.
  static String? amount(AppLocalizations l10n, StaffContract contract) {
    final amount = contract.amount;
    if (amount == null) return null;
    final text = MoneyFormat.format(amount);
    return contract.payMode == StaffPayMode.hourly
        ? l10n.hrAgentPerHour(text)
        : text;
  }

  static String? bonus(StaffContract contract) =>
      contract.bonus == null ? null : MoneyFormat.format(contract.bonus!);
}
