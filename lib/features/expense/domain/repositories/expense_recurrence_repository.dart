import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';

/// Les deux gestes d'une série, posés sur sa dépense d'origine et mis en
/// file. [note] s'écrit au fil, comme le commentaire que le serveur garde.
abstract interface class ExpenseRecurrenceRepository {
  Future<Either<Failure, Unit>> skip(
    Expense origin, {
    required DateTime dueDate,
    required String note,
    String? actorName,
  });

  /// Définitif.
  Future<Either<Failure, Unit>> stop(
    Expense origin, {
    required String note,
    String? actorName,
  });
}
