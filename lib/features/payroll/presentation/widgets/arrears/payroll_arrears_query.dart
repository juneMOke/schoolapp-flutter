import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_member_search.dart';

/// Les origines du registre ; [wire] est la valeur de l'adresse.
enum PayrollArrearsFilter {
  all(null),
  deferred('differes'),
  unpaid('impayes'),
  prioritized('priorite'),
  manual('crees');

  const PayrollArrearsFilter(this.wire);
  final String? wire;

  static PayrollArrearsFilter fromWire(String? value) =>
      values.firstWhere((filter) => filter.wire == value, orElse: () => all);

  /// Les dettes que compte la tuile du même nom ; vide : toutes.
  Set<PayrollDebtOrigin> get origins => switch (this) {
    deferred => const {PayrollDebtOrigin.deferred},
    unpaid => const {PayrollDebtOrigin.unpaid, PayrollDebtOrigin.partial},
    manual => const {PayrollDebtOrigin.manual},
    _ => const {},
  };

  bool keeps(PayrollDebtor debtor) => switch (this) {
    all => true,
    prioritized => debtor.prioritized,
    _ => debtor.debts.any((debt) => origins.contains(debt.origin)),
  };
}

/// Ce que la liste montre : l'origine, un agent venu d'un autre écran, un nom.
class PayrollArrearsQuery extends Equatable {
  final PayrollArrearsFilter filter;
  final String? staffMemberId;
  final String text;

  const PayrollArrearsQuery({
    this.filter = PayrollArrearsFilter.all,
    this.staffMemberId,
    this.text = '',
  });

  PayrollArrearsQuery copyWith({
    PayrollArrearsFilter? filter,
    String? Function()? staffMemberId,
    String? text,
  }) => PayrollArrearsQuery(
    filter: filter ?? this.filter,
    staffMemberId: staffMemberId == null ? this.staffMemberId : staffMemberId(),
    text: text ?? this.text,
  );

  /// Les agents gardés, et de chacun les seules dettes de l'origine choisie :
  /// la somme des lignes est celle de la tuile.
  List<PayrollDebtor> apply(
    List<PayrollDebtor> debtors,
    PayrollSnapshot snapshot,
  ) {
    final needle = text.trim();
    final wanted = staffMemberId?.toLowerCase();
    final origins = filter.origins;
    return [
      for (final debtor in debtors)
        if (filter.keeps(debtor) &&
            (wanted == null || debtor.staffMemberId.toLowerCase() == wanted) &&
            (needle.isEmpty || _matches(debtor, snapshot, needle)))
          origins.isEmpty
              ? debtor
              : PayrollDebtor(
                  staffMemberId: debtor.staffMemberId,
                  debts: [
                    for (final debt in debtor.debts)
                      if (origins.contains(debt.origin)) debt,
                  ],
                ),
    ];
  }

  static bool _matches(
    PayrollDebtor debtor,
    PayrollSnapshot snapshot,
    String needle,
  ) {
    final member = snapshot.member(debtor.staffMemberId);
    return member != null && StaffMemberSearch.matches(member, needle);
  }

  @override
  List<Object?> get props => [filter, staffMemberId, text];
}
