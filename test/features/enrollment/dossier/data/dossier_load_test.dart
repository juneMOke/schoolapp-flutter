import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
  });
}
