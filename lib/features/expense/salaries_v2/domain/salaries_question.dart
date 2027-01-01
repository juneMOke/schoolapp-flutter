import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';

/// Les trois onglets de Dépenses salariales.
enum SalariesTab { orders, flows, advances }

/// Ce qu'on regarde : l'onglet, et les filtres du journal (R7).
class SalariesQuestion extends Equatable {
  final SalariesTab tab;
  final ExpenseRegisterPeriod period;

  /// `null` : tous les modes.
  final PayoutMode? mode;

  /// `null` : salaires et avances.
  final SalaryFlowKind? kind;
  final String search;

  const SalariesQuestion({
    this.tab = SalariesTab.orders,
    this.period = ExpenseRegisterPeriod.initial,
    this.mode,
    this.kind,
    this.search = '',
  });

  bool get hasFilter => mode != null || kind != null || search.isNotEmpty;

  SalariesQuestion copyWith({
    SalariesTab? tab,
    ExpenseRegisterPeriod? period,
    PayoutMode? Function()? mode,
    SalaryFlowKind? Function()? kind,
    String? search,
  }) => SalariesQuestion(
    tab: tab ?? this.tab,
    period: period ?? this.period,
    mode: mode == null ? this.mode : mode(),
    kind: kind == null ? this.kind : kind(),
    search: search ?? this.search,
  );

  @override
  List<Object?> get props => [tab, period, mode, kind, search];
}
