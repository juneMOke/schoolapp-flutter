import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_level.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_port.dart';

import '../../assistant_harness.dart';

class _Port extends Mock implements AssistantReturningPort {}

const _typed = AssistantIdentity(
  lastName: 'Tshimanga',
  surname: 'Mbombo',
  firstName: 'Espérance',
  dateOfBirth: '2013-09-10',
  birthPlace: 'Kinshasa',
  nationality: 'Congolaise (R.D. Congo)',
  gender: 'FEMALE',
);

const _candidate = ReturningCandidate(
  studentId: 'old',
  matriculationNumber: 'GO-25-0042',
  lastName: 'TSHIMANGA',
  surname: 'MBOMBO',
  firstName: 'ESPÉRANCE',
  path: ReturnPath.reenroll,
  deactivation: ReturningDeactivation(
    enrollmentId: 'eOld',
    academicYearId: 'y25',
    academicYearName: '2025-2026',
    suspendedAt: '2026-10-02T08:00:00Z',
    reason: 'MEDICAL',
    classroomName: '6e A',
  ),
);

/// R5 à l'écran : l'encadré (I5) retient sur l'Identité, « Rattacher »
/// le remplace par la ligne verte.
void main() {
  late _Port port;

  setUp(() {
    port = _Port();
    when(
      () => port.find(
        lastName: any(named: 'lastName'),
        surname: any(named: 'surname'),
        firstName: any(named: 'firstName'),
      ),
    ).thenAnswer((_) async => const Right([_candidate]));
    when(
      () => port.discard(
        enrollmentId: any(named: 'enrollmentId'),
        studentId: any(named: 'studentId'),
        attachedStudentId: any(named: 'attachedStudentId'),
      ),
    ).thenAnswer((_) async => false);
  });

  testWidgets('l encadré retient sur Identité, puis rattache', (tester) async {
    final h = AssistantHarness(returning: port, online: true);
    await h.pump(tester);
    h.cubit.updateIdentity(_typed);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(
      find.textContaining('est déjà un élève de l’école, désactivé'),
      findsOneWidget,
    );
    expect(find.textContaining('Raison médicale · 6e A'), findsOneWidget);

    await tester.tap(find.text('Continuer'));
    await tester.pump();
    await tester.pump();
    expect(h.cubit.state.current, AssistantScreen.identity);

    await tester.tap(find.text('Rattacher à son dossier'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Rattaché au dossier de'), findsOneWidget);
    expect(h.cubit.state.studentId, 'old');
    // La sonde locale v1 ne repasse pas derrière un rattachement.
    await tester.tap(find.text('Continuer'));
    await tester.pump();
    await tester.pump();
    expect(h.cubit.state.current, AssistantScreen.schooling);
    verifyNever(
      () => h.probe(
        typed: any(named: 'typed'),
        studentId: any(named: 'studentId'),
        enrollmentId: any(named: 'enrollmentId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('« Ce n est pas le même élève » : l encadré part', (
    tester,
  ) async {
    final h = AssistantHarness(returning: port, online: true);
    await h.pump(tester);
    h.cubit.updateIdentity(_typed);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.tap(find.text('Ce n’est pas le même élève'));
    await tester.pump();
    expect(find.text('Rattacher à son dossier'), findsNothing);
    expect(h.cubit.state.returning.dismissed, {'old'});
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'écarté dans l encadré ⇒ la fenêtre ne montre que les autres élèves',
    (tester) async {
      final h = AssistantHarness(returning: port, online: true);
      when(
        () => h.probe(
          typed: any(named: 'typed'),
          studentId: any(named: 'studentId'),
          enrollmentId: any(named: 'enrollmentId'),
          academicYearId: any(named: 'academicYearId'),
          familyNames: any(named: 'familyNames'),
        ),
      ).thenAnswer(
        (_) async => const Right([
          EnrollmentDuplicateCandidate(
            studentId: 'old',
            identity: EnrollmentIdentity(
              lastName: 'Tshimanga',
              firstName: 'Espérance',
              surname: 'Mbombo',
              dateOfBirth: '2013-09-10',
            ),
            source: EnrollmentDuplicateSource.previousYearCohort,
            level: EnrollmentDuplicateLevel.certain,
          ),
          EnrollmentDuplicateCandidate(
            studentId: 'other',
            identity: EnrollmentIdentity(
              lastName: 'Tshimanga',
              firstName: 'Espérance',
              surname: 'Mbombo',
            ),
            source: EnrollmentDuplicateSource.previousYearCohort,
            level: EnrollmentDuplicateLevel.possible,
          ),
        ]),
      );
      await h.pump(tester);
      h.cubit.updateIdentity(_typed);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.tap(find.text('Ce n’est pas le même élève'));
      await tester.pump();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      // Un seul élève reste : l'autre, pas celui déjà écarté.
      expect(
        find.text('Cet élève est peut-être déjà enregistré'),
        findsOneWidget,
      );
      expect(h.cubit.state.current, AssistantScreen.identity);
      verify(() => h.repo.markNotDuplicate('e1')).called(1);
    },
  );
}
