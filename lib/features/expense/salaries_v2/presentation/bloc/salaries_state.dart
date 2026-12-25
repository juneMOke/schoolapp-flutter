import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';

enum SalariesStatus { loading, ready, failure }

class SalariesState extends Equatable {
  final SalariesStatus status;
  final Failure? failure;
  final PayrollSnapshot snapshot;
  final SalariesView view;
  final SalariesQuestion question;

  /// Les agents qui viennent d'être payés : leur ligne s'éclaire.
  final Set<String> lit;

  const SalariesState({
    required this.status,
    required this.snapshot,
    required this.view,
    required this.question,
    this.failure,
    this.lit = const {},
  });

  factory SalariesState.initial(DateTime today, SalariesQuestion question) =>
      SalariesState(
        status: SalariesStatus.loading,
        snapshot: PayrollSnapshot.empty,
        view: SalariesView(
          orders: const [],
          flows: const [],
          advances: const [],
          today: today,
        ),
        question: question,
      );

  bool get isReady => status == SalariesStatus.ready;

  String nameOf(String staffMemberId) =>
      snapshot.member(staffMemberId)?.fullName ?? staffMemberId;

  /// Les dates de la période du journal ; `null` : toutes.
  ExpenseDateRange? get range =>
      question.period.rangeOf(today: view.today, yearStart: yearStart);

  DateTime? get yearStart {
    // La rentrée de l'année en cours, au référentiel.
    DateTime? start;
    for (final year in snapshot.schoolYears) {
      final from = DateTime.tryParse(year.start ?? '');
      if (from == null || from.isAfter(view.today)) continue;
      if (start == null || from.isAfter(start)) start = from;
    }
    return start;
  }

  /// Les sorties de la période et de la nature, avant le mode.
  List<SalaryFlow> get flowsAllModes =>
      view.inPeriod(question, yearStart: yearStart, nameOf: nameOf);

  List<SalaryFlow> get flows => [
    for (final flow in flowsAllModes)
      if (question.mode == null || flow.mode == question.mode) flow,
  ];

  int countIn(PayoutMode mode) =>
      flowsAllModes.where((f) => f.mode == mode).length;

  /// Des versements que le serveur a refusés : l'argent est parti, ils se
  /// règlent dans le Livre de paie.
  List<PayrollDisbursement> get toRegularize =>
      PayrollLedger.toRegularize(snapshot);

  SalariesState copyWith({
    SalariesStatus? status,
    Failure? Function()? failure,
    PayrollSnapshot? snapshot,
    SalariesView? view,
    SalariesQuestion? question,
    Set<String>? lit,
  }) => SalariesState(
    status: status ?? this.status,
    failure: failure == null ? this.failure : failure(),
    snapshot: snapshot ?? this.snapshot,
    view: view ?? this.view,
    question: question ?? this.question,
    lit: lit ?? this.lit,
  );

  @override
  List<Object?> get props => [status, failure, snapshot, view, question, lit];
}
