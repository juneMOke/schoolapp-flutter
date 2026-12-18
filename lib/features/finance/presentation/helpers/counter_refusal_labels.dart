import 'package:school_app_flutter/features/finance/domain/rules/counter_reconciliation.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_error_codes.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le guichet dit d'un refus du guichet v2 — rendu avant l'écriture
/// (`CounterRefusalFailure`) ou par le serveur (422 d'un versement en file).
String counterRefusalLabel(AppLocalizations l10n, CounterRefusal refusal) =>
    switch (refusal) {
      CounterRefusal.tenderSumMismatch => l10n.counterRefusalTenderSumMismatch,
      CounterRefusal.tenderRoundingOutOfRange =>
        l10n.counterRefusalRoundingOutOfRange,
      CounterRefusal.changeGivenNotAllowed =>
        l10n.counterRefusalChangeGivenNotAllowed,
      CounterRefusal.mobileMoneyConversionNotAllowed =>
        l10n.counterRefusalMobileMoneyConversion,
      CounterRefusal.mobileMoneyReferenceRequired =>
        l10n.counterRefusalMobileMoneyReference,
      CounterRefusal.unknownTenderPivot =>
        l10n.counterRefusalUnknownTenderPivot,
      CounterRefusal.invalidExchangeRate => l10n.counterRefusalInvalidRate,
    };

/// Le refus du guichet v2 nommé en tête d'une raison d'échec d'outbox
/// (`last_error` d'un versement en `SYNC_ERROR`), dit au guichet ; `null`
/// pour toute autre raison, que l'écran affiche alors telle quelle.
String? counterRefusalLabelOfReason(AppLocalizations l10n, String? reason) {
  final refusal = CounterRefusal.fromCode(FinanceErrorCodes.codeOf(reason));
  return refusal == null ? null : counterRefusalLabel(l10n, refusal);
}
