import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_window.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_stats_repository.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_period_resolver.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_period_memory.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

class ExpenseDashboardState extends Equatable {
  final ExpenseLoadStatus status;
  final ExpensePeriod period;

  /// Les bornes de la période **demandée**, résolues sur la tablette. Elles
  /// ne servent qu'à ancrer la requête et à étiqueter la barre en attendant
  /// la réponse : ce que les chiffres décrivent se lit sur [dashboard].
  final ExpenseDateRange requestedRange;

  final ExpenseStatsDashboard? dashboard;
  final Failure? failure;

  /// « ‹ » est-il permis ? Sur l'année scolaire, le serveur ne sait remonter
  /// qu'à l'année que le référentiel local nomme : la précédente.
  final bool canGoBack;

  /// Le référentiel local des types (couleur, icône, libellé court).
  final Map<String, ExpenseType> types;

  const ExpenseDashboardState({
    required this.status,
    required this.period,
    required this.requestedRange,
    this.dashboard,
    this.failure,
    this.canGoBack = true,
    this.types = const {},
  });

  bool get isLoading =>
      status == ExpenseLoadStatus.initial ||
      status == ExpenseLoadStatus.loading;

  /// La fenêtre affichée : celle que le serveur a bornée dès qu'il a répondu
  /// (son année commence au 1er du mois de rentrée), la demandée avant.
  ExpenseDateRange get shownRange {
    final context = dashboard?.context;
    if (status != ExpenseLoadStatus.ready || context == null) {
      return requestedRange;
    }
    return ExpenseDateRange(from: context.periodStart, to: context.periodEnd);
  }

  @override
  List<Object?> get props => [
    status,
    period,
    requestedRange,
    dashboard,
    failure,
    canGoBack,
    types,
  ];
}

/// Le tableau de bord : les chiffres **du serveur** sur la période partagée
/// avec le registre. Rien de local n'y est ajouté (F49). Un seul appel en vol
/// compte : une réponse arrivée après un changement de période est jetée.
class ExpenseDashboardCubit extends Cubit<ExpenseDashboardState> {
  final ExpenseStatsRepository _repository;
  final ExpensePeriodMemory _memory;

  /// Où déposer le renvoi vers le Registre v2 ; `null` hors application.
  final ExpenseRegisterMemory? _registerMemory;
  final DateTime Function() _now;
  int _ticket = 0;

  /// L'année scolaire précédente, lue une fois dans le référentiel local.
  String? _previousYearId;
  Map<String, ExpenseType> _types = const {};
  bool _localResolved = false;

  ExpenseDashboardCubit({
    required ExpenseStatsRepository repository,
    required ExpensePeriodMemory memory,
    ExpenseRegisterMemory? registerMemory,
    DateTime Function() now = DateTime.now,
  }) : _repository = repository,
       _memory = memory,
       _registerMemory = registerMemory,
       _now = now,
       super(
         ExpenseDashboardState(
           status: ExpenseLoadStatus.initial,
           period: memory.period,
           requestedRange: _resolve(memory.period, now()),
         ),
       );

  static ExpenseDateRange _resolve(ExpensePeriod period, DateTime today) =>
      ExpensePeriodResolver(today: today).rangeOf(period);

  Future<void> load() => _fetch(_memory.period);

  Future<void> retry() => _fetch(state.period);

  Future<void> _fetch(ExpensePeriod wanted) async {
    final ticket = ++_ticket;
    // Relu tant qu'il manque : un référentiel pas encore descendu au premier
    // affichage ne doit pas bloquer « ‹ » pour toute la vie de l'écran.
    if (!_localResolved || _previousYearId == null || _types.isEmpty) {
      _previousYearId = await _repository.previousAcademicYearId();
      _types = await _repository.localTypes();
      _localResolved = true;
      if (isClosed || ticket != _ticket) return;
    }
    final period = _reachable(wanted);
    // Une période ramenée (année que le serveur ne sait pas nommer) n'est pas
    // réécrite dans la mémoire partagée : le registre garde la sienne (F50).
    if (period == wanted) _memory.period = period;
    final range = _resolve(period, _now());
    emit(
      ExpenseDashboardState(
        status: ExpenseLoadStatus.loading,
        period: period,
        requestedRange: range,
        canGoBack: _canGoBack(period),
        types: _types,
      ),
    );
    final window = ExpenseStatsWindow.of(
      period,
      range,
      academicYearId:
          period.granularity == ExpenseGranularity.schoolYear &&
              period.offset < 0
          ? _previousYearId
          : null,
    );
    final result = await _repository.dashboard(window);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(
        ExpenseDashboardState(
          status: ExpenseLoadStatus.failure,
          period: period,
          requestedRange: range,
          failure: failure,
          canGoBack: _canGoBack(period),
          types: _types,
        ),
      ),
      (dashboard) => emit(
        ExpenseDashboardState(
          status: ExpenseLoadStatus.ready,
          period: period,
          requestedRange: range,
          dashboard: dashboard,
          canGoBack: _canGoBack(period),
          types: _types,
        ),
      ),
    );
  }

  /// Le registre peut remonter librement les années ; le serveur, lui, ne
  /// connaît une année que par son id. Une année que le référentiel ne nomme
  /// pas est ramenée à la plus ancienne qu'il nomme — jamais demandée sans
  /// id, ce qui rendrait l'année **courante** sous l'étiquette d'une autre.
  ExpensePeriod _reachable(ExpensePeriod period) {
    if (period.granularity != ExpenseGranularity.schoolYear) return period;
    final oldest = _previousYearId == null ? 0 : -1;
    return period.offset >= oldest
        ? period
        : ExpensePeriod(granularity: period.granularity, offset: oldest);
  }

  bool _canGoBack(ExpensePeriod period) =>
      period.granularity != ExpenseGranularity.schoolYear ||
      (period.offset == 0 && _previousYearId != null);

  void setPeriod(ExpensePeriod period) => unawaited(_fetch(period));

  void setGranularity(ExpenseGranularity value) =>
      setPeriod(state.period.withGranularity(value));

  void previousPeriod() {
    if (!state.canGoBack) return;
    setPeriod(state.period.previous());
  }

  void nextPeriod() => setPeriod(state.period.next());

  void currentPeriod() => setPeriod(state.period.current());

  /// « Voir le mois entier » — l'issue du vide : le mois de la journée ou de
  /// la semaine consultée.
  void showWholeMonth() => setPeriod(
    ExpensePeriod.monthOf(state.requestedRange.from, today: _now()),
  );

  /// Ouvre le registre filtré sur ce poste, au prochain affichage.
  void requestRegisterType(String typeId) => _registerMemory?.handOff(
    ExpenseRegisterHandoff(
      period: ExpenseRegisterPeriod.custom(state.requestedRange),
      filter: ExpenseRegisterFilter(typeIds: {typeId}),
    ),
  );
}
