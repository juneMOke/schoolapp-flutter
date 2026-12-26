import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_day.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';

enum ExpenseQueueV2Status { loading, ready, failure }

class ExpenseQueueV2State extends Equatable {
  final ExpenseQueueV2Status status;
  final ExpenseRegisterSnapshot snapshot;
  final ExpenseQueueQuestion question;
  final int page;
  final DateTime today;
  final Failure? failure;

  /// Les demandes cochées ; jamais une ligne qui n'attend plus.
  final Set<String> selection;

  /// Les jours ouverts ou fermés à la main, par clé `AAAA-MM-JJ`.
  final Map<String, bool> openDays;

  /// Les lignes tranchées, le temps de quitter la file (M6, M8).
  final Map<String, ExpenseGesture> leaving;

  /// Les décisions parties dont le serveur n'a pas encore accusé réception.
  final Set<String> sending;
  final ExpenseQueueV2View view;

  const ExpenseQueueV2State._({
    required this.status,
    required this.snapshot,
    required this.question,
    required this.page,
    required this.today,
    required this.failure,
    required this.selection,
    required this.openDays,
    required this.leaving,
    required this.sending,
    required this.view,
  });

  factory ExpenseQueueV2State.initial({
    required DateTime today,
    required ExpenseQueueQuestion question,
  }) => ExpenseQueueV2State._(
    status: ExpenseQueueV2Status.loading,
    snapshot: ExpenseRegisterSnapshot.empty,
    question: question,
    page: 0,
    today: today,
    failure: null,
    selection: const {},
    openDays: const {},
    leaving: const {},
    sending: const {},
    view: ExpenseQueueV2View.compute(
      snapshot: ExpenseRegisterSnapshot.empty,
      question: question,
      today: today,
    ),
  );

  ExpenseQueueV2State copyWith({
    ExpenseQueueV2Status? status,
    ExpenseRegisterSnapshot? snapshot,
    ExpenseQueueQuestion? question,
    int? page,
    DateTime? today,
    Failure? failure,
    bool clearFailure = false,
    Set<String>? selection,
    Map<String, bool>? openDays,
    Map<String, ExpenseGesture>? leaving,
    Set<String>? sending,
  }) {
    final same = snapshot == null && question == null && today == null;
    final view = same
        ? this.view
        : ExpenseQueueV2View.compute(
            snapshot: snapshot ?? this.snapshot,
            question: question ?? this.question,
            today: today ?? this.today,
          );
    final wanted = selection ?? this.selection;
    final pending = {for (final e in view.pending.expenses) e.id};
    return ExpenseQueueV2State._(
      status: status ?? this.status,
      snapshot: snapshot ?? this.snapshot,
      question: question ?? this.question,
      page: view.clampPage(page ?? this.page),
      today: today ?? this.today,
      failure: clearFailure ? null : failure ?? this.failure,
      selection: wanted.intersection(pending),
      openDays: openDays ?? this.openDays,
      leaving: leaving ?? this.leaving,
      sending: sending ?? this.sending,
      view: view,
    );
  }

  List<ExpenseQueueV2Day> get days => view.pageOf(page);

  /// Le premier jour de la page s'ouvre seul (R3).
  bool isOpen(ExpenseQueueV2Day day) =>
      openDays[ExpenseDay.format(day.day)] ??
      (days.isNotEmpty && days.first.day == day.day);

  bool get everyDayOpen => days.isNotEmpty && days.every(isOpen);

  /// Les demandes cochées, dans l'ordre de la file. Une décision en route
  /// n'en est plus : un second appui ne la reposerait pas.
  List<Expense> get selected => [
    for (final day in view.days)
      for (final e in day.expenses)
        if (selection.contains(e.id) &&
            !sending.contains(e.id) &&
            !leaving.containsKey(e.id))
          e,
  ];

  bool get allSelected =>
      view.pending.expenses.isNotEmpty &&
      selection.length == view.pending.expenses.length;

  bool isDaySelected(ExpenseQueueV2Day day) =>
      day.expenses.every((e) => selection.contains(e.id));

  bool get isFirstLoad =>
      status == ExpenseQueueV2Status.loading &&
      identical(snapshot, ExpenseRegisterSnapshot.empty);

  @override
  List<Object?> get props => [
    status,
    snapshot,
    question,
    page,
    today,
    failure,
    selection,
    openDays,
    leaving,
    sending,
  ];
}
