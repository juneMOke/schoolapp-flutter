import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';

/// Les données de démonstration de la spec (Complexe scolaire Eteelo ·
/// Gombe, 2026-2027) : un dossier complet, un à compléter, un désactivé.
const dossierYear = AcademicYearContext(
  academicYear: AcademicYear(id: 'y26', name: '2026–2027', current: true),
  schoolLevelGroups: [
    SchoolLevelGroupBundle(
      group: SchoolLevelGroup(
        id: 'mat',
        name: 'Maternelle',
        code: 'MATERNELLE',
      ),
      levels: [
        SchoolLevel(
          id: 'm1',
          name: '1ère année',
          code: 'M1',
          displayOrder: 1,
          splitIntoClassrooms: false,
        ),
      ],
    ),
    SchoolLevelGroupBundle(
      group: SchoolLevelGroup(id: 'pri', name: 'Primaire', code: 'PRIMAIRE'),
      levels: [
        SchoolLevel(
          id: 'p6',
          name: '6ème primaire',
          code: 'P6',
          displayOrder: 6,
          splitIntoClassrooms: false,
        ),
      ],
    ),
  ],
);

DossierFeeLine _line(String id, String label, int expected, int paid) =>
    DossierFeeLine(
      chargeId: id,
      label: label,
      currency: 'USD',
      expectedCents: expected * 100,
      paidCents: paid * 100,
    );

DossierFees dossierFees(List<(String, int, int)> lines) {
  final l = [
    for (var i = 0; i < lines.length; i++)
      _line('c$i', lines[i].$1, lines[i].$2, lines[i].$3),
  ];
  return DossierFees(
    available: true,
    lines: l,
    totals: [
      DossierFeeTotal(
        currency: 'USD',
        expectedCents: l.fold(0, (s, x) => s + x.expectedCents),
        paidCents: l.fold(0, (s, x) => s + x.paidCents),
      ),
    ],
  );
}

final _benoitFees = dossierFees([
  ('Frais d’inscription', 60, 60),
  ('Minerval (année)', 520, 173),
  ('Frais de fonctionnement', 90, 90),
  ('Assurance scolaire', 25, 25),
  ('Tenue scolaire', 45, 45),
  ('Fournitures & manuels', 70, 70),
]);

LocalEnrollment _enrollment(
  String id, {
  required String studentId,
  required String level,
  required String group,
  String date = '2026-09-05',
  bool firstSchooling = true,
}) => LocalEnrollment(
  id: id,
  studentId: studentId,
  enrollmentType: EnrollmentType.newEnrollment,
  status: OfflineEnrollmentStatus.completed,
  academicYearId: 'y26',
  schoolLevelId: level,
  schoolLevelGroupId: group,
  enrollmentDate: date,
  syncState: SyncState.synced,
  firstSchooling: firstSchooling,
);

/// Ilunga Nsimba Benoît : dossier complet, 463 $ payés sur 810 $.
DossierView benoit({
  DossierFees? fees,
  List<LocalParent>? parents,
  bool pendingSync = false,
}) => DossierView(
  detail: LocalEnrollmentDetail(
    enrollment: _enrollment(
      'e-benoit',
      studentId: 's-benoit',
      level: 'm1',
      group: 'mat',
    ),
    student: const LocalStudent(
      id: 's-benoit',
      firstName: 'Benoît',
      lastName: 'Ilunga',
      surname: 'Nsimba',
      gender: OfflineGender.male,
      dateOfBirth: '2023-06-02',
      birthPlace: 'Kinshasa',
      nationality: 'Congolaise (RDC)',
      city: 'Kinshasa',
      district: 'Mont-Amba',
      municipality: 'Matete',
      neighborhood: 'Sumbuka',
      matriculationNumber: 'GO-26-0002',
    ),
    parents:
        parents ??
        const [
          LocalParent(
            id: 'p-joseph',
            firstName: 'Joseph',
            lastName: 'Ilunga',
            surname: 'Nsimba',
            phoneNumber: '+243823594368',
            relationshipType: OfflineRelationshipType.mother,
            primaryGuardian: true,
          ),
        ],
  ),
  firstSchooling: true,
  gaps: const [],
  recordedAt: DateTime(2026, 9, 5, 15, 45),
  confirmedBy: const DossierAuthor(id: 'u1', name: 'Bofunda Alain'),
  fees: fees ?? _benoitFees,
  reportCardsExpected: 0,
  pendingSync: pendingSync,
  history: [
    DossierHistoryEntry(
      kind: DossierHistoryKind.confirmed,
      at: DateTime(2026, 9, 5, 15, 45),
      author: const DossierAuthor(id: 'u1', name: 'Bofunda Alain'),
    ),
    DossierHistoryEntry(
      kind: DossierHistoryKind.feeReceived,
      at: DateTime(2026, 9, 5),
      dateOnly: true,
      amountCents: 6000,
      currency: 'USD',
    ),
  ],
);

/// Tshala Nsimba Bénédicte : sans tuteur ni adresse (à compléter).
DossierView benedicte() => DossierView(
  detail: LocalEnrollmentDetail(
    enrollment: _enrollment(
      'e-bene',
      studentId: 's-bene',
      level: 'm1',
      group: 'mat',
    ),
    student: const LocalStudent(
      id: 's-bene',
      firstName: 'Bénédicte',
      lastName: 'Tshala',
      surname: 'Nsimba',
      gender: OfflineGender.female,
      dateOfBirth: '2023-06-14',
      birthPlace: 'Kinshasa',
      nationality: 'Congolaise (RDC)',
      city: 'Kinshasa',
      matriculationNumber: 'GO-26-0020',
    ),
    parents: const [],
  ),
  firstSchooling: true,
  gaps: const [DossierGap.address, DossierGap.guardian],
  recordedAt: DateTime(2026, 9, 5, 15, 45),
  confirmedBy: const DossierAuthor(id: 'u2', name: 'Ilunga Céline'),
  fees: _benoitFees,
  history: [
    DossierHistoryEntry(
      kind: DossierHistoryKind.confirmed,
      at: DateTime(2026, 9, 5, 15, 45),
      author: const DossierAuthor(id: 'u2', name: 'Ilunga Céline'),
    ),
    DossierHistoryEntry(
      kind: DossierHistoryKind.recordedIncomplete,
      at: DateTime(2026, 9, 5, 15, 45),
      missing: const [DossierGap.guardian, DossierGap.address],
      author: const DossierAuthor(id: 'u2', name: 'Ilunga Céline'),
    ),
    DossierHistoryEntry(
      kind: DossierHistoryKind.feeReceived,
      at: DateTime(2026, 9, 5),
      dateOnly: true,
      amountCents: 6000,
      currency: 'USD',
    ),
  ],
);

/// Bofunda Mbuyi Ruth : 6ème primaire, désactivée.
DossierView ruth() => DossierView(
  detail: const LocalEnrollmentDetail(
    enrollment: LocalEnrollment(
      id: 'e-ruth',
      studentId: 's-ruth',
      enrollmentType: EnrollmentType.newEnrollment,
      status: OfflineEnrollmentStatus.completed,
      academicYearId: 'y26',
      schoolLevelId: 'p6',
      schoolLevelGroupId: 'pri',
      enrollmentDate: '2026-09-04',
      previousSchoolName: 'C.S. La Grâce',
      previousAcademicYear: '2025-2026',
      previousSchoolLevel: '5ème primaire',
      previousRate: 73,
      previousRank: 16,
      validatedPreviousYear: true,
      syncState: SyncState.synced,
    ),
    student: LocalStudent(
      id: 's-ruth',
      firstName: 'Ruth',
      lastName: 'Bofunda',
      surname: 'Mbuyi',
      gender: OfflineGender.female,
      dateOfBirth: '2015-02-06',
      birthPlace: 'Kinshasa',
      nationality: 'Congolaise (RDC)',
      city: 'Kinshasa',
      district: 'Tshangu',
      municipality: 'Maluku',
      neighborhood: 'Kikimi',
      matriculationNumber: 'GO-26-0295',
    ),
    parents: [
      LocalParent(
        id: 'p-kalala',
        firstName: 'Joseph',
        lastName: 'Bofunda',
        surname: 'Kalala',
        phoneNumber: '+243815634092',
        relationshipType: OfflineRelationshipType.father,
        primaryGuardian: true,
      ),
    ],
  ),
  firstSchooling: false,
  gaps: const [],
  recordedAt: DateTime(2026, 9, 4, 9, 45),
  confirmedBy: const DossierAuthor(id: 'u3', name: 'Moke Junior'),
  fees: dossierFees([
    ('Frais d’inscription', 75, 75),
    ('Minerval (année)', 680, 227),
    ('Frais de fonctionnement', 110, 55),
    ('Assurance scolaire', 25, 25),
    ('Tenue scolaire', 55, 55),
    ('Fournitures & manuels', 95, 95),
  ]),
  suspension: DossierSuspension(
    periodId: 'sp1',
    since: DateTime(2026, 10, 2),
    reason: 'FAMILY',
    by: const DossierAuthor(id: 'u4', name: 'Direction'),
  ),
  history: [
    DossierHistoryEntry(
      kind: DossierHistoryKind.deactivated,
      at: DateTime(2026, 10, 2, 10, 5),
      reason: 'FAMILY',
      author: const DossierAuthor(id: 'u4', name: 'Direction'),
    ),
    DossierHistoryEntry(
      kind: DossierHistoryKind.confirmed,
      at: DateTime(2026, 9, 4, 9, 45),
      author: const DossierAuthor(id: 'u3', name: 'Moke Junior'),
    ),
    DossierHistoryEntry(
      kind: DossierHistoryKind.feeReceived,
      at: DateTime(2026, 9, 4),
      dateOnly: true,
      amountCents: 7500,
      currency: 'USD',
    ),
  ],
);

/// Un dépôt en mémoire : [result] est relu à chaque `load`, [poke] émet un
/// changement.
class FakeDossierRepository implements DossierRepository {
  Either<Failure, DossierView> result;
  Completer<void>? gate;
  int loads = 0;
  final _changes = StreamController<void>.broadcast();

  FakeDossierRepository(DossierView view) : result = Right(view);

  FakeDossierRepository.failing(Failure failure) : result = Left(failure);

  void poke() => _changes.add(null);

  @override
  Future<Either<Failure, DossierView>> load(String enrollmentId) async {
    loads++;
    final g = gate;
    if (g != null) await g.future;
    return result;
  }

  @override
  Stream<void> changes(String enrollmentId) => _changes.stream;

  @override
  Future<Either<Failure, Unit>> save(DossierEdit edit) async =>
      const Right(unit);

  Future<void> dispose() => _changes.close();
}
