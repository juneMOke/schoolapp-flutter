import 'package:dartz/dartz.dart';
// Livré avec flutter_test (dépendance transitive), pas déclaré au pubspec.
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_search_result.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/assistant_draft_writer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_port.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

class _Repo extends Mock implements EnrollmentOfflineRepository {}

class _Finance extends Mock implements FinanceOfflineRepository {}

class _Writer extends Mock implements AssistantDraftWriter {}

class _Port extends Mock implements AssistantReturningPort {}

const _year = AssistantYear(
  id: 'y26',
  name: '2026-2027',
  groups: [
    SchoolLevelGroupBundle(
      group: SchoolLevelGroup(id: 'pri', name: 'Primaire', code: 'P'),
      levels: [
        SchoolLevel(
          id: 'p2',
          name: '2e',
          code: 'P2',
          displayOrder: 2,
          splitIntoClassrooms: false,
        ),
      ],
    ),
  ],
);

const _typed = AssistantIdentity(
  lastName: 'Tshimanga',
  surname: 'Mbombo',
  firstName: 'Espérance',
  birthPlace: 'Kinshasa',
);

ReturningCandidate _candidate(ReturnPath path) => ReturningCandidate(
  studentId: 'old',
  matriculationNumber: 'GO-25-0042',
  lastName: 'TSHIMANGA',
  surname: 'MBOMBO',
  firstName: 'ESPÉRANCE',
  dateOfBirth: '2013-09-10',
  gender: 'FEMALE',
  path: path,
  deactivation: const ReturningDeactivation(
    enrollmentId: 'eOld',
    academicYearId: 'y26',
    suspendedAt: '2026-10-02T08:00:00Z',
    reason: 'MEDICAL',
    classroomName: '6e A',
  ),
);

const _target = SuspensionTarget(
  enrollmentId: 'eOld',
  studentId: 'old',
  academicYearId: 'y26',
);

const _dossier = LocalEnrollmentDetail(
  enrollment: LocalEnrollment(
    id: 'eOld',
    studentId: 'old',
    enrollmentType: EnrollmentType.newEnrollment,
    status: OfflineEnrollmentStatus.inProgress,
    academicYearId: 'y26',
    schoolLevelGroupId: 'pri',
    schoolLevelId: 'p2',
    enrollmentDate: '2026-09-01',
  ),
  student: LocalStudent(
    id: 'old',
    firstName: 'ESPÉRANCE',
    lastName: 'TSHIMANGA',
    surname: 'MBOMBO',
    gender: OfflineGender.female,
    dateOfBirth: '2013-09-10',
    birthPlace: 'Kinshasa',
    matriculationNumber: 'GO-25-0042',
    syncState: SyncState.synced,
  ),
);

void main() {
  late _Repo repo;
  late _Writer writer;
  late _Port port;
  late _Finance finance;
  var online = true;

  setUpAll(() {
    registerFallbackValue(
      const AssistantDraftTarget(
        enrollmentId: '',
        studentId: '',
        academicYearId: '',
      ),
    );
    registerFallbackValue(const AssistantForm());
    registerFallbackValue(_target);
  });

  setUp(() {
    repo = _Repo();
    writer = _Writer();
    port = _Port();
    online = true;
    finance = _Finance();
    when(
      () => repo.startDraft(),
    ).thenReturn(const DraftIds(enrollmentId: 'e1', studentId: 's1'));
    when(
      () => finance.getFeeTariffsForYear(any()),
    ).thenAnswer((_) async => const Right([]));
    when(
      () => repo.getDraftDetail(any()),
    ).thenAnswer((_) async => const Left(StorageFailure('absent')));
    when(
      () => repo.markNotDuplicate(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => writer.write(
        target: any(named: 'target'),
        form: any(named: 'form'),
        passedStage: any(named: 'passedStage'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => port.discard(
        enrollmentId: any(named: 'enrollmentId'),
        studentId: any(named: 'studentId'),
        attachedStudentId: any(named: 'attachedStudentId'),
      ),
    ).thenAnswer((_) async => false);
    when(() => port.reactivate(any())).thenAnswer((_) async => const Right(1));
  });

  AssistantCubit build() => AssistantCubit(
    repository: repo,
    finance: finance,
    writer: writer,
    isOnline: () async => online,
    returning: port,
  );

  void found(List<ReturningCandidate> list) => when(
    () => port.find(
      lastName: any(named: 'lastName'),
      surname: any(named: 'surname'),
      firstName: any(named: 'firstName'),
    ),
  ).thenAnswer((_) async => Right(list));

  AssistantDraftTarget lastTarget() =>
      verify(
            () => writer.write(
              target: captureAny(named: 'target'),
              form: any(named: 'form'),
              passedStage: any(named: 'passedStage'),
            ),
          ).captured.last
          as AssistantDraftTarget;

  test('R5 : nom + post-nom en ligne ⇒ la fiche désactivée s affiche', () {
    fakeAsync((async) {
      found([_candidate(ReturnPath.reactivate)]);
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_typed);
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.returning.candidate?.studentId, 'old');
      expect(cubit.state.returning.pending, isTrue);
    });
  });

  test(
    'hors ligne : pas de sonde serveur, la sonde locale prendra le relais',
    () {
      fakeAsync((async) {
        online = false;
        final cubit = build();
        cubit.start(const AssistantLaunch(), _year);
        async.flushMicrotasks();
        cubit.updateIdentity(_typed);
        async.elapse(const Duration(seconds: 1));
        expect(cubit.state.returning.probe, ReturningProbe.unavailable);
        expect(cubit.state.returning.candidate, isNull);
        verifyNever(
          () => port.find(
            lastName: any(named: 'lastName'),
            surname: any(named: 'surname'),
            firstName: any(named: 'firstName'),
          ),
        );
      });
    },
  );

  test('« Ce n est pas le même élève » : l encadré part et ne revient pas', () {
    fakeAsync((async) {
      found([_candidate(ReturnPath.reactivate)]);
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_typed);
      async.elapse(const Duration(seconds: 1));
      cubit.dismissReturning();
      cubit.updateIdentity(_typed.copyWith(birthPlace: 'Matadi'));
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.returning.candidate, isNull);
      expect(cubit.state.returning.dismissed, {'old'});
      // Le geste est retenu sur le brouillon, comme dans la fenêtre.
      verify(() => repo.markNotDuplicate('e1')).called(1);
    });
  });

  test(
    'REENROLL : même élève, RE_ENROLLMENT, brouillon provisoire abandonné',
    () {
      fakeAsync((async) {
        found([_candidate(ReturnPath.reenroll)]);
        final cubit = build();
        cubit.start(const AssistantLaunch(), _year);
        async.flushMicrotasks();
        cubit.updateIdentity(_typed);
        async.elapse(const Duration(seconds: 1));
        cubit.attachReturning();
        async.flushMicrotasks();
        expect(cubit.state.studentId, 'old');
        expect(cubit.state.enrollmentId, 'e1');
        expect(cubit.state.form.identity.formerStudent, isTrue);
        expect(cubit.state.form.identity.dateOfBirth, '2013-09-10');
        final t = lastTarget();
        expect(t.studentId, 'old');
        expect(t.enrollmentType, 'RE_ENROLLMENT');
        expect(t.matriculationNumber, 'GO-25-0042');
        expect(t.reopenEnrollmentId, isNull);
        verify(
          () => port.discard(studentId: 's1', attachedStudentId: 'old'),
        ).called(1);
      });
    },
  );

  test('rattaché après une photo : la ligne verte dit qu elle est retirée', () {
    fakeAsync((async) {
      when(
        () => port.discard(
          enrollmentId: any(named: 'enrollmentId'),
          studentId: any(named: 'studentId'),
          attachedStudentId: any(named: 'attachedStudentId'),
        ),
      ).thenAnswer((_) async => true);
      found([_candidate(ReturnPath.reenroll)]);
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_typed);
      async.elapse(const Duration(seconds: 1));
      cubit.attachReturning();
      async.flushMicrotasks();
      expect(cubit.state.returning.attached?.filesDropped, isTrue);
      // Les tuteurs ont pu suivre : relus sur le dossier.
      verify(() => repo.getDraftDetail('e1')).called(greaterThan(0));
    });
  });

  test('REACTIVATE : son dossier de l année, classe figée, réactivé à la '
      'confirmation', () {
    fakeAsync((async) {
      found([_candidate(ReturnPath.reactivate)]);
      when(
        () => port.targetOf(studentId: 'old', academicYearId: 'y26'),
      ).thenAnswer((_) async => const Right(_target));
      when(
        () => repo.getDetail('eOld'),
      ).thenAnswer((_) async => const Right(_dossier));
      when(
        () => repo.finalizeDraft(enrollmentId: 'eOld'),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_typed);
      async.elapse(const Duration(seconds: 1));
      cubit.attachReturning();
      async.flushMicrotasks();
      expect(cubit.state.enrollmentId, 'eOld');
      expect(cubit.state.studentId, 'old');
      expect(cubit.state.form.target.levelId, 'p2');
      expect(cubit.state.returning.attached?.targetFrozen, isTrue);
      verify(
        () => port.discard(
          enrollmentId: 'e1',
          studentId: 's1',
          attachedStudentId: any(named: 'attachedStudentId'),
        ),
      ).called(1);
      final t = lastTarget();
      expect(t.reopenEnrollmentId, 'eOld');
      expect(t.enrollmentDate, '2026-09-01');
      expect(t.enrollmentType, 'NEW_ENROLLMENT');

      cubit.updateIdentity(
        cubit.state.form.identity.copyWith(nationality: () => 'Congolaise'),
      );
      cubit.confirm();
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.phase, AssistantPhase.confirmed);
      expect(cubit.state.matricule, 'GO-25-0042');
      verify(() => port.reactivate(_target)).called(1);
    });
  });

  test('REACTIVATE sans son dossier sur la tablette : rien ne change', () {
    fakeAsync((async) {
      found([_candidate(ReturnPath.reactivate)]);
      when(
        () => port.targetOf(studentId: 'old', academicYearId: 'y26'),
      ).thenAnswer((_) async => const Right(null));
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_typed);
      async.elapse(const Duration(seconds: 1));
      cubit.attachReturning();
      async.flushMicrotasks();
      expect(cubit.state.enrollmentId, 'e1');
      expect(cubit.state.returning.failure, AttachFailure.notOnTablet);
      expect(cubit.state.returning.pending, isTrue);
      verifyNever(
        () => port.discard(
          enrollmentId: any(named: 'enrollmentId'),
          studentId: any(named: 'studentId'),
          attachedStudentId: any(named: 'attachedStudentId'),
        ),
      );
    });
  });

  test('reprise d un brouillon : aucune sonde', () {
    fakeAsync((async) {
      when(
        () => repo.getDraftDetail('e9'),
      ).thenAnswer((_) async => const Left(NotFoundFailure('x')));
      final cubit = build();
      cubit.start(const AssistantLaunch(resumeEnrollmentId: 'e9'), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_typed);
      async.elapse(const Duration(seconds: 1));
      verifyNever(
        () => port.find(
          lastName: any(named: 'lastName'),
          surname: any(named: 'surname'),
          firstName: any(named: 'firstName'),
        ),
      );
    });
  });

  test('R6 : un élève de la cohorte déjà réinscrit n est pas rattaché', () {
    fakeAsync((async) {
      when(() => repo.searchReenrollmentCohort()).thenAnswer(
        (_) async => const Right(
          ReenrollmentSearchResult(
            candidates: [
              ReenrollmentCandidate(
                studentId: 'old',
                matriculationNumber: 'GO-25-0042',
                firstName: 'Espérance',
                lastName: 'TSHIMANGA',
                surname: 'MBOMBO',
                gender: '',
                dateOfBirth: '',
                previousSchoolLevelId: 'p2',
                reenrolledEnrollmentId: 'eNew',
              ),
            ],
            localDossiers: [],
          ),
        ),
      );
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      bool? attached;
      cubit.attachCohortStudent('old').then((v) => attached = v);
      async.flushMicrotasks();
      expect(attached, isFalse);
      expect(cubit.state.returning.attached, isNull);
    });
  });

  test('R8 : une date et un sexe absents du dossier N-1 gardent la saisie', () {
    fakeAsync((async) {
      online = false;
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(
        _typed.copyWith(
          dateOfBirth: () => '2013-09-10',
          gender: () => 'FEMALE',
        ),
      );
      async.elapse(const Duration(seconds: 1));
      cubit.attachFromCohort(
        const ReenrollmentCandidate(
          studentId: 'old',
          matriculationNumber: 'GO-25-0042',
          firstName: 'Espérance',
          lastName: 'TSHIMANGA',
          surname: 'MBOMBO',
          gender: '',
          dateOfBirth: '',
          previousSchoolLevelId: 'p2',
        ),
      );
      async.flushMicrotasks();
      expect(cubit.state.form.identity.dateOfBirth, '2013-09-10');
      expect(cubit.state.form.identity.gender, 'FEMALE');
    });
  });

  test('R8 « Déjà chez nous » : rattaché depuis la cohorte N-1, année '
      'précédente remplie, élève provisoire abandonné', () {
    fakeAsync((async) {
      online = false;
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_typed);
      async.elapse(const Duration(seconds: 1));
      cubit.attachFromCohort(
        const ReenrollmentCandidate(
          studentId: 'old',
          matriculationNumber: 'GO-25-0042',
          annualMatriculationNumber: 'GO-P2-000042',
          firstName: 'Espérance',
          lastName: 'TSHIMANGA',
          surname: 'MBOMBO',
          gender: 'FEMALE',
          dateOfBirth: '2013-09-10',
          previousSchoolLevelId: 'p2',
          previousSchoolLevelName: '2e',
          previousSchoolLevelGroupName: 'Primaire',
          previousSchoolName: 'C.S. Eteelo',
          outcome: 'REPEATING',
        ),
      );
      async.flushMicrotasks();
      expect(cubit.state.studentId, 'old');
      final p = cubit.state.form.previousYear;
      expect(p.schooling, PreviousSchooling.ourSchool);
      expect(p.schoolName, 'C.S. Eteelo');
      expect(p.academicYear, '2025-2026');
      expect(p.levelGroupId, 'pri');
      expect(p.levelId, 'p2');
      expect(p.validated, isFalse);
      // Il redouble : la classe proposée reste la sienne.
      expect(cubit.state.form.target.levelId, 'p2');
      final t = lastTarget();
      expect(t.studentId, 'old');
      expect(t.enrollmentType, 'RE_ENROLLMENT');
      // La clé reste le classique ; l'écran montre l'annuel.
      expect(cubit.state.returning.attached?.shownMatricule, 'GO-P2-000042');
      expect(t.matriculationNumber, 'GO-25-0042');
      verify(
        () => port.discard(studentId: 's1', attachedStudentId: 'old'),
      ).called(1);
    });
  });
}
