import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/id_change_bus.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/report_card_levels_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_bus.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_signals.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_event_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_save_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/repositories/dossier_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/repositories/dossier_view_loader.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/sync/dossier_event_dto.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../offline_full_db.dart';
import 'dossier_fixtures.dart';

class _MockFinance extends Mock implements FinanceOfflineRepository {}

LocalStudentCharge _charge(
  String id, {
  required String currency,
  required int expected,
  required int paid,
  String? year = 'ay-1',
}) => LocalStudentCharge(
  id: id,
  studentId: 's1',
  academicYearId: year,
  feeCode: 'TUITION',
  label: 'Frais $id',
  expectedAmountInCents: expected,
  amountPaidInCents: paid,
  currency: currency,
  status: StudentChargeStatus.due,
);

void main() {
  late Database db;
  late _MockFinance finance;
  late DossierRepository repository;

  Future<void> build({int firstSchooling = 0}) async {
    await seedSyncedDossier(db, firstSchooling: firstSchooling);
    repository = DossierRepositoryImpl(
      loader: DossierViewLoader(
        detailDao: EnrollmentReadDao(db),
        readDao: DossierReadDao(db),
        eventDao: DossierEventDao(db),
        documentDao: StudentDocumentDao(db),
        levelsDao: ReportCardLevelsDao(db),
        finance: finance,
      ),
      saveDao: DossierSaveDao(db),
      readDao: EnrollmentReadDao(db),
      bus: DossierChangeBus(),
      signals: const DossierChangeSignals(),
      idGenerator: const IdGenerator(Uuid()),
      now: () => DateTime.utc(2026, 10, 3, 10).millisecondsSinceEpoch,
    );
  }

  setUp(() async {
    db = await openFullOfflineDb();
    finance = _MockFinance();
    when(
      () => finance.getCharges('s1'),
    ).thenAnswer((_) async => const Right([]));
  });
  tearDown(() => db.close());

  Future<DossierView> load() async =>
      (await repository.load('e1')).fold((f) => throw f, (v) => v);

  test('inconnu : Left', () async {
    await build();
    expect((await repository.load('nope')).isLeft(), isTrue);
  });

  test('première scolarisation : pas de manque « année précédente »', () async {
    await build(firstSchooling: 1);
    final view = await load();
    expect(view.firstSchooling, isTrue);
    expect(view.gaps, isNot(contains(DossierGap.previousYear)));
  });

  test('sans drapeau ni année : le manque est là', () async {
    await build();
    expect((await load()).gaps, contains(DossierGap.previousYear));
  });

  test('frais : payé, partiel, impayé ; totaux par devise, jamais '
      'additionnés', () async {
    await build();
    when(() => finance.getCharges('s1')).thenAnswer(
      (_) async => Right([
        _charge('c1', currency: 'CDF', expected: 5000, paid: 5000),
        _charge('c2', currency: 'USD', expected: 10000, paid: 4000),
        _charge('c3', currency: 'USD', expected: 2000, paid: 0),
        // Une autre année : hors du dossier.
        _charge('c4', currency: 'USD', expected: 900, paid: 0, year: 'ay-0'),
      ]),
    );

    final fees = (await load()).fees;

    expect(fees.available, isTrue);
    expect(fees.lines.map((l) => l.chargeId), ['c1', 'c2', 'c3']);
    expect(fees.lines.map((l) => l.state), [
      DossierFeeState.paid,
      DossierFeeState.partial,
      DossierFeeState.unpaid,
    ]);
    expect(fees.totals.map((t) => t.currency), ['USD', 'CDF']);
    expect(fees.totals.first.expectedCents, 12000);
    expect(fees.totals.first.paidCents, 4000);
    expect(fees.totals.last.paidCents, 5000);
  });

  // D8 : rien d'attendu ⇒ payé ; Payé = Σ des payés tels quels ; Dû = Σ
  // des restes par ligne ; taux plafonné, jamais 100 % avec un reste dû.
  test('frais aux bornes : 0 attendu, trop-perçu, mélange', () async {
    await build();
    when(() => finance.getCharges('s1')).thenAnswer(
      (_) async => Right([
        _charge('free', currency: 'USD', expected: 0, paid: 0),
        _charge('over', currency: 'USD', expected: 1000, paid: 2500),
        _charge('due', currency: 'USD', expected: 1000, paid: 0),
        _charge('cdf', currency: 'CDF', expected: 5000, paid: 6000),
      ]),
    );

    final fees = (await load()).fees;

    expect(fees.lines.map((l) => l.state), [
      DossierFeeState.paid,
      DossierFeeState.paid,
      DossierFeeState.unpaid,
      DossierFeeState.paid,
    ]);
    final usd = fees.totals.first;
    expect(usd.currency, 'USD');
    expect(usd.expectedCents, 2000);
    expect(usd.paidCents, 2500);
    expect(usd.remainingCents, 1000, reason: 'le trop-perçu ne paie pas');
    expect(usd.percent, 99);
    final cdf = fees.totals.last;
    expect(cdf.currency, 'CDF');
    expect(cdf.paidCents, 6000);
    expect(cdf.remainingCents, 0);
    expect(cdf.percent, 100);
  });

  test('frais : un total sans rien d’attendu vaut 100 %', () {
    const t = DossierFeeTotal(currency: 'USD', expectedCents: 0, paidCents: 0);
    expect(t.remainingCents, 0);
    expect(t.percent, 100);
    const line = DossierFeeLine(
      chargeId: 'x',
      label: 'x',
      currency: 'USD',
      expectedCents: 0,
      paidCents: 0,
    );
    expect(line.state, DossierFeeState.paid);
    expect(line.remainingCents, 0);
  });

  test('aucune créance : frais indisponibles', () async {
    await build();
    expect((await load()).fees.available, isFalse);
  });

  test('historique : plus récent d’abord, toutes sources', () async {
    await build();
    await db.update('enrollments', {
      'recorded_at': '2026-09-02T08:00:00Z',
      'confirmed_by_id': 'u1',
      'confirmed_by_name': 'BOFUNDA Alain',
    }, where: "id = 'e1'");
    await DossierEventDao(db).applyPulled(const [
      DossierEventDto(
        id: 'ev1',
        enrollmentId: 'e1',
        studentId: 's1',
        academicYearId: 'ay-1',
        kind: 'EDITED',
        sections: ['ADDRESS', 'IDENTITY'],
        occurredAt: '2026-09-20T08:00:00Z',
      ),
      DossierEventDto(
        id: 'ev0',
        enrollmentId: 'e1',
        studentId: 's1',
        academicYearId: 'ay-1',
        kind: 'CONFIRMED',
        missing: ['PREVIOUS_YEAR'],
        occurredAt: '2026-09-02T08:00:00Z',
      ),
    ]);
    await db.insert('enrollment_suspensions', {
      'id': 'sp1',
      'school_id': 'sch',
      'enrollment_id': 'e1',
      'student_id': 's1',
      'academic_year_id': 'ay-1',
      'suspended_at': '2026-09-25T08:00:00Z',
      'reason': 'ABANDON',
      'suspended_by_user_name': 'KASA Léa',
      'updated_at': 1,
    });
    await db.insert('payments', {
      'id': 'pay1',
      'client_uuid': 'pay1',
      'student_id': 's1',
      'academic_year_id': 'ay-1',
      'paid_at': '2026-09-02T09:00:00Z',
      'collected_by_name': 'MUKENDI Paul',
      'sync_status': 'SYNCED',
    });
    for (final (id, fee, amount) in [
      ('a1', 'REGISTRATION', 1500),
      ('a2', 'TUITION', 9000),
    ]) {
      await db.insert('payment_allocations', {
        'id': id,
        'client_uuid': id,
        'payment_id': 'pay1',
        'fee_code': fee,
        'student_charge_label': fee,
        'amount_in_cents': amount,
        'currency': 'USD',
      });
    }

    final view = await load();

    expect(view.recordedAt, DateTime.utc(2026, 9, 2, 8));
    expect(view.confirmedBy?.name, 'BOFUNDA Alain');
    expect(view.suspension?.reason, 'ABANDON');
    expect(view.suspension?.by?.name, 'KASA Léa');
    expect(view.history.map((h) => h.kind), [
      DossierHistoryKind.deactivated,
      DossierHistoryKind.edited,
      DossierHistoryKind.feeReceived,
      DossierHistoryKind.confirmed,
      DossierHistoryKind.recordedIncomplete,
    ]);
    final edited = view.history[1];
    // Ordre du contrat, pas celui du fil.
    expect(edited.sections, [DossierSection.identity, DossierSection.address]);
    final fee = view.history[2];
    expect(fee.amountCents, 1500, reason: 'seuls les frais d’inscription');
    expect(fee.currency, 'USD');
    expect(fee.author?.name, 'MUKENDI Paul');
    // Le jour seul (img11).
    expect(fee.dateOnly, isTrue);
    expect(view.history[4].missing, [DossierGap.previousYear]);
  });

  test('un enregistrement en attente paraît à l’historique, puis s’efface '
      'à l’accusé', () async {
    await build();
    final result = await repository.save(
      const DossierEdit(
        enrollmentId: 'e1',
        sections: {DossierSection.schooling},
        identity: AssistantIdentity(),
        address: AssistantAddress(),
        previousYear: AssistantPreviousYear(
          schooling: PreviousSchooling.firstSchool,
        ),
      ),
    );
    expect(result.isRight(), isTrue);

    final view = await load();
    expect(view.pendingSync, isTrue);
    expect(view.gaps, isNot(contains(DossierGap.previousYear)));
    final pending = view.history.firstWhere((h) => h.pending);
    expect(pending.kind, DossierHistoryKind.edited);
    expect(pending.sections, [DossierSection.schooling]);
    expect(pending.at, DateTime.utc(2026, 10, 3, 10));
    expect(pending.mine, isTrue);
  });

  // D5 : un refus déplace `updated_at` ; l'entrée garde l'instant de
  // l'enregistrement.
  test('l’entrée en attente reste datée de l’enregistrement après un '
      'refus', () async {
    await build();
    await repository.save(_schooling);
    await db.update('enrollments', {
      'sync_status': 'SYNC_ERROR',
      'sync_error': 'refus',
      'updated_at': DateTime.utc(2026, 10, 4, 7).millisecondsSinceEpoch,
    }, where: "id = 'e1'");

    final pending = (await load()).history.firstWhere((h) => h.pending);
    expect(pending.at, DateTime.utc(2026, 10, 3, 10));
  });

  // D5 : jamais accusée, l'inscription n'aura au serveur que CONFIRMED.
  test(
    'inscription jamais accusée : pas d’entrée « Dossier modifié »',
    () async {
      await build();
      await db.update('enrollments', {'synced_at': null}, where: "id = 'e1'");
      await repository.save(_schooling);

      final row = (await db.query('enrollments')).single;
      expect(row['dossier_pending_sections'], isNull);
      expect(row['dossier_saved_at'], isNull);
      final view = await load();
      expect(
        view.history.where((h) => h.kind == DossierHistoryKind.edited),
        isEmpty,
      );
    },
  );

  // D11 : « Rattacher » change l'élève de l'inscription ; les signaux de
  // l'élève suivent le nouveau.
  test(
    'changes : relie les signaux au nouvel élève après un rattachement',
    () async {
      await seedSyncedDossier(db);
      final enrollmentBus = IdChangeBus();
      final studentBus = IdChangeBus();
      final repo = DossierRepositoryImpl(
        loader: DossierViewLoader(
          detailDao: EnrollmentReadDao(db),
          readDao: DossierReadDao(db),
          eventDao: DossierEventDao(db),
          documentDao: StudentDocumentDao(db),
          levelsDao: ReportCardLevelsDao(db),
          finance: finance,
        ),
        saveDao: DossierSaveDao(db),
        readDao: EnrollmentReadDao(db),
        bus: DossierChangeBus(),
        signals: DossierChangeSignals(
          enrollmentBuses: [enrollmentBus],
          studentBuses: [studentBus],
        ),
        idGenerator: const IdGenerator(Uuid()),
        now: () => 0,
      );
      var pings = 0;
      final sub = repo.changes('e1').listen((_) => pings++);
      addTearDown(sub.cancel);
      Future<void> settle() =>
          Future<void>.delayed(const Duration(milliseconds: 20));
      await settle();
      await settle();

      studentBus.emit({'s1'});
      await settle();
      expect(pings, 1);

      await db.insert('students', {
        'id': 's2',
        'first_name': 'Amina',
        'last_name': 'MOKE',
        'gender': 'FEMALE',
        'date_of_birth': '2015-04-02',
        'sync_status': 'SYNCED',
        'updated_at': 100,
      });
      await db.update('enrollments', {'student_id': 's2'}, where: "id = 'e1'");
      enrollmentBus.emit({'e1'});
      for (var i = 0; i < 5; i++) {
        await settle();
      }
      expect(pings, 2);

      studentBus.emit({'s1'});
      await settle();
      expect(pings, 2, reason: 'l’ancien élève ne concerne plus le dossier');
      studentBus.emit({'s2'});
      await settle();
      expect(pings, 3);
    },
  );
}

const _schooling = DossierEdit(
  enrollmentId: 'e1',
  sections: {DossierSection.schooling},
  identity: AssistantIdentity(),
  address: AssistantAddress(),
  previousYear: AssistantPreviousYear(schooling: PreviousSchooling.firstSchool),
);
