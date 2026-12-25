import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_model.dart';

/// Ce qui manque à une saisie, dans l'ordre du formulaire : la première est
/// celle où l'on défile.
enum ExpenseFormIssue { voucher, title, precision, amount }

/// Les contrôles du formulaire v2 au moment de déposer.
abstract final class ExpenseFormChecks {
  /// « Divers » exige une précision (DEP-08) ; le serveur ne la refuse pas.
  static const String miscCode = 'DIVERS';

  static String? codeOf(List<ExpenseType> types, String id) =>
      types.where((t) => t.id == id).firstOrNull?.code;

  static bool isBankDeposit(List<ExpenseType> types, String id) =>
      codeOf(types, id) == ExpenseTiles.bankDepositCode;

  static List<ExpenseFormIssue> of(
    ExpenseFormModel form, {
    required String? typeCode,
    required bool missingVoucher,
  }) => [
    if (missingVoucher) ExpenseFormIssue.voucher,
    if (!form.hasTitle) ExpenseFormIssue.title,
    if (typeCode == miscCode && form.description.text.trim().isEmpty)
      ExpenseFormIssue.precision,
    if (form.cents == null) ExpenseFormIssue.amount,
  ];
}
