import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_json.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';

import '../payroll_dashboard_samples.dart';

void main() {
  PayrollDashboard read([Map<String, dynamic>? json]) =>
      PayrollDashboardJson.fromJson(json ?? payrollDashboardSample());

  PayrollCircuitStep? current(PayrollDashboard dashboard) =>
      PayrollDashboardReading.currentStep(
        PayrollDashboardReading.steps(dashboard),
      );

  test('les étapes avancent avec le pointage, l envoi et la validation', () {
    expect(current(read()), PayrollCircuitStep.attendance);
    expect(
      current(read(payrollDashboardSample(attendanceClosed: true))),
      PayrollCircuitStep.prepared,
    );
    expect(
      current(
        read(
          payrollDashboardSample(attendanceClosed: true)
            ..['status'] = 'SUBMITTED',
        ),
      ),
      PayrollCircuitStep.validated,
    );
    expect(
      current(read(payrollDashboardSample(validated: true))),
      PayrollCircuitStep.paid,
    );
  });

  test('un mois validé hors année scolaire n attend plus le pointage', () {
    final json = payrollDashboardSample(validated: true)..remove('circuit');
    final steps = PayrollDashboardReading.steps(read(json));
    expect(steps.first.done, isTrue);
    expect(PayrollDashboardReading.awaitsAttendance(read(json)), isFalse);
  });

  test('les parts du coût s additionnent au brut', () {
    final forecast = read().currencies.first.forecast;
    final shares = PayrollDashboardReading.costShares(forecast);
    expect(shares.first.part, PayrollCostPart.net);
    expect(shares.fold(0, (s, e) => s + e.cents), forecast.grossInCents);
  });

  test('la dette : du plus grand dû, un arriéré manuel dans son mois', () {
    final debts = PayrollDashboardReading.debts(read(), 'USD');
    expect(debts, isNotEmpty);
    for (var i = 1; i < debts.length; i++) {
      expect(debts[i].cents, lessThanOrEqualTo(debts[i - 1].cents));
    }
    final first = debts.first;
    expect(first.months.fold(0, (s, m) => s + m.cents), first.cents);
    expect(first.months.any((month) => month.nature != null), isTrue);
    final months = [for (final month in first.months) month.month];
    expect(months, [...months]..sort());
  });

  test('un mois déjà lu reste au graphique quand on revient en arrière', () {
    final september = read();
    final known = PayrollDashboardReading.remember(const [], september);
    final august = read(payrollDashboardSample(validated: true));
    final after = PayrollDashboardReading.remember(known, august);
    expect(after.map((month) => month.month), contains('2026-09'));
    expect(
      PayrollDashboardReading.neighbour(
        after,
        '2026-09',
        1,
        currentMonth: '2026-09',
      ),
      isNull,
    );
    expect(
      PayrollDashboardReading.neighbour(
        after,
        '2026-09',
        -1,
        currentMonth: '2026-09',
      ),
      '2026-08',
    );
  });
}
