import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_address.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';

/// Dépenses salariales telle qu'elle vit dans l'adresse : l'onglet et les
/// filtres du journal.
abstract final class SalariesAddress {
  static const tabParam = 'onglet';
  static const modeParam = 'mode';
  static const kindParam = 'nature';

  static const keys = [
    tabParam,
    modeParam,
    kindParam,
    ExpenseRegisterAddress.periodParam,
    ExpenseRegisterAddress.fromParam,
    ExpenseRegisterAddress.toParam,
  ];

  static Map<String, String?> toParams(SalariesQuestion q) {
    final flows = q.tab == SalariesTab.flows;
    return {
      tabParam: q.tab.name,
      modeParam: flows ? q.mode?.name : null,
      kindParam: flows ? q.kind?.name : null,
      ExpenseRegisterAddress.periodParam: flows ? q.period.scope.name : null,
      ExpenseRegisterAddress.fromParam: flows ? q.period.range?.fromKey : null,
      ExpenseRegisterAddress.toParam: flows ? q.period.range?.toKey : null,
    };
  }

  static SalariesQuestion questionOf(Map<String, String?> v) =>
      SalariesQuestion(
        tab: SalariesTab.values.asNameMap()[v[tabParam]] ?? SalariesTab.orders,
        mode: PayoutMode.values.asNameMap()[v[modeParam]],
        kind: SalaryFlowKind.values.asNameMap()[v[kindParam]],
        period:
            ExpenseRegisterAddress.periodOf(v) ?? ExpenseRegisterPeriod.initial,
      );
}
