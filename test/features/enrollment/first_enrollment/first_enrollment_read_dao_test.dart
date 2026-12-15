import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/year_fees.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';

import '../../offline_full_db.dart';

/// La lecture locale de la liste (contrat §1) : identité, matricules,
/// tuteur principal, état exclusif, et frais de l'année par devise, payé
/// borné à l'attendu et versements pas encore envoyés compris.
void main() {
  late Database db;
  late FirstEnrollmentReadDao dao;

  setUp(() async {
    db = await openFullOfflineDb();
    dao = FirstEnrollmentReadDao(db);
  });
  tearDown(() async => db.close());

  Future<void> student(String id, {String? matricule, String? city}) =>
      db.insert('students', {
        'id': id,
        'first_name': 'AMINA',
        'last_name': 'ILUNGA',
        'surname': 'KASONGO',
        'gender': 'FEMALE',
        'date_of_birth': '2017-03-01',
        'matriculation_number': matricule,
        'municipality': city,
        'neighborhood': city,
      });

  Future<void> enrollment(
    String id,
    String studentId, {
    String sync = 'SYNCED',
    String status = 'COMPLETED',
    String year = 'ay-2026',
    String? annual,
    String? stage,
    int? startedAt,
  }) => db.insert('enrollments', {
    'id': id,
    'student_id': studentId,
    'enrollment_type': 'NEW_ENROLLMENT',
    'status': status,
    'academic_year_id': year,
    'enrollment_date': '2026-09-05',
    'sync_status': sync,
    'annual_matriculation_number': annual,
    'draft_stage': stage,
    'draft_started_at': startedAt,
    'previous_school_name': 'Sainte-Marie',
    'validated_previous_year': 1,
  });

  Future<void> guardian(
    String studentId,
    String parentId, {
    required String lastName,
    String? phone,
    bool primary = false,
  }) async {
    await db.insert('parents', {
      'id': parentId,
      'first_name': 'MARIE',
      'last_name': lastName,
      'phone_number': phone,
    });
    await db.insert('student_parent', {
      'student_id': studentId,
      'parent_id': parentId,
      'primary_guardian': primary ? 1 : 0,
    });
  }

  Future<void> charge(
    String id,
    String studentId,
    int expected,
    int paid, {
    String currency = 'USD',
    String year = 'ay-2026',
  }) => db.insert('student_charges', {
    'id': id,
    'student_id': studentId,
    'academic_year_id': year,
    'fee_code': 'TUITION',
    'label': 'Minerval',
    'expected_amount_in_cents': expected,
    'amount_paid_in_cents': paid,
    'currency': currency,
  });

  test('un confirmé : matricules, tuteur principal, complet', () async {
    await student('s1', matricule: 'GO-2026-000137', city: 'Gombe');
    await enrollment('e1', 's1', annual: 'GO-P4-000137');
    await guardian('s1', 'p1', lastName: 'ZOLA', phone: '+243810000001');
    await guardian(
      's1',
      'p2',
      lastName: 'ILUNGA',
      phone: '+243820000002',
      primary: true,
    );

    final row = (await dao.rowsOf('ay-2026')).single;

    expect(row.classicMatricule, 'GO-2026-000137');
    expect(row.displayMatricule, 'GO-P4-000137');
    expect(row.guardianName, 'ILUNGA MARIE');
    expect(row.guardianPhone, '+243820000002');
    expect(row.state, DossierState.complete);
    expect(row.isUnsynced, isFalse);
  });

  test('un brouillon : sans matricule, avec son étape et son début', () async {
    await student('s1', matricule: 'GO-2025-000001');
    await enrollment(
      'e1',
      's1',
      sync: 'DRAFT',
      status: 'IN_PROGRESS',
      stage: 'GUARDIANS',
      startedAt: 1000,
    );

    final row = (await dao.rowsOf('ay-2026')).single;

    expect(row.state, DossierState.draft);
    expect(row.displayMatricule, isNull);
    expect(row.draftStage, DraftStage.guardians);
    expect(row.draftStartedAt, DateTime.fromMillisecondsSinceEpoch(1000));
  });

  test(
    'désactivé incomplet reste « Désactivé » ; sans tuteur ⇒ motif',
    () async {
      await student('s1');
      await enrollment('e1', 's1');
      await db.insert('enrollment_suspensions', {
        'id': 'x1',
        'school_id': 'sch',
        'enrollment_id': 'e1',
        'student_id': 's1',
        'academic_year_id': 'ay-2026',
        'suspended_at': '2026-10-01T08:00:00Z',
        'updated_at': 1,
      });

      final row = (await dao.rowsOf('ay-2026')).single;

      expect(row.gaps, contains(DossierGap.guardian));
      expect(row.state, DossierState.deactivated);
      expect(row.isWithoutGuardian, isFalse);
    },
  );

  group('avenant 5 — la classe d’un désactivé', () {
    Future<void> classroom(String id, String name) => db.insert(
      'ref_classrooms',
      {'id': id, 'academic_year_id': 'ay-2026', 'name': name},
    );
    Future<void> member(
      String id,
      String studentId,
      String classroomId,
      String status,
      int updatedAt,
    ) => db.insert('ref_classroom_members', {
      'id': id,
      'student_id': studentId,
      'classroom_id': classroomId,
      'academic_year_id': 'ay-2026',
      'student_first_name': 'Eric',
      'student_last_name': 'MBALA',
      'status': status,
      'updated_at': updatedAt,
    });

    test('désactivé : il garde sa dernière classe', () async {
      await student('s1');
      await enrollment('e1', 's1');
      await classroom('c1', '1ère A');
      await classroom('c2', '1ère B');
      await member('m1', 's1', 'c1', 'INACTIVE', 1);
      await member('m2', 's1', 'c2', 'INACTIVE', 2);
      await db.insert('enrollment_suspensions', {
        'id': 'x1',
        'school_id': 'sch',
        'enrollment_id': 'e1',
        'student_id': 's1',
        'academic_year_id': 'ay-2026',
        'suspended_at': '2026-10-01T08:00:00Z',
        'updated_at': 1,
      });

      expect((await dao.rowsOf('ay-2026')).single.classroomName, '1ère B');
    });

    test('sorti de sa classe sans désactivation : non affecté', () async {
      await student('s1');
      await enrollment('e1', 's1');
      await classroom('c1', '1ère A');
      await member('m1', 's1', 'c1', 'INACTIVE', 1);

      expect((await dao.rowsOf('ay-2026')).single.classroomName, isNull);
    });

    test('un membre actif passe toujours devant', () async {
      await student('s1');
      await enrollment('e1', 's1');
      await classroom('c1', '1ère A');
      await classroom('c2', '1ère B');
      await member('m1', 's1', 'c1', 'ACTIVE', 1);
      await member('m2', 's1', 'c2', 'INACTIVE', 9);

      expect((await dao.rowsOf('ay-2026')).single.classroomName, '1ère A');
    });
  });

  test(
    'frais de l’année : par devise, payé borné, autre année ignorée',
    () async {
      await student('s1');
      await enrollment('e1', 's1');
      await charge('c1', 's1', 6000, 6000);
      await charge('c2', 's1', 52000, 17300);
      await charge('c3', 's1', 2500, 9000); // trop-perçu : borné à 2500
      await charge('c4', 's1', 4500000, 0, currency: 'CDF');
      await charge('c5', 's1', 99900, 0, year: 'ay-2025');

      final fees = (await dao.rowsOf('ay-2026')).single.fees;

      expect(fees.byCurrency, const [
        CurrencyFees(currency: 'USD', dueCents: 60500, paidCents: 25800),
        CurrencyFees(currency: 'CDF', dueCents: 4500000, paidCents: 0),
      ]);
      expect(fees.byCurrency.first.status, FeeStatus.partial);
      expect(fees.byCurrency.last.status, FeeStatus.nothingPaid);
    },
  );

  test('un versement encaissé mais pas encore envoyé compte déjà', () async {
    await student('s1');
    await enrollment('e1', 's1');
    await charge('c1', 's1', 6000, 0);
    await db.insert('payments', {
      'id': 'pay1',
      'client_uuid': 'pay1',
      'student_id': 's1',
      'paid_at': '2026-09-05T09:00:00Z',
      'sync_status': 'PENDING_SYNC',
    });
    await db.insert('payment_allocations', {
      'id': 'a1',
      'client_uuid': 'a1',
      'payment_id': 'pay1',
      'student_charge_id': 'c1',
      'fee_code': 'REGISTRATION',
      'student_charge_label': 'Frais d’inscription',
      'amount_in_cents': 6000,
      'currency': 'USD',
    });

    final line = (await dao.rowsOf('ay-2026')).single.fees.byCurrency.single;

    expect(line.paidCents, 6000);
    expect(line.status, FeeStatus.paid);
  });

  test('annulées, pré-inscriptions et autres années sont hors liste', () async {
    await student('s1');
    await student('s2');
    await student('s3');
    await enrollment('e1', 's1', status: 'CANCELLED');
    await enrollment('e2', 's2', status: 'PRE_REGISTERED');
    await enrollment('e3', 's3', year: 'ay-2025');

    expect(await dao.rowsOf('ay-2026'), isEmpty);
  });

  test('dossier du web resté en cours : listé, mais pas imprimable', () async {
    await student('s1');
    await enrollment('e1', 's1', status: 'ADMIN_COMPLETED');

    final row = (await dao.rowsOf('ay-2026')).single;

    expect(row.isDraft, isFalse);
    expect(row.isCompleted, isFalse);
    expect(row.isPrintable, isFalse);
    expect(row.isSelectable, isTrue);
  });

  test(
    'confirmé hors ligne : pas encore envoyé, donc pas imprimable',
    () async {
      await student('s1');
      await enrollment('e1', 's1', sync: 'PENDING_SYNC');

      final row = (await dao.rowsOf('ay-2026')).single;

      expect(row.isUnsynced, isTrue);
      expect(row.isPrintable, isFalse);
      expect(row.isSelectable, isTrue);
    },
  );

  group('ancien élève (R1, contrat §2.1)', () {
    Future<void> cohort(String studentId) =>
        db.insert('ref_previous_year_students', {
          'student_id': studentId,
          'matriculation_number': 'GO-2025-000001',
          'first_name': 'AMINA',
          'last_name': 'ILUNGA',
          'gender': 'FEMALE',
          'date_of_birth': '2017-03-01',
        });

    Future<Map<String, bool>> formers() async => {
      for (final r in await dao.rowsOf('ay-2026'))
        r.enrollmentId: r.isFormerStudent,
    };

    setUp(() async {
      await student('s1');
      await student('s2');
      await enrollment('e1', 's1'); // nouvelle inscription d'un élève de N-1
      await db.insert('enrollments', {
        'id': 'e2',
        'student_id': 's2',
        'enrollment_type': 'RE_ENROLLMENT',
        'status': 'COMPLETED',
        'academic_year_id': 'ay-2026',
        'enrollment_date': '2026-09-05',
        'sync_status': 'SYNCED',
      });
      await cohort('s1');
    });

    test('cohorte tirée en entier : elle seule décide, pas le type', () async {
      await db.insert('sync_meta', {
        'resource': 'enrollment_reenrollment_cohort:ay-2026',
        'cursor': '2026-09-05T00:00:00Z',
        'synced_at': 1,
      });

      expect(await formers(), {'e1': true, 'e2': false});
    });

    test('cohorte pas encore complète : le type en tient lieu', () async {
      expect(await formers(), {'e1': false, 'e2': true});
    });
  });
}
