import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_notice.dart';

enum PayrollLoad { loading, ready, failure }

/// Les filtres du registre des avances (spec §10 bis) ; « Refusées » liste
/// les demandes closes, qui n'ont jamais fait naître d'avance.
enum PayrollAdvanceFilter { ongoing, settled, refused, all }

/// L'écran de la paie : ce que la tablette sait, le mois ouvert, son livre
/// composé, et les filtres en mémoire.
class PayrollState extends Equatable {
  final PayrollLoad load;
  final Failure? failure;
  final PayrollSnapshot snapshot;

  /// `YYYY-MM-DD` — borne la navigation et date les écritures.
  final String today;

  /// `YYYY-MM` : le livre affiché, ou le mois choisi dans une fiche.
  final String month;

  /// Le livre de [month], recomposé quand la tablette ou le mois change.
  final PayrollMonthView? view;

  /// Les livres de tous les mois tenus, pour la fiche d'un agent —
  /// recomposés à chaque lecture de la tablette.
  final List<PayrollMonthView> history;
  final PayrollAdvanceFilter advanceFilter;
  final PayrollNotice? notice;

  const PayrollState({
    required this.load,
    required this.snapshot,
    required this.today,
    required this.month,
    this.failure,
    this.view,
    this.history = const [],
    this.advanceFilter = PayrollAdvanceFilter.ongoing,
    this.notice,
  });

  factory PayrollState.initial(String today) => PayrollState(
    load: PayrollLoad.loading,
    snapshot: PayrollSnapshot.empty,
    today: today,
    month: today.substring(0, 7),
  );

  String get currentMonth => today.substring(0, 7);

  PayrollState copyWith({
    PayrollLoad? load,
    Failure? failure,
    bool clearFailure = false,
    PayrollSnapshot? snapshot,
    String? today,
    String? month,
    PayrollMonthView? view,
    List<PayrollMonthView>? history,
    PayrollAdvanceFilter? advanceFilter,
    PayrollNotice? notice,
  }) => PayrollState(
    load: load ?? this.load,
    failure: clearFailure ? null : failure ?? this.failure,
    snapshot: snapshot ?? this.snapshot,
    today: today ?? this.today,
    month: month ?? this.month,
    view: view ?? this.view,
    history: history ?? this.history,
    advanceFilter: advanceFilter ?? this.advanceFilter,
    notice: notice ?? this.notice,
  );

  @override
  List<Object?> get props => [
    load,
    failure,
    snapshot,
    today,
    month,
    view,
    history,
    advanceFilter,
    notice,
  ];
}
