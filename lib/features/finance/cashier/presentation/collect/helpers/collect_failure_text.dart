import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/cash_register_lock.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_reconciliation.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/counter_refusal_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'on dit à la caissière quand l'encaissement est retenu : le refus du
/// guichet, la caisse close, sinon « rien n'a été encaissé ».
String collectFailureText(AppLocalizations l10n, Failure? failure) =>
    switch (failure) {
      CounterRefusalFailure(:final refusal) => counterRefusalLabel(
        l10n,
        refusal,
      ),
      CashRegisterClosedFailure(:final currency) => l10n.cashRegisterClosedHeld(
        currency,
      ),
      LevelCorrectionHoldFailure() => l10n.levelCorrectionCollectionHeld,
      CollectBalanceChangedFailure() => l10n.finCollectBalanceChanged,
      _ => l10n.finCollectFailed,
    };
