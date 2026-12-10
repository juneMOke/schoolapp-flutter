import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/recouvrement/data/dashboard/recovery_dashboard_wire.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/v2/recovery_dashboard_actions.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/v2/recovery_dashboard_address.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

import '../../fixtures/recovery_fixtures.dart';

/// Recouvrement v3, lot 2 : l'onglet « Promis », le filtre des marqués et le
/// suivi de chaque ligne, lus tels que le serveur les sert.
void main() {
  test('compteur PROMISED, marque et promesse d\'une ligne', () {
    final json = recoveryStudentsJson();
    (json['counts'] as Map)['PROMISED'] = 7;
    final row = (json['content'] as List).first as Map;
    row
      ..['marked'] = true
      ..['markState'] = 'ACTIVE'
      ..['markedAt'] = '2026-12-09T08:00:00Z'
      ..['markedBy'] = 'Mme KABILA'
      ..['promise'] = {
        'id': 'p1',
        'promisedFor': '2026-12-15',
        'amount': {'amountInCents': 5000, 'currency': 'USD'},
        'note': 'Vendredi',
        'state': 'BROKEN',
      };

    final page = RecoveryDashboardWire.studentsFromJson(json);
    final first = page.content.first;

    expect(page.counts.promised, 7);
    expect(page.counts.of(RecoveryTab.promised), 7);
    expect(first.marked, isTrue);
    expect(first.markState, RecoveryMarkState.active);
    expect(first.markedAt, DateTime.utc(2026, 12, 9, 8).toLocal());
    expect(first.markedBy, 'Mme KABILA');
    expect(first.promise?.promisedFor, DateTime(2026, 12, 15));
    expect(first.promise?.amount, Money.parse(5000, 'USD'));
    expect(first.promise?.note, 'Vendredi');
    expect(first.promise?.state, PaymentPromiseState.broken);
  });

  test("une photo d'avant le lot 2 se lit sans suivi", () {
    final page = RecoveryDashboardWire.studentsFromJson(recoveryStudentsJson());
    expect(page.counts.promised, 0);
    expect(page.content.first.marked, isFalse);
    expect(page.content.first.markState, isNull);
    expect(page.content.first.promise, isNull);
  });

  test('la promesse sans montant ni note', () {
    final json = recoveryStudentsJson();
    ((json['content'] as List).first as Map)['promise'] = {
      'id': 'p1',
      'promisedFor': '2026-12-15',
      'amount': null,
      'state': 'IN_FORCE',
    };
    final promise = RecoveryDashboardWire.studentsFromJson(
      json,
    ).content.first.promise!;
    expect(promise.amount, isNull);
    expect(promise.note, isNull);
    expect(promise.state, PaymentPromiseState.inForce);
  });

  group('la question envoyée', () {
    const question = RecoveryQuestion(feeCodes: ['TUITION']);

    test('marked=true part sur la liste et les exports, jamais en cache', () {
      const q = RecoveryStudentsQuery(
        question: question,
        tab: RecoveryTab.promised,
        marked: true,
      );
      expect(q.toQueryParameters()['tab'], 'PROMISED');
      expect(q.toQueryParameters()['marked'], isTrue);
      expect(q.toExportParameters()['marked'], isTrue);
      expect(q.isCacheable, isFalse);
    });

    test('sans filtre, rien ne part', () {
      const q = RecoveryStudentsQuery(question: question);
      expect(q.toQueryParameters().containsKey('marked'), isFalse);
      expect(q.isCacheable, isTrue);
    });
  });

  test("l'adresse garde « promis » et « marques=1 »", () {
    const a = RecoveryDashboardAddress(
      feeCodes: ['TUITION'],
      tab: RecoveryTab.promised,
      marked: true,
    );
    final params = a.toQueryParameters();
    expect(params['onglet'], 'promis');
    expect(params['marques'], '1');

    final back = RecoveryDashboardAddress.fromQueryParameters({
      for (final e in params.entries)
        if (e.value != null) e.key: e.value!,
    })!;
    expect(back, a);
    expect(
      const RecoveryDashboardAddress(
        feeCodes: ['TUITION'],
      ).toQueryParameters()['marques'],
      isNull,
    );
  });

  group('lot 3 : relances', () {
    test('dernière relance et nombre de relances de l\'année', () {
      final json = recoveryStudentsJson();
      ((json['content'] as List).first as Map)
        ..['lastReminderAt'] = '2026-12-08T09:30:00Z'
        ..['reminderCount'] = 3;
      final row = RecoveryDashboardWire.studentsFromJson(json).content.first;
      expect(row.lastReminderAt, DateTime.utc(2026, 12, 8, 9, 30).toLocal());
      expect(row.reminderCount, 3);
    });

    test('sans relance : null et 0, photo ancienne comprise', () {
      final row = RecoveryDashboardWire.studentsFromJson(
        recoveryStudentsJson(),
      ).content.first;
      expect(row.lastReminderAt, isNull);
      expect(row.reminderCount, 0);
    });

    test('l\'audience reprend la liste à l\'écran, valeurs du fil', () {
      const query = RecoveryStudentsQuery(
        question: RecoveryQuestion(
          feeCodes: ['TUITION', 'EXAM'],
          scope: RecoveryScopeKind.cycle,
          scopeId: 'cy1',
          rule: RecoveryRuleKind.exigibleSettled,
          thresholdInCents: 5000,
        ),
        tab: RecoveryTab.promised,
        classroomId: 'UNASSIGNED',
        situation: 'PARTIAL',
        marked: true,
        search: 'mukendi',
        page: 3,
      );
      expect(
        recoveryAudienceOf(query),
        const RecoveryAudience(
          feeCodes: ['TUITION', 'EXAM'],
          scope: 'SCHOOL_LEVEL_GROUP',
          scopeId: 'cy1',
          rule: 'EXIGIBLE_SETTLED',
          tab: 'PROMISED',
          classroomId: 'UNASSIGNED',
          situation: 'PARTIAL',
          marked: true,
        ),
      );
    });

    test('le montant ne part que sous « a payé au moins »', () {
      const query = RecoveryStudentsQuery(
        question: RecoveryQuestion(
          feeCodes: ['TUITION'],
          rule: RecoveryRuleKind.atLeast,
          thresholdInCents: 5000,
        ),
      );
      final audience = recoveryAudienceOf(query);
      expect(audience.rule, 'AT_LEAST');
      expect(audience.thresholdInCents, 5000);
      expect(audience.scopeId, isNull);
    });
  });
}
