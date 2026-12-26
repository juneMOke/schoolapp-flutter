import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';

/// Récente, à signaler (3 jours), en retard (7 jours) — contrat v2 §1.2.
enum ExpenseAgeLevel {
  recent('RECENT'),
  notice('NOTICE'),
  late('LATE');

  const ExpenseAgeLevel(this.wireValue);

  final String wireValue;
}

/// Depuis combien de jours une dépense attend le geste suivant.
class ExpenseAge extends Equatable {
  static const int noticeDays = 3;
  static const int lateDays = 7;

  final int days;

  const ExpenseAge(this.days);

  /// Entre deux **jours** de l'école ; jamais négatif, même si l'horloge du
  /// poste avance.
  factory ExpenseAge.between(DateTime sinceDay, {required DateTime today}) {
    final days = ExpenseDay.spanInclusive(sinceDay, today) - 1;
    return ExpenseAge(days < 0 ? 0 : days);
  }

  factory ExpenseAge.sinceInstant(DateTime since, {required DateTime today}) =>
      ExpenseAge.between(SchoolTime.today(since), today: today);

  /// L'attente de [expense] : une demande depuis son dépôt (ou son dernier
  /// retour en attente), une approuvée depuis la décision, une déclaration
  /// depuis son paiement. `null` quand plus rien n'est attendu.
  static ExpenseAge? of(Expense expense, {required DateTime today}) {
    if (expense.isPending) {
      return ExpenseAge.sinceInstant(
        expense.submittedAt ?? expense.clientUpdatedAt,
        today: today,
      );
    }
    if (expense.status == ExpenseStatus.approved) {
      final decidedAt = expense.decidedAt;
      return decidedAt == null
          ? ExpenseAge.between(expense.expenseDate, today: today)
          : ExpenseAge.sinceInstant(decidedAt, today: today);
    }
    final visa = expense.visaStatus;
    if (expense.isPaid && visa != null && visa != ExpenseVisaStatus.visaed) {
      return ExpenseAge.between(
        expense.paidOn ?? expense.expenseDate,
        today: today,
      );
    }
    return null;
  }

  ExpenseAgeLevel get level => days >= lateDays
      ? ExpenseAgeLevel.late
      : days >= noticeDays
      ? ExpenseAgeLevel.notice
      : ExpenseAgeLevel.recent;

  bool get isLate => level == ExpenseAgeLevel.late;

  @override
  List<Object?> get props => [days];
}
