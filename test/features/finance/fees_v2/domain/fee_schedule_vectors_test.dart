import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';

/// Les vecteurs V5 partagés avec le serveur (copie exacte de
/// `src/test/resources/finance/v2/fee-schedule-vectors.json`) : parts égales,
/// repères de l'échéancier et contrôles R3. Si un cas diverge, c'est la
/// règle de la tablette qui se corrige, jamais le vecteur.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/finance/v2/fee-schedule-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  DateTime? day(Object? iso) =>
      iso == null ? null : DateTime.parse(iso as String);

  List<Map<String, dynamic>> listOf(String key) =>
      (vectors[key] as List).cast<Map<String, dynamic>>();

  group('parts égales (R4)', () {
    for (final v in listOf('equalSplit')) {
      test(v['name'], () {
        expect(
          FeeDraftRules.splitEqually(
            v['totalInCents'] as int,
            v['count'] as int,
          ),
          (v['parts'] as List).cast<int>(),
        );
      });
    }
  });

  group('repères de l’échéancier (R7)', () {
    for (final v in listOf('schedules')) {
      test(v['name'], () {
        final installments = [
          for (final i in (v['installments'] as List).cast<Map>())
            FeeInstallment(
              tariffId: 't${i['rank']}',
              rank: i['rank'] as int,
              dueDay: day(i['dueDate']),
              amountInCents: i['amountInCents'] as int,
            ),
        ];
        final fees = [
          ClassFee(
            FeeItem(
              id: 'fi',
              name: 'Frais',
              feeCode: 'TUITION',
              currency: 'USD',
              sortOrder: 0,
              byLevel: {'lv': installments},
            ),
            installments,
          ),
        ];
        final yearStart = day(v['yearStart'])!;
        final today = day(v['today'])!;
        List<int> ranks(List<ScheduleEntry> entries) => [
          for (final e in entries) e.installment.rank,
        ];

        expect(fees.single.totalCents, v['totalInCents']);
        expect(
          ranks(FeeScheduleRules.atEnrollmentEntries(fees, yearStart)),
          (v['atEnrollmentRanks'] as List).cast<int>(),
          reason: 'à payer à l’inscription',
        );
        expect(
          ranks(FeeScheduleRules.dueEntries(fees, today)),
          (v['dueRanks'] as List).cast<int>(),
          reason: 'échu au jour J',
        );
        expect(
          FeeScheduleRules.next(fees, today)?.installment.rank,
          v['nextRank'],
          reason: 'prochaine échéance',
        );
      });
    }
  });

  group('contrôles R3, dans l’ordre du serveur', () {
    for (final v in listOf('checks')) {
      test(v['name'], () {
        final problem = FeeDraftRules.firstProblem(
          name: v['feeName'] as String,
          totalCents: v['totalInCents'] as int?,
          installments: [
            for (final i in (v['installments'] as List).cast<Map>())
              DraftInstallment(
                rank: i['rank'] as int,
                day: day(i['dueDate']),
                cents: i['amountInCents'] as int,
              ),
          ],
          levelCount: 1,
          yearStart: day(v['yearStart']),
          yearEnd: day(v['yearEnd']),
        );
        expect(problem?.serverCode, v['expected']);
        final details = v['details'] as Map<String, dynamic>?;
        if (details != null) {
          final sum = [
            for (final i in (v['installments'] as List).cast<Map>())
              i['amountInCents'] as int,
          ].fold(0, (a, b) => a + b);
          expect(sum, details['sum']);
          expect(v['totalInCents'], details['total']);
        }
      });
    }
  });
}
