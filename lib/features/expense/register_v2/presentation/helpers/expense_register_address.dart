import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

/// Le Registre tel qu'il vit dans l'adresse : un F5, un lien ou Précédent
/// rouvre la même liste. La frappe et la page ne créent pas d'historique.
abstract final class ExpenseRegisterAddress {
  static const periodParam = 'periode';
  static const fromParam = 'du';
  static const toParam = 'au';
  static const statusParam = 'statut';
  static const visaParam = 'visa';
  static const typesParam = 'types';
  static const sourceParam = 'source';
  static const currencyParam = 'devise';
  static const textParam = 'q';
  static const pageParam = 'page';

  static const keys = [
    periodParam,
    fromParam,
    toParam,
    statusParam,
    visaParam,
    typesParam,
    sourceParam,
    currencyParam,
    textParam,
    pageParam,
  ];
  static const quietKeys = {textParam, pageParam};

  static Map<String, String?> toParams(
    ExpenseRegisterPeriod period,
    ExpenseRegisterFilter filter,
    int page,
  ) => {
    periodParam: period.scope.name,
    fromParam: period.range?.fromKey,
    toParam: period.range?.toKey,
    statusParam: filter.status?.wireValue,
    visaParam: filter.visa?.name,
    typesParam: filter.typeIds.isEmpty
        ? null
        : (filter.typeIds.toList()..sort()).join(','),
    sourceParam: filter.source?.wireValue,
    currencyParam: filter.currency,
    textParam: filter.hasText ? filter.text.trim() : null,
    pageParam: page > 0 ? '${page + 1}' : null,
  };

  /// `null` quand l'adresse ne dit rien d'une période : la session décide.
  static ExpenseRegisterPeriod? periodOf(Map<String, String?> v) {
    final scope = ExpenseRegisterScope.values.asNameMap()[v[periodParam]];
    if (scope == null) return null;
    if (scope != ExpenseRegisterScope.custom) {
      return ExpenseRegisterPeriod(scope);
    }
    final from = ExpenseDay.tryParse(v[fromParam]);
    final to = ExpenseDay.tryParse(v[toParam]);
    if (from == null || to == null || to.isBefore(from)) return null;
    return ExpenseRegisterPeriod.custom(ExpenseDateRange(from: from, to: to));
  }

  static ExpenseRegisterFilter filterOf(Map<String, String?> v) {
    final status = v[statusParam];
    return ExpenseRegisterFilter(
      typeIds: {
        for (final id in (v[typesParam] ?? '').split(','))
          if (id.isNotEmpty) id,
      },
      status: ExpenseStatus.values
          .where((s) => s.wireValue == status)
          .firstOrNull,
      visa: ExpenseVisaFilter.values.asNameMap()[v[visaParam]],
      source: ExpenseFundingSource.values
          .where((s) => s.wireValue == v[sourceParam])
          .firstOrNull,
      currency: switch (v[currencyParam]?.trim()) {
        final code? when code.isNotEmpty => code,
        _ => null,
      },
      text: v[textParam] ?? '',
    );
  }

  static int pageOf(Map<String, String?> v) {
    final page = int.tryParse(v[pageParam] ?? '');
    return page != null && page > 1 ? page - 1 : 0;
  }
}
