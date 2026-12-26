import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_repository.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

part 'expense_overview_state.dart';

/// Le Tableau de bord : les chiffres du serveur sur la période de la session.
/// Rien de local ne s'y ajoute. Une réponse arrivée après un changement de
/// période est jetée.
class ExpenseOverviewCubit extends Cubit<ExpenseOverviewState> {
  static const _default = ExpenseRegisterPeriod(ExpenseRegisterScope.year);

  final ExpenseOverviewRepository _repository;
  final ExpenseSnapshotSource _source;
  final ExpenseRegisterMemory _memory;
  final DateTime Function() _today;
  void Function()? _unwatch;
  int _ticket = 0;

  ExpenseOverviewCubit({
    required ExpenseOverviewRepository repository,
    required ExpenseSnapshotSource source,
    required ExpenseRegisterMemory memory,
    required DateTime Function() today,
  }) : _repository = repository,
       _source = source,
       _memory = memory,
       _today = today,
       super(
         ExpenseOverviewState(
           period: memory.periodOr(_default),
           cumulative: memory.cumulative,
           today: today(),
         ),
       ) {
    // Un taux ou une rubrique qui descend : la part locale suit.
    _unwatch = _source.watch(() => unawaited(_readLocal()));
  }

  Future<void> load() async {
    await Future.wait([_readLocal(), _fetch()]);
  }

  /// F5, la page tirée, la fin d'une synchro : mêmes questions, chiffres
  /// relus ; ceux d'avant restent si la lecture échoue.
  Future<void> refresh() => load();

  Future<void> _readLocal() async {
    final result = await _source.read();
    if (isClosed) return;
    result.fold((_) {}, (local) => emit(state.copyWith(local: local)));
  }

  Future<void> _fetch() async {
    final ticket = ++_ticket;
    final asked = state.period;
    final today = _today();
    emit(state.copyWith(today: today, busy: true, clearFailure: true));
    final result = await _repository.overview(asked, today: today);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      // Les chiffres d'une autre période ne répondent pas à celle-ci.
      (failure) => emit(
        state.copyWith(
          busy: false,
          failure: failure,
          clearOverview: state.answered != asked,
        ),
      ),
      (overview) => emit(
        state.copyWith(busy: false, overview: overview, answered: asked),
      ),
    );
  }

  void setPeriod(ExpenseRegisterPeriod period) {
    if (period == state.period) return;
    _memory.period = period;
    emit(state.copyWith(period: period));
    unawaited(_fetch());
  }

  void setCumulative(bool value) {
    _memory.cumulative = value;
    emit(state.copyWith(cumulative: value));
  }

  /// L'état tel que l'adresse le dit (lien, F5, Précédent).
  void applyAddress(ExpenseRegisterPeriod? period, {bool? cumulative}) {
    if (cumulative != null && cumulative != state.cumulative) {
      setCumulative(cumulative);
    }
    if (period == null || period.scope == ExpenseRegisterScope.all) return;
    setPeriod(period);
  }

  // ── Renvois ───────────────────────────────────────────────────────────

  /// « À ce jour » : le Registre s'ouvre sur toutes les dates (§1.2).
  void handOffToPay(String label) => _handOff(
    const ExpenseRegisterPeriod(ExpenseRegisterScope.all),
    const ExpenseRegisterFilter(status: ExpenseStatus.approved),
    label,
  );

  /// Un point à traiter ouvre exactement les dépenses qu'il compte.
  /// [currency] : seulement celles-là, quand le point n'en nomme qu'une.
  void handOffIds(Set<String> ids, String label, {String? currency}) =>
      _handOff(
        const ExpenseRegisterPeriod(ExpenseRegisterScope.all),
        ExpenseRegisterFilter(currency: currency),
        label,
        ids: ids,
      );

  /// Une barre, une rubrique ou une source : ce qui est sorti sur [range],
  /// ou sur toute la période.
  void handOffPaid({
    required String label,
    String? currency,
    ExpenseDateRange? range,
    Set<String> typeIds = const {},
    ExpenseFundingSource? source,
  }) => _handOff(
    switch (range ?? state.range) {
      final days? => ExpenseRegisterPeriod.custom(days),
      null => state.period,
    },
    ExpenseRegisterFilter(
      status: ExpenseStatus.paid,
      typeIds: typeIds,
      source: source,
      currency: currency,
    ),
    label,
  );

  void _handOff(
    ExpenseRegisterPeriod period,
    ExpenseRegisterFilter filter,
    String label, {
    Set<String>? ids,
  }) => _memory.handOff(
    ExpenseRegisterHandoff(
      period: period,
      filter: filter,
      label: label,
      ids: ids,
    ),
  );

  void askValidations({required bool visa}) => _memory.visaTab = visa;

  void askNewRequest() => _memory.askNewRequest();

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
