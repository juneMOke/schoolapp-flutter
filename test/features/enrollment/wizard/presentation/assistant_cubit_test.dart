import 'package:dartz/dartz.dart';
// Livré avec flutter_test (dépendance transitive), pas déclaré au pubspec.
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/save_state_indicator.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/assistant_draft_writer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form_mapper.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

class _Repo extends Mock implements EnrollmentOfflineRepository {}

class _Finance extends Mock implements FinanceOfflineRepository {}

class _Writer extends Mock implements AssistantDraftWriter {}

const _year = AssistantYear(
  id: 'y26',
  name: '2026-2027',
  groups: [
    SchoolLevelGroupBundle(
      group: SchoolLevelGroup(id: 'pri', name: 'Primaire', code: 'P'),
      levels: [
        SchoolLevel(
          id: 'p5',
          name: '5e',
          code: 'P5',
          displayOrder: 5,
          splitIntoClassrooms: false,
        ),
        SchoolLevel(
          id: 'p6',
          name: '6e',
          code: 'P6',
          displayOrder: 6,
          splitIntoClassrooms: false,
        ),
      ],
    ),
  ],
);

const _complete = AssistantIdentity(
  lastName: 'Kabongo',
  surname: 'Mwamba',
  dateOfBirth: '2012-01-14',
  birthPlace: 'Kinshasa',
  nationality: 'Congolaise',
  gender: 'MALE',
);

void main() {
  late _Repo repo;
  late _Finance finance;
  late _Writer writer;
  var online = false;

  setUpAll(() {
    registerFallbackValue(
      const AssistantDraftTarget(
        enrollmentId: '',
        studentId: '',
        academicYearId: '',
      ),
    );
    registerFallbackValue(const AssistantForm());
  });

  setUp(() {
    repo = _Repo();
    finance = _Finance();
    writer = _Writer();
    online = false;
    when(
      () => repo.startDraft(),
    ).thenReturn(const DraftIds(enrollmentId: 'e1', studentId: 's1'));
    when(
      () => finance.getFeeTariffsForYear(any()),
    ).thenAnswer((_) async => const Right([]));
    when(
      () => writer.write(
        target: any(named: 'target'),
        form: any(named: 'form'),
        passedStage: any(named: 'passedStage'),
      ),
    ).thenAnswer((_) async => const Right(unit));
  });

  AssistantCubit build({DateTime Function()? now}) => AssistantCubit(
    now: now,
    repository: repo,
    finance: finance,
    writer: writer,
    isOnline: () async => online,
    debounce: const Duration(milliseconds: 600),
    ackWait: const Duration(seconds: 2),
    ackPoll: const Duration(milliseconds: 500),
  );

  test('nouvelle : préremplie, défauts v1, pas de brouillon sans post-nom', () {
    fakeAsync((async) {
      final cubit = build();
      cubit.start(const AssistantLaunch(prefillLastName: 'Kabongo'), _year);
      async.flushMicrotasks();
      expect(cubit.state.phase, AssistantPhase.editing);
      expect(cubit.state.form.identity.lastName, 'Kabongo');
      expect(
        cubit.state.form.identity.nationality,
        AssistantDefaults.nationality,
      );
      expect(cubit.state.form.address.city, AssistantDefaults.city);
      async.elapse(const Duration(seconds: 2));
      verifyNever(
        () => writer.write(
          target: any(named: 'target'),
          form: any(named: 'form'),
          passedStage: any(named: 'passedStage'),
        ),
      );
      expect(cubit.state.saveState, SaveState.idle);
    });
  });

  test('R3 : nom + post-nom ⇒ brouillon après la pause, enregistré', () {
    fakeAsync((async) {
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(
        const AssistantIdentity(lastName: 'Kabongo', surname: 'Mwamba'),
      );
      expect(cubit.state.saveState, SaveState.saving);
      async.elapse(const Duration(milliseconds: 300));
      cubit.updateIdentity(
        const AssistantIdentity(
          lastName: 'Kabongo',
          surname: 'Mwamba',
          firstName: 'D',
        ),
      );
      async.elapse(const Duration(milliseconds: 700));
      verify(
        () => writer.write(
          target: any(named: 'target'),
          form: any(named: 'form'),
          passedStage: DraftStage.identity,
        ),
      ).called(1);
      expect(cubit.state.saveState, SaveState.saved);
      expect(cubit.state.draftExists, isTrue);
    });
  });

  test('I1 : « Continuer » refusé dit ce qui manque, chaque essai compte', () {
    fakeAsync((async) {
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      expect(cubit.next(), isFalse);
      expect(cubit.state.issues, [
        AssistantIssue.lastName,
        AssistantIssue.surname,
        AssistantIssue.gender,
      ]);
      cubit.next();
      expect(cubit.state.attempt, 2);
      cubit.updateIdentity(_complete);
      expect(cubit.state.issues, isEmpty);
      expect(cubit.next(), isTrue);
      expect(cubit.state.current, AssistantScreen.schooling);
      expect(cubit.state.passed, {0});
    });
  });

  test('R4 : on ne saute pas en avant, on revient librement', () {
    fakeAsync((async) {
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_complete);
      cubit.next();
      cubit.goTo(AssistantScreen.fees);
      expect(cubit.state.current, AssistantScreen.schooling);
      cubit.goTo(AssistantScreen.identity);
      expect(cubit.state.current, AssistantScreen.identity);
      cubit.goToSection(AssistantStep.target);
      expect(cubit.state.current, AssistantScreen.schooling);
    });
  });

  test('R9 : la classe suit l an dernier, sauf choix manuel', () {
    fakeAsync((async) {
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updatePreviousYear(
        const AssistantPreviousYear(
          schooling: PreviousSchooling.elsewhere,
          levelId: 'p5',
          validated: true,
        ),
      );
      expect(cubit.state.form.target.levelId, 'p6');
      cubit.updateTarget(
        const AssistantTarget(
          academicYearId: 'y26',
          levelGroupId: 'pri',
          levelId: 'p5',
          manual: true,
        ),
      );
      cubit.updatePreviousYear(
        const AssistantPreviousYear(
          schooling: PreviousSchooling.elsewhere,
          levelId: 'p5',
          validated: false,
        ),
      );
      expect(cubit.state.form.target.levelId, 'p5');
      cubit.restoreProposal();
      expect(cubit.state.form.target.levelId, 'p5');
      expect(cubit.state.form.target.manual, isFalse);
    });
  });

  test('R14 : confirmer sans classe ramène à la classe', () {
    fakeAsync((async) {
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_complete);
      cubit.confirm();
      async.flushMicrotasks();
      expect(cubit.state.current, AssistantScreen.schooling);
      expect(cubit.state.blockedByConfirm, isTrue);
      verifyNever(
        () => repo.finalizeDraft(enrollmentId: any(named: 'enrollmentId')),
      );
    });
  });

  test('R15 + V4 : confirmé hors ligne ⇒ matricule à la synchronisation', () {
    fakeAsync((async) {
      when(
        () => repo.finalizeDraft(enrollmentId: 'e1'),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_complete);
      cubit.updateTarget(
        const AssistantTarget(
          academicYearId: 'y26',
          levelGroupId: 'pri',
          levelId: 'p6',
          manual: true,
        ),
      );
      bool? ok;
      cubit.confirm().then((v) => ok = v);
      async.elapse(const Duration(seconds: 1));
      expect(ok, isTrue);
      expect(cubit.state.phase, AssistantPhase.confirmed);
      expect(cubit.state.matriculeStatus, MatriculeStatus.atSync);
    });
  });

  test('en ligne : le matricule de l accusé s affiche', () {
    fakeAsync((async) {
      online = true;
      when(
        () => repo.finalizeDraft(enrollmentId: 'e1'),
      ).thenAnswer((_) async => const Right(unit));
      when(() => repo.getDetail('e1')).thenAnswer(
        (_) async => Right(
          _detail(syncState: SyncState.synced, matricule: 'CODE-2026-000137'),
        ),
      );
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_complete);
      cubit.updateTarget(
        const AssistantTarget(
          academicYearId: 'y26',
          levelGroupId: 'pri',
          levelId: 'p6',
          manual: true,
        ),
      );
      cubit.confirm();
      async.elapse(const Duration(seconds: 2));
      expect(cubit.state.matriculeStatus, MatriculeStatus.assigned);
      expect(cubit.state.matricule, 'CODE-2026-000137');
    });
  });

  // Recette v2.2 : envoi plus long que l'attente (ou réseau revenu) — l'écran
  // restait « à la synchronisation » et « Imprimer la fiche » grisé.
  for (final connected in [true, false]) {
    test('accusé tardif (en ligne : $connected) : le matricule arrive', () {
      fakeAsync((async) {
        online = connected;
        when(
          () => repo.finalizeDraft(enrollmentId: 'e1'),
        ).thenAnswer((_) async => const Right(unit));
        when(() => repo.getDetail('e1')).thenAnswer(
          (_) async =>
              Right(_detail(syncState: SyncState.pendingSync, matricule: '')),
        );
        final start = DateTime(2026, 12, 22);
        final cubit = build(now: () => start.add(async.elapsed));
        cubit.start(const AssistantLaunch(), _year);
        async.flushMicrotasks();
        cubit.updateIdentity(_complete);
        cubit.updateTarget(
          const AssistantTarget(
            academicYearId: 'y26',
            levelGroupId: 'pri',
            levelId: 'p6',
            manual: true,
          ),
        );
        cubit.confirm();
        async.elapse(const Duration(seconds: 10));
        expect(cubit.state.matriculeStatus, MatriculeStatus.atSync);

        when(() => repo.getDetail('e1')).thenAnswer(
          (_) async => Right(
            _detail(syncState: SyncState.synced, matricule: 'CODE-2026-000137'),
          ),
        );
        async.elapse(const Duration(seconds: 3));
        expect(cubit.state.matriculeStatus, MatriculeStatus.assigned);
        expect(cubit.state.matricule, 'CODE-2026-000137');

        // Matricule connu ou écran quitté : plus aucune relecture.
        cubit.close();
        async.flushMicrotasks();
        expect(async.periodicTimerCount, 0);
      });
    });
  }

  test('échec de la finalisation : bandeau, saisie gardée', () {
    fakeAsync((async) {
      when(
        () => repo.finalizeDraft(enrollmentId: 'e1'),
      ).thenAnswer((_) async => const Left(StorageFailure('x')));
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_complete);
      cubit.updateTarget(
        const AssistantTarget(
          academicYearId: 'y26',
          levelGroupId: 'pri',
          levelId: 'p6',
          manual: true,
        ),
      );
      cubit.confirm();
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.phase, AssistantPhase.editing);
      expect(cubit.state.confirmFailed, isTrue);
    });
  });

  test(
    'A3 : reprise à l étape qui suit la dernière franchie, sexe non choisi',
    () {
      fakeAsync((async) {
        when(() => repo.getDraftDetail('e9')).thenAnswer(
          (_) async =>
              Right(_detail(stage: DraftStage.previousYear, genderUnset: true)),
        );
        final cubit = build();
        cubit.start(const AssistantLaunch(resumeEnrollmentId: 'e9'), _year);
        async.flushMicrotasks();
        // Un brouillon d'avant la v2.2 arrêté au milieu d'un écran le
        // rouvre.
        expect(cubit.state.current, AssistantScreen.schooling);
        expect(cubit.state.maxReached, AssistantScreen.schooling.index);
        expect(cubit.state.form.identity.gender, isNull);
        expect(cubit.state.form.identity.dateOfBirth, isNull);
        expect(cubit.state.resumed, isTrue);
      });
    },
  );

  // Recette v2.2 : « Déjà chez nous » sans rattachement vaut l'ancienne coche
  // « ancien élève » ; relu, le choix revient, et en changer l'efface.
  for (final name in ['COLLEGE LA FONTAINE', null]) {
    test('« Déjà chez nous » relu d un brouillon (école : $name)', () {
      fakeAsync((async) {
        when(() => repo.getDraftDetail('e9')).thenAnswer(
          (_) async => Right(
            _detail(
              stage: DraftStage.previousYear,
              formerStudent: true,
              previousSchoolName: name,
            ),
          ),
        );
        final cubit = build();
        cubit.start(const AssistantLaunch(resumeEnrollmentId: 'e9'), _year);
        async.flushMicrotasks();
        final form = cubit.state.form;
        expect(form.previousYear.schooling, PreviousSchooling.ourSchool);
        expect(form.identity.formerStudent, isFalse);
      });
    });
  }

  test('I12 : même classe — niveau déjà choisi, adresse aller-retour', () {
    fakeAsync((async) {
      const launch = AssistantLaunch(
        sameLevelGroupId: 'pri',
        sameLevelId: 'p6',
        sameAsName: 'KABONGO MWAMBA',
        sameAsLevel: '6e',
        session: '1',
      );
      final back = AssistantLaunch.fromQuery(
        Uri.parse(launch.toLocation('/a')).queryParameters,
      );
      expect(back.sameLevelId, 'p6');
      expect(back.sameAsName, 'KABONGO MWAMBA');
      expect(back.session, '1');
      final cubit = build();
      cubit.start(back, _year);
      async.flushMicrotasks();
      expect(cubit.state.form.target.levelId, 'p6');
      expect(cubit.state.form.target.manual, isTrue);
    });
  });

  test('R18 : supprimer la saisie arrête les écritures puis efface', () {
    fakeAsync((async) {
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_complete);
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.draftExists, isTrue);
      final erased = <String>[];
      var ok = false;
      cubit
          .discardWith((id) async {
            erased.add(id);
            return true;
          })
          .then((v) => ok = v);
      async.flushMicrotasks();
      expect(ok, isTrue);
      expect(erased, ['e1']);
      clearInteractions(writer);
      cubit.updateIdentity(_complete.copyWith(birthPlace: 'Matadi'));
      async.elapse(const Duration(seconds: 2));
      verifyNever(
        () => writer.write(
          target: any(named: 'target'),
          form: any(named: 'form'),
          passedStage: any(named: 'passedStage'),
        ),
      );
    });
  });

  test('R18 : une écriture échouée est quand même effacée', () {
    fakeAsync((async) {
      when(
        () => writer.write(
          target: any(named: 'target'),
          form: any(named: 'form'),
          passedStage: any(named: 'passedStage'),
        ),
      ).thenAnswer((_) async => const Left(StorageFailure('disque')));
      final cubit = build();
      cubit.start(const AssistantLaunch(), _year);
      async.flushMicrotasks();
      cubit.updateIdentity(_complete);
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.draftExists, isFalse);
      final erased = <String>[];
      cubit.discardWith((id) async {
        erased.add(id);
        return true;
      });
      async.flushMicrotasks();
      expect(erased, ['e1']);
    });
  });
}

LocalEnrollmentDetail _detail({
  DraftStage? stage,
  bool genderUnset = false,
  SyncState syncState = SyncState.draft,
  String? matricule,
  bool formerStudent = false,
  String? previousSchoolName,
}) => LocalEnrollmentDetail(
  enrollment: LocalEnrollment(
    id: 'e9',
    studentId: 's9',
    enrollmentType: EnrollmentType.newEnrollment,
    status: OfflineEnrollmentStatus.inProgress,
    academicYearId: 'y26',
    enrollmentDate: '2026-12-16',
    draftStage: stage,
    formerStudent: formerStudent,
    previousSchoolName: previousSchoolName,
  ),
  student: LocalStudent(
    id: 's9',
    firstName: '',
    lastName: 'KABONGO',
    surname: 'MWAMBA',
    gender: OfflineGender.male,
    genderUnset: genderUnset,
    dateOfBirth: '',
    matriculationNumber: matricule,
    syncState: syncState,
  ),
);
