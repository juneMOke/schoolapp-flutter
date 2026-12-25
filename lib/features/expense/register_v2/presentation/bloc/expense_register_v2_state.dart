import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_view.dart';

enum ExpenseRegisterStatus { loading, ready, failure }

class ExpenseRegisterV2State extends Equatable {
  final ExpenseRegisterStatus status;
  final ExpenseRegisterSnapshot snapshot;
  final ExpenseRegisterPeriod period;
  final ExpenseRegisterFilter filter;
  final int page;
  final DateTime today;
  final Failure? failure;

  /// Le renvoi encore affiché en pastille.
  final ExpenseRegisterHandoff? origin;

  /// « Tout déplier ».
  final bool allOpen;

  /// Les jours dont l'état contredit [allOpen], par clé `YYYY-MM-DD`.
  final Set<String> toggledDays;
  final ExpenseRegisterV2View view;

  const ExpenseRegisterV2State._({
    required this.status,
    required this.snapshot,
    required this.period,
    required this.filter,
    required this.page,
    required this.today,
    required this.failure,
    required this.origin,
    required this.allOpen,
    required this.toggledDays,
    required this.view,
  });

  factory ExpenseRegisterV2State.initial({
    required ExpenseRegisterPeriod period,
    required DateTime today,
    ExpenseRegisterHandoff? handoff,
  }) => ExpenseRegisterV2State._compute(
    status: ExpenseRegisterStatus.loading,
    snapshot: ExpenseRegisterSnapshot.empty,
    period: handoff?.period ?? period,
    filter: handoff?.filter ?? ExpenseRegisterFilter.none,
    page: 0,
    today: today,
    failure: null,
    origin: handoff?.label == null ? null : handoff,
    allOpen: false,
    toggledDays: const {},
  );

  factory ExpenseRegisterV2State._compute({
    required ExpenseRegisterStatus status,
    required ExpenseRegisterSnapshot snapshot,
    required ExpenseRegisterPeriod period,
    required ExpenseRegisterFilter filter,
    required int page,
    required DateTime today,
    required Failure? failure,
    required ExpenseRegisterHandoff? origin,
    required bool allOpen,
    required Set<String> toggledDays,
  }) {
    final ids = origin?.ids;
    final view = ExpenseRegisterV2View.compute(
      snapshot: ids == null
          ? snapshot
          : ExpenseRegisterSnapshot(
              types: snapshot.types,
              expenses: [
                for (final e in snapshot.expenses)
                  if (ids.contains(e.id)) e,
              ],
              usdToCdf: snapshot.usdToCdf,
              anchor: snapshot.anchor,
              yearStart: snapshot.yearStart,
              messageCounts: snapshot.messageCounts,
            ),
      period: period,
      filter: filter,
      today: today,
    );
    return ExpenseRegisterV2State._(
      status: status,
      snapshot: snapshot,
      period: period,
      filter: filter,
      page: view.clampPage(page),
      today: today,
      failure: failure,
      origin: origin,
      allOpen: allOpen,
      toggledDays: toggledDays,
      view: view,
    );
  }

  /// [resetPage] : la question a changé, la liste repart de la première page,
  /// jours repliés.
  ExpenseRegisterV2State copyWith({
    ExpenseRegisterStatus? status,
    ExpenseRegisterSnapshot? snapshot,
    ExpenseRegisterPeriod? period,
    ExpenseRegisterFilter? filter,
    int? page,
    DateTime? today,
    Failure? failure,
    bool clearFailure = false,
    bool clearOrigin = false,
    bool? allOpen,
    Set<String>? toggledDays,
    bool resetPage = false,
  }) => ExpenseRegisterV2State._compute(
    status: status ?? this.status,
    snapshot: snapshot ?? this.snapshot,
    period: period ?? this.period,
    filter: filter ?? this.filter,
    page: resetPage ? 0 : page ?? this.page,
    today: today ?? this.today,
    failure: clearFailure ? null : failure ?? this.failure,
    origin: clearOrigin ? null : origin,
    allOpen: resetPage ? false : allOpen ?? this.allOpen,
    toggledDays: resetPage ? const {} : toggledDays ?? this.toggledDays,
  );

  /// Une recherche ou une liste précise s'ouvre dépliée (R3).
  bool get opensByDefault => allOpen || filter.hasText || origin?.ids != null;

  bool isOpen(ExpenseRegisterDay day) =>
      opensByDefault != toggledDays.contains(ExpenseDay.format(day.day));

  List<ExpenseRegisterDay> get days => view.pageOf(page);

  bool get everyDayOpen => days.isNotEmpty && days.every(isOpen);

  /// La base n'a encore rien rendu.
  bool get isFirstLoad =>
      status == ExpenseRegisterStatus.loading &&
      identical(snapshot, ExpenseRegisterSnapshot.empty);

  @override
  List<Object?> get props => [
    status,
    snapshot,
    period,
    filter,
    page,
    today,
    failure,
    origin,
    allOpen,
    toggledDays,
  ];
}
