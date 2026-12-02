import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_seed_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/reenrollment_cohort_pull_models.dart';

import '../../offline_full_db.dart';

/// Cohorte de réinscription, contrat Inscriptions v1 : classe N-1, issue,
/// dernière classe, réinscription faite, reste dû par frais.
void main() {
  Map<String, dynamic> candidateJson({Map<String, dynamic> extra = const {}}) =>
      {
        'studentId': 'stu-1',
        'matriculationNumber': 'M-1',
        'firstName': null,
        'lastName': 'Kabamba',
        'surname': 'Lwamba',
        'gender': 'MALE',
        'dateOfBirth': '2014-02-01',
        'previousBalances': [
          {'amountInCents': 24000, 'currency': 'USD'},
          {'amountInCents': 9000000, 'currency': 'CDF'},
        ],
        ...extra,
      };

  test('un serveur d\'avant la v1 : champs absents lus comme inconnus', () {
    final dto = ReenrollmentCandidateDto.fromJson(candidateJson());
    expect(dto.firstName, '');
    expect(dto.adjourned, isFalse);
    expect(dto.outcome, isNull);
    expect(dto.previousBalanceLines, isEmpty);
  });

  test('outcome ADJOURNED vaut ajourné même sans le drapeau', () {
    final dto = ReenrollmentCandidateDto.fromJson(
      candidateJson(extra: {'outcome': 'ADJOURNED'}),
    );
    expect(dto.adjourned, isTrue);
  });

  group('stockage', () {
    late Database db;
    setUp(() async => db = await openFullOfflineDb());
    tearDown(() async => db.close());

    test(
      'lignes par frais, issue et classe N-1 relues sur le candidat',
      () async {
        final dao = EnrollmentSeedDao(db);
        final dto = ReenrollmentCandidateDto.fromJson(
          candidateJson(
            extra: {
              'previousClassroomName': '5ème A',
              'outcome': 'ADJOURNED',
              'lastLevel': false,
              'reenrolledEnrollmentId': 'enr-n',
              'previousBalanceLines': [
                {
                  'chargeId': 'c2',
                  'label': 'Minerval — 3e tranche',
                  'currency': 'USD',
                  'dueCents': 30000,
                  'paidCents': 6000,
                  'remainingCents': 24000,
                  'dueAt': '2026-05-01',
                },
                {
                  'chargeId': 'c1',
                  'label': 'Soldé',
                  'currency': 'USD',
                  'dueCents': 1000,
                  'paidCents': 1000,
                  'remainingCents': 0,
                  'dueAt': '2026-01-01',
                },
              ],
            },
          ),
        );
        await dao.replaceReenrollmentCohort([dto], syncedAt: 1);

        final candidate = await dao.findReenrollmentCandidateByStudentId(
          'stu-1',
        );
        expect(candidate!.adjourned, isTrue);
        expect(candidate.previousClassroomName, '5ème A');
        expect(candidate.reenrolledEnrollmentId, 'enr-n');

        final lines = await dao.previousBalanceLinesOf('stu-1');
        // La ligne soldée ne remonte pas : on ne montre que ce qui reste dû.
        expect(lines, hasLength(1));
        expect(lines.single.label, 'Minerval — 3e tranche');
        expect(lines.single.remaining, Money.parse(24000, 'USD'));
      },
    );

    test('un nouveau tirage remplace les lignes, sans orphelines', () async {
      final dao = EnrollmentSeedDao(db);
      await dao.replaceReenrollmentCohort([
        ReenrollmentCandidateDto.fromJson(
          candidateJson(
            extra: {
              'previousBalanceLines': [
                {'chargeId': 'c2', 'currency': 'USD', 'remainingCents': 100},
              ],
            },
          ),
        ),
      ], syncedAt: 1);
      await dao.replaceReenrollmentCohort(const [], syncedAt: 2);
      expect(await dao.previousBalanceLinesOf('stu-1'), isEmpty);
    });
  });
}
