import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/charge_timeliness.dart';

/// Les vecteurs du serveur (`exigibility-vectors.json`, copié tel quel) : la
/// tablette doit rendre le MÊME verdict que le relevé, le quitus et le
/// portail parent (audit FAC-02, socle S2).
void main() {
  final file = File('test/fixtures/finance/exigibility-vectors.json');
  final cases = (jsonDecode(file.readAsStringSync()) as Map)['cases'] as List;

  const states = {
    'PAID': ChargeTimeliness.paid,
    'OVERDUE': ChargeTimeliness.late,
    'UPCOMING': ChargeTimeliness.upcoming,
  };

  for (final raw in cases.cast<Map<String, dynamic>>()) {
    test(raw['name'], () {
      final today = DateTime.parse(raw['today'] as String);
      final charges = [
        for (final c in (raw['charges'] as List).cast<Map<String, dynamic>>())
          StudentCharge(
            id: c['id'] as String,
            studentId: 's',
            academicYearId: 'y',
            schoolLevelId: 'l',
            schoolLevelGroupId: 'g',
            feeTariffId: 't',
            feeCode: 'MINERVAL',
            label: 'Minerval',
            expectedAmountInCents: (c['expectedInCents'] as num).toDouble(),
            amountPaidInCents: (c['paidInCents'] as num).toDouble(),
            currency: c['currency'] as String,
            status: StudentChargeStatus.due,
            dueAt: c['dueDate'] as String?,
          ),
      ];
      final byId = {for (final c in charges) c.id: c};

      (raw['states'] as Map).forEach((id, state) {
        expect(byId[id]!.timelinessOn(today), states[state], reason: '$id');
      });
      (raw['exigible'] as Map? ?? const {}).forEach((id, cents) {
        expect(byId[id]!.exigibleCentsOn(today), cents, reason: '$id');
      });

      final bag = charges.exigibleBagOn(today);
      (raw['totals'] as Map? ?? const {}).forEach((currency, totals) {
        final inCurrency = charges.where((c) => c.currency == currency);
        final remaining = inCurrency.fold<double>(
          0,
          (sum, c) => sum + c.remainingInCents,
        );
        final overdue = inCurrency
            .where((c) => c.timelinessOn(today) == ChargeTimeliness.late)
            .fold<double>(0, (sum, c) => sum + c.remainingInCents);
        final exigible = bag.entries
            .where((m) => m.currency == currency)
            .fold<int>(0, (sum, m) => sum + m.amountInCents);
        expect(remaining, totals['remaining'], reason: '$currency remaining');
        expect(exigible, totals['exigible'], reason: '$currency exigible');
        expect(overdue, totals['overdue'], reason: '$currency overdue');
      });

      final settle = {
        for (final lines in (raw['settleDue'] as Map? ?? const {}).values)
          for (final line in (lines as List).cast<Map<String, dynamic>>())
            line['id'] as String: line['amountInCents'] as int,
      };
      expect(charges.exigibleCentsByChargeOn(today), settle);
    });
  }
}
