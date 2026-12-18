import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_currency_order.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';

import '../fee_schedule_fixture.dart';

/// Les repères et l'échéancier de la 4ème primaire de la maquette : 300 $ +
/// 85 000 FC, 7 échéances, au 5 septembre 2026.
void main() {
  final fees = FeeScheduleRules.classFees(demoItems, 'p4');
  final today = DateTime(2026, 9, 5);

  test('total de l’année par devise, jamais additionné (A6)', () {
    final total = FeeScheduleRules.total(fees);
    expect(FeeCurrencyOrder.entries(total), const [
      Money(30000, 'USD'),
      Money(8500000, 'CDF'),
    ]);
    expect(fees, hasLength(4));
    expect(FeeScheduleRules.installmentCount(fees), 7);
  });

  test('à payer à l’inscription : dû au plus tard le jour de la rentrée', () {
    final bag = FeeScheduleRules.atEnrollment(fees, DateTime(2026, 8, 31));
    expect(bag.entries, const [Money(8500000, 'CDF')]);
  });

  test('à payer à l’inscription : le jour de la rentrée compris (V5)', () {
    // La règle du contrat (dueDate ≤ début de l'année) prime sur la
    // maquette : une échéance du 01/09 entre dans « à l'inscription ».
    final bag = FeeScheduleRules.atEnrollment(fees, DateTime(2026, 9, 1));
    expect(FeeCurrencyOrder.entries(bag), const [
      Money(12000, 'USD'),
      Money(8500000, 'CDF'),
    ]);
  });

  test('déjà échu au 05/09 : le jour même compris (A4)', () {
    final due = FeeScheduleRules.dueBy(fees, today);
    expect(FeeCurrencyOrder.entries(due), const [
      Money(12000, 'USD'),
      Money(8500000, 'CDF'),
    ]);
    final onTheDay = FeeScheduleRules.dueBy(fees, DateTime(2026, 9, 1));
    expect(onTheDay.amountIn('USD'), const Money(12000, 'USD'));
  });

  test('prochaine échéance : la plus petite date après aujourd’hui', () {
    final next = FeeScheduleRules.next(fees, today)!;
    expect(next.fee.item.name, 'Activités parascolaires');
    expect(next.installment.rank, 1);
    expect(next.amount, const Money(1000, 'USD'));
    expect(FeeScheduleRules.next(fees, DateTime(2027, 7, 1)), isNull);
  });

  test('échéancier par mois avec le cumul depuis le début (R8)', () {
    final months = FeeScheduleRules.months(fees);
    expect(months.map((m) => m.month), [
      DateTime(2026, 8),
      DateTime(2026, 9),
      DateTime(2026, 10),
      DateTime(2027, 1),
      DateTime(2027, 2),
      DateTime(2027, 4),
    ]);
    expect(months[1].entries, hasLength(2));
    expect(months[1].cumulative.amountIn('USD'), const Money(12000, 'USD'));
    expect(months.last.cumulative.amountIn('USD'), const Money(30000, 'USD'));
    expect(months.last.cumulative.amountIn('CDF'), const Money(8500000, 'CDF'));
  });
}
