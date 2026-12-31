import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_member_search.dart';

/// Les comptes que montre la liste ; [wire] est la valeur de l'adresse.
enum PayrollRecordsFilter {
  all(null),
  owed('doit'),
  loans('prets'),
  upToDate('a-jour');

  const PayrollRecordsFilter(this.wire);
  final String? wire;

  static PayrollRecordsFilter fromWire(String? value) =>
      values.firstWhere((filter) => filter.wire == value, orElse: () => all);

  bool keeps(PayrollStaffAccount account) => switch (this) {
    all => true,
    owed => account.isOwed,
    loans => account.hasLoans,
    upToDate => !account.isOwed,
  };
}

class PayrollRecordsQuery extends Equatable {
  final PayrollRecordsFilter filter;
  final String text;

  const PayrollRecordsQuery({
    this.filter = PayrollRecordsFilter.all,
    this.text = '',
  });

  List<PayrollStaffAccount> apply(
    List<PayrollStaffAccount> accounts,
    PayrollSnapshot snapshot,
  ) {
    final needle = text.trim();
    return [
      for (final account in accounts)
        if (filter.keeps(account) &&
            (needle.isEmpty || _matches(account, snapshot, needle)))
          account,
    ];
  }

  static bool _matches(
    PayrollStaffAccount account,
    PayrollSnapshot snapshot,
    String needle,
  ) {
    final member = snapshot.member(account.staffMemberId);
    return member != null && StaffMemberSearch.matches(member, needle);
  }

  @override
  List<Object?> get props => [filter, text];
}
