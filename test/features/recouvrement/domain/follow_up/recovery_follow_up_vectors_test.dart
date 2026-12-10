import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_fee_charge_aggregate.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_recovery_line.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up_rules.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

/// Les vecteurs du suivi **partagés avec le back** (copie conforme de
/// `eteelo-backend/src/test/resources/finance/recovery-follow-up-vectors.json`).
/// Un écart ici, c'est la tablette et le serveur qui ne lèvent pas la même
/// marque, ou ne tiennent pas la même promesse.
void main() {
  final json =
      jsonDecode(
            File(
              'test/fixtures/recouvrement/recovery-follow-up-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final today = DateTime.parse(json['today'] as String);
  final studentId = json['studentId'] as String;
  final yearId = json['academicYearId'] as String;
  final recordedAt = DateTime.utc(2026, 12, 9);

  List<RecoveryChargePosition> charges(List<dynamic> raw) => [
    for (final c in raw.cast<Map<String, dynamic>>())
      RecoveryChargePosition(
        feeCode: c['feeCode'] as String,
        position: FeeChargePosition.ofCharge(
          currency: c['currency'] as String,
          expectedInCents: c['expectedInCents'] as int,
          paidInCents: c['paidInCents'] as int,
          dueDay: SchoolTime.dueDay(c['dueDate'] as String?),
          today: today,
        ),
      ),
  ];

  Money? money(int? cents, String? currency) =>
      cents == null || currency == null ? null : Money.parse(cents, currency);

  group('états de la marque et de la promesse', () {
    for (final c in (json['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'] as String, () {
        final all = charges(c['charges'] as List);
        final m = c['mark'] as Map<String, dynamic>?;
        final p = c['promise'] as Map<String, dynamic>?;
        final r = c['rule'] as Map<String, dynamic>;
        final expected = c['expected'] as Map<String, dynamic>;

        final promise = p == null
            ? null
            : PaymentPromise(
                id: 'p',
                studentId: studentId,
                academicYearId: yearId,
                promisedFor: p['promisedFor'] == null
                    ? null
                    : DateTime.parse(p['promisedFor'] as String),
                recordedAt: recordedAt,
                cancelledAt: p['cancelled'] == true ? recordedAt : null,
              );
        final mark = m == null
            ? null
            : RecoveryMark(
                id: 'm',
                studentId: studentId,
                academicYearId: yearId,
                question: m['feeCodes'] == null
                    ? null
                    : RecoveryMarkQuestion(
                        feeCodes: (m['feeCodes'] as List).cast<String>(),
                        rule: RecoveryRuleKind.fromWire(m['rule'] as String)!,
                        threshold: money(
                          m['thresholdInCents'] as int?,
                          m['thresholdCurrency'] as String?,
                        ),
                      ),
                liftedAt: m['lifted'] == true ? recordedAt : null,
                recordedAt: recordedAt,
              );

        final inOrder = RecoveryStanding.of([for (final x in all) x.position])
            .inOrder(
              RecoveryRuleKind.fromWire(r['kind'] as String)!,
              threshold: money(
                r['thresholdInCents'] as int?,
                r['currency'] as String?,
              ),
            );
        expect(inOrder, expected['inOrder']);
        expect(
          mark == null
              ? null
              : RecoveryFollowUpRules.markState(
                  mark,
                  charges: all,
                  promise: promise,
                  today: today,
                ).wire,
          expected['markState'],
        );
        expect(
          RecoveryFollowUpRules.promiseState(
            promise,
            inOrder: inOrder,
            today: today,
          )?.wire,
          expected['promiseState'],
        );
      });
    }
  });

  group('identifiant de la marque (uuid5)', () {
    for (final i in (json['ids'] as List).cast<Map<String, dynamic>>()) {
      test(i['markId'] as String, () {
        expect(
          RecoveryMarkIds.of(
            studentId: i['studentId'] as String,
            academicYearId: i['academicYearId'] as String,
          ),
          i['markId'],
        );
      });
    }
  });

  test('la date promise : aujourd\'hui accepté, hier refusé', () {
    expect(RecoveryFollowUpRules.promisedForAccepted(today, today), isTrue);
    expect(
      RecoveryFollowUpRules.promisedForAccepted(
        today.subtract(const Duration(days: 1)),
        today,
      ),
      isFalse,
    );
  });
}
