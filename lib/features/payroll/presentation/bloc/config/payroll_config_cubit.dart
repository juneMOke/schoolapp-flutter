import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_settings_history_use_cases.dart';

enum PayrollHistoryLoad { loading, ready, failure }

/// Ce qu'a donné un enregistrement ; la saisie, elle, reste à l'écran.
enum PayrollConfigOutcome {
  saved,

  /// Le réseau manque : rien n'est parti.
  offline,

  /// Un enregistrement d'avant attend encore son envoi.
  busy,

  /// Un autre poste a enregistré entre-temps : le barème a été relu, rien
  /// n'est rejoué.
  changedElsewhere,
  invalid,
  forbidden,
  failed,
}

typedef PayrollConfigSave = ({
  PayrollConfigOutcome outcome,
  PayrollSettings? settings,
});

class PayrollConfigState extends Equatable {
  final bool saving;
  final PayrollHistoryLoad history;
  final Failure? historyFailure;
  final List<PayrollSettingsVersion> versions;

  const PayrollConfigState({
    this.saving = false,
    this.history = PayrollHistoryLoad.loading,
    this.historyFailure,
    this.versions = const [],
  });

  PayrollConfigState copyWith({
    bool? saving,
    PayrollHistoryLoad? history,
    Failure? Function()? historyFailure,
    List<PayrollSettingsVersion>? versions,
  }) => PayrollConfigState(
    saving: saving ?? this.saving,
    history: history ?? this.history,
    historyFailure: historyFailure == null
        ? this.historyFailure
        : historyFailure(),
    versions: versions ?? this.versions,
  );

  @override
  List<Object?> get props => [saving, history, historyFailure, versions];
}

/// RH · Paie ▸ Configuration : enregistrer en ligne sur la version vue, et
/// l'historique. Le barème lui-même se lit sur la tablette.
class PayrollConfigCubit extends Cubit<PayrollConfigState> {
  final SavePayrollSettingsOnlineUseCase _save;
  final GetPayrollSettingsVersionsUseCase _versions;
  final ConnectivityService _connectivity;

  /// Fait redescendre le socle, qui porte les réglages.
  final Future<void> Function() _reread;

  PayrollConfigCubit({
    required SavePayrollSettingsOnlineUseCase save,
    required GetPayrollSettingsVersionsUseCase versions,
    required ConnectivityService connectivity,
    required Future<void> Function() reread,
  }) : _save = save,
       _versions = versions,
       _connectivity = connectivity,
       _reread = reread,
       super(const PayrollConfigState());

  Future<void> loadHistory() async {
    if (state.versions.isEmpty) {
      emit(state.copyWith(history: PayrollHistoryLoad.loading));
    }
    final result = await _versions();
    if (isClosed) return;
    result.fold(
      // Une relecture qui échoue garde l'historique affiché.
      (failure) => state.versions.isNotEmpty
          ? null
          : emit(
              state.copyWith(
                history: PayrollHistoryLoad.failure,
                historyFailure: () => failure,
              ),
            ),
      (versions) => emit(
        state.copyWith(
          history: PayrollHistoryLoad.ready,
          historyFailure: () => null,
          versions: versions,
        ),
      ),
    );
  }

  /// Enregistre [settings] sur la version qu'il porte. Rend, au succès, le
  /// barème tel que le serveur l'a rangé.
  Future<PayrollConfigSave> save(PayrollSettings settings) async {
    if (state.saving) {
      return (outcome: PayrollConfigOutcome.busy, settings: null);
    }
    emit(state.copyWith(saving: true));
    final result = await _save(
      settings,
      online: await _connectivity.isOnline(),
    );
    final saved = result.fold((_) => null, (settings) => settings);
    final outcome = result.fold(_outcomeOf, (_) => PayrollConfigOutcome.saved);
    if (outcome == PayrollConfigOutcome.changedElsewhere) {
      await _pull();
    }
    if (isClosed) return (outcome: outcome, settings: saved);
    emit(state.copyWith(saving: false));
    if (outcome == PayrollConfigOutcome.saved ||
        outcome == PayrollConfigOutcome.changedElsewhere) {
      unawaited(loadHistory());
    }
    return (outcome: outcome, settings: saved);
  }

  /// Relit le barème et l'historique.
  Future<void> refresh() => Future.wait([_pull(), loadHistory()]);

  Future<void> _pull() async {
    try {
      await _reread();
    } catch (_) {
      // Le barème se relira à la prochaine synchronisation.
    }
  }

  static PayrollConfigOutcome _outcomeOf(Failure failure) => switch (failure) {
    PayrollPaymentRuleFailure(rule: PayrollPaymentRule.settingsChanged) =>
      PayrollConfigOutcome.changedElsewhere,
    PayrollPaymentRuleFailure(rule: PayrollPaymentRule.offline) ||
    NetworkFailure() => PayrollConfigOutcome.offline,
    PayrollPaymentRuleFailure(rule: PayrollPaymentRule.busy) =>
      PayrollConfigOutcome.busy,
    PayrollPaymentRuleFailure() ||
    ValidationFailure() => PayrollConfigOutcome.invalid,
    UnauthorizedFailure() => PayrollConfigOutcome.forbidden,
    _ => PayrollConfigOutcome.failed,
  };
}
