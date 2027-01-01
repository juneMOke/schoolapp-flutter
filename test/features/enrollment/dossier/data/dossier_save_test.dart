import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/report_card_levels_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_bus.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_signals.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_event_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_save_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/repositories/dossier_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/repositories/dossier_view_loader.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_ack_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_outbox_handler.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../offline_full_db.dart';
import 'dossier_fixtures.dart';

class _MockApi extends Mock implements EnrollmentSyncApi {}

class _MockFinance extends Mock implements FinanceOfflineRepository {}

const _phone = '+243823594368';

DossierEdit _edit({
  Set<DossierSection> sections = const {
    DossierSection.identity,
    DossierSection.schooling,
  },
  PreviousSchooling schooling = PreviousSchooling.firstSchool,
  List<ConfirmParentDraft> guardians = const [],
}) => DossierEdit(
  enrollmentId: 'e1',
  sections: sections,
  identity: const AssistantIdentity(
    lastName: 'moke',
    surname: 'ilunga',
    firstName: 'amina',
    dateOfBirth: '2015-04-02',
    gender: 'FEMALE',
  ),
  address: const AssistantAddress(),
  previousYear: AssistantPreviousYear(
    schooling: schooling,
    schoolName: 'EP Lumière',
  ),
  guardians: guardians,
);

void main() {
  late Database db;
  late DossierRepository repository;
  late int now;

  setUpAll(() {
    registerFallbackValue(
      EnrollmentAggregateRequest(
        EnrollmentCommand.fromJson(const {
          'enrollment': {
            'id': 'x',
            'enrollmentType': 'NEW_ENROLLMENT',
            'status': 'COMPLETED',
            'academicYearId': 'y',
            'enrollmentDate': '2026-01-01',
          },
          'student': {
            'id': 's',
            'firstName': 'A',
            'lastName': 'B',
            'gender': 'FEMALE',
            'dateOfBirth': '2015-01-01',
          },
          'parents': <Object>[],
        }),
      ),
    );
    registerFallbackValue(<String, dynamic>{});
  });

  final calls = <String>[];

  setUp(() async {
    db = await openFullOfflineDb();
    await seedSyncedDossier(db);
    now = 50000;
    repository = DossierRepositoryImpl(
      loader: DossierViewLoader(
        detailDao: EnrollmentReadDao(db),
        readDao: DossierReadDao(db),
        eventDao: DossierEventDao(db),
        documentDao: StudentDocumentDao(db),
        levelsDao: ReportCardLevelsDao(db),
        finance: _MockFinance(),
      ),
      saveDao: DossierSaveDao(db),
      readDao: EnrollmentReadDao(db),
      bus: DossierChangeBus(),
      signals: const DossierChangeSignals(),
      idGenerator: const IdGenerator(Uuid()),
      now: () => now,
      flush: () async => calls.add('envoi'),
      pullJournal: () async => calls.add('journal'),
    );
    calls.clear();
  });

  tearDown(() => db.close());

  Future<Map<String, Object?>> enrollment() async =>
      (await db.query('enrollments', where: "id = 'e1'")).single;

  Future<List<OutboxEntry>> outbox() async => [
    for (final r in await db.query(OutboxDao.table)) OutboxEntry.fromMap(r),
  ];

  test('l\'envoi est suivi de la lecture du journal : la modification reste '
      'dans l\'historique une fois reçue', () async {
    await repository.save(_edit());
    await pumpEventQueue();
    expect(calls, ['envoi', 'journal']);
  });

  test('enregistré sur place : statut gardé, PENDING_SYNC, une entrée '
      'outbox-enr avec firstSchooling et clientUpdatedAt', () async {
    final result = await repository.save(_edit());

    expect(result, const Right(unit));
    final e = await enrollment();
    expect(e['status'], 'COMPLETED');
    expect(e['sync_status'], SyncState.pendingSync.dbValue);
    expect(e['first_schooling'], 1);
    expect(e['previous_school_name'], isNull);
    expect(jsonDecode(e['dossier_pending_sections']! as String), [
      'IDENTITY',
      'SCHOOLING',
    ]);
    final student = (await db.query('students')).single;
    expect(student['last_name'], 'MOKE');
    expect(student['first_name'], 'AMINA');

    final entries = await outbox();
    expect(entries, hasLength(1));
    expect(entries.single.id, 'outbox-enr-e1');
    final payload = jsonDecode(entries.single.payload) as Map<String, dynamic>;
    final wire = EnrollmentAggregateRequest(
      EnrollmentCommand.fromJson(payload),
    ).toJson();
    expect((wire['enrollment'] as Map)['firstSchooling'], isTrue);
    expect((wire['enrollment'] as Map)['status'], 'COMPLETED');
    expect(
      wire['clientUpdatedAt'],
      DateTime.fromMillisecondsSinceEpoch(
        entries.single.createdAt,
        isUtc: true,
      ).toIso8601String(),
    );
  });

  test('deux enregistrements : une seule entrée, horodatage croissant, '
      'sections cumulées', () async {
    await repository.save(_edit(sections: {DossierSection.identity}));
    final first = (await outbox()).single.createdAt;
    // Même milliseconde : l'horodatage doit quand même avancer.
    await repository.save(
      _edit(
        sections: {DossierSection.schooling},
        schooling: PreviousSchooling.elsewhere,
      ),
    );

    final entries = await outbox();
    expect(entries, hasLength(1));
    expect(entries.single.createdAt, greaterThan(first));
    final e = await enrollment();
    expect(e['first_schooling'], 0);
    expect(e['previous_school_name'], 'EP Lumière');
    expect(jsonDecode(e['dossier_pending_sections']! as String), [
      'IDENTITY',
      'SCHOOLING',
    ]);
  });

  test('« Déjà chez nous » vaut ancien élève ; en changer l’efface ; '
      'l’identité seule n’y touche pas', () async {
    await repository.save(
      _edit(
        sections: {DossierSection.schooling},
        schooling: PreviousSchooling.ourSchool,
      ),
    );
    var e = await enrollment();
    expect(e['former_student'], 1);
    expect(e['first_schooling'], 0);
    expect(e['previous_school_name'], 'EP Lumière');

    await repository.save(_edit(sections: {DossierSection.identity}));
    expect((await enrollment())['former_student'], 1);

    await repository.save(
      _edit(
        sections: {DossierSection.schooling},
        schooling: PreviousSchooling.elsewhere,
      ),
    );
    e = await enrollment();
    expect(e['former_student'], 0);
    expect(e['previous_school_name'], 'EP Lumière');
  });

  test('numéro de tuteur déjà pris : Left, rien n\'est écrit', () async {
    await seedOtherParent(db, phone: _phone);

    final result = await repository.save(
      _edit(
        sections: {DossierSection.identity, DossierSection.guardians},
        guardians: const [
          ConfirmParentDraft(
            id: 'p-new',
            firstName: 'Sarah',
            lastName: 'Moke',
            phoneNumber: _phone,
            relationshipType: 'MOTHER',
          ),
        ],
      ),
    );

    expect(result.isLeft(), isTrue);
    result.fold(
      (f) => expect(f, isA<DuplicateParentPhoneFailure>()),
      (_) => fail('attendu Left'),
    );
    final e = await enrollment();
    expect(e['sync_status'], SyncState.synced.dbValue);
    expect(e['dossier_pending_sections'], isNull);
    expect((await db.query('students')).single['first_name'], 'Amina');
    expect(await outbox(), isEmpty);
  });

  test('numéro incomplet : ValidationFailure avant toute écriture', () async {
    final result = await repository.save(
      _edit(
        sections: {DossierSection.guardians},
        guardians: const [
          ConfirmParentDraft(
            firstName: 'Sarah',
            lastName: 'Moke',
            phoneNumber: '+24382',
          ),
        ],
      ),
    );
    expect(result.fold((f) => f, (_) => null), isA<ValidationFailure>());
    expect(await outbox(), isEmpty);
  });

  test('numéro hérité incomplet et inchangé : accepté (V117)', () async {
    await db.update('parents', {'phone_number': '+24381'}, where: "id = 'p1'");
    final result = await repository.save(
      _edit(
        sections: {DossierSection.guardians},
        guardians: const [
          ConfirmParentDraft(
            id: 'p1',
            firstName: 'Sarah',
            lastName: 'Moke',
            phoneNumber: '+24381',
            relationshipType: 'MOTHER',
            primaryGuardian: true,
          ),
        ],
      ),
    );
    expect(result.isRight(), isTrue);
    expect(await outbox(), hasLength(1));
  });

  test('brouillon : non modifiable sur place', () async {
    await db.update('enrollments', {
      'sync_status': SyncState.draft.dbValue,
    }, where: "id = 'e1'");
    final result = await repository.save(_edit());
    expect(result.fold((f) => f, (_) => null), isA<ValidationFailure>());
    expect(await outbox(), isEmpty);
  });

  group('accusé en course (Dossier v2)', () {
    late _MockApi api;
    late EnrollmentOutboxHandler handler;

    setUp(() {
      api = _MockApi();
      handler = EnrollmentOutboxHandler(
        api: api,
        dao: EnrollmentAckDao(db),
        extras: const {},
        now: () => 90000,
      );
    });

    void answerAck() => when(() => api.submit(any(), any())).thenAnswer(
      (_) async => const EnrollmentAggregateResponse(
        enrollment: ResponseEnrollment(id: 'e1', enrollmentCode: 'ETL-1'),
        student: ResponseStudent(id: 's1', matriculationNumber: 'MAT-1'),
      ),
    );

    test(
      'sans enregistrement concurrent : SYNCED, sections effacées',
      () async {
        await repository.save(_edit());
        answerAck();
        final pushed = (await outbox()).single;

        final result = await handler.dispatch(pushed);

        expect(result.outcome, OutboxDispatchOutcome.acked);
        final e = await enrollment();
        expect(e['sync_status'], SyncState.synced.dbValue);
        expect(e['dossier_pending_sections'], isNull);
        expect(e['dossier_saved_at'], isNull);
      },
    );

    test('un enregistrement plus récent pendant l\'envoi : le dossier reste '
        'PENDING_SYNC', () async {
      await repository.save(_edit(sections: {DossierSection.identity}));
      final pushed = (await outbox()).single;
      // L'envoi part ; un second enregistrement remplace l'entrée en vol.
      when(() => api.submit(any(), any())).thenAnswer((_) async {
        now += 1000;
        await repository.save(_edit(sections: {DossierSection.schooling}));
        return const EnrollmentAggregateResponse(
          enrollment: ResponseEnrollment(id: 'e1', enrollmentCode: 'ETL-1'),
          student: ResponseStudent(id: 's1', matriculationNumber: 'MAT-1'),
        );
      });

      await handler.dispatch(pushed);

      final e = await enrollment();
      expect(e['sync_status'], SyncState.pendingSync.dbValue);
      expect(jsonDecode(e['dossier_pending_sections']! as String), [
        'IDENTITY',
        'SCHOOLING',
      ]);
      final students = (await db.query('students')).single;
      expect(students['sync_status'], SyncState.pendingSync.dbValue);
      // Le reste de l'accusé s'applique.
      expect(students['matriculation_number'], 'MAT-1');
      final entry = (await outbox()).single;
      expect(entry.createdAt, greaterThan(pushed.createdAt));
    });

    // D4 : même garde de course que le refus simple.
    test(
      'refus DUPLICATE_STUDENT d’un envoi remplacé : rien n’est marqué',
      () async {
        await repository.save(_edit(sections: {DossierSection.identity}));
        final pushed = (await outbox()).single;
        when(() => api.submit(any(), any())).thenAnswer((_) async {
          now += 1000;
          await repository.save(_edit(sections: {DossierSection.schooling}));
          throw DioException(
            requestOptions: RequestOptions(path: '/x'),
            response: Response(
              requestOptions: RequestOptions(path: '/x'),
              statusCode: 422,
              data: {
                'detailCode': 'DUPLICATE_STUDENT',
                'message': 'Élève déjà connu',
                'details': {
                  'matches': [
                    {'studentId': 's-other', 'matriculationNumber': 'M-9'},
                  ],
                },
              },
            ),
          );
        });

        await handler.dispatch(pushed);

        final e = await enrollment();
        expect(e['sync_status'], SyncState.pendingSync.dbValue);
        expect(e['sync_error'], isNull);
        expect(e['review_note'], isNull);
      },
    );

    test('enregistrement : l’instant est gardé pour dater l’entrée en '
        'attente', () async {
      await repository.save(_edit());
      expect((await enrollment())['dossier_saved_at'], 50000);
    });

    test('422 FIRST_SCHOOLING_WITH_PREVIOUS_YEAR : refus gardé par son '
        'code, saisie gardée', () async {
      await repository.save(_edit());
      when(() => api.submit(any(), any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          response: Response(
            requestOptions: RequestOptions(path: '/x'),
            statusCode: 422,
            data: {
              'detailCode': DossierRefusal.firstSchoolingWithPreviousYear,
              'message': 'Première scolarisation incompatible',
            },
          ),
        ),
      );

      final result = await handler.dispatch((await outbox()).single);

      expect(result.outcome, OutboxDispatchOutcome.failed);
      final e = await enrollment();
      expect(e['sync_status'], SyncState.syncError.dbValue);
      expect(e['sync_error'], DossierRefusal.firstSchoolingWithPreviousYear);
      expect(e['dossier_pending_sections'], isNotNull);
    });
  });
}
