import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

/// Le V1 de Finances v2 (`exigibility-vectors.json` étendu, commit back
/// 29a888c0) : état de chaque tranche, jours de retard et état du compte,
/// comme le serveur les lit.
void main() {
  final file = File('test/fixtures/finance/exigibility-vectors.json');
  final cases = (jsonDecode(file.readAsStringSync()) as Map)['cases'] as List;

  const statuses = {
    'PAID': InstallmentStatus.paid,
    'PARTIAL': InstallmentStatus.partial,
    'DUE': InstallmentStatus.toSettle,
    'UPCOMING': InstallmentStatus.upcoming,
  };
  const accounts = {
    'LATE': AccountStanding.late,
    'UP_TO_DATE': AccountStanding.upToDate,
    'SETTLED': AccountStanding.settled,
  };

  for (final raw in cases.cast<Map<String, dynamic>>()) {
    if (raw['standing'] == null) continue;
    test(raw['name'], () {
      final today = DateTime.parse(raw['today'] as String);
      final facts = {
        for (final c in (raw['charges'] as List).cast<Map<String, dynamic>>())
          c['id'] as String: InstallmentFacts(
            expectedCents: c['expectedInCents'] as int,
            paidCents: c['paidInCents'] as int,
            dueAt: c['dueDate'] as String?,
          ),
      };

      (raw['standing'] as Map).forEach((id, status) {
        expect(
          InstallmentStanding.statusOf(facts[id]!, today),
          statuses[status],
          reason: '$id',
        );
      });
      (raw['lateDays'] as Map).forEach((id, days) {
        final f = facts[id]!;
        expect(
          InstallmentStanding.isDue(f, today)
              ? InstallmentStanding.daysLate(f, today)
              : null,
          days,
          reason: '$id',
        );
      });
      expect(
        InstallmentStanding.accountOf(facts.values, today),
        accounts[raw['account']],
      );
    });
  }
}
