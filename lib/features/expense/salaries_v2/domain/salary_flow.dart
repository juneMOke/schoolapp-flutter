import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';

enum SalaryFlowKind { salary, advance }

/// Une sortie d'argent vers un agent (R7) : un versement de salaire, ou une
/// avance le jour où elle est accordée. L'avance est lue dans la Paie
/// seulement — la dépense dont elle est née n'est pas comptée une seconde fois.
class SalaryFlow extends Equatable {
  final DateTime day;

  /// L'ordre des sorties d'un même jour.
  final String sortKey;
  final PayrollDisbursement? disbursement;
  final SalaryAdvance? advance;

  const SalaryFlow._(this.day, this.sortKey, this.disbursement, this.advance);

  factory SalaryFlow.salary(PayrollDisbursement d) {
    // Le jour de l'école, celui des clôtures de caisse — pas de la tablette.
    final at = DateTime.parse(d.paidAt);
    return SalaryFlow._(
      SchoolTime.today(at),
      at.toUtc().toIso8601String(),
      d,
      null,
    );
  }

  factory SalaryFlow.advance(SalaryAdvance a) =>
      SalaryFlow._(DateTime.parse(a.grantedOn), a.grantedOn, null, a);

  SalaryFlowKind get kind =>
      advance == null ? SalaryFlowKind.salary : SalaryFlowKind.advance;

  String get id => advance?.id ?? disbursement!.id;
  String get staffMemberId =>
      advance?.staffMemberId ?? disbursement!.staffMemberId;
  Money get amount => advance?.amount ?? disbursement!.amount;
  PayoutMode get mode => advance?.mode ?? disbursement!.mode;
  RecordSyncState get syncState =>
      advance?.syncState ?? disbursement!.syncState;

  /// Les sorties vivantes, la plus récente d'abord. Un versement annulé ou
  /// refusé n'en est pas une.
  static List<SalaryFlow> of(
    PayrollSnapshot snapshot, [
    PayrollPaymentBook book = PayrollPaymentBook.empty,
  ]) =>
      [
        for (final d in snapshot.disbursements)
          if (d.isLive) SalaryFlow.salary(d),
        // Un arriéré créé à la main sort de la même caisse.
        for (final m in book.manualDisbursements)
          if (m.disbursement.isLive) SalaryFlow.salary(m.disbursement),
        for (final a in snapshot.advances)
          if (a.isLive) SalaryFlow.advance(a),
      ]..sort((a, b) {
        final byDay = b.day.compareTo(a.day);
        if (byDay != 0) return byDay;
        final byTime = b.sortKey.compareTo(a.sortKey);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });

  static Map<String, int> totalsOf(Iterable<SalaryFlow> flows) {
    final result = <String, int>{};
    for (final flow in flows) {
      final money = flow.amount;
      result[money.currency] =
          (result[money.currency] ?? 0) + money.amountInCents;
    }
    return result;
  }

  @override
  List<Object?> get props => [day, sortKey, disbursement, advance];
}
