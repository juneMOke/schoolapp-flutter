import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_advance_request.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_member_search.dart';

/// Une ligne du registre : une avance décaissée, ou une demande close sans
/// avance née (refusée ou retirée).
class PayrollAdvanceEntry extends Equatable {
  final SalaryAdvance? advance;
  final PayrollAdvanceRequest? request;

  const PayrollAdvanceEntry.paid(SalaryAdvance this.advance, this.request);

  const PayrollAdvanceEntry.closed(PayrollAdvanceRequest this.request)
    : advance = null;

  String get key => advance?.id ?? request!.expenseId;

  String get staffMemberId => advance?.staffMemberId ?? request!.staffMemberId;

  @override
  List<Object?> get props => [advance, request];
}

/// Ce que l'écran Avances & prêts compte et liste, lu sur la tablette.
class PayrollAdvancesRegister {
  final PayrollSnapshot snapshot;
  final List<PayrollAdvanceEntry> entries;

  /// Déposées ou approuvées : à valider d'abord, puis à décaisser.
  final List<PayrollAdvanceRequest> circuit;

  const PayrollAdvancesRegister._(this.snapshot, this.entries, this.circuit);

  factory PayrollAdvancesRegister.of(PayrollSnapshot snapshot) {
    final byExpense = {
      for (final request in snapshot.advanceRequests)
        request.expenseId: request,
    };
    final circuit = [
      for (final status in [ExpenseStatus.pending, ExpenseStatus.approved])
        for (final request in snapshot.advanceRequests)
          if (request.status == status) request,
    ];
    return PayrollAdvancesRegister._(snapshot, [
      for (final advance in snapshot.advances)
        PayrollAdvanceEntry.paid(advance, byExpense[advance.expenseId]),
      for (final request in snapshot.advanceRequests)
        if (_isClosed(request)) PayrollAdvanceEntry.closed(request),
    ], circuit);
  }

  static bool _isClosed(PayrollAdvanceRequest request) =>
      request.status == ExpenseStatus.refused ||
      request.status == ExpenseStatus.retracted;

  Iterable<SalaryAdvance> get ongoing =>
      snapshot.advances.where((a) => a.isOngoing);

  List<PayrollAdvanceRequest> inStatus(ExpenseStatus status) => [
    for (final request in circuit)
      if (request.status == status) request,
  ];

  /// Toutes les demandes, celles d'avant le circuit de dépense comprises.
  int get requestCount =>
      snapshot.advanceRequests.length +
      snapshot.advances.where((a) => a.expenseId == null).length;

  String? numberOf(String expenseId) => snapshot.advanceRequests
      .where((r) => r.expenseId == expenseId)
      .firstOrNull
      ?.number;

  bool get isEmpty => entries.isEmpty && circuit.isEmpty;

  static bool keeps(PayrollAdvanceFilter filter, PayrollAdvanceEntry entry) {
    final advance = entry.advance;
    return switch (filter) {
      PayrollAdvanceFilter.all => true,
      PayrollAdvanceFilter.ongoing => advance?.isOngoing ?? false,
      PayrollAdvanceFilter.settled => advance?.isSettled ?? false,
      PayrollAdvanceFilter.refused => advance == null,
    };
  }

  int count(PayrollAdvanceFilter filter) =>
      entries.where((entry) => keeps(filter, entry)).length;

  List<PayrollAdvanceEntry> visible(PayrollAdvanceFilter filter, String text) {
    final needle = text.trim();
    return [
      for (final entry in entries)
        if (keeps(filter, entry) && (needle.isEmpty || _matches(entry, needle)))
          entry,
    ];
  }

  bool _matches(PayrollAdvanceEntry entry, String needle) {
    final member = snapshot.member(entry.staffMemberId);
    return member != null && StaffMemberSearch.matches(member, needle);
  }
}
